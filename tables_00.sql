-- Full schema for a fresh Supabase project. Run in SQL Editor before values_00.sql.

-- Lists the page reads. Edit them in Table Editor or a later values_xx.sql.
create table factions (name text primary key);
create table classes  (name text primary key);
create table races (
  name text primary key,
  faction text references factions(name) on update cascade  -- empty = playable by both factions
);
create table dungeons (
  name text primary key,
  min_level int not null,
  max_level int not null,
  is_new boolean not null default false
);

-- "on update cascade": renaming a list entry updates every character/run using it.
create table characters (
  id bigint generated always as identity primary key,
  player text not null check (char_length(player) between 1 and 40),
  first_name text not null check (first_name ~ '^[[:alpha:]]{2,12}$'),
  last_name text not null check (last_name ~ '^[[:alpha:]]{2,12}$'),
  faction text not null references factions(name) on update cascade,
  race text references races(name) on update cascade,
  class text not null references classes(name) on update cascade,
  level int check (level between 1 and 60),
  created_at timestamptz not null default now(),
  unique (first_name, last_name)
);
-- shortcut: the database doesn't check that a race matches its faction; the page only offers matching races.

create table runs (
  id bigint generated always as identity primary key,
  character_id bigint not null references characters(id) on delete cascade,
  dungeon text not null references dungeons(name) on update cascade,
  done_on date not null default current_date
);

-- Lists: everyone reads, only you (in the Supabase dashboard) change them.
alter table factions enable row level security;
alter table classes enable row level security;
alter table races enable row level security;
alter table dungeons enable row level security;
grant select on factions, classes, races, dungeons to anon;
create policy "public read" on factions for select to anon using (true);
create policy "public read" on classes  for select to anon using (true);
create policy "public read" on races    for select to anon using (true);
create policy "public read" on dungeons for select to anon using (true);

-- Characters and runs: anyone with the site link can read, add and delete. Fine for a friend group.
alter table characters enable row level security;
alter table runs enable row level security;
grant select, insert, delete on characters, runs to anon;
create policy "public read"   on characters for select to anon using (true);
create policy "public add"    on characters for insert to anon with check (true);
create policy "public delete" on characters for delete to anon using (true);
create policy "public read"   on runs for select to anon using (true);
create policy "public add"    on runs for insert to anon with check (true);
create policy "public delete" on runs for delete to anon using (true);
