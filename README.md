# Lockout Board

Check who in your guild or group still needs a dungeon before you solo it.

`addon/LockoutBoard` is a WoW addon. Each player's addon records that account's characters, picking up level, class, race and faction by itself. It shares them over guild chat, and over party/raid chat when you're grouped. Everyone keeps a copy, so the board also shows people who are offline.

1. Copy the `LockoutBoard` folder into `<WoW folder>/Interface/AddOns/` (the exact game-version subfolder depends on your install). Every friend who wants it needs it too.
2. In game: `/lob` opens the board. Pick a dungeon on the left to see who still needs it. Like the Dungeon Finder, the list only shows dungeons in your level range; **Show all ranges** shows every dungeon. **Mark done** logs a run by hand.
3. `/lob player <your name>` groups all your alts under one name, so friends see who they belong to.

Notes:
- Every boss you kill inside a listed dungeon is recorded and shared. The board shows each character's progress (e.g. *In progress 3/7 bosses*), and a dungeon is done once every boss on its list is dead. Hover over a character to see which bosses they've killed (green) and which are left (grey).
- Runs from before you installed the addon can't be detected (the game keeps no dungeon history), so mark those by hand.
- Friends outside your guild only sync while you're in a group with them.
- New dungeons: add them to the `DUNGEONS` list at the top of `LockoutBoard.lua`, and their bosses to `BOSSES` right below it (the names `ENCOUNTER_END` reports). Everyone needs the updated file.

See [CHANGELOG.md](CHANGELOG.md) for what changed in each version.

## Releasing to CurseForge

Add a `## vX.Y` section to `CHANGELOG.md`, then push a matching tag, e.g. `git tag v1.4 && git push origin v1.4`. The `Release to CurseForge` workflow zips `addon/LockoutBoard` and uploads it with that changelog section, and players update from the CurseForge app. It needs the repo secret `CF_API_KEY` (CurseForge API token) and the repo variable `CF_PROJECT_ID`, both under Settings → Secrets and variables → Actions.
