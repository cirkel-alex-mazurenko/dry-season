-- Database setup for Dry Season: Cyprus 2026. Run once in the Supabase SQL Editor.
create table public.events (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  session text not null check (char_length(session) between 1 and 30),
  run_id text not null check (char_length(run_id) between 8 and 40),
  team smallint not null check (team between 0 and 4),
  done smallint not null check (done between 0 and 6),
  state jsonb not null check (pg_column_size(state) < 4000)
);
create index events_session_id on public.events (session, id);

alter table public.events enable row level security;
create policy "anyone can add a run step" on public.events
  for insert to anon with check (true);
create policy "anyone can read runs" on public.events
  for select to anon using (true);
grant select, insert on public.events to anon;

-- Latest state of each team per session, for a quick look in the dashboard
create view public.latest_runs with (security_invoker = true) as
  select distinct on (session, team)
    session, team, done, state, created_at
  from public.events
  order by session, team, id desc;
grant select on public.latest_runs to anon;

-- Board password. Replace CHANGE-ME with your own password (letters and digits only),
-- then run. After this, only the board with that password can read the runs.
-- Do not commit your real password to this file.
-- drop policy "anyone can read runs" on public.events;
-- create policy "board password reads runs" on public.events
--   for select to anon using (
--     coalesce(current_setting('request.headers', true)::json ->> 'x-board-key', '') = 'CHANGE-ME'
--   );
