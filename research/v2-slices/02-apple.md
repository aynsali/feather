# 02 — Apple Current Design Language (macOS Tahoe 26 / iOS 26 Liquid Glass)

> Slice for **Feather** — managed child-laptop Linux desktop + Parent Dashboard.
> Themes in scope: **macOS Glass Dark / Light** and **iOS**. Potato constraints lifted,
> so real `backdrop-filter` blur, springs and specular edges are allowed.
> Every factual claim below carries a source URL. Values are labelled:
> **[Apple]** = Apple-published / HIG · **[Measured]** = measured from Apple's UI kits /
> devices by third parties · **[Derived]** = Feather builder token derived from the
> above (Apple does not publish this number — do not present it as an Apple spec).

---

## 0. The one-sentence steal

Apple's premium feel in 2025–26 is **not** "frosted glass everywhere". It is a strict
**two-layer model**: opaque, calm **content** underneath, and a thin **functional
glass layer** (bars, dock, controls, popovers) floating above it, with concentric
corners, capsule controls, semantic colours, SF type metrics and spring motion.
Copy the layer discipline and the numbers; do not copy Apple assets, glyphs, names
or wallpaper.

Liquid Glass shipped across iOS/iPadOS/macOS/watchOS/tvOS 26 at WWDC25 (June 2025)
as a unified material that "dynamically bends and shapes light", with lensing/
refraction, specular highlights and adaptive translucency — not a static blur.
Sources: https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/guidelines/foundations/liquid-glass.md ·
https://www.apple.com/newsroom/2025/06/macos-tahoe-26-makes-the-mac-more-capable-productive-and-intelligent-than-ever

---

## 1. Principles that actually drive the look

1. **Hierarchy / Harmony / Consistency** — Apple's framing for Liquid Glass adoption:
   controls float above content (hierarchy); software geometry aligns with hardware
   via concentric radii and capsules (harmony); same language across devices
   (consistency). Source: https://github.com/halidsaglam/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/apple-hig-liquid-glass.md
2. **Content is the hero, chrome defers.** Bars shrink/hide/simplify on scroll;
   scroll-edge effects progressively blur/fade content where it meets glass instead
   of painting an opaque bar background. Sources:
   https://github.com/halidsaglam/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/apple-hig-liquid-glass.md ·
   https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/ios-app-design.md
3. **Tint sparingly.** One accent on glass for the single most important action;
   monochrome symbols elsewhere. Source:
   https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/ios-app-design.md
4. **Semantic colour + system type + standard components** get Dark Mode, contrast
   and Dynamic Type "for free" — in Feather terms: one token set, light/dark pairs,
   never hard-code a grey in a component. Source:
   https://github.com/dodoxtech/ios-app-design-skills/blob/HEAD/skills/apple-hig-foundations/SKILL.md

**Feather translation:** child desktop = content (wallpaper + app windows + widgets)
with glass only on top bar, dock, launcher, quick-settings, notifications.
Parent Dashboard = mostly opaque grouped content (Screen Time pattern, §11) with
glass only on its toolbar/sidebar/popovers. Glass cards in the content layer = slop
signal #1.

---

## 2. Materials — Liquid Glass + standard materials

### 2.1 The two-layer rule [Apple]

> "Liquid Glass forms a distinct functional layer for controls and navigation
> elements — like tab bars and sidebars — that floats above the content layer."
> "Don't use Liquid Glass in the content layer… use Standard materials for elements
> in the content layer, such as app backgrounds. An exception… controls in the
> content layer with a transient interactive element like Sliders and Toggles;
> these take on a Liquid Glass appearance… when a person activates it."
> "Use Liquid Glass effects sparingly."

