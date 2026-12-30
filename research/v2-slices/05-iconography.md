# Feather v2 — Iconography (Slice 05)

> The slice the user flagged as where premium is won or lost. v1 failed at 1/10
> largely because icons were treated as decoration pasted in afterwards.
> This spec is the opposite: **one glyph system, two icon tiers, no exceptions.**
> Everything below is implementable as inline SVG in the web prototype.
> No emoji. No clip-art. No mismatched sets. No icon fonts.

---

## 0. Decision summary (read this first)

| Decision | Feather choice |
|---|---|
| UI glyph system | **Phosphor geometry, frozen subset, inline SVG** — Regular = resting, **Fill = active/selected**, **Bold = small/bar**, **Duotone (20% secondary) = dashboard feature/state only** |
| Master grid | Phosphor 256×256 viewBox; glyphs drawn to a 24-unit optical model (see §3). Never rescale the viewBox per icon |
| Effective stroke | Regular ≈ **1.5px at 24px** rendered; Bold ≈ 2.25px at 24px / **1.5px at 16px**. Weight-by-size matrix in §3.3 replaces a stroke slider |
| Caps / joins / corners | Round caps, round joins, soft corners everywhere. No sharp terminals anywhere in Feather |
| App icons (dock/launcher) | **Custom squircle tiles**: saturated 3-stop gradient + white **filled** glyph + top specular + inner highlight + soft drop shadow (§6). This is the Apple model, not the Lucide-in-a-box model |
| Dashboard feature tiles | Same squircle, **tinted variant**: pale tint background + saturated duotone glyph, no specular (§6.4). A rainbow dashboard is slop; a rainbow dock is correct |
| Colour rule for UI glyphs | Monochrome `currentColor` by default. Semantic colour only for status (§5). Hierarchical two-opacity only where §4.3 allows |
| Delivery | Inline SVG `<symbol>` sprite, `aria-hidden="true"`, sized by CSS tokens. **Never** an icon font, never Nerd Font glyphs, never `<img>` icons |

**Why this wins for a child laptop specifically:** a child reads the dock by
*colour + silhouette* before they read labels (that is how iPad home screens
work), while a parent reads the dashboard by *label + calm monochrome glyph*.
Feather therefore needs both languages — loud filled app tiles for the child,
quiet outline glyphs for the parent — but they must visibly come from one hand.
Phosphor is the only free set that gives the *same metaphor* in outline, fill,
bold and duotone, so the dock glyph, the sidebar glyph and the dashboard glyph
for "Videos" are literally the same drawing at different weights. That
continuity is the premium signal. Lucide/Tabler cannot do it (outline only /
filled subset only); Material Symbols can but reads instantly as "Google/Android";
SF Symbols is the gold standard but is Apple-licensed and cannot ship on Linux/web.

---

## 1. Research synthesis — what the reference systems actually do

### 1.1 SF Symbols (Apple) — the principles to steal, the assets we cannot use

- 7,000+ symbols, **9 weights** (ultralight→black) matched to San Francisco font
  weights, **3 scales** (small/medium/large) relative to cap height. The core
  rule: **a symbol's weight matches the weight of adjacent text**; scale adjusts
  emphasis without breaking weight matching. [S1][S2]
- **4 rendering modes**: monochrome (one colour, all layers), **hierarchical**
  (one colour, per-layer opacity → depth without new colours), palette (2–3
  explicit colours per layer), multicolor (intrinsic colours, e.g. battery,
  weather). SF Symbols 7 adds gradient rendering from a single source colour. [S1]
- Design variants — fill, slash, enclosed — communicate state: HIG pattern is
  **outline in toolbars/lists next to text, filled where emphasis/selection
  matters** (tab bars, swipe actions). [S2]
- Variable colour (0–1 value lighting layers: Wi-Fi strength, volume) is for
  showing *change/value*, not decoration; if the value isn't meaningful, use
  hierarchical instead. [S2]
- **Feather translation:** weight-matches-text → §3.3 matrix; hierarchical →
  our duotone/two-opacity rule (§4.3); outline-resting/filled-active → §4.1;
  variable value → Wi-Fi/volume/battery level glyphs (§7.3). We copy the
  *system*, never the glyphs (licence + platform identity).

### 1.2 Material Symbols (Google) — the axes, and why not to ship the font

- Three styles — **Outlined** (slightly rounded, dense UI), **Rounded** (fully
  rounded terminals, friendly/consumer), **Sharp** (zero radius, technical) —
  each a variable font with four axes: **FILL 0–1** (outline→solid, animatable,
  used for selected/active), **wght 100–700** (match adjacent text), **GRAD
  −50…200** (thickness without changing footprint; negative grade compensates
  white-on-black halation), **opsz 20–48** (optical size; set opsz = rendered
  px; only 20 and 24 are pixel-grid-perfect designs). [S3][S4][S5]
- Material keylines on the 24dp grid, 2dp padding, 20dp live area:
  **circle ⌀20, square 18×18, portrait 16×20, landscape 20×16** — near-equal
  areas (~314–324 units²) so round and square glyphs carry equal visual
  weight. A circle in the same box as a square covers only ~78.5% of the area,
  hence circles are drawn ~11% wider. [S6][S7]
- **Feather translation:** Rounded is the right corner language for a child
  (Phosphor already speaks it); FILL-axis state logic = our Regular→Fill swap;
  GRAD lesson = thin glyphs one step on dark backgrounds (§5.3); opsz lesson =
  weight-by-size, never naive scaling (§3). We do **not** ship the Material
  font: icon-font FOUT, ligature text read by screen readers, no multicolour,
  and instant "Android clone" identity on a Linux desktop. [S4]

### 1.3 Lucide / Tabler / Heroicons / Radix — the web defaults, and their ceilings

| Set | Grid / stroke | Styles | Ceiling for Feather |
|---|---|---|---|
| Lucide | 24, live stroke 2px default, round caps/joins | Outline only (2,098 icons, ISC) | No filled variant → active state must fake it with colour/background pill. 2px at 24px is blunt next to 13–14px text. It is shadcn/ui's default, so it now reads as "generic SaaS template" — a slop signal for this user |
| Tabler | 24, live stroke 2px | 5,491 outline + only 1,054 filled (MIT) | Widest coverage, but detail density varies across the set and most metaphors lack a filled twin; same blunt 2px default |
| Heroicons | 24 outline **1.5px**; solid 24 / mini 20 / micro 16 as *separate drawings* | 324 icons (MIT) | Best optical sizing discipline of the web sets (16px is redrawn, not scaled), elegant 1.5px — but only 324 metaphors, no Arduino/Python/shield-depth coverage, and a recognisable Tailwind identity |
| Radix | **15×15**, filled shapes | 318 icons (MIT) | Precision tool for dense dev-tool UI; 15px grid fights every Feather context size (16/20/24) and glyphs feel cramped/technical for a child |
| Phosphor | **256 grid**, strokes converted to filled shapes; Regular stroke 16 units ≈ 1.5px @24px | **6 weights per icon**: thin/light/regular/bold/fill/duotone, 1,512 icons (MIT) | No new icons since Mar 2024; bold can be heavy; duotone secondary can muddy on mid-tones. All manageable by freezing a subset (§2) |

Sources: set sizes/grids/strokes [S8][S9]; Heroicons mini/micro as separate
drawings and Radix 15px grid [S9]; Phosphor weights/duotone [S10][S11].

**Stroke maths that decides sizes** (live-stroke sets): rendered stroke =
stroke-width × (rendered size ÷ viewBox). Lucide 2px on a 24 grid renders
**1.33px at 16px** (soft, grey), 1.67px at 20px, 2px at 24px, 4px at 48px
(chunky). Off-grid sizes anti-alias badly — measured partial-pixel coverage
for a house glyph jumps from ~38% at native 24px to ~98% at 16px. Standard
sizes: **16 dense/inline, 20 buttons/toolbars, 24 navigation/standalone**;
use grid size and whole multiples as primary sizes, 16/20 as accepted
compromises. [S9] Phosphor avoids the slider problem by shipping each weight
as a separately balanced drawing — we exploit that in §3.3.

### 1.4 Phosphor weights & duotone — the chosen mechanics

