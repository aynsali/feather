# FEATHER DESIGN BIBLE V2 — Ultra Premium Redesign

> Status: builder-ready design system. Supersedes v1 visual design entirely.
> User verdict on v1: **1/10, slop.** This bible exists so v2 is not.
> Themes kept, all five: **macOS Glass Dark · macOS Glass Light · Material You ·
> iOS · Feather Emerald.** Potato constraints are **lifted for design** (PC upgrade
> coming; animation/blur are toggles, §9.6). Design for beauty first.
>
> Evidence base (read these before building; this bible synthesizes, they prove):
> - `v2-slices/01-omarchy-ricing.md` — Omarchy, end-4, ML4W, JaKooLit, unixporn exemplars
> - `v2-slices/02-apple.md` — macOS Tahoe / iOS 26 Liquid Glass, HIG, Screen Time
> - `v2-slices/03-material3.md` — Material 3 Expressive, Pixel, Family Link
> - `v2-slices/04-premium-product-ui.md` — Linear/Raycast/Arc/Things/Craft/Geist/Supabase/Stripe + anti-slop catalogue
> - `v2-slices/05-iconography.md` — icon system decision, 19 app-icon recipes, ~85 glyphs
> - `v2-slices/06-colour-typography.md` — exact tokens per theme, computed contrast, type system
> - Live audit of v1 prototype (artifact inspection 2026-12-29) — §1 diagnosis quotes it.
>
> Rule: if a value below has no source or reasoning, it does not ship. Values
> marked [Apple]/[M3]/[Measured] come from the slices; [Feather] = our derived
> decision, reasoning stated.

---

## 0. The one-paragraph theory of premium (all six slices converged on this)

Premium is **discipline, not effects**: one palette with semantic roles applied to
every surface; one shape language repeated without exception; one type voice with
optical weights and a tracking curve; one icon hand (same grid, stroke, state law);
hairlines and a luminance ladder instead of borders-and-shadows everywhere; one
accent that means exactly one thing; quiet modules that hide at zero; real data at
real density; feedback under 100 ms; nothing on screen that cannot explain its job.
Omarchy, Apple, Google, Linear and the best rices all obey this grammar with
different skins. **Feather v2 = one grammar, five skins.** A theme is a *design
language* (type, icons, materials, geometry, motion, component archetypes), never
a recolor. That sentence is the whole redesign.

Two densities, one token system [04]: child surface = Things 3 / Craft / Arc
warmth (15–17px, ≥44px targets, accent-as-verb, launcher-first); Parent Dashboard
= Linear / Stripe / Geist / Screen Time (13–14px rows, hairline structure,
keyboard-first, stat-led). Same layout at different font sizes = automatic fail.

---

## 1. LEVEL 1 — Why v1 was slop (brutal, specific, source-verified)

From the live audit of the shipped prototype (screenshots + CSS inspection):

1. **Themes were recolors, not design languages.** All five themes shared identical
   layout, components, spacing, radii, Inter/JetBrains type at 11–13px, one
   Feather-style stroke-2 icon set, and theme-invariant saturated gradient app
   icons. Only hex tokens, traffic lights, Material switch geometry and card radius
   changed. "macOS / iOS / Material" were labels on one web dashboard.
2. **Pill-everything + border-everything + card-everything.** 999px pills for bar,
   buttons, segmented, chips, badges, switches, search — in macOS, iOS *and*
   Material alike. Uniform 1px border on nearly every surface; separation was
   outline-driven, not elevation/material. Radius chaos: 999 / 26 / 24 / 22 / 18 /
   16 / 10 / 9 / 8 / 7 / 6 / 5px with no system. Mixed radii is the #1 slop tell
   in ricing [01] and product UI [04].
3. **Stock aurora wallpaper + fake glass that never showed.** Radial purple/blue/
   green blobs (the default generative-UI wallpaper) under near-opaque flat slabs:
   Potato alpha .94 blur 0, no saturate, no specular edge, no inner highlight, no
   tinted shadow in any mode. Panels rendered as flat navy rectangles barely
   separated from the ground. The glass premise was invisible in the default state.
4. **Small dev-dashboard typography for a child.** Window body 13px, bar 12.5px,
   descriptions 11.5px, dock labels 9.5px, nothing display-sized, no SF-vs-Roboto
   distinction, weights up to 800. Compressed scale = hierarchy by boldness = slop.
5. **Weak, mismatched icons.** Inline Lucide-style stroke-2 paths at ad-hoc
   12–15px; app icons 40px rounded-rect (not squircle) with white glyph on 150°
   saturated gradient, identical in every theme; Firefox was a generic globe;
   glyphs reused across meanings (globe = browser + every domain; lock = sandbox +
   locked stage + lock screen); dock hover lifted one icon, no neighbour
   magnification; text-glyph window buttons (minus/fullscreen/x as characters).
6. **Duplicated web chrome.** Four chrome layers (50px prototype viewbar + 46px
   pill Waybar + tiled windows + dock + mode pill row); almost no wallpaper
   visible. Parent view = max-1160px web page: 31px H1, 5-cell status strip, 4
   identical KPI cards, identical 24px cards in two columns. Toast overlapped
   content on desktop and covered controls on mobile; native `<select>` and time
   inputs leaked through the costume.
