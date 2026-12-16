# waylog

A music diary inspired by Letterboxd's logging, discovery and community experience, with a dark Spotify-inspired visual direction.

## Run locally
```bash
npm install
cp .env.example .env
npm run dev
```

The app runs in demo mode without Supabase credentials. Add your Supabase Project URL and anon/public key to `.env` to enable authentication.

## Supabase
1. Create a Supabase project.
2. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in `.env`.
3. Add your local/deployed URLs in Authentication → URL Configuration.
4. Run `supabase/schema.sql` in the SQL Editor.

Never expose a Supabase service-role key in frontend code.

## Current foundation
- Music diary/discovery home page
- Album cards, ratings, likes, saves and detail view
- Search and responsive navigation
- Supabase email sign-in/sign-up wiring
- Database schema with profile, diary and likes tables

The catalogue and diary actions currently use sample data. A music metadata provider and persistent user actions can be connected in the next iteration.