- Six weights share one 256 viewBox, so swapping weight never shifts layout.
  Regular stroke 16 units ≈ **1.5px at 24px**; thin/light below, bold above;
  **fill** = solid silhouette (selected/active, status); **duotone** = primary
  layer at 100% + secondary fill at **20% opacity**, both `currentColor` by
  default — one colour at two strengths, not two colours. [S10][S11][S12]
- Established usage law (UAE Design System's Phosphor guidance, the clearest
  public rulebook): **match icon weight to adjacent text weight** (light text→
  Light, 400–500→Regular, 600–800→Bold); **fill = selected/active**;
  **duotone = state icons, larger illustrative icons, especially dark mode**;
  meaningful icons need ≥3:1 non-text contrast. [S11]
- Traps: fill/duotone change the *shape*, not just weight (a filled check
  gains a filled square behind it in some sets — audit every Fill twin before
  use); duotone's 20% layer disappears on busy/mid-tone backgrounds — test on
  the real surface, not white. [S12]

### 1.5 Windows 11 Fluent — state law and optical sizes

- Fluent UI System Icons ship **hand-drawn optical sizes 16/20/24/28/32/48**
  rather than scaled copies, and every glyph in **Regular (outline, resting)
  / Filled (active, selected, toggled)** pairs sharing the same bounding box,
  so state swaps cause zero layout shift. Segoe Fluent Icons are monoline
  (1epx stroke), minimal/harmonious/geometric; render at 16/20/24/32/40/48/64
  for crispness; filled for selected, outline otherwise. [S13][S14]
- **Feather translation:** we adopt Fluent's state law verbatim (§4.1) and its
  "same bounding box for both states" requirement as a QA check. We reject the
  assets: sharper corners and Windows identity are wrong for a soft child
  desktop, and Fluent metaphors skew enterprise.

### 1.6 macOS / iOS app icons — the dock recipe

- Master canvas 1024×1024. iOS: full-bleed opaque square, system applies the
  mask — **do not pre-round**. macOS (Big Sur+): **824×824 squircle centred in
  1024 canvas** (100px transparent margin for the system shadow), corner
  radius **185px** on the tile. The mask is a **squircle/superellipse**
  (|x/a|ⁿ+|y/a|ⁿ=1, n≈5; ≈**22.37% corner radius** with ~60% corner smoothing,
  G2-continuous curvature), not a plain rounded rectangle. [S15][S16]
- Golden-ratio icon grid: 16px base unit (64×64), φ=1.618 concentric
  circles/rectangles (defining rect 512×320), primary shape ≈80% canvas,
  squircle keyline; critical art inside ~15% safe inset. macOS content zone
  ≈600×600 centred in the 824 tile (≈73% of tile) for the main glyph, with
  room for objects that break the tile bounds. [S15][S16]
- Lighting model: light from above; subtle **top-lighter vertical gradient**,
  **1px inner top-edge highlight at 15–20% white** (polished chamfer), tactile
  matte material, no garish reflections. Liquid Glass (iOS 26) formalises a
  4-layer recipe: background gradient at **135°**, darkened **18–24% HSL L**
  from stop 1 to stop 2; solid white glyph; **specular crescent** over the top
  ~38%, white at **0.28–0.36 opacity**, blurred; soft under-glyph shadow
  (blur ≈6/1024, dy≈3, opacity 0.14–0.22); glyph centroid shifted **down
  1.2–1.8%** to compensate top-heavy specular (+2% more for triangular
  glyphs like play/send). [S16][S17]
- Apple system colours for reference (light): blue #0088FF, green #34C759,
  indigo #6155F5, orange #FF8D28, pink #FF2D55, purple #CB30E0, red #FF383C,
  yellow #FFCC00, gray #8E8E93; label opacities 100/60/30/18%. Values are
  design reference, may shift per release. [S18]
- **Feather translation:** §6 implements this at prototype scale (96-unit
  tile): 22.4% radius squircle, 3-stop gradient darkening ≈20% L, white filled
  glyph at 54–58% of tile, specular + inner highlight + glyph shadow, 1.5%
  downward optical shift. Slightly softer than Liquid Glass (specular 0.22)
  because Feather tiles sit on a desktop wallpaper, not a phone home screen.

### 1.7 Material You / Android adaptive icons — shape discipline

- Adaptive icons: 108×108dp foreground+background layers, launcher mask
  (circle/squircle/rounded-square/teardrop/square) clips both; **safe zone =
  centred 66×66dp circle** (inner 72dp guaranteed visible in some docs);
  outer 18dp per side may be clipped. Android 13+ themed icons: separate
  **monochrome silhouette** layer tinted by dynamic colour. Test under ≥5
  mask shapes. [S19][S20]
- **Feather translation:** one shape only (squircle) — shape choice is brand,
  not a user setting, on a managed child laptop. But we keep the safe-zone
  discipline: glyph inside the central 62% circle so the same tile survives
  dock (56px), launcher grid (72px) and dashboard avatar (40px) crops, and
  every app glyph must also work as a monochrome silhouette (that is exactly
  our white-on-gradient glyph, and the sidebar outline twin).

### 1.8 Nerd Fonts — why Linux bars look cheap, and the ban

- Nerd Fonts patch programming fonts with ~4,115 glyphs merged from Material
  Design Icons, Font Awesome, Devicons etc. into the Private Use Area. The
  sets were never drawn together: different grids, stroke weights, optical
  sizes and metaphors sit side by side. [S21]
- Glyph frame shapes differ (circular Firefox vs rectangular battery);
  squeezing them into one character cell distorts/squashes some and shrinks
  others, so bar icons render at visibly inconsistent sizes; mono variants
  force single-cell width (tiny/clipped), proportional variants break column
  alignment; baselines and side-bearings vary per source set, so icons float
  high/low next to text and each other; icon sets inside go stale for years
  (missing battery steps) because codepoints can't reshuffle. [S21][S22][S23]
- **Feather rule: Nerd Font glyphs are banned from every surface** — bar,
  dock, dashboard, terminal prompt mock, everything. The real Sway/Waybar
  build later must use SVG/PNG icon themes (e.g. Papirus-style or our own
  exported tiles) or text labels, never patched-font glyphs. In the prototype,
  a single Nerd Font glyph next to Phosphor SVG instantly reintroduces the
  1/10 look. This is a hard QA gate (§9).

### 1.9 Optical alignment — the invisible premium

- **Keylines:** circle ⌀20 vs square 18×18 vs portrait 16×20 vs landscape
  20×16 on a 24 grid/20 live area — equal-area shapes look equal-sized. [S6][S7]
- **Play triangle:** mass clusters at the flat left edge; centroid sits at
  w/3, box centre at w/2. Bounding-box centring looks left-heavy; shift right
  ~5% of width (≈1px at 24px, ≈2–3px in a 56px dock tile / play button). [S6][S7]
- Overshoot: round/pointed forms extend 1–3% past flat alignment lines;
  diagonals read thinner than horizontals; asymmetric glyphs (search handle,
  send plane, chevron, moon) centre by visual weight, never bounding box.
  Pixel-snap anchors at base size; even strokes centre on whole pixels, odd
  on half-pixels. [S6]
- Icon+text: size to **cap height, not line height** (≈1em–1.25em next to
  text), centre on cap height; touch target ≥44px (Apple) / 48dp (Material)
  regardless of glyph size. [S6]

---

## 2. The one system: Feather Glyphs (Phosphor-derived, frozen)

### 2.1 Source and licensing

- Base geometry: **Phosphor Icons (MIT)** — inline the SVG paths for the
  frozen subset in §7 (~85 glyphs × needed weights). Keep the MIT notice in
  the prototype source comment. Do not load Phosphor from CDN/icon font.
- Custom glyphs (drawn to §2.2, same hand): Arduino infinity, Python
  interlock, Linux penguin, Feather mark, allowlist shield-check variant,
  child-device. Six customs maximum — every custom is a consistency risk.
- Freeze means freeze: no "just one Lucide icon because Phosphor lacks it".
  If a metaphor is missing, redraw it in Phosphor geometry or pick the nearest
  Phosphor metaphor. Mixed sets are the #1 slop tell.

