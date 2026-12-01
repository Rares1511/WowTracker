-- Lockout Board: check who in your guild or group still needs a dungeon before you solo it.
-- Each player's addon owns that account's characters and shares them over GUILD and PARTY/RAID addon messages.
-- Everyone keeps a copy of what they've received, so the board also shows people who are offline.
local PREFIX = "LockoutBoard"

-- name, min level, max level, new in Forever. Add new dungeons here.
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
local IS_DUNGEON = {}
for _, d in ipairs(DUNGEONS) do IS_DUNGEON[d[1]] = d end

-- DB.chars[name] = {player, class, race, faction, level, t = last change, runs = {[dungeon] = t}}
-- A run's t is positive when it's done and negative when it was unmarked. The larger |t| wins, so unmarks also spread.
local DB
local function me() return GetUnitName("player", true) end -- WoW Forever: "First Last"; UnitName alone gives only the first name
local function okText(s) return s and #s > 0 and #s <= 48 and not s:find("|", 1, true) end

local function mergeChar(db, name, info)
  local c = db.chars[name]
  if c and c.t >= info.t then return false end
  info.runs = c and c.runs or {}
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

do -- self-check for the merge rules
  local db = {chars = {}}
  assert(mergeChar(db, "A", {t = 5, level = 10}))
  assert(mergeRun(db, "A", "Deadmines", 6))
  assert(not mergeChar(db, "A", {t = 4, level = 9}), "older record must lose")
  assert(mergeChar(db, "A", {t = 7, level = 11}) and db.chars.A.runs.Deadmines == 6, "runs must survive a newer record")
  assert(mergeRun(db, "A", "Deadmines", -8) and not mergeRun(db, "A", "Deadmines", 7), "a newer unmark must win")
  assert(not mergeRun(db, "B", "Deadmines", 9), "unknown character must be ignored")
end

-- Sending. shortcut: 1 message/sec stays under the client's addon-message throttle; a big guild takes a minute to sync.
local queue = {}
C_Timer.NewTicker(1, function()
  local m = table.remove(queue, 1)
  if not m then return end
  local r = C_ChatInfo.SendAddonMessage(PREFIX, m[1], m[2])
  if r == false or (type(r) == "number" and r ~= 0) then -- older clients return a boolean, newer a result code (0 = sent)
    print(("Lockout Board: the game refused a %s message (code %s)."):format(m[2], tostring(r)))
  end
end)

