-- WoW Forever lists at launch (Nov 2026). Run after tables_00.sql.

insert into factions values ('Alliance'), ('Horde');

insert into classes values ('Druid'),('Hunter'),('Mage'),('Paladin'),('Priest'),('Rogue'),('Shaman'),('Warlock'),('Warrior');

insert into races values
  ('Dwarf','Alliance'),('Gnome','Alliance'),('Human','Alliance'),('Night Elf','Alliance'),
  ('Orc','Horde'),('Tauren','Horde'),('Troll','Horde'),('Undead','Horde'),
  ('Skyborne',null);

-- name, min level, max level, new in Forever
insert into dungeons values
  ('Hall of Thanes',13,20,true),('Ragefire Chasm',13,19,false),('Ruins of Lordaeron',15,22,true),('Wailing Caverns',15,24,false),
  ('Deadmines',17,26,false),('Shadowfang Keep',20,30,false),('Stormwind Stockades',24,32,false),('Blackfathom Deeps',24,32,false),
  ('Excavation Site: Wetlands',26,33,true),('City of Dalaran',28,35,true),('Razorfen Kraul',29,38,false),('Gnomeregan',29,38,false),
  ('Scarlet Graveyard',30,38,false),('Scarlet Library',33,41,false),('The Drowned City',35,42,true),('Scarlet Armory',36,44,false),
  ('Razorfen Downs',37,46,false),('Scarlet Cathedral',38,46,false),('Krol''dok Stronghold',40,47,true),('Uldaman',41,51,false),
  ('Zul''Farrak',44,54,false),('Maraudon',46,55,false),('Alcaz Prison',48,55,true),('Sunken Temple',50,60,false),
  ('Blackrock Depths',52,60,false),('Dire Maul East (Warpwood Quarter)',54,60,false),('Lower Blackrock Spire',55,60,false),
  ('Blackmaw Hold',55,60,true),('Dire Maul West (Capital Gardens)',56,60,false),('Dire Maul North (Gordok Commons)',56,60,false),
  ('Shaper''s Terrace',58,60,true),('Stratholme Main Gate',58,60,false),('Stratholme Service Gate',58,60,false),
  ('Scholomance',58,60,false),('Upper Blackrock Spire',59,60,false);