### 2.2 Geometry constants

| Constant | Value |
|---|---|
| viewBox | `0 0 256 256` for every UI glyph (Phosphor native) |
| Optical model | 24-unit grid, 2-unit padding, 20-unit live area; keylines circle ⌀20 / square 18 / portrait 16×20 / landscape 20×16 (in 24-model units) |
| Regular stroke | 16/256 units → **1.5px @24px, 1.25px @20px, 1.0px @16px** (hence Bold at bar size, §3.3) |
| Bold stroke | ≈24/256 units → **2.25px @24px, 1.5px @16px** |
| Light stroke | ≈12/256 → 1.125px @24px — dashboard hero/empty-state only, ≥32px |
| Thin | **Banned** below 48px; effectively banned in Feather v2 |
| Caps / joins | Round / round, everywhere, no exceptions |
| Corner radius (glyph-internal) | Soft: ≈2 units on 24-model (≈21/256) for containers (folder, card, device); small details ≥1 unit. Sharp corners = wrong brand |
| Counter / gap minimum | No enclosed counter or inter-stroke gap < 2 units (24-model) — below that it fills in at 16–20px |
| Detail budget | ≤3 interior details per glyph at UI sizes. If it needs a 4th, it's an illustration, not an icon |
| Fill variant | Phosphor Fill twin, same outer bounding box as Regular (verify per glyph, §9) |
| Duotone variant | Phosphor Duotone: secondary layer `opacity="0.2"`, same `currentColor` |
| Colour | `fill="currentColor"` on paths; colour set by CSS `color` on parent |

### 2.3 Why 1.5px-effective, not Lucide 2px or Heroicons 1.5px-live

- At Feather's text sizes (12–14px bar/sidebar, 14–16px dashboard), a 2px
  stroke @24px outweighs the text stem (~1.2–1.4px for 500-weight UI sans)
  and every row looks bold/shouty — the "cheap Linux rice" bar look.
- 1.5px @24px matches 500–600 weight text, reads premium-calm (Apple/Fluent
  territory), and Bold gives us the small-size compensation Lucide lacks
  without a stroke slider that would thin counters unevenly.
- Heroicons outline is also 1.5px and lovely, but has no duotone, a small
  metaphor set, and its solid twins are separate size drawings — more files,
  less continuity with dock tiles.

---

## 3. Sizes, optical sizing, weight-by-size matrix

### 3.1 Size tokens (only these sizes exist)

| Token | Glyph px | Context |
|---|---|---|
| `--ic-xs` | 14 | Inline in 12–13px text, badges, table meta. Bold weight only. Sparingly |
| `--ic-bar` | **16** | Top bar status (wifi, battery, volume, moon), menu items, breadcrumbs |
| `--ic-sm` | 18 | Compact buttons, chips, search field, list trailing actions |
| `--ic-list` | **20** | Sidebar/nav rows, list leading icons, buttons with label, dashboard nav |
| `--ic-md` | **24** | Dashboard card headers, toolbar primary actions, empty-state small, settings rows |
| `--ic-lg` | 32 | Dashboard feature glyph inside tinted tile, empty states, onboarding |
| `--ic-xl` | 40–48 | Hero/empty-state illustration glyph (Light or Duotone), parent dashboard summary |
| App tile | **48–56 dock, 64–72 launcher, 40 dashboard avatar** | §6. Glyph inside tile = 54–58% of tile |

No other sizes. 15/17/19/22/26px icons are how sets start looking drunk.
If a layout "needs" 22px, the layout is wrong; use 20 or 24.

### 3.2 Minimums and targets

- **Minimum glyph size: 14px** (Bold only, simple glyphs: check, x, plus,
  chevron, dot). Complex glyphs (shield, chart, calendar) minimum 16px,
  preferably 20px.
- **Hit target ≥40×40px** child desktop, **≥36×36px** parent dashboard dense
  rows, 44×44px preferred (Apple HIG) / 48dp Material as ceiling reference. [S6]
  Glyph stays token-sized, centred in the target; never inflate glyph to fill target.
- Dock tile 56px with ≥8px gap; launcher tile 64–72px, label below (§5.4).

### 3.3 Weight-by-size matrix (the opsz/GRAD replacement)

| Rendered size | Resting | Active/selected | Notes |
|---|---|---|---|
| 14–16px (bar) | **Bold** | Fill | Regular @16px = 1.0px stroke → grey mush on wallpaper/glass |
| 18–20px (list) | Regular (Bold if on glass/photo) | Fill | Regular @20px = 1.25px, correct next to 14px/500 text |
| 24px (card) | Regular | Fill | 1.5px, matches 15–16px/500–600 headings |
| 32px (feature) | Regular or Duotone | Fill or Duotone | Duotone secondary becomes legible here |
| 40–48px (hero) | Light or Duotone | — | Regular @48px = 3px effective, chunky; Light ≈2.25px, calm |

Dark-background compensation (Material GRAD lesson): white glyphs on dark
halate and look bolder — on dark themes use Regular where light theme uses
Bold at 18–20px, and never Bold+white+glow/shadow together. Bar on dark
wallpaper: Bold 16px white at 92% opacity, not 100% (§5.3).

### 3.4 Alignment and optical centring rules

1. **Flex centre, then nudge.** `display:inline-flex; align-items:center`
   gets mathematical centre; apply per-glyph optical nudges from §7 notes
   (play +5% x, chevron +1px toward point at 20–24px, search −0.5px, etc.).
   Nudges live in CSS classes (`.ic-play{transform:translateX(1px)}` at 24px,
   scaled per token), never by editing path data per instance.
2. **Icon+label baseline:** centre glyph on text cap height. With 14px text /
   20px glyph, glyph centre ≈ text centre −0.5px. Test with "Ag" strings, not
   with all-caps. Never `vertical-align: baseline` on the SVG (it sits on the
   text baseline and floats high) — use flex or `vertical-align:-0.125em` for
   true inline-in-paragraph icons at 1em size.
3. **Rows:** all leading glyphs in a list share one token size and one weight,
   even if metaphors differ in density. A bold-looking glyph in a regular row
   is a bug, not emphasis.
4. **Keyline check:** circle-metaphor glyphs (globe, clock, user) must render
   visibly larger-boxed than square-metaphor glyphs (folder, calendar, device)
   at the same token — Phosphor already bakes this in; do not "fix" it by
   scaling individual glyphs in CSS.
5. **No per-instance transforms** except the documented nudges and 90°/180°
   rotations of directional glyphs (chevron/arrow families). Mirroring for
   RTL is out of scope for v2 but do not bake direction into path data.

---

## 4. State rules: outline vs filled vs duotone/hierarchical

### 4.1 The state law (Apple + Fluent + Material, unanimous)

> **Outline (Regular/Bold) = resting, available, unselected.
> Filled (Fill) = active, selected, engaged, current.**
> Colour change alone never signals selection; background pill alone never
> signals selection. Fill swap + colour/weight of label together do. [S2][S13]

| Surface | Resting | Active / selected / engaged |
|---|---|---|
| Child dock | App tile (always filled/colourful — tiles are objects, not states) + running dot | Tile unchanged; running indicator dot + label weight; never outline-ify a dock tile |
| Launcher grid | App tile + label | Pressed: tile scales 0.96, specular dims; no glyph swap |
| Sidebar / nav (both apps) | Regular 20px, secondary colour | **Fill 20px**, accent colour, label 600, subtle tinted row background |
| Top bar status | Bold 16px monochrome | Engaged toggles (wifi on, DND on, mute): Fill or slashed variant + semantic colour if §5 allows |
| Toolbar / icon buttons | Regular 20/24px | Toggled-on (e.g. grid view, favourite): Fill + accent. Momentary actions (plus, trash, download): never Fill |
| Tabs (dashboard) | Regular 20px | Fill 20px + accent underline/pill |
| List rows (apps, sites, schedule) | Regular/duotone tile per §6.4 | Selected row: Fill glyph; checkbox/radio are their own filled-state glyphs |
| Media transport | Play/Pause are **Fill always** (they are solid-shape metaphors; outline play looks broken at small size) inside a filled circular button | — |
| Badges / status dots | Solid dot (filled circle) always | — |

