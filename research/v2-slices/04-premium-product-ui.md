# Feather v2 — 04 · Premium product UI beyond OS + anti-slop analysis

> Slice: Linear, Raycast, Arc, Things 3, Craft, Notion Calendar, Vercel/Geist, Supabase, Stripe — what separates premium from AI slop, with numbers. Applied to Feather child desktop + Parent Dashboard.
> Verdict on v1 (1/10, "slop") is the brief: potato constraints are lifted, so there is no excuse left for fake glass, repeated cards, emoji icons, or invented metrics. Premium is not a theme. Premium is restraint + density done right + every state finished + speed you can feel.

---

## 0. The one-sentence definition

**Premium = one accent, one type voice, hairline structure, real data at real density, and interaction feedback in <100ms — with nothing on screen that cannot explain its job.**

Every reference below converges on the same formula, stated differently:

- Linear: "precise, fast, quiet, engineered" — near-black canvas, hairlines, colour rare and meaningful, dense-but-calm 36–40px rows.
- Raycast: speed as identity — sub-16ms frame budget, keyboard gesture replaces pointer hunting.
- Things 3: colour saved for action — blue appears in only three places; everything else is ink on paper.
- Geist/Vercel: every colour step has one job; elevation is a named material, not a shadow you invent per card.
- Stripe: trust through clarity — hierarchy by typography and whitespace, not colour; five numbers, monochrome sparklines, colour only for status.
- Supabase: separation through line, not gap or shadow — flat hairline panels on charcoal, one emerald pulse.
- Craft / Notion Calendar: borderless content on a quiet page; structure hidden until needed; hierarchy from scale contrast, not boxes.

Slop is the inverse: **distributional convergence** — the statistical average of tutorials (purple gradient, rounded-2xl cards, emoji, glow) stacked with nothing edited out. Sources in §11.

**Feather translation — two surfaces, two densities, one system:**

|  | Child desktop | Parent Dashboard |
|---|---|---|
| Reference centre | Things 3 + Craft + Arc Spaces | Linear + Stripe + Supabase + Geist |
| Density | Low–medium. Big targets, few choices, calm | High. Tables, timelines, settings rows |
| Type base | 15–16px body, 20–28px headings | 13–14px body, 20–24px page title |
| Colour | Warm neutral + ONE Feather accent + app-icon colour (content, not chrome) | Neutral (light or charcoal) + ONE accent + status only |
| Motion | Gentle, spatial, 200–300ms springs; completion moments | Instant, 100–160ms; optimistic updates; no bounce |
| Keyboard | Discoverable, forgiving (search/launcher first) | Keyboard-first (Cmd/Ctrl-K, mnemonics, keycaps shown) |
| Failure mode to avoid | Babyish rainbow slop / gamified clutter | SaaS-template slop / fake KPI cards |

If both surfaces look like the same Tailwind dashboard at different font sizes, we have failed. They share tokens (radius, spacing, icon stroke, state logic), not layout.

---

## 1. Reference teardowns — steal the mechanism, not the skin

### 1.1 Linear — density without crowding

Measured from Linear's published CSS / embedded app shells:

- **Surface ladder (dark):** `#08090A → #0F1011 → #141516 → #191A1B`, hover `#1C1C1F`, pressed/selected `#232326`. Steps are tiny (~2–3% lightness). Layers are read by edge, not by contrast jump.
- **Borders:** 1px, `rgba(255,255,255,0.05)` default hairline, `0.08` strong/edge-highlight; solid equivalents `#23252A` / `#34343A`. Cards add `inset 0 1px 0 rgba(255,255,255,0.08)` top inner light — "glass pane lit from above" without blur.
- **Text ladder:** primary `#F7F8F8`, secondary `#D0D6E0`, tertiary `#8A8F98`, quaternary `#62666D`. Most UI text lives at tertiary; primary is rationed. That rationing is why dense rows feel calm.
- **Type:** Inter Variable, weights **400 / 510 / 590 / 680** — never true bold for titles. In-app text is mostly **13px** ("Do not go bigger to make it readable; increase contrast instead"), mini 13/1.5, small 14/1.5, regular 15/1.6, titles 17/20/24/32… tracking −0.01em at UI sizes, −0.022em at display.
- **Geometry:** 4px base grid (4/8/12/16/24/32/48/64); sidebar 220–240px, sidebar rows **28px**, issue rows **36–40px**, controls **32px** (24 compact / 40 marketing), button radius **6px**, card radius **12px**, keycaps 20px tall / 4px radius.
- **Icons:** custom 16px set, **1.5px stroke**, rounded caps, default `#8A8F98`, active `#F7F8F8`. Status/priority are the only coloured icons.
- **Motion:** quick **100ms**, regular **250ms**, ease-out-quart `cubic-bezier(0.165,0.84,0.44,1)` / expo `(0.19,1,0.22,1)`. No bounce. Menus rise 4px + fade in 150–250ms. Hover = lighten one surface step, 100ms.
- **Keyboard grammar:** Cmd-K palette (640px, radius 12, 48px search, 40px rows) is the real product; single-letter mnemonics (S status, A assignee, C create, `G I` sequences), `?` cheat sheet, and — critically — **shortcuts printed in menus** so mouse users learn them on the way to the command.
- **Speed as design:** optimistic UI, skeleton-over-spinner, local-first; loads <200ms, transitions <100ms in teardowns. "One really good way" beats configurable surfaces; defaults are the product.

**Steal for Feather Parent:** surface ladder, hairline opacities, 13px/28–36px density, printed shortcuts, optimistic toggles.
**Do NOT steal:** indigo `#5E6AD2` as Feather accent (instant Linear cosplay + purple-slop adjacency), dark-only, 13px for the child.

Sources: https://brands.nickharty.com/linear · https://github.com/donovinsims/agent-ui/blob/HEAD/src/imports/linear-app-DESIGN.md · https://www.925studios.co/blog/linear-design-breakdown-saas-ui-2026 · https://blakecrosley.com/guides/design/linear · https://interfacelineage.com/linear-keyboard-first-multiplayer

### 1.2 Raycast — the launcher is the product

- **Gesture:** `⌥Space → type 3 chars → ↵`, with `⌘K` opening a secondary Action Panel. Primary intent (Enter = most probable action) is separated from secondary actions (Cmd-K list with shortcut badges). Progressive disclosure, two tiers, never a toolbar of everything.
- **Performance bar:** 16.6ms frame budget (60fps), fuzzy match over tens of thousands of items in <2ms in teardowns, local-first in-memory index — no network per keystroke. Latency is a design defect, not an engineering footnote.
- **Form:** floating translucent panel, dark surfaces `#0D0D0D / #171717 / #1F1F1F`, border `#262626`, one coral accent `#FF6363`, buttons/inputs 36px / 8px radius, keycap chips ~12px mono on raised surface with 1px border / 4px radius and a physical-key gradient.
- **Consistency as trust:** thousands of extensions share one component kit, so every result row looks/behaves identically.

