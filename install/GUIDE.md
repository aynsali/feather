# Feather — Parent Install Guide

Feather turns an old laptop into a managed child's laptop:

- The child logs in to a simple Sway desktop.
- Websites only work if they are on **your allowlist** (a proxy enforces it).
- The child can join any WiFi, but cannot change system settings.
- You control the laptop from your own PC over **Tailscale** (no public IP
  needed): SSH, the parent dashboard, app on/off, usage times.
- Rules keep working with no internet. The laptop does not need your PC
  to be online.

You need: the laptop on charger, a USB stick (4 GB+), about 1–2 hours,
and your own PC. Commands you copy-paste look like this:

```sh
echo hello
```

Where you see `yourname`, replace it with your real parent admin username.

---

## 1. Before you start

1. **Back up anything on the laptop you care about.** Installing Artix
   erases the disk. Copy photos/files to a USB drive or your PC first.
2. Plug the laptop into the charger. Keep it plugged in for the whole job.
3. If you can, connect the laptop to your router with a network cable for
   the install. WiFi also works, cable is just fewer surprises.
4. Restart the laptop and enter BIOS/UEFI setup (usually `F2`, `F12`,
   `Del`, or `Esc` right after power-on; the first screen often says).
5. In BIOS, set a **BIOS/admin password** that only you know. Write it down
   somewhere safe. Without it, a clever child can boot from USB and bypass
   everything.
6. In BIOS, turn **USB boot OFF** and set boot order to the internal disk
   first. (You will turn USB boot on once, for the install, then off again.)
7. Decide two names now:
   - **Parent admin account** — yours, with sudo. Example: `yourname`.
   - **Child account** — the installer creates it. Default: `child`.

## 2. Install Artix Linux (base system)

Artix is Arch Linux without systemd. Instead of systemd it uses one of four
init systems. Feather supports all four.

**Which init should you pick? runit or OpenRC.** They are the simplest:
starting a service is one short command, and there is lots of help online.
runit is the lightest and fastest to boot on an old HDD. OpenRC is also
fine and very well documented. dinit and s6 work too, but s6 needs an extra
"compile the service database" step whenever services change, so pick s6
only if you already know it.

1. On your PC, download the Artix ISO that matches your choice, e.g.
   **artix-base-runit** or **artix-base-openrc**, from artixlinux.org.
2. Write the ISO to the USB stick (balenaEtcher, Rufus, or `dd`).
3. In the laptop BIOS, temporarily allow USB boot, boot from the stick.
4. Follow the Artix install guide for a basic install. Key choices:
   - Whole disk, one root partition, **ext4** is fine. You do not need a
     big swap partition — Feather sets up zram (compressed RAM swap).
   - Create **only your parent admin account** now, and add it to the
     `wheel` group so it can use sudo. Do **not** create the child account
     yet; the installer does that safely (no sudo).
   - Enable networking (NetworkManager if offered) so first boot has internet.
5. Reboot, remove the USB stick, and log in as your parent admin.
6. Go back into BIOS: **USB boot OFF again**, internal disk first.
7. Check internet works:

```sh
ping -c 3 artixlinux.org
```

If ping fails on WiFi, connect with:

```sh
nmcli device wifi list
nmcli device wifi connect "YourWiFiName" --ask
```

## 3. Copy the Feather project to the laptop

The project has folders built by different parts of the system:

```text
feather-child-laptop/
  configs/   child desktop look and settings
  agent/     enforcement agent + allowlist proxy
  browser/   Firefox rules
  parent/    dashboard (runs on YOUR pc, not the laptop)
  coding/    sandboxed coding app
  install/   this guide + installer  <- you are here
```

1. Copy the whole `feather-child-laptop` folder to the laptop — USB stick,
   or from your PC:

```sh
scp -r feather-child-laptop yourname@LAPTOP-IP:~/
```

2. On the laptop, go into the install folder:

```sh
cd ~/feather-child-laptop/install
chmod +x install.sh
```

## 4. Check first, change nothing (dry-run)

The installer is **dry-run by default**: it prints what it *would* do and
changes nothing. Always look before you apply.

1. Preflight report (system info, init detection, which parts are present):

```sh
./install.sh --preflight
```

2. Full dry-run:

```sh
./install.sh --parent-user yourname
```

3. Read the output. Lines starting with `[dry-run] would run:` are the
   changes it wants to make. `WARNING` lines need your attention — for
   example if a folder like `agent/` is still empty, that part is skipped
   and its service will not start until the files exist.

## 5. Run the installer for real

1. Apply it (this installs packages, so it can take a while on an HDD):

