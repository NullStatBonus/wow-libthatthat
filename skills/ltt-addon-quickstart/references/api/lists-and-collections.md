# API Reference: Lists, Tables & Collections

All constructors use **dot calls** and return `controller` or `nil, reason`.

---

## `NewTracker(parent, options)`
*Since minor 6 · compact rows since minor 9 · idle keyboard release since minor 15 · `expand`, `expandIcon`, `fit`, `page`, `SetOutline`, `Anchor` since minor 17*

Reusable row-recycled tracker for HUDs, pickers, and interactive checklists. Idle trackers install zero keyboard handlers so chat typing is never blocked.

- **Options**:
  - `items()`: Returns dense array of `{id, title, detail, trailing, tip, disabledReason, expand = {title, expanded, disabledReason}, secondary = {icon = "more" | "chevron", title, tip, disabledReason}}`.
  - `rowHeight`: Default `46`; set `16` or `20` for compact HUD rows (min width `130`).
  - `search`: `true` (default) or `false`; supports `searchDelay`, `match(item, query)`, `onQuery(query, visibleSelectionId)`.
  - `fit = true`: Auto-size HUD up to max height cap and release wheel when all rows fit.
  - `expandIcon`: `"box"` (default), `"plain"`, `"chevron"`, or `"folder"`.
  - `outline`: Boolean for side button borders (default `false`).
  - `selected()`, `select(id)`, `expand(id)`, `secondary(id)`, `page(direction)`, `empty`.
- **Methods**: `Refresh(width, height, resetOffset)`, `Anchor(id, part, closeFn)`, `Focus(index, part)`, `FocusSearch()`, `Reset()`, `SetOutline(bool)`.

---

## `NewList(parent, options)`
*Since minor 15*

Virtualizing scroll list for **variable/mixed-height rows** with keyed reveal and targeted visible-row invalidation.

- Supports `Invalidate(id)` to refresh a single visible row (e.g., late item name) without repainting neighbors, plus `Anchor` and `Reveal(id)` to keep the player's current entry in view across layout changes.

---

## `NewDataTable(parent, options)`
*Since minor 7 · `sortable`, `FocusHeader`, `Invalidate` since minor 15*

Fixed-height multi-column table with sticky headers, optional totals footer, row pooling, keyboard header sorting, and custom child binding (such as inline sparklines).

- **Options**: `columns = {{id, title, weight, numeric = true, sortable = true}}`, `select(id, row)`, `selected()`, `empty`, `bind(button, row, width, rowHeight)`.
- **Methods**: `Render(rows, width, height, totals, offset)`, `Invalidate(id)`, `FocusHeader(index)`.

---

## `NewCollectionBrowser(parent, source)` & `NewCollectionPage(source)`
*Since minor 6 · `Suspend()` drawer return since minor 17*

One data source powering three switchable views—**Tree** (split pane ≥520px, Back-navigated below), **Ledger** (group tabs + shortage sort + inline marks), and **Gallery** (tiles + movable inspector)—with shared search, category filters, and cross-group item marks.

- `NewCollectionPage(source)` returns a `render(body, width, window, height)` function for `NewSettingsWindow` (exposing `window.collection`).
- `NewCollectionBrowser(parent, source)` mounts directly on any host panel.
- **Source contract**: `groups()`, optional lazy `children(group)`, `categories = {{id, label, rgb}}`, `getMark(itemID, catID, groupID)`, `setMark(itemID, catID, on, groupID)`, `detail(group, item)`, `run(actionID, groupID, itemID)`, `scope()`, `strings`, optional `getMode`/`setMode`, `matches`, `rgb`, `background`.
- **Methods**: `Layout(width, height)` (min `200×188`), `Refresh()`, `Close()`, `SetQuery(text)`, `Filter(index)`, `Select(groupID, itemID)`, `SetGroup(id)`, `Sort()`, `SetMode("tree" | "ledger" | "gallery")`, `Inspect()`, `Back()`, `Suspend()` (returns one-use resume function for `NewDrawer`).

---

## `NewScrollArea(parent)`
*Since minor 7*

Scrollable viewport with automatic 28px scrollbar reservation and nested wheel handoff (inner tables/trackers scroll first, then yield to the enclosing `NewScrollArea` at either edge).

- Anchor `area.frame`, place children on `area.body`, and call `area.Refresh(width, height, contentHeight, optionalOffset)`.

---

## `NewScrollbar(parent, options)`
*Since minor 7*

Standalone vertical slider bound to host pixel offsets via `get` and `set`. Call `Refresh(viewportHeight, contentHeight)` to update bounds without triggering callbacks.