7. **One accent doing every job.** Cyan = focus, fills, links, filenames, badges
   simultaneously. No accent/accent-fill/accent-text split; white text on raw
   system blue (3.65:1, fails AA) [06].
8. **Data viz as decoration.** 6px flat meter bars, single-arc ring (not segmented
   Screen Time style), flat timeline blocks, mono process table. No direct labels,
   no category colour identity, no honest-chart discipline [04 §8].
9. **Uniform motion.** Same overshoot spring in every theme; Potato zero-duration
   defined the first impression. No theme motion language (Apple springs vs M3
   expressive physics vs rice restraint are different feels).
10. **Feature breadth through one component kit.** Every surface converged on the
    same card/pill/row archetype, so Videos, Code roadmap, allowlists and usage
    all looked like the same settings page wearing different titles.

What v1 got right and v2 keeps as substrate: token architecture, tabular numerals,
visible focus, legible text hierarchy, honest sample-data labelling, working
behaviour (allowlist kill-switch, stage locks, launcher, workspaces).

**Anti-slop ban list (P0 = instant fail, from [04 §11] + audit):** purple-blue
gradient, gradient text, emoji icons, aurora-blob wallpaper, fake glass (translucent
grey, no saturate/specular), repeated identical cards, pastel icon tiles in
dashboard, oversized bold pill buttons, fake metrics / safety scores, glowing LIVE
dots, badge spam, AI copy voice, native form controls, Nerd Font glyphs [05],
rainbow KPI tiles, left-border callout cards, hover-scale-only feedback, dashed-box
empty states. **Cluster rule: ≥3 tells on one screen = redesign that screen.**

---

## 2. LEVEL 2 — Design principles (the grammar all five skins obey)

