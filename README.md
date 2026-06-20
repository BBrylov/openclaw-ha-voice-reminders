# ha-voice-reminders

Spoken, one-shot **voice reminders** for a Home Assistant voice satellite,
scheduled by [OpenClaw](https://openclaw.ai)'s native `cron`.

When a reminder fires, a cron command runs `announce.sh`, which calls Home
Assistant's `assist_satellite.announce` over REST and the speaker says the
phrase. Because the command succeeds, the one-shot cron job **auto-deletes** —
no lingering failed jobs, and **no custom OpenClaw channel** required.

## Why this design

OpenClaw cron `announce` delivery needs a registered chat channel; Home
Assistant isn't one, so announce-delivery fails (`Channel is required`) and
one-shot jobs never auto-delete. Instead, this skill schedules a `command`
cron job with `--no-deliver` that announces by itself via HA REST. One bridge
(your existing HA ↔ OpenClaw conversation integration) stays; nothing extra.

## Install

```bash
git clone https://github.com/BBrylov/openclaw-ha-voice-reminders.git
cd openclaw-ha-voice-reminders
cp config.sh.example config.sh   # then edit it
```

Set in `config.sh`:
- `HA_URL` — your Home Assistant URL
- `HA_SATELLITE` — the `assist_satellite.*` entity to speak on
- `HA_TOKEN_FILE` — file with a HA long-lived token that can call `assist_satellite.announce`
- `CONFIRM_OK` / `CONFIRM_FAIL` — what your agent says back

Make the scripts reachable by your agent (e.g. drop the folder under your
OpenClaw workspace) and add the behavior rules from `SKILL.md` to your agent's
instructions.

## Usage

Set (the agent computes the ISO time and the phrase):
```bash
bash reminder.sh "2026-06-20T18:30:00+07:00" "Take the bread out of the oven"
```

List / cancel are done through OpenClaw's native `cron` tool (`list` / `remove`);
each job's name is the reminder phrase.

## Requirements

- OpenClaw gateway with the `cron` tool enabled, `OPENCLAW_GATEWAY_TOKEN` available
  (default reads `~/.gw_token`).
- A model that follows the "call `reminder.sh`" instruction. Verified with
  `deepseek-chat`; some smaller models reach for the native `cron` tool instead
  and get stuck — prefer a model that follows shell-call instructions.
- `jq`, `curl`, `base64` on the gateway host.
- A Home Assistant voice satellite (e.g. Voice PE) and a long-lived token.

## Scope

One-shot reminders. Recurring / snooze are not included. Voice input stays on
your existing HA Assist pipeline; this skill is output-only (announce).

## License

MIT-0 — see `LICENSE`.
