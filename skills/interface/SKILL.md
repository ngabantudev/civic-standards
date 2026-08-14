---
name: interface
description: The shared UI foundation for civic repos — the three-layer token system, surface scopes, explicit theming, map chrome geometry, the single mobile sheet, and the accessibility floor. Use when starting a repo's UI, adding a color, building panel or map chrome, or reviewing anything visual.
user-invocable: false
---

Extracted from `wealldobettermn`, `mndatacenter`, and `flockoffmn`.

`${CLAUDE_SKILL_DIR}/templates/` **is a working Astro app**, not a folder of snippets. It builds, type-checks clean, and `src/pages/index.astro` is a reference shell that exercises the whole foundation at once — band, stat wells, accordion rail, single-sheet contract, map control stack, micro-label scale.

```
cd skills/interface/templates && npm install && npm run dev
```

Scaffolding a repo means **copying the whole directory** and deleting what it does not need — not retyping files from memory. The comments are the payload: they carry the contrast math, the bug each structure prevents, and the cross-file agreements neither file can enforce. Verify a change by running the shell, not by reading the diff.

The house style is one dense, map-first workspace: a persistent identity band, panels docked to the edges of a live map, a micro-label typographic scale, and every color traceable to a published source. It is not a dashboard and it is not a marketing site.

# 1. Color is a claim, and it gets a source

Same rule as every data field: **a brand color is a claim and it carries a citation.** No eyeballed hexes, no "close enough to the flag."

The Minnesota repos resolve to two published sources, and the split is load-bearing:

- **The workspace** — canvas, panels, ink, hairlines, links — comes from the State of Minnesota portal's own `core.css` (`#f2f2f2` nav fill, `#e6e6e6` hover, `#e9e9e9` striped row, `#e5e5e5` divider, `#333333` body type, `#0062b2` link blue, `#303030` footer band, `#78be21` brand green).
- **The identity band** is the state flag adopted in 2024, at the State Emblems Redesign Commission's own published values: `#002d5d` Night Sky Blue (Pantone 648), `#52c9e8` Water Blue (Pantone 305), `#ffffff` North Star.

Three colors is the whole flag. Where the chrome needs a step the flag does not supply — a row hover, a recessed well — **derive it from those three and say so at the point of use.** Never invent a fourth color for the occasion.

A repo outside Minnesota substitutes its own two sources and records them the same way. `templates/PALETTE.md` is the worksheet; fill it in before writing a single hex.

**Record the contrast math in the comment, not just the value.** `--ink-4` is `#666666` and not mn.gov's own `#767676` because the smallest labels on these sites are 9–10px and `#767676` measures 4.1:1 on `#f2f2f2` — under AA. That sentence is why the next person does not "fix" it back.

# 2. The three-layer token system

All three layers live in one file, `src/styles/global.css`. See `templates/global.css`.

**Layer 1 — raw values, declared twice.** Once on `:root` (light) and once on `.dark`. `<html>` carries exactly one.

**Layer 2 — `@theme inline`,** mapping each raw value onto a Tailwind color token. This is what lets a component write `bg-panel` / `text-ink` / `border-hair` once and have both themes resolve, instead of every component carrying a `dark:` twin per color.

**Layer 3 — surface scopes** (`.band`, `.band-sub`), which re-declare a subset of layer 1 for one subtree. A panel header can be a navy band over an off-white body without its contents knowing.

Adding a color means adding it in **all three** places. Only add a token if both themes have a sensible answer for it.

## The token vocabulary

Semantic roles, never raw color names. A component says what the color *means*, so swapping a value — or a whole theme — never means hunting down every place `gray-200` was used.

