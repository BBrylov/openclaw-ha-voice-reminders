#!/usr/bin/env bash
# Announce a (base64-encoded) phrase on a Home Assistant assist_satellite speaker.
# Used as the cron command payload for voice reminders — no OpenClaw channel needed.
# Usage: announce.sh <base64-phrase>
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "$DIR/config.sh"

b64="${1:?need base64 phrase}"
msg=$(printf '%s' "$b64" | base64 -d)
token=$(cat "$HA_TOKEN_FILE")

body=$(jq -nc --arg e "$HA_SATELLITE" --arg m "$msg" '{entity_id:$e, message:$m}')

curl -fsS -X POST "$HA_URL/api/services/assist_satellite/announce" \
  -H "Authorization: Bearer $token" \
  -H "Content-Type: application/json" \
  -d "$body" >/dev/null
