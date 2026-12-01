#!/bin/bash
# Auto-deploy for Commander Life. Run by a cPanel cron job every few minutes, on each cPanel account that serves the app:
#   /bin/bash $HOME/repositories/commander-life/tools/deploy.sh >/dev/null 2>&1
# (cPanel's "Deploy HEAD Commit" button runs it with "now", via .cpanel.yml)
# 1) looks for a new commit on GitHub  2) if there is one, copies the app into the live folder
# 3) purges the Cloudflare cache for the app files (only if ~/.commander-cf exists)
#
# Works on any account: everything is relative to that account's home folder.
#   alpacasoft.cl (main home)  -> copies commander/ into ~/public_html/commander
#   alpacaqr.com  (old home)   -> copies legacy/ there instead once legacy/ exists (the "we moved" screen)
# ~/.commander-cf holds CF_ZONE, CF_TOKEN and CF_URL (the app's address, e.g. https://alpacasoft.cl/commander);
# the token only needs permission to purge cache, and it never leaves the server.
export PATH=/usr/local/bin:/usr/bin:/bin
REPO="$HOME/repositories/commander-life"
LIVE="$HOME/public_html/commander"
LOG="$HOME/deploy-commander.log"
cd "$REPO" || exit 1

# Only one run at a time: if a previous run is still going (say GitHub is slow), this one just skips.
if command -v flock >/dev/null 2>&1; then exec 9>"$HOME/.deploy-commander.lock"; flock -n 9 || exit 0; fi
# Never let a check hang: give up on GitHub after 60 seconds and try again on the next run.
T=""; command -v timeout >/dev/null 2>&1 && T="timeout 60"

$T git fetch -q origin main 2>>"$LOG" || { echo "$(date '+%F %T') fetch failed" >> "$LOG"; exit 1; }
[ "$1" != "now" ] && [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] && exit 0   # nothing new ("now" copies anyway)
git reset -q --hard origin/main || exit 1

SRC=commander
[ "$(whoami)" = "alpacaqr" ] && [ -d legacy ] && SRC=legacy                 # the old address only gets the "we moved" screen

/bin/mkdir -p "$LIVE" && /bin/cp -Rf "$SRC"/. "$LIVE"/ \
  && echo "$(date '+%F %T') deployed $SRC $(git rev-parse --short HEAD): $(git log -1 --format=%s)" >> "$LOG"

# Cloudflare purge
if [ -f "$HOME/.commander-cf" ]; then
  . "$HOME/.commander-cf"
  U="${CF_URL:-https://alpacaqr.com/commander}"; U="${U%/}"
  curl -s -X POST "https://api.cloudflare.com/client/v4/zones/$CF_ZONE/purge_cache" \
    -H "Authorization: Bearer $CF_TOKEN" -H "Content-Type: application/json" \
    --data "{\"files\":[\"$U/\",\"$U/index.html\",\"$U/app.html\",\"$U/sw.js\",\"$U/manifest.json\"]}" \
    | grep -q '"success":true' && echo "$(date '+%F %T') cloudflare purged" >> "$LOG" || echo "$(date '+%F %T') cloudflare purge FAILED" >> "$LOG"
fi
