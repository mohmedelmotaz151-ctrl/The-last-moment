# LAST EXIT — Sketchfab OAuth backend

This is a separate server-side OAuth service stored alongside the Godot project. Deploy **this folder** as the Vercel project's Root Directory; do not change the Godot project or Android build workflow.

## Endpoints

- `GET /api/sketchfab/login` — creates a signed, one-time OAuth state cookie and redirects to Sketchfab.
- `GET /api/sketchfab/callback` — validates state, exchanges the authorization code server-side, encrypts the token, and stores it in Upstash Redis.
- `GET /api/sketchfab/status` — reports connection status only; never returns credentials.
- `POST /api/sketchfab/disconnect` — removes the saved token; requires the `x-admin-action-secret` header.

## Deploy on Vercel

1. Import `mohmedelmotaz151-ctrl/The-last-moment` into Vercel.
2. Set **Root Directory** to `backend`.
3. Use Node.js 20 or newer.
4. Add an Upstash Redis database through the Vercel Marketplace and make sure `UPSTASH_REDIS_REST_URL` and `UPSTASH_REDIS_REST_TOKEN` are available to this project.
5. Add the environment variables listed in `.env.example`.
6. Generate independent random values for `OAUTH_STATE_SECRET` and `ADMIN_ACTION_SECRET`. Set `TOKEN_ENCRYPTION_KEY` to exactly 64 hexadecimal characters (32 random bytes).
7. Deploy. The callback URL will be:
   `https://YOUR-VERCEL-PROJECT.vercel.app/api/sketchfab/callback`
8. Ask Sketchfab Developer Support to register the application with this exact callback URL and the **Authorization Code** grant type.
9. Add the Client ID and Client Secret supplied by Sketchfab to Vercel environment variables, then redeploy.

## Important security notes

- Never put the Sketchfab Client Secret, access token, refresh token, or encryption keys in Godot resources, Android assets, GitHub commits, or client-side JavaScript.
- Keep this service private to the game's administrator. Do not expose token retrieval endpoints.
- The callback URI entered in Sketchfab must exactly match `SKETCHFAB_REDIRECT_URI`, including path and trailing slash behavior.
- Sketchfab access tokens expire. This initial implementation stores the refresh token if Sketchfab returns one; refresh handling and the authenticated asset-search/download proxy should be added as the next backend phase.
- Only import/download models that Sketchfab marks as downloadable and whose license permits the intended use. Preserve creator attribution and license metadata.

## Local setup

Copy `.env.example` to `.env.local`, fill in credentials, and run with Vercel CLI from this directory. Do not commit the real environment file.
