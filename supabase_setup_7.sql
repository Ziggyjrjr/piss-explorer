-- Step 7: let anyone who opens the site see team logos, player photos and renamed teams (not only signed-in managers).
-- Only managers can still add, change or delete them. Run once: SQL Editor -> New query -> paste -> Run.

drop policy if exists "images read public" on public.team_images;
create policy "images read public" on public.team_images for select to anon using (true);
grant select on public.team_images to anon;
