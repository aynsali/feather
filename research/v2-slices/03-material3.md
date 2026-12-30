# 03 — Google Material 3 + Material 3 Expressive + Pixel / Android 16
### Feather v2 design research slice: Material You theme (child desktop) + Parent Dashboard

> **Verdict up front:** Material You is the *only* one of Feather's themes that is a **generative system**, not a palette. Steal the generator (seed → HCT tonal palettes → roles), the surface-container ladder, the state-layer opacities, the spring physics, and Family Link / Digital Wellbeing's *information architecture*. Do **not** steal Pixel's phone proportions wholesale, the default purple, or expressive decoration on every surface — that is exactly how v1 read as slop: generic Material-looking cards with no hierarchy, no seed logic, no motion physics, and icons/text at arbitrary weights.
>
> **Units:** `dp = px` in the web prototype (1:1). `sp = px` for type. All values below are builder tokens, not vibes.
>
> **Sources:** every section ends with source URLs. Official spec is `m3.material.io`; where the official page is JS/token-table-only and unreadable to fetch, values are cross-checked against Compose token transcriptions cited inline. Flagged **[verify]** = conflicting secondary sources.

---

## 0. What changed: M3 (2021) → M3 Expressive (2025) → Android 16 QPR1

- Material 3 Expressive was announced **13 May 2025** ahead of I/O and reached most users in **early September 2025 with Android 16 QPR1** on Pixel. It is an **expansion of M3, not Material 4** — existing M3 themes/tokens/components still work; Expressive adds a louder register: more motion, shape, colour, heavier type, new components.
  Source: https://design.ainurhq.com/journal/material-3-expressive
- Compose `material3 1.4.0` (stable 24 Sept 2025) ships `MaterialExpressiveTheme` / `MotionScheme`; `MaterialShapes` shape-morphing remained experimental into 1.5.0 pre-releases.
  Sources: https://github.com/agshinrajabov/no-slop-design/blob/HEAD/references/mobile-android.md · https://mcpfield.com/en/skills/compose-graphics
- Pixel/Android 16 QPR1 visible changes: Quick Settings tiles resize **2×1 → 1×1** (max 16 tiles 4×4 vs 8), tiles **morph pill → rounded-rectangle when on**, background **blur** over wallpaper in shade/drawer/Recents, **smaller At a Glance** freeing an extra home-screen row, app drawer becomes a **sheet** (not fullscreen), search bar = pill-in-pill + separate circular AI button, Settings icons **colourful on circular backgrounds**, switches gain **check / × icons**, brightness/volume use the new expressive slider, lock-screen date/weather moves under/right of large clock.
  Sources: https://9to5google.com/2025/09/03/android-16-qpr1-pixel/ · https://www.geeky-gadgets.com/android-16s-new-look-a-deep-dive-into-material-3-expressive/

**Feather translation:** child desktop = Expressive register (springs, morphing shapes, seed colour from wallpaper, big type). Parent Dashboard = **Standard register** (same tokens, calmer motion scheme, denser lists) — Google itself ships two motion schemes for exactly this split (§7).

---

## 1. Colour — the generative core (steal this first)

### 1.1 Pipeline: seed → HCT → 5+1 tonal palettes → roles

1. **Seed/source colour** (brand colour, or wallpaper-extracted on Android 12+ dynamic colour) → converted to **HCT** (Hue, Chroma, Tone): CAM16 hue+chroma with CIELAB L* as tone. Tone 0 = black, 100 = white; tone is perceptual lightness, so **tone difference ≈ contrast guarantee** (Δ40 ≈ ≥3:1).
2. Five key palettes derived (+ fixed Error): **Primary, Secondary, Tertiary, Neutral, Neutral Variant**.
3. Each palette = **13 tone stops: `0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 95, 99, 100`** (newer surface roles also use 4, 6, 12, 17, 22, 24, 87, 92, 94, 96, 98).
4. **Roles** pick palette+tone, differently for light vs dark. Never apply a raw hex in components; apply a role.

Sources: https://github.com/danieldevfull/material-design-3-skill/blob/HEAD/material-design-3/references/color.md · https://agenticskills.vector-ai-lab.com/skills/material-design-3-compliance-reviewer/m3-color-system/ · https://deeplinktester.com/theme

### 1.2 Tonal Spot (default / Android Material You) palette derivation

| Palette | Hue | Chroma | Job |
|---|---|---|---|
| Primary | seed hue `h` | **36** (legacy Scheme: ≥48) **[verify — see note]** | FAB, filled buttons, active states |
| Secondary | `h` | **16** | filter chips, tonal buttons, nav indicator container |
| Tertiary | `h + 60°` | **24** | contrasting accent, balance, badges |
| Neutral | `h` | **6** (legacy 4) | surfaces, backgrounds, text — grey with seed tint |
| Neutral Variant | `h` | **8** | outlines, dividers, surface-variant |
| Error | 25° | 84 | errors (fixed, seed-independent) |

Note on chroma conflict: legacy `Scheme` class (2021) used Primary chroma ≥48 / Neutral 4; current `DynamicScheme` TonalSpot uses 36 / 6. For Feather, use **TonalSpot values (36/16/24/6/8)** — they are what Android actually renders today; the 48 value over-saturates large desktop surfaces.
Sources: https://phoenix-paper.hexdocs.pm/PhoenixPaper.Theme.html · https://deeplinktester.com/theme · https://www.xconvert.com/material-color-tool

### 1.3 Scheme variants (the seed is not one look — offer these as Feather presets)

| Variant | Palette recipe (hue, chroma) | Feel / Feather use |
|---|---|---|
| **TonalSpot** (default) | P(h,36) S(h,16) T(h+60,24) N(h,6) NV(h,8) | Balanced. **Default child theme.** |
| **Neutral** | P(h,12) S(h,8) T(h,16) N(h,2) NV(h,2) | Near-achromatic, calm. **Parent Dashboard / focus mode.** |
| **Vibrant** | P(h,200→gamut max) S(h,24) T(h+60,32) N(h,10) NV(h,12) | Saturated. Older-child / celebration preset. |
| **Expressive** | P(h+240,40) S(h+15,24) T(h+90,32) N(h+15,8) NV(h+15,12) | Intentionally detached from seed, playful. Use sparingly — hue detachment confuses "my colour" identity. |
| **Fidelity / Content** | P keeps seed chroma; S(h, max(c−32, c/2)); T(h+60, max(c/2,24)); N(h, c/8) | Photo/wallpaper fidelity. **Use when seed comes from child's wallpaper art.** |
| **FruitSalad / Rainbow** | wide hue spread across P/S/T | Playful multi-hue. Risk: rainbow = slop if surfaces also coloured. |
| **Monochrome** | all chroma 0 | Accessibility / e-ink-like calm preset. |

Sources: https://phoenix-paper.hexdocs.pm/PhoenixPaper.Theme.html · https://github.com/lysandre001/skills-registry/blob/HEAD/shelbeely--shelbeely-agent-skills--material-theme-builder/SKILL.md

### 1.4 Role → tone map (memorise; this is the heart)

