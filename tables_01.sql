-- Lets the page's "Level up" button change a character's level. Only the level column can be edited.
grant update (level) on characters to anon;
create policy "public level up" on characters for update to anon using (true) with check (true);
