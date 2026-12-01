# Commander Life

Offline Commander (MTG) life tracker, installable as a phone app (PWA). By Saiko / AlpacaSoft.

- `commander/` is the live app: the contents of this folder go to `alpacasoft.cl/commander/`.
- `legacy/` goes to the old address, `alpacaqr.com/commander/`: a "we moved" screen that sends people (with their settings and game) to the new one; `legacy/app.html` keeps the last full app there for offline use.
- `tools/deploy.sh` is run by a cron job on the server every 5 minutes and copies new commits live (see the notes at its top).
- Every release bumps `VERSION` in `commander/sw.js`, so installed copies update themselves (open the app twice).
