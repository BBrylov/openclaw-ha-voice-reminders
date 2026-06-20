---
name: ha-voice-reminders
description: Spoken one-shot reminders for a Home Assistant voice satellite. Use when the user says "remind me ..." (set), "what reminders do I have" (list), or "cancel the reminder about ..." (cancel).
version: 1.0.0
metadata:
  openclaw:
    emoji: "⏰"
    requires:
      bins: ["openclaw", "jq", "curl", "base64"]
---

# HA Voice Reminders

Set, list and cancel spoken reminders on a Home Assistant `assist_satellite`
speaker, scheduled by OpenClaw's native `cron`. At fire time a cron command
calls `announce.sh`, which announces the phrase via Home Assistant's REST API.
The one-shot job succeeds and auto-deletes — no OpenClaw channel involved.

Compute reminder times in the user's local timezone and pass ISO-8601 with the
correct offset (e.g. `2026-06-20T18:30:00+07:00`).

> Note: in OpenClaw builds where skill bodies are not injected into the model
> context, copy the rules below into your agent's always-injected instructions
> (e.g. `AGENTS.md`). The scripts work either way.

## Set a reminder
Run in the shell (paths relative to this skill's directory):

```
bash <skill-dir>/reminder.sh "<ISO time with offset>" "<phrase to speak>"
```

The phrase is the exact words to speak. The script prints a confirmation
(configurable in `config.sh`) — say that confirmation and nothing else. If the
phrase or time is unclear, do NOT run the script; ask the user to repeat.
Do not build the cron job yourself and do not use sub-agents.

## List reminders
Call the native `cron` tool, action `list`. Each job's name is the reminder
phrase. Answer in plain speech, relative time, no lists.

## Cancel a reminder
`cron` action `list` → find the job whose name matches what the user said →
`cron` action `remove` by id. Confirm success or say it was not found.

## Setup
Copy `config.sh.example` to `config.sh` and set `HA_URL`, `HA_SATELLITE`,
`HA_TOKEN_FILE` (a Home Assistant long-lived token that can call
`assist_satellite.announce`). See `README.md`.