```sh
sudo ./install.sh --apply --parent-user yourname
```

What it does, in order: updates the system, installs Sway + apps
(Firefox, mpv, file manager, fonts, Tailscale, bubblewrap…), creates the
`child` account **without sudo**, copies the desktop configs, installs the
Feather agent and proxy as services for your init system, sets up zram,
lets the child join WiFi (but not change system network settings), installs
Firefox proxy rules, copies firewall rules (but does **not** load them yet),
and restricts SSH to your parent account.

Safety notes:

- Anything it replaces is first copied to
  `/root/feather-backups/<date-time>/`. Nothing is deleted.
- It never formats disks, never deletes users, and never logs you into
  Tailscale — that login is yours to do in step 6.
- Default seat manager is **seatd** (light, good for Sway). If your
  configs need elogind instead, add `--seat elogind`.

2. Set the child's password (pick one you know; the child uses it to log in):

```sh
sudo passwd child
```

3. Reboot and log in as yourself once, to check the system still boots:

```sh
sudo reboot
```

## 6. Tailscale: connect your PC and the laptop

Tailscale makes a private network between your devices, so you can reach
the laptop from anywhere without a public IP or router settings.

1. On the **laptop**, start the login:

```sh
sudo tailscale up --hostname=feather-laptop
```

2. Open the printed link, sign in (Google/GitHub/etc.), approve the device.
3. On **your PC**, install Tailscale from tailscale.com, sign in to the
   **same account**.
4. Check both see each other:

```sh
tailscale status
ssh yourname@feather-laptop
```

5. In the Tailscale admin console (login.tailscale.com), open the
   `feather-laptop` device and turn **off key expiry** for it. Otherwise
   the laptop silently drops off your network after some months.
6. Restrict who can reach the laptop. In the admin console, open
   **Access controls** and use an ACL like this (replace the email with
   your Tailscale login). This says: only you may reach the laptop's SSH
   (22) and Feather agent (8765) ports.

```json
{
  "acls": [
    {
      "action": "accept",
      "src": ["you@example.com"],
      "dst": ["feather-laptop:22", "feather-laptop:8765"]
    }
  ]
}
```

   If other family devices are on your tailnet, this ACL is what stops
   them from reaching the child's laptop. Keep your Tailscale account
   protected with a strong password + two-factor — it is now a key to
   the laptop. A fuller ready-made version (tagged device, child cannot
   initiate connections to your devices) is in
   `parent/tailscale/acl.example.hujson` (agent port **8765**, same as
   the dashboard connection settings).
7. Point the agent at the tailnet. By default it only listens on
   `127.0.0.1`. On the laptop, find its Tailscale address
   (`tailscale ip -4`, a `100.x.y.z` address), set `"bind"` to that
   address in `/etc/feather/policy.json`, and restart `feather-agent`
   (appendix). Then open the parent dashboard on your PC
   (`parent/dashboard/index.html`), set the agent URL to
   `http://feather-laptop:8765`, and paste the API token from
   `policy.json`.

## 7. First login as the child

1. Log out of your account. At the text login prompt, log in as `child`
   with the password from step 5.
2. Sway should start by itself on the first console. You should see the
   Feather desktop (bar at the top/bottom, wallpaper, launcher).
3. Join WiFi as the child — this must work without your password. Use the
   network icon/menu if the desktop has one, or open a terminal and run:

```sh
nmcli device wifi list
nmcli device wifi connect "WiFiName" --ask
```

4. Open Firefox and visit an allowed site. The allowlist lives in one
   place: `websites[]` in `/etc/feather/policy.json` (the installer
   created it from the example, with a random API token — the dashboard
   will ask for that token). Add sites from the parent dashboard, or
   edit the file directly:

```sh
sudo nano /etc/feather/policy.json
```

   After editing websites by hand, regenerate the Firefox rules and
   restart the proxy (appendix has per-init commands):

```sh
sudo python3 ~/feather-child-laptop/browser/firefox/generate_policies.py \
  --policy /etc/feather/policy.json \
  --out /etc/firefox/policies/policies.json
```

   Also check `apps[]` in the same file matches what is actually
   installed, and read `agent/README.md` before turning the watchdog
   from dry-run to enforcing.

