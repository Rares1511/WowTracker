-- Lockout Board: check who in your guild or group still needs a dungeon before you solo it.
-- Each player's addon owns that account's characters and shares them over GUILD and PARTY/RAID addon messages.
-- Everyone keeps a copy of what they've received, so the board also shows people who are offline.
local PREFIX = "LockoutBoard"

-- name, min level, max level, new in Forever. Add new dungeons here, and their bosses to BOSSES.
local DUNGEONS = {
  {"Hall of Thanes",13,20,true},{"Ragefire Chasm",13,19},{"Ruins of Lordaeron",15,22,true},{"Wailing Caverns",15,24},
  {"Deadmines",17,26},{"Shadowfang Keep",20,30},{"Stormwind Stockades",24,32},{"Blackfathom Deeps",24,32},
  {"Excavation Site: Wetlands",26,33,true},{"City of Dalaran",28,35,true},{"Razorfen Kraul",29,38},{"Gnomeregan",29,38},
  {"Scarlet Graveyard",30,38},{"Scarlet Library",33,41},{"The Drowned City",35,42,true},{"Scarlet Armory",36,44},
  {"Razorfen Downs",37,46},{"Scarlet Cathedral",38,46},{"Krol'dok Stronghold",40,47,true},{"Uldaman",41,51},
  {"Zul'Farrak",44,54},{"Maraudon",46,55},{"Alcaz Prison",48,55,true},{"Sunken Temple",50,60},
  {"Blackrock Depths",52,60},{"Dire Maul East (Warpwood Quarter)",54,60},{"Lower Blackrock Spire",55,60},
  {"Blackmaw Hold",55,60,true},{"Dire Maul West (Capital Gardens)",56,60},{"Dire Maul North (Gordok Commons)",56,60},
  {"Shaper's Terrace",58,60,true},{"Stratholme Main Gate",58,60},{"Stratholme Service Gate",58,60},
  {"Scholomance",58,60},{"Upper Blackrock Spire",59,60},
}