| Token | Role |
|---|---|
| `--canvas` | page background, behind every panel (usually the map backdrop) |
| `--panel` | chrome surfaces: header, floating control bars |
| `--panel-2` | raised content surfaces: cards, dropdowns |
| `--panel-3` | recessed surfaces: sub-rows, track backgrounds |
| `--ink` … `--ink-4` | primary → quietest text, measured against a panel |
| `--ink-canvas` | text sitting directly on `--canvas` — a different surface, so its own token even when it matches `--ink` in one theme |
| `--hair` / `--hair-strong` | hairline borders / emphasized and input borders |
| `--hover` | hover fill for interactive rows |
| `--accent` / `-hover` / `-soft` / `--on-accent` | links, active state, focus rings; `-soft` is its own tuned value, not an opacity of the base |
| `--positive` / `-hover` / `--on-positive` | affirmative signal, distinct from `--accent` |
| `--well` / `--well-hair` / `--well-shadow` | elevated-or-recessed card surface; the three move as a unit |
| `--shadow-panel` | tint for panels floating over the basemap — consumed as `shadow-(color:--shadow-panel)` on top of a normal `shadow-lg`, so elevation and color stay separable |

Any `--on-*` token exists so text drawn on a solid fill is never guessed at.

## What is deliberately not tokenized

**Status and data hexes.** Layer identity colors, map symbol colors, project-status colors — these encode *meaning* and must stay stable across themes. They live in their own registry module (`mapStatusMeta.ts`, `mapLayers.ts`, the layer registry), never in `global.css`.

Also not tokenized: anything that floats over the *basemap* rather than sitting in the app chrome. MapLibre popups are white in both themes on purpose — they read as a map artifact, and white stays legible over both dark and light basemaps.

## `.band` and `.band-sub`

- `.band` — the masthead and panel headers: the flag's field.
- `.band-sub` — the strip beneath it: a neutral charcoal (`#303030`), **not a tint of the band's blue.** Neutral secondary chrome under a colored primary header is what GitHub, Linear and Stripe all do; a second navy reads as an unrelated blue box.

Three rules:

1. **A band declares no background of its own.** Pair it with `bg-panel`, which now resolves to the band's surface. Setting the background inside the scope would have to be an unlayered rule, which outranks every Tailwind utility and would silently flatten the `bg-panel/95` translucency floating panels rely on.
2. **The inverted half is scoped to `:root:not(.dark)`.** Inverted ink, hairlines and accent only make sense against a light body. Under `.dark` a band drops to that theme's near-black and inherits everything else — the flag treatment is a light-theme affordance, not a permanent brand color plastered over both themes.
3. The accent survives the step down. Water Blue on `#303030` measures 6.8:1; the body's link blue measures 2.1:1. Keeping the accent is what makes `.band-sub` read as *a step down from the masthead* rather than an unrelated gray.

# 3. Theme is chosen, not inferred

Explicit Light/Dark, persisted in `localStorage`. Not `prefers-color-scheme`.

- `.dark` on `<html>` switches every token. `@custom-variant dark (&:where(.dark, .dark *))` re-points Tailwind v4's `dark:` variant at that class — most components need no `dark:` at all, but the variant has to agree with the mechanism.
- **The no-flash script is inline in `<head>` and dependency-free.** Importing the theme module there would defer it past first paint, which is the exact problem it exists to solve. The storage key and the theme-color values are duplicated into it; the comment at both ends says so.
- **The served markup carries no `dark` class.** A no-JS or slow-JS visitor gets the light civic theme — the safer default for a public-records site.
- `<meta name="theme-color">` is the *band's* color in light mode, not `--canvas`: what sits under a phone's browser chrome is the header band, not the map. The script updates it alongside the class.
- All `localStorage` access goes through `templates/lib/storage.ts`. Safari private mode throws on `getItem`, not just on write. Nothing there throws and nothing reports failure: a visitor with storage blocked gets a working site that forgets its theme on reload.
- Never store anything but a UI preference. No searches, no addresses, nothing tied to an identity.

**If the repo runs a CSP with `script-src 'self'` and no `'unsafe-inline'`**, the inline script will not execute. Move it to a real file at `public/theme-init.js` and load it `<script is:inline src="/theme-init.js">` — `is:inline` is still required, or Astro bundles it as a module and the flash returns. Modules that scripts import must be real modules for the same reason.

## Site theme and map basemap are two decisions paired as one

