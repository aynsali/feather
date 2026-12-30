# Feather v2 Research Slice 01 — Omarchy + Best Linux Ricing

> Scope: Omarchy, end-4 illogical-impulse, ML4W, JaKooLit, HyDE, top Hyprland/Sway rices, Archcraft, and the Catppuccin / Gruvbox / Nord / Tokyo Night palettes as actually used in rices.
> Feather context: managed child-laptop Linux desktop (Sway-based, web prototype) + Parent Dashboard. Keep theme variants: **macOS Glass Dark/Light, Material You, iOS, Feather Emerald**. Potato constraints lifted for design (but Sway reality noted where it matters).
> Method: web search + fetched pages + image-search CLI (`/opt/hatch/bin/image-search` for Omarchy / illogical-impulse / ML4W / unixporn screenshots). Every factual claim below carries a source URL. Values labelled **[Feather spec]** are synthesis/recommendation, not a claim about the source.

---

## 0. Executive thesis — what actually makes a rice premium vs slop

Premium rices are **not** "more blur + more rounded + more colours." Across Omarchy, end-4, ML4W and the best unixporn posts, five disciplines repeat:

1. **One palette, everywhere, with semantic roles.** Omarchy's whole pitch is that one theme styles desktop, terminal, Neovim, btop, notifications, top bar, launcher and lock screen together — not each app themed independently. Source: https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy_manual.md and https://stevinator.com/courses/omarchy/13/
2. **One shape language, repeated.** Either square everywhere (Omarchy default) or pill everywhere (arch-melon: "Nothing sits on a solid bar. Each Waybar module is its own rounded capsule… and the same shape returns in the prompt, the password field and the menus"). Mixing radii per-widget is the #1 slop tell. Source: https://shadowgraph.io/typing-words/arch-melon
3. **One font family doing UI + icons.** JetBrainsMono Nerd Font in terminal, bar, menus, notifications and lock screen, icons from the same font (arch-melon); Omarchy uses JetBrainsMono Nerd Font as both terminal and system font. Sources: https://shadowgraph.io/typing-words/arch-melon ; https://git.espistachio.com/plat/omarchy/src/commit/4df545905d70b92d7c2dc62b339ff529d0075551/manual/38-fonts.md
4. **Quiet by default, loud only on state change.** Modules hide at zero / when irrelevant; accent colour means exactly one thing ("If something is orange, it's the thing you are looking at"). Sources: https://shadowgraph.io/typing-words/arch-melon
5. **Wallpaper is an input to the theme, not decoration behind it** — either curated per-theme backgrounds (Omarchy) or extracted palette via matugen/pywal (end-4, ML4W, JaKooLit). Sources: https://stevinator.com/courses/omarchy/13/ ; https://deepwiki.com/mylinuxforwork/dotfiles/3.2-waybar-configuration ; https://davidcajio.com/posts/arch-hyprland-reproducible-desktop-environment/

Slop is the inverse: default GTK + a pretty wallpaper, rainbow module colours with no semantics, three fonts, inconsistent radii (14px card / 8px button / 999px pill / square input on one screen), fake glass (white 10% + no border + no shadow + busy wallpaper showing through text), and terminal cosplay (fastfetch ASCII, CPU graphs) presented as a "desktop."

**Feather translation:** the child desktop should steal disciplines 1–5 and almost none of the hacker surface. The Parent Dashboard should steal Omarchy's restraint (flat, square-ish, mono-adjacent, semantic colour) more than end-4's expressiveness.

---

## 1. Omarchy (DHH's Arch + Hyprland)

### 1.1 What it is, version caveat

- Opinionated Arch + Hyprland, tiling-first (dwindle layout default), keyboard-driven under Super. Sources: https://omarchy-official.org/ ; https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy_manual.md
- **Version split matters for design research:** Omarchy 3 era = Waybar + Walker launcher + Mako notifications + hyprlock. Omarchy 4 "Quattro" rewrote the entire shell in Quickshell — bar, launcher, menus, notifications, OSDs, control panels, lock screen, polkit — replacing Waybar, Walker, Mako, SwayOSD, hyprlock, hypridle, swaybg. Source: https://github.com/omacom/omarchy/releases/tag/v4.0.0
- Feather lesson: even DHH concluded a patchwork of separate daemons (bar + launcher + notifier + OSD + lock) cannot stay visually coherent; one shell process with one theme is the premium move. Feather's web prototype should likewise be **one shell** (bar/dock/launcher/notifications/lock/settings share tokens), not five separately-styled widgets.

### 1.2 Theming system — the real product

- ~19 themes in Omarchy 3 manual; 22 on the home page (17 dark, 5 light) in later research; list includes Tokyo Night, Catppuccin, Catppuccin Latte, Gruvbox, Everforest, Kanagawa, Nord, Rosé Pine, Flexoki Light, White, Matte Black, Vantablack, Ethereal, Hackerman, Osaka Jade, Ristretto, Retro 82, Lumon, Miasma, Last Horizon, Solitude, Lupine. Sources: https://stevinator.com/courses/omarchy/13/ ; https://github.com/claudejaune/omaseek/blob/HEAD/packages/omaseek-themes/themes.md ; https://github.com/omacom/omarchy/releases/tag/v4.0.0
- A theme is generated from a single `colors.toml` that produces configs for terminal (Ghostty/Alacritty/Kitty), btop, Chromium, Hyprland, Hyprlock, Mako, SwayOSD, Walker and Waybar. Omarchy 4 expanded theme colouring from base 8 to 24 colours so btop/Neovim/VS Code themes can be autogenerated, plus a semantic theme colour system with normalized names. Sources: https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy_manual.md ; https://github.com/omacom/omarchy/releases/tag/v4.0.0
- Each theme ships its own set of background images; cycle with `Super+Ctrl+Space`; theme switcher `Super+Ctrl+Shift+Space`; in v4 both became visual filterable carousels of live previews. Sources: https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy_manual.md ; https://github.com/omacom/omarchy/releases/tag/v4.0.0
- Omarchy retunes canonical palettes rather than copying them raw (e.g. Gruvbox text `#d4be98` instead of canonical `#ebdbb2`; Tokyo Night brand green `#9ece6a` instead of blue). Source: https://github.com/claudejaune/omaseek/blob/HEAD/packages/omaseek-themes/themes.md
- Personal overrides survive theme switching via `~/.config/omarchy/shell.toml` merged over the active theme, watched live. Source: https://github.com/omacom/omarchy/releases/tag/v4.0.0

**[Feather spec]** Copy the architecture, not the count: 4 variants (Glass Dark/Light, Material You, iOS, Emerald) × one token file each (`--bg, --surface, --surface-2, --text, --muted, --accent, --accent-2, --good, --warn, --bad, --border, --radius-* , --bar-h`) generating child desktop + parent dashboard + lock + launcher + notifications. If a component hardcodes a hex, it's a bug. Theme/background pickers should be **visual carousels with live preview** (v4), not a dropdown of names — that single interaction is what makes Omarchy feel premium in demos.

### 1.3 Bar (Waybar era) — exact values

From Omarchy's `config/waybar/style.css` as documented/diffed:

