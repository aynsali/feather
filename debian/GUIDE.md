# Feather on Debian 13 — install guide

For Yunus. Simple steps, in order. The laptop: 4GB RAM, Core i3 7th
gen, spinning HDD, for a child. You know Arch; Debian differences are
called out as they come up.

## The decision, in one paragraph

**Debian 13 (trixie) stable minimal + Sway from stable + Quickshell
only from trixie-backports, pinned.** Sway is Debian-native and well
maintained in stable, so the compositor is boring and reliable.
Quickshell is not in stable, so it is the *one* package taken from
backports, pinned so nothing else can sneak in from there. Feather's
animations live in the Quickshell/QML shell, not in the compositor —
that is why we do not need Hyprland, and why its Debian packaging
quality is not a risk we have to take.

> Optional alternative, not the plan: Hyprland also exists in
> trixie-backports. If you ever want to try it, do it as a separate
> experiment on a snapshot, knowing the Feather agent's focus
> tracking speaks Sway IPC (`$SWAYSOCK`) and would need porting.
> Nothing in this folder installs or pins Hyprland.

What this folder does **not** do: the Quickshell shell config itself,
Firefox policy, nftables egress rules, and the parent dashboard are
separate slices. This is the base they stand on. Until those are in,
the child account is a normal no-sudo account — not yet locked down.

## Arch → Debian cheat sheet

| Arch | Debian |
|---|---|
| `pacman -Syu` | `sudo apt update && sudo apt full-upgrade` |
| `pacman -S pkg` | `sudo apt install pkg` |
| `pacman -Ss x` | `apt search x` |
| `pacman -Qi pkg` | `apt policy pkg` / `dpkg -l pkg` |
| AUR | nothing — backports is the closest thing, and it is official |
| rolling | stable: versions freeze, security fixes backported |

Two habits to unlearn: Debian does not need (or want) daily
full-upgrades, and "newer" is not automatically "better" here. That
stability is the point for a child's laptop you maintain remotely.

## 1. Get the installer

1. Download the **Debian 13 netinst** ISO (amd64) from debian.org.
   "netinst" = small ISO, packages download during install, so the
   laptop needs network (Ethernet is easiest; Wi-Fi works if the
   firmware is in the image — Debian images include non-free
   firmware by default now).
2. Verify the checksum against the `SHA256SUMS` file next to it:
   `sha256sum -c SHA256SUMS` (ignore "no such file" lines for ISOs
   you did not download).
3. Write it to a USB stick, e.g. `sudo cp debian-13-*.iso /dev/sdX`
   then `sync`. Double-check `sdX` is the stick, not a real disk.

## 2. Install Debian minimal

Boot the stick, choose **Install** (text) or Graphical install —
same result.

1. Language, location, keyboard: your choices.
2. Hostname: `feather` is a good name. Domain: leave blank.
3. **Root password: leave it EMPTY.** This is the Debian trick: with
   no root password, the first user you create gets `sudo`. That
   first user is you.
4. Create that user named **`parent`** with a strong password only
   you know. (The child account is created later, by the script,
   with no sudo. Do not create the child in the installer.)
5. Partitioning — manual, for btrfs snapshots later:
   - EFI system partition, 512MB, FAT32, mount `/boot/efi`
     (skip if the laptop is old BIOS-only; then a small `/boot`
     is not needed either, GRUB handles btrfs root).
   - The rest: **btrfs**, mount `/`. One partition is fine.
     Debian's installer creates a plain btrfs root, not the
     `@`/`@home` subvolume layout Ubuntu uses — remember this in
     the snapshots section, it limits which tools work.
   - No swap partition. zram (compressed RAM swap) replaces it.
     Trade-off: no hibernation. Suspend still works.
   - If asked about mount options later, `compress=zstd:1,noatime`
     suits an HDD. You can add that to `/etc/fstab` after install.
6. Software selection — **uncheck every desktop environment.**
   Keep only **standard system utilities**, and **SSH server** if
   you want remote access before Tailscale is set up. This is the
   "minimal" part: no GNOME/KDE to remove later.
7. Install GRUB to the laptop's disk. Reboot, remove the stick.

First boot is a text login. That is correct. Log in as `parent`.

## 3. First update, then bring Feather over

```sh
sudo apt update
sudo apt full-upgrade
```

Copy this whole `feather-child-laptop` folder to the laptop (USB
stick, or `scp -r` from your PC). The installer needs the sibling
folders `agent/` and `browser/proxy/` — copy the project, not just
`debian/`.

```sh
cd feather-child-laptop/debian
chmod +x install.sh
./install.sh            # DRY-RUN: prints everything, changes nothing
```

Read the dry-run output. It never runs apt in dry-run. When it looks
right:

```sh
sudo ./install.sh --apply
# optional extras:
sudo ./install.sh --apply --with-firmware    # wifi firmware, microcode
sudo ./install.sh --apply --with-snapshots   # snapper package only
```

