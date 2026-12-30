# Feather — UI references consulted

Researched 2026-12-29 via web search. Only URLs returned verbatim by the
search/fetch tools are cited; nothing was invented. Where an official page
was reachable only through a secondary summary, that is stated.

## Apple Human Interface Guidelines

- **Typography — Apple Developer Documentation**
  https://developer.apple.com/design/human-interface-guidelines/typography
  Taken: macOS default text 13 pt / minimum 10 pt; iOS default 17 pt /
  minimum 11 pt; avoid light weights (prefer Regular/Medium/Semibold/Bold);
  minimise typefaces; SF is Apple's sans, New York its serif. Feather maps
  SF → Inter (closest free, metric-friendly neo-grotesque) and keeps the
  13 px bar / 11 px floor discipline.
- **Accessibility — Apple Developer Documentation**
  https://developer.apple.com/design/human-interface-guidelines/accessibility
  Taken: contrast floors (4.5:1 up to 17 pt, 3:1 large/bold); control sizes
  (macOS default 28×28 pt, minimum 20×20 pt; iOS 44×44 pt). Feather bar
  height 36 px with ≥28 px hit areas follows the macOS figure, enlarged
  slightly for a child.
- **Materials (canonical URL surfaced inside a secondary index)**
  https://developer.apple.com/design/human-interface-guidelines/materials
  via https://apple.raintree.technology/topics/materials
  Taken: material thickness ladder (ultra-thin/thin/regular/thick);
  "don't use Liquid Glass in the content layer"; thicker = more contrast,
  thinner = more context; vibrant label colours on materials instead of
  hardcoded grey. This is the rule behind Feather's opaque terminal/content
  and translucent chrome only.
- **Frosted Glass in iOS and macOS Design** (secondary, concrete CSS values)
  https://www.blurscreens.com/blog/frosted-glass-in-ios-and-macos-design
  Taken: light sidebar ≈ white 60–70% + blur 20 px + saturate 180%; dark
  sidebar ≈ near-black 55–65%; widget white 15–25%, radius 20–24 px;
  vibrancy = blur + saturation boost so wallpaper colour stays lively;
  "glass is for chrome, not content"; Reduce Transparency makes materials
  solid. Feather cannot blur (vanilla Sway), so the blur+saturate is baked
  into the wallpaper and panels sit at the top of the opacity range.
- **Apple's Liquid Glass: the HIG materials guide** (secondary summary)
  https://imasters.com/design-ux/apples-liquid-glass-what-the-hig-requires-for-ios-ipados-and-macos
  Taken: regular vs clear material; 35% dimming layer over bright
  backgrounds for clear glass; limit glass to the most important functional
  elements. Feather uses the equivalent: a pre-dimmed lock wallpaper.
- **Apple system colours** (secondary compilations of HIG values; Apple
  notes documented values are for design reference and may fluctuate)
  https://github.com/elevatormusic/apple-hig/blob/HEAD/skills/apple-hig/references/design-tokens.md
  https://github.com/intense-visions/harness-engineering/blob/HEAD/agents/skills/codex/design-apple-hig/SKILL.md
  https://www.brand-atoms.com/palettes/apple/
  Taken: systemBlue #007AFF light / #0A84FF dark; label #000000/#FFFFFF;
  secondaryLabel rgba(60,60,67,0.6) / rgba(235,235,245,0.6); tertiaryLabel
  0.3 alpha; systemGray ramp #8E8E93, #AEAEB2/#636366, #C7C7CC/#48484A,
  #D1D1D6/#3A3A3C, #E5E5EA/#2C2C2E, #F2F2F7/#1C1C1E; systemBackground
  #FFFFFF/#000000, secondary #F2F2F7/#1C1C1E; systemRed #FF3B30/#FF453A;
  systemGreen #34C759; systemOrange #FF9500. Canonical source named inside
  the brand-atoms page: https://developer.apple.com/design/human-interface-guidelines/color
- **Liquid Glass design summary** (secondary)
  https://github.com/ujjwal-gowda/specimen/blob/HEAD/public/design-md/liquid-glass.md
  Taken: neutral glass + single blue tint; label #1D1D1F (Apple's warm
  near-black used on apple.com), secondary #48484A, grouped background
  #F2F2F7. Feather uses #1D1D1F instead of pure black for text.

## Google Material 3 / Material You

- **Shape scale (official M3)**
  https://m3.material.io/blog/android-stable-release-1-7-0
  Taken: None 0, Extra Small 4, Small 8, Medium 12, Large 16,
  Extra Large 28 dp, Full (pill).
- **Dialogs specs (official M3)**
  https://m3.material.io/components/dialogs/specs
  Taken: container radius 28 dp, padding 24 dp, button gap 8 dp, icon 24 dp.
  Feather launcher/notifications borrow the padding discipline at a
  slightly smaller radius (20/16) to sit between Apple and M3.
