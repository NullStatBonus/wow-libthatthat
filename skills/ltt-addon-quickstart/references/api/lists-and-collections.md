# API Reference: Lists, Tables & Collections

All constructors use dot calls and return `controller` or `nil, reason`. See [errors.md](../errors.md) for every reason string.

---

## `NewTracker(parent, options)`
*Since minor 6 · compact rows since minor 9 · idle keyboard release since minor 15 · `expand`, `expandIcon`, `fit`, `page`, `SetOutline`, `Anchor` since minor 17 · `interactive` & `warning` since minor 22*

Creates a row-recycled tracker for HUDs, pickers, and checklists that installs no keyboard handlers while idle.

- **Options (`options`)** (unknown keys are ignored; non-function `select`/`selected`/`run`/`match` throws when invoked):
  - `items` (`function()`, required): Returns a dense array of `{id, title, detail?, trailing?, tip?, disabledReason?, indent?, separator?, interactive?, warning?, expand?, secondary?}`. `indent` must be `>= 0`; `separator` is boolean; `interactive = false` (since minor 22) makes a heading: no hover, no drag, no selection mark, no `select`, no keyboard focus, full opacity. Its tooltip and side buttons still work. `warning = true` (since minor 22) draws the title and the value in the warning color, with a warning sign before the title. Also say it in the text. An older copy ignores both; `expand` (when `options.expand` is set) is `{title, expanded (boolean), disabledReason?, tip?}`; `secondary` (when `options.secondary` is set) is `{title, icon? ("more" | "chevron"), disabledReason?, tip?}`.
  - `rowHeight` (`number`, default `46`, `>= 16`): Passing a value enables compact row layout (min width `130`, multi-line wrapped rows; default mode uses min width `160` and min height `120`).
  - `search` (`boolean`, default `true`): Pass `false` to omit the search box.
  - `searchDelay` (`number`, default `0`, `>= 0`): Debounce delay in seconds for search typing (also reads optional `options.scope()`).
  - `scope` (`function()`, default `nil`): When its returned value changes, a pending search is dropped (used with `searchDelay`).
  - `match` (`function(item, query)`, default substring match on `title .. " " .. detail`): Custom search predicate.
  - `onQuery` (`function(query, visibleSelectedID)`, default `nil`): Called when the query commits.
  - `empty` (`string`, default `"No matches"`): Text shown when zero rows match.
  - `selected` (`function()`, default `nil`): Read on `Refresh` to set `view.selected`. Clicking a row always sets `view.selected` and shows the gold stripe, even when `selected` is omitted. To keep no selection, pass `selected = function() return nil end` and call `Refresh()` after the click.
  - `select` (`function(id)`, default `nil`): Called when a row is clicked, after `view.selected` updates and the rows repaint.
  - `run` (`function(id)`, default `nil`): Adds a bottom-right action button enabled for the selected visible row.
  - `actionTitle` (`string`, default `"Open"`): Caption for the `run` action button.
  - `expand` (`function(id)`, default `nil`): Enables per-row left expand/collapse buttons and calls `expand(id)` on click.
  - `expandIcon` (`"box"` | `"plain"` | `"chevron"` | `"folder"`, default `"box"`): Glyph style for `expand` buttons.
  - `secondary` (`function(id)`, default `nil`): Enables per-row right secondary buttons and calls `secondary(id)` on click.
  - `outline` (`boolean`, default `false`): Shows borders around `expand` and `secondary` side buttons.
  - `fit` (`boolean`, default `false`): Shrinks frame height to content up to the `Refresh` height cap and releases the mouse wheel when all rows fit.
  - `page` (`function(direction)`, default `nil`): Called with `1` or `-1` when wheeling past scroll bounds.
  - `onDragStart` (`function(id)`, default `nil`) & `onDragStop` (`function(id)`, default `nil`): Row drag handlers; must be supplied together or omitted together (`onDragStart` returns truthy to mark a drag active).
- **Returns & controller**: `{frame, scroll, rows, query, filtered, items, selected, current, search?, action?, Refresh(width?, height?, fromTop?), Anchor(id, part?, close?), Focus(index, part?), FocusSearch(), Reset(), SetOutline(enabled), CancelSearch()?, FlushSearch()?}`. `Refresh` returns `true, actualHeight` or `nil, reason` (`"items"`, `"indent"`, `"separator"`, `"secondary"`, `"expand"`, `"size"`).
- **Common reasons**: `tracker`, `searchDelay`, `expandIcon`, `drag`, `fit`, `outline`, `row`, `close`, `focus`, plus `Refresh` reasons `items`, `indent`, `separator`, `secondary`, `expand`, `size` and bad callback type names (`expand`, `page`, `onQuery`, `onDragStart`, `onDragStop`).

