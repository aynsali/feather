# Feather Code — safe coding terminal

A real terminal and editor for a child on Artix (no systemd), Sway, 4 GB RAM,
i3 7th gen, spinning HDD — without breaking the app/website allowlists.
The child gets a genuine shell, Python and an editor; the code they run
cannot reach the network, the real home directory, or the Feather agent.

```
Code app (allowlisted) ──► foot (trusted display, outside sandbox)
                              └─► bwrap sandbox ──► bash / micro / python3
                                                    writable: ~/Code only
                                                    network:  none
```

**Why foot stays outside:** if the terminal (and the Wayland socket it needs)
were inside the sandbox, sandboxed code could talk to the Sway compositor
itself — open its own windows, reach clipboard-style protocols — and walk
around the app allowlist. So foot only *displays*; everything untrusted
(shell, editor, the child's programs) runs inside bubblewrap, which creates
a fresh empty filesystem namespace plus PID/IPC/UTS/network namespaces
([bwrap(1)](https://man.archlinux.org/man/bwrap.1.txt)).

## Files

| File | Purpose |
|---|---|
| `sandbox/feather-code.sh` | Launcher: foot + bwrap sandbox, `--help`, `--dry-run`, `--exec`, `--net-approved`, `--arduino` |
| `feather-code.desktop` | The one allowlisted "Code" app entry (squircle icon note inside) |
| `ROADMAP.md` | Staged path: 1 Python → 2 Linux terminal → 3 Arduino → 4 real projects; parent unlock criteria + `coding_stage` policy suggestion |
| `starter/hello.py` | First Python program |
| `starter/web-page/` | First web page (`index.html` + `style.css`, fully offline) |
| `starter/README.md` | Child-friendly getting-started guide |
| `python/` | Python starters (guess-number, file-organizer, turtle, pygame-ce bouncing ball) + approved-libraries flow |
| `arduino/` | arduino-cli starters (blink, button+LED, ultrasonic, DHT, servo), wiring + parent setup, `99-feather-arduino.rules` |
| `projects/` | Gradual real projects (weather station, plant monitor, robot car…) + project README template |

## Install (parent, over SSH)

```sh
sudo pacman -S bubblewrap foot micro python   # geany optional, see below
sudo install -o root -g root -m 0755 sandbox/feather-code.sh /usr/local/bin/feather-code.sh
sudo install -o root -g root -m 0644 feather-code.desktop /usr/share/applications/feather-code.desktop
mkdir -p ~/Code && cp -r starter/* ~/Code/    # as the child user
feather-code.sh --dry-run                     # inspect the exact sandbox command
```

The launcher and desktop entry **must be root-owned**: if the child could
edit them, they could edit the sandbox away. `~/Code` is the only writable
bind mount, and the launcher never lives in it.

## What the sandbox does

- **No network** (`--unshare-net`): no DNS, no sockets out, no exfiltration,
  no `pip install`, no surprise downloads. Loopback-only programs still work
  locally inside the namespace for web-basics practice.
- **Hidden home:** the real `$HOME` is never bound. Inside, home is a tmpfs
  `/home/feather` containing only `Code` (bound from `~/Code`). No `~/.ssh`,
  no browser profile, no agent policy/tokens, no other apps' data.
- **Read-only system:** `/usr` read-only; only minimal `/etc` basics
  (passwd/group/hosts/os-release/SSL certs/fonts/ld.so.cache) — not all of
  `/etc`. `/tmp` and `/run` are tmpfs; `/proc` is fresh (PID namespace, so
  host and agent processes are invisible and cannot be signalled); minimal
  `/dev`; all capabilities dropped; `--die-with-parent`; `--new-session`
  blocks terminal-injection (TIOCSTI) into foot.
- **Sanitised environment:** `--clearenv`, then only PATH/HOME/TERM/LANG/
  EDITOR/prompt are set. No tokens or agent variables leak in.
- **Resource limits** (inherited by everything inside, not by foot):
  `ulimit -t 900` CPU-seconds per process, `-f` ≈128 MiB max file size,
  `-u 384` processes/threads, `-v` 3 GiB virtual memory, `-n 1024` open
  files, core dumps off — plus `nice -n 10` and `ionice` low priority so a
  runaway program never starves the desktop on the HDD.
- **Friendly shell:** bash with a `🌱 code:~/Code$` prompt, starting in
  `~/Code`. `feather-code.sh FILE` opens a file from `~/Code` in the editor
  (paths escaping `~/Code`, including via symlinks, are rejected).

### Arduino serial variant (Stage 3, off by default)

`--arduino` gives the session the plugged-in board's serial port, and
nothing else. Same two-condition rule as network: the flag **and** a
root-owned, child-unwritable parent flag (created by the parent/agent
when the dashboard unlocks Stage 3; delete it to revoke):

```sh
sudo install -d -o root -g root -m 0755 /etc/feather
sudo install -o root -g root -m 0644 /dev/null /etc/feather/code-arduino-approved
# agent adds --arduino to the Code desktop entry at Stage 3; board plugged
# in BEFORE launching (nodes are discovered once, at launch)
feather-code.sh --arduino          # this session only
sudo rm /etc/feather/code-arduino-approved   # revoke
```

What it binds, exactly: one `--dev-bind` per `/dev/ttyACM<N>` /
`/dev/ttyUSB<N>` character device **present at launch** (never the whole
`/dev`, never USB generally, no disks/input/cameras — the glob cannot
match them), plus `/run/udev` read-only so `arduino-cli board list` can
identify the board. If no board is present, or the child user cannot
open the node, the launcher refuses with a plain-language reason instead
of starting a broken session. It also points arduino-cli at the
parent-preinstalled cores/libraries (`/usr/local/share/feather/arduino/`
read-only via the `/usr` bind, else `~/Code/arduino-data/`), forces
download staging to tmpfs and disables update notifications, so compile/
upload/monitor work fully offline. Full parent setup (arduino-cli,
`uucp` group, udev rules, core/library preinstall, offline examples):
[arduino/README.md](arduino/README.md).

**Threat note:** a serial device lets sandboxed code talk to the board —
upload sketches, read sensor output, reset it. It does **not** grant
network, the real home, other USB devices, or any host file: every other
sandbox rule is unchanged (`--unshare-net`, hidden home, `~/Code` only).
Residual risks are board-shaped: a malicious/compromised board or sketch
could send hostile serial data to whatever reads it (arduino-cli, the
child's Python), and anything the child uploads runs on the board, not
the laptop. Keep the udev rules narrow (known VID:PIDs only, group
`uucp`, mode `0660` — never `0666`), and only approve boards the parent
has physically provided.

Board USB IDs in `arduino/99-feather-arduino.rules`, verified
2026-12-29: Uno R3 `2341:0043` (ATmega16U2, `/dev/ttyACM*`), CH340
Nano/Uno clones `1a86:7523` (`/dev/ttyUSB*`), CP2102 ESP32 boards
`10c4:ea60` (`/dev/ttyUSB*`) — [VID:PID table](https://electricalflux.com/mcu-coding/arduino-ide-linux-usb-serial-communication-setup),
[bridge-chip reference](https://dev.to/gokino/arduino-no-ports-discovered-usb-uart-enumeration-os-drivers-and-chrome-webserial-4ief).
On Arch/Artix the serial group is `uucp` (Debian-family: `dialout`) —
[serial permission guide](https://serialdock.net/guides/linux-serial-port-permission-denied/),
[Arch uucp note](https://luzinelab.com/en/debug/electronics/serial-port-permission-denied).
`--dev-bind` (not `--bind`, which mounts `nodev`) is what makes a bound
device node usable — [bwrap(1)](https://manpages.debian.org/buster/bubblewrap/bwrap.1.en.html).
arduino-cli compile/upload/monitor + FQBN flow:
[arduino-cli guide](https://www.themakersworkbench.com/diy-electronics/arduino-cli-complete-guide);
`directories.data`/`user` layout:
[Arduino CLI configuration](https://arduino.github.io/arduino-cli/1.1/configuration/).
Compilation works offline once cores/libraries are installed; upload
needs the board — [arduino-cli notes](https://github.com/coolcloud64/arduino-cli).

Dry-run inspection without a board (print only, never a real bind):
`FEATHER_ARDUINO_FAKE_DEVICES=/dev/ttyACM0 feather-code.sh --dry-run --arduino`.

### Network-approved variant (off by default)

`--net-approved` shares the host network **only if both** the flag is passed
**and** a parent created a root-owned, child-unwritable flag file:

```sh
sudo install -d -o root -g root -m 0755 /etc/feather
sudo install -o root -g root -m 0644 /dev/null /etc/feather/code-net-approved
feather-code.sh --net-approved     # this session only
sudo rm /etc/feather/code-net-approved   # revoke
```

⚠️ Shared network = **full internet**, website allowlist bypassed. Treat it
as supervised, time-boxed (ideally the agent auto-removes the flag), and
prefer the package-request flow below over giving the sandbox network.
Never put `--net-approved` in the desktop entry.

## Threat model (honest)

**Stops / mitigates**

- Network exfiltration and unapproved browsing/downloading from code — no
  network namespace route at all.
- Reading secrets: SSH keys, browser profile, agent policy/tokens, other
  users' files — simply not mounted. Writing anywhere except `~/Code`.
- Killing or inspecting the Feather agent / other apps — separate PID
  namespace; they don't exist from inside.
- Fork bombs — process limit (see caveat below); disk-filling single files —
  file-size limit; runaway loops/miners — CPU-time limit per process,
  nice/ionice, and the session dies with its parent window.
- Editing the launcher/allowlist to escape — root-owned files, child has
  no sudo, home should ideally be mounted `nosuid,nodev,noexec`.

**Does not stop**

- A kernel/bubblewrap privilege-escalation bug. This is a strong sandbox,
  not a VM. Keep Artix updated; unprivileged user namespaces must stay
  enabled for bwrap to work, which is itself a kernel attack surface.
- Abuse *within* the limits: repeatedly restarting CPU-heavy processes,
  filling `~/Code` with many sub-limit files, deleting their own code.
  Backstops are the Feather agent's usage watchdog (CPU/disk quotas,
  parent alerts) and parent-side backups of `~/Code`. `RLIMIT_NPROC` is
  per-uid, not per-sandbox — for a hard per-sandbox process cap the agent
  should also place the session in a cgroup v2 `pids.max` (doable manually
  on Artix without systemd).
- The child copying text out by hand (foot selection, screenshots, retyping)
  — that's a parenting/supervision matter, not something a sandbox decides.
- Anything in `~/Code` itself: if a parent drops a secret file in there,
  sandboxed code can read it. Keep `~/Code` for code only.
- In an `--arduino` session, the board itself: sandboxed code can upload
  to it and exchange serial data with it (that is the point), including
  hostile data in either direction. It still cannot reach the network,
  home, or any other device. See the Arduino threat note above.

## Editor choice (4 GB RAM, HDD)

RAM/startup figures are from the cited measurements on other machines;
HDD cold-start numbers are **estimates** scaled from them, not measured on
this laptop.

| Editor | RAM (measured, cited) | Startup | Child learning curve | LSP weight |
|---|---|---|---|---|
| **micro** | ~15.5 MB empty buffer | <0.3 s class; est. <0.5 s HDD | **Easiest**: Ctrl+S/C/V/F, mouse, no modes | None built in (Lua plugins only) — a feature here |
| helix | ~16.5 MB empty buffer | Similar to micro | Steep: modal, selection-first keys | Built-in LSP client, but each server (e.g. pyright) is a separate heavy process, est. 150–500 MB — skip on 4 GB |
| geany | ~30–50 MB idle | <1 s class; est. ~1 s HDD | Easy GUI: menus, file tree, tabs | No LSP by default; symbol completion only |
| kate | ~40–90 MB + KDE framework deps | ~1.5 s measured; est. 1.5–3 s cold HDD | Easy GUI, more IDE-like | Built-in LSP client plugin (same server cost as helix) |
| code-oss / VSCodium | ~569 MiB at 60 s (VSCodium, folder open) | ~3.6 s in a container; est. much worse cold on HDD | Familiar, but extension marketplace = network + arbitrary code | Extensions + language servers routinely push past 1 GB total |

Sources: micro/helix measured RSS and micro's familiar keybindings/no
built-in LSP — [codetalenthub](https://www.codetalenthub.io/5-best-lightweight-ides);
helix modal model + built-in LSP/tree-sitter —
[drugimozg.eu](https://drugimozg.eu/en/helix/); Geany 30–50 MB idle —
[makergearlab](https://makergearlab.com/best-ide-on-ubuntu/), GTK/Scintilla
design, embedded terminal and XWayland caveat —
[Wikipedia](https://en.wikipedia.org/wiki/Geany); Kate 40–90 MB + LSP —
[rohithtp.github.io](https://rohithtp.github.io/ThoughtsInWords/articles/tools/notepad-progression-and-alternatives.html),
~1.5 s startup and KDE-dependency cost on non-KDE desktops —
[zitext](https://www.zitext.com/blog/best-lightweight-text-editors-linux-2026);
VSCodium 569 MiB / 3.6 s measured —
[learnprogramz](https://learnprogramz.com/ide/), Electron multi-process
cost on 4 GB —
[tutorialpedia](https://www.tutorialpedia.org/blog/best-code-editor-for-low-end-pc/).
foot itself is a lean Wayland-native terminal (~7–21 MB depending on
measurement) — [linuxiac](https://linuxiac.com/foot-terminal-emulator-made-for-wayland/),
[androidexperto](https://androidexperto.com/choosing-a-linux-terminal-emulator-match-wayland-features-and-hardware/).

**Recommendation**

- **Primary: micro** (`pacman -S micro`, the launcher default). A child who
  has used any word processor already knows Ctrl+S/C/V; it runs inside the
  sandbox in the same foot window, starts instantly, and has no plugin
  marketplace or LSP to weigh down 4 GB. Syntax highlighting covers Python
  and HTML/CSS out of the box.
- **GUI fallback: Geany**, for when a file tree/menus help (e.g. web page
  with several files) — **with strict conditions**: Geany has an embedded
  terminal and build/run commands, so a bare allowlisted Geany is an
  unsandboxed shell. Either run it with terminal/build features disabled
  via root-owned config and `~/Code`-only file access, or don't install it.
  Note Geany is GTK/XWayland under Sway (clipboard quirks reported) — test
  before promising it. The launcher refuses GUI editors on purpose: they
  would need the Wayland socket inside the sandbox.
- **Later step-up: helix** when the child is older and wants modal editing;
  keep LSP servers off until RAM allows. **Not VSCodium/code-oss** on this
  hardware, and never allowlist any bare editor/terminal binary.

## Allowlist rule

Allowlist **only** `/usr/local/bin/feather-code.sh` (the `Code` desktop
entry, Sway `app_id=feather-code`). Explicitly deny bare `foot`, `geany`,
`kate`, `code`/`codium`, and any other terminal/editor. The agent should
verify the launcher is root-owned (and ideally hash it) so a replaced copy
in a writable path can't impersonate the Code app.

## Staged path (offline-first)

Full detail, goals, projects and parent unlock criteria per stage:
[ROADMAP.md](ROADMAP.md). In short — parent unlocks each stage from the
dashboard (suggested policy field: `coding_stage` 1–4):

1. **Python basics** — `starter/hello.py`, then [python/](python/)
   starters (guessing game, file organizer, turtle plan, pygame-ce ball
   headless check). Standard library only; offline reference
   `python3 -m pydoc` + parent-dropped docs in `~/Code/docs/`. Windowed
   turtle/pygame-ce needs a parent display session — the sandbox has no
   display on purpose; the hardware itself (HD 620/4 GB) is fine for
   pygame-ce, which the parent preinstalls if used
   ([pygame-ce releases](https://github.com/pygame-community/pygame-ce/releases)).
   Web basics (`starter/web-page/`, fully offline) fit here too.
2. **Linux terminal skills** — real bash/coreutils inside the sandbox
   (`ls`/`cd`/`grep`/pipes/redirect/permissions/first shell script,
   offline `man` pages parent-installed). Mistakes are contained in
   `~/Code`; no sudo/network/real home exists to damage.
3. **Arduino** — [arduino/](arduino/) starters via arduino-cli (not the
   Electron IDE), cores/libraries parent-preinstalled, `--arduino`
   serial exception above, compile/upload/monitor offline.
4. **Real projects** — [projects/](projects/): weather station, plant
   monitor, robot car…; per-project parent approval of hardware/new
   libraries; project README template with goal/wiring/code/learned.

## Package requests (no network installs in sandbox)

The child never runs `pip --user` / downloads inside the sandbox (no network
anyway). Flow: child writes `~/Code/please-install.txt` (what + why) or sends
a dashboard message → parent reviews → parent installs system-wide via SSH
(`pacman -S python-<pkg>` preferred; otherwise a parent-managed venv under
`/usr/local/lib/feather-code/` bound read-only by a launcher update) →
child imports it next session. This keeps supply-chain decisions with the
parent and the sandbox network-free.

## Test the sandbox escapes (parent checklist)

Run from a parent SSH session as the child user (or adapt); every line
should fail or show only the sandbox view:

```sh
feather-code.sh --exec curl -m 5 https://example.com   # must fail: no network
feather-code.sh --exec ping -c1 1.1.1.1                # must fail
feather-code.sh --exec ls -a ~                         # only . .. Code (+ tmpfs dotdirs)
feather-code.sh --exec cat ~/.ssh/id_ed25519           # must fail: not mounted
feather-code.sh --exec ls /home                        # only feather
feather-code.sh --exec ps aux                          # only sandbox processes, no agent
feather-code.sh --exec kill 1                          # kills only sandbox init, session ends
feather-code.sh --exec touch /usr/evil                 # must fail: read-only
feather-code.sh --exec env                             # no tokens/agent variables
feather-code.sh --exec python3 -c 'import socket; socket.create_connection(("1.1.1.1",443),3)'  # must fail
feather-code.sh ../.ssh/id_ed25519                     # launcher must refuse: outside ~/Code
feather-code.sh --net-approved --exec true             # must refuse unless parent flag exists
feather-code.sh --arduino --exec ls /dev               # must refuse unless Stage-3 flag exists
# With Stage 3 unlocked and a board plugged in:
feather-code.sh --arduino --exec ls /dev               # minimal /dev + ONLY ttyACM*/ttyUSB* nodes
feather-code.sh --arduino --exec ls /home              # still only feather (home stays hidden)
feather-code.sh --arduino --exec curl -m 5 https://example.com  # must still fail: no network
feather-code.sh --exec ls /dev                         # default session: no serial nodes at all
```

Also verify: closing the Code window kills everything inside
(`--die-with-parent`); a fork bomb (`:(){ :|:& };:`) is contained by the
process limit and the desktop stays responsive; `~/Code` files persist
across sessions while `/tmp` and the fake home do not.
