# Feather coding roadmap — Python → Linux → Arduino → real projects

Four stages, unlocked by the parent from the dashboard, one at a time.
The child always works in the same place — the sandboxed **Code** app
(foot + micro + bubblewrap, see [README.md](README.md)) — and each stage
only adds what the parent has approved. Nothing here needs internet
inside the sandbox at any stage; parents preinstall everything.

**Dashboard/policy suggestion for the Feather agent:** one integer field,
`coding_stage` (1–4, default 1). The agent maps it to concrete switches:

| `coding_stage` | Agent does |
|---|---|
| 1 | Default Code app. Nothing extra. |
| 2 | Default Code app + parent installs offline docs/man pages (below). No sandbox change. |
| 3 | Creates root-owned `/etc/feather/code-arduino-approved`, adds `--arduino` to the Code desktop entry, ensures `arduino-cli` + cores/libraries are preinstalled and the udev rules + `uucp` group are in place. Removing the flag (or the `--arduino` arg) revokes serial access at next launch. |
| 4 | Same as 3, plus parent-approved extra libraries/hardware per project. |

Stage is a *parenting* gate, not a security boundary by itself: the
sandbox rules (no network, `~/Code` only) hold at every stage. The only
stage that widens the sandbox at all is Stage 3's serial-device bind,
and only for the approved board nodes (see README threat note).

---

## Stage 1 — Python basics

**Where:** Code app, micro editor, `python3` in the sandbox terminal.
Standard library only — it is huge (`random`, `math`, `time`, `pathlib`,
`json`, `csv`, `turtle` code, …) and needs no installs. Offline reference:
`python3 -m pydoc <thing>` inside the sandbox, plus parent-dropped HTML
docs in `~/Code/docs/`.

**Goals:** print/input, variables, `if`, loops, lists/dicts, functions,
reading error messages without fear, saving/running/editing a file.

**Projects:** `starter/hello.py` → [python/guess-number](python/guess-number/)
→ quiz with score → [python/file-organizer](python/file-organizer/)
(preview-first, only inside `~/Code`) → [python/turtle-drawing](python/turtle-drawing/)
(read/predict the drawing; the window itself needs a parent display
session — the sandbox has no display on purpose, see python/README.md).

**pygame-ce, honestly:** the hardware is fine — pygame-ce is a light SDL2
library, and a 2D bouncing ball at 60 fps is trivial for the HD 620 /
4 GB machine (it is not an Electron-class load; the installed package is
tens of MB). The real limit is the sandbox fence: pygame-ce opens a
window, and the sandbox deliberately has no display access. So
[python/bouncing-ball](python/bouncing-ball/) ships with a headless
`--check` mode that runs inside the sandbox (physics + import test), and
the windowed game is a parent-supervised display session. If pygame-ce
is used, the **parent preinstalls it** system-wide (Arch package or a
parent-managed venv bound read-only — never `pip` in the sandbox; import
name is `pygame`). Treat it as a Stage 1 *treat* / Stage 4 tool, not a
reason to punch a display hole in the sandbox.

**Parent unlock criteria → Stage 2:** child can write a 30–80 line
program alone, explain what a loop and a function do in their own words,
and fix a simple error from the message (line number) without help.

## Stage 2 — Linux terminal skills (inside the sandbox)

**Where:** the same sandboxed shell. It is a real bash with real coreutils
(read-only `/usr`), so skills transfer 1:1 to real Linux — but every
mistake is contained in `~/Code` and a tmpfs home. This is the safest
possible place to learn the terminal: `rm -rf` can only hurt their own
code folder (parent backs that up), and there is no network, no sudo,
no real home to damage.

**Safe curriculum, in order:**

1. Moving around: `pwd`, `ls`, `ls -la`, `cd`, `cd ..`, tab completion,
   up-arrow history, `clear`.
2. Files: `cat`, `less`, `head`/`tail`, `cp`, `mv`, `mkdir`, `rm`
   (and why `rm` has no undo), `touch`, wildcards `*.py`.
3. Looking inside: `grep -n`, `wc -l`, `diff`, `file`.
4. Pipes & redirect: `ls | wc -l`, `python3 game.py > scores.txt`,
   `>>` append vs `>` overwrite.
5. Permissions, gently: `ls -l`, what `rwx` means, `chmod +x script.py`,
   shebang `#!/usr/bin/env python3`, running `./script.py`.
6. Processes: `ps`, Ctrl+C, Ctrl+Z/`fg` (inside the sandbox only —
   host processes are invisible, which is itself a lesson).
7. Help, offline: `man ls`, `ls --help`, `python3 -m pydoc`. Parent
   preinstalls `man-db` + `man-pages` so `man` works with no network;
   check the sandbox can read them (they live under `/usr`, already
   bound read-only).
