-- Step 9: a logo for each private league.
-- Everyone in a league can see its logo; only the league owner (the person who created it) can add, change or remove it.
-- Run once: Supabase -> SQL Editor -> New query -> paste -> Run. Safe to run twice.

create table if not exists public.league_logos (
  league_id  uuid primary key,
  data       text not null,
  updated_by uuid default auth.uid(),
  updated_at timestamptz not null default now()
);

alter table public.league_logos enable row level security;

drop policy if exists "league logo read" on public.league_logos;
create policy "league logo read" on public.league_logos for select to authenticated
  using (exists (select 1 from public.league_members m where m.league_id = league_logos.league_id and m.user_id = auth.uid()));

drop policy if exists "league logo add" on public.league_logos;
create policy "league logo add" on public.league_logos for insert to authenticated
  with check (exists (select 1 from public.league_members m where m.league_id = league_logos.league_id and m.user_id = auth.uid() and m.role = 'owner'));

drop policy if exists "league logo edit" on public.league_logos;
create policy "league logo edit" on public.league_logos for update to authenticated
  using (exists (select 1 from public.league_members m where m.league_id = league_logos.league_id and m.user_id = auth.uid() and m.role = 'owner'))
  with check (exists (select 1 from public.league_members m where m.league_id = league_logos.league_id and m.user_id = auth.uid() and m.role = 'owner'));

drop policy if exists "league logo drop" on public.league_logos;
create policy "league logo drop" on public.league_logos for delete to authenticated
  using (exists (select 1 from public.league_members m where m.league_id = league_logos.league_id and m.user_id = auth.uid() and m.role = 'owner'));

grant select, insert, update, delete on public.league_logos to authenticated;
revoke all on public.league_logos from anon;