**Steal for Feather child:** launcher/search as primary navigation (type-to-find app/site/video), Enter = open, secondary actions behind one obvious key/button, results as identical rows (icon + name + hint), instant local filtering. This is how a child with an allowlist still feels powerful instead of fenced.
**Steal for Parent:** Cmd-K over apps/sites/rules/settings; action panel pattern for per-app actions (Allow / Limit / Schedule / Block) instead of icon-button soup on every row.
**Do NOT steal:** coral-red, dark-glass floating panel as decoration, developer jargon in result subtitles.

Sources: https://builtux.com/raycast-command-bar-ux-keyboard-first-navigation-2026/ · https://www.taylormade-portfolio.com/design-md/raycast.html · https://github.com/opencoworkai/open-codesign/blob/HEAD/apps/desktop/resources/templates/brand-refs/raycast/DESIGN.md

### 1.3 Arc — chrome recedes, contexts are spatial

- Vertical sidebar (readable titles, pinned favourites) replaces horizontal tabs; **Spaces** separate mental contexts, each with its own colour identity while chrome stays muted so content provides variety.
- Command Bar (Cmd-T) is universal: tabs + history + actions in one overlay; no URL bar / new-tab page clutter. "Little Arc" = match interface weight to task; not everything needs full chrome.
- Sidebar collapses (240px → ~48px in pattern teardowns, hover to peek), transitions are spatial/springy, colour morphs between Spaces.

**Steal for Feather child:** Spaces = School / Create / Play / Videos (parent-defined), each with a restrained tint on the sidebar/workspace indicator only — not a full rainbow re-theme per Space. Pinned favourites row = parent-approved essentials. Peek/preview for videos/sites without full navigation.
**Do NOT steal:** novelty for its own sake, hidden-everything chrome a child/parent cannot discover, per-Space gradients.

Sources: https://blakecrosley.com/guides/design/arc · https://github.com/christophevanengelen/unfold/blob/HEAD/research/premium-ui-research-2025.md

### 1.4 Things 3 — restraint + tactile completion

- Pure white page, pale cool-grey sidebar, **one blue in exactly three places**: Magic Plus button, ticked checkbox, selected row. "Wherever you see it, something can be done or has just been done."
- Almost no borders/dividers, no decorative icons; hierarchy from typography + spacing. Headings sit directly on canvas — no card, no background.
- Interaction is the personality: to-do expands **in place** into a white card (notes/checklist/tags) with short quiet motion; checkbox fill + strike is physically satisfying; Magic Plus can be dragged to the exact insertion point; progressive disclosure tucks detail until needed.
- Two Apple Design Awards; gold standard cited across premium-UI research for satisfying completion micro-animation.

**Steal for Feather child:** accent-as-verb rule (accent = tappable/done/selected, nowhere else); in-place expansion (app tile → detail sheet in place, video card → player, task → checklist) instead of page jumps; one satisfying completion moment (finished lesson/video/task) — earned, not confetti on every click.
**Steal for Parent:** headings on canvas, lists without card-per-row; if a section needs a box to be understood, the hierarchy is broken — fix type/spacing first.
**Do NOT steal:** pure-white clinical canvas for a child desktop (warm it), square checkboxes as a gimmick.

Sources: https://designbycurio.com/learn/things-3-cultured-code-2017 · https://github.com/christophevanengelen/unfold/blob/HEAD/research/premium-ui-research-2025.md · https://github.com/kunal-raj-dev/solis-ultimate-productivity-tracker/blob/HEAD/docs/research/SOLIS_FRONTEND_UIUX_ANTI_AI_SLOP_RESEARCH.md

### 1.5 Craft — borderless blocks, cards only when a block is a place

- Quiet page: single column of **borderless blocks** on white (`#FCFCFD` light / `#1A1A1E` dark, never pure black/white clinical); structure hidden until needed.
- The signature move: when a block becomes a subpage, it becomes a **rounded cover card** (photo/gradient cover, heavy title, excerpt). Card = "this is a place you can enter", not "this is a paragraph".
- Editorial type hierarchy (title ~28pt extrabold → H1 24 → H2 20 → H3 17 → body 16 in teardowns), generous radii 10–20pt on cards/sheets, soft shadows **only under overlays**, one blue for actions, `/` inserter + long-press block actions, native-first sub-50ms feel.

**Steal for Feather:** video library / reading library as cover cards (real thumbnail, title, duration — card means enterable place); everything else borderless rows/text. Parent-curated collections = Craft subpage cards with real cover art, not pastel icon tiles.
**Do NOT steal:** blue→purple gradient (`#2F5BEA → #6E56CF`) as primary-action fill — in 2026 that reads as AI-slop tell #1 regardless of Craft's legitimate history; emoji document icons as system iconography.

Sources: https://designbycurio.com/learn/craft-docs-2020 · https://blakecrosley.com/guides/design/craft · https://www.aiwebstyle.com/styles/craft.html

### 1.6 Notion Calendar (Cron) — scale contrast + keyboard calendar

- Hierarchy by **extreme type scale**: 64px headline next to 12px label (5.3:1) vs typical SaaS 1.5:1; 11px time labels and display type in one family (NotionInter); label-style section headers (12px, medium, tracked, uppercase — used sparingly as architecture, not decoration).
- Warm ink `#37352F`, gallery-white canvas, hairline grey dividers, one blue `#2383E2`; small radii (3px inputs, 4px buttons, 12px cards); 4px base unit.
- Keyboard-first inherited from Cron: arrows navigate, `n` new, `g` go-to-date — whole surface works without mouse; integration indicators small and expandable ("available, not visible").

