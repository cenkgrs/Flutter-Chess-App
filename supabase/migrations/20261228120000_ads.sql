-- 1.4 brings ads. Two events to count them by, and settings the app reads at
-- launch so how often an ad appears can change without a release.

alter table public.analytics_events
  drop constraint analytics_events_event_name_check;
alter table public.analytics_events
  add constraint analytics_events_event_name_check check (event_name in (
   'app_opened','user_signed_up','user_logged_in','game_started',
   'game_finished','assistant_used','analysis_used','subscription_started',
   'subscription_restored','theme_changed','piece_set_changed',
   'ad_shown','ad_reward'));

-- Public by design: every copy of the app reads it, signed in or not. Nothing
-- secret may be put here. Written only from the SQL editor.
create table public.app_settings (
 key text primary key,
 value jsonb not null,
 updated_at timestamptz not null default now()
);
alter table public.app_settings enable row level security;
revoke all on public.app_settings from anon, authenticated;
grant select on public.app_settings to anon, authenticated;
create policy "anyone reads settings" on public.app_settings
  for select to anon, authenticated using (true);

-- To change it later:
--   update public.app_settings
--   set value = '{"enabled": true, "interval_seconds": 300, "free_games": 2}'
--   where key = 'ads';
insert into public.app_settings(key, value) values
 ('ads', '{"enabled": true, "interval_seconds": 180, "free_games": 2}');
