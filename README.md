# Dungeon Lockout Board

A single page where your group registers characters and logs dungeon runs, then checks who still needs a dungeon before someone solos it.

GitHub Pages only serves static files and can't save anything, so the shared data lives in a free Supabase database.

## Setup (about 10 minutes)

1. **Database:** create a free project at https://supabase.com. Open **SQL Editor**, paste `setup.sql` and click **Run**.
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
- Dungeons, classes and factions come from WoW Forever (launch, Nov 2026). When new dungeons release, add them to the `DUNGEONS` list in `index.html`.
- Free Supabase projects pause after a week with no visits. Open the dashboard and restore the project if the page stops loading.