- `THEME_BASEMAP` pairs each site theme with a basemap. Switching theme switches the basemap to its partner, so chrome and map cannot end up mismatched.
- A hand-picked basemap is stored under its own key, and **its absence is meaningful** — it is what lets the pairing apply. Picking by hand pins it; a theme switch clears it.
- Do not write the paired basemap to storage on theme switch. That makes a stored value indistinguishable from a deliberate choice and freezes the pairing for every visitor who has ever touched the toggle. If a key has already been polluted this way, rename it — that drops the ambiguous values exactly once.
- A layer whose colors are tuned against the basemap keys off `isMapStyleDark(id)`, **not** off the site theme. They are different questions.

# 4. Typography

**System font stack, no webfont.** Every render stays off the network for type — including the five-year-old phone on throttled 3G the budget is written against.

```
--font-sans: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue",
  "Noto Sans", Arial, sans-serif, "Apple Color Emoji", "Segoe UI Emoji",
  "Segoe UI Symbol", "Noto Color Emoji";
--font-mono: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas,
  "Liberation Mono", "Courier New", monospace;
```

The scale in practice, in descending frequency:

- **Micro-label** — `text-[9px]` / `text-[10px]` / `text-[11px]`, `font-bold`, `uppercase`, `tracking-wider`, `text-ink-3` or `text-ink-4`. Section headings, stat labels, eyebrows, tab labels. This is the signature of the house style and the reason `--ink-4` has to clear AA at 9px.
- **Body** — `text-sm` and `text-xs`. Almost everything else.
- **Figures** — `tabular-nums`, always. A number that shifts width as it updates reads as a glitch.
- **Masthead** — `font-black tracking-tight uppercase leading-none`, sized against its *actual measured box*, not a breakpoint guess. A fixed-width sidebar has no viewport to scale against; measure the longest string it must hold and leave headroom for non-Apple font substitution, with `whitespace-nowrap` as the backstop.
- **Radius** — `rounded-lg` is the default, `rounded-full` for pills and icon buttons, `rounded-xl`/`2xl` for floating cards and mobile sheets, `rounded-none` where a panel is edge-docked.

**Always render the unit.** Power in MW, water in gallons/day and acre-feet/year, area in acres and m². Never a bare number.

# 5. Map chrome geometry

Every offset in the map's control stack is a CSS variable in `global.css`, and **each variable has exactly one writer.**

```
--map-ctrl-edge      the stack's distance from the map corner (matches MapLibre's own default)
--map-ctrl-gap       spacing between controls
--map-ctrl-right     horizontal inset — its own variable, because it must clear a docked rail
--map-controls-bottom  vertical offset — derived from --map-ctrl-edge
--map-rail-w         width of whichever rail is docked right
--mobile-toolbar-h   published by the toolbar's own ResizeObserver
```

- `--map-ctrl-right` is split from `--map-ctrl-edge` deliberately. Overriding the edge to clear a rail would also move the stack *up*, because the bottom offset derives from it.
- Heights that are not constants get **measured and published**, not declared. A toolbar's height changes with its ticker row and with whatever safe-area inset the device reports.
- **Prefer a real flex container over calc()-ing against MapLibre's default layout.** Mount the zoom control, the attribution and your own buttons as ordinary flex children of one wrapper you own, and let `gap` do the spacing. Recreating equal spacing with arithmetic is accurate only until MapLibre's defaults change. Zero MapLibre's own unconditional margins where they break your alignment.
- Anything docked to the bottom edge carries `.safe-bottom` (`padding-bottom: env(safe-area-inset-bottom)`). The iOS home indicator owns the bottom ~34px, and a tap there belongs to the system.
- `html, body` use `width: 100%` and `height: 100dvh` — **never `100vw`/`100vh`.** `100vw` includes the classic scrollbar's width, pushing right-docked panels under it; `100vh` on a phone is the height the page only has once the address bar retracts, which with `overflow: hidden` never happens. Add `overscroll-behavior: none` so a drag on the map is a pan, not pull-to-refresh.

# 6. The single mobile sheet

Below `md`, every inspector on the site occupies **one slot** above the bottom toolbar, and exactly one is open at a time. See `templates/lib/mobileSheet.ts` and `templates/components/MobileToolbar.astro`.

