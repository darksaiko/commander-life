# Commander Life

Offline Commander (MTG) life tracker, installable as a phone app (PWA). By Saiko / AlpacaSoft.

- `commander/` is the live app: the contents of this folder go to `alpacasoft.cl/commander/`.
- `tools/deploy.sh` is run by a cron job on the server every 5 minutes and copies new commits live (see the notes at its top).
- Every release bumps `VERSION` in `commander/sw.js`, so installed copies update themselves (open the app twice).