### 4.2 When filled is forbidden

- Momentary verbs (add, delete, send, download, sync, search, edit) — Fill
  would falsely imply a persistent engaged state.
- Dense tables/logs (parent dashboard): Fill mass destroys scanability;
  Regular 16–20px monochrome only, semantic colour sparingly.
- Next to body text inline: outline/hierarchical only (Apple toolbar/list rule). [S2]

### 4.3 Duotone / hierarchical (two-opacity) rules

Duotone = Phosphor Duotone (secondary 20%) — our implementation of Apple
hierarchical rendering (one colour, layered opacity). [S1][S11]

**Use duotone for:**
- Dashboard feature tiles (§6.4): shield, chart, clock, wifi, lock at 24–32px
  inside tinted squircles. This is where premium depth lives in the dashboard.
- Empty states and onboarding at 40–48px.
- State icons where the secondary layer *is* the meaning (shield-check fill
  behind check, calendar with highlighted day, battery level fill).

**Never duotone:**
- Below 20px (secondary layer vanishes/muddies — test on real background). [S12]
- In the top bar, sidebar rows, buttons, or next to labels in lists.
- Two duotone glyphs adjacent at same size in a toolbar (visual noise).
- Duotone + gradient + shadow stacking. One depth cue per element.

Palette rendering (two true colours) is reserved for: Photos petals, Python
interlock, browser compass needle, status battery charging bolt. Everything
else one colour. Multicolor intrinsic (Apple-style) only for battery level
and traffic-light status dots. [S1]

### 4.4 Slash / enclosed variants

- Slash = disabled/unavailable: wifi-slash, bell-slash, eye-slash, lock for
  blocked. Slash glyphs replace, never overlay a CSS line. Blocked app/site
  in allowlist: tile desaturated 70% + lock badge bottom-right (§6.5), not a
  slash across the whole tile.
- Enclosed (glyph in circle) = standalone status/help affordance only
  (info, warning, check-circle for success toast). Do not enclose nav glyphs.

---

## 5. Colour rules

### 5.1 UI glyph colour tokens

