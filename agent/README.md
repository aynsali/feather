# Feather agent — on-laptop enforcement

The agent runs **on the child's laptop** and enforces the parent's policy
locally. The parent dashboard is only a control plane: if the dashboard,
Tailscale, or the home internet is down, enforcement continues with the
last loaded policy. Python 3 **stdlib only** — nothing to pip-install on
Artix, tiny footprint for 4GB RAM / HDD.

```
feather_agent.py       the agent (policy, usage DB, Sway IPC, watchdog, API)
policy.example.json    SAFE example: watchdog dry-run ON, lock = notify-only
tests/test_agent.py    unittest suite (28 tests, no network beyond loopback)
```

## Run

```sh
python3 feather_agent.py \
  --policy /etc/feather/policy.json \
  --db /var/lib/feather/usage.db
# expose to the parent over Tailscale (token required, see below):
python3 feather_agent.py --policy /etc/feather/policy.json \
  --db /var/lib/feather/usage.db --bind 100.x.y.z   # this laptop's tailnet IP
```

Useful flags: `--enforce` (turn watchdog dry-run off for this run),
`--no-watchdog`, `--no-sway`, `--verbose`.

Run it as a dedicated user (e.g. `feather`), **not** as the child, under
whatever init Artix is using (OpenRC/runit/dinit/s6 service — install
slice). It needs: read/write on the policy file + DB, permission to signal
the child's processes (same-machine, different uid ⇒ run as root or with
`CAP_KILL`; root is simplest and is the assumed deployment), and access
to the child's Sway socket (`$SWAYSOCK`, usually
`/run/user/<child-uid>/sway-ipc.*.sock` — point `SWAYSOCK` at it in the
service definition).

## Policy file

Parent-owned, root-owned on disk (`chmod 600` — it contains the API
token), child has no write access and no sudo. See
`policy.example.json` for the full shape:

- `apps[]` — `id` is the Sway `app_id` (XWayland: window class), `exe`
  is what the watchdog matches, `enabled`, `daily_limit_minutes`
  (`null` = unlimited).
- `websites[]` — domain allowlist consumed by the browser slice
  (Firefox policies + proxy); `enabled`, optional daily limit.
- `schedule.windows[]` — allowed hours per weekday (`days` Mon=0,
  `start`/`end` HH:MM local, no overnight windows). Empty = always allowed.
- `enforcement` — `watchdog_dry_run` (**default true**),
  `watchdog_enabled`, `check_interval_seconds`, `lock_mode`
  (`notify` | `command` | `off`), `lock_command` (argv, no shell —
  e.g. `swaylock -f -c 101418`), `notify_command` (message passed in
  `$FEATHER_MESSAGE`, never interpolated into a command line).
- `system_whitelist` — session/compositor executables the watchdog never
  kills. **No shells or interpreters by default** — whitelisting `bash`
  or `python3` would let the child run anything.
- `api` — `bind` (default `127.0.0.1`), `port`, `token`.

Invalid policies are rejected with a specific error; unknown keys are an
error too, so a typo can't silently disable a control. Mutations via the
API are re-validated and written back atomically.

## How focus tracking works

The agent subscribes to Sway window events over `$SWAYSOCK` (i3-ipc
protocol). On each focus change it credits the elapsed time to the
previously focused app in SQLite (`app_usage`: day × app_id × seconds).
Idle time is excluded via an idle flag: wire `swayidle` to
`POST /actions/idle {"idle": true|false}` (or the desktop shell can do
it). A periodic tick flushes the current app, and any single credit is
capped at 120s so suspend/resume or clock jumps can't inflate usage.
If Sway isn't running, the agent logs it and keeps enforcing via
watchdog + API; focus accounting resumes when Sway appears (retry with
backoff). Usage is *focused* time — a video playing in a background
window doesn't count; that is a deliberate, explainable definition.

## Watchdog

Every `check_interval_seconds` it scans `/proc`. A process is killed
(SIGTERM, SIGKILL after 3s grace) only if **all** of these hold: owned
by `child_uid`, not PID 1 / kernel thread / root-owned / the agent
itself, exe not on `system_whitelist`, and exe not an enabled
allowlisted app. Disabled apps are killed too — "off" means off.