- Font: **JetBrainsMono Nerd Font, 12px**; `border: none; border-radius: 0; min-height: 0`. Sources: https://deepwiki.com/basecamp/omarchy/4.5-waybar-status-bar ; https://git.espistachio.com/plat/omarchy/commit/2ca15dc76788bef0a52dc7f99770058bc8d33803.diff
- Bar height ~**26px**, single top bar, toggle `Super+Shift+Space`. Source: https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy-features-guide.md
- Module spacing: status indicators (CPU/battery/pulseaudio) 7.5px horizontal margins; system tray 16px right margin; Bluetooth 17px, Network 13px; clock 8.75px left margin; modules-left/right 8px edge margin. Workspace buttons: padding `0 6px`, margin `0 1.5px`, min-width 9px; empty workspaces at 50% opacity. Tooltips 2px padding. Sources: https://deepwiki.com/basecamp/omarchy/4.5-waybar-status-bar ; https://git.espistachio.com/plat/omarchy/commit/2ca15dc76788bef0a52dc7f99770058bc8d33803.diff
- v4 modular bar widgets: workspaces, active window, clock (click for ISO week), weather, media (MPRIS), tray, battery, keyboard layout, microphone, update indicator, manual-state indicators (DND, night light, stay awake, recording, dictation, reminders); bar can be dragged to any edge, double-click empty space toggles transparency. Source: https://github.com/omacom/omarchy/releases/tag/v4.0.0
- Text size is one knob, **9–20px**, moving shell font + GTK text-scaling + terminal point size in lockstep. Source: https://github.com/omacom/omarchy/releases/tag/v4.0.0

Why it reads premium despite being plain: **26px is thin, 12px mono is small, zero radius, zero pills, zero gradients.** It looks like a professional instrument, not a toy. The density signals "tool for adults." Feather child desktop must NOT copy the density (child needs 44px+ targets, §9), but the Parent Dashboard absolutely should: thin bar, small mono labels, hairline separation, no decorative pills.

### 1.4 Corners, gaps, borders

- **Square corners by default** — "Omarchy's default design is one of square corners"; rounding is opt-in `decoration { rounding = 8 }` in `~/.config/hypr/looknfeel.conf`. Source: https://learn.omacom.io/2/the-omarchy-manual/102/common-tweaks
- Gaps/borders removable via `general { gaps_in = 0; gaps_out = 0; border_size = 0 }`; a features guide records defaults as gaps 5px inner / 10px outer, borders 2px themed, rounding 0, blur 2 passes, shadows, 0.97 window opacity (1.0 for media). Sources: https://learn.omacom.io/2/the-omarchy-manual/102/common-tweaks ; https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy-features-guide.md
- v4 added integrated corner controls (rounded/sharp) applied across Hyprland, notifications, lock screen and menus at once. Source: https://github.com/omacom/omarchy/releases/tag/v4.0.0

**[Feather spec]** One global `--corner-mode` per variant, applied to windows/cards/notifications/launcher/lock simultaneously (Omarchy v4 behaviour). Glass/iOS/Material = rounded; Emerald could be the "sharp premium" variant (radius 6–8, not 0 — 0 reads hostile for a child). Never mix.

### 1.5 Typography

- Default: **JetBrainsMono Nerd Font** as terminal + system monospace; changing it sets monospace everywhere (terminal, bar, anything asking for it). One-click alternatives, all Nerd Font versions so bar/terminal glyphs keep working: Cascadia Mono, Meslo LG Mono, Fira Code, Victor Code, Bitstream Vera Mono, Iosevka. Sources: https://git.espistachio.com/plat/omarchy/src/commit/4df545905d70b92d7c2dc62b339ff529d0075551/manual/38-fonts.md ; https://stevinator.com/courses/omarchy/13/
- Nerd Font glyphs are the icon system for prompts, status bars, file trees, Git indicators; without them you get □ missing-glyph boxes. Source: https://stevinator.com/courses/omarchy/13/

**Feather:** mono-everywhere is a developer/hacker signal — **avoid for child UI text** (reading acquisition, dyslexia-friendliness, warmth). Steal only: (a) mono for Parent Dashboard data (times, usage numbers, device IDs) with tabular figures; (b) the principle that icons + text share one optical weight/size system. Child UI: rounded humanist sans (see §8.4); icons: filled rounded SVG, never Nerd Font glyphs (they render as cryptic runes to a child and to most parents).

### 1.6 Launcher (Walker era → unified menu)

- Walker: GTK4 launcher, `Super+Space` fuzzy app launch; also clipboard (`Super+Ctrl+V`), emoji (`Super+Ctrl+E`); styled to match active theme colours/fonts. Recorded size ~420px wide, 20px outer margin in one guide; layout XML BoxWrapper 644px width request in another fork's docs; Omarchy menus invoke walker dmenu at widths 295 (menus), 350 (font), 800×400 min-height (theme selector), max-height 600–630. Sources: https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy-features-guide.md ; https://deepwiki.com/emiliano-gandini-outeda/eclipseOS/3.3-walker-launcher ; https://git.espistachio.com/plat/omarchy/commit/6b4109faba7a895a2f0dce2a5c398f8a1705ee71.diff
- v4: launcher merged into the Omarchy menu — `Super+Space` searches apps **and** commands from one surface, fuzzy/acronym matching, live app-icon indexing; apps-only on `Super+Alt+Space`. Source: https://github.com/omacom/omarchy/releases/tag/v4.0.0

**[Feather spec]** Child launcher = one surface, big search field at top, app grid below (not a text list), allowlisted apps only, no command execution, no clipboard/emoji provider soup. Parent side: command-palette style search over children/devices/policies (Walker/Omarchy-menu pattern) is exactly right.

### 1.7 Wallpaper approach

- Theme and background are separate axes; each theme ships matched backgrounds; user backgrounds live in `~/.config/omarchy/backgrounds/<theme-name>/`. Guidance: moderate contrast, clean composition, not overly bright; avoid extreme detail, high-frequency patterns, very bright centre behind windows. Source: https://stevinator.com/courses/omarchy/13/
- One guide claims solid theme colour background by default (no wallpaper) in some configuration — treat as variant, not universal. Source: https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy-features-guide.md

**[Feather spec]** Curated, parent-approved wallpaper sets per variant (like Omarchy per-theme sets), pre-darkened/pre-blurred variants for lock screen. No Wallhaven/anime fetching (end-4 does this — see §2, avoid).

### 1.8 Notifications / lock (pre-v4 components, v4 native)

- Mako notifications + hyprlock lock screen, both themed from `colors.toml`; v4 native notification daemon adds DND, deduping, replayable history (last ten, including DND-silenced), right-click dismiss, popups survive shell restarts. Sources: https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy_manual.md ; https://github.com/omacom/omarchy/releases/tag/v4.0.0
- v4 lock: shell-powered password + fingerprint PAM, fingerprint offers gated by lid state. Source: https://github.com/omacom/omarchy/releases/tag/v4.0.0

**[Feather spec]** Steal deduping + history + "critical alerts survive restart" for parent notifications (allowlist requests, time-up). Child notifications: minimal, no stack of toasts.

---

## 2. end-4 illogical-impulse (Quickshell Material You shell)

