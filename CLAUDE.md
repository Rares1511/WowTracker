# LockoutBoard

A WoW: Forever addon (Interface 16001) that shows who in your guild or group still needs a dungeon, tracks boss kills,
and keeps your last 5 runs per dungeon with kill times, boss/rare/trash loot. All code is in
`addon/LockoutBoard/LockoutBoard.lua`; there is no website any more.

## After every addon change

1. Syntax check (no `lua` binary on this machine; use nvim's LuaJIT):
   `nvim -l <script>` with `assert(loadfile("addon/LockoutBoard/LockoutBoard.lua"))`.
2. Run the self-checks: everything above the `-- Sending` line is pure logic with asserts; run that part alone with `nvim -l`.
3. Rebuild the zip: `cd addon && rm LockoutBoard.zip && zip -qr LockoutBoard.zip LockoutBoard`.
4. Copy to the game so the user can `/reload`:
   `/mnt/ssd2/.prefix/Battlenet/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/LockoutBoard/`
   (`.lua` and `.toc`; `diff -r` it against `addon/LockoutBoard` after).

Saved data, for debugging what the addon recorded:
`.../_forever_/WTF/Account/442625795#1/SavedVariables/LockoutBoard.lua`.

## Releasing

Push a tag `vX.Y`; `.github/workflows/curseforge.yml` uploads to CurseForge and needs a `## vX.Y` section in `CHANGELOG.md`.

## WoW: Forever rules that already bit us

- It runs the modern (Midnight 12.x) addon API with its restrictions, not the Classic one.
- No combat log for addons: registering `COMBAT_LOG_EVENT_UNFILTERED` errors. Boss corpses are found via the
  `boss1`-`boss5` unit GUIDs instead.
- Values can be "secret" (`issecretvalue`); guard GUIDs, names and levels before comparing or using them as keys.
- `SendAddonMessage` returns 11 (`AddOnMessageLockdown`) in combat/boss fights in instances; the queue retries.
- `GetInstanceInfo()` can return one name for several listed wings (Scarlet Monastery), so kills are placed by boss name.
- Boss names in `BOSSES` must be exactly what `ENCOUNTER_END` reports. Rares don't fire it; they're detected at loot time.
- A boss killed in game that isn't on its list shows in white in the hover tooltip; add it to `BOSSES` in kill order.
- Unconfirmed: whether Ancient Stone Keeper (Uldaman), Atal'ai Defenders and Hazzas (Sunken Temple) and Ribbly
  Screwspigot (BRD) are optional, which would keep a full clear from reaching Done; and the names of Phalanx, Magmus
  and Emperor Dagran Thaurissan (never killed yet).