The alternative — four independently-positioned floating surfaces — needs a rule for every *pair* of surfaces, and a fifth surface needs four more. Here there is one variable, and opening B closes A because there is nowhere else for A to be.

The contract:

- **The toolbar owns which sheet is open** and is the only writer. It announces changes as one `CustomEvent` on `document`.
- **Each panel owns its own visibility.** It listens and shows itself when named. The toolbar never reaches into a panel's DOM. Panels keep their desktop behavior — a right rail, a pull-tab — and that stays theirs.
- **The geometry is CSS, not script.** `.mobile-sheet` positions whichever panel is showing. It sets position, size, radius and z-index — and deliberately **not `display`**, because an unlayered `display` would outrank every panel's own hidden/shown mechanism and recreate the two-owners bug this exists to remove.
- A panel that wants a close button marks it `data-sheet-close`; the toolbar closes on a delegated click. A panel never needs a handle on the controller.
- **Tapping the open tab closes it.** These are inspectors over one map, not destinations. A tab that no-ops when already selected strands a reader who opened it by mistake.
- Crossing to desktop clears the active sheet — the desktop layout has no concept of one.

**The breakpoint is written as `not all and (min-width: 48rem)`**, the exact complement of Tailwind's `md:` — not `max-width: 767px`. Viewport widths are fractional under zoom and on scaled displays; at 767.5px both a `max-width: 767px` rule and `md:` are false, leaving a sheet with neither its phone geometry nor its desktop utilities. Negation cannot have a gap.

**One rail per edge.** Docked rails are absolutely positioned at the same inset — two panels sharing an edge do not tile, the second covers the first, and nothing warns you. A third surface that wants a taken edge either *overlays* the rail there (its own higher rung, opened by a selection rather than a tab, closing back to the rail underneath) or is mobile-only. `SheetPanel`'s `desktop="none"` is the honest default until someone needs the overlay.

**A closed sheet is `display: none`, which takes it out of the accessibility tree.** That is correct — a hidden panel should not be readable — but it means the record list, which §8 calls the primary screen-reader interface, is reachable on a phone only by opening its tab. Acceptable because the tab is a labelled control in permanent chrome. Not acceptable if the tab is ever the thing that gets hidden: never gate the toolbar itself behind another interaction.

The scrim is `bg-black/25` with **no blur**. The sheet most often open is Filters, and blurring the map someone is filtering defeats the point of watching it change. A count in the panel header (`Showing N of M`) is the other half of that answer.

# 7. z-index is a documented scale

One comment, at the top of whichever component owns the stack, listing every rung. **Each value is set in exactly one place; a new layer gets a new rung rather than reusing one.**

The working scale:

```
 0  the map: canvas + markers (see `isolate` below)
20  persistent controls floating over the map corner
30  mobile scrim
40  mobile bottom nav / toolbar + whichever sheet is raised
50  scrim above sheets, where a second tier exists
55  the sheet itself
60  the toolbar that opened it
```

**`isolate` on the map container is load-bearing, not decorative.** Markers get inline z-indexes so an overlapping pin can render above its neighbor. `position: absolute` with no z-index does *not* create a stacking context, so without `isolate` those inline values compete at the root level and paint map pins over your controls. With it, "highest z-index" only ever means "highest among pins."

When two rungs are owned by files that do not import each other, cross-reference the comment in both. The scale stops being local the moment global chrome joins it.

# 8. The accessibility floor

Non-negotiable, and checked before a UI change is done.

- **44px touch targets on mobile**, without inflating the drawn control. Keep the visible box small, grow the tappable region with a `before:` pseudo-element, collapse it back at `sm`+. Centralize the presets — hand-picked insets drift, and two of three in the original pass did not actually reach 44px.
  - Tailwind v4's scanner needs **complete literal class strings**. A class built as `` `before:-inset-[${n}px]` `` never appears as text in any scanned file and silently never ships. Use a lookup table of the sizes the codebase actually uses.
  - The presets return `relative`, which the pseudo-element needs. If a call site also needs `position: absolute`, set it as an **inline style** — `relative` and `absolute` set the same property, and whichever rule Tailwind generates later wins regardless of class order in the string.
