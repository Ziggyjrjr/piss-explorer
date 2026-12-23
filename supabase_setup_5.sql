-- Step 5: shared prospect notes. Every signed-in manager can read everyone's notes;
-- each manager can only add, change or delete their own. A note marked "Keep private" in the app is never sent here.
-- Run once in Supabase: SQL Editor -> New query -> paste all of this -> Run.

create table if not exists public.prospect_notes (
  user_id uuid not null references auth.users(id) on delete cascade,
  player_key text not null,
  author text not null default '',
  tags jsonb not null default '[]'::jsonb,
  body text not null default '',
  updated_at timestamptz not null default now(),
  primary key (user_id, player_key)
);

alter table public.prospect_notes enable row level security;

drop policy if exists "prospect_notes read" on public.prospect_notes;
create policy "prospect_notes read" on public.prospect_notes
  for select to authenticated using (true);

drop policy if exists "prospect_notes insert own" on public.prospect_notes;
create policy "prospect_notes insert own" on public.prospect_notes
  for insert to authenticated with check (auth.uid() = user_id);

drop policy if exists "prospect_notes update own" on public.prospect_notes;
create policy "prospect_notes update own" on public.prospect_notes
  for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "prospect_notes delete own" on public.prospect_notes;
create policy "prospect_notes delete own" on public.prospect_notes
  for delete to authenticated using (auth.uid() = user_id);

grant select, insert, update, delete on public.prospect_notes to authenticated;
