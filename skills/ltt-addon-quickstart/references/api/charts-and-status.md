# API Reference: Charts, Cards & Status

All constructors use dot calls and return `controller` or `nil, reason`. See [errors.md](../errors.md) for every reason string.

---

## `NewChart(parent, options)`
*Since minor 7*

Creates a native bar, line, or passive sparkline chart with per-column hit targets, explicit missing-data gaps, and optional reference guides.

- **Options (`options`)** (unknown keys are ignored):
  - `kind` (`"bars"` | `"line"` | `"spark"`, required): Chart style (`"spark"` is always passive).
  - `series` (`table[]`, required): Nonempty array of `{id, title, color? = {r, g, b}}` (`color` defaults to mint for series 1, violet for others).
  - `legend` (`boolean`, default `false`): Shows series titles along the top when `height >= 64` and `kind ~= "spark"`.
  - `visible` (`function(seriesID)`, default all visible): Predicate filtering which series render.
  - `zero` (`boolean`, default `false`; always `true` for `"bars"`): Forces `0` into the Y range and draws a zero baseline (except on `"spark"`).
  - `passive` (`boolean`, default `false`): Disables hover tooltips and click hit targets.
  - `tick` (`function(rowID, row)`, default `nil`): Formats X-axis tick labels when `height >= 46` and `kind ~= "spark"`.
  - `amount` (`function(value)`, default `nil`): Formats Y-axis high/low/zero labels when `width >= 180` and `kind ~= "spark"`.
  - `tip` (`function(rowID, row)`, default `nil`): Hover tooltip text for non-gap columns.
  - `gapTip` (`function(rowID, row)`, default `nil`): Hover tooltip text for missing-data (`values = {}`) columns.
  - `select` (`function(rowID, row)`, default `nil`): Click handler for non-gap columns.
  - `selected` (`function()`, default `nil`): Returns the selected row ID to highlight with a top gold bar.
  - `inspectGap` (`function(rowID, row)`, default `nil`): Click handler for missing-data columns.
  - `empty` (`string`, default `nil`): Centered message when no data points exist (omitted on `"spark"`).
  - `disabled` (`function()`, default `nil`): Disables hit targets and click dispatch when truthy.
- **Render arguments (`Render(rows, width, height, opacity?, guides?)`)**:
  - `rows`: Array of `{id (unique finite number or nonempty string), values = {[seriesID] = number}, time? (strictly increasing finite number on all or no rows), joined? (boolean or {[seriesID] = boolean})}`.
  - `width >= 6`, `height >= 6`, `opacity` in `0..1` (default `1`).
  - `guides`: Optional `{reference? (finite number), zone? (finite number), color? ({r, g, b})}`.
- **Fixed vs. changeable**: `kind` and `series` (IDs and colors) are fixed when `NewChart` is created. Pass every series up front and use `visible(seriesID)` to hide or show series between renders; create a second chart only when switching `kind` or changing series IDs or colors. `rows`, `width`, `height`, `opacity`, and `guides` change on each `Render`, all callbacks run fresh on each `Render` or interaction, and `legend`, `zero`, `passive`, and `empty` are also read from `options` on each `Render`.
- **Returns & controller**: `{frame, marks, lines, hits, labels, Render(rows, width, height, opacity?, guides?), Clear()}`.
- **Common reasons**: `chart`, `selected`, `inspectGap`, `kind`, `color`, `size`, `time`, `guides`, `range`, plus `guides` field names (`reference`, `zone`).

---

## `ChartLayout(rows, series, width, height, zero, guides)`
*Since minor 7*

Computes bottom-left plot coordinates, Y bounds, and baseline/guide positions without creating frames.

- **Arguments**: `rows` (same format as `NewChart.Render`), `series` (`{id, title}[]`), `width` (`>= 1`), `height` (`>= 1`), `zero` (`boolean`, optional), `guides` (`{reference?, zone?}`, optional).
- **Returns**: `{points = {[i] = {[seriesID] = {x, y, joined}}}, step, empty, low?, high?, zero?, reference?, zone?, [i] = x}` or `nil, reason`.
- **Common reasons**: `chart`, `time`, `guides`, `range`, plus `reference` / `zone` if non-finite in `guides`.

---

## `SampleSeries(rows, key, limit)`
*Since minor 7*

Downsamples a single series to at most `limit` points (`limit >= 4`) while preserving endpoints, per-bucket min/max, gap breaks, and original row references.

- **Arguments**: `rows` (same format as `NewChart.Render`), `key` (`string`, series ID), `limit` (integer `>= 4`).
- **Returns**: Dense array of `{id, time, values = {[key] = value}, original, joined}` or `nil, reason`.
- **Common reasons**: `series`, `time`.

