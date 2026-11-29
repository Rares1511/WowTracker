-- Run once in Supabase: Dashboard -> SQL Editor -> New query -> paste -> Run.
-- Already ran the old version? Run this line first. It DELETES all characters and runs:
--   drop table if exists runs, characters;

create table characters (
  id bigint generated always as identity primary key,
  player text not null check (char_length(player) between 1 and 40),
  first_name text not null check (first_name ~ '^[[:alpha:]]{2,12}$'),
  last_name text not null check (last_name ~ '^[[:alpha:]]{2,12}$'),
  faction text not null check (faction in ('Alliance','Horde')),
  class text not null check (class in ('Druid','Hunter','Mage','Paladin','Priest','Rogue','Shaman','Warlock','Warrior')),
  level int check (level between 1 and 60),
  created_at timestamptz not null default now(),
  unique (first_name, last_name)
);

create table runs (
  id bigint generated always as identity primary key,
  character_id bigint not null references characters(id) on delete cascade,
  -- shortcut: dungeon names are only checked by the page's list, so new dungeons need no database change
  dungeon text not null check (char_length(dungeon) between 1 and 60),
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