### 2.1 What it is

- Hyprland + Quickshell (Qt/QML) shell implementing Material Design 3 with colours auto-generated from wallpaper; earlier AGS (GTK) variant exists; Quickshell variant trades some customization for lower memory/CPU and excellent animation performance. Sources: https://deepwiki.com/end-4/dots-hyprland-wiki/2.1-illogical-impulse-configuration ; https://deepwiki.com/end-4/dots-hyprland-wiki/2.2-showcase-of-configurations
- Inspiration explicitly: osu!lazer, Windows 11, Material Design 3, AvdanOS concept. Source: https://git.efe.best/efe/dots-hyprland/src/commit/194b470cf21b59a7f265236bec95d4ea8bff8835
- Design principles recorded: accessibility (Windows-like keybindings), performance, modularity, visual cohesion via MD3 auto-generated colours. Source: https://deepwiki.com/end-4/dots-hyprland-wiki/2.1-illogical-impulse-configuration

### 2.2 Anatomy worth stealing

- **Overview = launcher:** shows open apps, type to search/calculate/run; unified overview/launcher interface. Sources: https://git.efe.best/efe/dots-hyprland/src/commit/194b470cf21b59a7f265236bec95d4ea8bff8835 ; https://deepwiki.com/end-4/dots-hyprland-wiki/2.2-showcase-of-configurations
- **Sidebars:** left = AI chat + translator; right = dashboard with quick toggles, audio, network, notifications, media card, banner with picture/uptime, reorderable sections. Sources: https://apps.daeese.me/illogicalwindows/ ; https://github.com/P3DROVFX/ii-p3drovfx
- **Bar:** rearrangeable widgets left/middle/right, dynamic-island-style centre for media/notifications, optional screen frame, system tray. Source: https://apps.daeese.me/illogicalwindows/
- **Spotlight search:** apps, files, clipboard history, emoji, system actions, web in one box. Source: https://apps.daeese.me/illogicalwindows/
- **Desktop widgets:** clock, notes, weather, focus timer, calendar, to-do, world clock — colours drawn from wallpaper, snap to grid. Source: https://apps.daeese.me/illogicalwindows/
- **Dock:** any edge, floating or flush, own colours/border/radius/icon size, media card, window previews. Source: https://apps.daeese.me/illogicalwindows/
- **Colour pipeline:** Material You palettes from matugen; Wallhaven search built into wallpaper picker; live (video) wallpapers with colours taken from a frame. Source: https://apps.daeese.me/illogicalwindows/
- Forks push Material 3 Expressive: shapes morph with state, variable type carries hierarchy, palette from wallpaper via Matugen; lock screen widgets + always-on-display on black; monochrome Material You icon pack (33,000+ vector icons recolouring with wallpaper) in one fork. Sources: https://github.com/P3DROVFX/ii-p3drovfx
- Type in the ii ecosystem: Rubik + Gabarito named as the shell's Material 3 typefaces in a matching app fork. Source: https://github.com/Reddishye/riff-custom

### 2.3 Why it looks premium (and where it tips into slop)

Premium: **tonal surfaces** (surface / surface-container / primary-container steps instead of flat grey + accent), large radii (MD3 cards 16–28px class), shape-morphing state changes, wallpaper-derived harmony so nothing clashes, and every surface (bar, island, widgets, apps, lock) recoloured together. Slop risk in screenshots: information density (AI sidebar + translator + phone mirror + lyrics + spectrum), anime wallpapers driving garish palettes, and widget sprawl. Image search for illogical-impulse returns exactly that mix — polished MD3 panels over anime art.

**Feather verdict:**
- **Steal for Material You variant:** tonal surface ladder, dynamic colour from a *parent-curated* wallpaper set, overview-as-launcher, right-sidebar quick-settings pattern (for parent quick toggles on child device: Wi-Fi, time left, lock now), desktop widgets limited to clock / today's schedule / time-remaining ring.
- **Adapt:** dynamic island → "time remaining / now playing / parent message" pill in top bar. That's a genuinely good child pattern: one morphing pill, not five toasts.
- **Avoid:** AI chat sidebar, translator, Wallhaven/yande.re/konachan fetching ("Power to weebs" is literally a feature heading in the source), video wallpapers, lyrics/spectrum widgets, phone mirroring. Source: https://git.efe.best/efe/dots-hyprland/src/commit/194b470cf21b59a7f265236bec95d4ea8bff8835

---

## 3. ML4W, JaKooLit, HyDE — the "productised dotfiles" tier

### 3.1 ML4W (My Linux 4 Work, Stephan Raabe)

- Positioned as gold-standard ready-to-work Hyprland: central glass Waybar, settings app with toggles instead of config editing, theme selector `Ctrl+Alt+T`, adaptive Material colour from wallpaper. Sources: https://itsfoss.com/best-hyprland-dotfiles/ ; https://gtheme.dev/blog/hyprland-dotfiles-packs/
- Waybar themes: **ml4w-modern** (rounded pill buttons, heavy `primary`/`surface`), **ml4w-glass** (semi-transparent, radial gradients + inner shadows for glass), **ml4w-glass-center** (workspace selector centred for symmetry), **ml4w-minimal** (compact, text-heavy, smaller fonts), **ml4w-transparent** (no bar background, modules float). Colours via matugen CSS variables (`@primary`, `@surface`, `@on_surface`); glass uses `alpha()` + radial gradients. Source: https://deepwiki.com/mylinuxforwork/dotfiles/3.2-waybar-configuration
- Release notes specifics: global glass theme, border size reduced to **2px**, Waybar blurred background by default (Hyprland-powered, toggleable), Colloid default icons, ArcAurora cursor, dock auto-hide option, "Animation Smooth" selectable in Settings, swaync dark/light layouts. Source: https://github.com/mylinuxforwork/dotfiles/releases

Glass recipe lesson: ML4W glass ≠ `background: rgba(255,255,255,.1)`. It's **radial gradient + inner shadow (top highlight) + blur behind + 1px light border**. That inner top highlight is what separates glass from fog. **[Feather spec §8.2 gives exact CSS.]**

### 3.2 JaKooLit Hyprland-Dots

- Community favourite for multi-distro support (Arch/Fedora/Ubuntu/Debian); "Neon Circuit" Waybar, cyberpunk styling, smartphone-style control centre overview; global theme changer `Super+T`; later added ML4W-Glass-style Waybar configs with "proper 3d gradient look", rainbow borders submenu. Sources: https://itsfoss.com/best-hyprland-dotfiles/ ; https://gtheme.dev/blog/hyprland-dotfiles-packs/ ; https://GitHub.com/JaKooLit/Hyprland-Dots/releases

**Feather verdict:** steal the smartphone-style control centre (big toggles, sliders — perfect for parent quick controls and older-child settings); avoid Neon Circuit / rainbow borders / cyberpunk glow — that's gamer slop for a child product and dates instantly.

### 3.3 HyDE (formerly Hyprdots)

- Terminal-centric, modular XDG structure, explicit font tuning, theme patcher `Super+Shift+T` re-theming bar + launcher + terminal together from a community gallery. Source: https://gtheme.dev/blog/hyprland-dotfiles-packs/

