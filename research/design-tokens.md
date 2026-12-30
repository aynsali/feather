# Feather design tokens

Premium Material 3 × Apple, potato-first. One accent, tonal surfaces,
glass only on chrome, blur baked into the wallpaper (vanilla Sway has no
backdrop blur and no rounded window corners — see references.md).
Default shipped theme: **Light**. Dark values are complete so a parent-side
toggle only swaps variables.

## Colour — light (default)

| Token | Value | Source |
|---|---|---|
| accent / primary | `#007AFF` | Apple systemBlue light |
| on-accent | `#FFFFFF` | M3 on-primary pairing rule |
| accent-container (selected pill tint, hover) | `rgba(0,122,255,0.12)` | Feather-derived state layer (M3 state-layer mechanic) |
| label (primary text) | `#1D1D1F` | Apple warm near-black |
| secondary-label | `rgba(60,60,67,0.60)` → solid `#48484A` on glass | Apple secondaryLabel |
| tertiary-label | `rgba(60,60,67,0.30)` | Apple tertiaryLabel |
| separator / hairline | `rgba(60,60,67,0.18)` | Apple separator family, softened |
| background (content) | `#FFFFFF` | Apple systemBackground light |
| grouped background | `#F2F2F7` | Apple systemGray6 / secondarySystemBackground |
| surface-container | `#F3EDF7` → Feather neutralised `#F5F5F7` | M3 surface-container, de-purpled |
| gray ramp | `#8E8E93 #AEAEB2 #C7C7CC #D1D1D6 #E5E5EA #F2F2F7` | Apple systemGray…6 |
| outline | `#79747E` | M3 outline light |
| success | `#34C759` | Apple systemGreen |
| warning | `#FF9500` | Apple systemOrange |
| error / urgent | `#FF3B30` | Apple systemRed light |
| bar glass | `rgba(255,255,255,0.72)` | Apple light material 60–70% white, raised for legibility over baked blur |
| panel glass (launcher) | `rgba(255,255,255,0.90)` | thicker material = more contrast (HIG) |
| notification glass | `rgba(255,255,255,0.95)` | near-solid; text must read at a glance |

## Colour — dark (swap set)

| Token | Value | Source |
|---|---|---|
| accent / primary | `#0A84FF` | Apple systemBlue dark (brighter for dark contrast) |
| label | `#F5F5F7` | Apple near-white |
| secondary-label | `rgba(235,235,245,0.60)` | Apple secondaryLabel dark |
| separator | `rgba(84,84,88,0.60)` | Apple separator dark family |
| background | `#1C1C1E` (not pure black; LCD-friendly) | Apple systemGray6 dark |
| grouped / container | `#2C2C2E` / `#211F26` | Apple gray5 dark / M3 surface-container dark |
| on-surface / variant | `#E6E1E5` / `#CAC4D0` | M3 dark |
| outline | `#938F99` | M3 outline dark |
| error | `#FF453A` | Apple systemRed dark |
| bar glass | `rgba(28,28,30,0.65)` | Apple dark material 55–65% near-black, top of range |
| panel glass | `rgba(28,28,30,0.88)` | thicker material rule |

Contrast: #1D1D1F on 72% white over a mid-tone blurred wallpaper and
#FFFFFF on #007AFF both clear the HIG 4.5:1 body floor in practice;
white-on-blue is used only for large/bold pill text (3:1 floor). Verify on
the real wallpaper once generated — if the gradient is bright at the top,
raise bar glass to 0.82 (Reduce-Transparency equivalent).

## Shape (M3 scale, Apple-softened)

M3: 0 / 4 / 8 / 12 / 16 / 28 / full. Feather mapping:

- `radius-xs 6px` — small chips inside panels
- `radius-s 10px` — inputs, list rows (between M3 small/medium, macOS-like)
- `radius-m 16px` — notifications, cards (M3 large)
- `radius-l 20px` — launcher panel (Apple widget 20–24 px, below M3 dialog 28)
- `radius-full 999px` — workspace pills, buttons, toggles (M3 full; switch track 52×32)
- Window corners: **square** (vanilla Sway). Do not fake with borders.
  Optional SwayFX upgrade: `corner_radius 12` + `layer_effects` (see sway config comment).

## Spacing (4 px grid, M3)

4 / 8 / 12 / 16 / 20 / 24 / 32. Defaults: window gaps inner 8, outer 4;
bar module padding 4×10; panel padding 16–20; dialog padding 24, button
gap 8 (M3 dialog spec). Hit targets ≥28 px (macOS default), launcher rows
≥44 px (iOS default, child-friendly).

## Typography

Inter (SF substitute) + JetBrains Mono, fallback DejaVu Sans / DejaVu Sans Mono.
No light weights anywhere (HIG). Tabular numbers in the bar/clock/battery.

| Role | Size/leading | Weight | Origin |
|---|---|---|---|
| bar / menu | 13/18 | 500 | macOS default 13 pt |
| caption / secondary | 11/14 | 500 | macOS minimum 10, raised |
| body | 14/20 | 400 | M3 Body Medium |
| body-large / launcher | 16/24 | 400 | M3 Body Large |
| title | 16/24 | 600 | M3 Title Medium, Apple semibold |
| headline | 22/28 | 600 | M3 Title Large / Headline Small zone |
| clock (lock) | 64/72 | 600 | iOS lock-screen proportion, scaled down |
| mono (terminal) | 11/16 | 400 | foot default zone |

Letter-spacing: −0.01em on headlines ≥22 px, 0 elsewhere (M3 tracking idea,
kept subtle). M3 full scale for dashboard use: Display 57/64, 45/52, 36/44;
Headline 32/40, 28/36, 24/32; Title 22/28, 16/24, 14/20; Body 16/24,
14/20, 12/16; Label 14/20, 12/16, 11/16.

## Elevation / shadow

M3 tonal elevation first, shadow second; Sway windows get **no** shadow
(vanilla). Where CSS allows (Waybar pills, mako/fuzzel are compositor
surfaces — no shadow either), keep one soft shadow only:
`0 8px 24px rgba(0,0,0,0.12)` for floating panels in web/dashboard
contexts; `0 1px 2px rgba(0,0,0,0.06)` for pills. Never stack glass on
glass (HIG): one translucent layer over the wallpaper, content opaque.

## Motion

Desktop: almost none — calm + potato. Where a surface animates (Waybar
hover, dashboard):
- enter: `cubic-bezier(0.05,0.7,0.1,1)` (emphasized-decelerate), 250 ms
- exit: `cubic-bezier(0.3,0,0.8,0.15)` (emphasized-accelerate), 200 ms
- in-place/state: `cubic-bezier(0.2,0,0,1)` (standard), 150 ms
- durations only from M3 tokens: short 50/100/150/200, medium 250/300/350/400.
No window open/close animation in Sway (none exists; do not add a fork for it).

## Fake-glass recipe (the core potato trick)

1. Wallpaper = soft multi-stop gradient (blue → teal → lavender, low
   saturation at top where the bar sits), Gaussian-blurred at generation
   time (`-blur 0x60`) with saturation lifted ~1.3× to imitate vibrancy.
2. Chrome surfaces use the glass alphas above; because the wallpaper is
   already blurred, translucency reads as frosted glass with zero
   per-frame GPU cost.
3. Content (terminal, documents, browser) stays opaque — HIG rule.
4. Lock wallpaper = same image dimmed 35% (HIG clear-glass dimming rule).
See `configs/wallpaper/README.md` for commands.
