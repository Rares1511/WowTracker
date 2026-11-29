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