**Feather verdict:** steal only the "one patcher re-themes everything atomically" principle (already covered by Omarchy token model).

### 3.4 Canonical index

Hyprland wiki's Preconfigured setups page lists ML4W, JaKooLit, end-4, HyDE, Omarchy as the maintained set. Source: https://gtheme.dev/blog/hyprland-dotfiles-packs/

---

## 4. Top r/unixporn-style rices — concrete exemplars

### 4.1 arch-melon (Tokyo Night + one orange accent) — best-documented design rules

Source for all of §4.1: https://shadowgraph.io/typing-words/arch-melon

- Palette: bg `#1a1b26`, surface/pill `#1f2335`, text `#c0caf5`, dim `#565f89`, **single accent orange `#ff9e64`** (active window/workspace, selected menu entry, clock, cursor), blue `#7aa2f7` (border gradient second half), green `#9ece6a` = good, yellow `#e0af68` = attention, red `#f7768e` = critical. "Colors always mean the same thing."
- Shape: pills everywhere; windows 8px corners, notifications 14px, pills fully round; focused window 3px border orange→blue at 45°, unfocused muted `#3b4261`; gaps 5/10; blur + shadows; glass = wallpaper through with blur behind.
- Type/icons: one font JetBrainsMono Nerd Font everywhere incl. icons; Papirus icons in menus; Bibata-Modern-Amber cursor matching accent.
- Motion: all animations at **60% of Hyprland default time**; windows pop in, workspaces fade.
- Quiet: updates pill hides at zero, privacy pill only while mic/screen in use, window title hidden on empty workspace.
- Bar layout: `[workspaces][brightness][audio][bluetooth][window title]` … `[dnd][clock][idle]` … `[privacy][updates][network][battery][user][power]`; active workspace = orange pill, urgent = red; clock orange bold with calendar tooltip; battery icon fades green→yellow→orange→red.
- Lock: hyprlock blurred desktop, big orange clock, round profile picture. Notifications: mako top-right, orange border, grey low / red critical. Power menu: full-screen solid black (deliberate exception so leaving session never feels like another menu).

**This is the single most Feather-transferable rice:** one accent with strict semantics + quiet modules + shape repetition. Swap orange→emerald, mono→rounded sans, Nerd glyphs→SVG, keep everything else.

### 4.2 Andromeda / ViegPhunt-inspired Catppuccin rice

- Floating pill Waybar: floats **10px above top edge** with side margins; three sections (CPU·RAM·battery·title | workspace pills centre, blue when active | media·volume·network·clock); CSS `background: rgba(30,30,46,0.82); border-radius: 14px; border: 1px solid rgba(137,180,250,0.10)` (Catppuccin Mocha base `#1e1e2e` at 82% + blue `#89b4fa` at 10% border). FiraCode Nerd Font; blur passes capped at 3 on integrated Vega 3 GPU. Source: https://anuragkar.netlify.app/blogs/andromeda-rice/

Lesson: floating bar = **margin 10px + radius 14px + translucent themed surface + 1px tinted border at ~10% accent**. The tinted hairline, not a grey border, is the premium detail.

### 4.3 Generic Hyprland rice defaults (guides)

- Common config: `gaps_in = 5`, `gaps_out = 10–20`, `border_size = 2`, `rounding = 10`, blur size 3–8 passes 1–3, active border gradient `rgba(33ccffee) → rgba(00ff99ee) 45deg`, bezier `myBezier = 0.05, 0.9, 0.1, 1.05` (slight overshoot), windows speed 7, workspaces speed 6 (Hyprland speed unit = 100ms, so 700/600ms — slow by modern standards; see §8.6). Sources: https://www.vinayydv.me/blog/linux-ricing-guide ; https://blogs.huzi.pk/posts/arch-linux-hyprland-installation-guide/

### 4.4 Moonshrine / Vela (wallpaper-first, Quickshell islands)

- Moonshrine: entire palette/borders/animations pulled from one wallpaper scene; swww crossfade transitions; spring animations ("nothing snaps"); gaps_in 8 / gaps_out 12 in its playground; Papirus-Dark icons, JetBrainsMono. Source: https://moonshrine-website.dev-aditya-shrimali.workers.dev/
- Vela 2.0: three-island floating top bar (morphing workspace pills, clock + cava visualizer, tray), Matugen-tinted inner glow, springy wobble, motion blur, vignette shader; animation presets Spring 144Hz / Ultra Snappy / Smooth Silk / 0ms Raw. Source: https://github.com/gbetokuon-stack/vela-dotfiles

**Feather verdict:** three-island bar (left identity/apps · centre time/island · right status) is the right child bar topology. Wobble/motion-blur/vignette/cava = avoid (distraction + motion sickness + potato GPU).

---

## 5. Archcraft

- Arch + Openbox (default) / bspwm, by adi1090x; aesthetics-first: pre-made themes (Beach, Forest, Grid, Manhattan, Slime, Spark, Wave; flat + pastel; Nord/Manhattan GTK), matched wallpaper + panel (Polybar/Tint2) + Rofi launcher + Dunst notifications + terminal colours per theme; theme script overwrites Alacritty fonts/colours and Dunst font/colours together. Sources: https://www.debugpoint.com/beautiful-arch-linux/ ; https://wiki.archcraft.io/docs/window-managers/stacking-wm/openbox/ ; https://linuxdistrofinder.com/distros/archcraft/
- Premium Openbox tier: 25 pre-made + infinite pywal-generated themes. Source: https://wiki.archcraft.io/docs/window-managers/stacking-wm/openbox/
- Appeal: cohesive first boot on low-end hardware without heavy compositing; slim panel, workspace list, clock, volume, power, CPU/RAM/disk indicators. Sources: https://macmyths.com/archcraft-os-review-minimal-arch-linux-with-openbox-wm/ ; https://www.debugpoint.com/beautiful-arch-linux/

**Feather verdict:** Archcraft proves premium ≠ blur. Flat pastel + matched wallpaper + consistent panel/menu/notification colours on weak hardware still reads designed. This is Feather's Potato-mode fallback philosophy: if blur is off, the design must still hold via colour/shape/type alone. Avoid: right-click desktop menu as primary navigation (undiscoverable for a child), CPU/RAM/disk in child bar.

---

## 6. Palettes as used in rices — exact hex

Canonical values (multiple corroborating sources per palette):

