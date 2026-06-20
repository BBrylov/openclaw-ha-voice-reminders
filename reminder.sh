#!/usr/bin/env bash
# Set a one-shot voice reminder as a native OpenClaw cron job that announces the
# phrase on a Home Assistant speaker at fire time (via announce.sh + HA REST).
# No OpenClaw channel needed: the cron command does the announce itself, so the
# one-shot job succeeds and auto-deletes.
#
# Usage: reminder.sh "<ISO-8601 time with offset>" "<phrase>"
# Example: reminder.sh "2026-06-20T09:45:00+07:00" "Call grandma"
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$DIR/config.sh"

export OPENCLAW_GATEWAY_TOKEN="${OPENCLAW_GATEWAY_TOKEN:-$(cat "$HOME/.gw_token")}"
ANNOUNCE="$DIR/announce.sh"

when="${1:?need ISO time}"
phrase="${2:?need phrase}"

# base64 keeps any phrase (non-ASCII, quotes) safe inside the cron command string.
b64=$(printf '%s' "$phrase" | base64 -w0)

if openclaw cron create --at "$when" --name "$phrase" --session isolated --no-deliver \
     --command "bash $ANNOUNCE $b64" --delete-after-run >/dev/null 2>&1; then
  hhmm=$(printf '%s' "$when" | grep -oE 'T[0-9]{2}:[0-9]{2}' | tr -d 'T')
  echo "${CONFIRM_OK/\{time\}/$hhmm}"
else
  echo "$CONFIRM_FAIL"
  exit 1
fi