Optional but recommended: install the sandboxed Code app by following
`coding/README.md` (root-owned launcher + desktop entry, starter files in
the child's `~/Code`). The installer already installed its packages
(bubblewrap, foot, micro, python).

Also generate the desktop wallpaper once, following
`configs/wallpaper/README.md`, or Sway will start with a plain background.

## 8. Turn on the firewall rules

The installer copied firewall rules but did not load them, because wrong
rules can lock you out of SSH. Do this step **sitting at the laptop
keyboard**, not over SSH.

1. Read the rules once:

```sh
cat /etc/feather/nftables.conf
```

   In plain words: nobody on WiFi/LAN can connect *in*; you can connect in
   only over Tailscale; the child cannot browse the web directly and must
   go through the allowlist proxy.
2. Check the syntax, then load:

```sh
sudo nft -c -f /etc/feather/nftables.conf
sudo nft -f /etc/feather/nftables.conf
```

3. Immediately test from your PC: `ssh yourname@feather-laptop` must still
   work, and Firefox on the laptop must still load allowed sites.
4. If something breaks, roll back at the laptop keyboard:

```sh
sudo nft delete table inet feather
sudo nft delete table inet feather_input
```

   That removes Feather's rules instantly (Tailscale's own rules are
   untouched). Fix the file, try again.
5. The rules also load at boot from `/etc/nftables.conf` via the nftables
   service the installer enabled. Reboot once and repeat the SSH test to
   prove boot-time loading works.

## 9. Verification checklist

Do not hand the laptop over until every box passes.

- [ ] **Allowed site works:** as child, open an allowlisted site in Firefox.
- [ ] **Blocked site is blocked:** as child, open a site *not* on the
      allowlist. Firefox shows a proxy/block page, not the site.
- [ ] **Proxy cannot be switched off:** as child, Firefox Settings →
      Network shows the proxy locked/greyed. `about:policies` lists it.
- [ ] **Direct web is blocked:** as child in a terminal,
      `curl https://example.com` fails (firewall), even though Firefox
      through the proxy works for allowed sites.
- [ ] **App kill from dashboard:** open an app as child, switch it off
      from the parent dashboard; it closes on the laptop.
- [ ] **SSH works for parent only:** `ssh yourname@feather-laptop` works
      from your PC; `ssh child@feather-laptop` is refused.
- [ ] **SSH not open on local WiFi:** from another device on the same
      WiFi (not Tailscale), connecting to the laptop's local IP port 22
      fails/times out.
- [ ] **Child can join new WiFi:** forget the network, rejoin as child
      with only the WiFi password — no admin password asked.
- [ ] **Rules work offline:** turn WiFi off (or reboot with router off).
      Desktop still starts, blocked things stay blocked, allowed local
      apps/videos still open. Turn WiFi back on; Tailscale reconnects by
      itself (`tailscale status` on your PC shows it online again).
- [ ] **Coding sandbox has no internet:** in the child's coding app
      terminal, `curl https://example.com` fails.
- [ ] **zram is on:** `zramctl` and `swapon --show` show a zram device.
- [ ] **Child has no sudo:** as child, `sudo whoami` fails, and
      `id child` does not list `wheel`.
- [ ] **Services survive reboot:** reboot, log in as child, repeat the
      allowed/blocked site test without touching anything as parent.

## 10. Updating the system later (as parent, over SSH)

Do this every few weeks. The child account cannot update anything.

1. From your PC:

```sh
ssh yourname@feather-laptop
sudo pacman -Syu
```

2. Read pacman's output. If it updated the kernel, reboot when the child
   is not using the laptop: `sudo reboot`.
3. After reboot, check Feather is healthy:

```sh
tailscale status
zramctl
```

   plus your init's service status command (appendix), and one
   allowed/blocked site test.
4. To update Feather itself: copy the new project folder over, then
   dry-run first, then apply — same as steps 4–5. Re-running the installer
   is safe; it backs up what it replaces and keeps your edited files in
   `/etc/feather/` (env files and allowlist are never overwritten).

## 11. Troubleshooting