| Palette | bg | surface/card | text | muted/dim | accent(s) | semantic |
|---|---|---|---|---|---|---|
| **Catppuccin Mocha** | `#1e1e2e` (mantle `#181825`, crust `#11111b`) | `#313244` | `#cdd6f4` | `#a6adc8` / `#6c7086` | mauve `#cba6f7`, blue `#89b4fa`, lavender `#b4befe`, pink `#f5c2e7`, teal `#94e2d5` | green `#a6e3a1`, yellow `#f9e2af`, peach `#fab387`, red `#f38ba8` |
| **Catppuccin Latte** (light) | `#eff1f5` / `#e6e9ef` | `#eff1f5` | `#4c4f69` | `#5c5f77` | blue `#1e66f5`, mauve `#8839ef` | green `#40a02b`, red `#d20f39` |
| **Tokyo Night** | `#1a1b26` | `#24283b` / `#1f2335` / `#292e42` | `#c0caf5` (fg-dim `#a9b1d6`) | `#565f89` / `#9aa5ce` | blue `#7aa2f7`, magenta `#bb9af7`, orange `#ff9e64` | green `#9ece6a`, yellow `#e0af68`, red `#f7768e` |
| **Gruvbox Dark** | `#282828` (hard `#1d2021`) | `#3c3836` | `#ebdbb2` | `#bdae93` / `#928374` | orange `#fe8019`, aqua `#83a598`, yellow `#fabd2f`/`#d79921` | green `#b8bb26`, red `#fb4934`, purple `#d3869b` |
| **Gruvbox Light** | `#fbf1c7` | `#f9f5d7` | `#3c3836` | `#665c54` | burnt orange `#af3a03`, blue `#076678` | green `#79740e`, red `#9d0006` |
| **Nord** | `#2e3440` | `#3b4252` / `#434c5e` | `#eceff4` / `#d8dee9` / `#e5e9f0` | `#aebacf` / `#616e88`, comment `#4c566a` | frost `#88c0d0`, `#81a1c1`, `#8fbcbb` | green `#a3be8c`, yellow `#ebcb8b` class, red `#bf616a`, purple `#b48ead` |

Sources: https://getstackboard.com/themes ; https://herdrai.com/themes/ ; https://pkg.go.dev/github.com/YoanWai/agent-manager@v0.43.2/internal/ui/theme ; https://moltamp.com/blog/best-terminal-color-schemes-2026/ ; https://shadowgraph.io/typing-words/arch-melon (Tokyo Night role mapping)

Character, for Feather variant mapping:
- **Catppuccin Mocha/Latte** — soft pastel, warm-cozy, ~12.1:1 bg/fg contrast; the friendliest dark palette; best base for a child dark theme and for Glass Light (Latte). Source: https://moltamp.com/blog/best-terminal-color-schemes-2026/
- **Tokyo Night** — deep indigo neon-noir, ~9.5:1; screenshot-optimised; too "night city hacker" for child default, excellent for Parent Dashboard dark / Emerald-adjacent night variant. Source: https://moltamp.com/blog/best-terminal-color-schemes-2026/
- **Gruvbox** — warm retro earthy, cream text, ~10.8:1; cosy/bookish; good for a reading/homework mode, poor for "premium glass" (brown-grey surfaces fight translucency). Source: https://moltamp.com/blog/best-terminal-color-schemes-2026/
- **Nord** — arctic, deliberately low-saturation, ~8.9:1; calm professional; best Parent Dashboard light-adjacent/dark-neutral base; too desaturated to delight a child. Source: https://moltamp.com/blog/best-terminal-color-schemes-2026/

**[Feather spec]** Feather Emerald should be built like a Catppuccin flavour (pastel semantics, stepped surfaces) with emerald as primary — not Tokyo Night with green swapped in. Suggested starting tokens (synthesis, tune visually): bg `#0c1a14`, surface `#12261c`, surface-2 `#1a3326`, text `#e6f2ea`, muted `#9db8a9`, accent `#34d399`-class softened to `#3ecf8e`-adjacent, warn `#f9e2af`, bad `#f38ba8` (borrow Catppuccin semantics so status colours never clash with emerald).

---

## 7. Cross-cutting anatomy

### 7.1 Bar height / modules / pills — three schools

| School | Exemplar | Height | Shape | Font | When premium |
|---|---|---|---|---|---|
| Flat strip | Omarchy Waybar | ~26px | radius 0, no pills, hairline/no border | 12px mono | Adult/pro dashboard |
| Floating islands | arch-melon, Vela, Andromeda | pill ~32–40px class, 10px float margin | fully-round pills / 14px radius bar, translucent + tinted 1px border | 12–13px mono | Child desktop, Glass/Material variants |
| Glass centre | ML4W glass-center | — | centred workspaces, radial gradient + inner shadow | — | Symmetry/showpiece |

Sources: §1.3, §3.1, §4.1, §4.2, §4.4.

Module discipline (all schools): left = identity/workspaces, centre = clock or island, right = status; hide zero/irrelevant modules; tooltips carry detail, bar carries glance. Omarchy v4 + arch-melon module lists in §1.3/§4.1.

**[Feather spec — child bar]** Height 48px floating island bar (10px margins, radius 16–20px) OR 44px flush glass bar for iOS variant; left: Feather mark + child avatar/name; centre: dynamic pill (time left / parent message / now playing); right: Wi-Fi, sound, battery, clock (big, friendly: `4:35` + day name). No CPU/RAM, no workspace numbers (use named spaces: Learn / Play / Create with icons if spaces exist at all), no tray soup. **[Parent dashboard]** 40–44px top bar, 13px text, mono numerals, status dots with semantic colour only.

### 7.2 Widget design