- **Hover fills clear WCAG 1.4.11's 3:1 non-text minimum** against *every* surface they can land on, not whichever one looks fine in isolation. A hover tuned against white is invisible on a recessed row one shade away from it — that is what `--sidebar-hover` exists for.
  - The exception is a transient mouse-hover on a control that already carries its own state indicator (a checkbox's checked state, a focus-visible ring). There, hover is free to be a subtle "you're pointing at this" cue. State the exception where you take it.
- **A global `:focus-visible` rule**, including on the map. `outline: 2px solid var(--accent); outline-offset: 2px`.
- **A skip link** as the first focusable element.
- **`prefers-reduced-motion: reduce`** collapses every animation and transition globally — including MapLibre's easing.
- **Color is never the only signal.** Party, status and category carry text or pattern alongside hue. Check fills against color-vision-deficiency simulation.
- **Search is the primary interface, not the map.** Results and the full record must be complete and usable with the map absent, failed, or never loaded. Every map interaction has a keyboard equivalent.
- **The DOM record list beside the canvas is the primary screen-reader interface** and stays synchronized with drawn features.
- **Plain language.** Every acronym renders with an inline gloss from the glossary. See [[scope]] and the repo's own glossary module.
- Scrollbar chrome may be hidden (`.hide-scrollbar`) only where the pane carries its own visual edge *and* every item is reachable by tab and heading navigation. Otherwise use `.scroll-slim`. Define it **globally, once** — scoped `<style>` blocks miss the elements a client island injects via `innerHTML`, which is how three panes end up showing a scrollbar the design says they should not.

# 9. Registry-driven UI

The layer registry is the single source of truth for the map, legend, filters, detail panels, sources page, downloads and the "near me" view.

**Adding a layer is exactly two files:** an ingest script that emits the shared schema, and one entry in the registry. *Do not edit UI components to add a layer.* If a UI component has to change, the registry is missing a field — add the field.

Category ordering in a layer panel is an argument, and the comment says what the argument is.

# 10. Comment discipline

This is the most distinctive thing about these repos and the easiest to drop.

**Every non-obvious value carries its reasoning, its provenance, and its history.** Not what the code does — why this number, what the alternative was, and what broke when it was tried.

The comments that earn their length:

- Why this hex and not the source's own (`#666666` vs `#767676`, with the contrast measurement).
- Why an unlayered rule (it must outrank utilities) and what it must *not* set (`display`, `background`) and why.
- What a variable's *absence* means, when absence is meaningful.
- The bug that a structure prevents, named — "caught live in review," "a real bug, reproduced," "shipped once."
- Cross-file agreements neither file can enforce: two rungs of a z-index scale, a media query that must match a script's `matchMedia` string exactly, a storage key duplicated into a no-flash script.
- A hook that reads as used and is not is worse than no hook — delete it and add it back at the point something needs it.

A refactor that removes a comment removes the reason someone will re-introduce the bug.

# 11. Against DURABILITY.md

Every repo imports `@DURABILITY.md`. Four places this foundation answers to it, and two tensions worth naming rather than pretending away.

**The Tailwind coupling is the one real dependency bet, and it is deliberately confined to one layer.** Layer 1 is plain CSS custom properties and Layer 3 is plain CSS scopes — both survive Tailwind's removal untouched. Only Layer 2 (`@theme inline`, `@custom-variant`) is Tailwind-v4-specific, and losing it costs a mechanical rewrite of utility class names, not the design system. Keep that split intact: never define a color's only declaration inside `@theme`, and never let a component read a Tailwind token that has no `var(--…)` behind it. Tailwind is also build-time only — the deployed artifact is static CSS, so an abandoned Tailwind breaks the next build, not the live site.

**Zero third-party runtime assets.** System fonts, no webfont, no analytics, no CDN, no remote embed. This is Pillar 1's boring-by-default *and* Pillar 3's no-leaking-user-data at the same time: people researching surveillance infrastructure should not be surveilled while doing it.

**The basemap host is the one external service in the core loop**, which is squarely a DURABILITY red flag — and this is a solved problem, not an open one. **Read `templates/TILES.md` before touching a tile URL.**

The template ships OpenFreeMap so a first `npm run dev` needs no Cloudflare account, and ships the migration off it as a config switch: set `PUBLIC_TILES_URL`, run `npm run tiles:publish`, and the app serves one static PMTiles archive from your own R2 bucket with no vendor, no key, and no third party seeing visitor pan/zoom traffic. `flockoffmn` is the reference implementation; it migrated after MapTiler's free tier hit its request/session ceiling within a normal month of traffic.

Four operational facts that a naive R2 setup gets wrong, all learned the hard way in those repos and all in `TILES.md`: `r2.dev` is rate-limited and explicitly not for production; `.pmtiles` is not default-cacheable so a custom domain still needs a zone Cache Rule added from the dashboard; `Cache-Control` is R2 object metadata that every re-upload silently drops; and **never proxy tiles through a Worker** to fix the header — it turns every range request into a Worker invocation and trades a caching problem for a worse quota problem.

Whichever you run, say so where it is true. A site that calls a tile vendor from the browser cannot claim no third party sees its visitors — name the provider on the privacy and sources pages, the way `wealldobettermn` does.

**The token system is the v1 theming hook** Pillar 2 asks for. A fork that wants a different palette edits Layer 1 and nothing else. That is only true while components keep saying `bg-panel` instead of a raw hex — which is the same rule §2 states for a different reason, and it is worth knowing both reasons before someone "simplifies" a token away.

Two tensions, stated rather than resolved:

- **The micro-label scale is expert-facing, and the newcomer path is a requirement.** 9–11px uppercase labels are dense by design — they are what lets a filter sidebar hold seven axes without scrolling. DURABILITY's lifeforce rule asks for plain language everywhere a newcomer looks and treats every step before a first contribution as a bug. Both can hold, but only through **progressive disclosure**: the dense controls ship collapsed, the reading path (search, a record, its sources, what to do about it) is full-size and plain-language, and no first-run action is behind a micro-label. If a newcomer has to parse the sidebar to get anywhere, the sidebar won and the rule lost.
- **A news ticker is a notification surface, and Pillar 3 forbids engagement bait.** The template's ticker is passive by construction: one headline, no badge, no unread count, no streak, no dot. Keep it that way. An unread count is the exact thing that rule is about.

# 12. Known drift to avoid

Real inconsistencies in the source repos. Do not copy them forward.

- **`MapThemeSelector.astro` in `mndatacenter` is not tokenized** — it hardcodes `bg-white/90`, `border-neutral-200`, `text-neutral-700`, `focus-visible:ring-emerald-500/60`. Every other control in that repo uses tokens. `templates/components/MapThemeSelector.astro` is the corrected version; use it.
- **Three names for one utility** — `.no-scrollbar` (wealldobettermn), `.hide-scrollbar` (mndatacenter), `.scroll-slim` (flockoffmn, and a genuinely different behavior). Standardize on `.hide-scrollbar` for hidden and `.scroll-slim` for thin-visible, and pick per pane by the rule in §8.
- **Two theming mechanisms** — `.dark` class (wealldobettermn, mndatacenter) versus `data-theme` attribute plus a `prefers-color-scheme` block (flockoffmn), which needs three selectors per palette and triples the surface for a value to drift. The class mechanism is canonical here.
- **Two ink ramps** — semantic (`--ink` … `--ink-4`) versus numeric (`--color-ink-950` … `--color-ink-100`). Semantic is canonical: the numeric ramp forces a component to know how dark a surface is, which is exactly what surface scopes exist to hide. If porting from a numeric ramp, map `ink-950 → --panel`, `ink-850 → --well`, `ink-800/700 → --hair-strong/--hair`, `ink-400/300 → --ink-3/--ink-2`, `ink-100 → --ink`.
- **`flockoffmn` alone carries `.prose-civic`, `.skip-link`, the global `:focus-visible` rule, `::selection`, and the global reduced-motion block.** These are better and belong everywhere — they are in the template.
