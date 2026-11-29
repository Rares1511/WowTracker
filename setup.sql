-- Run once in Supabase: Dashboard -> SQL Editor -> New query -> paste -> Run.

create table characters (
  id bigint generated always as identity primary key,
  player text not null check (char_length(player) between 1 and 40),
  name text not null check (char_length(name) between 1 and 40),
  realm text check (char_length(realm) <= 40),
  class text check (char_length(class) <= 30),
  level int check (level between 1 and 100),
  created_at timestamptz not null default now()
);

create table runs (
  id bigint generated always as identity primary key,
  character_id bigint not null references characters(id) on delete cascade,
  dungeon text not null check (char_length(dungeon) between 1 and 60),
  difficulty text not null check (difficulty in ('Normal','Heroic','Mythic','Mythic+')),
  done_on date not null default current_date
);

-- Anyone with the site link can read, add and delete. Fine for a friend group; don't store anything private.
alter table characters enable row level security;
alter table runs enable row level security;
grant select, insert, delete on characters, runs to anon;
create policy "public read"   on characters for select to anon using (true);
create policy "public add"    on characters for insert to anon with check (true);
create policy "public delete" on characters for delete to anon using (true);
create policy "public read"   on runs for select to anon using (true);
create policy "public add"    on runs for insert to anon with check (true);
create policy "public delete" on runs for delete to anon using (true);