| Role | Light | Dark | Feather use |
|---|---|---|---|
| `primary` / `on-primary` | P40 / P100 | P80 / P20 | filled button, active switch track, FAB icon |
| `primary-container` / `on-primary-container` | P90 / P10 | P30 / P90 | FAB container, tonal button, selected chip (alt) |
| `secondary` / `on-secondary` | S40 / S100 | S80 / S20 | less-prominent actions |
| `secondary-container` / `on-secondary-container` | S90 / S10 | S30 / S90 | **nav indicator pill, selected chip/list row** |
| `tertiary` / `on-tertiary` | T40 / T100 | T80 / T20 | accent, chart series 3, badge |
| `tertiary-container` / `on-tertiary-container` | T90 / T10 | T30 / T90 | accent cards, "new/earned" moments |
| `error` / `on-error` | E40 / E100 | E80 / E20 | destructive, over-limit |
| `error-container` / `on-error-container` | E90 / E10 | E30 / E90 | blocked-app / limit-reached banner |
| `surface` | **N98** | **N6** | desktop/page background |
| `surface-dim` / `surface-bright` | N87 / N98 | N6 / N24 | dimmest/brightest surface bounds |
| `surface-container-lowest` | N100 | N4 | inset wells, code/canvas, input on card |
| `surface-container-low` | N96 | N10 | **cards on surface, nav drawer** |
| `surface-container` | N94 | N12 | **nav bar/rail, menus, toolbar, list groups** |
| `surface-container-high` | N92 | N17 | **dialogs**, elevated sheets |
| `surface-container-highest` | N90 | N22 | filled text fields, switch-off track, slider inactive (alt) |
| `on-surface` | N10 | N90 | primary text/icons |
| `on-surface-variant` | NV30 | NV80 | secondary text/icons |
| `surface-variant` | NV90 | NV30 | legacy differentiated surface (prefer container ladder) |
| `outline` | NV50 | NV60 | important boundaries (text-field outline) |
| `outline-variant` | NV80 | NV30 | dividers, card hairlines, decorative borders |
| `inverse-surface` / `inverse-on-surface` / `inverse-primary` | N20 / N95 / P80 | N90 / N20 / P40 | snackbar, slider value label, tooltip |
| `scrim` / `shadow` | N0 / N0 | N0 / N0 | scrim at **32% opacity** |

**Golden rules:**
- Always pair `X` with `on-X`. Contrast is guaranteed by construction; breaking pairs breaks it.
- Containers **swap** in dark (light container+dark text → dark container+light text). Never invert a hex.
- Disabled: content `on-surface @ 38%`, container `on-surface @ 12%`.
- Baseline example seed `#6750A4` → light primary `#6750A4`, primary-container `#EADDFF`, surface `#FFFBFE`-family. **Do not ship this purple** — it instantly reads "default Material template = slop". Feather needs its own seed (see §11).

Sources: https://github.com/danieldevfull/material-design-3-skill/blob/HEAD/material-design-3/references/color.md · https://agenticskills.vector-ai-lab.com/skills/material-design-3-compliance-reviewer/m3-color-system/

### 1.5 Dynamic colour (Material You proper)

- Android 12+: seed extracted from **wallpaper**, all roles regenerate at runtime; user picks among extracted seeds + theme styles (the variants in §1.3) in Wallpaper & Style.
- **Feather steal:** child's wallpaper choice *is* the theme picker. Parent sets allowed wallpapers/seeds; child picks; whole desktop (dock, widgets, window chrome, dashboard child-card accent) regenerates from that one seed. Show seed swatches as **tone-40 primary + tone-90 container pairs**, not raw colour dots — that preview is what makes it feel premium vs a colour-picker toy.
- Contrast levels: standard / medium / high schemes exist; Android 14+ exposes user contrast. Feather: expose **one** parent-controlled contrast toggle (standard/high), not a slider.

### 1.6 Colour usage discipline (where slop happens)

- **60/30/10 by role, not by eye:** ~surface family dominates; `secondary-container`/`primary-container` for selection & tonal fills; saturated `primary` only for the *one* key action/active state per region. Tertiary is an accent, never a second primary.
- Charts (Parent Dashboard): series colours = `primary`, `tertiary`, `secondary` **containers for fills + tone-40/80 for lines**, error only for over-limit. Never rainbow-categorical palettes — Family Link/Digital Wellbeing keep app identity via app icon, chart stays tonal (§10).

---

## 2. Shape — corner scale + expressive shape library + morphing

### 2.1 Corner scale (10 steps, Expressive-extended)

| Token | Radius | Typical use |
|---|---|---|
| `none` | 0 | full-bleed desktop panels, window edge |
| `extra-small` | **4** | text field (filled, top), menu items, segmented list inner rows, snackbar alt |
| `small` | **8** | chips, snackbar, tooltip alt |
| `medium` | **12** | cards (baseline), search bar (baseline) |
| `large` | **16** | **cards (Expressive default)**, FAB 56, nav drawer end corners, list group outer |
| `large-increased` | **20** | FAB medium 80, large list groups |
| `extra-large` | **28** | dialogs, bottom sheets (top), large FAB 96, XL button square |
| `extra-large-increased` | **32** | hero containers, sheet on large screens |
| `extra-extra-large` | **48** | XL buttons, hero/celebration containers |
| `full` | pill/circle | buttons (round), switch, nav indicator, badges, slider track ends |

Sources: https://github.com/halidsaglam/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/material-3.md · https://github.com/agshinrajabov/no-slop-design/blob/HEAD/references/mobile-android.md

**Radius-encodes-level rule for Feather:** inner control radius < containing card radius, always. Chip 8 inside card 16 inside sheet 28. Equal radii nested = slop tell.

### 2.2 The 35 MaterialShapes

`Circle, Square, Slanted, Arch, Fan, Arrow, SemiCircle, Oval, Pill, Triangle, Diamond, ClamShell, Pentagon, Gem, Sunny, VerySunny, Cookie4Sided, Cookie6Sided, Cookie7Sided, Cookie9Sided, Cookie12Sided, Ghostish, Clover4Leaf, Clover8Leaf, Burst, SoftBurst, Boom, SoftBoom, Flower, Puffy, PuffyDiamond, PixelCircle, PixelTriangle, Bun, Heart`

Each is a normalised `RoundedPolygon`; **any two can morph** smoothly. Used for: loading indicator sequence, avatar/image masks, icon containers, selected-state morphs, badge/achievement shapes.
Sources: https://docs.rs/gpui-material/0.4.1/gpui_material/enum.MaterialShape.html · https://expressive.sanikant.dev/reference/shapes/ · https://design.ainurhq.com/journal/material-3-expressive

**Feather steal (restrained):**
- Child avatar mask = `Cookie9Sided` or `Clover4Leaf` (identity shape, morphs to `Circle` on hover/focus).
- Achievement/streak badge = `Sunny`/`SoftBurst` in `tertiary-container`.
- App-icon containers in launcher grid: squircle (`Square` morph family) — **not** a different cookie per app (chaos).
- Loading = morphing shape (§6.10), never a generic spinner.
- **Avoid:** decorative blobs behind every card, heart/flower shapes in Parent Dashboard (register mismatch), shape as wallpaper confetti.