| Problem | Likely cause | Fix |
|---|---|---|
| Black screen / Sway won't start after child login | seatd not running, or child not in `seat` group | Log in as parent on tty2 (`Ctrl+Alt+F2`). Check service: appendix commands for `seatd`. Check `id child` includes `seat`, `video`, `audio`. Try `sway` manually as child to see the error. Last resort: reinstall with `--seat elogind`. |
| No sound | PipeWire not running in the child's session | PipeWire runs per-user, not as a system service. The desktop configs should start `pipewire`, `wireplumber`, `pipewire-pulse` at login. Check as child: `pgrep -a pipewire`. Check volume/mute in the bar or `wpctl status`. |
| Tailscale shows laptop offline | Key expired, daemon stopped, or no internet on laptop | On laptop: `sudo tailscale status`. Restart the tailscaled service (appendix). If it asks to log in again, redo step 6 and disable key expiry. Check the laptop clock is right (`date`) — wrong time breaks logins. |
| Hotel/school WiFi: connected but no internet (captive portal) | Portal login page is not on the allowlist | As child, open `http://neverssl.com` in Firefox to trigger the portal page. If the proxy blocks it, add the portal domain to `websites[]` in `/etc/feather/policy.json`, regenerate Firefox policies (step 7), restart the proxy, finish portal login, then remove it if you like. Note: automatic captive-portal mode is designed in `browser/README.md` but not implemented yet, so this manual step is the current way. |
| Firefox: "proxy server is refusing connections" | feather-proxy service is down | Check/restart `feather-proxy` (appendix). Read its log: `/var/log/feather-proxy.log` (OpenRC/dinit) or `sv status feather-proxy` output (runit). |
| Child asked for admin password to join WiFi | Polkit rule not loaded or polkit agent missing | Check `/etc/polkit-1/rules.d/49-feather-child-wifi.rules` exists and names the right child user. Reboot after installing it. `nmcli` in a terminal should work without a password prompt. |
| SSH stopped working after firewall step | Rules loaded wrong, or Tailscale down | At the laptop keyboard: `sudo nft delete table inet feather` and `sudo nft delete table inet feather_input`, then `tailscale status`. Fix rules, reload, retest (step 8). |
| Everything is slow | HDD + 4 GB RAM limits; zram off | Confirm `zramctl` shows swap. Close extra Firefox tabs. This hardware will never be fast — Feather's light desktop is the mitigation, not a cure. |
| Installer warns a package name failed | Artix repo naming differs for your init | `pacman -Ss <name>` to find the right package (pattern: `<daemon>-<init>`, e.g. `seatd-runit`), install it, re-run the installer. |

## 12. Honest limits

Read this before trusting Feather with anything important.

- **Physical access wins eventually.** BIOS password + USB boot off stops
  casual bypass, not a determined person with a screwdriver (disk removal,
  BIOS reset). Feather is a parenting tool, not a prison.
- **Other devices are not controlled.** A friend's phone or a school
  computer is outside Feather. The allowlist only governs this laptop.
- **DNS is pinned to one family-filtered resolver (1.1.1.3)** so the
  firewall can allow DNS to that server only. Router-local names will
  not resolve, and captive portals need the manual steps in the
  troubleshooting table.
- **The proxy controls web browsing, not all networking.** The fallback
  firewall blocks the child's direct web ports (80/443) and DNS-over-TLS,
  but plain DNS stays allowed (captive portals need it), and an app using
  some other port is not stopped by these rules alone. App control comes
  from the agent/dashboard side; keep the installed app set small.
- **Allowlist mistakes happen both ways.** A needed school site may be
  blocked until you add it; an allowed site may link somewhere you would
  not have allowed. Review the list now and then.
- **Your accounts are the keys.** Whoever controls your Tailscale account
  or parent password controls the laptop. Use strong passwords and
  two-factor authentication.
- **Updates need you.** The child cannot update the system, so security
  updates wait until you SSH in (step 10). Do not skip this for months.
- **Old hardware fails.** HDDs die. Keep the child's important files
  backed up somewhere else; Feather does not back anything up.
- **No location tracking, no screen spying** is installed by this
  installer. What the agent/dashboard record is defined by those parts of
  the project — read their docs so you know exactly what you can see.

---

## Appendix: service commands per init

Replace `feather-agent` with `feather-proxy`, `tailscaled`, `seatd`,
`NetworkManager`, `sshd`, or `nftables` as needed.

```sh
# OpenRC
rc-service feather-agent status
sudo rc-service feather-agent restart
rc-update show default

# runit
sv status feather-agent
sudo sv restart feather-agent
ls /etc/runit/runsvdir/default

# dinit
dinitctl status feather-agent
sudo dinitctl restart feather-agent

# s6 (see services/s6/README.md for enabling new services)
s6-rc -a list
sudo s6-db-reload
```

Useful files:

| File | What it is |
|---|---|
| `/etc/feather/agent.env`, `proxy.env` | Agent/proxy settings (yours to edit) |
| `/etc/feather/policy.json` | Apps, websites, schedule, API token (parent-owned) |
| `/etc/feather/nftables.conf` | Firewall rules (also copied to `/etc/nftables.conf`) |
| `/etc/firefox/policies/policies.json` | Firefox proxy lock |
| `/etc/polkit-1/rules.d/49-feather-child-wifi.rules` | Child WiFi permission |
| `/root/feather-backups/<date-time>/` | Backups from each installer run |
| `/var/log/feather-agent.log`, `feather-proxy.log` | Logs (OpenRC/dinit) |