1. **One token file drives everything** (Omarchy's real product [01]): colour,
   type, radius, spacing, motion, icon tokens; child desktop, dashboard, lock,
   launcher, notifications all consume the same variables. No component knows a hex.
2. **Two-layer material model** [02]: opaque content underneath; glass only as the
   functional layer floating above (bar, dock, launcher, popovers, controls).
   Never glass in content, never glass-on-glass, Regular vs Clear never mixed.
3. **Luminance ladder, not colour** [06]: 5–6 surface steps, 3–6% lightness apart;
   sidebar one notch dimmer than canvas; hairlines are alpha colours, 1px;
   shadows reserved for true elevation (popover/window), tinted, layered.
4. **One accent, three tokens** [06]: `--accent` (glyphs/large), `--accent-fill`
   (button bg, AA-safe with its on-colour), `--accent-text` (small links).
   Accent = primary action + selection + focus + links. Nothing else. Semantic
   colours are label-safe steps + bright `-dot` variants + tint containers.
5. **One shape language per theme, concentric nesting** [02][03][04]: inner radius
   = outer radius − gap, always. Continuous (G2) corners in Apple skins; M3 corner
   scale + morph-as-state in Material You; no radius freelancing.
6. **One icon hand** [05]: Phosphor geometry, frozen subset, inline SVG, state law
   outline=resting / Fill=active, duotone only where specified. §5 is law.
7. **Typography does hierarchy** [06]: weights 400/500/600 (dashboard 400/510/590),
   never 700/800 in chrome, never 300; tracking tightens with size; tabular
   numerals wherever numbers align/change/compare; mono only for identity data.
8. **Quiet by default** [01]: modules hide at zero; accent means one thing;
   wallpaper is a theme input with an engineered quiet zone, not decoration.
9. **Feedback <100 ms, motion is physics per theme** [02][03][04]: Apple springs,
   M3 expressive springs (child) / standard (parent), rice restraint durations at
   55–65%. Press = scale .98 in 90–160 ms; hover = surface step, never scale-only.
10. **Honest data or delete it** [04]: ring only for part-to-whole, sorted
    horizontal bars, direct labels, zero baseline, no invented scores, sample data
    labelled. Blocked/allowed never red-vs-green alone (icon + word + position).

### 2.1 Per-theme identity (what must differ beyond hex)

| | Glass Dark | Glass Light | Material You | iOS | Feather Emerald |
|---|---|---|---|---|---|
| Feeling | pro night desktop | calm daytime pro | child's own, expressive | Settings-app legibility | signature, gilded forest |
| Canvas | `#101014` blue-neutral | `#F5F5F7` pearl | tinted tonal `#F8F7FF` (seed-generated) | grouped `#F2F2F7`, white cards | `#06231C` green-black, cream text |
| Type | Inter, SF scale | Inter, SF scale | Roboto Flex, M3 roles | Inter, iOS ramp, black labels | Inter, gold-rationed display |
| Geometry | continuous r26 window, capsule controls | same, light materials | M3 scale 0/4/8/12/16/20/28, morphing | grouped card r26, inset lists | continuous, gold hairline detail |
| Icons | Phosphor, light glyphs on glass | Phosphor, ink glyphs | Phosphor Rounded feel, Fill=selected | filled category tiles, chevrons | duotone mint/gold accents |
| Motion | Apple springs .5/.85 | Apple springs | M3 expressive springs | Apple springs, large-title collapse | slower, stately springs |
| Dashboard mode | Linear-dark density | Geist-light density | Family Link IA | Screen Time grouped lists | brand hero + Linear density |

Full exact tokens per theme: §4 (summary) + [06 §3–7] (complete tables with
computed contrast — builder copies from there, not from memory).

---

## 3. Research findings that change the build (top steals)

**Omarchy/ricing [01]:** premium = discipline (one palette everywhere, one shape
language, one font/icon system, quiet modules, wallpaper as input). Omarchy v4 =
one Quickshell shell + visual theme/background pickers + unified search — copy the
one-shell/one-token architecture and visual pickers, not 26px/12px mono density
(parent-only). end-4: tonal surfaces + dynamic colour, dynamic-island centre pill
(→ time-left / parent-message pill), overview=launcher. ML4W glass recipe: radial
gradient + inner top highlight + blur + tinted border. arch-melon: single accent
with strict semantics, pills *or* squares consistently, animations at 60% duration.
Archcraft proves premium without blur (Potato fallback test).

**Apple [02]:** Liquid Glass two-layer rule; glass CSS `blur(20px) saturate(170%)`
+ specular inset; 26-gen colours (blue `#0088FF/#0091FF`); body is 17pt not 16;
continuous corner footprint 1.52866×r; window r26, sheet r34, grouped card r26;
toggle 51×31 (iOS 26: 63×28 glass lens); Spotlight 642×59 at ~23% height;
Control Center 67px circles; Screen Time IA = hero average → Day/Week segmented →
stacked bars → Most Used rows → grouped limit cards (**anti-KPI-grid**); springs
snappy .5/.85, bouncy .5/.7, smooth .5/1.0. Never ship SF font/Symbol assets.

**Material 3 Expressive [03]:** generative system (seed → HCT → tonal palettes →
roles), surface-container ladder, shape morph-as-state, switch 52×32 handle
16→24→28, expressive slider, segmented lists 56/72/88 with 2dp gaps, state layers
hover 8 / focus 10 / pressed 10 / dragged 16, expressive springs fast .6/800
default .8/380 slow .8/200 (child) vs standard .9/* (parent), Family Link IA:
hero total + progress to limit → Day/Week/Month group → per-app list → detail with
limit slider. Avoid default purple `#6750A4` and Pixel phone cosplay on desktop.

**Premium product UI [04]:** Linear ladder `#08090A→#191A1B`, hairlines white
5–8%, Inter 400/510/590, 13px rows, 32px controls r6, icons 16px/1.5 stroke;
Geist shadow-as-border + concentric radii; Raycast launcher speed + action panel;
Things 3 accent in exactly 3 places; Craft borderless blocks (card = enterable
place only); Supabase charcoal + one emerald pulse (already user-approved);
Stripe five numbers, monochrome sparklines. Two densities, one token system.

**Iconography [05]:** §5. Phosphor geometry frozen subset; weight-by-size matrix;
state law; Tier A saturated squircle dock tiles vs Tier B tinted dashboard tiles
(rainbow dock correct, rainbow dashboard slop); Nerd Fonts hard-banned.

**Colour/type [06]:** accent split (white on `#0A84FF` = 3.65:1 ⚠️ → fill
`#0066D6` 5.42:1); computed contrast for every token; chart hue order fixed across
themes; Material seed Feather indigo `#4A5FD9`; Emerald gold `#D4AF37` rationed,
dark text on gold 8.54:1, white-on-gold never; Inter primary, Roboto Flex for
Material You, JetBrains Mono terminal; child body 17px, dashboard rows 13px.


---

## 4. Colour tokens (exact core values; full tables in [06 §3–7])

Token names are semantic and shared (§2.1 of [06]): `--bg-base/grouped/elevated/
container/container-high/container-highest/inset`, `--glass-sidebar/toolbar/
popover` (+ `--glass-blur/--glass-saturate`), `--hairline/-strong`,
`--fill-hover/pressed/selected`, `--text-primary/secondary/tertiary/disabled`,
`--accent/-fill/-fill-hover/-text`, `--on-accent`, `--accent-container/on`,
`--success/warning/danger/info` (+ `-dot`, `-container`), `--chart-1…8`,
`--focus-ring`, `--selection-bg/text`, `--wallpaper`, `--shadow-card/popover`.
Components reference only these names. Builder copies complete per-theme blocks
from [06]; the identity-defining values are:

**Glass Dark:** base `#101014`, grouped `#17171C`, card `#1C1C21`, container
`#222228`, high `#2A2A32`, highest `#33333D`, inset `#0B0B0F`; glass sidebar
`rgba(23,23,28,.72)` blur28 sat180, toolbar `rgba(16,16,20,.68)`, popover
`rgba(42,42,50,.84)` blur32; hairline `rgba(255,255,255,.09)`, strong `.16`;
text `#F5F5F7 / #B8B8C0 / #8E8E99`; accent `#0A84FF`, fill `#0066D6`, fill-hover
`#0071E3`, accent-text `#409CFF`; success `#30D158`, warning `#FFD60A`, danger
label `#FF6961` dot `#FF453A`, info `#64D2FF`. Wallpaper: indigo night, glow
top-right, quiet bottom (exact CSS in [06 §3]) + 3% grain.

**Glass Light:** base `#F5F5F7`, grouped `#ECECF0`, card `#FFFFFF`, container
`#F5F5F7`, high `#EDEDF1`, inset `#F0F0F4`; glass sidebar
`rgba(246,246,248,.72)` blur28 sat180, toolbar `rgba(251,251,253,.72)`, popover
`rgba(255,255,255,.84)` blur32; hairline `rgba(0,0,0,.09)`, strong `.16`; text
`#1D1D1F / #5F5F66 / #86868B` (tertiary ⚠️ 3.33:1, non-essential only); accent
`#0071E3`, fill `#0066D6`, accent-text `#0066D6`; semantic labels `#1F7A33 /
#9A5B00 / #C81E1E / #0066D6` with bright dots `#34C759 / #FF9F0A / #FF3B30 /
#32ADE6` (dots never labels). Wallpaper: pearl dawn, colour at edges [06 §4].

**Material You:** generated, seed Feather indigo `#4A5FD9` (dynamic-colour contract
+ guardrails in [06 §5.1] / [03 §1]; semantics + chart order never regenerate).
Default-seed light: base `#F8F7FF`, grouped `#F0EEFA`, card `#FFFFFF`, container
`#ECE9F7`, high `#E4E0F2`, highest `#DAD4EC`, inset `#E9E6F5`; glass high-opacity
tonal `rgba(240,238,250,.88)` blur20 sat140 (no Apple cosplay); hairline solid
`#C9C4D6` (outline-variant), strong `#79747E`; text `#1B1B21 / #49454F /
#6B6774`; accent=fill=text `#4A5FD9` (white on it 5.34:1), container `#DEE3FF`
on `#101B5C`; secondary `#5B5D72`, tertiary `#8A4A9E`; error `#BA1A1A` container
`#FFDAD6`. State layers: hover 8% / focus 10% / pressed 10% / dragged 16% [03].

**iOS:** grouped `#F2F2F7`, card `#FFFFFF`, container `#F2F2F7`, high `#E5E5EA`,
highest `#D1D1D6`; glass sidebar `rgba(242,242,247,.84)` blur24 sat180, toolbar
`rgba(249,249,249,.82)`, popover `rgba(255,255,255,.88)` blur28; hairline
`rgba(60,60,67,.18)` **inset from leading edge** in lists, strong `#C6C6C8`;
text `#000000 / #5A5A5E / #8A8A8E` (tertiary ⚠️ timestamps/chevrons only);
accent `#007AFF` (large/icon only), fill `#0071E3`, accent-text `#0066D6`;
switch green `#34C759`. Category hues for tiles/chips in [06 §6]. Wallpaper:
blue→violet→pink mesh, centre-calm.

**Feather Emerald:** base `#06231C`, grouped `#082A21`, card `#0B2F26`, container
`#0E362B`, high `#124033`, highest `#174A3B`, inset `#041A14`; glass sidebar
`rgba(8,42,33,.72)` blur28 sat160, popover `rgba(16,58,46,.88)` blur32 + gold
edge; hairline cream `rgba(241,237,226,.10)`, **gold hairline
`rgba(212,175,55,.22)` detail only**, strong gold `.36`; text cream `#F1EDE2 /
#B9C8BE / #8FA99A`; gold accent/fill `#D4AF37`, hover `#E3C04D`, on-accent
near-black `#1D1606` (white-on-gold banned); mint `--accent-2 #3ECF8E` for
toggles-on/progress/Code; success `#4ADE80`, warning `#FFB86B` (≠ gold), danger
`#FB7185`, info `#7DD3FC`. Wallpaper: deep emerald + gold glow alpha ≤.34 [06 §7].
Strongest contrast theme; every token passes.

**Charts:** fixed hue order across themes (1 blue/indigo/mint, 2 orange, 3 green,
4 violet, 5 amber/gold, 6 cyan, 7 pink, 8 slate), exact per-theme hex + computed
ratios in [06 §7.1]. Direct-label every series; ≤5 visible by default; gridlines
hairline; area fills 18% alpha + 2px line, honest step-area, no smoothing lies.

**Glass recipe (all themes):** tint + `backdrop-filter: blur(var) saturate(var)`
+ 1px alpha hairline + inner top highlight `inset 0 1px 0 rgba(255,255,255,.08)`
dark / specular crescent on tiles. The highlight sells glass; without it you have
a translucent grey rectangle [02][06]. Reduce-Transparency / animations-off
toggle raises glass opacity to .92–.96 solid (see §9.6) — design must survive it.

---

## 5. ICONOGRAPHY — law (full spec [05]; this section is binding)

**One system: Phosphor geometry, frozen subset, inline SVG only.** 256 viewBox,
24-unit optical model (20-unit live area, Material keylines), Regular ≈1.5px
stroke at 24px, round caps/joins. Thin banned. Lucide rejected (outline-only,
2px blunt, shadcn-default slop signal), Material Symbols font rejected (identity +
FOUT), SF Symbols principles stolen, assets never used, **Nerd Fonts hard-banned**.

**Weight-by-size matrix** (replaces stroke slider): Bold at 14–16px bar, Regular
18–24px, Light/Duotone 32–48px, one step lighter on dark. Size tokens only:
14/16/18/20/24/32/48 + tiles 48–72. Targets ≥40px child / ≥44px primary.

**State law (Apple+Fluent+Material unanimous):** outline = resting, **Fill =
active/selected**; colour/pill alone never signals selection. Fill forbidden on
momentary verbs (plus/trash/send/download). **Duotone** (secondary 20%, 28% dark)
= dashboard feature tiles/empty states ≥20px only; banned in bar/sidebar/buttons.

**Tier A app tiles (dock/launcher, child):** squircle 22.4% radius superellipse,
165° 3-stop gradient darkening ~20% L, white filled glyph 54–58% of tile,
specular crescent white .20 top 35%, 1px inner top highlight, glyph drop shadow,
1.5% downward optical shift (play triangle +right/down), safe zone ⌀62%.
**Tier B dashboard tiles:** same glyph, 44px tinted squircle r13, pale tint bg +
saturated duotone glyph, no specular/gradient. Rainbow dock correct; rainbow
dashboard slop.

**19 recipes (gradient stops exact; glyph construction in [05 §6.3]):**
Browser `#38BDF8→#2563EB→#1E40AF` compass red needle · Code
`#8B5CF6→#7C3AED→#4C1D95` `</>` · Videos `#FB7185→#E11D48→#881337` play ·
Files `#FCD34D→#F59E0B→#B45309` two-opacity folder · Music
`#F472B6→#DB2777→#831843` beamed notes · Photos pale tile 8-petal spectrum (only
multicolour tile) · Settings `#94A3B8→#64748B→#334155` 8-tooth gear hub cutout ·
Terminal `#1F2937→#111827→#030712` green `>_` · Arduino
`#2DD4BF→#0D9488→#134E4A` infinity +/− cutouts · Python
`#1E40AF→#1E3A8A→#172554` blue/yellow interlock (abstract, not logo artwork) ·
Linux warm charcoal `#44403C→#292524→#0C0A09` geometric penguin, amber beak, no
clip-art Tux · WiFi cyan arcs · Lock indigo padlock · Message green bubble ·
Clock pale 10:10 hands red second hand (Calendar red variant for schedule; never
both in one row) · Shield emerald check cutout (dashboard hero) · Chart indigo
bars · Parent deep orange person · Child device sky laptop. Tier B tint hexes in
[05 §6.3]. Tile states: running dot, blocked = desaturate + lock badge, time-up
clock badge, approval dot.

**Glyph subset:** ~85 frozen glyphs in [05 §7] (navigation, media, system bar,
parent safety, coding) each with resting→active weight, size context, optical
nudge. Builder implements exactly these; new glyph = design review. Sprite
`<symbol>` + `currentColor`, aria rules, ≤60KB, 3 allowed icon animations only
[05 §8]. Semantic colour: status only, never decoration; trash neutral until
hover; one semantic glyph per row. Icon+label pairing by cap-height [05 §5.4].

---

## 6. Typography (full system [06 §8])

Faces: **Inter** primary (Glass/Emerald/dashboard; self-host variable WOFF2,
opsz auto), **Roboto Flex** Material You, **JetBrains Mono** terminal/Code,
Geist optional dashboard display, Noto fallback (Bengali/Arabic/CJK), SF/Google
Sans reference-only, never bundled. Child surfaces may use Inter `cv11`
single-storey a (test first); dashboard keeps double-storey.

**Child scale:** Display XL 56/60 600 −.035em (lock clock tabular) · Display
40/44 600 · Large Title 34/41 700 · Title1 28/34 700 · Title2 22/28 600 ·
Title3 20/25 600 · Headline 17/22 600 · **Body 17/24 400** · Callout 16/22 ·
Subhead 15/20 · Footnote 13/18 (min essential) · Caption 12/16 500 · Mono 14/21.
Body never <15px child; sentence case; ALL-CAPS only 11–12px eyebrows +.06em.

**Parent scale:** Stat hero 40/44 560 tabular, unit 45–55% size secondary ·
Display 32/38 590 · Title1 24/30 590 · Title2 20/26 590 · Title3 16/22 590 ·
Headline 14/20 510 · Body 14/21 400 · Rows 13/19 (510 names) · Secondary
12.5/18 · Eyebrow 11/15 600 uppercase +.06em · Mono 12.5/18. Weights 400/510/590
only. Material You maps roles per [06 §8.3], Roboto Flex, never bold display.

Tracking curve: ≥40px −.03…−.04em · 28–34 −.02 · 20–24 −.015 · 16–17 −.01 ·
13–15 −.01…0 · caption 0…+.01 · eyebrow +.06. Tabular numerals everywhere numbers
align/change/compare; slashed zero in IDs/PIN/terminal, not stat heroes; durations
"2h 14m" stats, words+number for child ("45 minutes left"). OpenType CSS in
[06 §8.6]. Text-size step 100/112/125% must survive without essential truncation.

---

## 7. Geometry, spacing, elevation, motion

**Spacing:** 4pt grid only — 4/8/12/16/20/24/32/40/48/64 [04]. No ad-hoc values.
**Radius per theme:** Apple skins continuous corners (footprint 1.52866×r, CSS
`corner-shape: superellipse(1.8)` fallback ×1.575 radius [02]): window 26, sheet
34, grouped card 26, widget 22–28, popover 16, capsule buttons, dock tile
squircle 22.4%. Material You M3 scale 0/4/8/12/16/20/28/32/48/full + morph-as-
state (press squaring, selected list corner 4→16) [03]. Emerald = Apple geometry
+ gold hairline. **Concentric rule:** inner = outer − gap, audited visually.
**Elevation:** 5 materials max (Geist model [04]): base / card (hairline + whisper
shadow) / popover / dialog / toast; dark depth by lightening, not shadow [02];
tinted shadows in Material/Emerald. Shadow-as-border where appropriate.
**States:** hover = surface step or state layer (M3 8%), press = scale .98 +
10% layer 90–160ms, focus = 2px ring + 2px gap (M3 components 3px), selected =
Fill icon + tint + label weight, disabled = tertiary + reason text never disabled.
**Motion:** Apple springs snappy response .5 damping .85 / bouncy .5/.7 / smooth
.5/1.0, interactive .15/.86 [02]; M3 expressive springs child, standard parent
[03 §7]; rice durations at 55–65% (child open 300ms/close 160ms, parent
160–220ms no overshoot) [01]; legacy easing fallback emphasized-decelerate
`cubic-bezier(.05,.7,.1,1)` enter, accelerate `(.3,0,.8,.15)` exit. Animate
transform/opacity only. Morph-from-anchor popovers/launcher. Reduced-motion +
animations-off toggle = instant state changes, design must not depend on motion.


---

## 8. LEVEL 3 — Component spec

Every component: size, spacing, icon (§5 glyph + weight), states, motion.
Theme differences noted only where they exist; otherwise token swap only.
**No duplicated web chrome:** prototype view-switcher/theme picker must be a
discreet floating control outside the desktop fiction (small glass pill, bottom-
corner, collapsible), never a 50px bar eating the scene. Sample-data label =
one quiet caption, not a badge on every card.

### 8.1 Child desktop

**Wallpaper:** engineered gradient per theme [06] with quiet zones (dark/calm
behind bar top + dock bottom), 3% grain, glow off-centre. Wallpaper is visible:
desktop composition must leave ≥35% wallpaper breathing room in default state
(widgets + dock + bar, windows open on demand — not a wall of tiles). Theme/
wallpaper picker = visual carousel with live preview (Omarchy v4 steal [01]),
parent-approved set only.

**Top bar:** floating glass islands, not a full-width slab (Andromeda recipe
[01]: float 10px, radius 14–20, tint alpha .68–.82, hairline, specular top edge).
Height 36–40px child (not Omarchy 26px mono density). Left island: workspace
names Home/Learn/Create/Watch as text+pill, selected = Fill icon + accent tint,
16px Bold glyphs. Centre island: dynamic-island pill [01 end-4] — clock normally,
morphs to time-left / parent message / now-playing. Right island: wifi, volume,
battery (16px Bold, tabular %), avatar/lock. Modules hide at zero. Hover = fill
step; press scale .98. Material You: tonal bar, no glass cosplay, M3 state layers.

**Dock:** floating glass, Tier A tiles 56px (48 compact), gap 10, padding 10,
radius 26 continuous, running dot 4px under tile, labels on hover tooltip only
(never always-on 9.5px labels), neighbour magnification spring (scale to 1.25
centre, 1.12 neighbours, transform-origin bottom), blocked app = desaturated +
lock badge, time-up = clock badge. Separator hairline before Trash/Settings
group. iOS theme: dock tiles + grouped home widgets; Emerald: gold hairline edge.

**Launcher (Spotlight/Raycast/Walker hybrid):** 640px wide, top at ~23% height,
glass popover material, search field 56px pill with 20px search glyph, category
pills (All/Apps/Videos/Code), results = 56px rows Tier B tile + name 17px +
subtitle 13px secondary + shortcut keycap right, selected row = accent tint +
Fill glyph, allowlist-only results (blocked apps absent, not greyed), Enter opens,
Esc closes with morph-back to dock/bar anchor. Footer hint row 12px tertiary.
Material You: search bar 56 full-radius, tonal surface, expressive morph on open.

**Windows:** continuous r26 (Material 28→16 morph), opaque content, title bar
44px: Apple skins centred title 15px 600 + traffic lights 13px
`#FF5F57/#FEBC2E/#28C840` glyphs on hover; Material/Emerald left Tier B chip +
title + 32px icon buttons (Phosphor glyphs, never text characters). Focused =
keyline + deeper shadow + title primary; unfocused = title secondary, content
NOT dimmed by opacity (v1 .88 opacity = muddy). Gaps 12, outer 16. Open/close:
spring scale .96→1 + fade, transform-origin from dock icon. Layouts
Dwindle/Master/Columns keep behaviour, restyled chrome.

**Widgets (home):** Apple unit grid 170 / 364×170 / 364×382, margin 16 [02]:
clock+date, time-left ring (segmented, direct-labelled), next schedule event,
video continue-watching, Code streak/stage progress, weather only if real data.
Widget = glass regular material, Title3 heading + duotone glyph, one job each.
No widget = same card repeated; each archetype visually distinct [04].

**Control centre:** 67px circles / 149×67 pills, gap 15 [02] (WiFi picker —
child may join any WiFi, connect-only — volume/brightness sliders, focus/bedtime
state, lock). Sliders: Apple thumb 28 track 4; Material expressive slider spec
[03 §6.3] in Material You.

**Notifications/toasts:** Sonner bar [04]: 356px, 13–15px, glass thick material,
Tier B icon, title+body, action + Undo where reversible, stack max 3, 4s,
never overlaps dock/controls (safe-area aware), parent message = distinct
accent-container treatment with Parent glyph.

**Videos app:** poster cards 16:9, radius 16 concentric, real poster art or
generated gradient+title (never stock gradient + generic play glyph repeated),
category chips, resume progress bar 4px accent on poster bottom, title 17px 600,
meta 13px secondary (duration tabular), offline badge (download glyph Fill),
watch-time shown to parent only. Player: minimal chrome, big play/pause 64px
glass circle, scrubber with buffered state, speed/subtitle icon buttons 20px.

**Code app:** stage roadmap as path, not card grid: 4 stages Python → Linux →
Arduino → Projects, connected track, current stage accent ring + Fill glyph,
locked = lock badge + preview-only, progress % tabular. Editor: JetBrains Mono
14/1.5, theme-matched syntax (Catppuccin/Tokyo Night lineage [06 §1.3]), line
numbers tertiary, Run button accent-fill pill with play Fill glyph. Sandbox
terminal: inset well `--bg-inset`, mono 14, network-off shield badge, Arduino
panel: board indicator (USB glyph + `/dev/ttyACM0` mono), Compile/Upload buttons,
serial monitor inset with timestamp tertiary. Starter project cards distinct per
stage (Tier B tile + title + difficulty dots + time estimate).

**Lock screen:** wallpaper dimmed 35%, clock Display XL tabular cream/white,
date Title2, parent message card glass, unlock = PIN dots / password field
capsule, emergency/parent-contact action. No notifications content preview.

### 8.2 Parent Dashboard

**IA = Screen Time × Family Link, not KPI grid** [02 §11][03 §9]: hero daily
total (Stat hero 40px tabular + progress to limit) → Day/Week/Month segmented →
stacked category bars (top-3 coloured, rest grey, direct labels) → Most Used
ranked rows (Tier B tile, name, bar, duration tabular, limit state) → grouped
inset sections for controls. Sidebar (desktop) dimmer than canvas, 13px rows
32–36px, Fill icon = selected section; phone = bottom nav / grouped list.
Large title collapsing on scroll (iOS) / Display 32 (Glass) / M3 headline
(Material). Keyboard: Cmd-K command palette 640px [04], shortcuts printed in menus.

**Device status:** one hero row, not 5-cell strip: Child-device Tier B tile,
name Headline, status dot + "Online via Tailscale" secondary, wifi/battery/
focused-app as quiet meta with 16px glyphs; actions Lock / Message / SSH as
secondary buttons with glyphs (lock, message, terminal), primary action only
where one exists. Offline state designed (last-seen, rules still enforced note).

**Usage:** segmented ring only for part-to-whole (categories), sorted horizontal
bars per app (value labels tabular right), day timeline 48px with allowed-hours
band + lock zones hatched + now marker, week stacked bars. Chart tokens §4,
direct labels, zero baseline, tooltips on container-highest. Empty day = designed
empty state (duotone glyph + one sentence + action), never dashed box.

**Allowlist rows (apps):** 56px rows (72 with limit detail), Tier B tile 44,
name 14px 510, meta 12.5 secondary (used today / limit), toggle right
(Apple 51×31 green / Material 52×32 handle morph / Emerald mint), limit stepper
or expressive slider with visible value, swipe/hover actions (kill now = stop
glyph, danger only on hover/confirm). Off state: row content secondary, tile
desaturated, "Off — cannot open" meta. Add-app = search + list, not free text.

**Website allowlist:** domain rows with globe glyph (distinct from Browser tile),
visits + minutes tabular, allowed/blocked badge (icon+word), blocked attempts
section with danger-container tint, add-domain field with validation state,
block-all explainer one line. Per-site limit tracked-not-enforced labelled honestly.

**Schedule:** week grid / day timeline editor, school + bedtime grouped cards,
time fields custom (never native time input), toggle instant + obvious, next
lock countdown meta. Captive-portal temporary mode as explicit timed action.

**Video library:** storage meter (honest GB tabular), video rows poster thumb
64×36 r8 + title + duration + watch time + sync state glyph (check/sync/download),
Send video primary action with progress, remove with Undo toast. Sync source
rsync/Taildrop labelled plainly.

**Coding stages:** 4 stage rows with stage glyph (Python/Linux/Arduino/Projects
tiles Tier B), unlock toggle, daily limit stepper, progress bar + last project
meta, package-approval requests as actionable rows (approve/deny). Locking
Arduino notes USB/arduino-cli removal in meta text.

**Settings/theme:** visual theme picker cards with live mini-preview (Omarchy
carousel steal), animations/blur toggles (§9.6), text-size step, reduce
transparency. Settings = grouped inset lists (iOS) / segmented lists (Material) /
Linear rows (Glass/Emerald) — archetype differs per theme, IA identical.

### 8.3 States & micro-interactions (every interactive element)

Hover: fill/state-layer step ≤100ms, no layout shift. Press: scale .98 +
pressed layer. Focus-visible: 2px ring + 2px gap, always. Selected: Fill icon +
tint + weight. Disabled: tertiary + reason. Loading: M3 morphing indicator
(Material) / spinner 20px (Apple) / skeleton with surface steps (dashboard lists,
never shimmer-gradient slop). Success: check glyph draw-in 200ms + toast Undo.
Error: danger container + icon + plain sentence + retry. Destructive: confirm
sheet/dialog r28/34, danger fill button, cancel default focus.

---

## 9. Build order + performance toggles

1. Token layer (all 5 themes, §4 + [06]) + type + icon sprite (§5) — nothing
   visual before this exists. 2. Child desktop chrome (bar/dock/launcher/windows/
   widgets) in Glass Dark + Emerald first (identity themes), then Light/iOS/
   Material archetype differences. 3. Videos + Code. 4. Parent Dashboard IA
   rebuild (Screen Time pattern). 5. Motion pass per theme. 6. Battle tests §10,
   fix, re-test. **9.6 Toggles:** Animations on/off, Blur/glass on/off
   (off = glass opacity .94 solid + no backdrop-filter, specular kept), Reduce
   transparency, Text size 100/112/125%. Default: animations ON, blur ON (user:
   design first, upgrade coming); Potato preset = both off, one tap.

---

## 10. 7x CRITICAL BATTLE TEST plan (run after build, before delivery)

Each lens: independent critic agent, screenshot evidence desktop+phone, every
theme, pass/fail criteria. Any P0 tell (§1 ban list) = fail regardless of lens.
Fix → re-run failed lens + one random other lens. User sees it only after 7/7 pass.

1. **Apple HIG purist** — Attacks: glass in content/glass-on-glass, non-continuous
   corners, concentricity breaks, toggle/segmented/slider geometry, grouped-list
   insets, large-title behaviour, SF-asset leakage. Pass: two-layer model holds,
   radii from §7 only, controls match [02 §6] ±1px, Screen Time IA recognisable.
2. **Material 3 purist** — Attacks: static palette instead of generated roles,
   surface-container ladder misuse, state-layer opacities, switch/slider/segmented
   dimensions, shape morph absence, Roboto Flex absence, default-purple leakage.
   Pass: seed change regenerates correctly, specs match [03 §6], expressive motion.
3. **Omarchy ricer** — Attacks: mixed radii, accent meaning >1 thing, noisy
   modules, wallpaper fighting chrome, mono-density cosplay, launcher weakness,
   theme picker not visual. Pass: one shape language per theme, quiet modules,
   wallpaper quiet zones, unified search, arch-melon discipline test.
4. **Typography critic** — Attacks: weight 700/800 chrome, tracking curve breaks,
   non-tabular numbers, child text <15px, dashboard rows ≠13px, ALL-CAPS abuse,
   font fallback rendering, 125% text-size truncation. Pass: §6 scales exact,
   tabular everywhere required, hierarchy without boldness.
5. **Icon critic** — Attacks: mixed sets/strokes, outline/Fill state violations,
   duotone misuse, glyph reuse across meanings, optical misalignment (play
   triangle, chevrons), Tier A/B confusion, Nerd Font/emoji leakage, tile
   gradient/specular deviations. Pass: contact-sheet + dock-sheet + grayscale +
   state audits [05 §9] all clean, 19 recipes exact.
6. **Colour/contrast critic** — Attacks: token freelancing (hex in components),
   accent overuse, white-on-raw-blue, semantic label/dot confusion, chart hue
   drift across themes, glass text over brightest wallpaper stop, gold overuse
   in Emerald. Pass: computed contrast table [06] holds on screenshots, one
   accent job, chart identity stable.
7. **Child-usability + parent-density critic** — Attacks: child targets <44px,
   essential text <13px, unclear lock/limit states, dashboard KPI-grid relapse,
   fake metrics, toast overlap, native inputs, empty states, keyboard traps,
   sample-data labelling gaps. Pass: child tasks (open app, find video, run code)
   obvious at glance; parent tasks (kill app, set limit, unlock stage) ≤3 taps;
   density split (§0) visibly real.

Scoring: each lens 0–3 per screen/theme/state [04 §12.4]; delivery bar = no 0s,
median ≥2.5, user-facing summary names remaining weaknesses honestly.

---

## 11. Sources index (full lists in slices)

Omarchy/ricing: github.com/omacom/omarchy, shadowgraph.io/typing-words/arch-melon,
deepwiki ML4W waybar, end-4 illogical-impulse, Andromeda rice [01].
Apple: developer.apple.com HIG (materials, SF Symbols, widgets), Newsroom Tahoe,
Support Screen Time, measured UI-kit extractions [02].
Material: m3.material.io (colour, shape, switch, icons, motion), Android 16 QPR1,
Family Link/Digital Wellbeing patterns [03].
Product UI: Linear/Geist/Raycast/Arc/Things/Craft/Supabase/Stripe teardowns,
anti-slop catalogues, Sonner, Tufte chart rules [04].
Icons: SF Symbols HIG, Material Symbols axes, Phosphor, Fluent iconography,
macOS app-icon grid, optical alignment research [05].
Colour/type: Apple semantic colours, M3 HCT, Catppuccin/Tokyo Night/Nord/Gruvbox/
Rosé Pine palettes, Inter/Roboto Flex/JetBrains Mono, WCAG + Okabe–Ito [06].
V1 diagnosis: live artifact inspection, 2026-12-29 (screenshots + CSS tokens).

*End of bible. Builder: start at §9 step 1. Critics: §10. No token without a
source, no component without a state, no theme that is only a recolor.*
