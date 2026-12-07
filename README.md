# Tandem — Save together

A responsive savings journal PWA for two people. It includes a shared-wallet dashboard, weekly contribution calendar, project goals and balances, expenses, transfers, a to-do list with wallet assignment, transaction history, charts, and XAF/EUR display.

## Run locally

The service worker requires HTTP(S). From this folder, run:

```sh
python3 -m http.server 8000
```

Open <http://localhost:8000>.

## Install on a phone

Publish the static files over HTTPS, then open the URL on the phone. On Android, use the browser menu and choose **Install app** or **Add to Home screen**. On iPhone, open the URL in Safari, tap **Share**, then **Add to Home Screen**.

## Free static hosting

Cloudflare Pages can host this static site on its free tier. Create a GitHub repository, push this folder, then in Cloudflare choose **Workers & Pages → Create → Pages → Connect to Git**. Select the repository, leave the build command empty, and set the output directory to `/`. GitHub Pages is another free option: push the files and enable Pages for the repository's `main` branch in Settings → Pages.

## Important: shared accounts and data

This version is a front-end prototype. It stores its journal in the current browser's local storage. Joana opening the published link on her phone will have a separate copy; there is no sign-in, invitation, or cross-device synchronization yet. Do not use this build as the authoritative record of real cash contributions. To support two real accounts with synchronized data, configure a backend (for example Supabase Auth + a database with access rules) and connect both accounts to it before sharing as a live savings ledger.

Currency display uses the fixed XAF/EUR peg of 655.957 XAF per EUR. It changes display values; it does not exchange or transfer money. Goal contributions are kept in project balances, transfers move value out of the general wallet, and completed to-do items do not create expenses automatically.

## Files

- `index.html` — responsive application and browser-side journal logic
- `manifest.webmanifest`, `icon.svg` — installable app metadata and icon
- `sw.js` — offline app-shell caching
