# Lockout Board

Check who in your guild or group still needs a dungeon before you solo it.

`addon/LockoutBoard` is a WoW addon. Each player's addon records that account's characters, picking up level, class, race and faction by itself. It shares them over guild chat, and over party/raid chat when you're grouped. Everyone keeps a copy, so the board also shows people who are offline.

1. Copy the `LockoutBoard` folder into `<WoW folder>/Interface/AddOns/` (the exact game-version subfolder depends on your install). Every friend who wants it needs it too.
2. In game: `/lob` opens the board. Pick a dungeon on the left to see who still needs it. Like the Dungeon Finder, the list only shows dungeons in your level range; **Show all ranges** shows every dungeon. **Mark done for me** logs your run.
3. `/lob player <your name>` groups all your alts under one name, so friends see who they belong to.

Notes:
- Killing any boss inside a listed dungeon marks it done by itself. Runs from before you installed the addon can't be detected (the game keeps no dungeon history), so mark those by hand.
- Friends outside your guild only sync while you're in a group with them.
- New dungeons: add them to the `DUNGEONS` list at the top of `LockoutBoard.lua`. Everyone needs the updated file.

## Releasing to CurseForge

Push a tag, e.g. `git tag v1.1 && git push origin v1.1`. The `Release to CurseForge` workflow zips `addon/LockoutBoard` and uploads it, and players update from the CurseForge app. It needs the repo secret `CF_API_KEY` (CurseForge API token) and the repo variable `CF_PROJECT_ID`, both under Settings → Secrets and variables → Actions.