### 2.3 Shape morphing as state (the premium detail)

- Buttons: round (`full`) → **squares off on press** (pressed corner one step smaller; e.g. S button square corner 12, pressed 8). Selected toggle = square shape in `secondary-container`.
- QS tiles (Pixel): pill (off) → rounded-rectangle (on), with jiggle. Feather dock/quick-settings toggles should copy this exactly: **shape encodes on/off**, colour alone is not enough for a child.
- List items (Expressive): rest inner corner 4 in a 16 group; hovered 12; **pressed/selected/focused 16** all-around.
- FAB menu: FAB morphs into close button; items are 56-high full pills, 4 apart.
Sources: https://github.com/2002bishwajeet/yantra/blob/HEAD/docs/research/14-material-3-expressive-on-the-web.md · https://9to5google.com/2025/09/03/android-16-qpr1-pixel/ · https://src.goframework.io/desktop-ui-themes-material/raw/dev/engine_material_expressive.go

---

## 3. Typography — Google Sans Flex / Roboto Flex + type scale

### 3.1 Typefaces

- **Google Sans Flex** (OFL since Nov 2025): 6 axes — `wght 1–1000`, `wdth 25–151`, `opsz 6–144`, `slnt −10–0`, `GRAD 0–100`, `ROND 0–100` (roundedness). The Expressive-era face: roundness + width are the personality dials.
- **Roboto Flex**: 13 axes — `opsz 8–144`, `wdth 25–151`, `wght 100–1000`, `slnt −10–0` + parametric (`GRAD, XOPQ, XTRA, YOPQ, YTAS, YTDE, YTFI, YTLC, YTUC`). Latin/Greek/Cyrillic only.
- Baseline M3 typeface token: Roboto. Feather (web prototype): **Google Sans Flex for display/headline/label, Roboto Flex or Google Sans Flex for body** — one variable file, not per-weight files. Fallback stack must include a Bengali-capable face (Noto Sans Bengali) given user context; Flex families don't cover it.

Sources: https://9to5google.com/2025/12/19/google-sans-flex-font/ · https://fontfyi.com/blog/best-variable-fonts/ · https://www.designyourway.net/blog/best-fonts-for-android/

**Axis recipes (builder tokens):**
```css
/* Child desktop hero / clock / greeting */
font-variation-settings: 'wght' 650, 'wdth' 112, 'ROND' 60, 'opsz' 48;
/* Emphasized display (Google specimen pairing: 850/130 vs 500/100) */
font-variation-settings: 'wght' 800, 'wdth' 122, 'ROND' 40;
/* Body / dashboard (calm, no roundness theatre) */
font-variation-settings: 'wght' 400, 'wdth' 100, 'ROND' 0, 'opsz' 14;
/* Dark mode optical compensation, no reflow */
font-variation-settings: 'GRAD' -25; /* icons; text: slight negative grade */
```
Keep `wdth` near 100 for body — wide/narrow small text hurts legibility. Emphasis = **heavier + wider + rounder**, not just bold.
Source: https://expressive.sanikant.dev/reference/expressive-design/

### 3.2 Type scale — 15 baseline + 15 emphasized (exact)

| Style | Size/Line | Weight | Tracking | Emphasized weight | Emph. tracking | Feather use |
|---|---|---|---|---|---|---|
| Display Large | 57/64 | 400 | −0.25 | 500 | 0 | lock/clock numerals, hero greeting |
| Display Medium | 45/52 | 400 | 0 | 500 | 0 | screen-time total (dashboard hero number) |
| Display Small | 36/44 | 400 | 0 | 500 | 0 | widget big number |
| Headline Large | 32/40 | 400 | 0 | 500 | 0 | page title (dashboard) |
| Headline Medium | 28/36 | 400 | 0 | 500 | 0 | section title, large app-bar |
| Headline Small | 24/32 | 400 | 0 | 500 | 0 | dialog headline, card hero title |
| Title Large | 22/28 | 400 | 0 | 500 | 0 | top app bar title, window title |
| Title Medium | 16/24 | 500 | 0.15 | **700** | 0 | card/list-section titles |
| Title Small | 14/20 | 500 | 0.1 | **700** | 0 | dense headers, list item title (dense) |
| Body Large | 16/24 | 400 | 0.5 | 500 | 0.15* | reading text, settings descriptions |
| Body Medium | 14/20 | 400 | 0.25 | 500 | 0 | default UI body, list supporting text |
| Body Small | 12/16 | 400 | 0.4 | 500 | 0 | captions, metadata, timestamps |
| Label Large | 14/20 | 500 | 0.1 | **700** | 0 | buttons, tabs |
| Label Medium | 12/16 | 500 | 0.5 | **700** | 0.1 | chips, nav labels |
| Label Small | 11/16 | 500 | 0.5 | **700** | 0.1 | badges, overlines, axis labels |

\* Emphasized tracking differs slightly by source (Compose tokens vs web tokens); sizes/line-heights are **identical** baseline↔emphasized so swapping never reflows. Display XL 88/96 exists in some Expressive token sets — use only for lock-screen clock.
Sources: https://github.com/pipster439/md3e-frontend/blob/HEAD/references/typography.md · https://material-web.io/theme/typography/ · https://github.com/hamen/material-3-skill/blob/HEAD/skills/material-3/references/typography-and-shape.md

**Rules:** emphasis from size first (display/headline are regular weight baseline); never invent sizes (13/15/17px = slop); line length 40–60ch for reading; text scales to 200% (containers grow, controls stack). Numerals in dashboard: tabular figures (`font-variant-numeric: tabular-nums`) — usage numbers must not jitter.

---

## 4. Elevation, tonal elevation, state layers, focus

### 4.1 Elevation levels 0–5 (tone first, shadow last)

| Level | dp | Legacy tonal tint | Resting components |
|---|---|---|---|
| 0 | 0 | 0% | filled/tonal/outlined buttons, filled & outlined cards, chips, lists, nav rail, segmented, tabs, slider |
| 1 | 1 | 5% primary | elevated card/button/chip, banner, modal bottom sheet, modal drawer |
| 2 | 3 | 8% | scrolled app bar, menu, navigation bar, rich tooltip, toolbar |
| 3 | 6 | 11% | **FAB, modal dialog, search, date/time picker** |
| 4 | 8 | 12% | hover/focus lift only |
| 5 | 12 | 14% | not a resting level |

- Current guidance: **surface-container roles replace surface-tint** (tint deprecated); elevation tokens carry no shadow/colour of their own — platform decides. Separation = tonal difference by default; shadow only for true overlap (FAB/dialog/sheet/menu) or busy backgrounds; scrim for modals.
- Hover raises floating elements **one level** (FAB 3→4, elevated card 1→2).
- Web shadow approximations: L2 `0 1px 2px rgba(0,0,0,.30), 0 1px 3px 1px rgba(0,0,0,.15)`; L3 `0 4px 8px 3px rgba(0,0,0,.15), 0 1px 3px rgba(0,0,0,.30)`. Keep shadows **neutral black**, never coloured glow.

