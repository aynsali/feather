# Feather on antiX 26.1 — trial install guide

Yunus's call: **try antiX for now, not Debian.** Debian variant stays in
`debian/` untouched if this trial fails. antiX 26.1 = Debian 13 trixie
base, **no systemd/libsystemd0, no elogind/libelogind0**, eudev, five
inits with **runit default**, IceWM etc. on full.
Source: https://antixlinux.com/antix-26-1-released/

## Full or core? → Full, 64-bit

| | Full (~2GB) | Core (~660MB) |
|---|---|---|
| GUI | IceWM/Fluxbox/JWM/herbstluftwm | none, CLI installer |
| Network | connman + GUI | ceni, wired needed |
| Apps | Firefox ESR, LibreOffice, PipeWire/WirePlumber (x64) | build it yourself |
| Kernels | 5.10.256 + 6.6.139 (x64) | 5.10 only |

**Pick full x64.** Feather replaces the desktop with Sway anyway, but
full gives working Wi-Fi, firmware, PipeWire and Firefox on day one —
on a child's laptop that matters more than ISO size. Core only if you
want a minimal-base experiment and have Ethernet. Boot the **runit**
init (default) and the **6.6 kernel** if it boots cleanly on the i3.

Install antiX normally (its installer), create your admin user, then
copy this whole project over and:

```sh
cd feather-child-laptop/antix
chmod +x install.sh
./install.sh                 # DRY-RUN, changes nothing
sudo ./install.sh --apply    # gate-checked, see below
```

## ⚠️ Feasibility: Sway + Quickshell without libsystemd0

This is the one real risk, stated plainly:

- Debian trixie's own `sway` (1.10.1) and `libseat1` **depend on
  libsystemd0** (packages.debian.org/trixie/sway,
  .../trixie/libseat1). `libseat1` also wants `seatd | logind`.
- antiX ships a `nosystemd` repo component with rebuilt packages and
  pins libsystemd0/elogind out. Whether its rebuilds cover
  sway/libseat1/quickshell (Quickshell 0.3.0 is trixie-backports only)
  is **not verified from here** — only apt on the real antiX install
  can answer it.
- `seatd` itself is clean (libc only) and antiX 26 reportedly boots
  with seatd/turnstile already — seat handling is not the problem;
  library linkage is.

So the installer **gates every apt step**: it simulates the
transaction first (`apt-get -s`) and **aborts** if it would pull
`systemd`, `elogind`, `libelogind0`, or (by default) `libsystemd0`.
Three outcomes:

1. **Gate passes** → antiX nosystemd rebuilds cover us. Best case,
   full Quickshell shell as designed.
2. **Gate fails on Quickshell only** → re-run `--fallback-shell`:
   Waybar bar + fuzzel launcher + mako (configs already in project),
   `antix/sway/config.fallback`. Dashboard/Learn/points QML stays in
   `shell/quickshell/` untouched, ready to switch back. Enforcement,
   agent, proxy, Learn engine all unaffected — only the pretty shell
   is degraded.
3. **Gate fails on base/Sway** → either accept `--allow-libsystemd`
   (libsystemd0 is *only a library*; init stays runit, no systemd
   daemon — but it fights antiX's pinning and future upgrades may
   complain), or stop the trial and use `debian/`. Do not force
   elogind/systemd in; that breaks antiX by design.

Check by hand before applying, if you like:

```sh
apt-get -s install sway seatd
apt-get -s install -t trixie-backports quickshell   # after backports added
apt policy sway libseat1 quickshell   # which repo wins?
```

## Services (runit)

antiX runit: definitions in `/etc/sv/<name>/run`, enabled = symlink in
`/etc/runit/runsvdir/default/` (linking starts it immediately if runit
is live). Manage with `sv status|up|down|restart <name>` or antiX
Control Centre → Runit Service Manager.

Installed by `install.sh` (reusing `install/services/runit/` scripts):

| Service | Runs as | Notes |
|---|---|---|
| `feather-agent` | root | :8765, watchdog **dry-run** until you flip it |
| `feather-proxy` | `feather` | :3128 allowlist proxy |
| `feather-zram` | root | 2GB zstd swap, `finish` swapoffs |
| `seatd` | root | enabled if antiX ships `/etc/sv/seatd`; else create run: `exec seatd -g _seatd` and add child to that group |
| `network-manager` | root | only with `--with-networkmanager` |
| `tailscaled` | root | defined, **not enabled** until Tailscale installed |

```sh
sudo sv status feather-agent feather-proxy feather-zram seatd
curl http://127.0.0.1:8765/health
```

Watchdog dry-run first, same as every Feather variant: read its log
(`sv` output / runsvdir log) with the child using allowed apps, extend
`system_whitelist`, only then set `watchdog_dry_run: false`.