---

## `NewList(parent, options)`
*Since minor 15*

Creates a virtualized scroll list for variable-height or fixed navigation rows with keyed reveal and single-row invalidation.

- **Options (`options`)** (unknown keys are ignored):
  - `measure` (`function(row, width)`, default built-in layout): Returns row height (`>= 16`). Cannot combine with `navigation = true`.
  - `bind` (`function(button, row, width, height)`, default `nil`): Custom row renderer; requires `measure`.
  - `navigation` (`boolean`, default `false`): Fixed-height (`51` + `4` gap) single-line title/detail navigation rows; disallows `measure` and row `icon`/`extra`/`trailing`.
  - `alternating` (`boolean`, default `false`): Alternating row background shading.
  - `empty` (`string`, default `""`): Message shown when `data` is empty.
  - `select` (`function(id, row)`, default `nil`), `selected` (`function()`, default `nil`), `disabled` (`function()`, default `nil`): Row selection and disable gates.
- **Row fields (`Render(data, width, height, offset?)`)**: Dense array of `{id (unique finite number or nonempty string), title, detail?, trailing?, extra?, icon?, tip?, disabledReason?}`. `width >= 100`, `height >= 24`, `offset >= 0`.
- **Returns & controller**: `{frame, scroll, buttons, Render(data, width, height, offset?), Anchor(), Reveal(id), Invalidate(id), Focus(id), Blur(), SetOpacity(background, text, icon, edge)}`. `Anchor()` returns `id, inset`.
- **Common reasons**: `alternating`, `list`, `data`, `size`, `id`, `title`, `row`, `height`, `focus`, `opacity`.

---

## `NewDataTable(parent, options)`
*Since minor 7 · `sortable`, `FocusHeader`, `Invalidate` since minor 15*

Creates a fixed-height multi-column table with sticky headers, optional totals footer, row pooling, and keyboard-accessible header sorting.

- **Options (`options`)** (unknown keys are ignored):
  - `columns` (`table[]`, required): Nonempty array of `{id, title, weight? (default 1, >= 0.01), numeric? (boolean), sortable? (boolean)}`.
  - `rowHeight` (`number`, default `28`, `>= 18`): Height of header, totals, and each data row.
  - `alternating` (`boolean`, default `false`): Alternating row shading and brighter cell text.
  - `rowSeparator` (`boolean`, default `false`): Draws a 1px bottom separator on each data row.
  - `sort` (`function(colID, dir)`, required if any column has `sortable = true`): Called with column ID and `"asc"` or `"desc"`.
  - `sorted` (`function()`, required if any column has `sortable = true`): Returns active `colID, dir` (`"asc"` | `"desc"` or `nil, nil`).
  - `disabled` (`function()`, default `nil`): Disables header sort buttons and row clicks.
  - `empty` (`string`, default `""`): Empty-state text.
  - `select` (`function(id, row)`, default `nil`), `selected` (`function()`, default `nil`), `bind` (`function(button, row, width, rowHeight)`, default `nil`).
- **Row fields (`Render(data, width, height, total?, offset?)`)**: Each row needs unique `id` (finite number or nonempty string), `[col.id]` cell values, and optional `tip`, `disabledReason`. `width >= 100`, `height >= 2 * rowHeight + 48`.
- **Returns & controller**: `{frame, scroll, headers, totals, buttons, headerControls, Render(data, width, height, total?, offset?), Invalidate(id), Focus(id), Blur(), FocusHeader(id)}`.
- **Common reasons**: `alternating`, `columns`, `rowSeparator`, `height`, `weight`, `sort`, `data`, `size`, `id`, `header`, `focus`.

---

## `NewCollectionBrowser(parent, source)`
*Since minor 6 · `Suspend()` drawer return since minor 17*

Mounts a three-mode browser (**Tree**, **Ledger**, **Gallery**) with search, category filters, cross-group item marks, and a movable inspector.