Sources: https://github.com/abhixv/google-m3-expressive-design-skill/blob/HEAD/skills/m3-expressive/references/foundations.md · https://skillmd.com/skills/intense-visions/design-material-design-3-2

**Feather desktop mapping:** desktop surface `surface` → dock/rail `surface-container` → window `surface-container-low` → card inside window `surface-container-lowest` (light) / `surface-container` (dark) → menu/dialog `surface-container-high`. If two adjacent layers share a role, add `outline-variant` hairline — never a shadow to fix a tone mistake.

### 4.2 State layers (exact opacities — non-negotiable)

| State | Opacity (content colour over container) |
|---|---|
| Hover | **8%** |
| Focus | **10%** (+ focus ring) |
| Pressed | **10%** (+ ripple) |
| Dragged | **16%** |
| Disabled container / content | **12% / 38%** (`on-surface`) |

One layer at a time, precedence `dragged > pressed > focused > hovered`; never stack. State layer 40dp inside a **48dp minimum target**. Keyboard focus ring: **3dp `secondary`, 2dp offset** outside control. Hover only on hover-capable pointers.
Sources: https://material-web.io/theme/state/ · https://agenticskills.vector-ai-lab.com/skills/material-design-3-compliance-reviewer/m3-type-shape-motion/

```css
--state-hover:.08; --state-focus:.10; --state-pressed:.10; --state-dragged:.16;
--disabled-container:.12; --disabled-content:.38;
/* implementation: ::before overlay in currentColor/on-role, or color-mix() */
```

### 4.3 Layout numbers

Touch/click target ≥48×48 (desktop dense controls may *look* 40 but keep 48 hit area in child UI; parent dashboard mouse UI may use 40 visual / 40 hit with 8 spacing — flag deviation), ≥8 between targets, screen margins 16 compact / 24 medium+, 4dp base grid (8 component spacing; 12/16/24/32 steps), window classes compact <600 / medium 600–839 / expanded ≥840.
Source: https://github.com/agshinrajabov/no-slop-design/blob/HEAD/references/mobile-android.md


---

## 5. Icons — Material Symbols Rounded

- Three styles: **Outlined / Rounded / Sharp**. Feather Material You = **Rounded** (fully rounded terminals; pairs with heavier type, curved logos, circular elements). Parent Dashboard may use same Rounded at lower weight — same family, calmer register. Never mix styles in one surface.
- ~3,800 symbols, Apache 2.0. Self-host subset; do not hotlink Google Fonts in a child-laptop prototype that must work offline.

