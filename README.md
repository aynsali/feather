# Feather OS — antiX 26.1 trial (Debian variant kept)

**Current trial base: antiX 26.1** (Debian 13 trixie, no systemd/
libsystemd0, no elogind, runit default) + seatd + Sway + Quickshell,
per Yunus: try antiX for now, not Debian. Start: **antix/GUIDE.md** →
`antix/install.sh` dry-run, then `--apply`. The installer gates every
apt step: Debian's sway/libseat/quickshell link libsystemd0, which
antiX pins out — if antiX nosystemd rebuilds don't cover them it
aborts safely; `--fallback-shell` (Waybar+fuzzel, QML kept) is plan B.

**Debian variant kept below** (`debian/`, unchanged) as plan C.

---

# Feather OS — Debian 13 + Sway + Quickshell

**Which Linux? Debian 13 (trixie) stable minimal.** Why: best-maintained
boring base for a child's laptop maintained remotely; Sway 1.10 is native
in Debian stable (well tested, light on 4GB/HDD, agent focus-tracking
speaks Sway IPC). Only Quickshell is pinned from trixie-backports for the
premium QML shell — animations live in QML, not the compositor, so no
Hyprland dependency (Hyprland = optional alternative, see shell/README).
Artix/Sway old path remains in configs/ + install/ as legacy.

Start: **debian/GUIDE.md** (simple steps) → `debian/install.sh` dry-run,
then `--apply`. Shell: shell/ (Sway config + Quickshell QML: Dashboard,
Ilm/Learn Science roadmap, Build, Misc, unified rail/menu, top HUD,
launcher, right OSD). Learn points engine: learn/ (253 chapters, 9,370 pts).
Enforcement agent/firewall/parent dashboard unchanged below.

---
# Feather — managed child laptop on Artix + Sway

A real, installable system that turns a 10-year-old laptop (4 GB RAM,
Core i3 7th gen / Intel HD 620, HDD) into a child's computer the parent
fully controls from their own PC — **without any public IP**.

- **Child side:** Artix Linux (no systemd; OpenRC/runit/dinit/s6), Sway
  tiling desktop with premium Apple × Material 3 styling (fake glass —
  no blur dependency, so it stays smooth on the HD 620), curated apps,
  sandboxed coding terminal, offline video library.
- **Parent side:** Tailscale private network (SSH + web dashboard),
  app/website allowlists, per-app and per-site usage tracking, daily
  limits, allowed-hours schedule, remote app switch-off, coding-stage
  unlocks, parent-curated videos synced over the tailnet.
- **Enforcement lives on the laptop.** The dashboard only sends rules;
  changing WiFi or going offline never removes them.

## Architecture

```
Parent PC                                    Child laptop (Artix, Sway)
┌─────────────────────────┐   Tailscale      ┌──────────────────────────────┐
│ Dashboard (static HTML) │ ───(WireGuard,──▶│ feather-agent (root, :8765)  │
│ ssh child-laptop        │    no public IP) │  ├─ Sway IPC focus tracking  │
│ ~/Videos library        │ ───rsync/SSH────▶│  ├─ SQLite usage log         │
└─────────────────────────┘                  │  ├─ process watchdog         │
        ▲ ACL: parent → child                │  ├─ quotas + schedule lock   │
          tcp:22 + tcp:8765 only             │  └─ policy.json (allowlists) │
          child cannot initiate back         │ feather-proxy (:3128)        │
                                             │  └─ domain allowlist + log   │
                                             │ Firefox (managed policies:   │
                                             │  block-all + exceptions)     │
                                             │ nftables (child egress only  │
                                             │  via proxy/DNS/Tailscale)    │
                                             │ Code app (bubblewrap sandbox,│
                                             │  no network, ~/Code only,    │
                                             │  Arduino serial at Stage 3)  │
                                             └──────────────────────────────┘
```

## What's in here

