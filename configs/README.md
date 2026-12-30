# Feather configs — install map & potato choices

Design system: `../research/design-tokens.md` (sources:
`../research/references.md`). Default theme **Light**; every file carries
its dark swap values in a comment. Fonts: **Inter** + **JetBrains Mono**,
fallbacks DejaVu Sans / DejaVu Sans Mono (install `inter-font` /
`ttf-jetbrains-mono` equivalents, or accept DejaVu — layout holds).

## Files → install destinations (child user's home)

| Repo file | Install to | Role |
|---|---|---|
| `sway/config` | `~/.config/sway/config` | WM, gaps, borders, curated keys, autostart |
| `waybar/config.jsonc` | `~/.config/waybar/config.jsonc` | menu-bar modules |
| `waybar/style.css` | `~/.config/waybar/style.css` | fake-glass bar, pill workspaces |
| `foot/foot.ini` | `~/.config/foot/foot.ini` | terminal (opaque content) |
| `fuzzel/fuzzel.ini` | `~/.config/fuzzel/fuzzel.ini` | app launcher |
| `mako/config` | `~/.config/mako/config` | notifications |
| `swaylock/config` | `~/.config/swaylock/config` | lock screen |
| `gtk-3.0/settings.ini` | `~/.config/gtk-3.0/settings.ini` | GTK3 apps |
| `gtk-4.0/settings.ini` | `~/.config/gtk-4.0/settings.ini` | GTK4 apps |
| `wallpaper/README.md` | — (instructions) | generate `~/.config/feather/wallpaper.jpg` + `wallpaper-lock.jpg` |

Packages assumed: `sway swaybg swayidle swaylock waybar foot fuzzel mako
grim slurp brightnessctl playerctl` + PipeWire/WirePlumber (`wpctl`) +
`nm-connection-editor` (optional; remove the Waybar network `on-click` if
Wi-Fi choice must be parent-only). No systemd anywhere: swayidle uses
timeouts + `before-sleep`, no `loginctl`.

## Potato choices (4 GB RAM, i3-7th-gen/HD 620, HDD)

- **No real blur, no fork.** Vanilla Sway has no backdrop blur or rounded
  window corners; SwayFX adds them but is not depended on. Glass = baked
  blur wallpaper + translucent chrome (bar 72% white, launcher 90%,
  notifications 95%). Zero per-frame GPU cost.
- **Glass only on chrome** (Apple HIG): terminal/content opaque.
- **No animations**: GTK animations off, no window animation exists to
  enable; only 150 ms Waybar hover fades (M3 standard easing).
- **Text-label bar**, no Nerd Font, no sysinfo modules, battery polled
  every 60 s. Waybar+mako+fuzzel+foot idle in tens of MB total.
- **Stock Adwaita** GTK/icon/cursor themes — no theme downloads to break.
- Scrollback capped (2000 lines), notifications capped (3 visible),
  cursor hides after 8 s, screen locks 5 min / off 10 min.

## Child-surface choices

- Four named workspaces (Home/Learn/Create/Watch), Super+1–4.
- **No exit, reload, or TTY bindings.** Super+Space launcher, Super+Return
  terminal, Super+L lock, Super+Q close, arrows to move focus.
- Launcher shows whatever `.desktop` files the allowlist layer leaves
  visible — curation lives there, not in fuzzel.
- Screenshots land in `~/Pictures` (Print / Shift+Print).
- Volume/brightness/media keys work while locked (`--locked`).

## Known limits / verify on hardware

- Window corners are square (vanilla Sway). SwayFX `corner_radius 12` +
  `layer_effects` upgrade is commented in `sway/config` — only if the
  parent accepts a fork on Artix.
- Bar legibility depends on the generated wallpaper's top edge; raise bar
  alpha to 0.82 if bright (see wallpaper README).
- `persistent-workspaces` names must match sway `$ws1..$ws4` exactly.
- Touchpad/output names are generic (`type:touchpad`, `output *`); tune
  scale per panel. XWayland left enabled, with a commented disable line.
- swaylock has no clock without the swaylock-effects fork — by design.