What `--apply` does, in order:

1. Adds the backports source + pin (`apt/` in this folder). The pin
   says: backports priority 100 for everything (never beats stable),
   **990 for quickshell only**.
2. `apt-get update`, installs the stable set: `sway swayidle
   swaylock xwayland foot firefox-esr pipewire pipewire-pulse
   pipewire-alsa wireplumber network-manager dbus polkitd python3
   sudo curl ca-certificates openssh-server nftables zram-tools
   btrfs-progs wl-clipboard brightnessctl playerctl fonts-noto
   fonts-noto-color-emoji`. No `seatd`: systemd-logind already does
   seat/session handling for Sway on Debian; two seat managers only
   fight each other.
3. Installs `quickshell` with `-t trixie-backports`.
4. Creates users: `parent` (sudo), `child` (audio/video/render/
   input/plugdev/netdev — **never sudo**; the script removes sudo
   from the child if it somehow has it), and system user `feather`
   for the proxy.
5. Installs the agent to `/opt/feather/agent/feather_agent.py` and
   the proxy to `/opt/feather/proxy/feather_proxy.py`, creates
   `/etc/feather/policy.json` **once** from the example (fresh random
   API token, real child uid, watchdog **dry-run still ON**), and
   writes `agent.env` / `proxy.env`. Re-running never overwrites
   policy or env files. Anything replaced is backed up to
   `/root/feather-backups/<timestamp>/`.
6. Installs zram config (2GB, zstd — half the RAM), sysctl tuning,
   and the `feather-agent` / `feather-proxy` systemd units, and
   **enables** them plus NetworkManager and zramswap at boot. It
   does not start the agent/proxy yet — you do that in step 5 after
   checking the policy.

Set passwords for any account the script created:

```sh
sudo passwd parent
sudo passwd child
id child        # check the groups line: sudo must NOT be there
sudo -l -U child   # should say the child may not run sudo
```

## 4. Check the pinning did what we wanted

```sh
apt policy quickshell sway
```

- `quickshell`: candidate version from `trixie-backports`.
- `sway`: candidate version from `trixie` (stable), and no
  backports version should be winning.

If quickshell has no candidate, backports is not being read: check
`/etc/apt/sources.list.d/feather-backports.sources` exists and run
`sudo apt update` again. If sway ever shows a backports candidate
winning, the pin file is missing — stop and fix that before
upgrading anything.

## 5. Tailscale (manual, on purpose)

Tailscale is not in Debian's repos; it comes from Tailscale's own
apt repo. The installer deliberately does not add third-party repos
or pipe scripts into a shell. Do it yourself from the official
instructions for Debian trixie on tailscale.com (verify the repo
lines there rather than trusting any copy, including this one):

```sh
# after adding their repo + key per tailscale.com:
sudo apt update && sudo apt install tailscale
sudo systemctl enable --now tailscaled
sudo tailscale up        # log in, approve the device
tailscale ip -4          # this laptop's tailnet IP, e.g. 100.x.y.z
```

Then point the agent at that IP — edit `/etc/feather/policy.json`
(as parent, with sudo), set `api.bind` to the `100.x.y.z` address.
Never `0.0.0.0`: the agent refuses non-loopback binds without a
token, and the token plus tailnet-only reach is the security model.
The child can join any Wi-Fi; your control path is the tailnet, not
the local network, and enforcement keeps running offline with the
last policy.

## 6. Start Feather, watch the dry-run

```sh
sudo systemctl start feather-agent feather-proxy
systemctl status feather-agent feather-proxy
journalctl -u feather-agent -u feather-proxy -f
curl http://127.0.0.1:8765/health
```

The watchdog is in **dry-run**: it logs `[dry-run] would kill …`
instead of killing. Log in as the child, start Sway (below), open
the allowed apps, and read that log. Extend `system_whitelist` in
the policy for any session helpers it would wrongly kill. Only when
the log is clean do you set `enforcement.watchdog_dry_run: false`
(or add `--enforce` to the unit) and restart the agent. Skipping
this step is how you kill the child's session plumbing.

One known gap: focus-time tracking needs the child's Sway socket at
a stable path. `agent.env` points `SWAYSOCK` at
`/run/user/<child-uid>/feather-swaysock`; the Sway config (shell
slice) must symlink the real `$SWAYSOCK` there at session start,
e.g. `exec ln -sf "$SWAYSOCK" "$XDG_RUNTIME_DIR/feather-swaysock"`.
Until that line exists, focus tracking idles and the agent logs it —
watchdog, quotas-by-process and the API still enforce.

## 7. The desktop session

There is no display manager (saves RAM and boot time on the HDD).
The child logs in on the TTY and Sway starts. Until the shell slice
provides its session entry, test by hand:

```sh
# as child:
sway
# inside Sway, in foot:
quickshell --version    # or: qs --version
foot                    # terminal check
firefox-esr             # browser check (policy/proxy wiring is its slice)
```

Audio is PipeWire + WirePlumber (user services, started with the
session). Wi-Fi is NetworkManager; the child joining networks is
allowed by a polkit rule in the install slice — joining Wi-Fi must
not need sudo, changing system settings must.

## 8. Updates: parent-approved, never automatic

No unattended-upgrades. Nothing installs itself on this laptop;
you approve every update, ideally over Tailscale/SSH from your PC.

Routine (weekly is plenty; security fixes are the reason not to
leave it for months):

```sh
sudo apt update
apt list --upgradable          # read what wants to change
apt policy quickshell          # backports moves faster; eyeball it
# snapshot first (section 9), then:
sudo apt full-upgrade
sudo systemctl restart feather-agent feather-proxy   # if python/policy changed
```

Rules that keep this boring:

- Never add `testing`/`sid` sources "just for one package". That is
  how stable installs break. Backports + the pin is the whole deal.
- If an upgrade wants to remove sway/quickshell or pull half of
  backports, say no, snapshot, and investigate with `apt policy`.
- Quickshell updates come from backports automatically *when you
  upgrade*, because of the 990 pin. Its dependencies stay at
  priority 100 unless apt needs a backport version to satisfy
  quickshell — check the transaction list before confirming.
- Reboot after kernel/systemd updates, at a time the child is not
  mid-lesson. `sudo needrestart` style prompts: just reboot.

Honest trade-off: parent-approved means security fixes wait for
you. If that starts to worry you, the middle ground is
`unattended-upgrades` restricted to the security suite only — your
call, not enabled here.

## 9. Snapshots on btrfs: snapper, with eyes open

You have btrfs root, so snapshots are cheap-ish — but on an HDD
they are not free, and Debian's plain layout limits the tooling:

- **Timeshift**: its btrfs mode expects Ubuntu's `@`/`@home`
  subvolume layout, which the Debian installer did not create. Its
  rsync mode works anywhere but copies the whole system — slow and
  space-hungry on this disk. Not recommended here.
- **Snapper** (what `--with-snapshots` installs): works on a plain
  btrfs root. One-time setup is manual on purpose:

  ```sh
  sudo snapper -c root create-config /
  sudo snapper -c root create --description "before first upgrade"
  sudo snapper -c root list
  ```

  Keep few snapshots (snapper's cleanup config; timeline snapshots
  every hour will fill an HDD — prefer manual snapshots before
  upgrades, maybe one weekly). Snapshots cover `/`, not a separate
  `/home` backup: the child's files still need a real backup
  (your PC over Tailscale/rsync is fine).

- **Rollback is manual.** There is no snapshot boot menu wired up
  (that needs grub-btrfs-style integration, not set up here).
  Rolling back means booting the Debian USB, mounting the btrfs
  root, and swapping subvolumes by hand. Practice that once in a
  VM or accept that snapshots here are "undo a bad upgrade with
  effort", not a magic button. A snapshot you have never restored
  is a hope, not a backup.

## 10. Troubleshooting

```sh
systemctl status feather-agent feather-proxy zramswap NetworkManager
journalctl -u feather-agent -b          # this boot's agent log
swapon --show                           # zram device present?
free -h                                 # RAM + zram swap
apt policy quickshell sway              # pinning still sane?
```

- **Agent will not start**: almost always `policy.json` missing or
  invalid — the journal names the exact validation error. Invalid
  policies are rejected on purpose; fix the typo, do not delete
  checks.
- **Proxy filters but visits do not report**: `proxy.env` token
  missing/mismatched. It must equal `api.token` in `policy.json`.
  Restart the proxy after any website-allowlist change; it loads
  the list once at start.
- **Sway starts but no sound**: check `systemctl --user status
  pipewire wireplumber` in the child's session.
- **Wi-Fi missing entirely**: firmware. Re-run with
  `--with-firmware` (needs `non-free-firmware` in sources), reboot.
- **Everything is slow**: it is an HDD. Check `free -h` first —
  if zram is full and the disk is swapping, the answer is fewer
  heavy apps (browser tabs), not more tuning.

## Files in this folder

```
GUIDE.md                              this file
install.sh                            dry-run by default, --apply to install
apt/feather-backports.sources         -> /etc/apt/sources.list.d/
apt/feather-backports.pref            -> /etc/apt/preferences.d/ (quickshell only)
systemd/feather-agent.service         -> /etc/systemd/system/ (root, dry-run kept)
systemd/feather-proxy.service         -> /etc/systemd/system/ (user feather, :3128)
sysctl/99-feather.conf                -> /etc/sysctl.d/ (zram-friendly tuning)
zram/zramswap.default                 -> /etc/default/zramswap (2GB zstd)
```
