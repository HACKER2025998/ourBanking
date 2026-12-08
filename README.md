# Tandem — Save together

A responsive installable PWA in English and French for two people to keep a shared cash-savings journal. It includes email accounts, one private two-member savings space, live updates, per-member contribution totals, editable and removable transactions, XOF/EUR display, weekly calendar, project wallets and goals, expenses, transfers, and planned purchases. Goals track a target against one person’s available savings or both accounts together; projects are separate wallets that can receive direct contributions or transfers from shared savings.

## Connect the live backend

Tandem uses Supabase Auth and a small PostgreSQL schema. The SQL migration creates the tables, invite flow, two-member limit, and row-level security. Each signed-in user may belong to one savings space; only members of that space can read its data.

1. Create a Supabase project on the free plan at <https://supabase.com/dashboard>.
2. In **SQL Editor**, run [`supabase/migrations/202612070001_shared_savings.sql`](supabase/migrations/202612070001_shared_savings.sql).
3. In **Project Settings → API**, copy the Project URL and the publishable key (or legacy `anon` key) into [`supabase-config.js`](supabase-config.js).
4. Publish this folder to an HTTPS static host. In Supabase **Authentication → URL Configuration**, set the site URL to the published address and allow that address as a redirect URL.
5. Open the app, create an account, and create a savings space. Share its one-use-in-practice invite code with the second person. They create their own account and join with the code. Spaces reject a third member.

Supabase email confirmation may be enabled by default. In that case, confirm each new account by email before signing in. Never put a Supabase `service_role` key in this browser app; the publishable key is safe to expose when the database policies stay enabled.

## Free static hosting

Cloudflare Pages or GitHub Pages can serve the static app over HTTPS at no charge. For Cloudflare Pages, connect this repository and use `/` as the output directory with no build command. See [Cloudflare Pages limits](https://developers.cloudflare.com/pages/platform/limits/) and [GitHub Pages limits](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits) for current plan details.

## Run locally

After configuring Supabase, run:

```sh
python3 -m http.server 8000
```

Open <http://localhost:8000>. Add that local address to Supabase's allowed redirect URLs when using email confirmation locally.

## Install on a phone

Open the published HTTPS address on the phone. Android browsers offer **Install app** or **Add to Home screen**. On iPhone, open the address in Safari, tap **Share**, then **Add to Home Screen**.

## Currency and cash journal

XOF is the default display currency. EUR display uses the fixed CFA/EUR peg at 655.957 XOF per EUR; switching display currency does not exchange money. Tandem records cash contributions and expenses; it does not hold, move, or verify real funds. Keep internet access available to read and synchronize the shared journal.