| Folder | What |
|---|---|
| `research/` | Real Apple HIG / Material 3 / Sway-rice references → concrete design tokens with source URLs |
| `configs/` | Sway, Waybar, foot, fuzzel, mako, swaylock, GTK configs (light theme default, dark values in comments) |
| `agent/` | Enforcement agent (Python stdlib only): focus tracking → SQLite, watchdog, quotas/schedule, token-auth HTTP API on :8765, tests |
| `browser/` | Managed Firefox `policies.json` generator, domain-allowlist proxy (CONNECT + HTTP, no MITM), nftables egress rules, captive-portal design |
| `parent/` | Tailscale ACL example, Screen Time × Material 3 dashboard (static, offline-capable, sample-data mode labelled), video library sync (`sync-to-child.sh`, mpv + launcher) |
| `coding/` | Sandboxed Code app (bubblewrap), staged path Python → Linux → Arduino (arduino-cli) → real projects, starter code/sketches, project roadmap |
| `install/` | `install.sh` (dry-run by default, `--apply` to install, init-detecting, backups first), service files for all 4 inits, simple step-by-step `GUIDE.md` |

Start with **`install/GUIDE.md`** on the laptop. Open the dashboard by
opening `parent/dashboard/index.html` on the parent PC and connecting it
to `http://child-laptop:8765` with the agent token.

## Built vs designed-only

**Built and tested here:** agent + proxy (37 unit/integration tests),
dashboard ↔ agent API contract (smoke-tested end to end incl. CORS),
configs (JSON/INI/CSS validated), sandbox launcher (dry-run + refusal
paths), installer (dry-run + preflight, zero changes), video sync
script, Arduino/Python starters.

**Designed, needs on-hardware verification:** real `--apply` install on
Artix (package names, service enablement per init), nftables syntax
(`nft -c -f` on the laptop before first load — no netlink in the build
VM), Sway/Waybar runtime look, bubblewrap device bind with a real
Arduino board, sketch compilation (no arduino-cli in the build VM),
captive-portal temporary mode (manual workaround in the guide).

## Honest limits

- **Physical access beats software.** BIOS password + USB boot disabled
  are part of setup (guide step 1). Without disk encryption, a determined
  person with the laptop and time can bypass anything here.
- Watchdog ships in **dry-run**; tune the system whitelist on the real
  machine before enforcing, or it may kill session processes.
- Per-website daily limits are tracked/reported, not hard-enforced.
  Website *time* is proxy-connection based, approximate.
- Focused-time only: background audio/video doesn't count toward app time.
- Dashboard shows no WiFi SSID or hourly chart yet (agent doesn't report
  them); sample mode shows what they will look like.
- Video library: download only content you have rights to (your own,
  Creative Commons, etc.). YouTube's terms and Premium offline don't
  permit general downloading — see `parent/video/README.md`.
- Estimates (RAM, editor sizes, project costs) are labelled as estimates
  wherever they appear. Nothing here was measured on the target laptop.

## How to test each piece (on any Linux PC)

```sh
# Agent + proxy tests
python3 -m unittest discover -s agent/tests        # 29 tests
python3 browser/proxy/test_proxy.py                # 8 tests

# Installer: dry-run changes nothing
./install/install.sh --preflight
./install/install.sh --init runit                  # or openrc/dinit/s6

# Coding sandbox: print the bubblewrap command, launch nothing
coding/sandbox/feather-code.sh --dry-run
FEATHER_ARDUINO_FAKE_DEVICES=/dev/ttyACM0 \
  coding/sandbox/feather-code.sh --dry-run --arduino

# Dashboard: open parent/dashboard/index.html (sample data until connected)
# Syntax checks
node --check parent/dashboard/app.js
bash -n install/install.sh coding/sandbox/feather-code.sh \
        parent/video/sync-to-child.sh
python3 -m json.tool agent/policy.example.json
```

## Open decisions

1. **Artix init** (OpenRC / runit / dinit / s6) — installer supports all
   four; guide recommends runit or OpenRC for simplicity.
2. **Child's age / reading level** — affects launcher labels, editor
   choice (micro now), and how fast coding stages unlock.
3. Light vs dark default theme (light ships; dark values are in config
   comments), and whether XWayland stays enabled.
4. Which apps/sites go on the first allowlists, and daily limits.
