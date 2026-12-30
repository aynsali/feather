# Feather v2 — 06 · Colour + Typography Systems

> Slice owner: colour + typography only. Applies to **both** surfaces — the child desktop (Sway shell, launcher, lock screen, Code app, parent-curated library) and the **Parent Dashboard** (web prototype now, real app later) — across **all five themes, none dropped**:
> 1. **macOS Glass Dark** · 2. **macOS Glass Light** · 3. **Material You** · 4. **iOS** · 5. **Feather Emerald**
>
> Potato constraints are lifted for design (animations/blur are a toggle, not a palette compromise). Every token below is exact and copy-pasteable as CSS custom properties. Contrast ratios were **computed** with the WCAG 2.x relative-luminance formula, not eyeballed; anything under 4.5:1 for normal text is flagged ⚠️ with its permitted use.

---

## 0. The verdict in one page (why v1 read as "slop", what changes)

Colour/typography slop is rarely "wrong hue". It is: one flat background, one grey border, one accent used for everything, text at three arbitrary greys, 14px everywhere, bold for hierarchy, rainbow charts, and a gradient wallpaper fighting the chrome. Premium systems (Apple, Material 3, Linear, Vercel/Geist) converge on the opposite grammar, and Feather v2 adopts it literally:

1. **Near-monochrome canvas, one accent, hairlines instead of shadows.** Linear/Vercel/Stripe/GitHub all run a near-monochrome canvas with a single accent and hairline borders for in-plane separation; shadows are reserved for true elevation. Feather: chrome is neutral (or deep emerald), accent appears only on the primary action, selection, focus, and links — never as decoration, never as a large fill.
2. **A luminance ladder, not a colour.** Every theme has 5–6 background steps (base → grouped → card → container-high → popover) separated by *small, deliberate* lightness steps (~3–6% each). Sidebar is **one notch dimmer** than canvas, content brighter than sidebar — the single most reproducible premium pattern (Linear's 2024 refresh).
3. **Text is a 3-step hierarchy with computed contrast**, not opacity guesses. Apple's `secondaryLabel` at 60% and `tertiaryLabel` at 30% are elegant on iOS but tertiary computes to ~2.4:1 on a dark base — fine for a placeholder glyph, **not** for a child reading a label or a parent reading usage data. Feather keeps Apple's *roles* but strengthens the values (see §2.3).
4. **Accent is split into three tokens** — `accent` (icons, large fills, focus), `accent-fill` (button background, dark enough for white text ≥4.5:1), `accent-text` (small links/labels). White on Apple system blue `#0A84FF` is only **3.65:1** and on `#007AFF` **4.02:1** — both fail small-text AA. Any design that puts white 13px text on raw system blue is shipping an accessibility bug that *looks* like slop to a careful eye. Feather's fills are one step darker (`#0066D6`, 5.42:1).
5. **Semantic colours are text-safe versions + tint containers**, never the raw saturated system colour as small text. Apple green `#30D158` on white is 2.02:1; as a dot it's perfect, as a label it's invisible. Each semantic token below is the *label* colour; the bright version is listed separately as `-dot` for status dots/icons only.
6. **Charts: one hue order across all themes**, Okabe–Ito-inspired, lightness-adjusted per theme, direct-labelled, never colour-alone. Series 1 is always blue (mint in Emerald), series 2 always orange, etc., so a parent who switches themes doesn't relearn the chart.
7. **Typography does the hierarchy work**: one sans per theme, weights 400/500/600 only (never 700 in chrome, never 300), negative tracking that tightens with size, tabular numerals on every number that aligns or changes, mono only for identity data (device ID, times-as-data, code, shortcuts). 13px is the dashboard row size; the child desktop runs **larger** (15–17px body) because the reader is a child.
8. **Wallpapers are engineered gradients with a quiet zone** — darkened/lowered-saturation where text and glass sit, glow placed off-centre, no bright stop behind the dock/top bar. A wallpaper that makes glass text illegible is the fastest route back to 1/10.

### Non-negotiables for the builder

- No pure black `#000000` as a *canvas* in dark themes (use `#101014` / `#06231C`); pure black is reserved for the iOS theme's primary text and OLED lock screen. Vercel's `#171717`-not-black and Linear's `#08090A` exist for a reason: pure black kills hairlines and makes glass look like a hole.
- No pure-white canvas with pure-black text in Glass Light (use `#F5F5F7` / `#1D1D1F`, Apple's marketing neutrals). iOS theme is the exception — its identity *is* white cards on `#F2F2F7` with black labels.
- Hairlines are **alpha colours** (`rgba(255,255,255,.09)` dark / `rgba(0,0,0,.09)` light), 1px, never a solid mid-grey border. Solid borders look stamped-on over glass and gradients; alpha hairlines composite correctly over any surface step.
- Glass = tint + `backdrop-filter: blur(28px) saturate(180%)` + 1px alpha hairline + inner top highlight `inset 0 1px 0 rgba(255,255,255,.08)` (dark) — the highlight is what sells "glass" vs "translucent grey rectangle".
- Focus ring is **2px solid + 2px offset gap** in the theme's focus colour, visible on every surface including glass and accent fills. Never `outline: none` without replacement.
- Disabled text may drop below 4.5:1 (WCAG exempts it) but must still read as *disabled*, not as secondary text — use tertiary + reduced opacity, and never disable the only explanation of why something is off.

---

## 1. Research synthesis — what was borrowed, from where, and what was rejected

### 1.1 Apple system colours + materials (→ Glass Dark, Glass Light, iOS)

Apple names colours by purpose (`label`, `secondaryLabel`, `separator`, `systemBackground`…), resolving per appearance/contrast/vibrancy; hardcoded hex breaks Dark Mode and Increase Contrast. Reference values: iOS backgrounds `#FFFFFF / #F2F2F7 / #FFFFFF` (light) and `#000000 / #1C1C1E / #2C2C2E` (dark) across primary/secondary/tertiary, with a parallel *grouped* set (Settings-style) that swaps the first two; `label` `#000/#FFF`; `secondaryLabel` `rgba(60,60,67,.60)` / `rgba(235,235,245,.60)`; `tertiaryLabel` at .30; `separator` `rgba(60,60,67,.29)` / `rgba(84,84,88,.60)`; opaque separator `#C6C6C8 / #38383A`; system grays `#8E8E93` then gray2–6 stepping to `#F2F2F7` (light) / `#1C1C1E` (dark); default tint blue `#0088FF` light / `#0091FF` dark in current OS releases (`#007AFF / #0A84FF` in the long-standing values). Materials come in thicknesses (ultraThin → thick / ultraThick): thicker = better text contrast, thinner = more background context; vibrant label colours go *on* materials so text adapts. Liquid Glass (newer) is the functional layer — toolbars, sidebars, floating buttons — regular variant for text-bearing chrome, clear only over rich media.

**Borrowed:** the three-level background model (base/grouped/elevated), grouped-vs-ungrouped distinction (this is exactly what separates the iOS theme from Glass Light), alpha separator/fill colours, material thickness thinking (sidebar = regular, popover = thick, HUD/toast = thin), vibrancy rule (text on glass uses the label hierarchy, never a solid grey picked against one wallpaper).
**Adjusted:** pure-black dark base softened to `#101014` for a desktop sat in front of for hours (macOS window background is itself `#1E1E1E`-family, not iOS OLED black); secondary/tertiary label alphas strengthened to solid equivalents that pass 4.5:1 (computed in §2.3); accent fill darkened one step for white-text AA.
**Rejected:** copying iOS values into a desktop sidebar verbatim (macOS chrome is dimmer and lower-contrast than iOS), and "glass everywhere" — content cards stay opaque; glass is for chrome floating *over* content/wallpaper only.

### 1.2 Material 3 tonal palettes + dynamic colour (→ Material You)

M3 is generative: one seed colour → HCT (Hue/Chroma/Tone) decomposition → five tonal palettes (Primary, Secondary, Tertiary = hue +60°, Neutral at chroma ~4, Neutral Variant ~8) → 13 tones each (0–100) → ~29 semantic roles (primary/on-primary/primary-container/on-primary-container, surface, surface-container-low/-/-high/-highest, on-surface, on-surface-variant, outline, outline-variant, error…). Elevation is **tonal** (surface steps + primary tint at 5/8/11/12/14%), not shadow-led. Baseline (seed `#6750A4`) light values include surface `#FEF7FF`, surface-container `#F3EDF7`, -high `#ECE6F0`, -highest `#E6E0E9`, on-surface `#1D1B20`, on-surface-variant `#49454F`, outline `#79747E`, outline-variant `#CAC4D0`, primary-container `#EADDFF`, error `#B3261E`. State layers: hover 8%, focus/press 10–12% of the on-colour.

**Borrowed:** the full role set and surface-container ladder (it is the best-documented container system in any design language), tonal elevation, state-layer percentages, outline vs outline-variant split (input borders vs hairlines), and the *dynamic colour* idea itself: **the child's wallpaper seed regenerates the Material You palette** — parent picks/approves wallpaper, theme follows. That is a genuine product feature, not a gimmick, and it fits "parent-curated" perfectly.
**Adjusted:** default seed is **Feather indigo `#4A5FD9`**, not Google baseline purple `#6750A4` (baseline purple = "default Material template" = slop signal). Tertiary is a rose `#8A4A9E`-family instead of baseline mauve-brown `#7D5260`, which reads muddy next to indigo. Exact default tokens are given in §5.2; the dynamic regeneration rule (which tone each role takes) is specified so any seed produces a correct theme.
**Rejected:** M3's default 57px display scale for a desktop/dashboard (see §8.3), and heavy FAB/shape language — that's the components slice's call, but colour-wise Feather Material You stays calmer than stock Android.

### 1.3 The beloved open palettes — Catppuccin, Tokyo Night, Gruvbox, Nord, Rosé Pine

These matter because Feather is a Linux desktop: the child's terminal, editor, and any rice-adjacent surface will be judged against them, and their *surface ladders* are masterclasses in tinted neutrals.

| Palette | Base / mantle / crust or bg steps | Text / subtext | Signature accents | Lesson for Feather |
|---|---|---|---|---|
| **Catppuccin Mocha** (dark) | base `#1E1E2E`, mantle `#181825`, crust `#11111B`, surface0 `#313244`, surface1 `#45475A` | text `#CDD6F4`, subtext0 `#A6ADC8`, overlay0 `#6C7086` | mauve `#CBA6F7`, blue `#89B4FA`, green `#A6E3A1`, peach `#FAB387`, red `#F38BA8`, sky `#89DCEB` | The crust→mantle→base→surface0→surface1 ladder (5 tinted steps, all blue-violet neutral) is the model for Glass Dark's ladder. Latte (light: base `#EFF1F5`, mantle `#E6E9EF`, text `#4C4F69`, mauve `#8839EF`) proves light accents must be *darker + more saturated* than dark ones (red `#D20F39` vs `#F38BA8`) — Feather applies this to every semantic/chart pair. |
| **Tokyo Night** | bg `#1A1B26`, bg_dark `#16161E`, bg_highlight `#292E42`, border `#414868` | fg `#C0CAF5`, fg_dark `#A9B1D6`, comment `#565F89` | blue `#7AA2F7`, cyan `#7DCFFF`, green `#9ECE6A`, magenta `#BB9AF7`, red `#F7768E`, orange `#FF9E64` | Deep blue-black canvas + periwinkle text is the most "premium night" combination in open source; Glass Dark's wallpaper borrows its indigo depth. Its comment colour `#565F89` (~2.9:1) is also a warning: editor palettes tolerate faint comments; a child UI must not. |
| **Nord** | polar night `#2E3440 → #3B4252 → #434C5E → #4C566A` | snow storm `#D8DEE9 / #E5E9F0 / #ECEFF4` | frost `#8FBCBB / #88C0D0 / #81A1C1 / #5E81AC`, aurora red `#BF616A`, orange `#D08770`, yellow `#EBCB8B`, green `#A3BE8C`, purple `#B48EAD` | Four-step surface ladder + four-step text ladder, all one hue family. Frost blues are the reference for Feather's chart cyan/blue on dark. Nord's muted aurora semantics show how to desaturate status colours without losing meaning. |
| **Gruvbox** (dark) | bg `#282828`, bg1 `#3C3836`, bg2 `#504945` | fg `#EBDBB2`, gray `#928374` | red `#FB4934`, green `#B8BB26`, yellow `#FABD2F`, blue `#83A598`, purple `#D3869B`, aqua `#8EC07C`, orange `#FE8019`; light bg `#FBF1C7`, fg `#3C3836` | Warm neutrals done right — the counter-proof that "premium dark" needn't be blue-grey. Feather Emerald's cream text `#F1EDE2` and warm gold hairlines descend from this, not from a jewellery palette alone. Gruvbox light shows warm-paper light themes are viable (kept in mind; not a sixth theme). |
| **Rosé Pine** | base `#191724`, surface `#1F1D2E`, overlay `#26233A`; Dawn (light) base `#FAF4ED` | text `#E0DEF4`, subtle `#908CAA`, muted `#6E6A86` | love `#EB6F92`, gold `#F6C177`, rose `#EBBCBA`, pine `#31748F`, foam `#9CCFD8`, iris `#C4A7E7` | Named-by-metaphor accents (love/gold/rose/pine/foam/iris) and a plum-tinted neutral ladder. Its gold `#F6C177` on plum is the softest premium gold in open source — Emerald's gold is one step richer (`#D4AF37`) because it must hold a button fill, but Rosé Pine is the reference if Emerald ever feels brash. |

**Terminal consequence:** the Code app / foot terminal should ship matching ANSI themes per Feather theme (Catppuccin Mocha/Latte are the safe defaults for Glass Dark/Light; Tokyo Night values for a "night" terminal option). Exact ANSI tables belong to the terminal slice; the palette hexes above are the source of truth to copy from.

### 1.4 Emerald + gold (→ Feather Emerald)

Luxury emerald/gold pairings converge on: deep jewel green base (`#0F3D33`, `#004225`, `#005C4A`, `#022C22` family), a stepped-up green for cards (`#1E5E4E`, `#006F5D`), metallic gold used **only as detail** — hairline, monogram, headline, never body text (`#C9A24B`, `#D4AF37`, `#B8860B` family), and soft cream carrying body text (`#F1EDE2`, `#F5F5DC`, `#EFE3C2`). Gold on deep green computes well for large/detail use (Feather's `#D4AF37` on `#06231C` = **7.89:1**) but gold *fills* need near-black text on top (`#1D1606` on `#D4AF37` = **8.54:1**); white on gold fails everywhere and must never ship.

**Feather's take:** darker and quieter than jewellery-box emerald — base `#06231C` is green-black, so the theme reads "deep forest at night with gilded hairlines", not "casino". Gold is rationed: primary button, focus ring, selected hairline, logo/feather mark, chart series 5. Everything else is cream/mint/sage. The moment gold becomes body text or a large panel fill, premium collapses into costume.

### 1.5 Linear + Vercel/Geist (→ dashboard density, hairlines, near-black)

Linear: canvas `#08090A`, foreground `#F7F8F8`, secondary `#D0D6E0`, muted `#8A8F98`, quiet `#62666D`, hairline = 8% white composited (`#1C1D1E` on canvas; translucent border `#FFFFFF0D` = 5% white), identity indigo `#5E6AD2` used sparingly, Inter Variable at custom optical weights (400 / 510 / 590 / 680, titles never true bold), 13px navigation/rows, 15px body, tracking −0.13px at 13px tightening to −1.056px at 48px display. Vercel/Geist: background `#FFFFFF / #0A0A0A`, secondary `#FAFAFA / #000000`, hairline `#EBEBEB`, primary text `#171717` (never pure black) / `#EDEDED`, secondary `#4D4D4D / #A1A1A1`, blue `#0070F7` for links/focus/selection, Geist Sans with −0.02em body tracking scaling to −0.06em display, Geist Mono for code/paths/labels, type scale 12/14/16/18/24/32/48/64, shadow-as-border `0 0 0 1px rgba(0,0,0,.08)`.

**Borrowed for the Parent Dashboard specifically:** 13px rows, hairline structure, sidebar-dimmer-than-canvas, mono for identity data, one accent, stat numbers as the largest thing on the card. **Not borrowed for the child desktop:** Linear density is for professional adults scanning issues; a child gets 15–17px, bigger targets, warmer hierarchy (§8.3).

### 1.6 Charts + accessibility floor

WCAG AA: normal text ≥4.5:1, large text (≥24px, or ≥18.5px bold) ≥3:1, meaningful graphics (chart marks, focus indicators, input borders) ≥3:1 against adjacent colours; colour must never be the only carrier of meaning (direct labels, icons, patterns). Okabe–Ito is the standard colourblind-safe categorical set (`#E69F00, #56B4E9, #009E73, #F0E442, #0072B2, #D55E00, #CC79A7` + black) — but its orange/sky/yellow are 2.3/2.3/1.3:1 on white, failing the 3:1 mark rule on light themes. Feather therefore keeps Okabe–Ito's *hue logic* (blue/orange/green/purple/amber/cyan/pink/slate, lightness-varied) with values re-stepped per theme so every mark clears 3:1 on its card surface (most clear 4.5:1; see per-theme chart tables). Red–green is never the only distinction between two series that matter (allowed/blocked, used/remaining) — those pairs also get labels + icons + position.


---

## 2. Token architecture (shared by all five themes)

### 2.1 Naming — semantic roles, theme = value swap

Components reference **only** these names. Switching theme swaps values; no component knows a hex.

```css
--bg-base            /* app canvas / desktop-adjacent window bg */
--bg-grouped         /* grouped-list page bg (Settings-style), sidebar-adjacent */
--bg-elevated        /* card on base/grouped */
--bg-container       /* M3 surface-container equivalent: inset panels, table headers */
--bg-container-high  /* hover-raised card, selected row base, chips */
--bg-container-highest /* popover/menu/dialog solid fallback */
--bg-inset           /* input wells, code wells, track grooves (darker than card) */
--glass-sidebar      /* tint for frosted sidebar (alpha) */
--glass-toolbar      /* tint for frosted top bar / dock */
--glass-popover      /* tint for frosted menus/popovers (thickest) */
--glass-blur / --glass-saturate
--hairline           /* 1px alpha separator */
--hairline-strong    /* input borders, card outline on grouped bg */
--fill-hover / --fill-pressed / --fill-selected
--text-primary / --text-secondary / --text-tertiary / --text-disabled
--accent             /* icons, large fills, active glyphs */
--accent-fill        /* primary button bg (white/dark text on it passes AA) */
--accent-fill-hover
--accent-text        /* small links/labels in accent hue */
--on-accent          /* text/icon on accent-fill */
--accent-container / --on-accent-container   /* tinted badge/chip pair */
--success / --warning / --danger / --info    /* label-safe semantic text/icon */
--success-dot / --warning-dot / --danger-dot / --info-dot  /* bright status dots only */
--success-container / --warning-container / --danger-container / --info-container
--chart-1 … --chart-8
--focus-ring
--selection-bg / --selection-text
--wallpaper          /* full gradient recipe */
--shadow-card / --shadow-popover   /* elevation; hairline does in-plane work */
```

### 2.2 Surface ladder rules

- Adjacent steps differ by roughly **3–6 lightness points**. Less = invisible (flat slop); more = zebra stripes. Dark themes step *up* in lightness as elevation rises; light themes step *down* from white cards to grouped base (cards are the lightest thing).
- Sidebar sits on `--bg-grouped` or `--glass-sidebar` over wallpaper — always one notch dimmer than the content canvas next to it.
- Inputs/wells are `--bg-inset` (darker than their card in both modes) + `--hairline-strong` border. A white input on a white card with a grey border is the #1 "default form" tell.
- Selected row = `--fill-selected` (accent at 12–16% alpha) + primary text + accent icon. Never a full accent fill for selection in lists (that's iOS *edit-mode* only); full fill is for the primary button and segmented-control thumb.
- Hover = `--fill-hover` (neutral alpha 5–6% dark / 4–5% light, or M3 state layer 8% on-colour in Material You). Pressed = one step stronger. No hue shift on hover for neutral rows.

### 2.3 Text hierarchy — computed, with permitted uses

| Role | Use | Contrast rule |
|---|---|---|
| `--text-primary` | titles, body, values, row labels | ≥7:1 target on base + elevated (all five themes: 12.4–21:1) |
| `--text-secondary` | subtitles, descriptions, table meta, placeholders | ≥4.5:1 on base + elevated — **this is the floor for anything a child/parent must read** |
| `--text-tertiary` | timestamps, footnotes, axis labels, disabled-adjacent meta | ≥4.5:1 in dark themes + Material You; ⚠️ ~3.3–3.6:1 in Glass Light / iOS (Apple-faithful) → **large or non-essential only** there; never instructions, never the only copy of a limit/rule |
| `--text-disabled` | disabled controls only | exempt, but paired with a secondary-text reason nearby |

Why not Apple's literal alphas? `secondaryLabel` 60% composites to ~`#93939B` on Feather's dark base = **6.23:1** (fine), but `tertiaryLabel` 30% composites to ~`#525258` = **2.45:1** (illegible for meta a parent needs, e.g. "resets at 20:00"). Feather's tertiary is a solid step that keeps the *visual* hierarchy while passing. On glass, text uses the same three tokens — glass tints below are chosen so primary/secondary still pass over the *brightest* wallpaper stop; if a parent-chosen wallpaper breaks that, the glass tint opacity rises (Reduce Transparency behaviour), text tokens don't change.

### 2.4 Focus, selection, links

- Focus: `box-shadow: 0 0 0 2px var(--bg-base), 0 0 0 4px var(--focus-ring)` (gap ring in canvas colour so it reads on glass/accent too). Focus colour = accent-text step (≥3:1 against every surface; Feather's all clear 4.5:1 on cards).
- Selection (`::selection` + list selection): accent at ~28–32% alpha, text stays `--text-primary` (never white-on-accent for paragraph selection).
- Links: `--accent-text`, underline on hover only in chrome; always underlined in body copy. Visited = same colour (app UI, not documents).

### 2.5 Semantic containers

Each semantic colour pairs with a container tint (same hue, ~12–16% alpha over card, or a solid M3-style container in Material You) for banners/badges: e.g. danger banner = `--danger-container` bg + `--danger` icon + `--text-primary` message + `--danger` action label. Never white text on raw semantic fill for small text; never semantic colour as the *only* signal (icon + words always: "Blocked", "Time's up", "Approved").

---

## 3. Theme 1 — macOS Glass Dark

**Identity:** deep blue-neutral night, frosted sidebar/dock over an indigo wallpaper, Apple blue accent, cream-free neutral text. The "pro" theme; default for Parent Dashboard dark and the child's evening desktop. Ladder logic from Catppuccin Mocha (crust→surface1) + Apple dark backgrounds (`#1C1C1E / #2C2C2E`) + Linear hairlines, softened off pure black.

| Token | Value | Reasoning |
|---|---|---|
| `--bg-base` | `#101014` | Between Linear `#08090A` and Apple `#1C1C1E`; blue-neutral, not brown, not OLED void |
| `--bg-grouped` | `#17171C` | Settings-page step; sidebar solid fallback |
| `--bg-elevated` (card) | `#1C1C21` | Apple secondary-bg family, one notch above grouped |
| `--bg-container` | `#222228` | Inset panels, table header, segmented track |
| `--bg-container-high` | `#2A2A32` | Hover-raised card, chip fill |
| `--bg-container-highest` | `#33333D` | Popover/menu solid fallback (Apple tertiary `#2C2C2E` +1 step) |
| `--bg-inset` | `#0B0B0F` | Input/code wells, darker than card |
| `--glass-sidebar` | `rgba(23,23,28,.72)` + blur 28px saturate 180% | Regular material; text passes over brightest wallpaper stop |
| `--glass-toolbar` | `rgba(16,16,20,.68)` + blur 24px saturate 180% | Top bar / dock; slightly clearer than sidebar |
| `--glass-popover` | `rgba(42,42,50,.84)` + blur 32px saturate 180% | Thick material; menus must never fight content behind |
| `--hairline` | `rgba(255,255,255,.09)` | Linear 5–8% white, +1pt for child-desktop legibility |
| `--hairline-strong` | `rgba(255,255,255,.16)` | Input borders, card outline on grouped |
| `--fill-hover / pressed` | `rgba(255,255,255,.06)` / `rgba(255,255,255,.10)` | Neutral state layers |
| `--fill-selected` | `rgba(10,132,255,.16)` | Accent tint, not full fill |
| `--text-primary` | `#F5F5F7` | Apple marketing off-white; 17.43:1 base / 15.59:1 card |
| `--text-secondary` | `#B8B8C0` | Solid equivalent of ~72% label; 9.63:1 / 8.61:1 |
| `--text-tertiary` | `#8E8E99` | Apple systemGray warmed to ladder; 5.86:1 / 5.24:1 ✅ |
| `--text-disabled` | `rgba(235,235,245,.32)` | Exempt; pair with reason text |
| `--accent` | `#0A84FF` | Apple dark system blue; icons/large fills/focus glyphs |
| `--accent-fill` | `#0066D6` | One step darker so white text = 5.42:1 ✅ (raw `#0A84FF` = 3.65:1 ⚠️) |
| `--accent-fill-hover` | `#0071E3` | White on it = 4.70:1 ✅ |
| `--accent-text` | `#409CFF` | Small links/labels; 5.99:1 on card ✅ |
| `--on-accent` | `#FFFFFF` | On accent-fill only |
| `--accent-container / on` | `rgba(10,132,255,.16)` / `#8FC4FF` | Badges, selected chip |
| `--success` / dot / container | `#30D158` / `#30D158` / `rgba(48,209,88,.14)` | 9.39:1 on base ✅ (dark themes can use bright semantics as text) |
| `--warning` / dot / container | `#FFD60A` / `#FFD60A` / `rgba(255,214,10,.13)` | 13.45:1 ✅; amber-yellow, icon+label always |
| `--danger` / dot / container | `#FF6961` / `#FF453A` / `rgba(255,69,58,.15)` | Label step lightened from `#FF453A` (5.57:1) to `#FF6961` (6.73:1) for small text |
| `--info` / dot / container | `#64D2FF` / `#64D2FF` / `rgba(100,210,255,.14)` | 11.03:1 ✅; cyan separates info from blue accent |
| `--focus-ring` | `#409CFF` | = accent-text |
| `--selection-bg / text` | `rgba(10,132,255,.32)` / `#F5F5F7` | |
| `--shadow-card` | `0 1px 2px rgba(0,0,0,.28)` + hairline | Hairline does separation; shadow only lifts |
| `--shadow-popover` | `0 12px 40px rgba(0,0,0,.48), 0 2px 8px rgba(0,0,0,.32)` | |

**Chart palette** (on card `#1C1C21`; order fixed across themes): 1 blue `#5B8DEF` (5.25:1) · 2 orange `#FF8A5B` (7.30) · 3 green `#3ECF8E` (8.50) · 4 violet `#BF7BF2` (5.92) · 5 amber `#FFC24B` (10.56) · 6 cyan `#4CC9D8` (8.61) · 7 pink `#F27BB5` (6.69) · 8 slate `#A8B8C8` (8.37). All marks ✅ >3:1, all labels ✅ >4.5:1. Hues = Okabe–Ito logic brightened Catppuccin/Tokyo-Night style (blue `#89B4FA`-family deepened for contrast, green from Supabase `#3ECF8E`).

**Wallpaper recipe** (indigo night, glow top-right, quiet bottom where dock sits):
```css
background:
  radial-gradient(120% 90% at 82% -10%, rgba(64,110,255,.42) 0%, rgba(64,110,255,0) 55%),
  radial-gradient(90% 80% at 8% 108%, rgba(94,60,220,.30) 0%, rgba(94,60,220,0) 55%),
  linear-gradient(160deg, #1A1B2E 0%, #12121E 42%, #0B0B12 100%);
```
Stops descend from Tokyo Night bg `#1A1B26`; no stop behind the dock exceeds ~`#12121E` luminance, so dock glass + white glyphs stay legible. Optional grain overlay at 3% opacity kills gradient banding on cheap panels — premium detail, near-zero cost.

**Contrast summary:** primary 17.43/15.59 ✅ · secondary 9.63/8.61 ✅ · tertiary 5.86/5.24 ✅ · accent-text on card 5.99 ✅ · on-accent 5.42 ✅. No ⚠️ in this theme.

---

## 4. Theme 2 — macOS Glass Light

**Identity:** Apple marketing light — `#F5F5F7` canvas, white cards, frosted near-white sidebar, ink `#1D1D1F`. The calm daytime desktop + default Parent Dashboard light. Vercel Geist light (`#FAFAFA / #171717 / #EBEBEB`) is the dashboard-density cousin; Feather stays one notch warmer/rounder for a family product.

| Token | Value | Reasoning |
|---|---|---|
| `--bg-base` | `#F5F5F7` | Apple light neutral; canvas |
| `--bg-grouped` | `#ECECF0` | One step below base for grouped pages/sidebar solid |
| `--bg-elevated` (card) | `#FFFFFF` | Cards are the lightest surface |
| `--bg-container` | `#F5F5F7` | Inset panel on white card |
| `--bg-container-high` | `#EDEDF1` | Chips, segmented track, hover-raised |
| `--bg-container-highest` | `#FFFFFF` | Popover (separated by shadow + hairline-strong) |
| `--bg-inset` | `#F0F0F4` | Input wells on white |
| `--glass-sidebar` | `rgba(246,246,248,.72)` + blur 28px saturate 180% | Frosted over wallpaper; sidebar dimmer than canvas |
| `--glass-toolbar` | `rgba(251,251,253,.72)` + blur 24px saturate 180% | Apple toolbar material |
| `--glass-popover` | `rgba(255,255,255,.84)` + blur 32px saturate 180% | Thick material |
| `--hairline` | `rgba(0,0,0,.09)` | ≈ Vercel `#EBEBEB` on white, alpha so it works on grouped too |
| `--hairline-strong` | `rgba(0,0,0,.16)` | Input borders |
| `--fill-hover / pressed` | `rgba(0,0,0,.045)` / `rgba(0,0,0,.08)` | |
| `--fill-selected` | `rgba(0,102,214,.12)` | |
| `--text-primary` | `#1D1D1F` | 15.46:1 base / 16.83:1 card ✅ |
| `--text-secondary` | `#5F5F66` | Darker than Apple `#6E6E73` for dashboard meta; 5.82:1 / 6.33:1 ✅ |
| `--text-tertiary` | `#86868B` | Apple tertiary; ⚠️ 3.33:1 base / 3.62:1 card — large/non-essential only |
| `--text-disabled` | `rgba(60,60,67,.32)` | |
| `--accent` | `#0071E3` | Apple web blue; icons/large fills |
| `--accent-fill` | `#0066D6` | White text 5.42:1 ✅ |
| `--accent-fill-hover` | `#0057B8` | Darkens on hover (light-theme convention) |
| `--accent-text` | `#0066D6` | 4.98:1 base / 5.42:1 card ✅ |
| `--on-accent` | `#FFFFFF` | |
| `--accent-container / on` | `rgba(0,102,214,.10)` / `#004C9E` | |
| `--success` / dot / container | `#1F7A33` / `#34C759` / `rgba(52,199,89,.13)` | Label 5.40:1 on white ✅; bright dot ⚠️ 2.02:1 = dot/icon only, never label |
| `--warning` / dot / container | `#9A5B00` / `#FF9F0A` / `rgba(255,159,10,.14)` | Label 5.43:1 ✅ (raw amber/yellow text on white is the classic slop fail) |
| `--danger` / dot / container | `#C81E1E` / `#FF3B30` / `rgba(255,59,48,.10)` | Label 5.74:1 ✅ |
| `--info` / dot / container | `#0066D6` / `#32ADE6` / `rgba(50,173,230,.12)` | Info label = accent-text step; cyan dot separates from accent |
| `--focus-ring` | `#0066D6` | |
| `--selection-bg / text` | `rgba(0,102,214,.22)` / `#1D1D1F` | |
| `--shadow-card` | `0 1px 2px rgba(0,0,0,.05), 0 4px 16px rgba(0,0,0,.05)` + hairline | Barely-there; hairline leads |
| `--shadow-popover` | `0 12px 40px rgba(0,0,0,.14), 0 2px 8px rgba(0,0,0,.08)` | |

**Chart palette** (on white card): 1 blue `#2563C9` (5.67:1) · 2 orange `#C24E1B` (4.77) · 3 green `#12805C` (4.92) · 4 violet `#7C3AED` (5.70) · 5 amber `#9A6B00` (4.69) · 6 cyan `#0E7490` (5.36) · 7 pink `#C2187A` (5.67) · 8 slate `#5B6B7A` (5.48). Same hue order as Glass Dark, each value darkened/saturated per the Catppuccin Latte rule. On grouped `#F5F5F7` all still clear 3:1 marks; labels stay on cards.

**Wallpaper recipe** (pearl dawn — colour at edges, quiet centre where windows sit):
```css
background:
  radial-gradient(110% 85% at 88% -12%, rgba(120,170,255,.50) 0%, rgba(120,170,255,0) 55%),
  radial-gradient(90% 80% at -6% 104%, rgba(255,190,160,.45) 0%, rgba(255,190,160,0) 55%),
  linear-gradient(165deg, #F2F5FB 0%, #E9EDF6 48%, #DFE6F2 100%);
```
Glass sidebar over this must keep `--text-secondary` ≥4.5:1 — verified against the brightest stop (`#F2F5FB`); if a parent wallpaper is brighter, raise glass opacity to .84 (Reduce Transparency step) rather than darkening text.

**Contrast summary:** primary ✅ · secondary ✅ · tertiary ⚠️ 3.33–3.62 (restricted use) · accent-text ✅ · on-accent ✅ · semantic labels ✅, semantic dots ⚠️ by design (non-text only).


---

## 5. Theme 3 — Material You

**Identity:** expressive, tonal, personal. Default seed **Feather indigo `#4A5FD9`**; the theme is *generated* from the child's (parent-approved) wallpaper seed via M3 HCT tonal palettes, so exact values below are the default-seed instance + the generation rule that keeps any seed correct. Surfaces are tinted (never neutral grey), elevation is tonal, state layers replace neutral hovers. This is the most "child-owned" theme — colour feels chosen, not imposed.

### 5.1 Generation rule (dynamic colour contract)

From seed → HCT → Primary (seed hue, max chroma), Secondary (seed hue, chroma ÷3), Tertiary (hue +60°, seed chroma), Neutral (seed hue, chroma ~4), Neutral Variant (chroma ~8). Role→tone mapping (light): primary = Primary T40, on-primary T100, primary-container T90, on-primary-container T10; secondary/tertiary likewise; surface = Neutral T98, surface-container-low T96, container T94, high T92, highest T90, on-surface Neutral T10, on-surface-variant Neutral-Variant T30, outline NV T50, outline-variant NV T80, error = fixed M3 error palette (never seed-derived — danger must stay red). Guardrails: if seed chroma is very low (grey wallpaper) or hue lands in yellow-green, clamp primary to the nearest hue that keeps white-on-primary ≥4.5:1 and on-primary-container ≥7:1; semantics and chart order never regenerate.

### 5.2 Default-seed tokens (seed `#4A5FD9`, light)

| Token | Value | M3 role / reasoning |
|---|---|---|
| `--bg-base` | `#F8F7FF` | surface (Neutral T98, indigo-tinted) |
| `--bg-grouped` | `#F0EEFA` | surface-dim family; page behind cards |
| `--bg-elevated` (card) | `#FFFFFF` | surface-container-lowest; cards pop off tinted base |
| `--bg-container` | `#ECE9F7` | surface-container |
| `--bg-container-high` | `#E4E0F2` | surface-container-high |
| `--bg-container-highest` | `#DAD4EC` | surface-container-highest; chips/tracks |
| `--bg-inset` | `#E9E6F5` | Input wells (filled-field style) |
| `--glass-sidebar` | `rgba(240,238,250,.88)` + blur 20px saturate 140% | M3 is tonal, not glassy — top bar/sidebar only, high opacity, no Apple cosplay |
| `--glass-toolbar` | `rgba(248,247,255,.86)` + blur 20px saturate 140% | |
| `--glass-popover` | `rgba(255,255,255,.94)` + blur 24px saturate 140% | Menus ≈ surface-container-low + shadow |
| `--hairline` | `#C9C4D6` | outline-variant (solid; M3 hairlines don't alpha-composite) |
| `--hairline-strong` | `#79747E` | outline; input borders (≥3:1 non-text ✅) |
| `--fill-hover / pressed` | state layer: on-colour at 8% / 10% | M3 spec percentages, applied per-component |
| `--fill-selected` | `#DEE3FF` | primary-container; selected nav pill / row |
| `--text-primary` | `#1B1B21` | on-surface; 15.88:1 base / 17.14:1 card ✅ |
| `--text-secondary` | `#49454F` | on-surface-variant; 8.66:1 / 9.34:1 ✅ |
| `--text-tertiary` | `#6B6774` | Between on-surface-variant and outline; 5.10:1 / 5.50:1 ✅ (M3 has no tertiary text — Feather adds it, passing) |
| `--text-disabled` | `rgba(27,27,33,.38)` | M3 disabled spec |
| `--accent` / `--accent-fill` | `#4A5FD9` | primary T40; white on it 5.34:1 ✅ (M3 tone system guarantees this) |
| `--accent-fill-hover` | `#3D50C4` | Primary T35 step |
| `--accent-text` | `#4A5FD9` | 4.95:1 base / 5.34:1 card ✅ |
| `--on-accent` | `#FFFFFF` | on-primary |
| `--accent-container / on` | `#DEE3FF` / `#101B5C` | primary-container pair; 12.40:1 ✅ |
| secondary / container / on | `#5B5D72` / `#E1E1F9` / `#191B2C` | Filter chips, secondary actions |
| tertiary / container / on | `#8A4A9E` / `#F3DCFF` / `#2E0A3D` | Hue+60 rose-violet; celebration, streaks, library accents — sparingly |
| `--success` / dot / container | `#146C2E` / `#2E9E4F` / `#C4EED0` | 6.53:1 label ✅ (M3 has no success role; Feather adds, tone-matched) |
| `--warning` / dot / container | `#8A5A00` / `#E8A100` / `#FFE1A8` | 5.93:1 ✅ |
| `--danger` / dot / container | `#BA1A1A` / `#DE3730` / `#FFDAD6` | M3 error + error-container; 6.46:1 ✅ |
| `--info` / dot / container | `#0B57D0` / `#1B8FE0` / `#D3E3FD` | 6.39:1 ✅; Google-blue family, distinct from indigo primary |
| `--focus-ring` | `#4A5FD9` (3px in M3 components) | M3 focus indicator is thicker; keep 2px+gap in web dashboard for consistency, 3px native |
| `--selection-bg / text` | `rgba(74,95,217,.24)` / `#1B1B21` | |
| `--shadow-card` | `0 1px 2px rgba(27,27,60,.08), 0 4px 12px rgba(27,27,60,.06)` | Tinted shadow (indigo-black, not neutral) |
| `--shadow-popover` | `0 8px 28px rgba(27,27,60,.16), 0 2px 6px rgba(27,27,60,.10)` | |

**Chart palette** (on white): 1 indigo `#4A5FD9` (5.34) · 2 orange `#D95D26` (3.79 ⚠️ mark-only, label in text-primary) · 3 green `#12805C` (4.92) · 4 violet `#8A4A9E` (5.91) · 5 amber `#9A6B00` (4.69) · 6 teal `#0E7C86` (4.95) · 7 pink `#C2187A` (5.67) · 8 slate `#5B6B7A` (5.48). Series 1 = primary and series 4 = tertiary, so charts feel native to the generated palette; on seed change, series 1/4 regenerate with primary/tertiary, others stay fixed (identity preserved).

**Wallpaper recipe** (default seed; regenerates from seed hues — primary glow, tertiary counter-glow, mint bridge):
```css
background:
  radial-gradient(115% 90% at 85% -10%, rgba(108,130,255,.55) 0%, rgba(108,130,255,0) 58%),
  radial-gradient(95% 85% at -8% 106%, rgba(255,170,200,.50) 0%, rgba(255,170,200,0) 56%),
  radial-gradient(70% 60% at 55% 115%, rgba(120,230,200,.35) 0%, rgba(120,230,200,0) 60%),
  linear-gradient(160deg, #E4E7FF 0%, #F2EFFF 45%, #FDEEF4 100%);
```
Playful but pastel-quiet in the centre; saturation lives at the corners, behind glass, never behind body text.

**Contrast summary:** primary/secondary/tertiary ✅ all ≥5.10 · on-accent ✅ · container pairs ✅ ≥12 · semantic labels ✅ · chart-2 ⚠️ mark-only. No tertiary restriction in this theme.

---

## 6. Theme 4 — iOS

**Identity:** grouped lists, white cards floating on `#F2F2F7`, saturated system semantics, black labels, blue tint. This is the most immediately legible theme for a young child (big white cards, obvious colour meaning) and the Parent Dashboard's "Settings-app" mode. It differs from Glass Light deliberately: Glass Light = frosted sidebar + neutral canvas (desktop/pro); iOS = grouped cards + saturated colour (touch/child). Same family, different jobs — do not merge them.

| Token | Value | Reasoning |
|---|---|---|
| `--bg-base` | `#FFFFFF` | systemBackground (ungrouped pages) |
| `--bg-grouped` | `#F2F2F7` | systemGroupedBackground — the iOS signature page |
| `--bg-elevated` (card) | `#FFFFFF` | secondarySystemGroupedBackground; cards on grouped |
| `--bg-container` | `#F2F2F7` | tertiarySystemGroupedBackground; inset rows/wells on white card |
| `--bg-container-high` | `#E5E5EA` | systemGray5; chips, segmented track |
| `--bg-container-highest` | `#D1D1D6` | systemGray4; pressed track/thumb shadow base |
| `--bg-inset` | `#F2F2F7` | Search/input wells |
| `--glass-sidebar` | `rgba(242,242,247,.84)` + blur 24px saturate 180% | iPad-style sidebar material |
| `--glass-toolbar` | `rgba(249,249,249,.82)` + blur 20px saturate 180% | Navigation-bar material |
| `--glass-popover` | `rgba(255,255,255,.88)` + blur 28px saturate 180% | Sheet/menu material |
| `--hairline` | `rgba(60,60,67,.18)` | Separator softened from spec .29 for card-internal rows; inset from leading edge (list style) |
| `--hairline-strong` | `#C6C6C8` | opaqueSeparator; card outline on grouped where shadow is off |
| `--fill-hover / pressed` | `rgba(120,120,128,.08)` / `rgba(120,120,128,.16)` | systemFill family (secondary/primary fill steps) |
| `--fill-selected` | `rgba(0,113,227,.14)` | |
| `--text-primary` | `#000000` | label; 18.82:1 grouped / 21:1 card ✅ (pure black is correct *here*) |
| `--text-secondary` | `#5A5A5E` | Solid stronger-than-60% label; 6.15:1 grouped / 6.87:1 card ✅ |
| `--text-tertiary` | `#8A8A8E` | ⚠️ 3.08:1 grouped / 3.44:1 card — timestamps/chevrons only, never instructions |
| `--text-disabled` | `rgba(60,60,67,.30)` | tertiaryLabel value, disabled only |
| `--accent` | `#007AFF` | Classic systemBlue; icons, switches, large glyphs (white on it 4.02:1 ⚠️ small text) |
| `--accent-fill` | `#0071E3` | Button fill; white text 4.70:1 ✅ |
| `--accent-fill-hover` | `#0066D6` | 5.42:1 ✅ |
| `--accent-text` | `#0066D6` | Small links on grouped 4.86:1 ✅ (raw `#007AFF` on grouped fails) |
| `--on-accent` | `#FFFFFF` | |
| `--accent-container / on` | `rgba(0,122,255,.12)` / `#004C9E` | |
| `--success` / dot / container | `#1F7A33` / `#34C759` / `rgba(52,199,89,.14)` | Label 5.40:1 ✅; dot = systemGreen |
| `--warning` / dot / container | `#9A5B00` / `#FF9500` / `rgba(255,149,0,.15)` | Label 5.43:1 ✅; dot = systemOrange |
| `--danger` / dot / container | `#D70015` / `#FF3B30` / `rgba(255,59,48,.11)` | Label 5.38:1 ✅ (Apple's own accessible red step) |
| `--info` / dot / container | `#0066D6` / `#32ADE6` / `rgba(50,173,230,.13)` | Dot = systemCyan |
| `--focus-ring` | `#0071E3` | |
| `--selection-bg / text` | `rgba(0,122,255,.24)` / `#000000` | |
| `--shadow-card` | `0 1px 3px rgba(0,0,0,.06)` (often none — grouped contrast separates) | iOS cards separate by bg step first |
| `--shadow-popover` | `0 12px 36px rgba(0,0,0,.16), 0 2px 8px rgba(0,0,0,.08)` | |

Extra iOS system hues for app-icon tiles / category chips (fills with white glyphs, large only): purple `#AF52DE`, pink `#FF2D55`, indigo `#5856D6`, teal `#5AC8FA` (glyph in `#003A4D` on teal — white fails), mint `#00C7BE`, yellow `#FFCC00` (glyph `#4D3D00`). Category colour is identity here (Code = indigo, Library = pink, School = blue…), assigned once and kept across themes where possible.

**Chart palette** (on white card): 1 blue `#0071E3` (4.70) · 2 orange `#E85D04` (3.50 ⚠️ mark) · 3 green `#1F9D4D` (3.51 ⚠️ mark) · 4 purple `#8E44D6` (5.32) · 5 amber `#B77900` (3.65 ⚠️ mark) · 6 cyan `#0E8FA8` (3.81 ⚠️ mark) · 7 pink `#D63384` (4.50) · 8 gray `#6B7280` (4.83). Brighter/more saturated than Glass Light (iOS identity); all marks ✅ >3:1, ⚠️ ones are never label colours — direct labels in text-primary/secondary.

**Wallpaper recipe** (iOS-style mesh, blue→violet→pink, bright but centre-calm):
```css
background:
  radial-gradient(100% 80% at 90% -8%, rgba(90,170,255,.65) 0%, rgba(90,170,255,0) 55%),
  radial-gradient(90% 80% at -10% 100%, rgba(255,130,180,.55) 0%, rgba(255,130,180,0) 55%),
  radial-gradient(75% 65% at 50% 118%, rgba(150,120,255,.45) 0%, rgba(150,120,255,0) 60%),
  linear-gradient(165deg, #DCEBFF 0%, #E8E4FF 50%, #FFE4EE 100%);
```

**Contrast summary:** primary/secondary ✅ · tertiary ⚠️ restricted · accent-fill/on ✅ · raw accent ⚠️ large/icon only · semantic labels ✅ dots non-text · chart ⚠️ marks labelled in ink.

---

## 7. Theme 5 — Feather Emerald

**Identity:** the signature theme. Green-black depth, cream text, gilded hairlines, mint as the living accent. Calm, premium, unmistakably Feather — the theme in screenshots, the lock screen, and the Parent Dashboard's brand moments. Gold is rationed (§1.4); if everything is gold, nothing is.

| Token | Value | Reasoning |
|---|---|---|
| `--bg-base` | `#06231C` | Green-black; darker/quieter than jewellery emerald `#0F3D33` so cream text rests |
| `--bg-grouped` | `#082A21` | Grouped page / sidebar solid |
| `--bg-elevated` (card) | `#0B2F26` | Card step (cf. `#0F3D33` family, deepened) |
| `--bg-container` | `#0E362B` | Inset panels |
| `--bg-container-high` | `#124033` | Chips, hover-raised |
| `--bg-container-highest` | `#174A3B` | Popover solid (cf. card green `#1E5E4E` deepened) |
| `--bg-inset` | `#041A14` | Wells, code bg |
| `--glass-sidebar` | `rgba(8,42,33,.72)` + blur 28px saturate 160% | Emerald glass over gold-glow wallpaper |
| `--glass-toolbar` | `rgba(6,35,28,.68)` + blur 24px saturate 160% | |
| `--glass-popover` | `rgba(16,58,46,.88)` + blur 32px saturate 160% | Thick; gold hairline edge |
| `--hairline` | `rgba(241,237,226,.10)` | Cream hairline for structure |
| `--hairline-gold` | `rgba(212,175,55,.22)` | Gilded rule: card top edge, section dividers, selected outline — detail only |
| `--hairline-strong` | `rgba(212,175,55,.36)` | Input borders, focused card |
| `--fill-hover / pressed` | `rgba(241,237,226,.06)` / `rgba(241,237,226,.10)` | Cream state layers |
| `--fill-selected` | `rgba(212,175,55,.14)` | Gold tint selection |
| `--text-primary` | `#F1EDE2` | Soft cream; 14.19:1 base / 12.39:1 card ✅ |
| `--text-secondary` | `#B9C8BE` | Sage-cream; 9.54:1 / 8.33:1 ✅ |
| `--text-tertiary` | `#8FA99A` | Muted sage; 6.57:1 / 5.74:1 ✅ |
| `--text-disabled` | `rgba(241,237,226,.32)` | |
| `--accent` (gold) | `#D4AF37` | Art-deco gold; 7.89:1 base / 6.89:1 card — even small gold labels pass, still ration it |
| `--accent-fill` | `#D4AF37` | Primary button = gold fill |
| `--accent-fill-hover` | `#E3C04D` | Lightens; dark text still ≥7:1 |
| `--accent-text` | `#E3C04D` | Small gold links/labels (brighter step for dark bg) |
| `--on-accent` | `#1D1606` | Near-black warm; 8.54:1 on gold ✅ (white on gold ⚠️ never) |
| `--accent-2` (mint) | `#3ECF8E` | Living/interactive secondary: toggles-on, progress, success-adjacent, Code app |
| `--accent-container / on` | `rgba(212,175,55,.14)` / `#F0D98C` | Gold badge pair |
| `--success` / dot / container | `#4ADE80` / `#4ADE80` / `rgba(74,222,128,.13)` | 9.53:1 ✅; mint-green, distinct from gold |
| `--warning` / dot / container | `#FFB86B` / `#FFB86B` / `rgba(255,184,107,.14)` | 9.74:1 ✅; orange-amber deliberately ≠ gold accent (icon+label too) |
| `--danger` / dot / container | `#FB7185` / `#FB7185` / `rgba(251,113,133,.14)` | 6.17:1 ✅; rose-coral sits in jewel family (Rosé Pine love `#EB6F92` lineage) |
| `--info` / dot / container | `#7DD3FC` / `#7DD3FC` / `rgba(125,211,252,.13)` | 9.96:1 ✅ |
| `--focus-ring` | `#F5C451` | Bright gold; visible on emerald, gold fill (via gap ring), and glass |
| `--selection-bg / text` | `rgba(212,175,55,.30)` / `#F1EDE2` | |
| `--shadow-card` | `0 1px 2px rgba(0,0,0,.32)` + hairline (+ optional gold top hairline) | |
| `--shadow-popover` | `0 12px 40px rgba(0,0,0,.52), 0 2px 8px rgba(0,0,0,.36)` | |

**Chart palette** (on card `#0B2F26`; hue order preserved, series 1 becomes mint = Emerald's "blue role", gold takes series 5): 1 mint `#5EEAD4` (9.80) · 2 orange `#FF9E6B` (7.15) · 3 green `#4ADE80` (8.32) · 4 iris `#C4A7E7` (6.92, Rosé Pine iris verbatim) · 5 gold `#D4AF37` (6.89) · 6 sky `#7DD3FC` (8.69) · 7 rose `#F2A9C4` (7.76) · 8 sage `#B9C8BE` (8.33). All ✅ >4.5:1 — the strongest chart theme; usage-over-time area fills use series colour at 18% alpha with a 2px solid line (honest step-area, no smoothing lies).

**Wallpaper recipe** (deep emerald, soft golden glow top-centre-right, vignette to green-black):
```css
background:
  radial-gradient(90% 70% at 72% -12%, rgba(212,175,55,.34) 0%, rgba(212,175,55,0) 52%),
  radial-gradient(110% 90% at 12% 112%, rgba(20,110,84,.55) 0%, rgba(20,110,84,0) 58%),
  linear-gradient(165deg, #0A3328 0%, #06231C 46%, #03140F 100%);
```
Glow is gold *light*, not gold paint — alpha .34 max, feathered to transparent before mid-screen. Lock-screen clock in cream over the darkest third; never gold clock text over the glow.

**Contrast summary:** everything ✅, no restrictions. Emerald is the accessibility-strongest theme — a good default recommendation for low-vision parents/children, not just the pretty one.

### 7.1 Cross-theme chart identity (parent switching themes mid-investigation)

| Series | Meaning (suggested) | Glass Dark | Glass Light | Material You | iOS | Emerald |
|---|---|---|---|---|---|---|
| 1 | Total / primary app | `#5B8DEF` | `#2563C9` | `#4A5FD9` | `#0071E3` | `#5EEAD4` |
| 2 | Second app / videos | `#FF8A5B` | `#C24E1B` | `#D95D26` | `#E85D04` | `#FF9E6B` |
| 3 | Learning / allowed | `#3ECF8E` | `#12805C` | `#12805C` | `#1F9D4D` | `#4ADE80` |
| 4 | Games | `#BF7BF2` | `#7C3AED` | `#8A4A9E` | `#8E44D6` | `#C4A7E7` |
| 5 | Reading / streaks | `#FFC24B` | `#9A6B00` | `#9A6B00` | `#B77900` | `#D4AF37` |
| 6 | Code / creating | `#4CC9D8` | `#0E7490` | `#0E7C86` | `#0E8FA8` | `#7DD3FC` |
| 7 | Social / messages | `#F27BB5` | `#C2187A` | `#C2187A` | `#D63384` | `#F2A9C4` |
| 8 | Other / system | `#A8B8C8` | `#5B6B7A` | `#5B6B7A` | `#6B7280` | `#B9C8BE` |

Rules: direct-label every series (legend alone fails colourblind + glance tests); ≤5 series visible by default, rest behind "show all"; gridlines `--hairline`, axis text `--text-tertiary` (secondary in Glass Light/iOS where tertiary is ⚠️); tooltips on `--bg-container-highest` with primary text; blocked/allowed never red-vs-green alone — icon + word + position.


---

## 8. Typography system

### 8.1 Face selection — reasoning per candidate

| Face | Verdict | Why |
|---|---|---|
| **Inter** (variable, opsz 14–32, OFL) | **Primary for Glass Dark/Light + Emerald + dashboard** | Tall x-height, screen-first, optical sizing auto-switches text/display design, richest OpenType set (tabular `tnum`, slashed `zero`, disambiguation `ss02`, single-storey-a `cv11`, case-sensitive punctuation `case`), 100–900 variable weights incl. Linear-style 510/590. Risk: "Inter = default AI template" — mitigated by *decisions around it* (optical weights, tracking curve, tabular rules, theme colour), not by picking a worse face. Self-host the official variable WOFF2 (Google Fonts build strips features). |
| **Geist Sans / Geist Mono** (OFL, Vercel) | **Dashboard display alternative + mono option** | Geometric, engineered, aggressive negative tracking (−0.02em body → −0.06em display), scale 12/14/16/18/24/32/48/64. Superb for Parent Dashboard stat/display moments. Slightly colder than Inter for a child desktop; keep as dashboard display face or A/B, not child body. |
| **SF Pro** (Apple, proprietary) | **Reference metrics only — never bundle/ship** | The Glass/iOS themes copy SF's *scale, tracking curve, and label hierarchy*, rendered in Inter (closest open metric cousin). On Apple hardware the web prototype may use `-apple-system` first in stack so it genuinely renders SF there; on Linux it falls to Inter. Never ship SF font files (licence). SF auto-switches Text ≤19pt ↔ Display ≥20pt with continuous optical sizing — Inter's opsz axis replicates this behaviour. |
| **Roboto Flex / Google Sans** | **Material You face: Roboto Flex; Google Sans reference only** | M3 baseline is Roboto/Roboto Flex (variable wght/wdth/opsz, OFL); Google Sans is Google's brand face (now partially on Google Fonts, but treat as reference for geometry/weight restraint — Google UI runs 400 almost everywhere, 500 for buttons, rarely 700). Roboto Flex at wdth ~100, opsz auto gives authentic M3 feel on Linux + web. |
| **JetBrains Mono** | **Terminal/Code mono (all themes)** | Tallest x-height of coding faces (0.550 em), 0.600 em advance, dotted zero, distinct `l/1/I`, calt ligatures, true italics, 8 weights. Reads large/open at 13–14px — right for a child learning to code. |
| **Fira Code** | Terminal alternative | Ligature pioneer, slashed zero, lighter default weight, no italics. Offer as Code-app option; JetBrains Mono is default for legibility at small sizes. |
| **Geist Mono** | Dashboard data mono alternative | Pairs with Geist Sans for IDs/timestamps in dashboard; JetBrains Mono stays in terminal. Pick **one** dashboard mono (Geist Mono if Geist display adopted, else JetBrains Mono everywhere — fewer files). |
| **Noto Sans** (+ CJK/Emoji) | **Universal fallback + script coverage** | Ships everywhere on Linux (`noto-fonts`, `noto-fonts-cjk`, `noto-fonts-emoji` on Arch/Artix); Bengali/Arabic/CJK fallback must be Noto, never tofu. Slightly soft letterforms — fallback, not identity. |
| **Cantarell** | Fallback only | GNOME's face; humanist, friendly, but limited weights/features, no tabular discipline. Acceptable last-resort sans on stock GNOME; Feather bundles Inter so it should never render. |
| **Ubuntu** | Fallback only | Distinctive, warm, but dated metrics and weak small-size/data performance; presence on Ubuntu installs makes it a sane stack tail, never a Feather identity face. |

### 8.2 Font stacks per theme

```css
/* Glass Dark / Glass Light / Emerald — child desktop + dashboard */
--font-sans: "InterVariable", "Inter", -apple-system, BlinkMacSystemFont,
             "Segoe UI", "Noto Sans", "Cantarell", "Ubuntu", sans-serif;
--font-display: var(--font-sans);            /* Inter opsz handles display cut */
--font-mono: "JetBrains Mono", "Geist Mono", ui-monospace, "Noto Sans Mono", monospace;

/* Material You */
--font-sans: "Roboto Flex", "Roboto", "Inter", "Noto Sans", sans-serif;
--font-display: "Roboto Flex", "Roboto", sans-serif;  /* wdth 102–104 at display sizes */
--font-mono: "JetBrains Mono", "Roboto Mono", ui-monospace, monospace;

/* iOS theme (web prototype: real SF on Apple hardware, Inter elsewhere) */
--font-sans: -apple-system, BlinkMacSystemFont, "SF Pro Text", "InterVariable",
             "Inter", "Noto Sans", sans-serif;
--font-rounded: ui-rounded, "SF Pro Rounded", "InterVariable", sans-serif; /* child moments: timers, streaks */
--font-mono: ui-monospace, "SF Mono", "JetBrains Mono", monospace;

/* Parent Dashboard display option (Geist) — headings + stat numbers only */
--font-display-dash: "Geist", "InterVariable", sans-serif;
--font-mono-dash: "Geist Mono", "JetBrains Mono", monospace;
```

Emerald display moments (lock screen, welcome, section heroes) may use Inter at weight 500 with −0.03em tracking + gold hairline rule — **not** a serif. A serif display face is the fastest way to make Emerald read "hotel brochure" instead of "premium OS"; the gold/cream colour already carries the luxury signal. (If a serif is ever tested, it is for the wordmark only.)

### 8.3 Type scales

Two scales, one system. **Child desktop** = Apple iOS ramp adapted (body 17, minimum 12 for meta, nothing essential below 13). **Parent Dashboard** = Linear/Vercel product scale (13px rows, 14px body, display stat numbers). Material You maps the same roles onto M3 role names (sizes below are Feather's desktop adaptation — M3's stock 57/45/36 display ramp is for phones/heroes, not a dashboard; role *names* and weight logic are kept).

#### Child desktop scale (launcher, shell, library, Code app chrome, lock screen)

| Role | Size / line-height | Weight | Tracking | Use |
|---|---|---|---|---|
| Display XL | 56 / 60 | 600 | −0.035em | Lock-screen clock (tabular), welcome name |
| Display | 40 / 44 | 600 | −0.03em | "Good morning" hero, time-remaining hero |
| Large Title | 34 / 41 | 700 | −0.02em | App home title (iOS Large Title metrics) |
| Title 1 | 28 / 34 | 700 | −0.02em | Section home |
| Title 2 | 22 / 28 | 600 | −0.015em | Card-group heading |
| Title 3 | 20 / 25 | 600 | −0.01em | Card title, dialog title |
| Headline | 17 / 22 | 600 | −0.01em | Row title, app name in list |
| Body | 17 / 24 | 400 | −0.01em | Reading, descriptions, library text (lh loosened from iOS 22 for young readers) |
| Body emphasised | 17 / 24 | 600 | −0.01em | Inline emphasis (never italic for instructions) |
| Callout | 16 / 22 | 400/500 | −0.005em | Buttons (500), banners |
| Subhead | 15 / 20 | 400/500 | 0 | Secondary row text, settings labels |
| Footnote | 13 / 18 | 400 | 0 | Meta, "resets at 20:00", captions under icons (min essential size) |
| Caption | 12 / 16 | 500 | +0.01em | Badges, dock labels, axis labels — non-essential only |
| Mono | 14 / 21 | 400/500 | 0 | Terminal/Code (13px min, 14 default, 15 for young beginners) |
| Mono small | 12.5 / 18 | 400 | 0 | Shortcuts, device ID, version |

Child-readable rules: body never below 15px in child surfaces; line-height ≥1.4 for reading text; measure ≤60ch for instructions; sentence case everywhere (Title Case reads as shouting to early readers and slows scanning); no ALL-CAPS except 11–12px eyebrow labels with +0.06em tracking, max 3 words; weight contrast (400 vs 600) carries hierarchy before size jumps; touch/click targets ≥44px with 15px+ labels.

#### Parent Dashboard scale (dense, scannable, stat-led)

| Role | Size / line-height | Weight | Tracking | Use |
|---|---|---|---|---|
| Stat hero | 40 / 44 | 560 (Inter var) or Geist 500 | −0.03em | "2h 14m today" — tabular, unit in secondary at 20px |
| Display | 32 / 38 | 590 | −0.025em | Page title (dashboard home) |
| Title 1 | 24 / 30 | 590 | −0.02em | Section page title |
| Title 2 | 20 / 26 | 590 | −0.015em | Card title (large) |
| Title 3 | 16 / 22 | 590 | −0.01em | Card title, dialog title |
| Headline | 14 / 20 | 510 | −0.005em | Row title, table header (secondary colour) |
| Body | 14 / 21 | 400 | −0.005em | Default UI text, form values |
| Body small / rows | 13 / 19 | 400 (510 for names) | −0.01em | Dense rows 32–36px, sidebar nav, table cells |
| Secondary | 12.5 / 18 | 400 | 0 | Meta, timestamps, helper text |
| Caption / eyebrow | 11 / 15 | 600 | +0.06em, uppercase | Card eyebrows ("SCREEN TIME"), badge text — sparingly |
| Mono | 12.5 / 18 | 400/500 | 0 | Device ID, IP, hashes, shortcut chips |
| Mono stat | 13 / 18 | 500 | 0 | Aligned numeric columns where mono beats tabular sans |

Weights: 400 / 510 / 590 only in dashboard chrome (Linear optical weights — 590 titles read premium where 700 reads blunt; 680 reserved for marketing/hero). If variable Inter is unavailable, fall back 400/500/600 — never synthesise. Material You dashboard: same sizes, Roboto Flex, weights 400/500/700→500 (M3 emphasized = +weight step, display stays 400/500, never bold display).

#### M3 role mapping (Material You theme, desktop-adapted)

Display S 36/44 400 · Headline L 32/40 400 · Headline M 28/36 400 · Headline S 24/32 400 · Title L 22/28 500 · Title M 16/24 500 (+0.15px) · Title S 14/20 500 (+0.1px) · Body L 16/24 400 (+0.5px→0 in Feather; M3's positive body tracking loosens desktop text) · Body M 14/20 400 · Body S 12/16 400 · Label L 14/20 500 · Label M 12/16 500 · Label S 11/16 500. Child desktop in Material You uses Body L 16 as floor for reading (not Body M), Label L for buttons.

### 8.4 Tracking + leading rules (the premium curve)

Tracking tightens as size grows; small caps/mono labels open up. Never track body text positive; never letter-space lowercase labels.

| Size | Tracking | Line-height |
|---|---|---|
| ≥40px display | −0.03 to −0.04em (Geist display to −0.06em) | 1.05–1.12 |
| 28–34px titles | −0.02em | 1.15–1.21 |
| 20–24px | −0.015em | 1.25–1.30 |
| 16–17px body/headline | −0.01em (SF body ≈ −0.025em at 17pt; Inter needs less) | 1.29 UI / 1.41 reading |
| 13–15px rows/subhead | −0.01 to 0 | 1.38–1.46 |
| 12px caption | 0 to +0.01em | 1.33 |
| 11px uppercase eyebrow | +0.06em | 1.36 |
| Mono | 0 (labels +0.02em if uppercase) | 1.45–1.55 terminal |

Line-heights land on a 2px lattice (4px where possible) so rows/cards align to the spacing grid. Paragraph spacing = 0.5× line-height; heading space-before > space-after (headings belong to what follows).

### 8.5 Numbers — tabular rules + stat treatment

- **Tabular everywhere numbers align, change, or compare:** timers, usage columns, percentages, times, counts, prices, table cells, lock clock, stat heroes. `font-variant-numeric: tabular-nums;` (Inter `tnum`). Proportional figures only inside flowing prose ("3 apps" in a sentence).
- **Slashed zero** (`zero` / `ss02` disambiguation) in codes, device IDs, PIN fields, terminal — anywhere 0/O or 1/l/I confusion costs. Not in stat heroes (slashed zero reads technical, stats read human).
- **Stat number treatment (dashboard):** value 32–40px weight 560 tabular, tracking −0.03em, primary colour; unit ("h", "m", "%", "apps") at 45–55% size, weight 500, secondary colour, baseline-aligned, 2px gap; delta chip below/beside in semantic container (▲/▼ glyph + "12% vs yesterday" 12.5px, semantic label colour); label eyebrow above in 11px uppercase tertiary/secondary. Numbers never animate by counting through random digits (jiggle = slop); animate width/opacity, value snaps or tweens with tabular lock.
- **Time durations:** "2h 14m" format in stats (tabular, unit secondary), "2:14" only in timers/clocks. Remaining-time for child: words + number ("45 minutes left"), never bare "0:45" a young child must decode.
- **Alignment:** numeric columns right-aligned (or decimal-aligned), headers match column alignment, IDs/timestamps left in mono. Row IDs in tertiary mono tabular (Linear pattern).

### 8.6 OpenType + rendering settings

```css
:root{
  font-optical-sizing: auto;                 /* Inter/Roboto Flex opsz */
  -webkit-font-smoothing: antialiased;
  text-rendering: optimizeLegibility;
}
body{ font-feature-settings: "kern" 1, "liga" 1, "calt" 1; }
.num, td.num, .stat-value, time{ font-variant-numeric: tabular-nums; }
.code-id, .pin{ font-feature-settings: "tnum" 1, "zero" 1, "ss02" 1; }
.eyebrow{ font-feature-settings: "case" 1; text-transform: uppercase; letter-spacing: .06em; }
/* Optional personality: "cv11" single-storey a for child surfaces only —
   friendlier, closer to how children learn to write 'a'. Test with real
   reading material before committing; dashboard keeps default double-storey. */
.child-surface{ font-feature-settings: "kern" 1, "liga" 1, "calt" 1, "cv11" 1; }
```

Terminal: JetBrains Mono 14/1.5, ligatures (`calt`) ON in Code editor, OFF in raw terminal output/log views (ligatures must never disguise what a command actually printed — a child learning Linux must see `!=` as typed when reading errors; editor-only is the safe split). Cursor block/beam in accent; selection = theme selection-bg.

### 8.7 Linux reality vs web prototype loading

**Web prototype (now):** self-host variable WOFF2 — InterVariable (~350KB) + InterVariable-Italic, Roboto Flex variable, JetBrains Mono variable; `font-display: swap`; preload the sans; subset Latin + Bengali/Arabic fallback via Noto (do not subset away OpenType features; renamed-family rule if subsetting Inter). Geist via Google Fonts/npm `geist` if dashboard display option adopted. Total font payload target ≤700KB for all five themes (themes share faces; Material You adds Roboto Flex only).

**Real laptop (Artix/Arch-family):** bundle/install `inter-font`, `ttf-jetbrains-mono`, `noto-fonts`, `noto-fonts-cjk`, `noto-fonts-emoji` (Arch package names; equivalents elsewhere: `fonts-inter`, `fonts-jetbrains-mono`, `fonts-noto-core` on Debian/Ubuntu). Roboto Flex + Geist are not in every repo — bundle the OFL variable TTFs in the Feather image under `/usr/local/share/fonts/feather/` + fontconfig alias file mapping `sans-serif → Inter → Noto Sans`, `monospace → JetBrains Mono → Noto Sans Mono`. Cantarell/Ubuntu may exist on the system; fontconfig priority must place Inter first or GTK apps will drift. Verify with `fc-match sans`, `fc-match monospace`, `fc-list | grep -i inter` in install tests. Hinting: `hintslight`, RGB subpixel only if panel known; grayscale antialiasing default (glass/blur surfaces + subpixel fringing = dirty edges). Font scaling: shell respects a parent-set text-size step (100/112/125%) multiplying the child scale — Dynamic-Type-style, layout must survive 125% without truncation of essential labels.

**Licences:** Inter, Roboto Flex, Geist, JetBrains Mono, Fira Code, Noto — all OFL/free to bundle. SF Pro + Google Sans — reference/stack-name only, never bundled. Ubuntu font — Ubuntu Font Licence, stack-name only.

---

## 9. Implementation snippets (drop-in)

```css
/* Theme tokens — Glass Dark shown; other themes swap values per §4–§7 tables */
[data-theme="glass-dark"]{
  --bg-base:#101014; --bg-grouped:#17171C; --bg-elevated:#1C1C21;
  --bg-container:#222228; --bg-container-high:#2A2A32; --bg-container-highest:#33333D;
  --bg-inset:#0B0B0F;
  --glass-sidebar:rgba(23,23,28,.72); --glass-toolbar:rgba(16,16,20,.68);
  --glass-popover:rgba(42,42,50,.84); --glass-blur:28px; --glass-saturate:180%;
  --hairline:rgba(255,255,255,.09); --hairline-strong:rgba(255,255,255,.16);
  --fill-hover:rgba(255,255,255,.06); --fill-pressed:rgba(255,255,255,.10);
  --fill-selected:rgba(10,132,255,.16);
  --text-primary:#F5F5F7; --text-secondary:#B8B8C0; --text-tertiary:#8E8E99;
  --accent:#0A84FF; --accent-fill:#0066D6; --accent-fill-hover:#0071E3;
  --accent-text:#409CFF; --on-accent:#FFFFFF;
  --accent-container:rgba(10,132,255,.16); --on-accent-container:#8FC4FF;
  --success:#30D158; --warning:#FFD60A; --danger:#FF6961; --info:#64D2FF;
  --success-dot:#30D158; --warning-dot:#FFD60A; --danger-dot:#FF453A; --info-dot:#64D2FF;
  --success-container:rgba(48,209,88,.14); --warning-container:rgba(255,214,10,.13);
  --danger-container:rgba(255,69,58,.15); --info-container:rgba(100,210,255,.14);
  --chart-1:#5B8DEF; --chart-2:#FF8A5B; --chart-3:#3ECF8E; --chart-4:#BF7BF2;
  --chart-5:#FFC24B; --chart-6:#4CC9D8; --chart-7:#F27BB5; --chart-8:#A8B8C8;
  --focus-ring:#409CFF; --selection-bg:rgba(10,132,255,.32); --selection-text:#F5F5F7;
  --shadow-card:0 1px 2px rgba(0,0,0,.28);
  --shadow-popover:0 12px 40px rgba(0,0,0,.48),0 2px 8px rgba(0,0,0,.32);
  --wallpaper:
    radial-gradient(120% 90% at 82% -10%, rgba(64,110,255,.42) 0%, rgba(64,110,255,0) 55%),
    radial-gradient(90% 80% at 8% 108%, rgba(94,60,220,.30) 0%, rgba(94,60,220,0) 55%),
    linear-gradient(160deg,#1A1B2E 0%,#12121E 42%,#0B0B12 100%);
}
.glass{ background:var(--glass-sidebar);
  backdrop-filter:blur(var(--glass-blur)) saturate(var(--glass-saturate));
  -webkit-backdrop-filter:blur(var(--glass-blur)) saturate(var(--glass-saturate));
  border:1px solid var(--hairline);
  box-shadow:inset 0 1px 0 rgba(255,255,255,.08); } /* dark themes; light: rgba(255,255,255,.65) */
:focus-visible{ outline:none;
  box-shadow:0 0 0 2px var(--bg-base), 0 0 0 4px var(--focus-ring); }
::selection{ background:var(--selection-bg); color:var(--selection-text); }
@media (prefers-reduced-transparency: reduce){
  :root{ --glass-sidebar:var(--bg-grouped); --glass-toolbar:var(--bg-base);
         --glass-popover:var(--bg-container-highest); }
  .glass{ backdrop-filter:none; -webkit-backdrop-filter:none; }
}
```

Builder must emit the equivalent `[data-theme="glass-light"|"material-you"|"ios"|"emerald"]` blocks verbatim from the §4–§7 tables (Material You + `--font-sans` override + secondary/tertiary container tokens; Emerald + `--hairline-gold` + `--accent-2`). No component-level hex anywhere — grep for `#[0-9a-f]{6}` outside theme blocks should return only chart/wallpaper definitions inside them.

---

## 10. QA checklist (colour + type)

1. Screenshot every screen in **all five themes**; check sidebar-dimmer-than-canvas, card ladder visible but quiet, one accent only.
2. Contrast-audit primary/secondary on base, card, glass-over-brightest-wallpaper-stop; tertiary only where permitted (⚠️ Glass Light/iOS).
3. White-text-on-accent-fill, gold-button dark text, semantic banner pairs — computed, not eyeballed.
4. Charts: direct labels, ≤5 default series, colourblind simulation (deuteranopia/protanopia), grayscale print sanity, axis text readable.
5. Type: no size outside scale tables; weights ∈ {400,500/510,590/600,700 titles-only}; tabular on all stats/timers/columns; no ALL-CAPS body; child body ≥15px, dashboard rows 13px.
6. Focus ring visible on glass, accent fill, gold fill, wallpaper; selection legible; disabled paired with reason.
7. Fonts actually loaded (not fallback): check Inter opsz + tabular rendering, Roboto Flex in Material You, JetBrains Mono in terminal; `fc-match` on device; Bengali/Arabic/emoji fallback renders via Noto.
8. Wallpaper quiet zones: dock/top-bar/lock-clock areas meet contrast with glass tokens; grain/banding check on the actual cheap panel.
9. Reduce Transparency + 125% text size + increased-contrast pass without layout breakage or essential-label truncation.

---

## 11. Sources

Apple colour/materials/typography (semantic roles, background levels, label/separator alphas, system grays/tints, material thickness, SF scale/tracking, size floors):
- https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/guidelines/foundations/color.md
- https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/guidelines/foundations/typography.md
- https://github.com/sudewajay/apple-design-skill/blob/HEAD/apple-design/references/hig-foundations.md
- https://github.com/milistu/agent-skills/blob/HEAD/skills/apple-human-interface-guidelines/reference/foundations/typography-guidelines.md
- https://puppertino.com/docs/typography/

Material 3 (HCT tonal palettes, role→tone mapping, surface containers, state layers, type roles, Roboto Flex/Google Sans):
- https://github.com/hamen/material-3-skill/blob/HEAD/skills/material-3/references/typography-and-shape.md
- https://github.com/mpfaffenberger/skill-research/blob/HEAD/design/material-ui/SKILL.md
- https://skillmd.com/skills/intense-visions/design-material-design-3-2
- https://github.com/ujjwal-gowda/specimen/blob/HEAD/public/design-md/material3.md
- https://pego.ink/skills/material-design/

Open palettes (Catppuccin, Tokyo Night, Nord, Gruvbox, Rosé Pine hexes):
- https://raw.githubusercontent.com/catppuccin/wezterm/65078e846c8751e9b4837a575deb0745f0c0512f/catppuccin.lua
- https://deepwiki.com/catppuccin/emacs/5-color-palette-reference
- https://herdrai.com/themes/
- https://forgejo.auragan.fr/AlexAuragan/dotfiles/src/branch/master/TODO.md
- https://makecolor.cc/palettes/collections/themes/
- https://github.com/claudejaune/omaseek/blob/HEAD/packages/omaseek-themes/themes.md

Emerald + gold:
- https://madegooddesigns.com/luxury-color-palettes/
- https://hueatlas.com/color-palettes/art-deco-color-palette/
- https://filmora.wondershare.com/video-creative-tips/gold-dark-green-color-palette.html

Linear / Vercel-Geist (near-monochrome grammar, hairlines, 13px rows, optical weights, Geist scale/tracking/colours):
- https://github.com/CasualOffice/doc-hub/blob/HEAD/docs/ui-research/01-reference-spas.md
- https://oh-my-design.kr/design-systems/linear.app
- https://github.com/donovinsims/agent-ui/blob/HEAD/src/imports/linear-app-DESIGN.md
- https://brands.nickharty.com/vercel
- https://design.ropean.org/themes/vercel/design/

Inter / mono faces (features, tabular, slashed zero, opsz, JetBrains Mono vs Fira Code metrics):
- https://github.com/rsms/inter
- https://interfont.org/guide/inter-font-opentype-features/
- https://interfont.org/guide/inter-font-css/
- https://font.io/blog/best-fonts-for-coding
- https://fontcompressor.com/blog/fira-code-vs-jetbrains-mono

Charts / contrast (WCAG thresholds, Okabe–Ito values and their light-bg failures):
- https://data-illustrator.com/colorblind-friendly-charts-palettes-and-tips/
- https://usefuldatatips.com/tips/visualization/chart-accessibility-wcag
- https://scifigure.org/blog/scientific-color-palettes

Linux font availability (Arch/Artix package names, fontconfig, Noto/Cantarell/Ubuntu/Inter):
- https://www.linuxdoc.org/HOWTO/Font-HOWTO.html
- https://emdash.nvimer.org/posts/cjk-fonts-arch-linux
- https://www.sigmablogger.com/modernizing-linux-typography-ditching-legacy-microsoft-fonts-across-distros-and-desktop-environments-fedora-ubuntu-mint-arch-os/

*Token values in §3–§7 are Feather design decisions derived from the references above (reasoning stated per token); contrast ratios computed via WCAG relative-luminance formula. Research claims trace to the URLs listed; palette hexes quoted from upstream palette sources.*