**Steal for Feather Parent:** schedule/allowance timeline with Notion-Calendar discipline — time labels 11–12px tabular, day headings large, blocks as flat tinted rectangles with 4–6px radius and direct labels, keyboard navigable week grid. Scale contrast on Parent home: one big number (today's usage / time left) + tiny labels, not six equal KPI cards.
**Do NOT steal:** uppercase tracked labels on every section (slop tell when repeated), playful illustration tiles in a control surface.

Sources: https://blakecrosley.com/guides/design/notion-calendar · https://curated.design/styles/notion-calendar/

### 1.7 Vercel / Geist — functional steps, materials, shadow-as-border

- **Colour by job:** 10-step scales, fixed roles — 100 default bg, 200 hover bg, 300 active bg, 400 default border, 500 hover border, 600 active border, 700 high-contrast bg, 800 its hover, 900 secondary text/icons, 1000 primary text/icons. Background-100 for almost everything, background-200 sparingly. You never pick a grey by taste; you pick a job.
- **Materials, not ad-hoc shadows:** base/small 6px radius, medium/large/menu/modal 12px, fullscreen 16px, tooltip 6px — each preset bundles radius + fill + stroke + shadow. Elevation is encoded once.
- **Shadow-as-border:** `box-shadow: 0 0 0 1px rgba(0,0,0,0.08)` hairline ring + layered soft elevation, e.g. raised = ring + `0 2px 2px rgba(0,0,0,0.04)` + `0 8px 8px -8px rgba(0,0,0,0.04)`. Border `#EBEBEB` on `#FAFAFA` ground, ink `#171717` (never pure black text on pure white).
- **Type:** Geist Sans + Geist Mono; display tracking −2.4px at 48px (−5%), weight caps at 600; UI sizes 12/13/14/16; mono for code/technical labels/numbers that must align. **Nested corners are concentric:** child radius = parent radius − gap, never larger.
- Accent blue `#0070F3` used as punctuation (focus/link/status), primary CTA is ink `#171717` pill — brand colour does not fill every button.

**Steal for Feather:** adopt Geist's *role system* wholesale for Parent (bg/hover/active/border/text steps in both themes), material presets (see §3.3), concentric radii, ink-primary buttons with accent reserved for focus/selection/status. This single decision kills 80% of slop (random greys, random shadows, random radii).
**Do NOT steal:** Geist font as identity without a reason + mesh-gradient hero; pill-everything marketing CTAs inside a dense dashboard (two pill scales must never mix in one screen).

Sources: https://www.unfairly.ai/brand-guidelines/vercel/ · https://credo-motion.vercel.app/research/vercel · https://open-design.ai/plugins/design-system-vercel/ · https://www.shadcn.io/design/vercel

### 1.8 Supabase — charcoal flat panels, one emerald pulse (already Yunus-approved reference)

- Dark dashboard: canvas `#121212`/`#171717`, panel `#1C1C1C`, borders `#2E2E2E`/`#363636`, text `#EDEDED`/`#FAFAFA`, muted `#898989`/`#A0A0A0`, accent emerald `#3ECF8E` for primary/active/positive only.
- **Almost no shadows in dark theme**; separation by 1px border + surface step. Focus = border colour change, no glow ring (in marketing teardowns: green border IS the focus indicator).
- Radius: 4 badges / 6 inputs / 8 cards / 12 modals / 9999 pill primary CTA; spacing 4px base (4/8/12/16/24/32/48); card padding 24px, dense blocks 16–24px inside dramatic section gaps.
- Three-mode sidebar, flat hairline panels — the proportions Yunus already demanded be matched exactly in prior work. Feather Parent dark theme should honour this lineage without becoming a Supabase clone (different accent, different sidebar destinations).

Sources: https://racks.stacknet.org/repo/8a5e519b-01a8-412e-b9a3-57b8ab2c97df · https://stylr.dev/styles/supabase · https://app.byq.supply/styles/brand/supabase

### 1.9 Stripe — calm under high stakes

- Hierarchy by typography + whitespace, not colour. Home shows **five numbers** + monochrome sparklines; no chart grid, no widget customisation theatre. Colour reserved for status (green succeeded / red failed / yellow pending).
- Type discipline: ~4–6 sizes, 2 weights in dashboard teardowns (labels 12/400, body/data 14/400, headings 14/500–16/600, page 20–24/600; hero metric ~40/600 with 24px card padding); **4px baseline grid relentlessly** (4/8/12/16/20/24/32/48 — no 10px padding, no 14px margin).
- Table comfort: rows ~56px in transaction-table teardowns (denser 40–48px is fine for Feather settings/app rows; the lesson is *one* row height per table, 16px horizontal padding, amount/key column at 500, rest 400, tabular numerals).
- Multi-layer blue-tinted shadows on marketing (`rgba(50,50,93,0.25)` + `rgba(0,0,0,0.1)`); dashboard itself is boring on purpose — sidebar 14px labels, 4px active radius, no nav animation, no gradients in chrome.
- Microcopy tells exactly what happened and what to do next; navigation organised by user jobs, not system architecture; search spans all object types.

**Steal for Feather Parent:** job-based nav (Today / Apps & Sites / Schedule / Videos / Requests / Settings — not "Policy Engine / Telemetry / Enforcement"), five-number home, precise microcopy for blocks/limits ("Paused until 4:00 PM — school hours" not "Access restricted"), tabular time numbers everywhere.
**Do NOT steal:** Stripe purple/indigo gradient, lavender fintech wash.

Sources: https://www.925studios.co/blog/stripe-dashboard-design-breakdown · https://empire-ui.com/blog/stripe-inspired-ui-patterns · https://www.getdesignmd.org/design/stripe

---

## 2. Information density done right

Density is not "more cards". Density is **more true facts per screen at lower visual cost**.

Rules:

1. **Rows over cards for lists.** Apps, sites, videos-in-list, requests, usage-by-app, settings: rows with hairline dividers. A card per row is slop tell "rectangular cards everywhere" and wastes ~40% vertical space on padding/borders.
2. **One row height per list.** Parent app/site rows 44–48px (icon 20–24 + name 14/500 + meta 12–13 tertiary + right-aligned usage tabular + state control). Child app rows/tiles larger (56–64px rows or tile grid — see §10). Mixed heights = template smell.
3. **Text ladder does the grouping.** Primary (name) / secondary (category, last used) / tertiary (timestamps, IDs) / quaternary (disabled). If everything is primary-black 14px semibold, nothing is hierarchy.
4. **Right-align numbers, tabular figures** (`font-variant-numeric: tabular-nums`), one format per column (`1h 24m` everywhere, never `84m` next to `1.4h`). Mixed number formats are a named slop tell.
5. **Progressive disclosure, max 2 levels.** Level 0 essential always visible; Level 1 one click (row expand / action panel); Level 2 advanced settings. 3+ levels = redesign IA. Feature split by frequency, not difficulty.
6. **Hover reveals, never hides essentials.** Row actions (⋯, Allow, Limit) may fade in on hover/focus in Parent, but state (Allowed/Limited/Blocked, time used) is always visible. On child surface, no hover-only affordances at all.
7. **Whitespace is grouping, not emptiness.** 24–32px between sections, 8–12px inside groups, 4px icon-label gaps. Uniform 16px everywhere = no grouping = slop.
8. **KPI strip, not KPI cards.** If Parent home needs summary numbers: one panel divided by hairlines into 3–4 tiles (label 12–13 tertiary, value 28–32/550 tracking −0.03em tabular, delta/comparison 12px muted), selectable tile gets inset accent tint + ring. Seven floating gradient stat cards with sparklines = instant fail.


---

## 3. Surfaces, hairlines, shadows, radius, spacing — the numbers

### 3.1 Surface ladders (pick one per theme, then stop inventing)

**Parent light (default recommendation — calm, Stripe/Geist lineage):**
`bg #FAFAFA · panel #FFFFFF · inset/hover #F4F4F5 · active #ECECEE · border rgba(0,0,0,0.08) / #E9E8EA · border-strong rgba(0,0,0,0.14) · text #171717 / #4D4D4D / #666666 / #8A8A8A`

**Parent dark (Supabase/Linear lineage, OLED-comfortable not pure black):**
`bg #101012 · panel #17171A · raised #1E1E22 · hover #232328 · active #2A2A30 · border rgba(255,255,255,0.07) · border-strong rgba(255,255,255,0.12) · text #F4F4F5 / #C9CBD1 / #8E9299 / #62666D`

**Child light (warm, Craft/Things lineage):**
`bg #FAF9F7 warm off-white · panel #FFFFFF · inset #F3F1EC · border rgba(60,50,30,0.09) · text #23211D / #5C574E / #8A8478` + ONE Feather accent (choose a defensible hue — deep teal/emerald or warm amber family; **not** indigo-violet, not blue→purple).

Rules: surface steps 2–4% apart; never pure `#000`/`#FFF` as whole-screen text-on-ground pairing without temperature; accent tint for selected = accent at 8–12% on panel (Linear selected `#18182F` pattern), not saturated fill.

### 3.2 Hairlines

- Default divider/border: **1px at 5–8%** (dark: white 0.05–0.08; light: black 0.06–0.09). Strong/input border: 12–16%.
- Dividers inside lists: inset to content edge (start after icon, 52–56px) in child/settings lists; full-bleed in dense Parent tables. Pick per list, hold it.
- Edge light on raised dark panels: `inset 0 1px 0 rgba(255,255,255,0.06–0.08)`. One line. Not a glass gradient, not a glow.
- Borders must survive corners: same radius logic inside/outside (concentric rule below); "borders that die at corners" is a kill-ai-slop tell.

### 3.3 Elevation materials (Geist model — 5 presets, no freelancing)

| Material | Use | Radius | Shadow (light) | Dark |
|---|---|---|---|---|
| flat | rows, sections on canvas | 0 | none; hairline divider | none |
| base | panel/card at rest | 12 | `0 0 0 1px rgba(0,0,0,.08)` | hairline + surface step, no shadow |
| raised | hover card, KPI strip | 12 | ring + `0 2px 2px rgba(0,0,0,.04)` + `0 8px 8px -8px rgba(0,0,0,.06)` | hairline-strong + step |
| menu/popover | dropdown, action panel, tooltip (6px) | 12 (tooltip 6) | ring + `0 4px 16px rgba(0,0,0,.08)` + `0 12px 32px rgba(0,0,0,.08)` | `0 7px 32px rgba(0,0,0,.35)` |
| modal/launcher | Cmd-K, dialogs, sheets | 12–16 | ring + `0 16px 48px rgba(0,0,0,.14)`; scrim `rgba(0,0,0,.4–.55)` light / `.65–.85` dark | same, stronger scrim |

Ban: single huge soft shadow `0 20px 60px rgba(0,0,0,.15)` under every card ("floating in fog"), coloured glow shadows, shadow larger than the element casting it. In dark mode, shadow is nearly invisible anyway — surface + hairline must carry depth; if it only works with shadow, it doesn't work.

### 3.4 Radius system

`4 keycap/badge-inner · 6 button/input/segment-inner · 8 small control/menu-item · 12 card/panel/menu/modal · 16 sheet/launcher/child tile · 9999 pill (toggle track, status pill, avatar, ONE primary CTA style if chosen)`

- **Concentric nesting:** inner radius = outer radius − padding/gap. Card 12 with 8px inset panel → inner 4–6, never 12 again. Same radius inside and out = corners poke = slop.
- Radius by size: bigger element, bigger radius — but cap it. `rounded-2xl` (16) on buttons, inputs, cards, modals, and images alike is a named tell. Child tiles may use 16–20 (tactile), Parent controls stay 6–8 (precise). That contrast is intentional and must be consistent within each surface.
- Pill buttons: allowed as ONE system choice (Supabase/Geist marketing) — then inputs/cards are NOT pills. Pill-everything = max-radius slop.

### 3.5 Spacing scale

4px base, steps only: **4 / 8 / 12 / 16 / 20 / 24 / 32 / 40 / 48 / 64**. No 10/14/18/22px one-offs (Stripe/Linear discipline). Component internals: icon-label gap 6–8, row padding-x 12–16 (Parent) / 16–20 (child), card padding 16–20 (Parent) / 20–24 (child), section gap 32–48, page padding 24–32. Equal padding in siblings; optical alignment beats mathematical when icons/text mix (nudge 1px, document it).

---

## 4. Typography discipline

1. **One family per surface + mono for numbers/code/keys.** Parent: Inter Variable (510/590) or Geist — pick one, load variable weights. Child: same family at larger sizes is fine and cheaper than a "kids font" (rounded novelty fonts read as slop and age badly); character comes from size/weight/spacing, not Comic-adjacent letterforms. Mono: JetBrains Mono / Geist Mono for keycaps, times in tables, device IDs.
2. **Fixed scale, 5–6 sizes, 2 weights per screen.** Parent: 12 label/meta · 13 UI/rows · 14 body/data · 16 section · 20–24 page title · 28–32 hero number. Weights 400 + 510/550; 590/600 for titles only; **800–900 headings = slop tell**. Child: 13 meta · 15–16 body · 17 row title · 20 section · 28 greeting/hero. Sentence case everywhere; uppercase tracked labels only for true eyebrow/architecture (max 1–2 per screen, 11–12px, +0.06em).
3. **Tracking:** display −0.02 to −0.03em, titles −0.012em, UI −0.01em, body 0, tiny labels +0.01em. Positive tracking on large text = amateur.
4. **Line height:** UI rows 1.35–1.5, body 1.55–1.65, display 1.0–1.15. One-line row text truncates with ellipsis only for names/titles — never truncate state, time, or actions.
5. **Numbers:** tabular everywhere data aligns; time always `1h 24m` / `24m` / `4:00 PM`; percentages no decimals unless <10%; deltas always with baseline ("+18m vs yesterday", never bare "+12%").
6. **Hierarchy without colour:** size → weight → text-ladder step → spacing. Colouring random keywords mid-paragraph, gradient headline text, serif-italic-one-word — all banned (§11).
7. **Copy is typography's partner:** concrete nouns + real numbers. "Chrome · 1h 24m today · limit 2h" beats "Supercharge focus time". No "Empower / Seamless / Blazing / Journey / Unlock" in product UI. Blocked/limit copy states what, until when, and what the child can do instead.

---

## 5. Icons — one hand or clip-art

- **One set, one stroke, one grid.** Lucide (24×24, round caps/joins) is the pragmatic choice; custom Feather glyphs must match its grid/stroke exactly. Default stroke 2 at 24px; **Feather standard: 1.75 at 20px Parent / 2 at 24px child**, held site-wide via wrapper — never per-callsite guesses. At 16px, stroke 1.5 renders ~1px clean; large ≥32px icons drop stroke 0.25–0.5 so they don't read chunky.
- **Four sizes only:** 14 (meta/inline) · 16 (rows/buttons) · 20 (nav/standalone) · 24 (child tiles/empty states). Nothing between.
- **`currentColor` always.** Icon inherits text ladder (tertiary at rest, primary active). No icon in a tint of itself (`text-blue-500` on `bg-blue-500/10` pastel tile = tell #21). No pastel icon-tile grid. App/site favicons and video thumbnails are content and keep their colour; chrome icons never compete with them.
- **Emoji are never icons.** Not in nav, headings, buttons, status, or empty states. (Child-chosen avatar/collection cover emoji as *user content* is different — parent/child picked it; system chrome still uses line icons.)
- Icon + label gap 6–8px, icon ≤ cap-height + 2px; icon-only buttons ≥36px Parent / ≥44px child hit area, `aria-label`, focus ring. Decorative icons `aria-hidden`.
- Status icons are the only coloured chrome icons (allowed/limited/blocked/paused), small (14–16px), flat, paired with text label — never a pulsing glowing dot alone.

Sources: https://iconyapp.com/icon-libraries/lucide · https://iconoop.com/lucide-icons.html · https://skillmd.com/skills/blyatiful1/icons

---

## 6. States — hover / pressed / focus / selected / disabled (where premium is actually felt)

Slop ships rest state only. Premium ships the matrix. Every interactive element in Feather must define all applicable states before it is "done":

| State | Parent spec | Child spec |
|---|---|---|
| Hover | Surface +1 step or bg `rgba(0,0,0,.04)`/`rgba(255,255,255,.05)`, 100ms; text tertiary→primary on ghost items. **No scale, no lift, no shadow bloom** (everything-scales-on-hover = tell) | Same surface step; tile border-strong; cursor pointer. No wobble/bounce |
| Pressed/active | `scale(0.98)` buttons, `0.99` cards/rows, 90–160ms ease-out; surface +1 more step. Press must answer faster than release (Emil Kowalski rule) | `scale(0.97)` tiles/buttons — tactile, still no bounce |
| Focus-visible | 2px accent outline, offset 2px (Linear) or 3px accent-at-20% ring (input); visible on keyboard only, never removed | 3px accent ring, offset 2px — child keyboard users must see it across the room |
| Selected | Accent tint bg (8–12%) + primary text + 510 weight; optional 2px accent edge in lists. Not saturated fill + white text for rows | Accent tint + check/ring; selected Space/tab unmistakable without colour alone (weight + indicator) |
| Disabled | 40% opacity, no hover, `not-allowed` only where it teaches; reason in tooltip/subtitle ("Blocked by schedule") — grey mystery = bad | Same + plain-language reason on the tile/row itself |
| Loading | Skeleton matching final layout shape (no spinner for lists), optimistic toggle/allow changes with rollback toast on failure | Skeleton tiles; launcher results instant-local, never spinner-per-keystroke |
| Dragging | Lift = raised material + 1.01 scale max, placeholder hairline gap, spring settle 200ms | Same, larger placeholder; drop target accent-tinted |

Motion tokens: **100ms hover/colour · 160ms press · 200–250ms menu/popover (4px rise + fade, scale 0.97→1) · 300ms sheet/page**; ease-out `cubic-bezier(0.16,1,0.3,1)` or Linear quart; **never ease-in** (stalls when eye is watching), never linear, bounce only for one earned completion moment if at all. Animate `transform`/`opacity` only. Respect `prefers-reduced-motion` / Feather animations toggle — reduced means fade/instant, not broken.

Sources: https://www.pangaea.id/article/polish-ui-with-the-emil-skill/ · https://skillmd.com/skills/ahmed-oc/sonner

---

## 7. Keyboard-first affordances (Parent) + forgiving keyboard (child)

Parent Dashboard must be operable without mouse for core jobs:

- **Cmd/Ctrl-K palette:** search apps, sites, videos, settings, actions ("Pause internet", "Add 30 minutes", "Block YouTube"). 560–640px, radius 12–16, input 48px/16px, rows 40px, grouped (Actions / Apps / Sites / Settings), active row surface-step, keycap hints right-aligned, footer hints (`↑↓ navigate · ↵ open · esc close`). Fuzzy, local, instant.
- **Mnemonics + sequences:** single letters in context (A allow, L limit, B block in app detail), `G then T/A/S` navigation if adopted — printed in menus/tooltips, `?` cheat-sheet overlay. Undiscoverable shortcuts are trivia, not design.
- **Lists:** ↑↓ move, Enter open, Space toggle/select, Esc back/close, `/` focus search/filter. Focus ring always visible; roving tabindex, no focus traps except modal/launcher (Esc exits, focus returns to trigger).
- **Keycaps:** 20px tall, min-width 20, padding 0 4, radius 4, 11–12px/510 mono-ish, raised bg + 1px border-strong. Consistent everywhere or nowhere.

Child desktop: Super/⌘-key or one big Search button opens launcher; type-to-filter apps/sites/videos; arrows + Enter; Esc closes; every keyboard action also has a visible tap target. No single-letter shortcuts that fire while typing in Code/terminal. Teach one shortcut at a time in context (empty launcher hint: "Try typing 'video'"), never a shortcut poster.

---

## 8. Charts — usage rings, bars, timelines (honest or delete)

Feather data: time per app/site, daily total vs limit, schedule blocks, requests. Chart choice by question:

| Question | Form | Spec |
|---|---|---|
| How much of today's allowance used? | **Ring only if part-to-whole is the point** (used vs limit) + centre number | Stroke 10–14px child / 8–10 Parent, round cap, track = inset surface, fill = accent; turns amber ≥85%, red only at/over limit; centre `1h 24m` + sublabel `of 2h`. No gradient stroke, no glow, no 3 rings for 3 unrelated stats |
| Which apps ate the time? | **Horizontal bars, sorted descending** | Row: icon+name left, bar track 6–8px tall radius-full inset, fill accent (or neutral ink; colour only top/limit-exceeding), value direct-labelled right tabular. Axis starts at zero, no gridlines, no legend. Top 5 + "Other" |
| When during the day? | **Timeline strip / day blocks** | 24h or waking-hours strip, blocks flat tinted by category (max 4–5 hues, direct labels), now-line 2px accent, schedule/limit zones hatched or muted with label ("School · paused"). Notion-Calendar block discipline: 4–6px radius, 11–12px labels |
| Trend this week? | **Column bars per day** (7) or line if 30d | Bars radius 4 top, limit line dashed tertiary with label, today highlighted accent, others neutral; value on hover/focus + today always labelled. No dual axis, no 3D, no area-gradient fade |
| Tiny trend in KPI tile? | Sparkline **only if it changes a decision** | 24–40px tall, 1.5px line, faint fill ≤8%, last-point dot, same window as main chart. Sparkline on every stat = tell; delete most |

Universal chart rules (Tufte): maximise data-ink — delete chart borders, heavy gridlines (faint hairline max), legends replaceable by direct labels, drop shadows, outlines on bars. Bars start at zero (lie factor ≈1); lines may truncate only with labelled axis. Never colour-alone encoding (add label/pattern/position). Contrast ≥3:1 marks, 4.5:1 labels. Empty/zero data renders as honest empty track + "No use yet today", never a fake pre-filled chart. **No invented metrics, ever** — prototype/sample data must be labelled sample in UI, and real build shows real agent data or an empty state.

Sources: https://saglitz.com/design/data-visualization · https://github.com/sandbornm/agent-kit/blob/HEAD/tufte-data-viz/SKILL.md · https://ProSkills.md/skills/other/abdiraimov-otabek-dashboard-design-skill-skills-dashboard-design

---

## 9. Settings, toggles, sliders, segmented controls

Settings is where Parent trust is won/lost. Patterns:

1. **Grouped list rows, one pattern:** label left (14/500) + description below (13 tertiary, one line, consequence-first) + control right; row min-height 52–56px Parent; hairline dividers inset; sections headed by 13/590 or 12 label + 32px gap — **not** a card per setting, not nine giant forms. Sort by frequency/risk: daily controls top, destructive (reset, remove device, wipe) own section at bottom, red text only there.
2. **Toggle = binary + instant + obvious.** All three or it is not a toggle. Spec: track 40×24 Parent (44×26 child-facing), thumb 20 with hairline + tiny shadow, on = accent fill, off = inset/strong-grey; thumb travel 160–200ms ease-out, press squash optional; whole row tappable; label names the state positively ("Allow YouTube", never "Turn on allow"); state also in text/accessible name, never colour alone. Change applies immediately + toast with Undo where reversible; if it needs Save, use checkbox/form pattern and say so.
3. **Segmented control = 2–4 peer modes** (e.g. Allowed / Limited / Blocked; Weekday / Weekend; Light / Dark / Auto): track inset radius 8–10, padding 2–3, active segment raised surface + primary text + hairline/shadow-tiny, inactive tertiary; sliding indicator 200ms transform. 5+ options, long labels, or dynamic lists → menu/select. Binary on/off → toggle, never two segments.
4. **Slider = continuous range with visible value.** Daily limit / bedtime window: track 4–6px, fill accent to thumb centre (full-strength, translucent fill reads disabled), thumb 20–24 white/raised with border + shadow, grows slightly while dragging, follows pointer, settles to step on release; value + unit always shown (`2h 00m`), step 15m for limits (5m near zero), keyboard arrows + numeric input/stepper for precision, min/max labels. Slider without number = guessing game.
5. **Stepper** for small counts (extra minutes +15/+30 as buttons beats slider); **select/menu** for long lists (app category, schedule preset) with current value on row + chevron (drill-down row is the settings workhorse); **swatch/thumbnail grid** for visual choices (wallpaper, theme, Space colour) — preview beats label.
6. **Dependencies stated inline:** disabling "Internet access" greys dependent rows at 40% with reason line, does not hide them (hiding destroys mental model). Dangerous/irreversible needs confirm dialog naming consequence + scope ("Block on all days?"), not "Are you sure?".
7. **Save model explicit:** instant-apply (toggle/segmented/slider-on-release) with subtle "Saved" / toast-undo; form sections with Save show dirty state + disabled-until-changed Save. Never fake a save.

Sources: https://setting.page/settings-ui-component-reference-toggles-selects-sliders · https://www.mobileappdesign.io/blog/toggle-switch-ui · http://canvasola.com/blog/design-a-settings-screen

---

## 10. Toasts, empty states, onboarding

### 10.1 Toasts (Sonner bar)

- Anatomy: icon 16 + title 13/500 + optional description 13/1.4 muted + **one** action (Undo/View) 24px tall/12px. Width ~356px, radius 12, raised material, viewport offset 24px, gap 14px, stack max 3 collapsed (scale 0.95/0.90 peek) expanding on hover, swipe/click/Esc dismiss, auto-dismiss **4000ms** (errors/actionable persist or 6000ms+).
- Copy: past-tense fact + scope: "YouTube blocked · All days" [Undo]. Not "Success! 🎉 Your settings have been updated successfully." No emoji, no rich-colour full-bleed green/red slabs — neutral surface, small status icon, accent only on action.
- Promise pattern: loading → success/error morphs in place (same toast id), never stacked loading+success pair. Optimistic actions toast only on failure/undoable change; toggling a setting you can see change needs no toast at all (toast spam = slop).
- Child surface: toasts become calm banners/sheets in plain language ("Time's up for games. Videos are still open until 7:00.") — no toast stack, no technical error codes.

Source: https://skillmd.com/skills/ahmed-oc/sonner

### 10.2 Empty states (designed, never dashed-box placeholder)

Four kinds, four treatments — never one generic illustration:

| Kind | Feather example | Treatment |
|---|---|---|
| First use | No videos added yet | One sentence what lives here + ONE primary CTA ("Add first video") + optional starter/template; show ghost of filled state (sample rows at 40% labelled sample) |
| No results | Search "minecraft" not allowed/found | State query, offer fix (clear search / request from parent), never dead end |
| Cleared/done | All requests handled | Confirm + next step, quiet — no confetti cannon |
| Error/offline | Laptop offline, last seen 2h ago | Honest cause + last-known data timestamp + retry; never blank chart pretending zero |

Ban: `border:1px dashed` centred box + generic folder illustration + two competing CTAs (universal AI placeholder). Illustration only if it shows the filled state; otherwise type + action is premium (Things/Notion).

### 10.3 Onboarding

- **Do, don't tour.** No 5-slide carousel, no modal feature tour. First-run = shortest path to first success: Parent pairs laptop → picks age preset → allows first apps → sees today view. Child first-run = pick avatar/name → open first app/video → done.
- Progressive: reveal complexity at moment of need (first block → explain request flow; first limit hit → explain extra-time request). One thing per screen, always skippable, never shown twice after competence.
- Checklists only where setup is real (Parent: pair device, set schedule, add videos) with one pre-completed item max and real progress; delete checklist when done.
- Empty states ARE onboarding (§10.2). Sample/demo data labelled, deletable in one action.

Sources: https://theuxshop.com/patterns/onboarding/ · https://ux.detroit3d.com/patterns/onboarding-empty-states.html · https://www.bibra.dev/en/blog/empty-states-onboarding-opportunity · https://github.com/eneryleen/ai-web-design-codex/blob/HEAD/01-ux-fundamentals/cognitive-load-progressive-disclosure.md


---

## 11. AI-slop catalogue — enumerate, then ban by name

Root causes (anti-slop literature): **no hierarchy** (everything same weight), **no specificity** (generic copy/visuals, no concrete numbers), **no restraint** (gradient+glass+neon+emoji+animation at once), **no opinion** (could belong to any product). A tell is not forbidden in isolation — it is slop when nobody chose it and cannot explain it. **Cluster rule: ≥3–4 tells on one screen = slop verdict, redesign; clear P0 (layperson-visible) before P1 (designer-visible).**

### P0 — instant fail (child or parent screen)

1. Purple/blue/indigo→violet gradient (`#6366F1→#A855F7` family) on hero, button, card, text, border, ring, chart.
2. Gradient headline/number text (`background-clip:text`).
3. Emoji as icons/nav/headings/buttons/status (🚀⚡🎯🔒✨).
4. Glassmorphism: translucent blur cards over gradient blobs; fake glass with white inner highlight on everything. (Real OS vibrancy on launcher/menu only, with solid fallback, is not this.)
5. Blurred colour blobs / radial glows as atmosphere; near-black navy + glow = unearned premium.
6. Same card repeated: identical icon-title-description tiles in rows/grids; all-caps label + number ×6 KPI cards; card around every block; cards nested in cards.
7. Pastel icon tiles + icon-in-tint-of-itself; sparkle icon on anything "AI/smart".
8. Oversized bold buttons (56px+, weight 700–800, pill, gradient, shadow) — and 3 competing primaries.
9. Fake proof/metrics: invented usage numbers, "Trusted by…", sparkline on every stat, lorem/`$123,456` data, unlabelled sample data presented as real.
10. Glowing/pulsing status dot + "LIVE" pill theatre for a plain on/off state.
11. Badge/pill spam: ✨New / Beta / PRO / Popular manufacturing urgency.
12. AI copy voice: "Empower your journey", "It's not just X — it's Y", "Say goodbye to…", highlighted keywords scattered mid-paragraph.

### P1 — designer-visible tells

13. `rounded-2xl`/max-radius everywhere; pill inputs + pill cards + pill buttons; inconsistent radii; nested corners same radius (poke-out).
14. Oversized soft shadow under small cards; coloured glow shadows; shadow-as-decoration on flat lists.
15. Coloured left-border callout (`border-l-4`) copied onto every list item; one-hue status box (same red border+text+10% bg); default semantic palette (`bg-blue-50/text-blue-600` framework states).
16. Flat type hierarchy: many sizes/weights, headings 800–900, uppercase wide-tracked labels everywhere, serif-italic one word, serif body in dashboard, Inter/system default with no scale/tracking decisions.
17. Warm beige/amber "cozy friendly" wash nobody chose; or tasteful-terminal cosplay (mono everywhere, ASCII, near-black + warm accent) where product isn't a terminal.
18. Dashed empty-state box + generic illustration; centred hero (badge + headline + sub + 2 buttons) pattern transplanted into product screens.
19. Hover = scale-105 + shadow only; no pressed/focus states; bouncy springs on simple UI; everything fades-up on load; pulsing/breathing non-live elements; motion delaying reading / ignoring reduced-motion.
20. Untouched component-library defaults (shadcn zinc, `rounded-lg`, soft shadow, native `<select>` slabs) with no token decisions; Lucide at 48px over every heading ("icon cosplay"); mixed icon sets/strokes; AI-drawn blob SVG logo/icons.
21. Mixed number formats, non-tabular data columns, truncated state/time text, ellipsis on everything.
22. 01/02/03 section markers, kicker over every heading, decorative strikethrough/highlighter marks.

Sources: https://oim3690.github.io/guides/ai-slop/ (23-tell catalogue, summarising killaislop.com) · https://www.austinaiclub.com/standards/anti-slop-design-rules · https://github.com/krirox/anti-ai-slop-skills/blob/HEAD/SKILL.md · https://skills.cat/skills/munyon-canyon/monaco/anti-ai-slop · https://github.com/phcodesage/anti-slop-atlas · https://github.com/imklayhu/xunji-log/blob/HEAD/.cursor/skills/kill-ai-slop/SKILL.md

**Feather-specific slop traps (v1 failure modes to explicitly regression-test):**
- Rainbow app-tile grid where chrome colour + icon colour + gradient wallpaper all shout (fix: neutral chrome, icon colour is content, wallpaper muted/desaturated behind UI).
- Parent home as 6 gradient KPI cards with rings+sparklines+emoji (fix: §2.8 KPI strip + one timeline + top-apps bars).
- "Focus score / safety score 92%" invented composite metric (fix: show minutes, limits, requests — real units only).
- Shield/lock/sparkle iconography + "Protected ✓" glowing pill on every screen (fix: state in words where it matters, quiet elsewhere).
- Child = Parent UI with bigger radius + Comic font + confetti (fix: §0 two-density system).

---

## 12. Feather component quality bar — pass/fail checklist

A component/screen is not done until every applicable line passes. Reviewer cites screen + component + line, removal-first: *what job does it carry? would removing it clarify?*

### 12.1 Both surfaces

- [ ] One accent, used ≤2× per screen as fill; accent = action/selected/focus/status, never decoration.
- [ ] No P0 slop tell (§11); P1 count ≤2 with written reason each.
- [ ] Spacing/radius/type/icon sizes all from token scales (§3–5); concentric nested corners.
- [ ] Full state matrix (§6) incl. focus-visible, disabled-with-reason, loading skeleton, error, empty (§10.2).
- [ ] Real data or labelled sample; numbers tabular, one format, baseline on every delta.
- [ ] Motion ≤300ms, transform/opacity only, reduced-motion honoured; press answers in ≤160ms.
- [ ] Contrast: text 4.5:1, large text/marks 3:1, in BOTH themes + every Space tint.
- [ ] Copy concrete: what + how long/until when + what next. No empowerment-speak.

### 12.2 Child desktop

- [ ] Launcher/search instant-local (<50ms filter), identical result rows, Enter opens, Esc closes, visible Search button.
- [ ] Spaces tint restrained (indicator/sidebar only); pinned favourites obvious; current Space readable without colour alone.
- [ ] App/video tiles: real icon/thumbnail, name 15–17/550, meta (time left / duration) tertiary, state (paused/blocked + until when + alternative) on tile — never grey mystery.
- [ ] Targets ≥44px, focus ring 3px, no hover-only actions, no emoji chrome, completion moment earned once.
- [ ] Time-left ring/bar honest (§8); limit approach warns calmly at 10m/2m with what remains open — no sudden lockout without warning state designed.

### 12.3 Parent Dashboard

- [ ] Cmd-K covers actions+apps+sites+settings; shortcuts printed in menus; `?` sheet; full keyboard path for allow/limit/block.
- [ ] Home = five numbers max in hairline KPI strip + day timeline + top-apps bars + pending requests. No widget grid, no fake score.
- [ ] App/site lists = rows (44–48px), sorted/filterable, state segmented/toggle per §9, usage tabular right-aligned, row expand/action-panel for schedule detail (2 disclosure levels max).
- [ ] Settings grouped rows (§9), instant-apply + Undo toast, destructive isolated, dependencies inline.
- [ ] Charts pass §8 (zero-baseline bars, direct labels, no legend/gridline junk, zero-state honest).
- [ ] Dark theme = charcoal ladder + hairlines, no glow; light theme = warm/neutral + ink primary. Both audited screen-by-screen (unchecked theme is where slop hides).

### 12.4 Scoring rubric for design review

Score each screen 0–3 per axis (0 clean, 3 slop): Colour/gradient · Cards/layout repetition · Type hierarchy · Icons/emoji · Data honesty · States/motion. **Total 0–4 ship · 5–8 fix named lines · 9+ redesign screen.** Any P0 tell = automatic redesign regardless of total. Attacker/consensus agreement is not approval — Yunus's premium verdict is separate and final.

---

## 13. What to build first (order matters)

1. **Tokens + materials + type/icon scales** (§3–5) as CSS variables, both themes, both densities. No screens before tokens.
2. **Row, segmented control, toggle, slider, button, input, menu, toast, empty state** — the 9 components that are 90% of Parent; tile, launcher row, ring, banner for child. State matrix complete.
3. **Parent home + Apps list + Schedule** at real density with real-shaped data; **child launcher + Spaces home + video library** with real thumbnails.
4. Screenshot-audit every screen × theme × state against §11–12; subtract first, then polish. Only then add delight (completion moment, Space transition).

Premium is subtraction with conviction, then one or two moments of real craft. Feather v2 should feel quieter than v1 and *more* expensive — because every pixel left can explain itself.

---

## Sources

Linear: https://brands.nickharty.com/linear · https://github.com/donovinsims/agent-ui/blob/HEAD/src/imports/linear-app-DESIGN.md · https://www.925studios.co/blog/linear-design-breakdown-saas-ui-2026 · https://blakecrosley.com/guides/design/linear · https://interfacelineage.com/linear-keyboard-first-multiplayer
Raycast: https://builtux.com/raycast-command-bar-ux-keyboard-first-navigation-2026/ · https://www.taylormade-portfolio.com/design-md/raycast.html · https://github.com/opencoworkai/open-codesign/blob/HEAD/apps/desktop/resources/templates/brand-refs/raycast/DESIGN.md
Arc: https://blakecrosley.com/guides/design/arc · https://github.com/christophevanengelen/unfold/blob/HEAD/research/premium-ui-research-2025.md
Things 3: https://designbycurio.com/learn/things-3-cultured-code-2017
Craft: https://designbycurio.com/learn/craft-docs-2020 · https://blakecrosley.com/guides/design/craft · https://www.aiwebstyle.com/styles/craft.html
Notion Calendar: https://blakecrosley.com/guides/design/notion-calendar · https://curated.design/styles/notion-calendar/
Geist/Vercel: https://www.unfairly.ai/brand-guidelines/vercel/ · https://credo-motion.vercel.app/research/vercel · https://open-design.ai/plugins/design-system-vercel/ · https://www.shadcn.io/design/vercel
Supabase: https://racks.stacknet.org/repo/8a5e519b-01a8-412e-b9a3-57b8ab2c97df · https://stylr.dev/styles/supabase · https://app.byq.supply/styles/brand/supabase
Stripe: https://www.925studios.co/blog/stripe-dashboard-design-breakdown · https://empire-ui.com/blog/stripe-inspired-ui-patterns · https://www.getdesignmd.org/design/stripe
Anti-slop: https://oim3690.github.io/guides/ai-slop/ · https://www.austinaiclub.com/standards/anti-slop-design-rules · https://github.com/krirox/anti-ai-slop-skills/blob/HEAD/SKILL.md · https://skills.cat/skills/munyon-canyon/monaco/anti-ai-slop · https://github.com/phcodesage/anti-slop-atlas · https://github.com/imklayhu/xunji-log/blob/HEAD/.cursor/skills/kill-ai-slop/SKILL.md
Charts/icons/settings/toast/empty: https://saglitz.com/design/data-visualization · https://github.com/sandbornm/agent-kit/blob/HEAD/tufte-data-viz/SKILL.md · https://iconyapp.com/icon-libraries/lucide · https://iconoop.com/lucide-icons.html · https://setting.page/settings-ui-component-reference-toggles-selects-sliders · https://www.mobileappdesign.io/blog/toggle-switch-ui · https://skillmd.com/skills/ahmed-oc/sonner · https://www.pangaea.id/article/polish-ui-with-the-emil-skill/ · https://theuxshop.com/patterns/onboarding/ · https://ux.detroit3d.com/patterns/onboarding-empty-states.html

*Note on source quality: Linear/Geist/Supabase numbers come from published CSS/token teardowns (high confidence); Stripe/Raycast row heights and timings are third-party teardowns (directionally reliable, treat as ranges); anti-slop catalogues are community critiques (killaislop 23–35 tells, Austin AI Club, 3.2M-post vibecoded-tells analysis cited therein) — used as a ban-list, not as aesthetic authority. Where sources conflict, this slice picks the stricter/restrained value.*