local function groupChannels()
  local chs = {}
  if IsInGuild() then chs[#chs + 1] = "GUILD" end
  if IsInRaid() then chs[#chs + 1] = "RAID" elseif IsInGroup() then chs[#chs + 1] = "PARTY" end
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
listScroll:SetPoint("TOPLEFT", 12, -32); listScroll:SetPoint("BOTTOMLEFT", 12, 40); listScroll:SetWidth(220)
local list = CreateFrame("Frame", nil, listScroll)
list:SetSize(220, #DUNGEONS * 18); listScroll:SetScrollChild(list)

local header = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
header:SetPoint("TOPLEFT", 262, -34); header:SetWidth(300); header:SetJustifyH("LEFT")

local bodyScroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
bodyScroll:SetPoint("TOPLEFT", 262, -90); bodyScroll:SetPoint("BOTTOMRIGHT", -32, 44)
local bodyHost = CreateFrame("Frame", nil, bodyScroll)
bodyHost:SetSize(280, 1); bodyScroll:SetScrollChild(bodyHost)
local rowText = {} -- one line per character: a single multi-line string only drew its first line

local markBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
markBtn:SetSize(170, 22); markBtn:SetPoint("BOTTOMRIGHT", -12, 12)

-- Like the Dungeon Finder: only dungeons in your level range, unless "Show all ranges" is on.
local showAll = false
local rangeBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
rangeBtn:SetSize(150, 22); rangeBtn:SetPoint("BOTTOMLEFT", 12, 12)

local levelCheck = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
levelCheck:SetSize(24, 24); levelCheck:SetPoint("BOTTOMLEFT", 170, 11)
local levelLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
levelLabel:SetPoint("LEFT", levelCheck, "RIGHT", 0, 1); levelLabel:SetText("Only levels in range")

local trackBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
trackBtn:SetSize(80, 22); trackBtn:SetPoint("BOTTOMRIGHT", -190, 12); trackBtn:SetText("Players...")

local buttons = {}
local renderTrack -- the tracking panel, defined below
local function render()
  if not frame:IsShown() then return end
  local myRuns, lvl, shown = DB.chars[me()].runs, DB.chars[me()].level, 0
  rangeBtn:SetText(showAll and "Show my range" or "Show all ranges")
  for i, b in ipairs(buttons) do
    local d, t = DUNGEONS[i], myRuns[DUNGEONS[i][1]]
    local visible = showAll or (lvl >= d[2] and lvl <= d[3])
    b:SetShown(visible)
    if visible then b:SetPoint("TOPLEFT", 0, -shown * 18); shown = shown + 1 end
    b:SetText(("%s%d-%d  %s%s"):format((t and t > 0) and "|TInterface\\RaidFrame\\ReadyCheck-Ready:12|t " or "", d[2], d[3], d[1], d[4] and " |cffffd100New|r" or ""))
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
      local t = c.runs[selected]
      local done = t and t > 0
      rows[#rows + 1] = ("%s - %s (%d %s)  %s"):format(c.player, n, c.level, c.class,
        done and ("|cff40ff40Done " .. date("%Y-%m-%d", t) .. "|r") or "|cffff6060Needs it|r")
      if not done and not seen[c.player] and c.player ~= DB.player then -- only others decide whether you can solo it
        seen[c.player] = true; needers[#needers + 1] = c.player
      end
    end
  end
  header:SetText(selected .. (tracking and "  |cff999999(tracked only)|r" or "") .. "\n" .. (#needers > 0 and ("|cffff6060Still needed by: " .. table.concat(needers, ", ") .. ". Ask before you solo it.|r")
    or "|cff40ff40Everyone has done it. Go solo.|r"))
  for i, r in ipairs(rows) do
    local fs = rowText[i]
    if not fs then
      fs = bodyHost:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      fs:SetPoint("TOPLEFT", 0, -(i - 1) * 14); fs:SetWidth(280); fs:SetJustifyH("LEFT"); fs:SetWordWrap(false)
      rowText[i] = fs
    end
    fs:SetText(r); fs:Show()
  end
  for i = #rows + 1, #rowText do rowText[i]:Hide() end
  bodyHost:SetHeight(math.max(#rows * 14, 1))
  bodyScroll:UpdateScrollChildRect(); bodyHost:Hide(); bodyHost:Show() -- the scroll frame doesn't redraw a changed child on its own
  local t = DB.chars[me()].runs[selected]
  markBtn:SetText((t and t > 0) and "Unmark" or "Mark done")
  renderTrack()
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
  DB.chars[name], DB.mine[name], DB.tracked[name] = nil, nil, nil
  render()
  print("Lockout Board: forgot " .. name .. ". If they're someone else's, they come back the next time that player syncs.")
end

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
levelCheck:SetScript("OnClick", function(self) DB.inRangeOnly = self:GetChecked() and true or nil; render() end)

markBtn:SetScript("OnClick", function()
  local old = DB.chars[me()].runs[selected]
  setRun(selected, not (old and old > 0))
end)

frame:SetScript("OnShow", function()
  local inside = GetInstanceInfo()
  if IS_DUNGEON[inside] then selected = inside end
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
frame:SetScript("OnEvent", function(_, event, ...)
  if event == "PLAYER_LOGIN" then
    LockoutBoardDB = LockoutBoardDB or {}
    DB = LockoutBoardDB
    DB.chars, DB.mine, DB.tracked = DB.chars or {}, DB.mine or {}, DB.tracked or {}
    DB.player = DB.player or me()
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
    local chs = {IsInRaid() and "RAID" or "PARTY"}
    sendMine(chs); send("H", chs)
  elseif event == "ENCOUNTER_END" then -- any boss kill inside a listed dungeon counts as a run
    local success = select(5, ...)
    local inside = GetInstanceInfo()
    local old = IS_DUNGEON[inside] and DB.chars[me()].runs[inside]
    if success == 1 and IS_DUNGEON[inside] and not (old and old > 0) then
      setRun(inside, true)
      print("Lockout Board: marked " .. inside .. " done for " .. me() .. ".")
    end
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
