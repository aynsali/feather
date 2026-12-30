# Feather shell — Sway + Quickshell

Compositor: **Sway 1.10 from Debian 13 (trixie) stable, native package.**
Shell: **Quickshell from trixie-backports only** (layer-shell QML surfaces,
QML animations). No Hyprland, no blur (Sway has none — surfaces are
opaque/near-opaque, which is also the potato-friendly path).

> Optional alternative, not the plan: Hyprland could host the same
> Quickshell config later (named workspaces + blur), but it is not in
> Debian 13 stable, so it is not used or configured here.

## Layout

```
shell/
  sway/config                 -> ~/.config/sway/config
  quickshell/shell.qml        -> ~/.config/quickshell/feather/shell.qml
  quickshell/modules/*.qml    -> ~/.config/quickshell/feather/modules/
  quickshell/modules/qmldir
```

Install (symlinks, so edits here are live after a shell restart):

```sh
mkdir -p ~/.config/sway ~/.config/quickshell ~/.local/share/feather/wallpapers
ln -sfn "$PWD/sway/config"        ~/.config/sway/config
ln -sfn "$PWD/quickshell"         ~/.config/quickshell/feather
sway --validate                   # check config before logging in with it
quickshell -c feather             # run the shell by hand first
```

Packages (Debian 13): `sway swaylock swayidle foot fuzzel mako grim slurp
brightnessctl playerctl wireplumber fonts-inter pcmanfm firefox-esr
network-manager bluez` from stable; `quickshell` from trixie-backports:

```sh
sudo apt install -t trixie-backports quickshell
```

Sway starts the shell itself (`exec quickshell -c feather` in the config).
Keybinds: `Super+Space` launcher, `Super+M` sidebar menu, `Super+1..4`
dashboard/ilm/build/misc, `Super+Shift+D` fuzzel fallback if the shell is
down, `Super+Shift+R` restart shell. IPC:
`qs -c feather ipc call feather toggleLauncher|toggleMenu|reloadState`,
`showWorkspace ilm`, `setDark true` (verify exact CLI with `qs --help` on
the machine — backports version decides).

## What the shell is

- **46px unified left rail** (`Rail.qml`): workspace capsule (one pill,
  active = filled circle, no duplicate glyphs), pinned apps (Learn, Code,
  Browser, Files), stacked clock (HH over mm — the only clock; no top
  clock/calendar), wifi/volume/battery status, menu button, power last.
  Only the menu button opens the full menu.
- **Unified sidebar menu**: the *same* rail surface widens 46 → 430px
  (one continuous piece, no seam/popup), reserving only 46px so it
  overlays the workspace. Wi-Fi/Bluetooth toggles (`nmcli`/`bluetoothctl`),
  volume (`wpctl`) and brightness (`brightnessctl`) sliders, appearance
  Light/Dark (macOS-neutral tokens, works on every wallpaper),
  Animations on/off (potato toggle), wallpaper picker (Emerald Forest
  default), parent PIN entry, Lock/Sleep/Restart/Shut down.
- **Top clean bar + hover HUD** (`TopBar.qml`): one quiet line
  (Feather · workspace · points/level); hover grows it into a HUD with
  Overview / Media / Performance / Workspaces tabs that follow hover.
  Media drives `playerctl` and never invents a track; Performance samples
  `/proc/meminfo` only while that tab is open.
- **Bottom Search launcher** (`Launcher.qml`): Search pill that grows
  flush with the bottom edge (632px wide, square bottom corners).
  Filters apps; `>` prefix = commands (`> lock`, `> dark`, `> light`,
  `> sleep`, `> reload state`). Enter opens the first match, Esc closes.
- **Right-edge hover OSD** (`EdgeOsd.qml`): 6px edge strip → 30px pill,
  volume (top) + brightness (bottom), drag or scroll to adjust.
- **Surfaces** (`SurfaceWindow.qml` + `Dashboard/Ilm/Build/Misc.qml`):
  one card over the wallpaper, content follows the workspace, ✕ hides it
  so an app owns the workspace; rail click brings it back.
  Dashboard = points / streak / level XP / Screen Time / quests / up next.
  Ilm = subject + chapter path (done ✓, current ring, Continue → Learn).
  Build = Python → Linux → Arduino stages, locked stages dimmed.
  Misc = points unlock list (parent-given videos/games/time).

## State

Read-only for the shell: `~/.local/share/feather/state.json`, re-read
every 15s and on `reloadState` IPC. Written by the parent agent. If the
file is missing or invalid, built-in sample data is shown and Dashboard
labels it as sample — demo numbers are never passed off as real.

```json
{
  "childName": "Explorer", "points": 340, "streakDays": 5,
  "level": 4, "xp": 620, "xpNext": 1000,
  "screenTime": { "usedMin": 74, "limitMin": 180,
                  "apps": [{ "name": "Learn", "min": 38 }] },
  "quests":  [{ "title": "Finish Fractions ch. 3", "points": 40, "done": false }],
  "upNext":  [{ "title": "Maths — Fractions", "detail": "Chapter 3 · 15 min",
                "workspace": "ilm" }],
  "subjects":[{ "name": "Maths", "chapters": [
                { "title": "Fractions", "done": false, "current": true }]}],
  "buildStages": [{ "name": "Python", "status": "current", "progress": 0.55,
                    "missions": ["Hello, turtle"] }],
  "unlocks": [{ "title": "Parent-picked video (20 min)", "kind": "video",
                "cost": 120, "unlocked": false }]
}
```

Missing keys fall back to the sample values per-key. Commands the shell
runs are fixed argument arrays (`swaymsg`, `wpctl`, `brightnessctl`,
`nmcli`, `bluetoothctl`, `playerctl`, `systemctl`) — nothing from
state.json is ever executed or interpolated into a shell string.

## Honest integration points (not done in QML)

- **Parent PIN**: the menu collects it and calls
  `feather-agent parent-unlock`; verification, rate-limiting and actually
  opening parent settings belong to the agent. The PIN is never stored in
  QML and currently not transmitted — wire the agent's local socket here
  before calling this a security boundary. It is a UI gate only today.
- **Unlock requests**: Misc calls `feather-agent request-unlock <title>`;
  approval + point deduction are the agent's job.
- **Volume/brightness/wifi initial values** start at defaults, not read
  back from the system yet; toggles/sliders set real values from then on.
- **Wallpapers**: picker runs `swaymsg output * bg
  ~/.local/share/feather/wallpapers/<file> fill`; ship the four PNGs
  (emerald-forest default) or the solid emerald in `sway/config` stays.
- **feather-learn / feather-code** are expected on PATH (Learn app and
  sandboxed Code from the rest of the Feather project).
- Single-monitor assumed (one set of PanelWindows). Multi-monitor would
  wrap the windows in `Variants { model: Quickshell.screens }`.

## Checking it

No Quickshell/qmllint on the build machine, so this was static-checked
only (brace/paren balance, imports, qmldir coverage). On the laptop:

```sh
sway --validate
quickshell -c feather    # watch stderr for QML errors
qmllint ~/.config/quickshell/feather/shell.qml   # if qt6-declarative tools installed
```