- **Options (`source`)** (unknown keys are ignored; `Layout(w, h)` throws `"collection bounds"` if `w < 200` or `h < 1`):
  - `groups` (`function()`, required): Returns array of `{id, title, skill?, expanded?, items?, actions?}` (`actions`: `{id, label, disabledReason?}[]`).
  - `detail` (`function(group, item)`, required): Returns `{description?, sections? = {{title?, rows = {string | {label, value}}}}, actions? = {{id, label, disabledReason?}}}`.
  - `children` (`function(group)`, default `nil`): Lazy item loader overriding `group.items`. Item fields: `{id, itemID?, title, icon?, description?, required?, owned?, remaining?, shortage?}`.
  - `categories` (`table[]`, default `{}`): Array of `{id, label, rgb = {r, g, b}}`. Nonempty `categories` requires both `getMark` and `setMark`.
  - `getMark` (`function(itemID, catID, groupID)`, required when `#categories > 0`): Returns `marked (boolean | nil), disabledReason?`.
  - `setMark` (`function(itemID, catID, on, groupID)`, required when `#categories > 0`): Writes mark state.
  - `run` (`function(actionID, groupID, itemID?)`, default `nil`): Executes group or item detail actions.
  - `scope` (`function()`, default `nil`): Scope token checked before showing details, flushing delayed search, or resuming from `Suspend()`.
  - `matches` (`function(group, item, query)`, default substring match on `item.title`): Custom search matcher.
  - `getMode` (`function()`, default `nil`) & `setMode` (`function(mode)`, default `nil`): Optional persisted mode (`"tree"` | `"ledger"` | `"gallery"`).
  - `closeStyle` (`"slate"` | `"blizzard"` | `"glyph"`, default `"slate"`, `"glyph"` since minor 21): Close button style for the floating Gallery/Inspect window.
  - `searchDelay` (`number`, default `0`, `>= 0`): Debounce delay in seconds for the search box.
  - `tabStyle` (`"underline"` | `nil`, default `nil`): Pass `"underline"` to render mode switcher as underline tabs instead of buttons.
  - `rgb` (`{r, g, b}`, default `{0.058, 0.061, 0.07}`): Panel backdrop color (`0..1`). An invalid `rgb` returns `nil, "rgb"` and creates no frame.
  - `background` (`number`, `0..1`): Backdrop opacity. An invalid `background` returns `nil, "background"` and creates no frame.
  - `strings` (`table` of localized labels: `search`, `clear`, `back`, `inspect`, `choose`, `owned`, `required`, `remaining`, `details`, `empty`, `all`, `none`, `columns`, `tree`, `ledger`, `gallery`).
- **Returns & controller**: `{frame, scroll, detail, search, mode, query, expanded, folded, modes, modeTabs?, buttons, filter, group, selected, sorted, inspector?, Layout(width, height), Refresh(), Close(), SetMode(mode), SetQuery(text), Filter(index), SetGroup(id), Sort(), Select(groupID, itemID), Back(), Inspect(), Suspend(), Mark(item, cat, group), ToggleMark(catID), Run(action, group, item), CancelSearch()?, FlushSearch()?}`.
- **Common reasons**: `collection`, `closeStyle`, `searchDelay`, `tabStyle`, `rgb`, `background`, `categories`, `category`, `marks`, plus bad callback key names (`getMode`, `setMode`, `children`, `run`, `matches`).

---

## `NewCollectionPage(source)`
*Since minor 6*

Wraps `NewCollectionBrowser` as a page `render(body, width, view, height)` function for `NewSettingsWindow`.

- **Arguments**: `source` (`table`, same contract as `NewCollectionBrowser`). Validated lazily on first render via `assert`, so invalid `source` throws at render time (caught by `NewSettingsWindow` recovery when configured).
- **Returns**: `render(body, width, view, height)` function that sets `view.collection`, registers `browser.Close` with `view.OnLeave`, and returns `browser.Layout(width, height)`.
- **Common reasons**: Propagates `NewCollectionBrowser` errors on first render.

---

## `NewScrollArea(parent)`
*Since minor 7*

Creates a scrollable viewport with automatic 28-unit scrollbar reservation and nested wheel handoff to outer LTT scroll areas.

- **Arguments**: `parent` (required frame).
- **Returns & controller**: `{frame, body, Refresh(width, height, extent, offset?)}` (`width >= 48`, `height >= 48`, `extent >= 0`, optional `offset >= 0`).
- **Common reasons**: `parent`, `size`.

---

## `NewScrollbar(parent, options)`
*Since minor 7*

Creates a standalone vertical scrollbar slider bound to host pixel offsets.

- **Options (`options`)** (unknown keys are ignored):
  - `get` (`function()`, required): Returns current pixel offset.
  - `set` (`function(offset)`, required): Writes new pixel offset when dragged.
  - `disabled` (`function()`, default `nil`): Disables slider interaction when truthy.
- **Returns & controller**: `{frame, Refresh(height, extent)}` (`height >= 32`, `extent >= 0`; updates bounds without calling `set`).
- **Common reasons**: `binding`, `size`.