- **Switch specs (official M3)**
  https://m3.material.io/components/switch/specs
  Taken: track 52×32 dp full-radius, handle 16→24 dp, target 48 dp.
  Recorded for the Parent Dashboard toggles; not used in desktop configs.
- **M3 foundations summary** (secondary)
  https://github.com/ephk15/design-guidelines/blob/HEAD/skills/m3-material/m3-foundations/SKILL.md
  Taken: five colour roles from one seed, tonal palettes 0–100, on-colour
  pairs guarantee contrast; type groups display/headline/title/body/label;
  shape scale as above; body never below ~12 sp.
- **M3 baseline tokens summary** (secondary)
  https://github.com/mpfaffenberger/skill-research/blob/HEAD/design/material-ui/SKILL.md
  Taken: baseline primary #6750A4, primary-container #EADDFF light /
  #4F378B dark, surface #FEFBFF/#1C1B1F, surface-container #F3EDF7/#211F26,
  on-surface #1C1B1F/#E6E1E5, on-surface-variant #49454F/#CAC4D0, outline
  #79747E/#938F99; type scale (Display L 57/64 … Body M 14/20, Label L
  14/20 Medium); 4 dp spacing grid; tonal elevation over heavy shadow.
- **Material You token summary** (secondary)
  https://github.com/onstonboy/cursorflow/blob/HEAD/.agents/uiux_reference/landing_page_prompts/11-material-design.md
  Taken: pill buttons/chips, tonal surfaces instead of stark white,
  secondary-container #E8DEF8, tertiary #7D5260, state-layer opacity idea.
- **M3 motion tokens** (secondary, consistent across three sources)
  https://github.com/danieldevfull/material-design-3-skill/blob/HEAD/material-design-3/references/motion.md
  https://www.expressivecss.com/css-transitions.html
  https://github.com/greykaizen/m3x-motion-recipes/blob/HEAD/docs/recipes/01-easing-tokens.md
  Taken: standard cubic-bezier(0.2,0,0,1); emphasized-decelerate
  (0.05,0.7,0.1,1) for entering; emphasized-accelerate (0.3,0,0.8,0.15)
  for leaving; durations short 50–200 ms, medium 250–400 ms, long
  450–600 ms. Feather uses only short/medium, and almost no animation at
  all on the desktop (potato + calm for a child).

## Sway / Waybar rices and renderer reality

- **Coutons/sway-ricing** (real Fedora Sway dotfiles)
  https://github.com/Coutons/sway-ricing/blob/main/README.md
  Taken: slim transparent Waybar (height 28) with rounded pills, 2 px gaps,
  autostart swaybg + waybar + mako + swayidle. Feather keeps the pattern,
  raises bar to 36 px and gaps to 8 px for a child, drops sysinfo/power
  modules a child does not need.
- **SwayFX** (fork adding blur/rounded corners/shadows)
  https://github.com/wlrfx/swayfx
  Taken as a *negative* reference: blur, anti-aliased rounded window
  corners and shadows exist only in this fork (`blur`, `corner_radius`,
  `layer_effects "waybar" blur enable; corner_radius 20`). Vanilla Sway
  has none of these, and Feather must not depend on a fork on Artix/HD 620
  — hence fake glass. If SwayFX is ever adopted, those exact keys are the
  upgrade path, commented in the sway config.
- **Waybar Configuration Guide** (secondary)
  https://medium.com/@ahmer.mansoor/waybar-configuration-guide-c5eab634eb2f
  Taken: config at ~/.config/waybar/, rgba bar background + border-radius
  pattern. Feather deliberately does *not* round the full-width menu bar
  (macOS menu bars are flush); rounding lives on the pills inside it.
- **Garuda Sway rounded-corner thread** (real-world config anatomy)
  https://forum.garudalinux.org/t/how-to-remove-waybar-rounded-corners/38848
  Taken: Waybar CSS radius and compositor layer radius are two separate
  layers; per-corner radius properties exist. Confirms vanilla-Sway
  rounding is CSS-only inside the bar surface.

## What Feather deliberately did not copy

- Liquid Glass refraction / real backdrop blur — impossible on vanilla
  Sway, expensive on HD 620. Baked into wallpaper instead.
- M3 baseline purple seed #6750A4 as the accent — reads adult/brand-y;
  Feather's single accent is Apple systemBlue, with M3 supplying the
  tonal-container mechanics and shape/type/motion scales.
- Nerd Font icon glyphs in the bar — extra font, fragile on a fresh Artix
  install; Feather uses text labels (macOS menu-bar-like) instead.
- Power/session modules, CPU/RAM readouts, exit bindings — child surface.