-- Bosses a full clear kills, in dungeon order. Names are what ENCOUNTER_END reports (the client's DungeonEncounter table);
-- rare, summoned and faction-only bosses are left out so a normal clear reaches Done. A dungeon without a list counts every kill.
local BOSSES = {
  ["Hall of Thanes"] = {"Faldrim Anvilmar", "Magmatus", "Plunder", "Durgen Dirgehammer"},
  ["Ragefire Chasm"] = {"Oggleflint", "Taragaman the Hungerer", "Jergosh the Invoker", "Bazzalan"},
  ["Ruins of Lordaeron"] = {"The Baron", "Witherfang", "The Abandoned", "Bjork", "Rath'mael", "Viktor the Vile"},
  ["Wailing Caverns"] = {"Lord Cobrahn", "Lady Anacondra", "Kresh", "Lord Pythas", "Skum", "Lord Serpentis", "Verdan the Everliving", "Mutanus the Devourer"},
  ["Deadmines"] = {"Rhahk'Zor", "Sneed", "Gilnid", "Mr. Smite", "Captain Greenskin", "Edwin VanCleef", "Cookie"},
  ["Shadowfang Keep"] = {"Rethilgore", "Razorclaw the Butcher", "Baron Silverlaine", "Commander Springvale", "Odo the Blindwatcher", "Fenrus the Devourer", "Wolf Master Nandos", "Archmage Arugal"},
  ["Stormwind Stockades"] = {"Targorr the Dread", "Dextren Ward", "Kam Deepfury", "Hamhock", "Bazil Thredd"},
  ["Blackfathom Deeps"] = {"Ghamoo-ra", "Lady Sarevess", "Gelihast", "Lorgus Jett", "Old Serra'kis", "Twilight Lord Kelris", "Aku'mai"},
  ["Excavation Site: Wetlands"] = {"Saltspine", "Shadetooth", "Highland Horror", "Relic Guardian"},
  ["City of Dalaran"] = {"Arcane Anomaly", "Fel Ancient", "Mana Devourer", "Unstable Sentinel", "Mana Wraith", "Atrexis the Grave Knight", "Shade of the Archmage"},
  ["Razorfen Kraul"] = {"Roogug", "Aggem Thorncurse", "Death Speaker Jargba", "Overlord Ramtusk", "Agathelos the Raging", "Charlga Razorflank"},
  ["Gnomeregan"] = {"Grubbis", "Viscous Fallout", "Electrocutioner 6000", "Crowd Pummeler 9-60", "Mekgineer Thermaplugg"},
  ["Scarlet Graveyard"] = {"Interrogator Vishas", "Bloodmage Thalnos"},
  ["Scarlet Library"] = {"Houndmaster Loksey", "Arcanist Doan"},
  ["The Drowned City"] = {"Zul'Alai", "Var'Taka", "Captain Dreadrise", "Deathless Guardians", "Primeval Elemental", "Min'loth the Serpent"},
  ["Scarlet Armory"] = {"Herod"},
  ["Razorfen Downs"] = {"Tuten'kash", "Mordresh Fire Eye", "Glutton", "Plaguemaw the Rotting", "Amnennar the Coldbringer"},
  ["Scarlet Cathedral"] = {"High Inquisitor Fairbanks", "High Inquisitor Whitemane"},
  ["Krol'dok Stronghold"] = {"Slavecrusher Grox", "Twilight Commander Zarmok", "Nar'gurk", "Overseer Mugg", "Handler Ashka"},
  ["Uldaman"] = {"Revelosh", "The Lost Dwarves", "Ironaya", "Obsidian Sentinel", "Ancient Stone Keeper", "Galgann Firehammer", "Grimlok", "Archaedas"},
  ["Zul'Farrak"] = {"Antu'sul", "Theka the Martyr", "Witch Doctor Zum'rah", "Nekrum Gutchewer", "Shadowpriest Sezz'ziz", "Hydromancer Velratha", "Gahz'rilla", "Chief Ukorz Sandscalp"},
  ["Maraudon"] = {"Noxxion", "Razorlash", "Lord Vyletongue", "Celebras the Cursed", "Landslide", "Tinkerer Gizlock", "Rotgrip", "Princess Theradras"},
  ["Alcaz Prison"] = {"Overseer Wrex", "Tidemistress Ca'zass", "Katerina the Cleaner", "The Questioner", "Blazeroar"},
  ["Sunken Temple"] = {"Atal'alarion", "Atal'ai Defenders", "Avatar of Hakkar", "Jammal'an the Prophet", "Dreamscythe", "Weaver", "Morphaz", "Hazzas", "Shade of Eranikus"},
  ["Blackrock Depths"] = {"Lord Roccor", "High Interrogator Gerstahn", "Ring of Law", "Houndmaster Grebmar", "Pyromancer Loregrain", "Lord Incendius", "Warder Stilgiss", "The Vault", "Fineous Darkvire", "Bael'Gar", "General Angerforge", "Golem Lord Argelmach", "Hurley Blackbreath", "Ribbly Screwspigot", "Phalanx", "Plugger Spazzring", "Ambassador Flamelash", "The Seven", "Magmus", "Emperor Dagran Thaurissan"},
  ["Dire Maul East (Warpwood Quarter)"] = {"Pusillin", "Zevrim Thornhoof", "Hydrospawn", "Lethtendris", "Alzzin the Wildshaper"},
  ["Lower Blackrock Spire"] = {"Highlord Omokk", "Shadow Hunter Vosh'gajin", "War Master Voone", "Mother Smolderweb", "Urok Doomhowl", "Quartermaster Zigris", "Halycon", "Gizrul the Slavener", "Overlord Wyrmthalak"},
  ["Blackmaw Hold"] = {"Withermaw", "Impaan the Imprisoner", "Elder Shaman Bloodmane", "Bonesnout the Unbroken", "Varrox Bleakhoof", "Blackmaw Behemoth", "Unbound Spirit"},
  ["Dire Maul West (Capital Gardens)"] = {"Tendris Warpwood", "Illyanna Ravenoak", "Magister Kalendris", "Immol'thar", "Prince Tortheldrin"},
  ["Dire Maul North (Gordok Commons)"] = {"Guard Mol'dar", "Stomper Kreeg", "Guard Fengus", "Guard Slip'kik", "Captain Kromcrush", "Cho'Rush the Observer", "King Gordok"},
  ["Shaper's Terrace"] = {"Titanosaur", "Ravasaur Hunters", "Thunderhoof", "Venomridge", "Direhorn Matriarch", "Cinder", "Snowtalon", "Bolt", "Vitrix", "Nanaya"},
  ["Stratholme Main Gate"] = {"The Unforgiven", "Timmy the Cruel", "Cannon Master Willey", "Archivist Galford", "Balnazzar"},
  ["Stratholme Service Gate"] = {"Magistrate Barthilas", "Baroness Anastari", "Nerub'enkan", "Maleki the Pallid", "Ramstein the Gorger", "Baron Rivendare"},
  ["Scholomance"] = {"Kirtonos the Herald", "Jandice Barov", "Rattlegore", "Marduk Blackpool", "Vectus", "Ras Frostwhisper", "Instructor Malicia", "Doctor Theolen Krastinov", "Lorekeeper Polkelt", "The Ravenian", "Lord Alexei Barov", "Lady Illucia Barov", "Darkmaster Gandling"},
  ["Upper Blackrock Spire"] = {"Pyroguard Emberseer", "Warchief Rend Blackhand", "The Beast", "General Drakkisath"},
}
local IS_DUNGEON = {}
for _, d in ipairs(DUNGEONS) do IS_DUNGEON[d[1]] = d end
local IS_BOSS = {} -- IS_BOSS[dungeon][boss] = true
for d, list in pairs(BOSSES) do IS_BOSS[d] = {}; for _, b in ipairs(list) do IS_BOSS[d][b] = true end end

-- The game can report one instance name for several listed wings ("Scarlet Monastery" for all four, it seems), so a
-- kill there is placed by its boss name (no boss is in two lists); later kills and loot go to that same wing.
local BOSS_DUNGEON = {} -- [boss] = dungeon
for d, list in pairs(BOSSES) do for _, b in ipairs(list) do BOSS_DUNGEON[b] = d end end
local wing = {} -- {instance, dungeon}: which listed dungeon the current instance turned out to be; reset on zoning
local function dungeonFor(inside, boss)
  if IS_DUNGEON[inside] then return inside end
  local d = boss and BOSS_DUNGEON[boss]
  if d then wing = {instance = inside, dungeon = d} end
  return wing.instance == inside and wing.dungeon or nil
end

-- DB.chars[name] = {player, class, race, faction, level, t = last change, runs = {[dungeon] = t}, bosses = {[dungeon] = {[boss] = t}}}
-- A run's t is a manual mark: positive = done, negative = unmarked. The larger |t| wins, so unmarks also spread.
-- Boss kills only ever add up. A dungeon counts as done when the newest of (manual mark, last kill) says so.
local DB
local function me() return GetUnitName("player", true) end -- WoW Forever: "First Last"; UnitName alone gives only the first name
local function okText(s) return s and #s > 0 and #s <= 48 and not s:find("|", 1, true) end

local function mergeChar(db, name, info)
  local c = db.chars[name]
  if c and c.t >= info.t then return false end
  info.runs = c and c.runs or {}
  info.bosses = c and c.bosses or {}
  db.chars[name] = info
  return true
end

local function mergeRun(db, name, dungeon, t)
  local c = db.chars[name]
  if not c then return false end -- the character record is always sent first
  local old = c.runs[dungeon]
  if old and math.abs(old) >= math.abs(t) then return false end
  c.runs[dungeon] = t
  return true
end

local function mergeBoss(db, name, dungeon, boss, t)
  local c = db.chars[name]
  if not c then return false end
  local set = c.bosses[dungeon] or {}
  if set[boss] and set[boss] >= t then return false end
  set[boss] = t; c.bosses[dungeon] = set
  return true
end

-- Returns killed, done, total. Only bosses in BOSSES count, so a rare kill can't fill in for a missing boss.
local function progress(c, dungeon)
  local list, killed, last = IS_BOSS[dungeon], 0, 0
  for boss, t in pairs(c.bosses[dungeon] or {}) do
    if not list or list[boss] then killed = killed + 1 end
    last = math.max(last, t)
  end
  local total = BOSSES[dungeon] and #BOSSES[dungeon] or killed
  local r = c.runs[dungeon]
  if r and math.abs(r) >= last then return killed, r > 0, total end -- a manual mark newer than the last kill wins
  return killed, killed > 0 and killed >= total, total
end

-- Run history, kept on this machine only (not synced): DB.history[char][dungeon] = runs, newest first.
-- A run is {start = t, kills = {[boss] = seconds into the run}, done = seconds into the run once every listed boss is dead,
-- rares = {[name] = seconds into the run}, loot = {[boss or rare] = {item links}, [TRASH] = {links from everything else}}}.
-- Rares are only listed with the run: they never count as bosses.
local KEEP_RUNS = 5 -- per character and dungeon
local TRASH = "\0trash" -- loot key for non-boss drops; can't clash with a boss name

-- A kill joins the newest run unless that run is finished, already has this boss (the instance was reset)
-- or is over 3 hours old; otherwise a new run starts, timed from when you entered the dungeon.
local function addKill(runs, dungeon, boss, now, entered)
  local run = runs[1]
  if not run or run.done or run.kills[boss] or now - run.start > 3 * 3600 then
    run = {start = math.min(entered or now, now), kills = {}}
    table.insert(runs, 1, run)
  end
  run.kills[boss] = now - run.start
  local killed = 0
  for b in pairs(run.kills) do if IS_BOSS[dungeon] and IS_BOSS[dungeon][b] then killed = killed + 1 end end
  if BOSSES[dungeon] and killed == #BOSSES[dungeon] then run.done = run.kills[boss] end
  for i = #runs, KEEP_RUNS + 1, -1 do runs[i] = nil end
  return run
end

-- A rare joins the newest run if it's under 3 hours old, finished or not (rares are often killed after the last boss).
local function addRare(runs, name, now, entered)
  local run = runs[1]
  if not run or now - run.start > 3 * 3600 then
    run = {start = math.min(entered or now, now), kills = {}}
    table.insert(runs, 1, run)
    for i = #runs, KEEP_RUNS + 1, -1 do runs[i] = nil end
  end
  run.rares = run.rares or {}
  run.rares[name] = run.rares[name] or math.max(now - run.start, 0)
  return run
end

local function addLoot(run, boss, link)
  run.loot = run.loot or {}
  local items = run.loot[boss] or {}; run.loot[boss] = items
  for _, l in ipairs(items) do if l == link then return end end -- reopening the corpse lists the same items again
  items[#items + 1] = link
end

local function clock(s) return ("%d:%02d"):format(math.floor(s / 60), s % 60) end

do -- self-check for the merge rules
  local db = {chars = {}}
  assert(mergeChar(db, "A", {t = 5, level = 10}))
  assert(mergeRun(db, "A", "Deadmines", 6))
  assert(not mergeChar(db, "A", {t = 4, level = 9}), "older record must lose")
  assert(mergeChar(db, "A", {t = 7, level = 11}) and db.chars.A.runs.Deadmines == 6, "runs must survive a newer record")
  assert(mergeRun(db, "A", "Deadmines", -8) and not mergeRun(db, "A", "Deadmines", 7), "a newer unmark must win")
  assert(not mergeRun(db, "B", "Deadmines", 9), "unknown character must be ignored")
  assert(mergeBoss(db, "A", "Wailing Caverns", "Kresh", 10) and not mergeBoss(db, "A", "Wailing Caverns", "Kresh", 9))
  local c = db.chars.A
  mergeBoss(db, "A", "Wailing Caverns", "Deviate Faerie Dragon", 10)
  assert(progress(c, "Wailing Caverns") == 1, "a rare doesn't count")
  for i, b in ipairs(BOSSES["Wailing Caverns"]) do mergeBoss(db, "A", "Wailing Caverns", b, 10 + i) end
  assert(select(2, progress(c, "Wailing Caverns")), "done = all bosses")
  c.runs["Wailing Caverns"] = -100
  assert(not select(2, progress(c, "Wailing Caverns")), "a newer unmark beats the kills")
  mergeBoss(db, "A", "Wailing Caverns", "Kresh", 101)
  assert(select(2, progress(c, "Wailing Caverns")), "a newer kill beats the unmark")
  local runs, sl = {}, BOSSES["Scarlet Library"]
  local r = addKill(runs, "Scarlet Library", sl[1], 1000, 900)
  assert(r.start == 900 and r.kills[sl[1]] == 100, "timed from entry")
  addKill(runs, "Scarlet Library", sl[2], 1300, 900)
  assert(#runs == 1 and r.done == 400, "last boss finishes the run")
  addKill(runs, "Scarlet Library", sl[1], 2000, 1950)
  assert(#runs == 2 and runs[1].start == 1950, "a finished run starts a new one")
  addKill(runs, "Scarlet Library", sl[1], 2100, 1950)
  assert(#runs == 3, "a repeated boss means a reset instance")
  for i = 1, 4 do addKill(runs, "Scarlet Library", sl[1], 3000 + i, 3000) end
  assert(#runs == KEEP_RUNS and runs[1].start == 3000, "only the last runs are kept")
  addLoot(r, sl[1], "x"); addLoot(r, sl[1], "x"); addLoot(r, sl[1], "y")
  assert(#r.loot[sl[1]] == 2, "loot is listed once")
  local rr = {}
  addKill(rr, "Scarlet Library", sl[1], 1000, 900); addKill(rr, "Scarlet Library", sl[2], 1100, 900)
  assert(addRare(rr, "Rare", 1200, 900) == rr[1] and rr[1].rares.Rare == 300, "a rare after the last boss joins that run")
  assert(#rr == 1 and rr[1].kills.Rare == nil, "a rare is not a boss kill")
  addRare(rr, "Rare", 1200 + 4 * 3600, 1200 + 4 * 3600)
  assert(#rr == 2, "a rare hours later starts a new run")
  assert(dungeonFor("Deadmines", "Anyone") == "Deadmines", "a listed name is used as is")
  assert(dungeonFor("Scarlet Monastery") == nil, "no wing known before a listed boss dies")
  assert(dungeonFor("Scarlet Monastery", "High Inquisitor Whitemane") == "Scarlet Cathedral", "placed by boss")
  assert(dungeonFor("Scarlet Monastery", "Some Rare") == "Scarlet Cathedral", "later kills follow the wing")
  assert(dungeonFor("Somewhere Else", "Some Rare") == nil, "another instance doesn't")
  wing = {}
end

-- Sending. shortcut: 1 message/sec stays under the client's addon-message throttle; a big guild takes a minute to sync.
local queue = {}
C_Timer.NewTicker(1, function()
  local m = queue[1]
  if not m then return end
  local r = C_ChatInfo.SendAddonMessage(PREFIX, m[1], m[2])
  -- 3/8 = throttled, 11 = addon messages are locked down (combat or a boss fight in an instance): keep it and retry
  if r == 3 or r == 8 or r == 11 then return end
  table.remove(queue, 1)
  if r == 5 or r == 10 then return end -- left the group / guild before it went out: nobody left to send it to
  if r == false or (type(r) == "number" and r ~= 0) then -- older clients return a boolean, newer a result code (0 = sent)
    print(("Lockout Board: the game refused a %s message (code %s)."):format(m[2], tostring(r)))
  end
end)

-- A group you made yourself talks on PARTY/RAID; a Dungeon Finder group only on INSTANCE_CHAT (PARTY gives code 5 there).
local HOME, INSTANCE = LE_PARTY_CATEGORY_HOME or 1, LE_PARTY_CATEGORY_INSTANCE or 2
local function groupChannel()
  if IsInRaid(HOME) then return "RAID" elseif IsInGroup(HOME) then return "PARTY" end
  if IsInGroup(INSTANCE) then return "INSTANCE_CHAT" end
end

local function groupChannels()
  local chs = {}
  if IsInGuild() then chs[#chs + 1] = "GUILD" end
  chs[#chs + 1] = groupChannel()
  return chs
end

local function send(msg, chs)
  for _, ch in ipairs(chs or groupChannels()) do queue[#queue + 1] = {msg, ch} end
end

local function sendChar(name, chs)
  local c = DB.chars[name]
  send(table.concat({"C", name, c.player, c.class, c.race, c.faction, c.level, c.t}, "\t"), chs)
  local head = "R\t" .. name
  local msg = head
  for d, t in pairs(c.runs) do
    local part = "\t" .. d .. "=" .. t
    if #msg + #part > 250 then send(msg, chs); msg = head end -- addon messages max out at 255 bytes
    msg = msg .. part
  end
  if msg ~= head then send(msg, chs) end
  for d, set in pairs(c.bosses) do
    local bhead = "B\t" .. name .. "\t" .. d
    msg = bhead
    for boss, t in pairs(set) do
      local part = "\t" .. boss .. "=" .. t
      if #msg + #part > 250 then send(msg, chs); msg = bhead end
      msg = msg .. part
    end
    if msg ~= bhead then send(msg, chs) end
  end
end

local function sendMine(chs)
  for name in pairs(DB.mine) do if DB.chars[name] then sendChar(name, chs) end end
end

-- Record this character's current state. Returns true if anything changed.
local function refreshMe(level)
  local name, c = me(), DB.chars[me()]
  local info = {player = DB.player, class = UnitClass("player"), race = UnitRace("player"),
    faction = UnitFactionGroup("player") or "Neutral", level = level or UnitLevel("player")}
  DB.mine[name] = true
  if c and c.player == info.player and c.class == info.class and c.race == info.race
     and c.faction == info.faction and c.level == info.level then return false end
  info.t = math.max(time(), c and c.t + 1 or 0)
  return mergeChar(DB, name, info)
end

-- UI
local selected
local frame = CreateFrame("Frame", "LockoutBoardFrame", UIParent, "BasicFrameTemplateWithInset")
frame:SetSize(580, 440); frame:SetPoint("CENTER"); frame:Hide()
frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving); frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
tinsert(UISpecialFrames, "LockoutBoardFrame") -- Esc closes it
local title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
title:SetPoint("TOP", 0, -5); title:SetText("Lockout Board")

local listScroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
listScroll:SetPoint("TOPLEFT", 12, -58); listScroll:SetPoint("BOTTOMLEFT", 12, 40); listScroll:SetWidth(220)
-- Searching shows matching dungeons of every level range, by dungeon or boss name.
local dungeonSearch = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
dungeonSearch:SetSize(214, 20); dungeonSearch:SetPoint("TOPLEFT", 18, -30); dungeonSearch:SetAutoFocus(false)
local dungeonHint = dungeonSearch:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
dungeonHint:SetPoint("LEFT", 2, 0); dungeonHint:SetText("Search dungeons or bosses")
local list = CreateFrame("Frame", nil, listScroll)
list:SetSize(220, #DUNGEONS * 18); listScroll:SetScrollChild(list)

local header = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
header:SetPoint("TOPLEFT", 262, -34); header:SetWidth(300); header:SetJustifyH("LEFT")

local bodyScroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
bodyScroll:SetPoint("TOPLEFT", 262, -90); bodyScroll:SetPoint("BOTTOMRIGHT", -32, 44)
local bodyHost = CreateFrame("Frame", nil, bodyScroll)
bodyHost:SetSize(280, 1); bodyScroll:SetScrollChild(bodyHost)
local rowText = {} -- one line per character: a single multi-line string only drew its first line

-- Hovering a row lists the selected dungeon's bosses for that character: killed in green, still alive in grey,
-- then any other encounter bosses they killed there in white. Your own characters also show the latest run's
-- split time next to each boss, its rares in purple, and their recent runs below.
local function showKills(row)
  local set = DB.chars[row.char] and DB.chars[row.char].bosses[selected] or {}
  local runs = DB.history[row.char] and DB.history[row.char][selected] or {}
  local splits = runs[1] and runs[1].kills or {}
  local function line(boss, r, g, b)
    GameTooltip:AddDoubleLine(boss, splits[boss] and clock(splits[boss]) or "", r, g, b, r, g, b)
  end
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:AddLine(row.char .. " - " .. selected)
  for _, boss in ipairs(BOSSES[selected] or {}) do
    if set[boss] then line(boss, 0.25, 1, 0.25) else line(boss, 0.5, 0.5, 0.5) end
  end
  local extra = {}
  for boss in pairs(set) do if not (IS_BOSS[selected] or {})[boss] then extra[#extra + 1] = boss end end
  table.sort(extra)
  for _, boss in ipairs(extra) do line(boss, 1, 1, 1) end
  local rares = {}
  for name in pairs(runs[1] and runs[1].rares or {}) do rares[#rares + 1] = name end
  table.sort(rares, function(a, b) return runs[1].rares[a] < runs[1].rares[b] end)
  if rares[1] then GameTooltip:AddLine(" "); GameTooltip:AddLine("Rares (last run)") end
  for _, name in ipairs(rares) do
    GameTooltip:AddDoubleLine(name, clock(runs[1].rares[name]), 0.64, 0.21, 0.93, 0.64, 0.21, 0.93)
  end
  if runs[1] then GameTooltip:AddLine(" "); GameTooltip:AddLine("Recent runs") end
  for _, r in ipairs(runs) do
    local n = 0
    for _ in pairs(r.kills) do n = n + 1 end
    GameTooltip:AddDoubleLine(date("%b %d %H:%M", r.start), r.done and ("|cff40ff40" .. clock(r.done) .. "|r")
      or ("|cffffd100%d kills, unfinished|r"):format(n), 1, 1, 1, 1, 1, 1)
  end
  GameTooltip:Show()
end

local markBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
markBtn:SetSize(100, 22); markBtn:SetPoint("BOTTOMRIGHT", -12, 12)

-- Like the Dungeon Finder: only dungeons in your level range, unless "Show all ranges" is on.
local showAll = false
local rangeBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
rangeBtn:SetSize(150, 22); rangeBtn:SetPoint("BOTTOMLEFT", 12, 12)

local levelCheck = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
levelCheck:SetSize(24, 24); levelCheck:SetPoint("BOTTOMLEFT", 170, 11)
local levelLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
levelLabel:SetPoint("LEFT", levelCheck, "RIGHT", 0, 1); levelLabel:SetText("Only levels in range")

local trackBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
trackBtn:SetSize(80, 22); trackBtn:SetPoint("BOTTOMRIGHT", -116, 12); trackBtn:SetText("Players...")
local runsBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
runsBtn:SetSize(70, 22); runsBtn:SetPoint("BOTTOMRIGHT", -200, 12); runsBtn:SetText("Runs...")

local buttons = {}
local renderTrack, renderRuns -- the side panels, defined below
local function render()
  if not frame:IsShown() then return end
  local mine, lvl, shown = DB.chars[me()], DB.chars[me()].level, 0
  local q = dungeonSearch:GetText():lower()
  dungeonHint:SetShown(q == "")
  rangeBtn:SetText(showAll and "Show my range" or "Show all ranges")
  for i, b in ipairs(buttons) do
    local d = DUNGEONS[i]
    local _, done = progress(mine, d[1])
    local visible = showAll or (lvl >= d[2] and lvl <= d[3])
    if q ~= "" then -- a search matches the dungeon's name or any of its bosses
      visible = d[1]:lower():find(q, 1, true) ~= nil
      for _, boss in ipairs(BOSSES[d[1]] or {}) do visible = visible or boss:lower():find(q, 1, true) ~= nil end
    end
    b:SetShown(visible)
    if visible then b:SetPoint("TOPLEFT", 0, -shown * 18); shown = shown + 1 end
    b:SetText(("%s%d-%d  %s%s"):format(done and "|TInterface\\RaidFrame\\ReadyCheck-Ready:12|t " or "", d[2], d[3], d[1], d[4] and " |cffffd100New|r" or ""))
    if d[1] == selected then b:LockHighlight() else b:UnlockHighlight() end
  end
  list:SetHeight(math.max(shown * 18, 1))
  listScroll:UpdateScrollChildRect(); list:Hide(); list:Show() -- re-show forces the scroll child to redraw
  local names = {}
  for n in pairs(DB.chars) do names[#names + 1] = n end
  table.sort(names, function(a, b)
    local pa, pb = DB.chars[a].player, DB.chars[b].player
    if pa ~= pb then return pa < pb end
    return a < b
  end)
  local rows, needers, seen = {}, {}, {}
  local d, tracking = IS_DUNGEON[selected], next(DB.tracked) ~= nil
  levelCheck:SetChecked(DB.inRangeOnly)
  for _, n in ipairs(names) do
    local c = DB.chars[n]
    local hidden = (DB.inRangeOnly and (c.level < d[2] or c.level > d[3]))
      or (tracking and not DB.tracked[n] and c.player ~= DB.player) -- tracking only narrows down other people
    if not hidden then
      local killed, done, total = progress(c, selected)
      local count = total > 0 and (" %d/%d bosses"):format(killed, total) or ""
      rows[#rows + 1] = {char = n, text = ("%s - %s (%d %s)  %s"):format(c.player, n, c.level, c.class,
        done and ("|cff40ff40Done" .. count .. "|r") or killed > 0 and ("|cffffd100In progress" .. count .. "|r")
        or ("|cffff6060Needs it" .. count .. "|r"))}
      if not done and not seen[c.player] and c.player ~= DB.player then -- only others decide whether you can solo it
        seen[c.player] = true; needers[#needers + 1] = c.player
      end
    end
  end
  header:SetText(selected .. (tracking and "  |cff999999(tracked only)|r" or "") .. "\n" .. (#needers > 0 and ("|cffff6060Still needed by: " .. table.concat(needers, ", ") .. ". Ask before you solo it.|r")
    or "|cff40ff40Everyone has done it. Go solo.|r"))
  for i, r in ipairs(rows) do
    local row = rowText[i]
    if not row then
      row = CreateFrame("Frame", nil, bodyHost)
      row:SetPoint("TOPLEFT", 0, -(i - 1) * 14); row:SetSize(280, 14); row:EnableMouse(true)
      row:SetScript("OnEnter", showKills); row:SetScript("OnLeave", GameTooltip_Hide)
      row.fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      row.fs:SetAllPoints(); row.fs:SetJustifyH("LEFT"); row.fs:SetWordWrap(false)
      rowText[i] = row
    end
    row.char = r.char; row.fs:SetText(r.text); row:Show()
  end
  for i = #rows + 1, #rowText do rowText[i]:Hide() end
  bodyHost:SetHeight(math.max(#rows * 14, 1))
  bodyScroll:UpdateScrollChildRect(); bodyHost:Hide(); bodyHost:Show() -- the scroll frame doesn't redraw a changed child on its own
  markBtn:SetText(select(2, progress(mine, selected)) and "Unmark" or "Mark done")
  renderTrack(); renderRuns()
end

for i, d in ipairs(DUNGEONS) do
  local b = CreateFrame("Button", nil, list)
  b:SetSize(220, 18) -- positioned in render()
  b:SetNormalFontObject("GameFontHighlightSmall")
  b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
  b:SetText(d[1]) -- real label is set in render()
  local fs = b:GetFontString(); fs:ClearAllPoints(); fs:SetPoint("LEFT", 4, 0); fs:SetJustifyH("LEFT")
  b:SetScript("OnClick", function() selected = d[1]; render() end)
  buttons[i] = b
end

-- done = true marks, false unmarks.
local function setRun(dungeon, done)
  local c = DB.chars[me()]
  local old = c.runs[dungeon]
  local t = math.max(time(), old and math.abs(old) + 1 or 0) -- always newer than the last change, even within one second
  for _, k in pairs(c.bosses[dungeon] or {}) do t = math.max(t, k) end
  c.runs[dungeon] = done and t or -t
  sendChar(me())
  render()
end

local function setPlayer(name)
  DB.player = name
  for n in pairs(DB.mine) do -- rename every character on this account
    local c = DB.chars[n]
    if c then c.player = name; c.t = math.max(time(), c.t + 1) end
  end
  sendMine(); render()
  print("Lockout Board: your characters now show as " .. name .. ".")
end

local function forget(name)
  DB.chars[name], DB.mine[name], DB.tracked[name], DB.history[name] = nil, nil, nil, nil
  render()
  print("Lockout Board: forgot " .. name .. ". If they're someone else's, they come back the next time that player syncs.")
end

dungeonSearch:SetScript("OnTextChanged", render)
dungeonSearch:SetScript("OnEscapePressed", dungeonSearch.ClearFocus)
rangeBtn:SetScript("OnClick", function() showAll = not showAll; render() end)

-- Players panel: set your name, tick the other players' characters you want on the board (nobody ticked = everyone shows), forget old ones.
local track = CreateFrame("Frame", "LockoutBoardTrackFrame", frame, "BasicFrameTemplateWithInset")
track:SetSize(260, 440); track:SetPoint("TOPLEFT", frame, "TOPRIGHT", 2, 0); track:Hide()
local trackTitle = track:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
trackTitle:SetPoint("TOP", 0, -5); trackTitle:SetText("Players")
local nameBox = CreateFrame("EditBox", nil, track, "InputBoxTemplate")
nameBox:SetSize(140, 20); nameBox:SetPoint("TOPLEFT", 102, -32); nameBox:SetAutoFocus(false)
local nameLabel = track:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
nameLabel:SetPoint("RIGHT", nameBox, "LEFT", -8, 0); nameLabel:SetText("Your name:")
nameBox:SetScript("OnEnterPressed", function(self)
  local v = strtrim(self:GetText())
  if okText(v) and v ~= DB.player then setPlayer(v) end
  self:SetText(DB.player); self:ClearFocus()
end)
nameBox:SetScript("OnEscapePressed", function(self) self:SetText(DB.player); self:ClearFocus() end)
local search = CreateFrame("EditBox", nil, track, "InputBoxTemplate")
search:SetSize(220, 20); search:SetPoint("TOPLEFT", 22, -58); search:SetAutoFocus(false)
local searchHint = search:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
searchHint:SetPoint("LEFT", 2, 0); searchHint:SetText("Search by name")
local trackScroll = CreateFrame("ScrollFrame", nil, track, "UIPanelScrollFrameTemplate")
trackScroll:SetPoint("TOPLEFT", 12, -86); trackScroll:SetPoint("BOTTOMRIGHT", -32, 12)
local trackList = CreateFrame("Frame", nil, trackScroll)
trackList:SetSize(210, 1); trackScroll:SetScrollChild(trackList)
local trackRows = {}

function renderTrack()
  if not track:IsShown() then return end
  if not nameBox:HasFocus() then nameBox:SetText(DB.player) end
  local q = search:GetText():lower()
  searchHint:SetShown(q == "")
  local names = {}
  for n, c in pairs(DB.chars) do
    if c.player ~= DB.player and (n:lower():find(q, 1, true) or c.player:lower():find(q, 1, true)) then names[#names + 1] = n end
  end
  table.sort(names)
  for i, n in ipairs(names) do
    local row = trackRows[i]
    if not row then
      row = CreateFrame("CheckButton", nil, trackList, "UICheckButtonTemplate")
      row:SetSize(22, 22); row:SetPoint("TOPLEFT", 0, -(i - 1) * 22)
      row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      row.label:SetPoint("LEFT", row, "RIGHT", 2, 1); row.label:SetWidth(158); row.label:SetJustifyH("LEFT"); row.label:SetWordWrap(false)
      row:SetScript("OnClick", function(self) DB.tracked[self.name] = self:GetChecked() and true or nil; render() end)
      row.forget = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
      row.forget:SetSize(22, 18); row.forget:SetPoint("LEFT", row, "LEFT", 186, 0); row.forget:SetText("X")
      row.forget:SetScript("OnClick", function() forget(row.name) end)
      row.forget:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetText("Forget " .. row.name); GameTooltip:Show()
      end)
      row.forget:SetScript("OnLeave", GameTooltip_Hide)
      trackRows[i] = row
    end
    local c = DB.chars[n]
    row.name = n
    row.label:SetText(("%s |cff999999(%s, %d)|r"):format(n, c.player, c.level))
    row:SetChecked(DB.tracked[n] == true); row:Show()
  end
  for i = #names + 1, #trackRows do trackRows[i]:Hide() end
  trackList:SetHeight(math.max(#names * 22, 1))
  trackScroll:UpdateScrollChildRect(); trackList:Hide(); trackList:Show() -- same redraw fix as the board
end

search:SetScript("OnTextChanged", renderTrack)
search:SetScript("OnEscapePressed", search.ClearFocus)
track:SetScript("OnShow", renderTrack)
trackBtn:SetScript("OnClick", function() track:SetShown(not track:IsShown()) end)
-- Runs panel: this character's last runs of the selected dungeon, one line each. Clicking a run expands it: each boss
-- with when it died (time into the run), how long since the previous kill, and its drops, then the trash loot.
local runsFrame = CreateFrame("Frame", "LockoutBoardRunsFrame", frame, "BasicFrameTemplateWithInset")
runsFrame:SetSize(280, 440); runsFrame:SetPoint("TOPRIGHT", frame, "TOPLEFT", -2, 0); runsFrame:Hide()
local runsTitle = runsFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
runsTitle:SetPoint("TOP", 0, -5); runsTitle:SetWidth(240); runsTitle:SetWordWrap(false)
local runsScroll = CreateFrame("ScrollFrame", nil, runsFrame, "UIPanelScrollFrameTemplate")
runsScroll:SetPoint("TOPLEFT", 12, -32); runsScroll:SetPoint("BOTTOMRIGHT", -32, 12)
local runsList = CreateFrame("Frame", nil, runsScroll)
runsList:SetSize(236, 1); runsScroll:SetScrollChild(runsList)
local runLines = {}
local openRun = {} -- [dungeon] = the expanded run, false = all collapsed; unset = the newest is open

function renderRuns()
  if not runsFrame:IsShown() then return end
  runsTitle:SetText("Runs - " .. selected)
  local runs, lines = DB.history[me()] and DB.history[me()][selected] or {}, {}
  local open = openRun[selected]
  if open == nil then open = runs[1] end
  for _, r in ipairs(runs) do
    local order, drops = {}, 0
    for boss in pairs(r.kills) do order[#order + 1] = boss end
    table.sort(order, function(a, b) return r.kills[a] < r.kills[b] end)
    for _, items in pairs(r.loot or {}) do drops = drops + #items end
    lines[#lines + 1] = {run = r, text = ("%s %s  %s|cff999999%s|r"):format(r == open and "|cffffd100-|r" or "|cffffd100+|r",
      date("%b %d %H:%M", r.start), r.done and ("|cff40ff40cleared in " .. clock(r.done) .. "|r")
        or ("|cffffd100unfinished, %d kills|r"):format(#order), drops > 0 and ("  %d drops"):format(drops) or "")}
    if r == open then
      local prev = 0
      for _, boss in ipairs(order) do
        local t = r.kills[boss]
        lines[#lines + 1] = {text = ("    %s  %s |cff999999+%s|r"):format(clock(t), boss, clock(t - prev))}; prev = t
        for _, link in ipairs(r.loot and r.loot[boss] or {}) do lines[#lines + 1] = {text = "          " .. link} end
      end
      local rares = {}
      for name in pairs(r.rares or {}) do rares[#rares + 1] = name end
      table.sort(rares, function(a, b) return r.rares[a] < r.rares[b] end)
      if rares[1] then lines[#lines + 1] = {text = "    |cffa335eeRares|r"} end
      for _, name in ipairs(rares) do
        lines[#lines + 1] = {text = ("    %s  |cffa335ee%s|r"):format(clock(r.rares[name]), name)}
        for _, link in ipairs(r.loot and r.loot[name] or {}) do lines[#lines + 1] = {text = "          " .. link} end
      end
      if r.loot and r.loot[TRASH] then
        lines[#lines + 1] = {text = "    |cff999999Trash loot|r"}
        for _, link in ipairs(r.loot[TRASH]) do lines[#lines + 1] = {text = "          " .. link} end
      end
    end
  end
  if not runs[1] then lines = {{text = "|cff999999No runs here yet on this character.|r"}, {text = "|cff999999Kills are timed from when you zone in.|r"}} end
  for i, l in ipairs(lines) do
    local row = runLines[i]
    if not row then
      row = CreateFrame("Button", nil, runsList)
      row:SetPoint("TOPLEFT", 0, -(i - 1) * 14); row:SetSize(236, 14)
      row.fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      row.fs:SetAllPoints(); row.fs:SetJustifyH("LEFT"); row.fs:SetWordWrap(false)
      row:SetScript("OnClick", function(self) -- a run's line opens it, or closes it if it's the open one
        if not self.run then return end
        local cur = openRun[selected]
        if cur == nil then cur = (DB.history[me()][selected] or {})[1] end
        openRun[selected] = cur ~= self.run and self.run or false
        renderRuns()
      end)
      runLines[i] = row
    end
    row.run = l.run; row.fs:SetText(l.text); row:Show()
  end
  for i = #lines + 1, #runLines do runLines[i]:Hide() end
  runsList:SetHeight(math.max(#lines * 14, 1))
  runsScroll:UpdateScrollChildRect(); runsList:Hide(); runsList:Show() -- same redraw fix as the board
end

runsFrame:SetScript("OnShow", renderRuns)
runsBtn:SetScript("OnClick", function() runsFrame:SetShown(not runsFrame:IsShown()) end)
levelCheck:SetScript("OnClick", function(self) DB.inRangeOnly = self:GetChecked() and true or nil; render() end)

markBtn:SetScript("OnClick", function()
  setRun(selected, not select(2, progress(DB.chars[me()], selected)))
end)

frame:SetScript("OnShow", function()
  local here = dungeonFor((GetInstanceInfo()))
  if here then selected = here end
  if not selected then -- the first dungeon this character is still in range for
    local lvl = UnitLevel("player")
    for _, d in ipairs(DUNGEONS) do if lvl <= d[3] then selected = d[1]; break end end
    selected = selected or DUNGEONS[#DUNGEONS][1]
  end
  render()
end)

-- Network input from other players: check every field before it touches the saved data.
local lastReply, heard = {}, {}

local function onMessage(msg, channel, sender)
  if Ambiguate(sender, "none") == me() or sender:gsub("%-", " ") == me() then return end
  if not heard[sender] then heard[sender] = true; print("Lockout Board: receiving data from " .. sender .. " (" .. channel .. ").") end
  local f = {strsplit("\t", msg)}
  local name = f[2]
  if f[1] == "H" then
    if GetTime() - (lastReply[channel] or -60) > 30 then lastReply[channel] = GetTime(); sendMine({channel}) end
    return
  end
  if not okText(name) or DB.mine[name] then return end -- nobody else may edit this account's characters
  local changed = false
  if f[1] == "C" and #f == 8 then
    local level, t = tonumber(f[7]), tonumber(f[8])
    if okText(f[3]) and okText(f[4]) and okText(f[5]) and okText(f[6]) and level and level >= 1 and level <= 60 and t then
      changed = mergeChar(DB, name, {player = f[3], class = f[4], race = f[5], faction = f[6], level = math.floor(level), t = t})
    end
  elseif f[1] == "B" and IS_DUNGEON[f[3]] then
    for i = 4, #f do
      local boss, t = f[i]:match("^(.+)=(%d+)$")
      if okText(boss) and tonumber(t) then changed = mergeBoss(DB, name, f[3], boss, tonumber(t)) or changed end
    end
  elseif f[1] == "R" then
    for i = 3, #f do
      local d, t = f[i]:match("^(.-)=(%-?%d+)$")
      if IS_DUNGEON[d] and tonumber(t) then changed = mergeRun(DB, name, d, tonumber(t)) or changed end
    end
  end
  if changed then render() end
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_LEVEL_UP")
frame:RegisterEvent("GROUP_JOINED")
frame:RegisterEvent("CHAT_MSG_ADDON")
frame:RegisterEvent("ENCOUNTER_END")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("LOOT_OPENED")
frame:RegisterEvent("ENCOUNTER_START")
frame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
local entered -- when we last zoned into a listed dungeon: the run timer's start
-- Loot is sorted by corpse: the boss1-5 units of a fight are that boss's corpses, everything else is trash.
-- Forever blocks the combat log for addons, so the boss units are the only way to tell which corpse is a boss.
local function plain(v) return v and not (issecretvalue and issecretvalue(v)) and v or nil end -- Midnight rules: GUIDs may be secret
local fightGUIDs = {} -- [guid] = true for the boss units seen this fight
local function grabBossUnits() for i = 1, 5 do local g = plain(UnitGUID("boss" .. i)); if g then fightGUIDs[g] = true end end end
local bossCorpse = {} -- [guid] = {run, boss}
local awaiting -- {run, boss, t}: a kill whose boss units we never saw; the next unknown corpse looted is the boss
-- Loot and rares from before the wing is known (a shared-name instance, no boss down yet):
-- {dungeon = instance name, items = {{key, link}}, rares = {[name] = time}}
local pending = {}
local function myRuns(d)
  local mine = DB.history[me()] or {}; DB.history[me()] = mine
  mine[d] = mine[d] or {}
  return mine[d]
end
-- A looted corpse is a rare if it's your target or under the mouse and the game marks it rare or skull-level.
local function rareName(guid)
  for _, unit in ipairs({"target", "mouseover"}) do
    if guid == plain(UnitGUID(unit)) then
      local c = plain(UnitClassification(unit))
      if c == "rare" or c == "rareelite" or c == "worldboss" or plain(UnitLevel(unit)) == -1 then return plain(UnitName(unit)) end
      return
    end
  end
end
frame:SetScript("OnEvent", function(_, event, ...)
  if event == "PLAYER_LOGIN" then
    LockoutBoardDB = LockoutBoardDB or {}
    DB = LockoutBoardDB
    DB.chars, DB.mine, DB.tracked, DB.history = DB.chars or {}, DB.mine or {}, DB.tracked or {}, DB.history or {}
    DB.player = DB.player or me()
    for _, c in pairs(DB.chars) do c.bosses = c.bosses or {} end -- saved before boss tracking existed
    local first = UnitName("player") -- older versions saved characters under the first name only: move that record
    if first ~= me() and DB.mine[first] and DB.chars[first] then
      DB.chars[me()] = DB.chars[me()] or DB.chars[first]
      DB.chars[first], DB.mine[first] = nil, nil
    end
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    refreshMe()
    C_Timer.After(10, function() sendMine(); send("H") end) -- the guild channel isn't ready right at login
  elseif event == "PLAYER_LEVEL_UP" then
    if refreshMe((...)) then sendChar(me()); render() end
  elseif event == "GROUP_JOINED" then
    local chs = {groupChannel()}
    if chs[1] then sendMine(chs); send("H", chs) end
  elseif event == "ENCOUNTER_END" then -- record every boss killed inside a listed dungeon
    local _, boss, _, _, success = ...
    local inside = GetInstanceInfo()
    local d = okText(boss) and dungeonFor(inside, boss)
    if success == 1 and d and mergeBoss(DB, me(), d, boss, time()) then
      local run = addKill(myRuns(d), d, boss, time(), entered)
      grabBossUnits()
      awaiting = not next(fightGUIDs) and {run = run, boss = boss, t = GetTime()} or nil
      for g in pairs(fightGUIDs) do bossCorpse[g] = {run = run, boss = boss} end
      if pending.dungeon == inside then
        for name, t in pairs(pending.rares) do addRare(myRuns(d), name, t, entered) end
        for _, it in ipairs(pending.items) do addLoot(run, it[1], it[2]) end
      end
      pending = {}
      sendChar(me()); render()
      local killed, _, total = progress(DB.chars[me()], d)
      print(("Lockout Board: %s down in %s at %s (%d of %d bosses)."):format(boss, d, clock(run.kills[boss]), killed, total))
      if run.done then print(("Lockout Board: %s cleared in %s."):format(d, clock(run.done))) end
    elseif success == 1 and okText(boss) and select(2, GetInstanceInfo()) == "party" and not d then
      -- say so instead of dropping it silently, so a new or renamed dungeon gets noticed
      print(("Lockout Board: %s died in %s, which isn't on the dungeon list, so it wasn't recorded."):format(boss, inside))
    end
    fightGUIDs = {}
  elseif event == "LOOT_OPENED" then
    local inside, kind = GetInstanceInfo()
    if kind == "party" then
      local d = dungeonFor(inside) -- nil before the first boss in a shared-name instance: things wait in pending
      local runs = d and DB.history[me()] and DB.history[me()][d] or {}
      local live = runs[1] and not runs[1].done and time() - runs[1].start <= 3 * 3600 and runs[1] -- same rule as addKill
      local function hold(key, link)
        if pending.dungeon ~= inside then pending = {dungeon = inside, items = {}, rares = {}} end
        if link then pending.items[#pending.items + 1] = {key, link} else pending.rares[key] = pending.rares[key] or time() end
      end
      for i = 1, GetNumLootItems() do
        local link, quality = GetLootSlotLink(i), select(5, GetLootSlotInfo(i))
        local guid = plain(GetLootSourceInfo(i))
        local corpse = guid and bossCorpse[guid]
        if guid and not corpse and awaiting and GetTime() - awaiting.t < 120 then
          bossCorpse[guid], awaiting = awaiting, nil; corpse = bossCorpse[guid]
        end
        local rare = guid and not corpse and rareName(guid)
        local rareRun = rare and d and addRare(myRuns(d), rare, time(), entered)
        if rare and not d then hold(rare) end
        if link and quality and quality >= 2 then -- greys and whites aren't worth listing
          if corpse then addLoot(corpse.run, corpse.boss, link)
          elseif rareRun then addLoot(rareRun, rare, link)
          elseif rare then hold(rare, link)
          elseif live then addLoot(live, TRASH, link)
          else hold(TRASH, link) end
        end
      end
      render()
    end
  elseif event == "ENCOUNTER_START" or event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
    grabBossUnits()
  elseif event == "PLAYER_ENTERING_WORLD" then
    wing = {}
    if select(2, GetInstanceInfo()) == "party" then entered = time() end
  elseif event == "CHAT_MSG_ADDON" then
    local prefix, msg, channel, sender = ...
    if prefix == PREFIX and DB then onMessage(msg, channel, sender) end
  end
end)

SLASH_LOCKOUTBOARD1, SLASH_LOCKOUTBOARD2 = "/lockout", "/lob"
SlashCmdList.LOCKOUTBOARD = function(input)
  local cmd, arg = input:match("^(%S*)%s*(.-)%s*$")
  if cmd == "player" and okText(arg) then
    setPlayer(arg)
  elseif cmd == "forget" and DB.chars[arg] and arg ~= me() then -- the board needs the logged-in character
    forget(arg)
  elseif cmd == "sync" then
    sendMine(); send("H")
    print("Lockout Board: sending to " .. table.concat(groupChannels(), ", ") .. " and asking everyone for their data.")
  elseif cmd == "" then
    frame:SetShown(not frame:IsShown())
  else
    print("Lockout Board: /lob opens the board · /lob player <your name> · /lob forget <character> · /lob sync")
  end
end
