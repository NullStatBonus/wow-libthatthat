# API Reference: Settings, Forms & Profiles

All constructors use **dot calls** and return `controller` or `nil, reason`.

---

## `NewFormPage(host)`
*Since minor 17*

Builds a measured settings page descriptor for `NewSettingsWindow({native = true})` supporting direct callbacks, registered AceConfig bindings, or both side by side.

- **Direct mode**: Pass `id`, `title`, `scope()`, and `items` (headings, field descriptors, custom widgets, actions). Requires only LibStub + LTT.
- **Registered mode**: Pass `app`, `registry` (`NewSettingsRegistry()`), `scope()`, `strings`, and `items` with `{bind = {"group", "field"}, reason = ..., confirmTitle = ..., target = fn}`. Reuses original AceConfig getters, setters, validators, hidden/disabled gates, and confirmations.
- **Multi-select layout**: `kind = "multi"` supports inline wrap (default) or `layout = "expand", choose = L.Choose`.

---

## `NewForm(parent, items, changed)`
*Since minor 10*

Measured vertical layout of headings, fields (`NewFieldRow`), action rows, and custom widget factories (`{visible = fn, create = function(parent, reflow, nextField) return {frame = frame, Refresh = function(width, disabledReason) return height end} end}`). `NewForm` keeps only the first return value from `create`; `Refresh` must return a nonnegative height (`0` hides `frame`), and optional `Focus`, `Commit`, and `leaveDraft` fields participate in Tab navigation and draft cleanup. Hidden rows consume zero space. Call `form.Refresh(width)` after data, visibility, scale, or profile changes.

---

## `NewFieldRow(parent, options)`
*Since minor 6 · `arrows = true` / `exact = true` since minor 9 · `pick = true` since minor 10*

Responsive settings row (label + help on the left at ≥400px, stacked below 400px) with inline validation errors, reserved unit/reset slots, and scoped draft handling.

- **Supported `kind` values**:
  - `text`, `number` (`min`, `max`, `integer`, `unit`, `invalid`)
  - `money` (exact copper integer; optional `arrows = true`; localized `strings = {gold, silver, copper, invalidGold, invalidCoins, reset}`)
  - `range` (`min`, `max`, `step`, `unit`, optional `exact = true` for typed entry)
  - `check` (native checkbox + clickable label)
  - `choice` (`choices = {{id, title, disabledReason}}`)
  - `color` (RGB `{r, g, b}` in `0..1`; pass `pick = true` for LTT's native RGB picker or a custom `pick(rgb, accept)`)
- **Common options**: `title`, `help`, `get`, `set`, `reset`, `validate(value)`, `disabled()`, `scope()`, `reflow()`, `buttonStyle`.
- **Methods**: `Layout(width)`, `Refresh(forceDiscard)`, `Commit()`.

---

## `NewControl(parent, options)`
*Since minor 7 · `emphasis` / `align` / `indicator` / `SetOpacity` since minor 17*

Standalone control mountable on any host frame—no settings window or Ace3 required.

- **Supported `kind` values**: `button`, `icon`, `row`, `toggle`, `disclosure`, `check`, `segments`, `tabs`, `radio`, `dropdown`, `multi` (supports `keepOpen = true` since minor 15), `text`, `number`, `money`, `search` (`live`, `searchDelay`, `itemDrop`), `stepper`, `range`, `color`.
- **Common options**: `title`, `icon`, `tip`, `choices`, `get`, `set`, `run`, `disabled()`, `scope()`, `buttonStyle`, `emphasis = "secondary"`, `align`, `indicator`, `format(labels)`.
- **Methods**: `Refresh(width)`, `Clear()`, `Focus(index)`, `Blur()`, `SetOpacity(fill, text, icon, edge)`. Buttons also expose `SetText`, `GetText`, `Resize`, `SetDisabled(reason)`. Money exposes `Focus("gold" | "silver" | "copper")`.

---

## `NewChoiceCards(parent, entries, read, choose, multiple)`
*Since minor 5*

Large explanatory cards for consequential choices (strategy presets, notification styles). Set `multiple = false` for single selection or `multiple = true` for independent toggles. Selection always reads from `read()`.

---

## `NewChoices(parent, width, entries, read, choose)`
*Since minor 3*

Fixed-width explanatory choice list (`width ≥ 120`). Exposes buttons, total height, and `Refresh()`.

---

## `NewSettingsRegistry()`
*Since minor 17*

Lightweight bridge for addons with existing AceConfig option tables. Connects `NewFormPage` bindings to the host's registered handlers and `Notify(app)` refreshes without AceConfigDialog.

---

## `NewProfilesPage(host)`
*Since minor 16*

Standard six-row Profiles page descriptor for `NewSettingsWindow` (Switch personal/shared, Reset, Create new, Switch existing, Copy from, Delete unused). LTT owns all confirmations and validation; the host owns storage via two callbacks:

- `read()`: Returns `{owner, active, character, default, names, deletable}` (raw keys) or `nil, localizedReason` when locked. Pure read—never writes.
- `apply(op, key, from)`: Performs `"switch"`, `"reset"`, `"create"`, `"copy"`, or `"delete"` after re-checking eligibility. Returns `true` or `false, localizedReason`.

---

## `ProfileOptions(db, noDefaultProfiles)`
*Since minor 5 (compatibility helper)*

Returns a profile options table for legacy callers that still inspect AceDB option metadata. New and migrated addons should mount `NewProfilesPage` instead.

---

## `MoneyParts(amount)` & `MoneyCopper(gold, silver, copper)`
*Since minor 6*

Exact integer currency helpers (no floating-point drift, no silent carry/clamping):
- `MoneyParts(18025)` → `1, 80, 25`
- `MoneyCopper(1, 42, 25)` → `14225` (validates whole digits, `0–99` for silver/copper, max `9007199254740991`; returns `nil, failingPart` on invalid input).

---

## Settings helpers

- `NewTabbedPage(options)` keeps related views on one page. Give each entry in `options.tabs` an `id`, a `title` and a `render` function.
- `NewCommandList(parent, entries)` displays pairs of command text and help text. Call `Refresh(width)` to measure the list. Below 420 units, help moves under each command.
- `NewSectionHeading(parent)` creates a heading with a separator. Call `Render(width, text, false)` to omit the line.
- `NewInlineActions(parent, options)` places Save and Cancel beside an editor. Supply localized `saveTitle` and `cancelTitle` hints and the `save` and `cancel` callbacks.
- `ProfileDisplayName(key, character, names)` returns a display label without changing the stored key. Pass the current character key and the table of saved profiles so ambiguous names keep their original labels.
