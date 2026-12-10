-- Keep the scoreboard totals in sync whenever a match is added or deleted.
create or replace function public.apply_match_to_scoreboard()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    update public.scoreboard
    set jayden_wins = jayden_wins + case when new.winner = 'Jayden' then 1 else 0 end,
        nasreen_wins = nasreen_wins + case when new.winner = 'Nasreen' then 1 else 0 end,
        updated_at = now()
    where id = 1;
    return new;
  elsif tg_op = 'DELETE' then
    update public.scoreboard
    set jayden_wins = greatest(0, jayden_wins - case when old.winner = 'Jayden' then 1 else 0 end),
        nasreen_wins = greatest(0, nasreen_wins - case when old.winner = 'Nasreen' then 1 else 0 end),
        updated_at = now()
    where id = 1;
    return old;
  end if;
  return null;
end;
$$;

drop trigger if exists match_added_updates_scoreboard on public.matches;
create trigger match_added_updates_scoreboard
after insert on public.matches
for each row execute function public.apply_match_to_scoreboard();

drop trigger if exists match_deleted_updates_scoreboard on public.matches;
create trigger match_deleted_updates_scoreboard
after delete on public.matches
for each row execute function public.apply_match_to_scoreboard();