## Session: seatd + Sway + PipeWire (no logind)

No display manager needed. Child logs in on TTY, runs:

```sh
feather-session
```

That sets `LIBSEAT_BACKEND=seatd`, creates `XDG_RUNTIME_DIR` if
turnstile didn't, starts PipeWire/WirePlumber/pipewire-pulse as user
daemons (no systemd user units exist here), and execs
`dbus-run-session sway`. Sway config is `antix/sway/config` (systemd
lines removed, `$SWAYSOCK` symlinked to
`$XDG_RUNTIME_DIR/feather-swaysock` for agent focus tracking; if
runtime dir fell back to `/tmp/feather-runtime-<uid>`, update
`/etc/feather/agent.env` SWAYSOCK to match).

Suspend/lock: swayidle+swaylock in config; `before-sleep` hook needs a
logind-style sleep hook antiX may not fire — lock manually / idle
timeout still works. Verify on laptop.

## Network: connman default, NetworkManager optional

antiX full uses **connman** (GUI in Control Centre), not NM. Keep it:
lighter, native, child can join Wi-Fi from its GUI. Feather shell's
Wi-Fi toggle calls `nmcli` — with connman that toggle is cosmetic
until shell learns `connmanctl`; joining networks still works via
connman GUI. If you want nmcli/polkit behaviour instead:

```sh
sudo ./install.sh --apply --with-networkmanager
sudo sv down connman   # and remove /etc/runit/runsvdir/default/connman
```

Never run both on one interface. NM is gate-checked too (Debian's NM
links libsystemd0; antiX rebuild may cover it).

## Tailscale on antiX

Not in Debian/antiX repos; upstream .deb/repo is a manual parent step
(same policy as debian/ — installer never adds third-party repos).
The daemon itself doesn't need systemd; only its shipped unit does,
which we ignore:

```sh
# add Tailscale apt repo per tailscale.com (Debian trixie), then:
sudo apt update && sudo apt install tailscale
sudo ln -s /etc/sv/tailscaled /etc/runit/runsvdir/default/
sudo sv status tailscaled
sudo tailscale up
tailscale ip -4    # set api.bind in /etc/feather/policy.json to this
```

If the .deb refuses without systemd, fallback is the static tarball
binaries + same run script (`/usr/bin/tailscaled` path adjust).
Unverified until tried.

## Firefox ESR policy

antiX full ships Firefox ESR. Installer puts locked policy at
`/etc/firefox/policies/policies.json` (manual proxy 127.0.0.1:3128,
telemetry off). After allowlist changes regenerate:
`browser/firefox/generate_policies.py --policy /etc/feather/policy.json
--out /etc/firefox/policies/policies.json`, restart Firefox. Confirm
ESR reads `/etc/firefox/policies` on antiX (about:policies) — if not,
use `<firefox dir>/distribution/policies.json`.

## zram, updates, snapshots

- zram: `feather-zram` runit service, 2GB zstd, priority 100. No HDD
  swap, no hibernation. Check `swapon --show`, `free -h`.
- Updates: parent-approved only, no auto-upgrade. `apt update`,
  read `apt list --upgradable`, watch that nothing wants to pull
  libsystemd0/elogind in — if it does, stop and investigate pins.
- antiX has its own snapshot/remaster tools; btrfs layout depends on
  how you partitioned in its installer. Snapshot before big upgrades
  if available; child's files still need rsync backup to your PC.

## Honest unverified list

- Everything on real hardware: antiX install, Wi-Fi firmware, seatd
  group name (`_seatd` vs `seat`), turnstile runtime dir, PipeWire
  session start, suspend, battery, touchpad, brightness keys.
- **The gate question**: whether antiX nosystemd rebuilds cover
  sway/libseat1/quickshell/network-manager. Installer aborts safely
  if not; fallback shell is the plan B, Debian is plan C.
- Quickshell QML runtime on antiX Qt6 versions; shell Wi-Fi toggle
  under connman; `qs ipc` CLI exact form.
- Tailscale .deb install without systemd; Firefox policy path on
  antiX ESR; nftables rules load (`nft -c -f` first, as always).
- Agent focus tracking socket path if runtime dir is the /tmp fallback.

## Files

```
GUIDE.md            this file
install.sh          dry-run default, --apply, apt feasibility gate
apt/                backports source + quickshell-only pin (from debian/)
runit/              feather-agent/-proxy/-zram, network-manager, tailscaled
session/            feather-session (seatd+PipeWire+dbus+Sway)
sway/config         antiX Sway config (no systemd lines)
sway/config.fallback  Waybar+fuzzel variant if Quickshell blocked
```
