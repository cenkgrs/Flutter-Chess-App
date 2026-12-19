-- "How is it going today?" should not need somebody to sign in first.
--
-- The reporting functions are gated on a signed-in analytics admin, which a
-- script has no good way to be: it would have to hold the admin's password,
-- or a service-role key that can do anything to anyone. This adds a key that
-- can do exactly one thing: read one report. It cannot write, cannot sign in,
-- and cannot reach any other function or table.
--
-- Only the SHA-256 of the key is stored. The key itself is 256 random bits
-- made by tools/usage.py on the owner's Mac and kept in its Keychain, so
-- there is nothing here worth guessing at and nothing in this repository to
-- leak. Deleting the row revokes it.

create table public.analytics_report_keys (
  key_hash text primary key check (key_hash ~ '^[0-9a-f]{64}$'),
  added_at timestamptz not null default now()
);

alter table public.analytics_report_keys enable row level security;
revoke all on public.analytics_report_keys from public, anon, authenticated;

-- Usernames and the same short install labels the dashboard shows; like the
-- other reports it never touches auth.users, where the email lives.
create function public.analytics_report(p_key text, p_from timestamptz, p_to timestamptz)
returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 if not exists (select 1 from public.analytics_report_keys k
                where k.key_hash = encode(sha256(convert_to(coalesce(p_key, ''), 'UTF8')), 'hex'))
 then raise exception 'report key required'; end if;

 return jsonb_build_object(
   'total_users', (select count(*) from public.profiles),
   'new_users', (select coalesce(jsonb_agg(p.username order by p.created_at), '[]')
                 from public.profiles p
                 where p.created_at >= p_from and p.created_at < p_to),
   'event_count', (select count(*) from public.analytics_events e
                   where e.created_at >= p_from and e.created_at < p_to),
   -- First seen over all time, so a returning install is not called new.
   'installs_before', (select coalesce(jsonb_agg(distinct 'guest-' || left(md5(e.install_id::text), 6)), '[]')
                       from public.analytics_events e
                       where e.user_id is null and e.install_id is not null
                         and e.created_at < p_from),
   'events', (select coalesce(jsonb_agg(to_jsonb(r) order by r.at), '[]') from (
      select e.created_at as at, e.event_name as event,
        case when e.user_id is not null
               then coalesce(pr.username::text, 'user-' || left(md5(e.user_id::text), 8))
             when e.install_id is not null
               then 'guest-' || left(md5(e.install_id::text), 6)
             else 'guest' end as who,
        e.user_id is not null as member,
        e.metadata, e.app_version as version
      from public.analytics_events e
      left join public.profiles pr on pr.id = e.user_id
      where e.created_at >= p_from and e.created_at < p_to
      order by e.created_at desc
      limit 2000) r));
end $$;

revoke all on function public.analytics_report(text,timestamptz,timestamptz) from public;
-- The key is the gate, so the caller needs no session.
grant execute on function public.analytics_report(text,timestamptz,timestamptz) to anon, authenticated;
