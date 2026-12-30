# Python starters (Stage 1, grows into Stage 4)

Standard library first — it needs no installs and no network, and it is
plenty for a long time. One folder per project; copy them into `~/Code`.

| Project | Run | Teaches |
|---|---|---|
| [guess-number/](guess-number/guess_number.py) | `python3 guess_number.py` | `random`, loops, `if`, input errors |
| [file-organizer/](file-organizer/file_organizer.py) | `python3 file_organizer.py` (preview; `--do-it` to move) | `pathlib`, dicts, safe file handling — only inside its own folder in `~/Code` |
| [turtle-drawing/](turtle-drawing/turtle_drawing.py) | `python3 turtle_drawing.py` | loops, lists, geometry — see display note below |
| [bouncing-ball/](bouncing-ball/bouncing_ball.py) | `python3 bouncing_ball.py --check` | game loop, physics, pygame-ce — see display note below |

Plus `../starter/hello.py` (very first program) and
`../starter/web-page/` (first web page).

## Folder layout in ~/Code

```
~/Code/
  hello.py  web-page/            <- starter
  guess-number/  file-organizer/  turtle-drawing/  bouncing-ball/
  arduino/                       <- Stage 3 sketches (copied by parent)
  my-project/                    <- one folder per own project + README.md
  docs/                          <- parent-dropped offline docs
  please-install.txt             <- "please install X because…" requests
```

## Display note (turtle & pygame-ce) — honest version

The Code sandbox has **no display/window access on purpose**: giving
sandboxed code the Wayland socket would let it open its own windows and
walk around the app allowlist (see ../README.md). So windowed programs
cannot draw inside the sandbox, whatever library they use. That is a
fence decision, not a hardware limit:

- **Hardware:** fine. pygame-ce is a light SDL2 library (tens of MB,
  imported as `pygame`); a 2D ball at 60 fps is trivial for the HD 620
  and 4 GB RAM. turtle/Tk is lighter still.
- **In the sandbox:** bouncing-ball `--check` runs the physics headless
  and verifies pygame-ce imports; turtle-drawing prints its drawing
  plan. Reading/predicting code is real learning.
- **Windowed runs:** a parent-supervised display session outside the
  sandbox, or a future parent-approved display exception designed with
  the agent — never by quietly binding the Wayland socket into Code.

## Parent-approved libraries

Child never `pip install`s (no network in the sandbox anyway). Flow:
child writes `~/Code/please-install.txt` → parent reviews → parent
installs system-wide (`pacman -S python-<pkg>` preferred, else a
parent-managed venv under `/usr/local/lib/feather-code/` bound
read-only by a launcher update) → child imports it next session.

Sensible early approvals, only when a project needs them:
`pygame-ce` (games, display caveat above), `pyserial` (Stage 4:
Python talking to the Arduino over the same approved serial node —
only inside an `--arduino` session), `pillow` (image play, Stage 4).
Everything else: standard library first, ask later.
