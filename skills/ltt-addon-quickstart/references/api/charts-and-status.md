# API Reference: Charts, Cards & Status

All constructors use **dot calls** and return `controller` or `nil, reason`.

---

## `NewChart(parent, options)`
*Since minor 7*

Native bar, line, and passive sparkline renderer with stable series colors, clickable full-height hit columns, explicit missing-data gaps, and optional threshold reference guides.

- **Options**:
  - `kind`: `"bars"`, `"line"`, or `"spark"` (always passive; recommended `64×18` in table rows, `60×22` in summary cards).
  - `series`: Ordered dense array `{{id, title, color = {r, g, b}}}`.
  - `legend = true`, `visible(seriesID)`, `zero = true` (for signed lines), `passive = true`.
  - `tick(id, row)`, `amount(value)`, `tip(id, row)`, `gapTip(id, row)`, `select(id, row)`, `disabled()`, `empty`.
- **Methods**:
  - `Render(rows, width, height, opacity, guides)`: Each row has `{id, values = {[seriesID] = number}, time, joined}`. Empty `values = {}` marks an independently hoverable missing bucket. Optional `guides = {reference = n, zone = n, color = {r, g, b}}` draws a reference line and shaded threshold zone.
  - `Clear()`: Hides pooled marks and releases hit data.

---

## `ChartLayout(rows, series, width, height, zero, guides)`
*Since minor 7*

Pure layout calculation returning bottom-left coordinates, bounds, and optional baseline for custom chart integrations or testing.

---

## `SampleSeries(rows, key, limit)`
*Since minor 7*

Optional single-series downsampler (`limit ≥ 4`) that preserves endpoints, per-bucket min/max, discontinuities, and original row references. Keep original rows for exact tables and hoverable missing buckets.

---

## `NewSummaryCard(parent, options)`
*Since minor 7 · `SetOpacity` since minor 17*

Selectable KPI card displaying a title, primary amount, secondary detail, optional icon, and embedded sparkline.

- **Options**: `id` (matches spark series ID), `title`, `icon`, `tip`, `color`, `selected()`, `select(id)` (second click sends `nil` to clear isolation).
- **Methods**: `Render(width, amountText, secondaryText, rows, opacity)` (returns height), `SetOpacity(fill, text, icon, edge)`.

---

## `NewProgress(parent)`
*Since minor 15 · `SetOpacity` since minor 17*

Compact progress indicator supporting both indeterminate scans (`total = nil`, text only) and determinate operations (`current / total`, clamped fill track).

- **Methods**:
  - `Render(width, text, current, total, opacity)` (`width ≥ 60`, returns height).
  - `Update(text, current, total)` (reuses label and textures in place).
  - `Clear()` (hides display on cancel/dismissal; call `Render` to restart).
  - `SetOpacity(fill, text, icon, edge)`.

---

## `NewStatus(parent)`
*Since minor 6*

Inline status banner with color stripe **and** visible severity word (`info`, `warning`, `error`, `success`) plus an optional action button.

- **Methods**: `Render(width, kind, label, text, caption, callback)` (returns height; omit `caption` and `callback` for read-only status).
