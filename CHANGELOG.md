# Changelog

## v1.4.1

*Released 2026-12-05*

### Fixed
- *"The game refused a PARTY message (code 5)"* spam in chat. Dungeon Finder groups now sync over the instance channel, the only one the game allows there, and messages left over after you leave a group or guild are dropped quietly.

## v1.4

*Released 2026-12-04*

### Added
- **Run history.** Your last 5 runs of every dungeon are saved per character. Each run shows when every boss died, timed from when you entered the dungeon, how long it took since the previous kill, and the total time once you clear it.
- **Runs panel.** Click **Runs...** on the board to see your runs of the selected dungeon, one line each with its date, clear time and number of drops. Click a run to open it; the newest is open by default.
- **Loot tracking.** Green-or-better items are saved with the run under the boss that dropped them. Everything else goes into a **Trash loot** list for that run.
- **Rares.** Rares and skull-level mobs you loot get their own **Rares** section in the run, with their kill time and drops. They never count as bosses, so they don't change your progress.
- **Dungeon search.** A search box above the dungeon list finds dungeons by name or by any of their bosses, for example *whitemane* finds Scarlet Cathedral. Searching shows every level range.
- **More bosses:** Deathless Guardians (The Drowned City), The Lost Dwarves (Uldaman), Avatar of Hakkar (Sunken Temple), and Ring of Law, The Vault and Ribbly Screwspigot (Blackrock Depths).
- Kill messages show the run time, for example *Revelosh down in Uldaman at 4:12 (1 of 8 bosses)*, and a clear prints your total time.
- A chat message if a boss dies in a dungeon the addon doesn't know, instead of nothing.

### Changed
- Hovering one of your characters also shows the latest run's kill times, its rares and the recent runs.
- In Blackrock Depths, **The Seven** replaces Doom'rel, the name the game actually uses for that fight.

### Fixed
- Boss kills in the Scarlet Monastery wings were never recorded, because the game uses one name for all four wings. Kills are now placed in the right wing by the boss's name.
- Krol'dok Stronghold: Handler Ashka and Overseer Mugg had the wrong names, so the dungeon could never reach Done. Kills you already made now count.
- *"The game refused a GUILD message (code 11)"* during boss fights. The game blocks addon messages in combat inside instances; they now wait and send once the fight is over.

*Run history and loot are saved only on your computer; your guild and group still see your boss progress as before.*

## v1.3

*Released 2026-12-02*

### Added
- **Boss progress.** Every boss you kill in a dungeon is recorded and shared with your guild and group. The board shows each character's progress, for example *In progress 3/7 bosses*, and a dungeon counts as **Done** once all its bosses are dead.
- **Boss lists for every dungeon.** All 35 dungeons, the new WoW Forever ones included, know their bosses, so the count is right from the first kill. Rare, summoned and faction-only bosses are left out, so a normal clear reaches Done.
- **Hover a player to see their bosses.** Killed bosses show in green, the ones still alive in grey, and any extra bosses they killed there in white.
- **Kill messages.** Each boss kill prints a line in chat, for example *Rhahk'Zor down in Deadmines (1 of 7 bosses)*.

### Changed
- Killing one boss no longer marks the whole dungeon done; it takes every boss on the list, or a click on *Mark done*. Dungeons you already marked done stay done.

## v1.2

*Released 2026-12-01*

### Added
- Set your name and forget characters from the Players panel.

### Changed
- The dungeon list shows only dungeons in your level range, with *Show all ranges* to see every one.

## v1.0

*Released 2026-11-30*

- First release of Lockout Board.