**Dry-run is ON in the example and is the default if omitted.** Run that
way first on the real laptop, read the `[dry-run] would kill …` log,
extend `system_whitelist` for that machine's session helpers, and only
then set `watchdog_dry_run: false` (or `--enforce`). A too-short
whitelist in enforce mode will kill session plumbing — annoying, not
dangerous, but tune in dry-run first.

## Quotas & schedule

Each enforcement pass: outside schedule windows ⇒ lock hook fires
(`lock_mode: notify` just messages the child — the example default;
`command` runs `lock_command`, e.g. swaylock). An app over its daily
limit is killed (dry-run: logged only) and the child is notified.
Per-website limits are recorded/reported via usage, but hard per-site
cutoff is **not** enforced in this slice (the proxy would need to consult
usage before allowing CONNECT — noted as a follow-up).

## HTTP API

Token auth on everything except `GET /health`: header
`X-Feather-Token: …` or `Authorization: Bearer …`, compared in constant
time. The agent **refuses to bind a non-loopback address without a
token**. `GET /policy` returns the policy with the token redacted.

| Endpoint | Purpose |
|---|---|
| `GET /health` | liveness (no auth) |
| `GET /status` | focused app, idle, sway connected, per-app quota, recent watchdog actions |
| `GET /usage/today` | per-app quota view + per-website seconds/bytes/visits |
| `GET /policy` | current policy (token redacted) |
| `POST /policy/apps` | toggle/limit an app, or upsert `{id, name, exe, enabled, daily_limit_minutes}` |
| `POST /policy/websites` | `{action: add\|remove\|update, domain, enabled, daily_limit_minutes}` |
| `POST /policy/schedule` | replace allowed-hours windows `{windows:[{id,label,enabled,days,start,end}]}` |
| `POST /policy/coding-stage` | parent unlocks coding stage `{stage:1..4}` (1 Python, 2 Linux, 3 Arduino, 4 projects) |
| `POST /actions/kill-app` | `{app_id}` — parent-requested kill (dry-run does not block explicit parent actions) |
| `POST /actions/lock` | `{reason}` — run the lock hook now |
| `POST /actions/message` | `{text}` — show/store a message for the child |
| `POST /actions/idle` | `{idle: bool}` — swayidle hook |
| `POST /events/website` | `{domain, seconds, bytes, allowed}` — proxy visit ingestion |

## Security notes & honest limits

- The token is a bearer secret: anyone with it + network reach can change
  policy. Keep the bind on loopback or the Tailscale IP only, never
  `0.0.0.0` on an untrusted LAN, and keep the policy file `600`.
- The watchdog matches by executable path/name. A child who can copy an
  allowlisted binary and run arbitrary code *inside* it (browser JS,
  a game's mod loader, an editor's terminal) is bounded by that app, not
  by the watchdog — hence the sandboxed Code app and browser filtering
  in their own slices. Interpreters are not whitelisted for this reason.
- Focus accounting depends on Sway app_ids; an app that spoofs another
  app_id gets credited to that app (and still must pass the watchdog by
  exe). XWayland windows fall back to window class.
- Killing is best-effort: a process can ignore SIGTERM (SIGKILL follows),
  fork-bomb between scans, or respawn — the next pass kills it again.
  This is a household guardrail, not a kiosk-grade MAC policy; pair it
  with no-sudo, the nftables egress rules, and a parent-owned policy file.
- Clock changes affect "today" and schedule windows (local time).
  NTP + no child sudo makes this a non-issue in practice.

## Tests

```sh
cd agent && python3 -m unittest discover -s tests -v
```

Covers policy validation (incl. the example file's safe defaults),
schedule/quota logic, SQLite accounting, idle-excluded focus tracking,
watchdog decisions (allowlist, whitelist, disabled apps, PID 1 / kernel
/ root / other-uid / self protection, dry-run), Sway event parsing, and
the HTTP API end-to-end against a temp DB (auth, redaction, mutations
persisting to disk, non-loopback-without-token refusal).
