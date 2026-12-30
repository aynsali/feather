# Feather Parent Dashboard

Static HTML/CSS/JS — **no build step, no CDN, no webfonts**, so it works
offline and over the tailnet. Open `index.html` directly in a browser, or
serve the folder from the parent PC, e.g. `python3 -m http.server 8000`.

## Connect it

1. Make sure Tailscale is up on both machines (see `../tailscale/README.md`).
2. In **Connection**, set Agent URL to `http://child-laptop:8765` (MagicDNS
   name; port is an assumption — see below) and paste the agent token.
3. **Save & connect.** Settings persist in `localStorage`
   (`feather.agentUrl`, `feather.agentToken`, `feather.theme`) on this
   browser only. The dashboard re-checks every 30s while open.

If the agent is unconfigured or unreachable, a banner clearly labels
**Sample data** and edits only change the preview — the UI says so instead of
pretending a change saved. Live edits apply optimistically and roll back with
an error toast if the agent rejects them.

## Agent API (implemented in `agent/feather_agent.py`, port 8765)

Auth: `Authorization: Bearer <token>` on every request except `/health`.
JSON bodies. CORS preflight is answered so the dashboard can be opened
from the parent's PC (`file://` or any origin) over the tailnet.

| Endpoint | Used for | Shape |
|---|---|---|
| `GET /health` | reachability check | `{ok, service}` |
| `GET /status` | device card | `{focused_app, locked, coding_stage, battery_percent, schedule_allowed_now, watchdog_dry_run, …}` (WiFi SSID not reported yet) |
| `GET /usage/today` | Today + Recent visits | `{day, apps:[{id,name,used_seconds,limit_minutes,exceeded}], websites:[{domain,seconds,visits,allowed_visits}]}` (no hourly breakdown yet) |
| `GET /policy` | Apps / Websites / Schedule / Coding | full policy, token redacted; apps use `enabled` + `daily_limit_minutes` (null = no limit), schedule is `{windows:[{id,label,enabled,days,start,end}]}`, plus `coding_stage` 1–4 |
| `POST /policy/apps` | toggle / limit | `{id, enabled}` or `{id, daily_limit_minutes}` (null = no limit) |
| `POST /policy/websites` | add / remove site | `{action:"add"|"remove", domain}` |
| `POST /policy/schedule` | schedule toggle | `{windows:[…full list…]}` |
| `POST /policy/coding-stage` | unlock coding stage | `{stage:1..4}` |
| `POST /actions/kill-app` | "Switch off" | `{app_id}` |
| `POST /actions/lock` | Lock now | `{}` |
| `POST /actions/message` | Send message | `{text}` |

## Design references

Apple Screen Time / Family × Google Material 3, values checked via web
search on 2026-12-29:

- iOS grouped lists on `#F2F2F7`, white groups, hairline separators inset to
  the label, 44pt minimum rows, section headers/footers — Apple HIG lists &
  tables pattern, as summarised in
  <https://www.designlounge.live/p/ios-grouped-settings> and
  <https://www.appetiteui.com/blog/settings-screen-design-ios-android>
  (inset-grouped: 20px side margin, large 34pt title, 52px rows, 29px icon
  tiles). Feather uses larger 26px card radii per the brief (20–28px).
- iOS switch **51×31pt**, systemGreen `#34C759` on / `#E9E9EB` off, white
  knob that stretches while pressed — same sources above; system blue
  `#007AFF`, orange `#FF9500`, red `#FF3B30` for semantic colour.
- Squircle (continuous-corner) icon tiles at ~22–29% radius, per Apple's
  superellipse convention —
  <https://github.com/jonshed67-creator/ai-training-data/blob/HEAD/skills/apple-design-system/references/apple-design-system-reference.md>
- Material 3 tonal surfaces instead of shadow elevation
  (`surfaceContainerLow/Container/High…`, on-surface text roles, outline
  variant hairlines), shape scale extra-large = 28px, pill buttons, 40px
  button height, state layers —
  <https://agenticskills.vector-ai-lab.com/skills/material-design-3-compliance-reviewer/m3-color-system/>
  and <https://github.com/ujjwal-gowda/specimen/blob/HEAD/public/design-md/material3.md>
- Light + dark via `prefers-color-scheme` with a manual toggle that
  persists; tabular numbers for all times/limits; phone-width responsive
  (single column, separators re-inset under 430px).

Icons are hand-drawn inline SVG (no emoji, no icon font). System font stack
only, so nothing is fetched from the network.
