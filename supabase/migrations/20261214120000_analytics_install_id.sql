-- A guest is a person, not a category.
--
-- Every signed-out event was written with user_id null and read back as the
-- single label "guest", so three openings by one person and one opening by
-- three people were the same row set. With five first-time downloads on the
-- store and nobody signing up yet, that is the whole picture missing.
--
-- The fix is an id for the install, not for the person: a random uuid the app
-- makes on first run, keeps on the device, and sends with every event. It
-- names nobody, follows nothing across apps, and a reinstall makes a new one.
--
-- It comes from the client, so unlike user_id the server cannot vouch for it.
-- That is acceptable for counting and unacceptable for anything else: no
-- function here grants, joins or decides on it. It buckets events and that is
-- all it may ever do.

alter table public.analytics_events
  add column install_id uuid;

create index analytics_events_install_idx
  on public.analytics_events (install_id, created_at desc)
  where install_id is not null;

-- Writing ---------------------------------------------------------------

-- The signature gains a parameter with a default rather than replacing one, so
-- a copy of the app that predates this migration keeps logging; its rows
-- simply carry null.
create or replace function public.log_analytics_event(
  p_event text,
  p_metadata jsonb default '{}'::jsonb,
  p_app_version text default null,
  p_platform text default null,
  p_install_id uuid default null) returns void
language plpgsql security definer set search_path='' as $$
begin
 insert into public.analytics_events(user_id, event_name, metadata, app_version,
                                     platform, install_id)
 values (auth.uid(), p_event,
         coalesce(p_metadata, '{}'::jsonb),
         left(p_app_version, 32),
         p_platform,
         p_install_id);
exception when others then
 -- A rejected event must never surface as an app error.
 return;
end $$;

revoke all on function public.log_analytics_event(text,jsonb,text,text,uuid) from public;
grant execute on function public.log_analytics_event(text,jsonb,text,text,uuid)
  to anon, authenticated;

-- Dropping the old four-argument signature is what keeps the copies already on
-- people's phones working. Left in place there would be two candidates for a
-- four-key call and PostgREST would refuse it as ambiguous; the app swallows
-- analytics failures, so every event from the store build would vanish without
-- a sound. With only the five-argument function left, the old call resolves to
-- it and p_install_id falls to its default.
drop function if exists public.log_analytics_event(text,jsonb,text,text);

-- Reading ---------------------------------------------------------------

-- `guest_events` counted rows, which says how busy signed-out use was but not
-- how many people were behind it. Both numbers are worth having: the second
-- is the one that answers "did anyone new arrive".
create or replace function public.analytics_overview(p_from timestamptz, p_to timestamptz)
returns jsonb language plpgsql stable security definer set search_path='' as $$
declare out jsonb;
begin
 if not public.is_analytics_admin() then raise exception 'admin required'; end if;
 select jsonb_build_object(
   'total_users', (select count(*) from public.profiles),
   'new_users', (select count(*) from public.profiles
                 where created_at >= p_from and created_at < p_to),
   'active_24h', (select count(distinct user_id) from public.analytics_events
                  where user_id is not null and created_at >= now() - interval '24 hours'),
   'active_7d', (select count(distinct user_id) from public.analytics_events
                 where user_id is not null and created_at >= now() - interval '7 days'),
   'games_started', public.analytics_count('game_started', p_from, p_to),
   'games_finished', public.analytics_count('game_finished', p_from, p_to),
   'assistant_used', public.analytics_count('assistant_used', p_from, p_to),
   'analysis_used', public.analytics_count('analysis_used', p_from, p_to),
   'subscriptions_reported', (select count(distinct user_id)
     from public.analytics_events
     where user_id is not null
       and event_name in ('subscription_started','subscription_restored')
       and created_at >= p_from and created_at < p_to),
   'guest_events', (select count(*) from public.analytics_events
                    where user_id is null and created_at >= p_from and created_at < p_to),
   -- Installs, not people: one person with two phones is two, and a reinstall
   -- is a third. Events older than this migration carry no id and cannot be
   -- counted here, so the figure starts at zero and grows from 14.12.2026.
   'guest_installs', (select count(distinct install_id) from public.analytics_events
                      where user_id is null and install_id is not null
                        and created_at >= p_from and created_at < p_to),
   'guest_events_unattributed', (select count(*) from public.analytics_events
                      where user_id is null and install_id is null
                        and created_at >= p_from and created_at < p_to)
 ) into out;
 return out;
end $$;

-- A guest row now says which install it came from, so the log can be read as
-- sessions rather than as a wall of identical labels. Six hex characters are
-- enough to tell a handful of installs apart and are not the id itself.
create or replace function public.analytics_event_log(p_from timestamptz, p_to timestamptz,
  p_event text default null, p_limit integer default 200, p_offset integer default 0)
returns table(created_at timestamptz, event_name text, label text, metadata jsonb,
              app_version text, platform text)
language plpgsql stable security definer set search_path='' as $$
begin
 if not public.is_analytics_admin() then raise exception 'admin required'; end if;
 return query
 select e.created_at, e.event_name,
   case when e.user_id is not null
          then coalesce(pr.username::text, 'user-' || left(md5(e.user_id::text), 8))
        when e.install_id is not null
          then 'guest-' || left(md5(e.install_id::text), 6)
        else 'guest' end,
   e.metadata, e.app_version, e.platform
 from public.analytics_events e
 left join public.profiles pr on pr.id = e.user_id
 where e.created_at >= p_from and e.created_at < p_to
   and (p_event is null or e.event_name = p_event)
 order by e.created_at desc
 limit least(coalesce(p_limit, 200), 1000) offset greatest(coalesce(p_offset, 0), 0);
end $$;

-- Which installs were here, how long they stayed and whether they ever got as
-- far as a game. This is the table that answers whether a download became a
-- player. It never reaches a signed-in account: those are in analytics_users.
create function public.analytics_guest_installs(p_from timestamptz, p_to timestamptz,
  p_limit integer default 100, p_offset integer default 0)
returns table(label text, first_seen timestamptz, last_seen timestamptz,
              opens bigint, games_started bigint, games_finished bigint)
language plpgsql stable security definer set search_path='' as $$
begin
 if not public.is_analytics_admin() then raise exception 'admin required'; end if;
 return query
 select 'guest-' || left(md5(e.install_id::text), 6),
   min(e.created_at), max(e.created_at),
   count(*) filter (where e.event_name = 'app_opened'),
   count(*) filter (where e.event_name = 'game_started'),
   count(*) filter (where e.event_name = 'game_finished')
 from public.analytics_events e
 where e.user_id is null and e.install_id is not null
   and e.created_at >= p_from and e.created_at < p_to
 group by e.install_id
 order by max(e.created_at) desc
 limit least(coalesce(p_limit, 100), 500) offset greatest(coalesce(p_offset, 0), 0);
end $$;

revoke all on function public.analytics_guest_installs(timestamptz,timestamptz,integer,integer)
  from public, anon;
grant execute on function public.analytics_guest_installs(timestamptz,timestamptz,integer,integer)
  to authenticated;