8. A first shell script: `#!/bin/sh`, variables, `for` loop over files,
   e.g. back up `~/Code` projects into `~/Code/backup-YYYY-MM-DD/`.

**Explicitly not in the curriculum** (not available in the sandbox, by
design): `sudo`, `pacman`, `curl`/`wget`/network tools, editing anything
outside `~/Code`, user/group administration. If the child asks, that is
a good conversation, not a sandbox change.

**Projects:** tidy `~/Code` with one folder + README per project; a
backup script; a "word counter" pipeline for a story they wrote;
`grep` treasure hunt in a parent-dropped text file.

**Parent unlock criteria → Stage 3:** child navigates confidently,
uses pipes/redirect on purpose, writes and runs a small shell script,
and has shown care with `rm`/`mv` (preview/`ls` first). Also practical:
a board + cable + basic parts are actually in hand, and an adult can be
around for first wiring.

## Stage 3 — Arduino (arduino-cli, not the IDE)

**Tool choice:** `arduino-cli`, **not** Arduino IDE 2. IDE 2 is an
Electron app — the same weight class this laptop already rejects for
code editors (hundreds of MB RAM, slow cold start on HDD) — while
arduino-cli is a single small binary that does the same compile/upload
work from the terminal the child already knows. Editing stays in micro.

**Offline by construction:** the parent, once, with network, installs
arduino-cli and pre-downloads the board core(s) and libraries; after
that, compile/upload/monitor need no network at all (compilation works
offline once cores/libraries are installed). Layout the launcher expects:

- Preferred: parent installs into the read-only shared dir
  `/usr/local/share/feather/arduino/{data,user}` (visible in the sandbox
  via the read-only `/usr` bind; the launcher points
  `ARDUINO_DIRECTORIES_DATA`/`_USER` there automatically when present).
- Fallback: `~/Code/arduino-data/{data,user}` (writable; simpler, but
  the child could delete/tamper with their own toolchain — self-harm
  only, no privilege gain).
- Downloads staging is forced to tmpfs, update notifications off: a
  stray `core install` inside the sandbox fails harmlessly offline.

Parent one-time setup (network, over SSH, as parent — exact commands in
[arduino/README.md](arduino/README.md)): install `arduino-cli`
(Arch/Artix package if available, else the official release binary into
`/usr/local/bin`), `arduino-cli core update-index`,
`arduino-cli core install arduino:avr` (Uno/Nano/Mega; add the ESP32
core only if that board is approved — it is a much larger download),
`arduino-cli lib install "DHT sensor library" "Adafruit Unified Sensor"`,
install [arduino/99-feather-arduino.rules](arduino/99-feather-arduino.rules),
add the child to group `uucp`, copy the starter sketches + core examples
into `~/Code/arduino/` so docs/examples are available offline.

**Child flow (no network):** plug board in → launch Code (Stage 3 adds
`--arduino`) → `arduino-cli board list` → edit sketch in micro →
`arduino-cli compile --fqbn arduino:avr:uno blink` →
`arduino-cli upload -p /dev/ttyACM0 --fqbn arduino:avr:uno blink` →
`arduino-cli monitor -p /dev/ttyACM0 --config baudrate=9600`
(Ctrl+C to stop; monitor and upload cannot share the port).
Serial-monitor alternatives if arduino-cli's is awkward: `tio` or
`picocom` (parent-installed, tiny) — e.g. `tio -b 9600 /dev/ttyACM0`.

**Goals:** `setup()`/`loop()`, digital in/out, `Serial.println`
debugging, analog reading, PWM, wiring safely (power off while wiring,
resistors with LEDs, never power motors from a pin).

**Projects:** [arduino/](arduino/) starters in order — blink →
button+LED → ultrasonic distance → DHT sensor → servo sweep.

**Parent unlock criteria → Stage 4:** child wires the starter circuits
from the notes alone, uploads and reads serial output unaided, and
explains voltage/current/resistor in simple words. Plus: a real project
idea they actually want, and a parts list a parent has approved.

## Stage 4 — Real projects

**Where:** everything above, combined: Python on the laptop + Arduino
sensing/acting, one folder per project with a README (template in
[projects/_template](projects/_template/README.md)), gradual builds in
[projects/README.md](projects/README.md) (weather station, plant
monitor, robot car, …). Parent approves each project's hardware list
before buying; new libraries are parent-preinstalled like Stage 3.

**Goals:** plan → wire → code → test → write down what was learned;
combine sensors; log data to a file in `~/Code` and graph/read it with
Python; finish things, not just start them.

**Unlock criteria:** this is the top stage — "unlocking" becomes
per-project approval (hardware, cost, any new library, any request that
would widen the sandbox, which should still be refused by default).