Source (HIG Materials, mirrored): https://github.com/prisma-labs-dev/apple-skills/blob/HEAD/skills/hig/materials.md
Canonical page: https://developer.apple.com/design/human-interface-guidelines/materials
(as cited in https://github.com/dickwu/apple-design-skill/blob/HEAD/references/hig/liquid-glass.md)

Corollary rules:
- **Never glass on glass.** On top of glass use fills, transparency and vibrancy.
  Source: https://sumonos.rohi-lab.org/docs/research/2026-10-18-mac-gui-design/02-hig-tahoe-golden-gate/
- **Two variants, never mixed in one context** [Apple]:
  - **Regular** — adaptive, blurs + adjusts luminosity, legible over anything.
    Default for toolbars, tab bars, sidebars, alerts, popovers, anything text-heavy.
  - **Clear** — permanently highly translucent, no adaptive behaviour; only over
    media-rich backgrounds (photo/video). If the background is bright, add a
    **dark dimming layer at ~35% opacity** behind it.
  Sources: https://github.com/prisma-labs-dev/apple-skills/blob/HEAD/skills/hig/materials.md ·
  https://github.com/halidsaglam/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/apple-hig-liquid-glass.md
- Glass is **interactive**: standard glass buttons react to touch/pointer with
  scale/shimmer; custom glass should too (`.interactive()`). Source:
  https://github.com/halidsaglam/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/apple-hig-liquid-glass.md

### 2.2 Standard materials (content layer) — blur/saturation

Apple publishes the five material names — `.ultraThinMaterial`, `.thinMaterial`,
`.regularMaterial`, `.thickMaterial`, `.ultraThickMaterial` — but **not** numeric
blur radii. The table below is the widely-used community approximation [Derived];
treat the *ratios* as the design intent (each step ≈ +8–16pt blur, +0.2 saturation):

| Material | Blur [Derived] | Saturate [Derived] | Typical use |
|---|---|---|---|
| ultraThin | 8px | 120% | full-screen ambient overlays, HUDs |
| thin | 16px | 140% | nav bars, tab bars (pre-26 style) |
| regular | 24px | 160% | popovers, sheets — default |
| thick | 40px | 180% | alerts, critical modals |
| ultraThick | 64px | 200% | focused input contexts |

Source for table: https://skillmd.com/skills/phazurlabs/platform-visual-standards
Material names/order: https://github.com/manavarya09/lookbook/blob/HEAD/research/languages/glassmorphism.md

Premium-glass CSS consensus that matches Apple's look: **blur 12–24px +
`saturate(150–180%)`**; the saturation boost is what keeps bled-through colour rich
instead of washed grey, and is the single biggest amateur-vs-Apple tell. Surface
alpha ≈ **8–18% white in dark contexts, 45–65% in light contexts** (light glass
needs more opacity to stay legible). Source:
https://github.com/manavarya09/lookbook/blob/HEAD/research/languages/glassmorphism.md

Measured macOS material approximations [Measured]:
- Popover ≈ `rgba(236,236,236,.72)` light / `rgba(44,44,46,.72)` dark,
  `backdrop-filter: blur(40px) saturate(1.8)`
- HUD ≈ `rgba(240,240,240,.78)` light / `rgba(30,30,30,.72)` dark,
  `blur(30px) saturate(1.5)`
- Hairline: `inset 0 0 0 .5px rgba(0,0,0,.15)` light / `rgba(255,255,255,.14)` dark
Source: https://www.registry.directory/easedui/ui/eased-mac

macOS 26 Figma-kit glass thicknesses [Measured]: **Small UI** (chips, tooltips)
~60% opacity · **Medium UI** (popovers, segmented) ~72% · **Large UI** (sidebars,
sheets) ~85%; primary content area always opaque. Source:
https://github.com/juanlara-aidev/macos-26-design/blob/HEAD/bundle/README.md

### 2.3 Builder recipe — Feather glass (CSS) [Derived from §2.2]

```css
.glass-regular { /* dock, top bar, launcher, quick settings */
  background: linear-gradient(135deg, rgba(255,255,255,.14), rgba(255,255,255,.06));
  -webkit-backdrop-filter: blur(20px) saturate(170%);
          backdrop-filter: blur(20px) saturate(170%);
  border: .5px solid rgba(255,255,255,.18);
  box-shadow: inset 0 1px 0 rgba(255,255,255,.25),   /* specular top edge */
              inset 0 -1px 0 rgba(255,255,255,.06),
              0 8px 32px rgba(0,0,0,.18);
}
[data-theme="light"] .glass-regular {
  background: linear-gradient(135deg, rgba(255,255,255,.65), rgba(255,255,255,.45));
  border-color: rgba(255,255,255,.6);
  box-shadow: inset 0 1px 0 rgba(255,255,255,.9), 0 8px 32px rgba(0,0,0,.12);
}
.glass-clear { /* only over wallpaper/media, e.g. clock widget, media controls */
  background: rgba(255,255,255,.08);
  backdrop-filter: blur(12px) saturate(160%);
  /* + ::before dimming layer rgba(0,0,0,.35) if wallpaper is bright */
}
```

Specular highlight: a **1pt white line at 10–15% opacity along the top edge**
simulates the glass bevel. Source: https://skillmd.com/skills/phazurlabs/platform-visual-standards
In CSS use `inset 0 1px 0` (above) — crisper than a border and survives radius.

**Refraction/lensing** cannot be done with plain `backdrop-filter` (Apple bends
light at edges in real time). Feather approximation [Derived]: specular inset
edges + a very subtle inner gradient + `saturate()`; optionally an SVG
`feDisplacementMap` filter on the launcher/dock only (expensive, test on the
target laptop). Do not fake it with heavy borders or rainbow gradients.

### 2.4 Vibrancy

Vibrancy = foreground text/icons on a material are composited so they pick up
luminance/colour from the backdrop and stay legible over any background, instead
of flat grey-on-blur. Levels: **primary / secondary / tertiary / separator**
(plus quaternary in newer kits), mirroring the label ladder. Sources:
https://github.com/manavarya09/lookbook/blob/HEAD/research/languages/glassmorphism.md ·
https://github.com/intense-visions/harness-engineering/blob/HEAD/agents/skills/codex/design-apple-hig/SKILL.md

Feather CSS approximation [Derived] — on glass, never use solid `#888` text:
```css
--vibrant-primary:   rgba(255,255,255,.92);  /* dark glass */
--vibrant-secondary: rgba(255,255,255,.60);
--vibrant-tertiary:  rgba(255,255,255,.35);
--vibrant-separator: rgba(255,255,255,.18);
/* light glass: rgba(0,0,0,.85/.55/.30/.12) */
```
True vibrancy needs `mix-blend-mode: plus-lighter` (dark) tricks; the alpha
ladder above is visually close and far more predictable. Test over the brightest
and darkest shipped wallpapers — Apple adapts luminosity automatically, Feather
must choose alpha that survives both, or add the 35% dim layer (§2.1).

---

## 3. Colour — exact system values

Apple states documented system-colour values are **for reference during design and
may fluctuate release to release**; in native code you use semantic APIs. For
Feather CSS, hard-coding the pairs below is exactly right — but keep them as
semantic tokens, never raw hex in components. Source:
https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md

> **Version note:** systemBlue was `#007AFF` light / `#0A84FF` dark through
> iOS 18; the 26/27 generation brightened several accents (blue `#0088FF` /
> `#0091FF`, red `#FF383C`/`#FF4245`, orange `#FF8D28`/`#FF9230`, indigo
> `#6155F5`/`#6D7CFF`, purple `#CB30E0`/`#DB34F2`). Feather "macOS Glass / iOS"
> themes should use the **26 values**; the older blue reads instantly as
> "iOS 13 clone". Sources: 26 values
> https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md ·
> pre-26 values https://noahgilmore.com/blog/dark-mode-uicolor-compatibility

### 3.1 System accent colours [Apple, 26 generation]

| Token | Light | Dark | Feather use |
|---|---|---|---|
| systemBlue (default tint) | `#0088FF` | `#0091FF` | links, selected, primary action |
| systemGreen | `#34C759` | `#30D158` | toggle ON, allowed/healthy |
| systemRed | `#FF383C` | `#FF4245` | destructive, blocked, over-limit |
| systemOrange | `#FF8D28` | `#FF9230` | warnings, time almost up |
| systemYellow | `#FFCC00` | `#FFD600` | caution (never body text on light) |
| systemPink | `#FF2D55` | `#FF375F` | category accent |
| systemPurple | `#CB30E0` | `#DB34F2` | category accent |
| systemIndigo | `#6155F5` | `#6D7CFF` | category accent |
| systemTeal | `#00C3D0` | `#00D2E0` | category accent |
| systemCyan | `#00C0E8` | `#3CD3FE` | category accent |
| systemMint | `#00C8B3` | `#00DAC3` | category accent |
| systemBrown | `#AC7F5E` | `#B78A66` | category accent |
| systemGray | `#8E8E93` | `#8E8E93` | tertiary icons/text |
| gray2 | `#AEAEB2` | `#636366` | |
| gray3 | `#C7C7CC` | `#48484A` | |
| gray4 | `#D1D1D6` | `#3A3A3C` | |
| gray5 | `#E5E5EA` | `#2C2C2E` | |
| gray6 | `#F2F2F7` | `#1C1C1E` | |

Source (all rows): https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md
Dark values are deliberately brighter — colour pairs, not single values. Source:
https://puppertino.com/blog/apple-system-colors-css/

### 3.2 Semantic labels, separators, backgrounds [Apple]

| Token | Light | Dark |
|---|---|---|
| label | `#000000` | `#FFFFFF` |
| secondaryLabel | `rgba(60,60,67,.60)` | `rgba(235,235,245,.60)` |
| tertiaryLabel | `rgba(60,60,67,.30)` | `rgba(235,235,245,.30)` |
| quaternaryLabel | `rgba(60,60,67,.18)` | `rgba(235,235,245,.16)` |
| quinaryLabel | `rgba(60,60,67,.09)` | `rgba(235,235,245,.09)` |
| placeholderText | `rgba(60,60,67,.30)` | `rgba(235,235,245,.30)` |
| separator | `rgba(60,60,67,.29)` | `rgba(84,84,88,.60)` |
| opaqueSeparator | `#C6C6C8` | `#38383A` |
| link | `#0088FF` | `#0091FF` |
| systemBackground | `#FFFFFF` | `#000000` |
| secondarySystemBackground | `#F2F2F7` | `#1C1C1E` |
| tertiarySystemBackground | `#FFFFFF` | `#2C2C2E` |
| systemGroupedBackground | `#F2F2F7` | `#000000` |
| secondarySystemGroupedBackground | `#FFFFFF` | `#1C1C1E` |
| tertiarySystemGroupedBackground | `#F2F2F7` | `#2C2C2E` |

Source (all rows): https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md

**Dark elevated ramp** (sheets/popovers above a base surface): primary/secondary/
tertiary = `#1C1C1E` / `#2C2C2E` / `#3A3A3C`. In dark mode depth is expressed by
**lightening**, not shadow. Source:
https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md

### 3.3 Fills (quiet tint for controls) [Apple]

| Token | Light | Dark | Use |
|---|---|---|---|
| systemFill | `rgba(120,120,128,.20)` | `rgba(120,120,128,.36)` | slider tracks, thin controls |
| secondarySystemFill | `rgba(120,120,128,.16)` | `rgba(120,120,128,.32)` | button backgrounds |
| tertiarySystemFill | `rgba(118,118,128,.12)` | `rgba(118,118,128,.24)` | search fields, inputs |
| quaternarySystemFill | `rgba(116,116,128,.08)` | `rgba(118,118,128,.18)` | large-area grouped fills |

Sources: https://github.com/n0rvyn/indie-toolkit/blob/HEAD/apple-dev/references/apple-hig-design-tokens.md ·
https://applecn.vercel.app/foundations/color

Tinted icon-chip background convention: accent at **15% opacity** behind a
full-strength glyph. Source: https://mcpfield.com/en/skills/liquid-glass

Contrast floor [Apple]: body text **4.5:1**, large text (≥18pt regular / ≥14pt
bold) **3:1**. Source:
https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md

---

## 4. Typography — SF Pro scale, weights, tracking

### 4.1 iOS text styles (default Dynamic Type "Large") [Apple]

| Style | Weight | Size | Leading | Tracking [Measured] |
|---|---|---|---|---|
| Large Title | Regular (Bold in nav) | 34 | 41 | +0.40 |
| Title 1 | Regular | 28 | 34 | +0.38 |
| Title 2 | Regular | 22 | 28 | −0.26* |
| Title 3 | Regular | 20 | 25 | −0.45* |
| Headline | Semibold 600 | 17 | 22 | −0.43 |
| Body | Regular 400 | 17 | 22 | −0.43 |
| Callout | Regular | 16 | 21 | −0.32 |
| Subheadline | Regular | 15 | 20 | −0.24 |
| Footnote | Regular | 13 | 18 | −0.08 |
| Caption 1 | Regular | 12 | 16 | 0 |
| Caption 2 | Regular | 11 | 13 | +0.07 |

Sources: sizes/leading/weights
https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/guidelines/foundations/typography.md ·
tracking https://puppertino.com/docs/typography/ and
https://github.com/yue1123/apple-hig-skills/blob/HEAD/apple-hig/references/foundations/typography.md
(*Title 2/3 tracking sign varies between kit exports; the load-bearing facts are:
tracking is **negative at body sizes, tightest ≈ −0.43 at 17–20pt, positive at
display sizes and at tiny captions** — reproduce that crossover, it is a large
part of the "Apple feel". Source:
https://github.com/nick-lal/baltimore-cookie-tour/blob/HEAD/.claude/skills/apple-hig/SKILL.md)

Key facts:
- **Body is 17, not 16.** Minimum legible size ≈ **11pt**; avoid Ultralight/Thin/
  Light for UI text; prefer Regular/Medium/Semibold/Bold. Sources:
  https://github.com/yue1123/apple-hig-skills/blob/HEAD/apple-hig/references/foundations/typography.md ·
  https://mcpfield.com/en/skills/liquid-glass
- SF Pro auto-switches **Text (≤19pt) ↔ Display (≥20pt)**; modern SF is a variable
  font with continuous optical sizing, 9 weights Ultralight→Black, plus
  Condensed/Expanded widths. Sources:
  https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/guidelines/foundations/typography.md ·
  https://github.com/romanr/axiom/blob/HEAD/axiom-codex/skills/axiom-typography-ref/SKILL.md
- Emphasized variants: Large Title/Title1/Title2 → Bold 700; Headline/Body/
  Callout/Subhead/Footnote → Semibold 600; Caption 1 → Medium 500. Source:
  https://puppertino.com/docs/typography/
- Dynamic Type: 12 categories (xSmall→xxxLarge + AX1–AX5); body scales to ~310%
  at AX5. Feather equivalent: a text-size setting that scales the whole ramp
  proportionally, layouts must not clip at 200%. Source:
  https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/guidelines/foundations/typography.md

### 4.2 macOS text styles [Apple/Measured]

macOS is denser (pointer, not finger): **body 13pt**; largeTitle 26 · title1 22 ·
title2 17 · title3 15 · headline 13 bold · body 13 · callout 12 · subheadline 11 ·
footnote 10 · caption 10. macOS does not support Dynamic Type. Sources:
https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/macos-app-design.md ·
https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/guidelines/foundations/typography.md

**Feather choice [Derived]:** child desktop + Parent Dashboard are pointer/trackpad
surfaces on a laptop → use the **macOS ramp for chrome and dense lists** (13 body)
but the **iOS ramp for Parent Dashboard headings/hero numbers** (34 large title)
and anywhere a child reads (≥15, ideally 17). Mixing ramps per surface is what
Apple itself does across Mac vs iPhone; mixing within one surface is slop.

### 4.3 Font stack — do NOT ship SF

SF Pro is licensed for designing/building for Apple platforms only; do not bundle
it in a Linux product, and do not ship a webfont that mimics SF. Use the system
stack, with **Inter** as the metric-compatible substitute (Inter's tall x-height
and tight tracking read closest to SF at UI sizes). Sources:
https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md ·
https://www.designs.directory/designs/3a2bb294-4aad-4882-a701-2dcca78ec0fd

```css
--font-ui: -apple-system, BlinkMacSystemFont, "Inter", "Segoe UI", Roboto,
           "Helvetica Neue", Arial, sans-serif;
--font-rounded: "Inter", ui-rounded, system-ui, sans-serif; /* SF Rounded analogue:
           use for child-facing clock/numbers; Rounded exists for soft/rounded UI
           coordination — https://github.com/yue1123/apple-hig-skills/blob/HEAD/apple-hig/references/foundations/typography.md */
--font-mono: ui-monospace, "SF Mono", "JetBrains Mono", Menlo, monospace;
-webkit-font-smoothing: antialiased; /* essential on dark glass */
font-feature-settings: "tnum" 1; /* tabular numbers for timers/usage — [Derived] */
```

---

## 5. Geometry — continuous corners, squircle, concentricity

### 5.1 Continuous corner (the real Apple curve)

Apple's corner is **G2-continuous**: curvature ramps smoothly from 0 on the
straight edge instead of jumping to 1/r as a circular `border-radius` arc does.
It is **not a pure superellipse**: reverse engineering shows a piecewise curve
(cubic Bézier shoulders + central arc, three Béziers per corner) whose footprint
extends **≈1.52866 × r** along each edge, matching Figma corner smoothing ≈60%
(Apple preset ≈0.65). Apple does not publish the exact curve. Sources:
https://preetsuthar.me/writing/smooth-corners ·
https://cho.sh/D23F74 ·
https://andrewdetwiler.com/sdf/notes/squircle-is-a-shape

Superellipse (Lamé) approximation: `|x/a|ⁿ + |y/b|ⁿ = 1`; n=2 circle, n=4 the
CSS `squircle` keyword (`corner-shape: superellipse(2)`), n≈5 matches
`CALayerCornerCurve.continuous` within ~0.5pt for radii 18–62pt in one
measurement, n≈3.26 at extent 1.529r in another — i.e. **a squircle at the same
radius is visibly squarer than Apple's corner** (diagonal inset 0.159r vs
0.293r for a circle). Sources: https://github.com/avwohl/iospharo/blob/HEAD/.claude/skills/device-geometry.md ·
https://andrewdetwiler.com/sdf/notes/squircle-is-a-shape · https://cho.sh/D23F74

**Feather implementation [Derived], in order of fidelity:**
1. App icons / hero plates: SVG clip-path with a true continuous-corner path
   (generate once, reuse) — icons are where the eye catches it.
2. Everywhere else: `border-radius: r` + (progressive enhancement)
   `corner-shape: superellipse(1.8)` with radius inflated ×1.575 where supported,
   which best matches the Apple footprint in measured tests. Source for the
   1.575× / n=3.6 recipe: https://cho.sh/D23F74
3. Never apply superellipse to pills/capsules (radius = h/2 already); it makes
   them look squarish. Source: https://cho.sh/D23F74

### 5.2 Concentricity [Apple]

Nested radii share a centre: **inner radius = outer radius − gap**. Derive from
the container, never hard-code; this aligns software with the device/window
corner. Sources: https://github.com/halidsaglam/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/apple-hig-liquid-glass.md ·
https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md

```css
--r-window: 26px;               /* macOS 26 window, §5.3 */
.card { border-radius: var(--r-window); padding: 12px; }
.card > .inner { border-radius: calc(var(--r-window) - 12px); } /* 14px */
```

### 5.3 Radius scale [Measured]

| Surface | Radius | Source |
|---|---|---|
| macOS 26 window (outer) | **26** (was 10 pre-Tahoe; 16 toolbar-only windows; sidebar glass platter min 19) | https://github.com/juanlara-aidev/macos-26-design/blob/HEAD/bundle/README.md · https://droidwin.com/how-to-change-the-windows-and-sidebar-corner-radius-on-mac/ |
| iOS sheet (top corners) | **34** iPhone / 38 iPad | https://skillmd.com/skills/danielimad/apple-hig |
| iOS inset-grouped list card | **26** on iOS 26 (was 10 through iOS 18) | https://jarx-concepts.github.io/react-native-platform-components/components/formsection |
| Widget (home screen) | **~22** (≈86/3 ≈ 28.7 in 26/27 kits — device-dependent; use 24–28 concentric) | https://github.com/parthjadhav/ios-marketing-capture/blob/main/SKILL.md · https://docs.awaitwidget.com/guides/design |
| Popover (macOS 26) | ~16 (11 pre-26); HUD 18; control 6 | https://www.registry.directory/easedui/ui/eased-mac |
| macOS push button / segmented (dense sizes) | 6 | https://github.com/juanlara-aidev/macos-26-design/blob/HEAD/bundle/README.md |
| Buttons (iOS), tab bar, toggle, slider thumb | **capsule** (h/2) | https://skillmd.com/skills/danielimad/apple-hig |
| Settings icon tile 29×29 | 8 | https://www.appetiteui.com/blog/settings-screen-design-ios-android |
| Generic card/row/small (community convention, not Apple-published) | 16 / 12 / 8 | https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md |

Shape taxonomy (WWDC25): **Fixed** radius (standalone), **Capsule** (h/2 — buttons,
bars, switches; on macOS only Large/XL controls), **Concentric** (nested,
aligned to window/screen). Sources:
https://github.com/tsdsj/apple-style/blob/HEAD/skills/Apple-Style/cheatsheets/layout-and-shapes.md ·
https://oxy.so/developers/docs/bloom/24.5.0/control-sizing/

### 5.4 Spacing / margins

- Spacing scale: **4, 8, 12, 16, 20, 24, 32, 40, 44/48** (8pt macro grid, 4pt
  sub-grid). Standard gap 8, section gap 16–20, screen margin **16** compact /
  **20** regular-wide. Sources:
  https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md ·
  https://mcpfield.com/en/skills/liquid-glass
- Grouped-list section spacing ≈ **35** between groups (classic) — with iOS 26's
  larger radii, 24–32 reads equivalent [Derived]. Source:
  https://github.com/srikarsunchu/anti-slop-design/blob/HEAD/references/ios-dark-grouped.md
- Minimum hit target **44×44** iOS (absolute min 28×28); macOS default control
  **28×28**, min 20×20 — pointer precision is why Mac UI is denser. Feather child
  UI: keep **≥40px targets** even with a mouse (child motor control) [Derived].
  Source: https://oxy.so/developers/docs/bloom/24.5.0/control-sizing/

---

## 6. Controls — exact sizes

### 6.1 Buttons (iOS 26, capsule) [Measured from Apple UI kit]

| Size | Height | Padding T/R/B/L | Label | Symbol-only |
|---|---|---|---|---|
| Large | **50** | 16/20/16/20 | 17 regular (glass: medium) | 50×50 circle |
| Medium | **34** | 8/12/8/12 | 17 | 34×34 |
| Small | **28** | 5/10/5/10 | 15 | 28×28 |

Gap icon↔label 4; corner = capsule ("corners max", smoothing .6); no border/shadow
on filled/borderless styles; glass Large is 46 tall (50 prominent). Sources:
https://skills.haythamasalama.me/skills/apple-ios-27-design/references/buttons.md ·
https://skillmd.com/skills/danielimad/apple-hig
Styles: **borderedProminent** (tinted fill, white label — one per view),
**bordered** (fill §3.3, tint label), **borderless/plain** (tint label only),
**glass / glassProminent** (on glass layer). Source:
https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/ios-app-design.md
Pressed state: opacity/scale dip, not a colour change to a darker brand shade
[Derived from Cupertino convention: opacity-based states, no ripple —
https://github.com/unoplatform/uno.themes/blob/HEAD/.specify/specs/cupertino-theme/spec.md].
Feather: `transform: scale(.97)` + brightness, spring back (§10).

macOS buttons: mini/small/medium stay **rounded rectangles** (dense inspectors),
large/extra-large (new in Tahoe) are **capsules**; Tahoe controls are "slightly
taller" than the old 16/19/22 mini/small/regular. Sources:
https://oxy.so/developers/docs/bloom/24.5.0/control-sizing/ ·
https://sumonos.rohi-lab.org/docs/research/2026-10-18-mac-gui-design/02-hig-tahoe-golden-gate/

### 6.2 Toggle / switch

- Classic iOS (≤25): track **51×31**, thumb **27** white, inset 2, travel 20;
  ON = systemGreen `#34C759`, OFF = systemFill; thumb shadow `0 3px 6px
  rgba(0,0,0,.25)`; 44pt hit height around the 31pt track. Sources:
  https://github.com/n0rvyn/indie-toolkit/blob/HEAD/apple-dev/references/apple-hig-design-tokens.md ·
  https://ui.hyuskui.com/docs/ios/switch
- iOS 26: switch becomes **63×28** [Measured] and the thumb turns into a Liquid
  Glass lens **larger than the track while touched**, solid again on release —
  the sanctioned glass-in-content exception. Dragging the thumb works; it lands
  on the nearer side. Source: https://angularlynx.js.org/dolan/switch
- Feather [Derived]: use 51×31 (recognisable, fits 44 row) *or* 63×28 for the
  Tahoe/iOS-26 themes — pick one per theme, don't mix. On press, thumb stretches
  (classic) / scales to glass lens (26): `scale(1.15)` + glass recipe + green
  track desaturates under the lens. Spring: response ~0.35, damping ~0.8 (§10).

### 6.3 Segmented control [Measured]

Track height **32** (small) / **48** (large, iOS 27 kit); padding 2 all sides,
segment gap 4, selected segment = capsule glass/fill knob with soft shadow;
touch state shows an oversized glass knob (59×37 master) — same glass knob as
toggle/slider pressed states. Classic height 32. Sources:
https://skilld.dev/gh/haythamasalama/skills/apple-ios-27-design/-/references/segmented-controls.md ·
https://github.com/n0rvyn/indie-toolkit/blob/HEAD/apple-dev/references/apple-hig-design-tokens.md
Feather: Day/Week switch in Parent Dashboard = segmented 32, track
tertiarySystemFill, selected = white/dark-elevated capsule + `0 2px 8px
rgba(0,0,0,.12)` [Derived], label 13–15 medium, sliding knob with spring
(never instant swap).

### 6.4 Slider [Measured]

Track height **2** (classic; 4–6 in media contexts), thumb diameter **28**
(28–32 range), white with shadow; in iOS 26 the thumb becomes a glass lens
while dragged. Filled portion = tint/systemBlue (or white on media), remainder
= systemFill. Sources:
https://github.com/n0rvyn/indie-toolkit/blob/HEAD/apple-dev/references/apple-hig-design-tokens.md ·
https://wolfnhare.com/mastering-apple-ui-controls-buttons-sliders-switches-and-steppers-guide ·
https://angularlynx.js.org/dolan/switch
Feather volume/brightness/time-limit sliders: track 4 capsule [Derived, child
visibility], thumb 28, glass-lens on drag.

### 6.5 Search field, text field, rows [Measured/Derived]

- Search field: capsule, tertiarySystemFill background, magnifier glyph
  secondaryLabel, placeholder tertiaryLabel, height ~36–44 [Derived from fill
  role: tertiarySystemFill = search/input backgrounds —
  https://abacktools.com/tools/design/color-tools/ios-system-colors].
- List row: **44 min** height, 52–56 with detail line, ~60 with subtitle;
  leading icon tile **29×29 r8** (Settings) or 40×40 image; chevron
  `chevron.right` ~14pt tertiary; separator hairline inset to text edge
  (57px when a tile leads, 16 otherwise). Sources:
  https://github.com/srikarsunchu/anti-slop-design/blob/HEAD/references/ios-dark-grouped.md ·
  https://www.appetiteui.com/blog/settings-screen-design-ios-android

---

## 7. Shadows & elevation

Apple: shadows make floating elements "feel grounded and defined"; only the
floating layer casts — content cards get a hairline/tone step, not a drop shadow.
Source: https://ui-playbook.suspense.site/principles/a-shadow-says-how-high

Recipes [Measured/Derived]:
```css
--shadow-control: 0 .5px 1px rgba(0,0,0,.18), inset 0 .5px 0 rgba(255,255,255,.5);
  /* tiny lit ridge: bright inner top + dark drop —
     https://github.com/juanlara-aidev/macos-26-design/blob/HEAD/bundle/README.md */
--shadow-popover: 0 8px 24px rgba(0,0,0,.22);          /* dark: .45 */
  /* https://www.registry.directory/easedui/ui/eased-mac */
--shadow-window: 0 16px 48px rgba(0,0,0,.35), 0 0 0 1px rgba(0,0,0,.23);
  /* deep, soft, always + 1px hairline key-line —
     https://github.com/juanlara-aidev/macos-26-design/blob/HEAD/bundle/README.md */
--shadow-dock: 0 12px 40px rgba(0,0,0,.28), inset 0 1px 0 rgba(255,255,255,.35);
--hairline: inset 0 0 0 .5px rgba(0,0,0,.10);          /* light; dark: rgba(255,255,255,.14) */
```
Dark mode: shadows nearly vanish on near-black — raise surfaces by **lightening**
(elevated ramp §3.2) + hairline, keep shadow only for separation from wallpaper.
Source: https://ui-playbook.suspense.site/principles/a-shadow-says-how-high
Inactive window [Derived from macOS behaviour]: shadow collapses to
`0 4px 16px rgba(0,0,0,.18)`, title/traffic-lights desaturate — a cheap, very
"real OS" signal.

---

## 8. Desktop chrome — menu bar, Dock, Spotlight, Control Center, Notifications

### 8.1 Menu bar (Tahoe)

- **Completely transparent** in Tahoe — menu items sit directly on wallpaper,
  display feels larger; height **24pt** (37 with camera housing; one measured
  Tahoe/Golden-Gate setup: 29). Brightness/volume expand *within* the bar.
  Sources: https://www.apple.com/newsroom/2025/06/macos-tahoe-26-makes-the-mac-more-capable-productive-and-intelligent-than-ever ·
  https://github.com/halidsaglam/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/macos-app-design.md ·
  https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md
- Customisable: controls can live in menu bar or be tucked into Control Center.
  Source: https://www.macrumors.com/2025/09/15/apple-releases-macos-tahoe/
- **Feather steal [Derived]:** transparent top bar (no frosted strip) with
  vibrant text + subtle text-shadow over wallpaper, *or* floating glass pills
  (left: Feather/app name; right: clock/status) — Tahoe-adjacent and solves
  legibility over bright wallpapers. Do not draw an Apple logo or "Finder"
  menu; Feather's own name/menus. Height 28–32 for child clickability.
  Menus themselves: glass popover r~16, item pitch ~24–28, icons in menus
  (Tahoe addition), checkmark column, shortcut right-aligned secondary.
  Menu width measured ~269, item pitch 24 in one reference setup. Sources:
  https://sumonos.rohi-lab.org/docs/research/2026-10-18-mac-gui-design/02-hig-tahoe-golden-gate/ ·
  https://github.com/millionrust/lulo/blob/HEAD/docs/macos-parity-spec.md

### 8.2 Dock

- Liquid Glass, translucent, floating; app icons redesigned as layered glass
  with light/dark/tinted/clear appearances. Sources:
  https://www.macrumors.com/roundup/macos-26/ ·
  https://www.apple.com/newsroom/2025/06/macos-tahoe-26-makes-the-mac-more-capable-productive-and-intelligent-than-ever
- Measured reference geometry [Measured, one owner's Mac]: tile 64 (slider range
  32–128), pitch 76 (gap 12), shelf 72 tall, 18 above screen edge, running dot
  4px below shelf. Source: https://github.com/millionrust/lulo/blob/HEAD/docs/macos-parity-spec.md
- **Feather steal [Derived]:** floating glass dock, bottom-centre, radius =
  concentric (shelf height/2-ish, ~24–28), padding 8–10, icon 52–64, gap 8–12,
  magnification on hover (scale up to ~1.4–1.6 with neighbour falloff, spring —
  classic Dock behaviour; keep subtle for a child, or off in "calm" mode),
  running indicator dot 4px, separator hairline before trash/folder stack,
  tooltip = small glass pill above icon after ~400ms, bounce only for
  attention-needed events. Source for bounce/badge conventions:
  https://skills.lc/smykla-skalski/harness/smykla-skalski-harness-local-skills-claude-swiftui-platform-rules-skill-md
- Autohide: translate down + fade with spring; reveal on edge hover. Magnification
  must not shift layout jarringly — transform-only.

### 8.3 Spotlight = Feather launcher

- Tahoe Spotlight: biggest update ever — executes hundreds of actions, unified
  ranked results (apps/files/events/messages), browsing views (Applications /
  Files / Actions / Clipboard) via buttons beside the search field, quick keys,
  learns routines; **replaces Launchpad**. Sources:
  https://www.apple.com/newsroom/2025/06/macos-tahoe-26-makes-the-mac-more-capable-productive-and-intelligent-than-ever ·
  https://www.macrumors.com/2025/09/15/apple-releases-macos-tahoe/ ·
  https://www.macrumors.com/2025/08/01/macos-tahoe-review/
- Measured geometry [Measured]: pill **642×59** at ~23% of screen height.
  Source: https://github.com/millionrust/lulo/blob/HEAD/docs/macos-parity-spec.md
- **Feather steal [Derived]:** centred glass launcher ~640 wide, top at 20–24%
  height, search row 56–60 with large glyph + 20–22pt text, results list below
  in same glass sheet (radius concentric, ~26), category filter pills
  (Apps / Files / Actions), keyboard-first (↑↓, Enter, Esc), first result
  highlighted with fill + Return hint, app-grid browse mode as secondary view.
  Background: dim + slight blur of desktop (not full black). Open animation:
  scale .96→1 + fade, spring response .35 damping .85 (§10); morph from dock/
  search icon if feasible. Only allowlisted apps/actions appear — the launcher
  *is* the allowlist surface, so blocked items must be absent, not greyed
  (child UX + security).

### 8.4 Control Center / quick settings

- Tahoe: customisable layout, pages of controls, Controls Gallery drag-and-drop,
  controls can be placed in menu bar. Source:
  https://www.apple.com/in/os/pdf/All_New_Features_macOS_Tahoe_Sept_2025.pdf
- iOS grid model: 4-column grid of circular spots (32 spots, 8 rows); controls
  resize 1×1 → 2×1 pill (with label) → 2×2; vertical sliders for brightness/
  volume. Source: https://www.macrumors.com/how-to/ios-reorder-resize-buttons-control-center/
- Measured iOS 26/27 tile geometry [Measured]: toggle circle **67** across,
  wide tile **149×67** pill r33.5, media tile **149×149** r29.6, slider track
  67×149, gap **15**; inactive tile ≈ black 9.7% + chroma gain, active ≈
  near-opaque white. Source: https://liquidglass.shayxo.dev/api-reference/
- macOS Control Center panel measured **287** wide in one reference setup.
  Source: https://github.com/millionrust/lulo/blob/HEAD/docs/macos-parity-spec.md
- **Feather steal [Derived]:** top-right glass panel ~320–360 wide, grid of
  64–72 circles / 2×1 pills, gap 14–16, active = filled accent (blue/green/
  orange per control semantics), inactive = fill §3.3 on glass; vertical
  capsule sliders for brightness/volume; Wi-Fi tile shows network name
  (parent-allowlisted networks only); Focus/bedtime tile mirrors parent
  schedule. Long-press/right-click = expand, not a settings maze.

### 8.5 Notification Center + widgets

- Widgets live on macOS desktop + Notification Center, iOS Home/Today/Lock
  Screen; families small/medium/large (+XL iPad/Mac). Standard widget margin
  **16**; content radius concentric with widget radius (`ContainerRelativeShape`).
  Sources: https://developer.apple.com/design/human-interface-guidelines/widgets ·
  https://github.com/olzn/skills/blob/HEAD/docs/research/hig/platforms-tech.md
- Sizes (430×932 iPhone class) [Apple table]: small **170×170**, medium
  **364×170**, large **364×382**; unit ≈170, spacing ≈20; accessory circular
  76×76, rectangular 172×76, inline 257×26. Sources:
  https://github.com/sankalpaacharya/apple-human-interface-skills/blob/HEAD/references/components/widgets.md ·
  https://docs.awaitwidget.com/guides/design
- **Feather steal [Derived]:** desktop widget column/stack (clock, today's
  schedule, time-remaining ring, weather-free — no external data needed):
  small 170², medium 364×170 scaled to laptop (e.g. 320×150 / 160²), radius
  24–28 continuous, padding 16, glass-clear over wallpaper or opaque grouped
  card in light theme; notification stack = glass cards r26, app icon 38–44,
  title headline 15–17 semibold, body secondary, timestamp tertiary, swipe/
  hover actions. Time-remaining widget is Feather's killer widget — ring +
  "1h 20m left today", colour shifts green→orange→red (§3.1).

### 8.6 Windows, sidebar, toolbar (app chrome)

- Unified toolbar ~**52** tall (38 compact), merges with title bar; toolbar
  items icon-first ~24pt symbols grouped into shared glass capsules in Tahoe;
  traffic lights 12×12, 7 from leading edge, 6 spacing [Measured, pre-Tahoe
  metrics; Tahoe keeps the concept]. Sidebar 220–320 wide, rows 24/28/32
  (small/medium/large), section headers 11 semibold secondary, floating glass
  platter in Tahoe (inset, concentric), full-height behind toolbar with
  scroll-edge effect. Inspector trailing ~250–280. Sources:
  https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/macos-app-design.md ·
  https://skills.lc/smykla-skalski/harness/smykla-skalski-harness-local-skills-claude-swiftui-platform-rules-skill-md ·
  https://sumonos.rohi-lab.org/docs/research/2026-10-18-mac-gui-design/02-hig-tahoe-golden-gate/
- **Feather steal:** window r26 outer / concentric inner, glass sidebar platter
  inset 8–10 from window edge (the Tahoe signature), toolbar actions in glass
  capsule groups, content opaque. Window controls: Feather's own (not literal
  red/yellow/green traffic lights in identical placement if avoiding clone
  look — or keep, it's a generic convention; decide once, consistently).

---

## 9. App icons — grid, squircle, gradient + glyph

[Apple] iOS/iPadOS/macOS icon layout **1024×1024**, square unmasked layers,
system applies squircle mask + Liquid Glass specular/refraction; layered
(background + 1–3 foreground, max 4 groups) authored in Icon Composer; six
appearances: default, dark, clear light/dark, tinted light/dark. Don't bake in
shadows/gloss/borders/mask; full-bleed opaque background; text only if
essential; bold simple silhouette filling ~50–60% of canvas. Sources:
https://github.com/jpoindexter/design-and-ai-skills/blob/HEAD/design-system-skills/ios-sf-symbols-and-icons/SKILL.md ·
https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/ios-app-design.md

Grid [Measured from Apple template]:
- Corner parameter radius **22.37%** of side; straight edge ends at **36.43%**
  (373px on 1024) — the continuous-corner footprint.
- Concentric guide circles: large **820** (80.08%), medium **512** (50%),
  small **204** (19.92%); subdivisions 8×128 + diagonals; ~10% safe margin,
  primary glyph inside centred 820²; optical centre ~1–2% above geometric.
- Keyline shapes (older template): circle ⌀860, square 672, vertical rect
  592×840, horizontal 840×592.
Sources: https://github.com/seunghan91/ios27-design-system/blob/main/docs/icon-spec.md ·
https://github.com/app-builders-club/design-builder/blob/HEAD/skills/design/references/ios/icons.md ·
https://vectosolve.com/blog/mobile-app-icon-vectorization

**Feather icon recipe [Derived]:**
```css
.app-icon { width:64px; height:64px; border-radius:22.37%; /* + corner-shape §5.1 */
  background: linear-gradient(180deg, var(--icon-top), var(--icon-bottom));
  box-shadow: inset 0 1px 0 rgba(255,255,255,.35),
              inset 0 -1px 0 rgba(0,0,0,.12),
              0 4px 14px rgba(0,0,0,.22); }
```
- Gradient: vertical, top lighter by ~8–12% lightness, same hue family
  (Apple system-icon style: e.g. blue `#5AC8FA→#007AFF`-family relationships —
  pick Feather hues from §3.1 accents, lightened top). Glyph: white, filled
  silhouette, ~52–58% of tile, optically centred, subtle drop shadow
  `0 1px 2px rgba(0,0,0,.18)` only.
- Dark appearance: deepen gradient, keep glyph; tinted: monochrome glyph on
  dark tinted glass; clear: glass tile + white glyph. Ship all three — dock
  theme switching is where v1-style prototypes look fake.
- Test at 64 / 40 (launcher) / 29 (settings row) / 16 — silhouette must survive.
  Sources for size testing: https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/ios-app-design.md
- **Never** use SF Symbols or look-alikes in app icons/logos (Apple rule), and
  never Apple's own app-icon artwork. Draw original glyphs. Source:
  https://github.com/jpoindexter/design-and-ai-skills/blob/HEAD/design-system-skills/ios-sf-symbols-and-icons/SKILL.md

---

## 10. SF Symbols → Feather SVG icon system

[Apple] SF Symbols 7: 7,000+ symbols, **9 weights** (Ultralight→Black matching SF
font weights — match symbol weight to adjacent text), **3 scales** (small/
medium=default/large, relative to cap height), **4 rendering modes**, variable
color, Draw On/Off + gradient rendering (new in 7), animations (bounce, pulse,
wiggle, breathe, rotate, replace/magic replace…). Sources:
https://developer.apple.com/sf-symbols/ ·
https://github.com/dickwu/apple-design-skill/blob/HEAD/references/hig/sf-symbols.md ·
https://github.com/seunghan91/ios27-design-system/blob/HEAD/skills/ios27-design/references/sf-symbols.md

Rendering modes [Apple]:
- **Monochrome** — one colour all layers. Default: toolbars, inline.
- **Hierarchical** — one colour, per-layer opacity for depth. Single-colour
  icons needing layering.
- **Palette** — 2–3 explicit colours, one per layer.
- **Multicolor** — intrinsic colours preserved (battery, weather…); never override.
- **Variable color** — layers fill progressively 0–100% (wifi, speaker, battery
  strength) in any mode. Gradient: smooth linear gradient from one source colour.
Sources: https://github.com/dickwu/apple-design-skill/blob/HEAD/references/hig/sf-symbols.md ·
https://developer.apple.com/sf-symbols/

Variants: outline (toolbars) vs **fill** (tab bars, swipe actions, selected
states); slash = disabled/off; enclosed (circle/square) reads better small.
Source: https://github.com/jpoindexter/design-and-ai-skills/blob/HEAD/design-system-skills/ios-sf-symbols-and-icons/SKILL.md

**Feather SVG implementation [Derived]** — do not extract/redistribute SF Symbol
paths (licensed; also §9 ban in icons). Draw an original 24-grid set with:
- Stroke-based outline + filled variant per glyph; stroke width tied to text
  weight (regular text → ~1.6px at 24 grid; semibold → ~1.9px; bold → 2.2px),
  round caps/joins (SF character).
- Layered paths with `data-layer="1|2|3"` so hierarchical = opacities
  `1 / .55 / .30` [Derived — Apple doesn't publish the ladder], palette =
  three CSS vars, multicolor = baked semantic colours (§3.1).
- Optical sizes: render at 16/20/24/28 with stroke adjusted per size, not one
  path scaled blindly; align baseline to text cap-height when inline.
- Variable-value glyphs for wifi/volume/battery/time-remaining (layers activate
  by threshold) — high-value Feather detail.
- Micro-animations: bounce on dock attention, pulse on recording/timer,
  wiggle on edit mode, draw-on checkmark on task complete. Respect
  `prefers-reduced-motion` (§12).

---

## 11. Parent Dashboard = Screen Time / Family pattern

This is the single most stealable Apple surface for Feather's parent side.

### 11.1 Information architecture [Apple behaviour]

- Screen Time report: daily total + usage chart at top; **Day / Week** segmented
  control; swipe chart for earlier periods; below: **Most Used** apps ranked by
  time, category totals, pickups, notifications per app; tap app → its own
  average + notifications. Chart bars = total usage, coloured segments = top
  three categories, grey = rest. Sources:
  https://support.apple.com/en-sg/guide/mac-help/mchlf2c0c770/15.0/mac/15.0 ·
  https://tms-outsource.com/blog/posts/how-to-check-screen-time-on-iphone/
- Family flow: parent opens **Settings → Family → [child]**; usage summary sits
  **above** the controls (read before you change); limits/schedules
  (Downtime, App Limits, Communication Limits, Content & Privacy) are grouped
  rows below; device picker (All Devices / specific) at top. Sources:
  https://kidlookout.com/see-your-childs-screen-time-report/ ·
  https://tms-outsource.com/blog/posts/how-to-see-app-usage-on-iphone/
- macOS: System Settings sidebar → Screen Time, Family Member pop-up menu,
  "Share across devices" toggle, Limits column with hover-to-add. Source:
  https://support.apple.com/en-sg/guide/mac-help/mchlf2c0c770/15.0/mac/15.0

### 11.2 Visual pattern — grouped inset list [Measured]

```
[Large Title 34 bold]            [child avatar / device picker]
Daily Average  2h 14m            ← hero number, Title1/Large, tabular
[ Day | Week ]                   ← segmented 32 (§6.3)
▂▅▃▇▅▂▃  stacked category bars   ← top-3 categories coloured, rest grey
MOST USED                        ← section header
┌─────────────────────────────┐  ← inset card r26, secondaryGrouped bg
│ [icon29] App name    1h 02m ›│    row ≥44, separator inset to text
│ [icon29] App name      38m ›│    value = secondaryLabel, chevron tertiary
└─────────────────────────────┘
LIMITS
┌─────────────────────────────┐
│ Downtime        21:00–07:00 ›│
│ App Limits            3 set ›│
│ Always Allowed          ›   │
│ Content & Privacy       ›   │
└─────────────────────────────┘
[footer explanatory text, footnote secondary]
```
- Page bg `systemGroupedBackground` (`#F2F2F7` light / `#000` dark), cards
  `secondarySystemGroupedBackground` (`#FFF` / `#1C1C1E`), card radius **26**
  (iOS 26), side margin 16–20, row padding 16, section spacing ~35 classic /
  24–32 with big radii, header 13 semibold-ish (iOS 26: headline style, case
  preserved; pre-26: uppercase footnote), footer footnote secondary. Sources:
  https://github.com/srikarsunchu/anti-slop-design/blob/HEAD/references/ios-dark-grouped.md ·
  https://daybrite.dev/docs/reference/forms/ ·
  https://www.appetiteui.com/blog/settings-screen-design-ios-android
- Large title 34/41 bold left-aligned, collapses to 17 semibold centred inline
  title on scroll; compact nav bar 44. Source:
  https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/ios-app-design.md
- Row anatomy: label left (Body 17 / mac 13), **current value right**
  (secondaryLabel), chevron if it pushes, toggle if it applies immediately —
  switches apply at once, no Save button. Settings icon tiles 29×29 r8 with
  ~18 glyph on saturated gradient. Sources:
  https://github.com/srikarsunchu/anti-slop-design/blob/HEAD/references/ios-dark-grouped.md ·
  https://www.appetiteui.com/blog/settings-screen-design-ios-android
- Usage chart [Derived styling]: rounded-top bars (r4–6), category colours from
  §3.1, today highlighted, average dashed line, y-axis labels caption2
  tertiary, no chart border/gridline clutter; tapping a bar selects the day
  and updates Most Used. Category colours must match everywhere (chart, dots,
  app rows) — Screen Time's top-3-coloured/grey-rest rule keeps it calm.
- Family header: child avatar circle, name Title2, device + "last active"
  subheadline secondary; status pill (green "Within limits" / orange "30m
  left" / red "Paused") [Derived].
- Destructive/pause actions: borderedProminent red or plain red row, confirm
  sheet (r34 top) with large capsule buttons (§6.1).

**Anti-patterns Apple avoids (copy the avoidance):** no KPI card grid with
icons+percentages, no donut-chart soup, no coloured left borders, no dense
table with 8 columns. One hero number, one chart, ranked rows, grouped
controls. That restraint *is* the premium.

---

## 12. Motion — springs, durations, accessibility

### 12.1 Spring presets [Apple, iOS 17+]

| Preset | Equivalent | Use |
|---|---|---|
| `.snappy` | spring(response .5, damping .85) / duration .5 bounce .15 | default UI |
| `.bouncy` | spring(response .5, damping .7) / bounce .3 | playful pops |
| `.smooth` | spring(response .5, damping 1.0) / bounce 0 | calm, no overshoot |
| `.interactiveSpring` | spring(response .15, damping .86) | gesture follow |
| `.default` (iOS 17+) | response .55, no bounce | system default |

Sources: https://raw.githubusercontent.com/AThevon/genjutsu/main/skills/_jutsu/swiftui-motion/SKILL.md ·
https://obelisk.club/tools/swiftui-animation-curves
`response`/`duration` = period of one oscillation, **not** settling time (a .5
bouncy spring settles ~0.82–1.04s); damping 1 = no overshoot, .7 gentle, <.6
playful; stay in response .2–.5 / damping .7–1.0 for UI. Sources:
https://raw.githubusercontent.com/AThevon/genjutsu/main/skills/_jutsu/swiftui-motion/SKILL.md ·
https://www.mefjudev.com/blog/swiftui-animations
Practical tuning: button press response .2/damping .7; sheet .5/.9; pop .3/.6;
general replacement for easeInOut: .4/.8. Source:
https://www.mefjudev.com/blog/swiftui-animations
Ease curves still exist for fades: easeInOut cubic-bezier(.42,0,.58,1), default
length .35s. Source: https://obelisk.club/tools/swiftui-animation-curves

### 12.2 Feather motion tokens [Derived]

Use a tiny spring integrator in JS for dock magnification, launcher, panel
morphs and knob slides (interruptible, velocity-aware — the real Apple feel);
CSS transitions only for fades/colour:
```css
--spring-snappy: cubic-bezier(.22, 1.2, .36, 1);   /* approx, prefer JS spring */
--dur-fast: 180ms; --dur-med: 320ms; --dur-slow: 500ms;
--ease-out: cubic-bezier(.22, 1, .36, 1);
--ease-inout: cubic-bezier(.42, 0, .58, 1);
```
JS spring defaults: stiffness/damping from response/damping —
`stiffness = (2π/response)²`, `damping = 2·ζ·√stiffness` (mass 1); e.g.
snappy ≈ stiffness 158, damping 21.4. Formula source:
https://obelisk.club/tools/swiftui-animation-curves
Rules: animate transform/opacity only; menus/popovers **morph out of the
control that opened them** (transform-origin at anchor, scale .9→1 + fade);
window open scale .96→1; dock icons lift on hover; nothing moves >~24px
except sheets/panels; stagger list entrance ≤30ms/item, max ~6 items.

### 12.3 Accessibility counterparts [Apple]

- **Reduce Transparency**: glass → solid backgrounds. **Increase Contrast**:
  darker borders/backgrounds. **Reduce Motion**: zoom/scale → cross-fades.
  iOS 26.1+ Clear/Tinted glass choice; iOS 27 a continuous translucency slider
  (midpoint = default). Sources: https://www.macrumors.com/how-to/ios-27-tone-down-liquid-glass-transparency/ ·
  https://www.idownloadblog.com/2025/06/13/disable-liquid-glass-apple-devices/
- Feather: ship a "Glass: Clear / Tinted / Solid" setting + honour
  `prefers-reduced-motion` / `prefers-reduced-transparency` — premium *and*
  genuinely useful for a child laptop (readability, battery, old GPU).

---

## 13. Copy-paste token block (Feather macOS Glass / iOS themes)

```css
:root, [data-theme="glass-light"] {
  --blue:#0088FF; --green:#34C759; --red:#FF383C; --orange:#FF8D28;
  --yellow:#FFCC00; --pink:#FF2D55; --purple:#CB30E0; --indigo:#6155F5;
  --teal:#00C3D0; --cyan:#00C0E8; --mint:#00C8B3; --brown:#AC7F5E; --gray:#8E8E93;
  --label:#000; --label-2:rgba(60,60,67,.6); --label-3:rgba(60,60,67,.3);
  --label-4:rgba(60,60,67,.18);
  --separator:rgba(60,60,67,.29); --separator-opaque:#C6C6C8;
  --bg:#FFF; --bg-2:#F2F2F7; --bg-3:#FFF;
  --grouped-bg:#F2F2F7; --grouped-card:#FFF; --grouped-card-2:#F2F2F7;
  --fill:rgba(120,120,128,.20); --fill-2:rgba(120,120,128,.16);
  --fill-3:rgba(118,118,128,.12); --fill-4:rgba(116,116,128,.08);
  --glass-bg:linear-gradient(135deg,rgba(255,255,255,.65),rgba(255,255,255,.45));
  --glass-border:rgba(255,255,255,.6);
  --glass-blur:blur(20px) saturate(170%);
  --vibrant-1:rgba(0,0,0,.85); --vibrant-2:rgba(0,0,0,.55); --vibrant-3:rgba(0,0,0,.30);
  --hairline:inset 0 0 0 .5px rgba(0,0,0,.10);
  --shadow-popover:0 8px 24px rgba(0,0,0,.22);
  --shadow-window:0 16px 48px rgba(0,0,0,.35),0 0 0 1px rgba(0,0,0,.23);
}
[data-theme="glass-dark"] {
  --blue:#0091FF; --green:#30D158; --red:#FF4245; --orange:#FF9230;
  --yellow:#FFD600; --pink:#FF375F; --purple:#DB34F2; --indigo:#6D7CFF;
  --teal:#00D2E0; --cyan:#3CD3FE; --mint:#00DAC3; --brown:#B78A66; --gray:#8E8E93;
  --label:#FFF; --label-2:rgba(235,235,245,.6); --label-3:rgba(235,235,245,.3);
  --label-4:rgba(235,235,245,.16);
  --separator:rgba(84,84,88,.6); --separator-opaque:#38383A;
  --bg:#000; --bg-2:#1C1C1E; --bg-3:#2C2C2E;
  --grouped-bg:#000; --grouped-card:#1C1C1E; --grouped-card-2:#2C2C2E;
  --fill:rgba(120,120,128,.36); --fill-2:rgba(120,120,128,.32);
  --fill-3:rgba(118,118,128,.24); --fill-4:rgba(118,118,128,.18);
  --glass-bg:linear-gradient(135deg,rgba(255,255,255,.14),rgba(255,255,255,.06));
  --glass-border:rgba(255,255,255,.18);
  --glass-blur:blur(20px) saturate(170%);
  --vibrant-1:rgba(255,255,255,.92); --vibrant-2:rgba(255,255,255,.60);
  --vibrant-3:rgba(255,255,255,.35);
  --hairline:inset 0 0 0 .5px rgba(255,255,255,.14);
  --shadow-popover:0 8px 24px rgba(0,0,0,.45);
  --shadow-window:0 16px 48px rgba(0,0,0,.55),0 0 0 1px rgba(255,255,255,.12);
}
:root {
  --r-window:26px; --r-sheet:34px; --r-group:26px; --r-widget:26px;
  --r-popover:16px; --r-card:16px; --r-row:12px; --r-small:8px; --r-pill:999px;
  --space:4px; /* scale: 4 8 12 16 20 24 32 40 48 */
  --margin:20px; --row-min:44px; --hit:44px;
  --btn-lg:50px; --btn-md:34px; --btn-sm:28px;
  --toggle-w:51px; --toggle-h:31px; --toggle-thumb:27px; /* or 63×28 for 26-style */
  --segmented-h:32px; --slider-thumb:28px;
  --font-ui:-apple-system,BlinkMacSystemFont,"Inter","Segoe UI",Roboto,sans-serif;
}
```
Token values sourced in §3, §5.3, §6, §7. Glass gradient/blur are [Derived]
recipes from §2.2–2.3.

Type classes [Derived from §4.1]:
```css
.t-large-title{font:700 34px/41px var(--font-ui);letter-spacing:.012em}
.t-title1{font:700 28px/34px var(--font-ui);letter-spacing:.013em}
.t-title2{font:600 22px/28px var(--font-ui);letter-spacing:-.012em}
.t-title3{font:600 20px/25px var(--font-ui);letter-spacing:-.022em}
.t-headline{font:600 17px/22px var(--font-ui);letter-spacing:-.025em}
.t-body{font:400 17px/22px var(--font-ui);letter-spacing:-.025em}
.t-callout{font:400 16px/21px var(--font-ui);letter-spacing:-.019em}
.t-subhead{font:400 15px/20px var(--font-ui);letter-spacing:-.015em}
.t-footnote{font:400 13px/18px var(--font-ui);letter-spacing:-.006em}
.t-caption{font:400 12px/16px var(--font-ui)}
.t-caption2{font:400 11px/13px var(--font-ui);letter-spacing:.006em}
.t-mac-body{font:400 13px/16px var(--font-ui)} /* dense chrome */
```

---

## 14. Steal / adapt / do-not-copy

### Steal for Feather child desktop
- Two-layer discipline: glass dock + transparent/floating-pill top bar +
  glass launcher (Spotlight pattern) + glass quick-settings (Control Center
  grid) + glass notifications; opaque windows with r26 + concentric sidebar
  platter. (§2, §8)
- Capsule controls, 44px targets, spring motion, morph-from-anchor popovers.
  (§6, §10/§12)
- App icons: 22.37% continuous corner, vertical gradient + white filled glyph
  at ~55%, dark/tinted/clear variants. (§9)
- Widgets: 170-unit grid, r26, 16 padding, time-remaining ring. (§8.5)
- Semantic colour pairs + fills + vibrancy ladder; saturate(170%) glass. (§2–3)

### Steal for Parent Dashboard
- Screen Time IA verbatim in spirit: hero daily average → Day/Week segmented →
  stacked category bar chart (top-3 coloured, rest grey) → Most Used ranked
  rows → grouped inset limit cards with value+chevron rows, instant toggles,
  large title collapsing on scroll. (§11)
- Family header with child identity + status pill above controls. (§11.2)

### Adapt (Apple pattern, Feather values)
- Type: Inter/system stack, mac ramp for chrome, iOS ramp for parent hero +
  child reading. (§4)
- Icons: original layered SVG set with hierarchical/palette/variable modes.
  (§10)
- Glass intensity setting Clear/Tinted/Solid + reduced-motion/transparency.
  (§12.3)

### Do NOT copy literally
- Apple logo, SF Pro font files, SF Symbol path data, Apple app-icon artwork,
  Apple wallpapers, "Finder / Spotlight / Control Center / Screen Time /
  macOS / iOS" names in product UI, traffic-light clone if it implies macOS.
  SF is licensed for Apple-platform design only; SF Symbols must not be used
  in app icons/logos/trademarks. Sources:
  https://www.designs.directory/designs/3a2bb294-4aad-4882-a701-2dcca78ec0fd ·
  https://github.com/jpoindexter/design-and-ai-skills/blob/HEAD/design-system-skills/ios-sf-symbols-and-icons/SKILL.md
- Glass in content layer, glass-on-glass, tinted everything, pre-26 blue
  `#007AFF` in a "Tahoe" theme, circular corners on icons, easeInOut everywhere,
  drop shadows on content cards. Each is an instant slop/clone tell. (§2, §3, §5, §7, §12)

### Anti-slop audit checklist for the builder
1. Screenshot over brightest + darkest wallpaper: bar/dock/launcher text still
   ≥4.5:1? If not, add dim layer / raise glass alpha — don't add text stroke.
2. Every radius either capsule, concentric-derived, or from §5.3 table?
3. One tinted primary action per view? Symbols monochrome elsewhere?
4. Body 17 (parent/child reading) or 13 (dense chrome) — nothing at 14/16
   "web default" by accident? Tracking negative at body, positive at display?
5. Toggle 51×31 (or 63×28), segmented 32, buttons 50/34/28, rows ≥44,
   icon tiles 29 r8 — measured, not eyeballed?
6. Motion: springs with overshoot ≤ bounce .3, interruptible, reduced-motion
   fallback? Popovers morph from anchor?
7. Dark theme: depth by lightening (#000→#1C1C1E→#2C2C2E→#3A3A3C), not by
   bigger shadows? Separators `rgba(84,84,88,.6)`?
8. Icons survive 29px? Glyph ~55%, gradient subtle, no baked gloss/shadow
   inside the tile beyond §9 recipe?

---

## 15. Sources

Apple / primary:
- https://www.apple.com/newsroom/2025/06/macos-tahoe-26-makes-the-mac-more-capable-productive-and-intelligent-than-ever
- https://www.apple.com/in/os/pdf/All_New_Features_macOS_Tahoe_Sept_2025.pdf
- https://developer.apple.com/design/human-interface-guidelines/materials
- https://developer.apple.com/design/human-interface-guidelines/widgets
- https://developer.apple.com/sf-symbols/
- https://support.apple.com/en-sg/guide/mac-help/mchlf2c0c770/15.0/mac/15.0

HIG mirrors / token extractions:
- https://github.com/prisma-labs-dev/apple-skills/blob/HEAD/skills/hig/materials.md
- https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md
- https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/guidelines/foundations/typography.md
- https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/guidelines/foundations/liquid-glass.md
- https://github.com/dickwu/apple-design-skill/blob/HEAD/references/hig/liquid-glass.md
- https://github.com/dickwu/apple-design-skill/blob/HEAD/references/hig/sf-symbols.md
- https://github.com/halidsaglam/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/apple-hig-liquid-glass.md
- https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/ios-app-design.md
- https://github.com/apupsis/saglitzdesign-mcp/blob/HEAD/knowledge/design-languages/macos-app-design.md
- https://github.com/dodoxtech/ios-app-design-skills/blob/HEAD/skills/apple-hig-foundations/SKILL.md
- https://github.com/jpoindexter/design-and-ai-skills/blob/HEAD/design-system-skills/ios-sf-symbols-and-icons/SKILL.md
- https://github.com/seunghan91/ios27-design-system/blob/HEAD/skills/ios27-design/references/sf-symbols.md
- https://github.com/seunghan91/ios27-design-system/blob/main/docs/icon-spec.md
- https://sumonos.rohi-lab.org/docs/research/2026-10-18-mac-gui-design/02-hig-tahoe-golden-gate/

Measured kits / geometry / motion:
- https://skills.haythamasalama.me/skills/apple-ios-27-design/references/buttons.md
- https://skilld.dev/gh/haythamasalama/skills/apple-ios-27-design/-/references/segmented-controls.md
- https://skillmd.com/skills/danielimad/apple-hig
- https://github.com/n0rvyn/indie-toolkit/blob/HEAD/apple-dev/references/apple-hig-design-tokens.md
- https://github.com/juanlara-aidev/macos-26-design/blob/HEAD/bundle/README.md
- https://github.com/millionrust/lulo/blob/HEAD/docs/macos-parity-spec.md
- https://www.registry.directory/easedui/ui/eased-mac
- https://liquidglass.shayxo.dev/api-reference/
- https://jarx-concepts.github.io/react-native-platform-components/components/formsection
- https://github.com/srikarsunchu/anti-slop-design/blob/HEAD/references/ios-dark-grouped.md
- https://www.appetiteui.com/blog/settings-screen-design-ios-android
- https://oxy.so/developers/docs/bloom/24.5.0/control-sizing/
- https://preetsuthar.me/writing/smooth-corners
- https://cho.sh/D23F74
- https://andrewdetwiler.com/sdf/notes/squircle-is-a-shape
- https://github.com/avwohl/iospharo/blob/HEAD/.claude/skills/device-geometry.md
- https://raw.githubusercontent.com/AThevon/genjutsu/main/skills/_jutsu/swiftui-motion/SKILL.md
- https://obelisk.club/tools/swiftui-animation-curves
- https://www.mefjudev.com/blog/swiftui-animations

Colour / type / materials references:
- https://noahgilmore.com/blog/dark-mode-uicolor-compatibility
- https://applecn.vercel.app/foundations/color
- https://puppertino.com/blog/apple-system-colors-css/
- https://puppertino.com/docs/typography/
- https://github.com/yue1123/apple-hig-skills/blob/HEAD/apple-hig/references/foundations/typography.md
- https://skillmd.com/skills/phazurlabs/platform-visual-standards
- https://github.com/manavarya09/lookbook/blob/HEAD/research/languages/glassmorphism.md
- https://mcpfield.com/en/skills/liquid-glass

Product behaviour / Screen Time:
- https://www.macrumors.com/roundup/macos-26/
- https://www.macrumors.com/2025/09/15/apple-releases-macos-tahoe/
- https://www.macrumors.com/how-to/ios-reorder-resize-buttons-control-center/
- https://www.macrumors.com/how-to/ios-27-tone-down-liquid-glass-transparency/
- https://tms-outsource.com/blog/posts/how-to-check-screen-time-on-iphone/
- https://kidlookout.com/see-your-childs-screen-time-report/
- https://angularlynx.js.org/dolan/switch
- https://ui.hyuskui.com/docs/ios/switch
