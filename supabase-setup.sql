-- Jayden vs Nasreen shared scoreboard
-- Run this once in Supabase SQL Editor.

create table if not exists public.scoreboard (
  id integer primary key check (id = 1),
  jayden_wins integer not null default 6 check (jayden_wins >= 0),
  nasreen_wins integer not null default 1 check (nasreen_wins >= 0),
  updated_at timestamptz not null default now()
);

insert into public.scoreboard (id, jayden_wins, nasreen_wins)
values (1, 6, 1)
on conflict (id) do nothing;

create table if not exists public.matches (
  id uuid primary key default gen_random_uuid(),
  game text not null check (char_length(game) between 1 and 60),
  winner text not null check (winner in ('Jayden', 'Nasreen')),
  played_at timestamptz not null default now()
);

alter table public.scoreboard enable row level security;
alter table public.matches enable row level security;

-- This is a small shared scoreboard, so the public website can read and update it.
-- Anyone with access to the public website can potentially change its scores.
drop policy if exists "Public can read scoreboard" on public.scoreboard;
create policy "Public can read scoreboard"
  on public.scoreboard for select to anon, authenticated using (true);

drop policy if exists "Public can update scoreboard" on public.scoreboard;
create policy "Public can update scoreboard"
  on public.scoreboard for update to anon, authenticated using (true) with check (true);

drop policy if exists "Public can insert scoreboard" on public.scoreboard;
create policy "Public can insert scoreboard"
  on public.scoreboard for insert to anon, authenticated with check (id = 1);

drop policy if exists "Public can read matches" on public.matches;
create policy "Public can read matches"
  on public.matches for select to anon, authenticated using (true);

drop policy if exists "Public can add matches" on public.matches;
create policy "Public can add matches"
  on public.matches for insert to anon, authenticated with check (true);

drop policy if exists "Public can delete matches" on public.matches;
create policy "Public can delete matches"
  on public.matches for delete to anon, authenticated using (true);
