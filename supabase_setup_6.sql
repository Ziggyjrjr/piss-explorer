-- Step 6: team logos and player photos. Every signed-in user can see them; only the managers (set up in step 2) can add, change or delete them.
-- Run once in Supabase: SQL Editor -> New query -> paste all of this -> Run.

create table if not exists public.team_images (
  key text primary key,                 -- 'logo|<team name>' or 'p|<player name>'
  data text not null,                   -- small picture stored as a data URL (the site shrinks pictures before upload)
  updated_by text not null default '',
  updated_at timestamptz not null default now()
);
alter table public.team_images enable row level security;

drop policy if exists "images read" on public.team_images;
create policy "images read" on public.team_images for select to authenticated using (true);

drop policy if exists "images add" on public.team_images;
create policy "images add" on public.team_images for insert to authenticated
  with check (exists (select 1 from public.managers m where m.user_id = auth.uid()) and length(data) < 400000);

drop policy if exists "images edit" on public.team_images;
create policy "images edit" on public.team_images for update to authenticated
  using (exists (select 1 from public.managers m where m.user_id = auth.uid()))
  with check (exists (select 1 from public.managers m where m.user_id = auth.uid()) and length(data) < 400000);

drop policy if exists "images drop" on public.team_images;
create policy "images drop" on public.team_images for delete to authenticated
  using (exists (select 1 from public.managers m where m.user_id = auth.uid()));

grant select, insert, update, delete on public.team_images to authenticated;
revoke all on public.team_images from anon;