| Role | Light theme | Dark theme | Use |
|---|---|---|---|
| `--ic-primary` | #1C1C1E (label) | #F5F5F7 | Headings-adjacent, primary actions |
| `--ic-secondary` | rgba(60,60,67,0.60) | rgba(235,235,245,0.60) | Resting nav/list glyphs (Apple secondaryLabel) [S18] |
| `--ic-tertiary` | rgba(60,60,67,0.30) | rgba(235,235,245,0.30) | Chevrons, trailing meta, disabled (never for meaningful-alone icons) |
| `--ic-accent` | Feather accent (per theme slice; default #2563EB) | #60A5FA | Selected Fill glyphs, links, primary icon buttons |
| `--ic-on-accent` | #FFFFFF | #FFFFFF | Glyph inside filled accent button |
| Bar on wallpaper/glass | #FFFFFF @92% + text-shadow 0 1px 8px rgba(0,0,0,.35) | same | Child desktop top bar; never pure black glyphs on photo wallpaper |

Contrast: meaningful glyphs ≥**3:1** against their surface (WCAG non-text);
glyph+label pairs: label carries 4.5:1, glyph ≥3:1. [S11][S18]
Never colour alone: status = glyph shape + colour + label/dot position.

### 5.2 Semantic icon colours (status only, never decoration)

| Meaning | Light | Dark | Glyphs |
|---|---|---|---|
| Success / allowed / online | #16A34A | #30D158 | check-circle, shield-check, wifi, battery ≥40% |
| Warning / time nearly up | #D97706 | #FF9F0A | timer, clock, battery 20–39%, sun (brightness) |
| Danger / blocked / offline | #DC2626 | #FF453A | shield-slash, lock (blocked), wifi-slash, battery <20%, trash (hover only) |
| Info / sync / update | #2563EB | #0A84FF | arrows-clockwise, download, info |
| Media / favourite | #E11D48 | #FF375F | heart Fill only when favourited |
| Neutral system | §5.1 secondary | §5.1 secondary | gear, search, chevrons, eye, volume, moon |

Rules: trash is neutral until hover/focus (red trash at rest screams);
volume/moon/sun never semantic-coloured; a row gets **one** semantic-coloured
glyph maximum; semantic colour + Fill together only for engaged status
(favourited heart, blocked shield).

### 5.3 Theme behaviour

- **Light (Material-leaning):** Regular weight default, secondary-label
  glyphs, duotone tiles on white cards with tint backgrounds (§6.4).
- **Dark (Apple-leaning):** one weight step lighter at 18–20px (halation),
  glyph opacity 92% for primary white, duotone secondary opacity raised to
  **0.28** (20% disappears on near-black — Phosphor guidance notes duotone
  works particularly well in dark mode when tuned [S11]), app-tile specular
  unchanged, tile drop shadow deeper (rgba(0,0,0,.45)).
- **Wallpaper/glass (child desktop):** bar glyphs white Bold 16px with soft
  shadow; dock tiles keep full colour (they are the colour anchor); window
  chrome glyphs follow window theme, not wallpaper.
- **High-contrast / forced-colors:** glyphs are `currentColor` SVG, so they
  inherit forced colours automatically (Fluent does the same [S13]); app tiles
  keep gradients but gain 1px solid outline. Test once, don't design for it daily.

### 5.4 Icon + label pairing

| Context | Glyph | Label | Gap | Alignment |
|---|---|---|---|---|
| Dock tile | 56px tile | 11px / 500, below, white w/ shadow on wallpaper | 4px tile→label | Centre; label max 1 line, never ellipsis a child's app name — shorten name instead |
| Launcher | 64–72px tile | 12px / 500 below | 6px | Centre |
| Sidebar row | 20px | 14px / 500 (600 active) | 10px | Left; glyph box fixed 20px so labels align in a column |
| Button with icon | 18–20px | 14px / 600 | 8px | Centre group; icon before label (trailing only for chevron/external) |
| List row leading | 20px or 40px tile | 14–15px / 500 + 12–13px secondary | 12px | Glyph/tile centre vs two-line text block centre |
| Dashboard card header | 24px duotone in 40px tint tile, or bare 24px | 15–16px / 600 | 10px | Cap-height centre |
| Bar status | 16px Bold | 12–13px / 500 tabular numbers | 6px | Centre; fixed-width number slots so bar never dances |
| Chip / pill | 14–16px Bold | 12–13px / 600 | 6px | Centre; pill padding 6px 10px |

Label rules: sentence case; verb labels for actions ("Add app", not "Plus");
icon-only buttons require tooltip + `aria-label` and are allowed only for
universal metaphors (search, plus, x, chevron, play/pause, volume, wifi,
settings gear in bar). Everything else gets a label — especially for a child
and for a parent who didn't design this.

---

## 6. App icon recipes (squircle tiles)

### 6.1 Shared tile construction (every tile, no deviations without a note)

Prototype coordinate system: `viewBox="0 0 96 96"` per tile (scales cleanly to
48/56/64/72). Implement as one inline SVG per app icon, or HTML div + inline
SVG glyph — SVG-only preferred so specular/shadow clip correctly.

1. **Squircle shape:** superellipse, corner radius **22.4% of tile side**
   (≈21.5 units on 96). Preferred: generated superellipse path (n≈5) [S15];
   acceptable prototype fallback: `<rect x="0" y="0" width="96" height="96"
   rx="21.5">` — visually 95% there at dock size, but do not use CSS
   `border-radius:22%` on a div *and* SVG rects mixed in one dock.
   Pick one construction for all tiles.
2. **Background gradient:** `linearGradient` angle **165°** (near-vertical,
   light from top, slight diagonal life), 3 stops: **0% light / 55% base /
   100% deep**, deep stop ≈18–24% HSL-L darker than base [S17]. Exact hex per
   app in §6.3. Never flat fill, never rainbow gradient, never radial candy.
3. **Specular crescent:** ellipse cx=48 cy=14 rx=44 ry=26, white,
   opacity **0.20** (0.16 on white/pale tiles), `filter: blur(6px)`, clipped
   to squircle. Occupies top ~35%, fades to nothing by equator. [S17]
4. **Inner edge highlight + shade:** inset overlay rect (same squircle path,
   fill none): top inner stroke white 0.35 opacity 1px; bottom inner stroke
   black 0.10; plus hairline outer stroke rgba(0,0,0,0.08) 1px so pale tiles
   (Photos, Clock) separate from pale wallpapers. HTML equivalent:
   `box-shadow: inset 0 1px 0 rgba(255,255,255,.35), inset 0 -1px 0 rgba(0,0,0,.12)`.
5. **Glyph:** white `#FFFFFF` **filled** silhouette (Phosphor Fill or custom
   §6.3), bounding box **52–56 units (54–58% of tile)**, centred x, centre y
   shifted **down 1.5 units** (1.5% optical compensation [S17]; play/send
   triangles +1 extra unit down and +2 units right). Glyph drop shadow:
   `filter: drop-shadow(0 2px 3px rgba(0,0,0,0.18))`.
6. **Tile drop shadow (CSS on container):**
   `0 10px 24px rgba(15,23,42,0.18), 0 2px 6px rgba(15,23,42,0.12)` light
   surfaces; on wallpaper/dark: `0 12px 28px rgba(0,0,0,0.35), 0 2px 8px rgba(0,0,0,0.25)`.
   Dock magnification (if any) scales tile+shadow together, max 1.15×.
7. **Safe zone:** all glyph ink inside central circle ⌀62 units (Android
   safe-zone discipline [S19]); gradient/specular bleed to edges. Nothing
   important in corners — corners are for light, not content.
8. **Small-size simplification:** at 40px dashboard-avatar size, drop specular
   blur (keep gradient + highlight), glyph grows to 60% of tile. At ≤32px do
   not use tiles at all — use bare glyph (Regular/Fill) instead.

**Palette discipline:** hues are assigned so dock neighbours never clash and
no two saturated tiles share a hue family. Saturation/value band is held
consistent (base stops roughly HSL S 65–85%, L 42–55%) so the dock reads as
one family photographed under one light — this, not the individual colours,
is what makes an Apple dock look expensive. Pastel tiles, neon tiles and
black tiles mixed randomly = clip-art sheet.

### 6.2 Reference implementation (Browser tile)

```html
<svg class="app-tile" viewBox="0 0 96 96" role="img" aria-label="Browser">
  <defs>
    <linearGradient id="g-browser" x1="0" y1="0" x2="0.26" y2="1">
      <stop offset="0"   stop-color="#38BDF8"/>
      <stop offset="0.55" stop-color="#2563EB"/>
      <stop offset="1"   stop-color="#1E40AF"/>
    </linearGradient>
    <clipPath id="clip-tile"><rect width="96" height="96" rx="21.5"/></clipPath>
  </defs>
  <g clip-path="url(#clip-tile)">
    <rect width="96" height="96" fill="url(#g-browser)"/>
    <ellipse cx="48" cy="14" rx="44" ry="26" fill="#fff" opacity="0.20"
             style="filter:blur(6px)"/>
    <!-- glyph: white filled compass/globe, 54u box, centre (48, 49.5) -->
    <g fill="#fff" style="filter:drop-shadow(0 2px 3px rgba(0,0,0,.18))">
      <!-- compass ring + needle paths here -->
    </g>
    <rect width="96" height="96" fill="none" stroke="rgba(255,255,255,.35)"
          stroke-width="1" transform="translate(0 .5)"/>
  </g>
  <rect width="96" height="96" rx="21.5" fill="none"
        stroke="rgba(0,0,0,.08)"/>
</svg>
```

Gradient IDs must be unique per tile instance (`g-browser`, `g-code`, …) or
defined once in a hidden defs sprite. Duplicate IDs = wrong colours silently.

### 6.3 The 19 recipes

Glyph box = % of tile side. "Fill twin" = Phosphor Fill path scaled into the
glyph box. All glyphs white unless a palette exception is stated.

#### Child desktop apps (Tier A — saturated dock/launcher tiles)

| App | Gradient 0% → 55% → 100% (165°) | Glyph (filled silhouette) | Box / optical notes |
|---|---|---|---|
| **Browser** | `#38BDF8 → #2563EB → #1E40AF` | Compass: white ring (stroke 5u, fill none) + needle: north half `#F87171`, south half white, centre dot white. Palette exception (Safari language) | 58%; needle rotated 45° NE; ring is the one stroked glyph allowed on a tile |
| **Code** | `#8B5CF6 → #7C3AED → #4C1D95` | `</>`: two chevron brackets + slash, stroke 6u round caps, white; slash opacity 0.75 (hierarchical) | 56% wide × 44% tall; brackets optically centred, slash through centre |
| **Videos** | `#FB7185 → #E11D48 → #881337` | Play triangle, white, corner radius 4u on all vertices | 46% (triangle mass); shift **+2.5u right, +1u down** from box centre [S6][S17] |
| **Files** | `#FCD34D → #F59E0B → #B45309` | Folder: back panel `#FFFBEB` opacity 0.55, front panel white, tab on back panel. Two-opacity folder, no outline | 60% wide × 48% tall; front panel top edge at 42% height |
| **Music** | `#F472B6 → #DB2777 → #831843` | Eighth-note pair (beamed notes), white (Phosphor MusicNotes Fill) | 52%; beam slants up-right; stems vertical, note heads ellipses tilted −15° |
| **Photos** | `#FFFFFF → #F8FAFC → #E2E8F0` (pale tile, specular 0.10, hairline stroke mandatory) | 8-petal pinwheel, palette exception: petals `#F87171 #FB923C #FACC15 #4ADE80 #2DD4BF #38BDF8 #818CF8 #E879F9`, each petal ellipse rotated 45° steps, opacity 0.85, centre white | 58%; the **only** multicolour tile — that restraint is why it works (Apple Photos language) |
| **Settings** | `#94A3B8 → #64748B → #334155` | Gear, 8 teeth, white; hub is a cutout circle showing gradient (mask, not grey paint) | 58%; tooth width = gap width; rotate 22.5° so a tooth points up |
| **Terminal** | `#1F2937 → #111827 → #030712` | Prompt `>_` : chevron stroke 6u `#34D399`, underscore bar white 14×5u radius 2.5u. Palette exception | 54% wide; chevron apex at centre-left, underscore baseline-aligned with chevron bottom |
| **Arduino** | `#2DD4BF → #0D9488 → #134E4A` | Infinity loop (custom): two overlapping circles as one continuous stroke 6u white; `−` cutout in left loop, `+` cutout in right loop | 62% wide × 36% tall (wide glyph exception); loop crossing at centre |
| **Python** | `#1E40AF → #1E3A8A → #172554` | Interlock (custom, simplified): top rounded block `#60A5FA`, bottom rounded block `#FACC15`, offset interlock, eye dots in tile-navy. Palette exception; abstract blocks, **not** the Python logo artwork | 52%; blocks radius 8u; yellow block lower-right, blue upper-left |
| **Linux** | `#44403C → #292524 → #0C0A09` (warm charcoal — separates from Terminal's cool black and Settings' slate) | Penguin silhouette (custom, geometric): white belly ellipse, head/body one white silhouette with belly cutout in tile colour, beak + feet `#F59E0B` small triangles/ellipses. No cartoon eyes, no scarf, no clip-art Tux | 50% tall-dominant; beak is the only warm accent; test silhouette at 40px — if it reads as bowling pin, widen body 10% |

#### Parent-dashboard / system features (Tier A recipe + Tier B tint variant)

Use Tier A saturated tile when the feature appears as a launcher/dock-style
object or onboarding hero; use Tier B tint (§6.4) inside dashboard cards/lists.
Same glyph both tiers.

| Feature | Tier A gradient | Glyph | Tier B tint bg / glyph colour |
|---|---|---|---|
| **WiFi** | `#22D3EE → #0891B2 → #155E75` | Three arcs + dot, white, stroke 6u round caps, arcs centred on dot; dot at 62% height (arcs fan upward, optical centre below box centre) | bg `#ECFEFF`, glyph `#0891B2` duotone |
| **Lock** | `#818CF8 → #4F46E5 → #312E81` | Padlock: shackle stroke 6u white arc, body white rounded rect radius 6u, keyhole cutout in gradient | bg `#EEF2FF`, glyph `#4F46E5` duotone |
| **Message** | `#4ADE80 → #16A34A → #14532D` | Speech bubble white, tail bottom-left, three dots cutout in gradient (or hierarchical 0.35 white dots) | bg `#F0FDF4`, glyph `#16A34A` duotone |
| **Clock / Schedule** | `#FFFFFF → #F1F5F9 → #CBD5E1` pale tile (like Photos; hairline mandatory) | Clock face: ring stroke 5u `#1C1C1E`, hands `#1C1C1E` (hour 10:10 — classic watch-ad position, symmetric, friendly), second hand `#E11D48` palette exception, centre dot | bg `#F8FAFC` + hairline, glyph `#334155`; schedule variant: calendar glyph (below) |
| **Shield / Allowlist** | `#34D399 → #059669 → #064E3B` | Shield white silhouette, check cutout in gradient (mask) stroke 6u; shield top edge flat, sides curve to bottom point | bg `#ECFDF5`, glyph `#059669` duotone — **the** dashboard hero glyph, 32px in 56px tile |
| **Chart / Usage** | `#818CF8 → #6366F1 → #3730A3` (indigo — distinct from Browser royal blue and Code violet; Lock shares the indigo family but never sits beside Chart) | Three bars white, heights 40/65/90%, radius 3u tops, baseline bar opacity 0.4 hierarchical; or Phosphor ChartBar Fill | bg `#EEF2FF`, glyph `#6366F1` duotone |
| **Parent** | `#FB923C → #EA580C → #7C2D12` (warm deep orange = adult/human warmth; Files owns amber-yellow, this is deeper and never adjacent in dock) | Person: head circle + shoulders arc, white (Phosphor User Fill), full bust inside safe zone | bg `#FFF7ED`, glyph `#EA580C` duotone |
| **Child device** | `#7DD3FC → #0284C7 → #0C4A6E` (sky, lighter/brighter than Browser royal blue — child = lighter value of family) | Laptop: screen white rounded rect radius 5u with Feather dot/check cutout, base bar white trapezoid; or Phosphor Laptop Fill | bg `#F0F9FF`, glyph `#0284C7` duotone |

**Schedule variant** (when Clock means timetable, not time): calendar tile —
gradient `#FCA5A5 → #EF4444 → #7F1D1D`, white calendar page, top binder strip
opacity 0.35, two ring binders, day dot grid 3×2 hierarchical. Use Clock tile
for screen-time limits, Calendar tile for schedule/bedtime. Never both in one row.

### 6.4 Tier B — dashboard tinted feature tile (the dashboard workhorse)

```css
.feature-tile{
  width:44px;height:44px;border-radius:13px; /* 29.5% — softer at small size */
  display:grid;place-items:center;
  background:var(--tint-bg); /* per §6.3 Tier B, ~8–12% hue on white */
  box-shadow:inset 0 0 0 1px rgba(15,23,42,.05);
}
.feature-tile svg{width:24px;height:24px;color:var(--tint-fg)}
/* hero variant: 56px tile, radius 16px, 32px duotone glyph */
```

No specular, no drop shadow, no gradient in Tier B. Depth comes from duotone
secondary (20% light / 28% dark) + tint contrast. Dark theme Tier B: tint bg
= hue at 16% opacity on card surface, glyph = lighter hue step (e.g. shield
glyph #34D399 on rgba(5,150,105,.16)).

### 6.5 Tile states and badges

| State | Treatment |
|---|---|
| Running (dock) | 4px dot below tile, white/accent, 4px gap. Never a ring around tile |
| Blocked / not allowed | Tile saturation 30%, brightness 0.92; lock badge: 18px indigo squircle (radius 6px) bottom-right overlapping tile edge by 4px, white lock glyph 11px Bold. Label unchanged |
| Time limit reached | Tile unchanged; clock badge (amber, same badge geometry) + label gets "· Done for today" secondary line in launcher |
| Needs parent approval | Amber dot badge top-right (10px, white 2px ring) — dot only, no glyph |
| Updating / syncing | Progress ring around tile (2px, accent, on squircle path) — never spinner over glyph |
| New app | No "NEW" ribbon. Ever. Dot badge if truly needed |

Badges sit on the squircle corner diagonal, overlapping by 25% of badge size,
with 2px surface-coloured ring so they separate from tile and wallpaper.

---

## 7. UI glyph list (frozen subset)

Phosphor name = source metaphor. Weights: **R** Regular, **B** Bold,
**F** Fill, **D** Duotone. "Default" is resting weight at list size (20px);
bar size always steps up to Bold per §3.3. Path approach notes cover optical
nudges and redraws. If a glyph is not in this table, it does not ship in v2
without adding a row here first.

### 7.1 Navigation & structure

| Glyph | Phosphor source | Default → Active | Size contexts | Notes |
|---|---|---|---|---|
| Home | House | R → F | 20 sidebar, 24 tab | Roof apex overshoot +0.5u; door counter must stay open at 16px Bold |
| Apps grid | SquaresFour | R → F | 20, 24 | Four rounded squares radius 2u; launcher button in dock is this glyph bare, not a tile |
| Back / Forward | CaretLeft / CaretRight | B | 16, 20 | Chevron nudge +1px toward point; never ArrowLeft for in-app back (arrow = external/strong) |
| Expand / Collapse | CaretDown / CaretUp | B | 14–20 | Rotate one glyph 180°, don't ship both paths |
| Disclosure (list) | CaretRight | B, tertiary colour | 14–16 | Trailing edge, vertically centred on first text line |
| External / Open | ArrowUpRight | B | 14–16 | Trailing after label, gap 4px, superscript-aligned |
| Arrow right/left/up/down | ArrowRight etc. | B (R at 24) | 16–24 | Shaft + head; head wings 45°; nudge 0.5px toward head. "Continue" buttons: ArrowRight trailing |
| Search | MagnifyingGlass | R → F (rare) | 16 bar, 18 field, 20 toolbar | Lens circle keyline ⌀, handle at 45° SE; optical centre −0.5px x/y (handle mass) |
| Menu | List | R | 20, 24 | Three lines, middle line full width (no hamburger shortening tricks) |
| Close | X | B | 14–20 | Hit target 36px min despite small glyph; never red at rest |
| Plus / Add | Plus | B | 16–24 | In filled accent circle button: white Plus 20px in 40px circle (primary add) |
| Minus | Minus | B | 16–20 | Stepper pair with Plus, same weight/size |
| Check | Check | B | 14–24 | Short arm + long arm; nudge +0.5px right; success version = CheckCircle F semantic green |
| More (overflow) | DotsThreeVertical / DotsThree | F (dots are solid) | 18–20 | Vertical in lists, horizontal in toolbars. Dots ⌀3u at 24-model |
| Drag handle | DotsSixVertical | F, tertiary | 16–20 | Only on draggable rows (schedule reorder); cursor grab |
| Filter | Funnel | R → F when filters active | 18–20 | Active filter also gets count badge; Fill alone is not enough |
| Sort | ArrowsDownUp | R | 16–18 | Dashboard tables only |

### 7.2 Media & content

| Glyph | Phosphor source | Default → Active | Size contexts | Notes |
|---|---|---|---|---|
| Play | Play | **F always** | 16–32 | Triangle radius corners; +5% x nudge [S6]; in 44px filled circle button glyph = 18px |
| Pause | Pause | **F always** | 16–32 | Two bars radius 1.5u, gap = bar width |
| Skip next/prev | SkipForward / SkipBack | F | 20–24 | Triangle + bar; mirror by rotation, check nudge flips |
| Volume | SpeakerHigh / SpeakerLow / SpeakerX | R (B bar) | 16 bar, 20 settings | Level = arc count (variable-value glyph [S2]); mute = SpeakerX + neutral colour, red only in parent alert context |
| Music note | MusicNote / MusicNotes | R → F | 20 list | List twin of Music tile glyph |
| Video | VideoCamera / PlayCircle | R → F | 20 list | Videos list rows use PlayCircle; camera metaphor only for recording |
| Image / Photo | Image | R → F | 20 list | Mountain + sun dot; sun dot solid even in Regular |
| Folder | Folder | R → F (open: FolderOpen) | 20–24 | Files list twin; filled folder in accent tint for selected |
| File | File / FileText | R | 20 | Dog-ear fold; FileText lines hierarchical 0.4 opacity |
| Download | DownloadSimple | R | 18–24 | Arrow into tray; momentary verb, never Fill |
| Upload | UploadSimple | R | 18–24 | Mirror of download; parent dashboard only |
| Share / Send | PaperPlaneTilt | R → F (sent state flash only) | 18–24 | Plane points NE; nudge +1px x, −0.5px y toward nose. Chat send button: white F in accent circle |
| Message | ChatCircle / ChatTeardrop | R → F | 20 nav | Bubble + tail; unread = dot badge, not Fill |
| Bell | Bell | R → F (unread) / BellSlash (muted) | 16 bar, 20 nav | Clapper dot solid; slash variant replaces, §4.4 |
| Heart | Heart | R → F rose (favourited) | 18–24 | Only semantic-Fill verb allowed (§5.2) |
| Star | Star | R → F amber | 16–20 | Ratings/featured; not a favourite synonym — pick Heart **or** Star per surface |
| Bookmark | BookmarkSimple | R → F | 18–20 | Saved videos/sites in child UI |

### 7.3 System bar & device (16px Bold unless stated)

| Glyph | Phosphor source | States | Notes |
|---|---|---|---|
| WiFi | WifiHigh / WifiMedium / WifiLow / WifiSlash | Arc count = strength (variable value [S2]); slash = off/blocked | Arcs centred on dot; at 16px Bold verify arc gaps ≥1.5px rendered or drop to 2-arc simplification |
| Battery | BatteryFull / High / Medium / Low / Warning + charging bolt overlay | Fill level inside outline; <20% semantic red, charging bolt semantic green or white-on-bar | Horizontal battery, nub right; level fill is hierarchical solid; % label tabular, fixed slot |
| Brightness | Sun | R/B; SunDim for low | Rays = 8 short round-cap strokes; centre circle counter open |
| Night / DND | Moon | R → F when DND/bedtime active | Crescent mass left; nudge +0.5px right. Bedtime active also shows Clock in dashboard |
| Bluetooth | Bluetooth | R → F connected | Parent dashboard/device page only; not in child bar by default |
| Location | MapPin | R → F active | Only if location feature surfaces; pin point overshoot below keyline |
| Power | Power | R | Shutdown menu; never red at rest |
| Lock (bar) | Lock | F 14px | Locked-session indicator; dashboard Lock tile is §6.3 |
| User / Parent | User / Users | R → F | Parent = single User; family = Users. Avatar initials replace glyph when known |
| Child device | Laptop / DeviceMobile / Desktop | R → F | Match actual device form; dashboard list twin of §6.3 tile |
| Sync | ArrowsClockwise | R; spins 360° 800ms linear only while syncing | Momentary; reduced-motion: no spin, opacity pulse |
| Update | ArrowCircleDown / DownloadSimple | R + dot badge | Badge signals availability; glyph stays neutral |
| Eye / Eye-off | Eye / EyeSlash | R, toggle swaps glyph | Password/PIN fields, "show blocked sites" toggle. Slash variant, §4.4 |
| Info | Info | R; F in toasts | Enclosed-i; help affordance only |
| Warning | Warning | F amber in banners, R in lists | Triangle + ! ; never outline-only in a banner |
| Help | Question | R | Parent dashboard help; child UI uses labelled "Ask a grown-up" button instead |

### 7.4 Parent dashboard actions & safety

| Glyph | Phosphor source | Default → Active | Size contexts | Notes |
|---|---|---|---|---|
| Shield check | ShieldCheck | D (feature) / R list → F allowed-state | 20–32 | Hero safety glyph; check inside shield, §6.3 |
| Shield slash / Block | ShieldSlash / Prohibit | R; F + red only for confirmed blocked state | 20–24 | Block action button: Prohibit R neutral → confirm dialog red |
| Allowlist | ListChecks | R → F | 20 nav | List + checks; pairs with Shield in nav (shield = overview, list = rules) |
| Clock | Clock | R → F; D feature | 20–32 | Hands 10:10 at ≥24px; at 16px hands merge — use Timer or simplify to 3:00 |
| Timer | Timer | R → F running | 20–24 | Screen-time remaining; warning colour <10 min (§5.2) |
| Calendar | CalendarBlank | R → F; D feature | 20–32 | Blank + date number text overlay in schedule headers (number is text, not path) |
| Chart bar | ChartBar | R → F; D feature | 20–32 | Usage; bars hierarchical opacities 0.35/0.65/1.0 in D, solid in F |
| Chart line | ChartLineUp | R | 20–24 | Trends over time; never beside ChartBar in same nav |
| History | ClockCounterClockwise | R | 20 | Activity history; distinct from Sync (ArrowsClockwise) — audit confusion in testing |
| Trash | Trash | R neutral → red on hover/focus only | 18–20 | Lid + can; momentary verb, never Fill |
| Edit | PencilSimple | R | 16–20 | Diagonal pencil; nudge toward tip |
| Copy | Copy | R → Check flash on success | 16–18 | Two overlapping squares; success swaps to Check green 1.2s |
| Link | Link | R | 16–18 | Allowed-site URL rows |
| Globe | Globe | R → F | 20 | Website allowlist rows; meridian ellipse hierarchical |
| App / Window | AppWindow / SquaresFour | R → F | 20 | Installed-apps list; individual apps use their §6 tile at 40px, not this glyph |
| Settings | GearSix | R → F | 16 bar, 20 nav | Six teeth at UI sizes (eight teeth muddy <24px); tile gear (§6.3) is 8-tooth at 56px — same family, optical variants, acceptable and intended |
| Sliders / Controls | SlidersHorizontal | R → F | 20 | Parental controls fine-tuning; distinct from Gear (system settings) |
| Key / PIN | Key | R → F | 20 | Parent PIN, recovery |
| Fingerprint | Fingerprint | R | 24–32 | Parent unlock affordance if offered |
| Send request | PaperPlaneTilt | §7.2 | 18–20 | Child "ask parent" flow |
| Approve | CheckCircle | F green | 20–24 | Approval actions; pair with XCircle, same size |
| Deny | XCircle | F red (in approval context only) | 20–24 | Elsewhere X is neutral (§7.1) |
| Add person/device | UserPlus / PlusCircle | R | 20–24 | Onboarding |
| Sign out | SignOut | R | 20 | Arrow exiting door; parent menu only |
| Bedtime | MoonStars | R → F active | 20–32 D feature | Distinct from bar Moon (DND); stars solid dots |
| School / Focus | GraduationCap / Target | R → F | 20–24 | Focus/school mode; pick one metaphor product-wide |
| Location / Safe zone | MapPinArea | R → F | 20–24 | Only if feature exists; do not ship speculative glyphs |

### 7.5 Coding / learning (child desktop)

| Glyph | Source | Default | Notes |
|---|---|---|---|
| Code brackets | Code | R → F | `</>` list twin of Code tile |
| Terminal | TerminalWindow | R → F | Window + prompt; bare Terminal glyph only inside window chrome |
| Python | Custom interlock (§6.3) simplified | F two-colour at ≥24px; below 24px use Code glyph + "Python" label | Two-colour detail dies small — label carries meaning |
| Arduino | Custom infinity (§6.3) | Stroke version R at 20–24px | +/− cutouts only ≥32px/tile |
| Linux | Custom penguin (§6.3) | F silhouette ≥24px; below, label only | Silhouette test §6.3 |
| Book / Learn | BookOpen | R → F | Learning apps category |
| Puzzle / Logic | PuzzlePiece | R → F | Games/logic category |
| Flask / Science | Flask | R → F | Science category; liquid level hierarchical |
| Calculator | Calculator | R → F | Maths category |
| Globe / Languages | Translate / Globe | R → F | Language learning |

Category glyphs (book/puzzle/flask) are launcher **section headers** at 20px
Regular secondary colour — never tiles, never duotone. Categories organise;
apps get tiles. That hierarchy must stay legible.

---

## 8. Implementation spec (inline SVG)

### 8.1 Sprite pattern

```html
<!-- once, hidden, top of body: one <symbol> per glyph+weight actually used -->
<svg width="0" height="0" style="position:absolute" aria-hidden="true">
  <symbol id="ic-house-r" viewBox="0 0 256 256"><path d="…"/></symbol>
  <symbol id="ic-house-f" viewBox="0 0 256 256"><path d="…"/></symbol>
  <symbol id="ic-shield-d" viewBox="0 0 256 256">
    <path opacity="0.2" d="…secondary…"/><path d="…primary…"/>
  </symbol>
</svg>

<!-- usage: colour + size from CSS, glyph inherits currentColor -->
<svg class="ic ic-list" aria-hidden="true"><use href="#ic-house-r"/></svg>
```

```css
.ic{width:20px;height:20px;fill:currentColor;flex:none;display:block}
.ic-bar{width:16px;height:16px} .ic-sm{width:18px;height:18px}
.ic-list{width:20px;height:20px} .ic-md{width:24px;height:24px}
.ic-lg{width:32px;height:32px} .ic-xl{width:48px;height:48px}
.ic-play{transform:translateX(5%)} /* optical nudge, §3.4 */
[data-theme="dark"] .ic-duotone path[opacity="0.2"]{opacity:.28}
```

Rules:
- Paths carry **no** `fill`/`stroke` presentation attributes except duotone
  secondary `opacity="0.2"`; colour flows from CSS `color` → `currentColor`.
- `aria-hidden="true"` on every decorative glyph; meaning lives in adjacent
  label or button `aria-label`. Icon-only buttons: `aria-label` + tooltip.
- Ship only used symbols. Full Phosphor set inlined = bloat + temptation to
  improvise metaphors. Target sprite ≤60KB uncompressed for v2.
- No `<img src="*.svg">` icons (no currentColor, extra requests, blurry
  scaling), no icon font, no emoji fallback, no Unicode symbols (★ ▶ ⚙) as
  icons — they render in platform fonts at platform weights and instantly
  break the one-hand rule.
- State swap = swap `<use href>` (or toggle two stacked SVGs with opacity
  150ms crossfade). Same box size both states → zero layout shift [S13].

### 8.2 Motion (icons)

- State Fill swap: 150ms opacity crossfade, no scale bounce on nav glyphs.
- Dock tile hover: translateY(-2px) + shadow deepen, 160ms ease-out;
  magnification if implemented ≤1.15× with neighbour falloff, disabled with
  `prefers-reduced-motion`.
- Sync spin, bell wiggle on new notification (once, 400ms), heart pop on
  favourite (scale 1→1.2→1, 250ms) — the only three icon animations allowed.
  No looping icon animation anywhere. A child desktop that constantly moves
  is a slot machine, not a tool.

### 8.3 What "premium" checks look like in code review

Reject the PR/prototype change if any of these appear:
`font-family: "Nerd Font"`, emoji in UI chrome, `stroke-width` overrides on
Phosphor paths, per-icon `width:19px`, Lucide/Tabler/FA path data, gradient
on a UI glyph (tiles only), drop-shadow on a UI glyph (tiles/bar-text only),
duotone below 20px, Fill on a momentary verb, semantic colour as decoration.

---

## 9. QA checklist (screenshot audit, every delivery)

1. **Contact sheet:** all §7 glyphs at 16 Bold / 20 Regular / 24 Regular /
   20 Fill on light + dark. Squint test: equal visual weight per row?
   Any glyph shouting (too dense) or whispering (too sparse)?
2. **Dock sheet:** all Tier A tiles at 56px on light wallpaper, dark
   wallpaper, photo wallpaper. Neighbour hue clashes? Pale tiles (Photos,
   Clock) separating? Glyph silhouettes readable at arm's length / 40px?
3. **Grayscale test:** screenshot → desaturate. Dock still navigable by
   silhouette + label? Dashboard status still readable without colour?
4. **State test:** every nav/tab/toggle in resting + active. Fill swap
   visible without colour? Bounding boxes identical (no jump)?
5. **Bar test:** 16px Bold glyphs on glass over busy wallpaper. Wifi arcs,
   battery level, volume arcs legible? Numbers tabular, bar not dancing?
6. **Duotone test:** feature tiles on real card surfaces light + dark.
   Secondary layer visible but quiet? Any muddy mid-tone failures [S12]?
7. **Nudge test:** play in circle button, chevrons in rows, search in field,
   send in composer — optically centred, not mathematically?
8. **Ban scan:** grep for emoji, Nerd Font, icon-font classes, non-token
   icon sizes, duplicate gradient IDs.
9. **Contrast:** meaningful glyphs ≥3:1 on their surfaces, both themes [S11].

---

## 10. Sources

- [S1] Apple HIG — SF Symbols (rendering modes, weights, scales):
  https://developer.apple.com/design/human-interface-guidelines/sf-symbols#Animations
- [S2] SF Symbols guide for developers (outline vs filled usage, variable colour):
  https://apps.cihat.dev/dev/sf-symbols-guide-for-developers/
- [S3] Material Design 3 — Icons / applying icons (styles, axes):
  https://m3.material.io/styles/icons/applying-icons
- [S4] Material Symbols axes & icon-font trade-offs:
  https://iconoop.com/material-icons.html
- [S5] Material Icons vs Material Symbols (FILL/wght/GRAD/opsz ranges):
  https://iconstash.io/articles/material-icons-guide/
- [S6] Optical alignment (keylines, play shift, overshoot):
  https://sapphirekit.com/blog/what-is-optical-alignment/
- [S7] Icons that look the same size (keyline areas, centroid maths):
  https://preetsuthar.me/writing/icons-that-look-the-same-size
- [S8] Icon sets compared: Lucide vs Phosphor vs Tabler vs Heroicons (counts, grids, strokes):
  https://dbggr.dev/articles/open-source-icon-sets-compared/
- [S9] Icon size and stroke width interaction (rendered-stroke maths, native grids):
  https://iconyapp.com/blog/svg-stroke-width
- [S10] Phosphor complete guide (six weights, duotone 20%):
  https://iconstash.io/articles/phosphor-icons-complete-guide/
- [S11] UAE Design System — Iconography (Phosphor weight-matching, fill/duotone rules, 3:1):
  https://designsystem.gov.ae/guidelines/iconography
- [S12] Phosphor six weights, duotone traps:
  https://quikoraicons.online/guides/phosphor-icons/
- [S13] Microsoft Learn — Iconography in Windows (Segoe Fluent, monoline, modifiers):
  https://learn.microsoft.com/en-us/windows/apps/design/iconography
- [S14] Fluent UI Icons guide (optical sizes, Regular/Filled state law):
  https://iconstash.io/articles/fluent-ui-icons-complete-guide/
- [S15] iOS app icon reference (1024 canvas, squircle 22.37%, golden grid):
  https://github.com/app-builders-club/design-builder/blob/HEAD/skills/design/references/ios/icons.md
- [S16] macOS app icon guide (824 tile, 185 radius, lighting, inner highlight):
  https://www.appicon.site/blog/macos-app-icon-guide
- [S17] Liquid Glass icon layer recipe (135° gradient, specular, shadow, centroid shift):
  https://github.com/evgeniyvorobey/mobile-icon-system/blob/HEAD/references/style-packs/liquid-glass.md
- [S18] Apple HIG design tokens (system colours, label opacities):
  https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md
- [S19] Android adaptive icons (108dp layers, safe zone, masks, themed icons):
  https://www.appicon.site/blog/android-adaptive-icons
- [S20] Material 3 app icons guidance (mask shapes, monochrome layer):
  https://github.com/ichintansoni/skills-master/blob/HEAD/skills/android/design/technologies/m3-app-icons/SKILL.md
- [S21] Nerd Fonts critique (patched sets, PUA, stale glyphs):
  https://nomisiv.com/blog/nerd-fonts-suck
- [S22] Nerd Font frame-shape/scaling inconsistency in bars:
  https://forum.endeavouros.com/t/bspwm-edition/8511?page=21
- [S23] Nerd Font variants (mono/propo width trade-offs):
  https://linuxvox.com/blog/install-nerd-fonts-ubuntu/