- end-4/ML4W widgets win via tonal containers + large radius + one accent + generous padding, not via charts. Desktop widgets that work: clock, calendar, weather, timer. Sources: §2.2, §3.1.
- Slop widgets: CPU/RAM/disk rings, network graphs, cava visualizers, fastfetch panels — developer vanity, meaningless to child/parent. (Present in JaKooLit/ML4W/unixporn screenshots; Archcraft panel includes CPU/memory/disk. Source: https://www.debugpoint.com/beautiful-arch-linux/)

**[Feather spec]** Child widgets: clock/date, time-remaining ring, today's plan (3 items max), weather (icon + temp), parent message card. Parent widgets: usage ring/bar per app category, allowlist requests, device health (battery/storage as plain language "Battery good"), schedule timeline. One widget = one question answered.

### 7.3 Wallpaper treatment (blur / darken / gradient)

- Curated matched sets (Omarchy) vs extracted palette (matugen in end-4/ML4W; pywal in Archcraft premium/JaKooLit-class rices). Sources: §1.7, §2.2, §3.1, §5.
- Transitions: swww `grow` (radial), `fade` (cross-dissolve), `wipe`; typical 2s duration, 60fps; matugen post-command hook recolours system after change; scheme variants include fruit-salad/vibrant/expressive/tonal-spot class algorithms. Sources: https://deepwiki.com/dusklinux/dusky/4.1-wallpaper-management ; https://skip.watch/en/PLb2lA9jBCI
- Lock/overview treatment: blurred + darkened wallpaper (hyprlock blur_passes 3, blur_size 8 class; brightness ~0.3–0.82, contrast ~0.69–0.89, noise 0.0117, vibrancy 0.17 defaults). Sources: https://wiki.hypr.land/0.46.0/hypr-ecosystem/hyprlock/ ; https://deepwiki.com/AymanLyesri/ArchEclipse/7.3-lock-screen-configuration
- Wallpaper guidance: moderate contrast, clean composition, no bright centre behind windows, no high-frequency pattern. Source: https://stevinator.com/courses/omarchy/13/

**[Feather spec]** Every wallpaper ships 3 pre-rendered treatments: (1) desktop (slight bottom gradient scrim for dock/bar legibility), (2) lock (blur 24px-equivalent + darken 45% + vignette), (3) launcher/overview backdrop (blur + darken 55%). In web prototype: CSS `filter: blur() brightness()` on a scaled layer + gradient overlay — never put text directly on raw photo. Wallpaper change: 600–900ms crossfade (swww fade, shortened; 2s is show-off slow for a child) + palette crossfade if Material You.

### 7.4 Typography

- Rice canon: JetBrainsMono Nerd Font (Omarchy, arch-melon, Moonshrine), FiraCode Nerd Font (Andromeda), CaskaydiaMono (Omarchy-nix fork, 14px bar). Sources: §1.5, §4.1, §4.2, https://uuithub.com/henrysipp/omarchy-nix
- Material shell canon: Rubik / Gabarito (ii ecosystem). Source: https://github.com/Reddishye/riff-custom
- Sizes: bar 12px mono (Omarchy), 14px in forks; Omarchy text-size knob 9–20px system-wide. Sources: §1.3, §1.5.

**[Feather spec]** Child: rounded sans — Nunito / Quicksand / Baloo-class for headings, Inter/Nunito Sans for body; base 16px, bar 15–16px semibold, clock 20px+, launcher app names 15px. Parent: Inter-class sans 14px + JetBrains Mono/tabular for numbers only. Letter-spacing: headings −0.01em, tiny caps labels +0.08em. Never mono for child sentences; never <13px anywhere child-facing.

### 7.5 Spacing / gaps / radii

- Window gaps canon: gaps_in 5, gaps_out 10 (Omarchy/arch-melon/guides), 8/12 (Moonshrine), gaps_out up to 20 in guides. Sources: §1.4, §4.1, §4.3, §4.4.
- Radii canon: windows 8–10px, notifications 14px, floating bar 14px, pills 999px, Omarchy square 0 (opt-in 8). Sources: §1.4, §4.1, §4.2, §4.3.
- Module margins: 7.5px status, 8px bar edges, workspace padding 0 6px / margin 1.5px (Omarchy). Source: §1.3.

**[Feather spec]** 4px spacing grid, but child scale ×1.5–2 vs rice canon: gaps_in 12, gaps_out 16 (desktop padding), card radius 20 (Glass/iOS/Material) / 12 (Emerald), button radius 999 (child primary) / 12 (parent), notification radius 20, bar radius 18, input radius 14. Touch targets ≥44px child, ≥36px parent. Density is the adult signal; air is the child premium signal.

### 7.6 Border treatment

- Canon: 2px themed border (Omarchy/ML4W/guides), gradient active border at 45° (arch-melon 3px orange→blue; guide cyan→green), inactive muted (`#3b4261` Tokyo Night class), 1px tinted border at ~10% accent on floating glass bar (Andromeda). Sources: §1.4, §3.1, §4.1, §4.2, §4.3.
- Rainbow/animated borderangle = JaKooLit-class gamer feature. Source: https://GitHub.com/JaKooLit/Hyprland-Dots/releases

**[Feather spec]** Focus = 2px accent ring + soft shadow, never gradient rainbow. Glass surfaces: 1px `rgba(255,255,255,.18)` top-weighted border (use inset box-shadow for top highlight). Parent dashboard: 1px hairline `border` token, no coloured borders except status.

### 7.7 Icons — Nerd Font glyphs vs SVG

- Rices: Nerd Font glyphs for bar/prompt (single-weight, monochrome, cryptic), Papirus/Papirus-Dark for app/file icons, Colloid in ML4W, monochrome recolouring Material icon pack in ii forks. Sources: §1.5, §3.1, §4.1, §2.2.
- Premium tell: icon style matches type weight; app icons share one shape/container; status icons monochrome + semantic colour only on state.

**[Feather spec]** Child: full-colour rounded app icons in squircle containers (iOS/Material pattern) + filled rounded SVG status icons (Phosphor/Lucide-rounded class, 2px stroke or fill, 22–24px in bar). Parent: monochrome SVG 18px, semantic colour dots. **No Nerd Font glyphs anywhere user-facing** — they are the fastest "hacker slop" signal for parents and illegible to children. Keep glyphs only inside the child's coding sandbox terminal if at all.

### 7.8 Animation feel — curves/durations

Documented curves:
- Hyprland guide default: bezier `0.05, 0.9, 0.1, 1.05` slight overshoot; windows speed 7 (700ms), workspaces 6. Source: https://www.vinayydv.me/blog/linux-ricing-guide
- ViegPhunt-class: `ease = 0.25,0.1,0.25,1.0`; `overshot = 0.13,0.99,0.29,1.05`; windows/workspaces speed 5 (500ms) overshot + gnomed/slide, windowsOut ease slide-bottom. Source: https://deepwiki.com/ViegPhunt/Dotfiles/2.2-window-management-and-keybindings
- linuxmobile-class: wind/winIn/winOut curves; windows 6, windowsIn 6, windowsOut 5, workspaces 5, borderangle loop 30. Source: https://deepwiki.com/linuxmobile/hyprland-dots/2.1-hyprland-configuration
- Restraint school (macOS-referenced): no visible overshoot; springs for spatial movement (mass 1, stiffness 700, damping 49, ζ≈0.93, ~306ms to rest, 0.06% overshoot), easeOutQuint `0.23,1,0.32,1` entrances, almostLinear `0.5,0.5,0.75,1` exits; windowsIn 220ms popin 97%, windowsOut 130ms, fade 200ms, layers in 160ms/out 100ms, workspaces slidefade 8%. Source: https://dotfiles.v1cferr.dev/notes/desktop/motion/
- MD3-expressive school: `md3_expressive = 0.05,0.9,0.1,1.12`, windowsIn 280ms popin 85%, workspaces 380ms slidefade 20%, layers 300ms. Source: https://git.buwryy.net/buwryy/kitwm/src/commit/4918803862d549e0e9a5ab7972218ba0aa45aaef/docs/animation-tree.md
- arch-melon: everything at 60% of default time. Source: https://shadowgraph.io/typing-words/arch-melon

**[Feather spec]** Child = expressive but short: window/app open 280–320ms `cubic-bezier(.05,.9,.1,1.08)` scale .96→1 + fade; close 160ms ease-in; launcher 240ms; page/space switch 320ms slidefade 12%; island morph 350ms spring-like `cubic-bezier(.34,1.3,.64,1)`; hover lift 150ms; press scale .97 100ms. Parent = restraint school: 160–220ms easeOutQuint, no overshoot. Global: respect reduced-motion; animations toggle (already planned) must kill blur+motion together. 500–700ms rice defaults feel laggy in a web prototype — do not copy durations, copy curve shapes at 55–65% duration (arch-melon rule).

### 7.9 Launcher design

- Walker: centred panel ~420–644px wide, search input top, list below, theme colours, fuzzy match; menus reuse same surface at 295–800px widths. Sources: §1.6.
- end-4 overview: window previews + type-to-search in one surface. Source: §2.2.
- Rofi (arch-melon/Archcraft): shared colour file, accent selection row, Papirus icons, one-row scroll, click to run. Sources: §4.1, §5.

**[Feather spec]** Child launcher: centred glass panel max-width 720px, radius 28, search pill 56px tall with big placeholder ("Find an app…"), app grid 5–6 columns, 64px icons + label, recent/favourite row, empty state friendly illustration + "Ask a grown-up" action for non-allowlisted requests. No list-of-text, no terminal commands, no file paths. Parent: 640px command palette, grouped results (Children / Devices / Policies / Requests), keyboard-first.

### 7.10 Lock screen

- hyprlock canon: blurred wallpaper background (blur_passes 3, blur_size 8 class; or minimal 1/1 + brightness 0.3), huge clock (120pt class in one Catppuccin config, date 22pt), round avatar, pill input field 200×50, outline 3px, dots_size 0.33, dots_spacing 0.15, rounding −1 (full pill), fade_on_empty with 1000ms timeout, fail colour red `rgb(204,34,34)`, check colour orange. Sources: https://wiki.hypr.land/0.46.0/hypr-ecosystem/hyprlock/ ; https://deepwiki.com/AymanLyesri/ArchEclipse/7.3-lock-screen-configuration ; https://git.at.oechsler.it/samuel/nix/src/commit/a3a8a3dacd7843bbda3693b874d3df2ef9b1df00/modules/home-manager/desktop/hyprland/hyprlock.nix
- arch-melon: blurred desktop, big accent clock, round profile picture. Source: §4.1.
- ii forks: widgets follow onto lock screen, AOD black variant. Source: https://github.com/P3DROVFX/ii-p3drovfx

**[Feather spec]** Lock = blurred/darkened wallpaper, huge friendly clock + date + "Good afternoon, [name]", round avatar 96px, PIN dots (large, 16px, spring pop per digit) or parent-password pill 320×56 radius 999, time-remaining / next-unlock message in plain language ("Back at 4:00 after homework time"), parent override affordance discreet. No username text field, no monospace, no error codes — fail = gentle shake + "Try again".

### 7.11 Notifications

- Mako canon: width 300 default (350–400 in rices), max-height 100–150, margin 10–20, padding 5–15, border-size 2–3, border-radius 0 default / 4–8 riced / 14 arch-melon, font 10–14, anchor top-right, timeout 5–10s, urgency border colours. Sources: https://manpages.debian.org/unstable/mako-notifier/mako.5.en.html ; https://omfreebdy.dba.wtf/configuration/ ; §4.1.
- swaync (ML4W/JaKooLit class): notification centre panel + control-centre toggles, frosted glass variants. Sources: §3.1, https://github.com/IridescentGlow/hyprland-dotfiles
- Omarchy v4: deduping, DND, replayable history, right-click dismiss. Source: §1.8.

**[Feather spec]** Child: max 1 toast at a time, width 360, radius 20, padding 16, icon 40px squircle, title 15px semibold + body 14px, auto-dismiss 6s, parent-message variant pinned until acknowledged. Time warnings escalate via island pill, not toast spam (10 min → pill, 2 min → gentle banner, 0 → lock transition). Parent: notification centre with history + dedupe + action buttons (Approve/Deny inline).

---

## 8. Exact CSS recipes [Feather spec, derived from sources above]

### 8.1 Floating island bar (Glass/Material child)
```css
.bar{position:absolute;top:10px;left:12px;right:12px;height:48px;border-radius:18px;
 background:color-mix(in srgb,var(--surface) 72%,transparent);
 backdrop-filter:blur(20px) saturate(160%);
 border:1px solid color-mix(in srgb,var(--accent) 12%,rgba(255,255,255,.14));
 box-shadow:inset 0 1px 0 rgba(255,255,255,.18),0 12px 32px rgba(0,0,0,.28);
 padding:0 14px}
```
(10px float + 14px-class radius + 82%-class translucent surface + 10% accent border from Andromeda §4.2; inner highlight from ML4W glass §3.1; height scaled up for child targets.)

### 8.2 Glass card (ML4W recipe, child-safe)
```css
.card{border-radius:20px;
 background:radial-gradient(120% 140% at 20% 0%,rgba(255,255,255,.14),rgba(255,255,255,.05) 55%),
            color-mix(in srgb,var(--surface) 68%,transparent);
 backdrop-filter:blur(18px) saturate(150%);
 border:1px solid rgba(255,255,255,.16);
 box-shadow:inset 0 1px 0 rgba(255,255,255,.22),0 16px 40px rgba(0,0,0,.30)}
```
Light variant: white 55–65% surface, border `rgba(0,0,0,.06)`, shadow softer `0 12px 32px rgba(30,40,60,.14)`, text near-black — Latte tokens §6.

### 8.3 Pill module / island
```css
.pill{height:34px;padding:0 14px;border-radius:999px;display:flex;gap:8px;align-items:center;
 background:color-mix(in srgb,var(--surface-2) 80%,transparent);
 border:1px solid rgba(255,255,255,.10);font:600 14px/1 var(--font-ui)}
.pill.active{background:var(--accent);color:var(--on-accent)}
```
(arch-melon pill-everywhere §4.1; active = accent fill, exactly one active pill.)

### 8.4 Type scale
Child: display clock 56–72px/700 rounded; H1 28/700; card title 17/650; body 15–16/450; bar 15/600; caption 13/500 muted. Parent: H1 22/650; body 14/450; table 13.5; mono numerals 13 `font-variant-numeric:tabular-nums`.

### 8.5 Semantic colour rule (arch-melon, verbatim principle)
Accent = focused/selected/primary action only. Green = good/allowed/remaining-plenty. Yellow = attention/time-low/request pending. Red = blocked/time-up/critical only. If everything is colourful, nothing is. Source: https://shadowgraph.io/typing-words/arch-melon

### 8.6 Motion tokens
```css
--ease-pop:cubic-bezier(.05,.9,.1,1.08); --ease-out:cubic-bezier(.23,1,.32,1);
--ease-exit:cubic-bezier(.5,.5,.75,1);   --ease-spring:cubic-bezier(.34,1.3,.64,1);
--t-open:300ms; --t-close:160ms; --t-launcher:240ms; --t-page:320ms; --t-hover:150ms;
```
(Curve shapes §7.8, durations at ~60% rice canon.)

---

## 9. Feather steal / adapt / avoid — decision table

### STEAL (proven premium, child-safe)
| Pattern | From | Feather use |
|---|---|---|
| One token file → every surface | Omarchy colors.toml | 4 variants × child+parent+lock+launcher+notifications |
| Visual theme/wallpaper carousel, live preview | Omarchy v4 | Parent picks variant/wallpaper; child picks within approved set |
| One accent, strict semantics, quiet modules | arch-melon | Emerald/accent = focus; hide zero states |
| Floating islands, tinted hairline, inner highlight glass | Andromeda + ML4W | Glass/Material child bar + cards |
| Tonal surface ladder + dynamic colour | end-4/matugen | Material You variant from curated wallpapers |
| Overview = launcher | end-4 | Child app grid + search one surface |
| Right sidebar quick settings | end-4 / JaKooLit control centre | Parent quick toggles; older-child settings |
| Dynamic island pill | end-4 / Vela | Time-left / parent message / now playing |
| Blurred-darkened lock, huge clock, round avatar, pill PIN | hyprlock rices | Child lock screen |
| Deduped notifications + history | Omarchy v4 | Parent request centre |
| Flat pastel cohesion without blur | Archcraft | Potato fallback must still look designed |
| 60%-duration motion, pop-in windows, fade spaces | arch-melon | §8.6 tokens |

### ADAPT (right idea, wrong audience execution)
| Pattern | Adaptation |
|---|---|
| Omarchy 26px/12px mono bar | Parent dashboard density only; child bar 48px/15px rounded sans |
| Square corners (Omarchy) | Emerald variant radius 12; never 0 for child |
| Mono + Nerd glyphs | Parent numerals only; child SVG + rounded sans |
| Workspace pills 1..9 | Named spaces with icons (Learn/Play/Create) or none |
| Walker text launcher | Child visual grid; parent command palette |
| matugen from any wallpaper | Dynamic colour only from parent-curated set, contrast-checked |
| Gradient focus border | Solid 2px accent ring + shadow |
| btop/fastfetch widgets | Plain-language health/usage cards |

### AVOID (slop or inappropriate for child/parent trust)
- Anime/waifu wallpapers, Wallhaven/yande.re fetching, video wallpapers (end-4 defaults). Sources: §2.2–2.3.
- Terminal-first hacker aesthetic: fastfetch ASCII, CPU/RAM graphs, IP/network readouts, monospace sentences, cryptic glyphs in child UI.
- Neon/cyberpunk/rainbow borders, glow, wobble, motion blur, vignette shaders, cava visualizers (JaKooLit Neon Circuit, Vela eye-candy). Sources: §3.2, §4.4.
- AI chat / translator / phone-mirror sidebars on child desktop (end-4). Source: §2.2.
- Right-click-menu navigation (Archcraft Openbox), keyboard-only flows with no visible affordance (Omarchy Super-key model) for child; keep keyboard as accelerator, never requirement.
- Fake glass: translucent white over busy photo with no blur/border/shadow/scrim — unreadable, the v1-slop signature.
- Theme count as feature: 19–22 themes (Omarchy) is adult delight, child/parent decision paralysis. Four excellent variants > twenty okay ones.

---

## 10. Per-variant direction (applying rice lessons)

- **macOS Glass Dark/Light:** Andromeda/ML4W glass recipe (§8.1–8.2), floating bar + dock, squircle icons, Catppuccin Mocha/Latte-derived tokens, restraint motion (§7.8 macOS school). Light must be Latte-warm, not white-grey.
- **Material You:** end-4 tonal ladder + dynamic colour from curated wallpaper, large radii 20–28, shape-morph island, Rubik/Nunito-class type, expressive motion at 60% duration. No AI sidebar.
- **iOS:** flush glass bar, home-screen grid + dock, spring island, SF-like rounded sans, minimal widgets stack. Borrow rice quiet-module rule; avoid rice density.
- **Feather Emerald:** Omarchy discipline (flat surfaces, hairlines, one accent, semantic colour) + arch-melon pill logic in emerald, radius 12, Catppuccin-semantic status colours (§6), darkest/most "premium instrument" variant — also the Parent Dashboard default pairing.

Parent Dashboard across variants: Omarchy/Nord restraint — flat, hairline, mono numerals, semantic dots, command palette, notification history. If parent UI looks like the child desktop, trust drops; if it looks like a toy, trust drops faster.

---

## 11. Anti-slop checklist for v2 review

1. Screenshot in greyscale: hierarchy still clear? (colour isn't carrying layout)
2. Blur off (Potato): still designed? (Archcraft test)
3. Count radii on screen: ≤3 values, one per component class. Count fonts: ≤2. Count accent uses: accent = focus/primary only.
4. Every module earns its place; zero states hidden.
5. Text never sits on raw wallpaper — scrim/blur/surface always.
6. Icons: one style, one weight, aligned optical size; no glyph runes, no emoji-as-icons.
7. Motion: opens ≤320ms, closes ≤180ms, nothing bounces except island/press.
8. Child can complete core tasks by touch/mouse alone; parent can audit in <10s glance.
9. Theme switch recolours **everything** incl. lock/launcher/notifications in one frame.
10. No CPU/RAM/IP/fastfetch anywhere child- or parent-facing.

---

## Sources index

- Omarchy manual/features: https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy_manual.md · https://github.com/ivokun/kebun/blob/HEAD/docs/omarchy/omarchy-features-guide.md · https://learn.omacom.io/2/the-omarchy-manual/102/common-tweaks
- Omarchy v4 Quattro: https://github.com/omacom/omarchy/releases/tag/v4.0.0
- Omarchy themes/fonts: https://stevinator.com/courses/omarchy/13/ · https://git.espistachio.com/plat/omarchy/src/commit/4df545905d70b92d7c2dc62b339ff529d0075551/manual/38-fonts.md · https://github.com/claudejaune/omaseek/blob/HEAD/packages/omaseek-themes/themes.md
- Omarchy Waybar/Walker values: https://deepwiki.com/basecamp/omarchy/4.5-waybar-status-bar · https://git.espistachio.com/plat/omarchy/commit/2ca15dc76788bef0a52dc7f99770058bc8d33803.diff · https://deepwiki.com/emiliano-gandini-outeda/eclipseOS/3.3-walker-launcher
- end-4 illogical-impulse: https://deepwiki.com/end-4/dots-hyprland-wiki/2.1-illogical-impulse-configuration · https://deepwiki.com/end-4/dots-hyprland-wiki/2.2-showcase-of-configurations · https://apps.daeese.me/illogicalwindows/ · https://github.com/P3DROVFX/ii-p3drovfx · https://git.efe.best/efe/dots-hyprland/src/commit/194b470cf21b59a7f265236bec95d4ea8bff8835
- ML4W/JaKooLit/HyDE: https://itsfoss.com/best-hyprland-dotfiles/ · https://gtheme.dev/blog/hyprland-dotfiles-packs/ · https://deepwiki.com/mylinuxforwork/dotfiles/3.2-waybar-configuration · https://github.com/mylinuxforwork/dotfiles/releases · https://GitHub.com/JaKooLit/Hyprland-Dots/releases
- Rices: https://shadowgraph.io/typing-words/arch-melon · https://anuragkar.netlify.app/blogs/andromeda-rice/ · https://moonshrine-website.dev-aditya-shrimali.workers.dev/ · https://github.com/gbetokuon-stack/vela-dotfiles · https://www.vinayydv.me/blog/linux-ricing-guide
- Archcraft: https://wiki.archcraft.io/docs/window-managers/stacking-wm/openbox/ · https://www.debugpoint.com/beautiful-arch-linux/ · https://linuxdistrofinder.com/distros/archcraft/
- Palettes: https://getstackboard.com/themes · https://herdrai.com/themes/ · https://moltamp.com/blog/best-terminal-color-schemes-2026/
- Motion: https://dotfiles.v1cferr.dev/notes/desktop/motion/ · https://deepwiki.com/ViegPhunt/Dotfiles/2.2-window-management-and-keybindings
- Lock/notifications/wallpaper: https://wiki.hypr.land/0.46.0/hypr-ecosystem/hyprlock/ · https://manpages.debian.org/unstable/mako-notifier/mako.5.en.html · https://deepwiki.com/dusklinux/dusky/4.1-wallpaper-management
