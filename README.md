# Dungeon Lockout Board

A single page where your group registers characters and logs dungeon runs, then checks who still needs a dungeon before someone solos it.

GitHub Pages only serves static files and can't save anything, so the shared data lives in a free Supabase database.

## Setup (about 10 minutes)

1. **Database:** create a free project at https://supabase.com. Open **SQL Editor**, run the files in order: `tables_00.sql`, `values_00.sql`, then any later `tables_xx` / `values_xx` files by number.
2. **Connect the page:** in Supabase open **Project Settings → API**. Copy the **Project URL** and the **anon / publishable** key into the two lines near the bottom of `index.html`:
   ```js
   const SUPABASE_URL = "https://xxxx.supabase.co";
   const SUPABASE_KEY = "your-anon-or-publishable-key";
   ```
   Never use the `service_role` / secret key here. The page is public.
3. **Publish:** push this folder to a GitHub repo. Open **Settings → Pages**, choose **Deploy from a branch**, pick `main` and `/ (root)`, then save. The site will be at `https://<your-username>.github.io/<repo>/`.
4. Send the link to your friends.

## Notes

- Anyone with the link can add or delete entries. That's fine for a friend group, but keep the link inside the group.
- Dungeons, classes, factions and races live in Supabase tables. For a change (e.g. a new dungeon), add the next numbered file: `values_01.sql` for new rows (`insert into dungeons values (...);`), `tables_01.sql` for structure changes. Run it once in SQL Editor. The page shows it on the next reload.
- Free Supabase projects pause after a week with no visits. Open the dashboard and restore the project if the page stops loading.

## In-game addon

`addon/LockoutBoard` does the same job inside WoW, without the website. Each player's addon records that account's characters, picking up level, class, race and faction by itself. It shares them over guild chat, and over party/raid chat when you're grouped. Everyone keeps a copy, so the board also shows people who are offline.

1. Copy the `LockoutBoard` folder into `<WoW folder>/Interface/AddOns/` (the exact game-version subfolder depends on your install). Every friend who wants it needs it too.
2. In game: `/lob` opens the board. Pick a dungeon on the left to see who still needs it. **Mark done for me** logs your run.
3. `/lob player <your name>` groups all your alts under one name, like the Player field on the page.

Notes:
- Killing any boss inside a listed dungeon marks it done by itself. Runs from before you installed the addon can't be detected (the game keeps no dungeon history), so mark those by hand.
- The addon and the website don't share data. Addons can't go online, so runs already logged on the page have to be marked again in game.
- Friends outside your guild only sync while you're in a group with them.
- New dungeons: add them to the `DUNGEONS` list at the top of `LockoutBoard.lua` and to SQL. Everyone needs the updated file.

### Releasing to CurseForge

Push a tag, e.g. `git tag v1.1 && git push origin v1.1`. The `Release to CurseForge` workflow zips `addon/LockoutBoard` and uploads it, and players update from the CurseForge app. It needs the repo secret `CF_API_KEY` (CurseForge API token) and the repo variable `CF_PROJECT_ID`, both under Settings → Secrets and variables → Actions.