| Axis | Range | Default | Feather token |
|---|---|---|---|
| `FILL` | 0–1 | 0 | **0 unselected → 1 selected/active** (animate, don't swap icon) |
| `wght` | 100–700 | 400 | match adjacent text weight (label 500 → icon 500; display → 600) |
| `GRAD` | −50–200 | 0 | **−25 on dark** (light-on-dark blooms), +100 only for emphasis without size change |
| `opsz` | 20–48 | 24 | set = rendered px size, clamped 20–48 |
| `ROND` (Expressive, newer) | 0–100 | 50 | 100 for child hero icons if font supports it **[verify availability]** |

Sizes: **24** system/nav, **20** dense controls/list leading, **18** inside chips/buttons (S), 16 switch-thumb icon, 28 FAB-medium, 32/40 L/XL buttons.
Sources: https://m3.material.io/styles/icons/applying-icons · https://iconoop.com/material-icons.html · https://getillustrations.com/blog/how-to-use-material-symbols/

```css
.icon{font-family:'Material Symbols Rounded';font-variation-settings:'FILL' 0,'wght' 500,'GRAD' 0,'opsz' 24}
.nav-item[aria-selected=true] .icon{font-variation-settings:'FILL' 1,'wght' 600,'GRAD' 0,'opsz' 24}
[data-theme=dark] .icon{font-variation-settings:'FILL' 0,'wght' 500,'GRAD' -25,'opsz' 24}
```

**Settings-icon pattern (Pixel Android 16):** colourful icon glyph on a **circular tonal container** per category. Feather steal for Parent Dashboard settings + child settings: 40dp circle, `*-container` fill rotating primary/secondary/tertiary containers by category, glyph in matching `on-*-container`, FILL 1. This one pattern instantly reads "Pixel Settings premium" vs grey outline rows.
Source: https://9to5google.com/2025/09/03/android-16-qpr1-pixel/

---

## 6. Components — exact dimensions

> Heights are visual; hit target 48 unless noted. Colours are roles. Corner = token from §2.1.

### 6.1 Buttons (Expressive 5 sizes × round/square)

| Size | Height | H-padding | Text | Icon | Gap | Square corner | Pressed corner |
|---|---|---|---|---|---|---|---|
| XS | 32 | 12 | 13 | 18 | 6 | 12 | 8 |
| S (default) | **40** | 16 (24 no-icon legacy) | label-large 14/500 | 20 | 8 | 12 | 8 |
| M (primary CTA) | **56** | 24 | 16 | 24 | 8 | 16 | 12 |
| L | 96 | 48 | 24 | 32 | 12 | 28 | 16 |
| XL | 136 | 64 | 32 | 40 | 16 | 28 | 16 |

Styles by emphasis: **Filled** (`primary`/`on-primary`) > **Filled tonal** (`secondary-container`/`on-secondary-container`) > **Elevated** (`surface-container-low`, L1) > **Outlined** (1dp `outline-variant` Expressive / `outline` baseline, label `on-surface-variant`/`primary`) > **Text**. One filled per region. Round = `full`, morphs squarer on press; selected toggle = square + `secondary-container`.
**ButtonGroup:** standard (12 spacing) or connected (2 gap, full ends); pressed child grows ~15%, siblings compress — signature Expressive interaction, steal for dashboard range picker (Day/Week/Month) instead of segmented button.
**SplitButton:** leading action + trailing chevron segment, 2 gap, chevron rotates 180° + morphs when open.
Sources: https://seaglass-web.vercel.app/en/catalog · https://github.com/2002bishwajeet/yantra/blob/HEAD/docs/research/14-material-3-expressive-on-the-web.md · https://github.com/agshinrajabov/no-slop-design/blob/HEAD/references/mobile-android.md

Feather: child primary actions = **M 56 round filled**; dashboard actions = S 40; L/XL only for child home hero actions (e.g. "Start reading") — XL everywhere = toy, not premium.

### 6.2 Switch (exact, official spec)

| Element | Value |
|---|---|
| Track | **52×32**, corner `full`, outline 2 (`outline`, off only) |
| Handle | **16** off → **24** on (or with icon) → **28 pressed**, corner `full` |
| State layer / target | 40 / 48 |
| Thumb icon | 16 (check on / × off — Android 16 Pixel default) |
| Colours off | track `surface-container-highest`, handle `outline`, icon `surface-container-highest` |
| Colours on | track `primary`, handle `on-primary`, icon `on-primary-container` |
| Motion | handle fast-spatial spring; press snaps to 28 then springs across; track/handle colour change is instant (effects, no overshoot) |

Source: https://m3.material.io/components/switch/specs
Feather: **always show check/× icons** — shape+icon+colour triple encoding for child comprehension and colour-blind safety. Whole row toggles; label left, switch right, row min-height 56.

### 6.3 Slider (Expressive — the 2025 redesign)

Baseline M3: 4dp track, 20dp round thumb. **Expressive (use this):**
- Track **16dp thick** (XS; sizes XS–XL tracks **16/24/40/56/96**, handle heights 44/44/52/68/108), split around a **4dp vertical bar handle** with **6dp gaps** each side; inner corners 2, outer corners `full`; **4dp stop dot** at inactive end.
- Handle narrows to **2dp** while pressed/focused. Active track `primary`, inactive `secondary-container`, handle `primary`.
- Value indicator: **48×44, corner full, `inverse-surface`/`inverse-on-surface`**, shown while dragging/keyboard-adjusting.
- Wavy variant exists for progress (below); slider track itself stays straight.
Sources: https://src.goframework.io/desktop-ui-themes-material/raw/dev/engine_material_expressive.go · https://pub.dev/packages/material_3_expressive/versions/1.1.4/changelog

Feather: app-timer / daily-limit setting = **M slider (40 track) with icon inside track + value label "1h 30m"** — this is the single most "wow, premium" control to steal for Parent Dashboard. Brightness/volume in child quick settings = XS 16 track exactly as Pixel.

### 6.4 Segmented button (legacy) → connected ButtonGroup (Expressive successor)

Segmented: **40 high**, corner `full`, 1dp `outline`, selected `secondary-container` + check icon 18 + label-large, unselected label `on-surface`, dividers 1dp `outline`. Expressive deprecates it in favour of connected button group (§6.1). Feather: use connected group for Day/Week/Month and Allow/Ask/Block; keep segmented only if matching a Pixel screenshot literally.
Sources: https://camouflage-dev.srctool.com/guide/skins/material-skin · https://gitea.nonameweb.ch/noNameWEB/livewire-material/src/commit/b8c6d411db854f0e11ae06ead0c963824a2c1c35/docs/audits/m3-alignment/navigation.md

### 6.5 FAB + FAB menu + Floating toolbar

| Variant | Size | Icon | Corner | Container |
|---|---|---|---|---|
| Small (deprecated) | 40 | 24 | 12 | `primary-container` |
| FAB | **56** | 24 | 16 (`large`) | `primary-container` / `on-primary-container` |
| Medium (Expressive) | **80** | 28 | 20 (`large-increased`) | same |
| Large | 96 | 36 | 28 (`extra-large`) | same |
| Extended | 56 high, label-large, icon+label gap 8, padding 20/24 | 24 | 16 | same |

Elevation L3 resting → L4 hover/pressed. One FAB **or** one floating toolbar per screen, never both. Floating toolbar: **64 high, corner full, 16 from edges**, L3, padding 8, gap 4 (docked: padding 16, gaps prefer 32 shrink to 4, L0). FAB menu items 56 high pills, 4 apart.
Sources: https://github.com/2002bishwajeet/yantra/blob/HEAD/docs/research/14-material-3-expressive-on-the-web.md · https://pub.dev/packages/material_3_expressive/versions/1.1.4/changelog

Feather: child desktop has no FAB (dock owns primary actions — a FAB over a desktop is phone cosplay). Parent Dashboard: extended FAB "Add rule / Add app" bottom-right **or** floating toolbar for bulk actions when apps are multi-selected. Choose one.

### 6.6 Navigation bar / rail / drawer

| Component | Geometry | Indicator | Container |
|---|---|---|---|
| Nav bar tall | **80** high, 3–5 destinations, icon 24 + label-medium | **64×32** pill `secondary-container`, icon `on-secondary-container` FILL 1, label `on-surface` | `surface-container`, L2 |
| Nav bar short (Expressive) | **64** high | **56×32** pill | same |
| Nav rail collapsed | **80** wide (Expressive 96, narrow 80), item 64 (56 label-less) | **56×32** pill | `surface`/`surface-container-low` |
| Nav rail expanded | **220–360** wide, item 56 high | pill hugs icon+label or fills rail | same; modal rail = `surface-container` + L2 + `large` inner corner |
| Nav drawer | **360** wide, item 56, pill 336×56 inset 12, icon origin 28 | full pill `secondary-container` | modal `surface-container`, standard `surface`, end corners 16 |

Labels always shown (nav bar); active icon filled, inactive outline. Top app bar: small **64** / medium 112 / large 152, title-large → headline-medium → display-small flexible variants; scrolled = `surface-container` tone change (not shadow).
Sources: https://github.com/agshinrajabov/no-slop-design/blob/HEAD/references/mobile-android.md · https://pub.dev/packages/material_3_expressive/versions/1.1.4/changelog · https://agenticskills.vector-ai-lab.com/skills/material-design-3-compliance-reviewer/m3-components-and-layout/

Feather: child desktop dock = nav-rail logic rotated (indicator pill behind active app, FILL morph) or floating toolbar pill; Parent Dashboard = **expanded rail 280** (within 220–360) with section labels, collapsing to 80 icon rail — exactly M3 expanded-window guidance (≥840: rail or standard drawer).

### 6.7 Cards

| Type | Container | Border | Elevation | Corner |
|---|---|---|---|---|
| Filled | `surface-container-highest` (baseline) / `surface-container-low` on `surface` (Expressive practice) | none | L0 | 12 baseline → **16 Expressive** |
| Elevated | `surface-container-low` | none | L1 → L2 hover | 12/16 |
| Outlined | `surface` | 1 `outline-variant` | L0 | 12/16 |

Padding 16 (24 hero), media top corners = card corner, actions row label-large text buttons. **One card type per list**; mixing filled+elevated+outlined in one grid = slop. Dashboard stat cards: filled `surface-container-low`, no shadow, hairline only if on same-tone background.
Sources: https://github.com/halixm-dev/minum/blob/HEAD/.agents/skills/material-design/SKILL.md · https://github.com/abhixv/google-m3-expressive-design-skill/blob/HEAD/skills/m3-expressive/references/foundations.md

### 6.8 List items (Expressive segmented lists — steal for settings & app lists)

- Heights: **56 one-line / 72 two-line / 88 three-line**; padding 16×10–12, slot gap 12–16, leading icon 20–24 / avatar 40 / image 56 / video 100×56.
- **Segmented style:** rows in a group, **2dp gaps**, outer corners **16**, inner corners **4**; row container `surface-container-low` (group on `surface`) or `surface-container`; hover corner 12; **selected/pressed/focused corner 16 + `secondary-container`**.
- Standard style: no resting container, dividers `outline-variant` inset 16 (or full-bleed between groups only). Expressive prefers segmented groups **instead of divider lines everywhere**.
- Title: body-large/title-medium; supporting: body-medium `on-surface-variant`; trailing: switch / chevron / value label-medium.
Sources: https://pub.dev/packages/material_3_expressive/versions/1.1.4/changelog · https://src.goframework.io/desktop-ui-themes-material/raw/dev/engine_material_expressive.go

This segmented-list look (Settings Android 16: options separated into tonal groups) is the fastest premium upgrade for both Feather settings and the Parent app-rules list. Divider-every-row grey lists = v1 slop.

### 6.9 Chips, search bar, text fields

- **Chips:** **32 high**, corner 8 (`small`; Expressive toggle chips morph squarer when selected), padding 8/16, icon 18, label-large, target 48. Assist (outlined, icon `primary`), Filter (selected `secondary-container` + check, no outline), Input (avatar 24, close 18), Suggestion (outlined). Elevated chip L1 only over imagery.
- **Search bar:** **56 high**, corner **full** (Expressive/Pixel) vs 12 baseline **[use full]**, container `surface-container-high` (L3 in token table for search), leading icon 24, hint body-large `on-surface-variant`, trailing avatar/action. Pixel: pill-in-pill + separate circular button — steal for child launcher search + AI/ask button.
- **Text field:** 56 high; filled = `surface-container-highest`, top corners 4, bottom indicator 1 → 3 focused `primary`; outlined = corner 4, outline 1 `outline` → 3 focused. Label body-small floating, input body-large.
Sources: https://agenticskills.vector-ai-lab.com/skills/material-design-3-compliance-reviewer/m3-components-and-layout/ · https://9to5google.com/2025/09/03/android-16-qpr1-pixel/

### 6.10 Dialogs, bottom sheets, menus, snackbar, progress

| Component | Geometry | Container / elevation |
|---|---|---|
| Dialog (basic) | corner **28**, padding 24, icon 24 centred optional, headline-small, body-medium, actions right label-large, min-width 280, max 560 | `surface-container-high`, L3, scrim 32% |
| Bottom sheet (modal) | top corners **28**, drag handle **36×4** `outline-variant` (some specs 32×4 **[verify]**), padding 16–24 | `surface-container-low`, L1, scrim 32% |
| Side sheet | 256–400 wide, end corners 16 | modal `surface-container-low` L1 / docked `surface` L0 |
| Menu | corner 16 (Expressive; 4 baseline), item 48 high, padding 8, selected `tertiary-container` (Expressive) | `surface-container`, L2 |
| Snackbar | corner 8 (full in some Expressive), min-height 48, padding 16, action `inverse-primary` | `inverse-surface`, L3 |
| Linear progress | 4 track, gap + stop dot (2024+), wavy variant: 4 sine stroke, 3 amplitude, 40 wavelength (20 busy), flat <10% and >95% | active `primary`, track `surface-container-highest`/`secondary-container` |
| Circular progress | 48 (40 flat / 48 wavy), 4 stroke | same |
| **Loading indicator** | **38 active in 48×48**, morphs through shape sequence, `primary` or contained on `primary-container` circle; for waits **<5s** | replaces indeterminate circular |

Sources: https://github.com/halixm-dev/minum/blob/HEAD/.agents/skills/material-design/SKILL.md · https://src.goframework.io/desktop-ui-themes-material/raw/dev/engine_material_expressive.go · https://github.com/2002bishwajeet/yantra/blob/HEAD/docs/research/14-material-3-expressive-on-the-web.md

Feather: parent confirmations (block app, extend time) = dialog 28; child "time's up / ask parent" = bottom-sheet-style panel rising with slow-spatial spring, big M button — never a tiny alert box. Usage progress toward limit = **wavy linear** when active session running, flat when idle (motion = alive).

### 6.11 Quick Settings tiles (Pixel pattern → child control centre)

Tile off = pill, `surface-container-high`; tile on = rounded-rectangle (corner ~28 on large tile), `primary`/`primary-container`, icon FILL 1; sizes 2×1 (icon+label+state) and 1×1 (icon only); edit mode: tap-to-add grouped by category (Connectivity, Utilities, Display, Privacy, Accessibility…), undo. Background = **blurred wallpaper** with seed tint visible.
Source: https://9to5google.com/2025/09/03/android-16-qpr1-pixel/
Feather: child quick panel (Wi-Fi, brightness slider §6.3, focus/reading mode, volume) copies tile morph + blur; parent can lock tiles (locked tile = disabled 38% + lock icon, not hidden — child learns the boundary).


---

## 7. Motion — physics first, easing as fallback

### 7.1 Expressive spring tokens (exact — the core steal)

Two schemes × (spatial/effects × fast/default/slow). Springs = damping ratio + stiffness; no duration.

| Token | Standard (damping/stiffness) | **Expressive (damping/stiffness)** | Use |
|---|---|---|---|
| Fast spatial | 0.9 / 1400 | **0.6 / 800** | switches, buttons, chips, icon morphs |
| Default spatial | 0.9 / 700 | **0.8 / 380** | bottom sheet, card expand, nav indicator move |
| Slow spatial | 0.9 / 300 | **0.8 / 200** | full-screen / window open-close, page transition |
| Fast effects | 1.0 / 3800 | 1.0 / 3800 | colour/opacity micro-change |
| Default effects | 1.0 / 1600 | 1.0 / 1600 | fade, recolour |
| Slow effects | 1.0 / 800 | 1.0 / 800 | deliberate fade (scrim, theme change) |

**Law:** spatial (position/size/shape) may overshoot; **effects (colour/opacity/elevation) never bounce** (damping 1.0 in both schemes). Expressive spatial is softer+looser (lower stiffness, lower damping) = visible settle. Child desktop = Expressive scheme; Parent Dashboard = **Standard scheme** (calm, minimal overshoot) — same components, different personality, exactly Google's intended split.
Sources: https://design.ainurhq.com/journal/material-3-expressive · https://mcpfield.com/en/skills/compose-graphics · https://www.agskills.dev/AThevon/genjutsu/compose-graphics?file=references%2Fm3-expressive-deep.md

Web implementation note: CSS transitions can't spring; use WAAPI/`linear()` easing approximation or a tiny spring integrator (rAF) for spatial props (transform, border-radius, width). Precompute `linear()` stops from damping/stiffness if JS-free. Respect `prefers-reduced-motion`: swap Expressive→Standard→effects-only fades.

Choreography recipes:
- **Window/app open:** scale 0.92→1 + translateY 24→0 on slow-spatial; content fade default-effects delayed ~100ms after shape starts.
- **Nav indicator:** pill slides + stretches slightly (fast-spatial), icon FILL 0→1 fast-effects.
- **Button press:** corner morph + scale 0.97 fast-spatial; release overshoots back.
- **List selection:** corner 4→16 + container recolour (spatial fast + effects fast, simultaneous).
- **Recents/dock jiggle (Pixel):** neighbouring cards jiggle on swipe — steal subtly for dock icon hover (scale 1.08, neighbours 1.03, fast-spatial). No jiggle in dashboard.

### 7.2 Legacy easing + duration (fallback / CSS-only surfaces)

| Easing | cubic-bezier |
|---|---|
| standard / emphasized | `0.2, 0, 0, 1` |
| standard-accelerate (exit) | `0.3, 0, 1, 1` |
| standard-decelerate (enter) | `0, 0, 0, 1` |
| emphasized-accelerate (exit) | `0.3, 0, 0.8, 0.15` |
| emphasized-decelerate (enter) | `0.05, 0.7, 0.1, 1` |
| linear | `0, 0, 1, 1` |

Durations: short 50/100/150/200 · medium 250/300/350/400 · long 450/500/550/600 · extra-long 700/800/900/1000. Recipes: state layer 100+standard; switch/selection 200+emphasized; sheet/dialog enter 300–400 emphasized-decelerate, exit 200 emphasized-accelerate. Note: Google marks easing/duration "no longer maintained" in favour of springs — use only where springs impossible.
Sources: https://github.com/danieldevfull/material-design-3-skill/blob/HEAD/material-design-3/references/motion.md · https://www.expressivecss.com/css-transitions.html

### 7.3 Ripple

Pressed state layer (10%) expands from touch point, clipped to component shape (morphing shape clips ripple too). Desktop mouse: ripple optional but state layer mandatory; keyboard: no ripple, focus ring instead. Ripple colour = content role, never grey-black default.

---

## 8. Pixel Launcher / At a Glance / widgets (child desktop home)

- **At a Glance:** small, glanceable, top-anchored: date + weather + next event, title-medium/body-medium, no card chrome (text on wallpaper with subtle scrim/shadow), sizes S/M/L/XL in QPR1, extra home row freed by shrinking it. Feather: greeting + date + weather + "reading time today" line, **chromeless on wallpaper** — putting it in a white card is the slop version.
- **Widgets:** tonal containers (`surface-container` / `primary-container` variants), corner 28 (large widgets) / 16–20 (small), big numeral display-small/medium emphasized, one primary action max, resize = reflow not scale. Screen-time widget pattern: top-3 apps today.
- **App grid/drawer:** sheet (not fullscreen) with blur, search pill at top/bottom, icon 56–64 in squircle container + label-medium 2-line max, themed icons = monochrome glyph on `primary-container`-family tint (Material You themed icons). Feather: allow parent-approved apps only; blocked apps **absent** from grid (not greyed temptations), present only in parent view.
- **Dock:** floating pill toolbar (§6.5) or nav-bar logic; active indicator pill + FILL icon; search pill-in-pill + circular ask button (Pixel QPR1) maps perfectly to child "search / ask" affordance.
Sources: https://9to5google.com/2025/09/03/android-16-qpr1-pixel/ · https://www.geeky-gadgets.com/biggest-android-16-update/

Wallpaper treatment: seed-extracted tint + blur behind panels (shade/drawer/quick panel), wallpaper effects (weather/shape) optional. Feather: **blur is a theme feature, toggleable** — premium on capable hardware, off = tonal `surface-container` (never fake glass with white 10% + border, that's generic glassmorphism slop, not Material).

---

## 9. Digital Wellbeing + Family Link — Parent Dashboard IA (direct steal)

### 9.1 What Google actually shows (patterns, not pixels)

**Digital Wellbeing dashboard:**
- Hero: **today's total screen time** + usage chart; tabs/sections for **Screen time / Notifications / Unlocks (times opened)**.
- Per-app list sorted by usage, tap app → detail: daily time, hourly breakdown, **app timer** control on same screen.
- App timers: daily allowance picker (hours/minutes), **reset at midnight**, on expiry app closes + **icon dims/greys**; category timers (Games, Social…) as well as per-app.
- Screen-time goal: circular progress, used / remaining / over-goal.
- Focus mode (pause selected apps + suppress notifications, scheduled), Bedtime mode (night display/interruption changes), screen-time widget = top 3 apps.

**Family Link (parent remote view):**
- Select child → **Screen time** card (total across child's devices) → app activity detail.
- Daily limit (device locks except calls when exceeded), **bedtime schedule** (device stops at set time), app limits per app, approve/block apps, location, content filters.
- Counts time app is **open and visible**, not background.

Sources: https://pcnmobile.com/how-to-check-screen-time-on-android-devices/ · https://www.itechguides.com/how-to-use-or-disable-androids-digital-wellbeing-dashboard/ · https://www.tomsguide.com/how-to/how-to-manage-your-childs-screen-time-on-android

### 9.2 Feather Parent Dashboard — Material translation

| Screen | Material construction |
|---|---|
| **Overview** | Expanded rail 280 (§6.6). Hero card `surface-container-low` corner 16/28: display-medium emphasized total today + wavy/flat progress to daily limit + label "2h 10m left". Below: segmented list (§6.8) top apps (icon container 40, title-medium, body-medium time, trailing timer chip). |
| **Usage chart** | Day = hourly bars; Week = 7 bars, today `primary`, other days `secondary-container`, over-limit segment `error`; value on tap/hover (inverse tooltip). Connected button group Day/Week/Month. Axis label-small `on-surface-variant`, no gridline forest (one baseline `outline-variant`). |
| **App detail / rule** | Sheet or dialog 28: app icon in cookie/squircle container, headline-small name, usage today/week, **Expressive M slider for daily limit** (§6.3) with stop dot + value label, switch Allow/Ask/Block as connected group, schedule chips (school days/weekend). |
| **Limits & schedule** | Segmented settings list with colourful circular category icons (§5): Daily limit, Bedtime (time picker = 56×56 `surface-container-high` boxes, display-small digits, active ringed `primary`), Focus/homework mode, App timers. Switches with check/× (§6.2). |
| **Requests** | Child asks for more time/app → card with tertiary-container accent, M filled "Allow 15 min" + tonal "Deny"; snackbar undo. Never modal-block the parent. |
| **Child preview** | Live mini desktop in device frame using child's seed — parent sees exactly child's theme (dynamic colour proof). |

**Tone rules:** no surveillance-red dashboards; over-limit = `error-container` banner with calm copy ("Limit reached at 6:42 pm"), not alarms. Numbers tabular, totals emphasized type, everything else quiet. Empty states: shape-morph illustration (Cookie/Clover in container) + body-medium + one tonal button — not stock clip-art.

### 9.3 Child-facing limit UX (Wellbeing steal)

- Timer expiry: icon **dims/desaturates** in launcher + badge with remaining time before expiry (label-small on `tertiary-container`).
- "Time's up" panel: bottom sheet, shape illustration, headline-small, body-medium explanation, M filled "Ask for more time", text "OK". Bedtime: screen shifts warm/dim (Bedtime mode), countdown chip in At a Glance.
- Remaining-time always visible on request (quick panel tile), never a surprise lockout without warning at 10/5/1 min (snackbar, inverse surface).

---

## 10. Builder token sheet (copy-paste starter)

```css
:root{
  /* seed — REPLACE with Feather seed, do not ship #6750A4 */
  --seed:#0B6E4F; /* example only: deep green; generate roles via HCT, don't hand-pick below */
  /* roles are GENERATED (light): primary=P40 on-primary=P100 primary-container=P90
     on-primary-container=P10 secondary-container=S90 on-secondary-container=S10
     tertiary=T40 tertiary-container=T90 surface=N98 surface-container-lowest=N100
     surface-container-low=N96 surface-container=N94 surface-container-high=N92
     surface-container-highest=N90 on-surface=N10 on-surface-variant=NV30
     outline=NV50 outline-variant=NV80 inverse-surface=N20 scrim=N0@32% */
  /* shape */
  --corner-xs:4px;--corner-sm:8px;--corner-md:12px;--corner-lg:16px;
  --corner-lg-inc:20px;--corner-xl:28px;--corner-xl-inc:32px;--corner-xxl:48px;--corner-full:999px;
  /* state */
  --state-hover:.08;--state-focus:.10;--state-pressed:.10;--state-dragged:.16;
  --disabled-container:.12;--disabled-content:.38;
  /* motion fallback */
  --ease-standard:cubic-bezier(.2,0,0,1);
  --ease-emph-decel:cubic-bezier(.05,.7,.1,1);
  --ease-emph-accel:cubic-bezier(.3,0,.8,.15);
  --dur-short2:100ms;--dur-short4:200ms;--dur-medium2:300ms;--dur-medium4:400ms;
  /* springs (JS/WAAPI): expressive fast .6/800 default .8/380 slow .8/200;
     standard fast .9/1400 default .9/700 slow .9/300; effects 1/3800,1/1600,1/800 */
  /* type */
  --font-display:'Google Sans Flex','Noto Sans Bengali',sans-serif;
  --font-body:'Google Sans Flex','Roboto Flex','Noto Sans Bengali',sans-serif;
}
```
Generation: use Material Color Utilities / Material Theme Builder logic (HCT) at build time for each preset seed × variant × light/dark × contrast; emit CSS vars per theme. Hand-authoring 40 hexes per theme guarantees drift = slop.

---

## 11. What Feather should steal / avoid — decision list

### Steal (in priority order)
1. **Seed→roles generator + wallpaper dynamic colour** with TonalSpot default, Neutral for parent/focus, Fidelity for photo wallpapers. Theme picker = wallpaper/seed pairs (§1).
2. **Surface-container ladder** for all depth; tone + hairline, shadows only on true overlap (§4.1).
3. **State layers 8/10/10/16 + 38/12 disabled + 3dp secondary focus ring** on every interactive element (§4.2).
4. **Spring physics:** Expressive scheme child, Standard scheme parent; spatial bounces, effects never (§7.1).
5. **Shape morph as state:** button press squaring, QS tile pill→rect, list row corner 4→16, nav icon FILL morph, loading shape sequence (§2.3).
6. **Segmented tonal lists + colourful circular settings icons** (Android 16 Settings) for settings/app-rules (§5, §6.8).
7. **Expressive slider** for time limits; switch with check/×; connected button group for range/mode (§6.2–6.4).
8. **Family Link IA:** child card → total → per-app → timer on detail; daily limit + bedtime + requests; dimmed icon on expiry (§9).
9. **At a Glance chromeless + tonal widgets + pill search** for child home (§8).
10. **Type scale discipline + emphasized styles + Flex axes** (ROND/wdth for child hero, calm body) (§3).

### Avoid (slop traps)
1. **Default purple `#6750A4`** or any hand-picked palette calling itself Material You.
2. Phone cosplay on desktop: bottom nav bar + FAB + status bar on a laptop screen. Translate to rail/dock/toolbar.
3. Expressive decoration everywhere: cookies/bursts behind every card, XL buttons as default, wavy everything, bounce on colour/opacity.
4. Equal-radius nesting, shadow-on-every-card, divider-every-row lists, grey outline icon rows.
5. Mixing icon styles (Outlined+Rounded), arbitrary icon weights, FILL always on (kills selected-state signal).
6. Rainbow chart palettes / red-alarm parent dashboard; surveillance tone.
7. Generic glassmorphism labelled Material (white-alpha + border). Material blur = wallpaper + seed tint, or tonal container.
8. Invented type sizes/weights, bold-everything hierarchy, non-tabular dashboard numerals.
9. Ripple/state-layer omission on custom controls (dock, tiles, cards) — premium is in the states, not the rest screenshot.
10. Copying Pixel proportions for parent data density: dashboard is expanded-window (rail + list-detail), not a stretched phone.

### Open choices for parent agent / user
- Feather seed colour + preset set (suggest 6 seeds × TonalSpot, child picks; parent locks range).
- Child avatar identity shape (Cookie9Sided vs Clover4Leaf) and achievement shape (Sunny vs SoftBurst).
- Dashboard density: 48 targets (touch-safe) vs 40 dense mouse (deviation to flag in UI copy/spec).
- Blur on/off default given hardware upgrade (potato lifted, but keep tonal fallback path).

---

## Sources (consolidated)
- Official spec: https://m3.material.io/components/switch/specs · https://m3.material.io/styles/icons/applying-icons
- Colour/HCT/roles: https://github.com/danieldevfull/material-design-3-skill/blob/HEAD/material-design-3/references/color.md · https://agenticskills.vector-ai-lab.com/skills/material-design-3-compliance-reviewer/m3-color-system/ · https://phoenix-paper.hexdocs.pm/PhoenixPaper.Theme.html · https://deeplinktester.com/theme · https://www.xconvert.com/material-color-tool · https://github.com/lysandre001/skills-registry/blob/HEAD/shelbeely--shelbeely-agent-skills--material-theme-builder/SKILL.md
- Expressive/motion/shape: https://design.ainurhq.com/journal/material-3-expressive · https://mcpfield.com/en/skills/compose-graphics · https://docs.rs/gpui-material/0.4.1/gpui_material/enum.MaterialShape.html · https://expressive.sanikant.dev/reference/shapes/ · https://github.com/halidsaglam/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/material-3.md
- Type/fonts: https://github.com/pipster439/md3e-frontend/blob/HEAD/references/typography.md · https://material-web.io/theme/typography/ · https://9to5google.com/2025/12/19/google-sans-flex-font/ · https://fontfyi.com/blog/best-variable-fonts/ · https://expressive.sanikant.dev/reference/expressive-design/
- Components/elevation/state: https://github.com/agshinrajabov/no-slop-design/blob/HEAD/references/mobile-android.md · https://github.com/2002bishwajeet/yantra/blob/HEAD/docs/research/14-material-3-expressive-on-the-web.md · https://pub.dev/packages/material_3_expressive/versions/1.1.4/changelog · https://material-web.io/theme/state/ · https://github.com/abhixv/google-m3-expressive-design-skill/blob/HEAD/skills/m3-expressive/references/foundations.md · https://src.goframework.io/desktop-ui-themes-material/raw/dev/engine_material_expressive.go · https://seaglass-web.vercel.app/en/catalog
- Pixel/Android 16: https://9to5google.com/2025/09/03/android-16-qpr1-pixel/ · https://www.geeky-gadgets.com/android-16s-new-look-a-deep-dive-into-material-3-expressive/ · https://www.geeky-gadgets.com/biggest-android-16-update/
- Wellbeing/Family Link: https://pcnmobile.com/how-to-check-screen-time-on-android-devices/ · https://www.itechguides.com/how-to-use-or-disable-androids-digital-wellbeing-dashboard/ · https://www.tomsguide.com/how-to/how-to-manage-your-childs-screen-time-on-android
- Motion fallback: https://github.com/danieldevfull/material-design-3-skill/blob/HEAD/material-design-3/references/motion.md · https://www.expressivecss.com/css-transitions.html
- Icons: https://iconoop.com/material-icons.html · https://getillustrations.com/blog/how-to-use-material-symbols/