---

## `NewSummaryCard(parent, options)`
*Since minor 7 · `SetOpacity` since minor 17*

Creates a selectable KPI summary card showing a title, primary amount, secondary detail, optional icon, and an embedded `60x22` sparkline.

- **Options (`options`)** (unknown keys are ignored):
  - `id` (`string`, required): Card ID and sparkline series ID.
  - `title` (`string`, required): Card heading.
  - `select` (`function(idOrNil)`, required): Click handler; clicking an already-selected card passes `nil`.
  - `selected` (`function()`, default `nil`): Returns the active card ID.
  - `icon` (`string` | `number`, default `nil`): Optional `20x20` icon left of the title.
  - `color` (`{r, g, b}`, default mint): Sparkline color.
  - `tip` (`string`, default `title .. " · " .. text`): Hover tooltip text.
  - `disabled` (`function()`, default `nil`): Disables clicks when truthy.
- **Returns & controller**: `{frame, spark, Render(width, text, detail?, rows?, opacity?), SetOpacity(background, text, icon, edge)}`. `Render` requires `width >= 120` and nonempty `text`, and returns total height.
- **Common reasons**: `card`, `series`, `summary`, `size`, `chart`, `time`, `opacity`.

---

## `NewProgress(parent)`
*Since minor 15 · `RenderSegments` / `SetOpacity` since minor 17*

Creates a compact progress indicator supporting indeterminate text-only scans, determinate filled bars, and multi-segment bar tracks. Use `NewProgress` when work has a known amount (or text-only status) and needs no lock; use `NewLoading` for a short blocking lock over a frame.

- **Arguments**: `parent` (required frame).
- **Returns & controller**: `{frame, label, track, fill}` with methods:
  - `Render(width, text, current, total?, opacity?)`: Requires `width >= 60`, nonempty `text`, finite `current`, optional finite `total` (`nil` hides track), `opacity` in `0..1` (default `1`). Returns height.
  - `Update(text, current, total?)`: Updates label and bar fill in place after `Render`.
  - `RenderSegments(width, text, segments, captionWidth?)`: Renders segmented bars (`width >= 60`, `captionWidth` in `[24, width]`, nonempty `segments` with `#segments * 3 <= width`; each segment `{base = {r, g, b}, parts = {{fraction (0..1), color = {r, g, b}}}, tip?}`, part fractions summing `<= 1`). Returns height.
  - `Clear()`: Hides the frame and clears stored width/fraction.
  - `SetOpacity(background, text, icon, edge)`: Overrides opacity (no args resets).
- **Common reasons**: `parent`, `size`, `progress`, `segments`, `opacity`.

---

## `NewLoading(parent, options)`
*Since minor 20*

Covers `parent` with a short blocking loading overlay while the host finishes brief work. Takes mouse clicks and wheel input, shows a small panel with a moving bar, frees keyboard focus inside `parent`, and leaves game keys alone. Use `NewLoading` for a short lock; use `NewProgress` when work has a known amount and needs no lock.

- **Arguments & options (`options`)** (unknown keys are ignored):
  - `parent` (`frame`, required): Frame to cover (cannot be `nil` or `UIParent`).
  - `options` (`table`, default `{}`):
    - `text` (`string`, default `"Loading"`): Nonempty label shown above the moving bar.
    - `rgb` (`{r, g, b}`, default inherits nearest owner's `popupRgb`, else `{0.055, 0.059, 0.067}`): Panel backdrop color (`0..1`).
    - `style` (`table` | `string`, default inherits from `parent`): Style table or built-in theme id (such as `"frostguard"`).
- **Returns & controller**: `{frame, Open(text?), Close()}`.
  - `Open(text?)`: Shows the cover over `parent`, optionally updating the label with nonempty `text`. Returns `true`, or `nil, "hidden"` when `parent` is not visible, or `nil, "text"` when `text` is invalid.
  - `Close()`: Hides the cover. `NewLoading` has no timer; the host must call `Close()`. It also closes automatically when `parent` hides.
- **Common reasons**: `parent`, `options`, `text`, `rgb`, `style`, `hidden`.

---

## `NewStatus(parent)`
*Since minor 6*

Creates an inline status banner with a color stripe, visible severity prefix, message text, and an optional action button.

- **Arguments**: `parent` (required frame).
- **Returns & controller**: `{frame, message, button, Render(width, kind, prefix, text, caption?, callback?)}`. `kind` must be `"info"`, `"warning"`, `"error"`, or `"success"`; `prefix` and `text` must be nonempty strings; providing `caption` requires function `callback`. Returns height.
- **Common reasons**: `parent`, `status`.
