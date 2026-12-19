-- Only for a disposable local PostgreSQL instance. Never run in Supabase.
-- Run after tools/test_bootstrap.sql and every migration.
begin;
insert into auth.users(id) values ('bbbbbbbb-0000-0000-0000-000000000002');
update public.profiles set username='player_one' where id='bbbbbbbb-0000-0000-0000-000000000002';
insert into public.analytics_report_keys(key_hash) values (encode(sha256('right'),'hex'));
insert into public.analytics_events(user_id,event_name,metadata,app_version,platform,install_id,created_at) values
 (null,'app_opened','{}','1.2.0+5','ios','11111111-1111-4111-8111-111111111111', now()-interval '3 days'),
 (null,'app_opened','{}','1.2.0+5','ios','11111111-1111-4111-8111-111111111111', now()),
 (null,'game_started','{"elo":10,"level":"Yeni başlayan","mode":"offline"}','1.2.0+5','ios','22222222-2222-4222-8222-222222222222', now()),
 (null,'game_finished','{"moves":77,"result":"win","mode":"offline"}','1.2.0+5','ios','22222222-2222-4222-8222-222222222222', now()),
 (null,'game_started','{"elo":1320,"mode":"offline"}','1.1.1+4','ios',null, now()),
 ('bbbbbbbb-0000-0000-0000-000000000002','assistant_used','{"mode":"offline"}','1.2.0+5','ios',null, now());

set local role anon;
do $$
declare k text; r jsonb;
begin
 foreach k in array array['wrong','',null] loop
  begin
   perform public.analytics_report(k, now()-interval '1 day', now()+interval '1 day');
   raise exception 'TEST FAILED: key % was accepted', k;
  exception when others then
   if sqlerrm <> 'report key required' then raise; end if;
  end;
 end loop;
 begin
  perform 1 from public.analytics_report_keys;
  raise exception 'TEST FAILED: anon read the keys';
 exception when insufficient_privilege then null; end;
 begin
  insert into public.analytics_report_keys(key_hash) values (repeat('a',64));
  raise exception 'TEST FAILED: anon added a key';
 exception when insufficient_privilege then null; end;

 r := public.analytics_report('right', now()-interval '1 day', now()+interval '1 day');
 if jsonb_array_length(r->'events') <> 5 or (r->>'event_count')::int <> 5 then
  raise exception 'TEST FAILED: wrong events %', r; end if;
 if jsonb_array_length(r->'installs_before') <> 1 then
  raise exception 'TEST FAILED: returning install not recognised %', r; end if;
 if r::text ~ '11111111-1111|bbbbbbbb-0000' then
  raise exception 'TEST FAILED: a raw id was returned'; end if;
end $$;
select public.analytics_report('right', now()-interval '1 day', now()+interval '1 day');
rollback;
