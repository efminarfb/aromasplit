# Aromasplit — Cloudflare Workers / Pages-compatible Next.js project

This is the original Aromasplit Next.js storefront starter, adapted to deploy on
Cloudflare using the OpenNext Cloudflare adapter. It is **not** a replacement
static HTML site.

## Requirements

- Node.js 20. (Use a current Node 20 or 22 release.)
- A Cloudflare account.
- npm.

## Install and run locally

```bash
npm install
npm run dev
```

## Test the Cloudflare build locally

```bash
npm run cf:preview
```

This builds the Next.js app with OpenNext and starts the Cloudflare Workers
local preview through Wrangler.

## Deploy to Cloudflare

1. Extract this project ZIP.
2. Open a terminal in the `aromasplit` folder.
3. Run `npm install`.
4. Authenticate Wrangler: `npx wrangler login`.
5. Run `npm run cf:deploy`.
6. Follow Wrangler's prompts if it asks to create or configure the Worker.

The Worker name is `aromasplit`. The `wrangler.jsonc` file points to the
OpenNext output and includes the self-reference service binding used by
OpenNext.

## Supabase configuration

Set public build/runtime variables in the Cloudflare Worker settings as
appropriate for your deployment:

- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`

Add the service role key only as a Worker secret, never as a public variable:

```bash
npx wrangler secret put SUPABASE_SERVICE_ROLE_KEY
```

The app currently contains sample catalogue data and browser-local cart state.
The Supabase schema is included as a foundation, but the app does not yet have
production order creation, inventory management, payment processing, or a
connected newsletter service. Do not treat the demo checkout as a live payment
flow.

## Cloudflare note

This package uses the Cloudflare Workers deployment path via OpenNext. Do not
upload the raw source folder as a static Pages site: Next.js server features
need the Worker build. Use `npm run cf:deploy` (or the Cloudflare Workers
deployment flow configured for this project).
