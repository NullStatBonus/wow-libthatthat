# API Reference: Settings, Forms & Profiles

All constructors use dot calls and return `controller` or `nil, reason`. See [errors.md](../errors.md) for every reason string.

---

## `NewFormPage(host)`
*Since minor 17*

Builds a measured settings page descriptor for `NewSettingsWindow` supporting direct callbacks, registered AceConfig bindings, or both on one page.

- **Options (`host`)** (unknown keys are ignored; bound AceConfig resolution errors throw at render time and are handled by `NewSettingsWindow` recovery when enabled):
  - `id` (`string`, required): Unique page ID (cannot be `"profiles"` in any case).
  - `title` (`string`, required): Page title.
  - `items` (`table[]`, required, nonempty): Ordered row descriptors:
    - Direct items: `{heading, rule?}`, `{description}`, `{actions = {{title, run, disabled?}}, disabled?, scope?}`, `{create(parent, reflow, advance), visible?, disabled?}`, `{kind = "multi", title, choices = {{id, title, disabledReason?}}, get(id), set(id, on), layout?, choose?, help?, invalid?, scope?, disabled?, visible?}`, or any `NewFieldRow` descriptor (including `popupRgb`, since minor 18). Any field or custom item may set a unique `fieldKey` (`string`, disallowed on `actions`/`heading`/`description`).
    - Bound items: `{bind = {"group", "key", ...}, layout?, choose?, reason?, confirmTitle?, target?, order?, fieldKey?, compact?, exact?, unit?, arrows?, invalid?, popupRgb?}`. Cannot include `"profiles"` in `bind` or combine `bind` with `create`, `actions`, `get`, `set`, `heading`, `description`, or `scope`. `layout` accepts `"wrap"` (default) or `"expand"`.
  - `group` (`string`, default `nil`): Optional navigation group heading.
  - `help` (`string`, default `nil`): Optional subtitle text below the page heading. Since minor 21.
  - `scope` (`function()`, default `nil`): Returns the active scope token; inherited by items without their own `scope`.
  - `app` (`string`, required when any item uses `bind`): Registered AceConfig app name.
  - `registry` (`table`, required when any item uses `bind`): Controller from `NewSettingsRegistry()` (must expose `Resolve` and `Subscribe`).
  - `strings` (`table`, default `{}`): Optional localized overrides `{disabled, empty, stale, unavailable, failed}`.
  - `targets` (`table[]`, default `nil`): Reveal targets passed through to `NewSettingsWindow`.
  - `onError` (`function(reason)`, default `nil`): Called when a bound execute action fails or is rejected.
- **Confirmed bound actions** (updated in minor 18): A bound execute item with `confirm` (`confirm = true` + `confirmText`, or a `confirm` function) and `target` opens its `NewConfirmation` centered on the settings window instead of inside the scrolling form, so short pages do not clip its title or description. It shows no failure text while the selection and scope stay valid. If the selection or scope changes, Confirm is disabled and the status line shows `strings.unavailable · strings.stale` (default `"Unavailable"` and `"Selection changed. Try again."`). If the action is hidden or disabled, Confirm is disabled and the status line shows `strings.unavailable · item.reason`, or `strings.disabled`, or `"This action is no longer available."`.
- **Returns**: Page descriptor `{id, title, group, help, targets, render}` for `NewSettingsWindow`. At render time sets `window.form`.
- **Common reasons**: `page`, `fieldKey`, `item`, `layout`, `registry`, `path`, `binding`, `multi`.

---

## `NewForm(parent, items, changed, options)`
*Since minor 10*

Lays out a vertical column of headings, descriptions, `NewFieldRow` inputs, action rows, and custom widget factories with Tab navigation and draft cleanup.

- **Arguments & options (`options`)** (unknown keys in `options` are ignored; invalid `NewFieldRow` items throw "NewForm row N (label): reason", using `title`, else `fieldKey`, else "untitled", and a custom `Refresh` returning `< 0` or non-number throws `"row height"`):
  - `parent` (required frame).
  - `items` (`table[]`, required): Array of `{heading, rule?}`, `{description}`, `{actions = {{title, run, disabled?}}, disabled?, scope?}`, `{create(parent, reflow, advance)}`, or `NewFieldRow` descriptors (including `popupRgb`, since minor 18, and `look` / `opacity`, since minor 20). Any item may set `visible()`; field/custom items may set unique `fieldKey`. When a player changes a field and `visible()` shows or hides another row, the form lays out its rows again at once. Custom `create` returns `{frame, Refresh(width, disabledReason), Focus?, Commit?, leaveDraft?}` (`Refresh` returns height `>= 0`; `0` hides `frame`).
  - `changed` (`function(height)`, default `nil`): Called after an internal reflow changes form height.
  - `options` (`table`, default inherits enclosing `NewSettingsWindow.formLayout` or `{}`):
    - `headings` (`"rule"` | `nil`, default `nil`): Renders section headings with `NewSectionHeading` and 24-unit spacing.
    - `actions` (`"flow"` | `nil`, default `nil`): Flows adjacent action rows left-aligned on the same line when space allows.
    - `maxWidth` (`number` `>= 120` | `nil`, default `nil`): Validated here and applied by `NewFormPage`/`NewProfilesPage`.
- **Returns & controller**: `{frame, rows, height, Refresh(width), Field(key), Release()}`.
- **Common reasons**: `form`, `formLayout`, `fieldKey`, `width`.

---

## `NewFieldRow(parent, options)`
*Since minor 6 · `arrows = true` / `exact = true` since minor 9 · `pick = true` since minor 10 · `popupRgb` since minor 18 · `look` / `opacity` since minor 20*

Creates a responsive labeled settings row (label left at `>= 400`, stacked below `400`) with validation errors, reset slot, and scoped draft handling.

- **Options (`options`)** (unknown keys are ignored; `get()` runs during construction and throws if it errors or returns a non-table for `kind = "color"`):
  - `title` (`string`, required): Field label.
  - `get` (`function()`, required): Reads current value.
  - `set` (`function(value)`, required): Commits validated value; return `false, reason` to show an inline error.
  - `kind` (`"text"` | `"number"` | `"money"` | `"range"` | `"check"` | `"choice"` | `"color"`, default `"text"`).
  - `help` (`string`, default `nil`), `disabled` (`function()`, returns reason string or boolean), `visible` (`function()`), `scope` (`function()`), `validate` (`function(value)` returning `ok, reason`), `reset` (`function()` returning `ok, reason`), `reflow` (`function()`), `nextField` (`function(step)`), `buttonStyle` (`"steel"` | `"outline"` | `"gold"`).
  - `popupRgb` (`{r, g, b}`, default `nil`, since minor 18): Backdrop color (`0..1`) for popups created inside this row (such as the `"choice"` menu). The nearest owner setting `popupRgb` wins; an explicit `rgb` on the popup wins over `popupRgb`. An invalid `popupRgb` returns `nil, "popupRgb"` and creates no frame.
  - `compact` (`boolean`, default `true` for `"choice"`, `false` otherwise): Constrains choice, number, or money control width.
  - `escape` (`function()`, default `nil`), `enter` (`function()`, default `nil`, allowed only for `kind == nil` or `"text"`).
  - Number/range options: `min`, `max` (both required for `"range"` with `max > min`), `step` (default `1`, `>= 0.000001`), `integer` (`boolean`, `"number"` only), `exact` (`boolean`, adds numeric edit box to `"range"`), `unit` (`string`), `invalid` (`string`).
  - Money options: `arrows` (`boolean`, adds up/down coin steppers), `strings` (`{gold, silver, copper, invalidGold, invalidCoins, reset, invalid, unavailable}`).
  - Check options: `look` (`"box"` | `"switch"`, default `"box"`, since minor 20; `"switch"` draws a 40×20 sliding switch where the knob side shows the state, with the same `get`, `set`, `disabled`, and label click as a check box).
  - Choice options: `choices` (`{id, title, disabledReason?}[]`, required for `"choice"`), `indicator` (`boolean`, default `true` on compact choice).
  - Color options: `pick` (`true` for `PickColor` or `function(rgb, accept)`; receives and may return a fourth alpha part when `opacity = true`), `previewColor` (`function(rgb, done)` with `pick = true`), `opacity` (`boolean`, default `false`, since minor 20; shows the game color picker's opacity bar and a percentage beside the swatch, reads `{r, g, b, a}` with missing `a` as `1`, and writes `{r, g, b, a}`; without it colors keep three parts; for separate background, text, and icon opacity use `NewAppearanceEditor`).
- **Returns & controller**: `{frame, inputs, error, control?, labelButton?, slider?, track?, amount?, menu?, swatch?, percent?, arrows?, unit?, reset?, Layout(width), Refresh(discard?), Commit(), Focus(key?)?, Blur()?, leaveDraft()?, InsertLink(link)?}`. `inputs` keys are `gold`, `silver`, `copper` for `kind = "money"` and `value` for other editable kinds (`"text"`, `"number"`, and `"range"` with `exact = true`). `control` is a `CheckButton` for `kind = "check"`, and a plain `Button` without `SetOpacity` for `kind = "choice"` and `kind = "color"`. `menu` is present only for `kind = "choice"` and is the `NewActionMenu` controller, which has `SetOpacity`. `Commit()` returns `false` when hidden, covered, disabled, stale, or already writing; `false, "clean"` when there is no unsaved draft; `nil, reason` (from `fail`, where `reason` may be `nil` if `options.invalid`, `validate`, or `set` supplies none) when the draft is invalid or rejected; and `true` when written or unchanged.
- **Common reasons**: `field`, `compact`, `escape`, `enter`, `choices`, `range`, `kind`, `picker`, `opacity`, `look`, `buttonStyle`, `popupRgb`, `width`, `focus`.

---

## `NewControl(parent, options)`
*Since minor 7 · `emphasis` / `align` / `indicator` / `SetOpacity` since minor 17 · `popupRgb` since minor 18 · `look` / `opacity` since minor 20*

Mounts a standalone interactive control directly on any host frame without a settings window or Ace3.

- **Options (`options`)** (unknown keys are ignored):
  - `kind` (`string`, required): Entry kinds (`"text"`, `"number"`, `"money"`, `"check"`, `"range"`, `"color"`, `"stepper"`, `"search"`) or selection/command kinds (`"button"`, `"icon"`, `"row"`, `"toggle"`, `"disclosure"`, `"radio"`, `"segments"`, `"tabs"`, `"dropdown"`, `"multi"`).
  - `width` (`number`, default `228` for `"money"`, `32` cap for `"icon"`, `160` otherwise): Initial width passed to `Refresh`.
  - `buttonStyle` (`"steel"` | `"outline"` | `"gold"`, default inherited): Palette override for this control.
  - `popupRgb` (`{r, g, b}`, default `nil`, since minor 18): Backdrop color (`0..1`) for popups created inside this control (such as `"dropdown"`, `"multi"`, and `"choice"` menus). The nearest owner setting `popupRgb` wins; an explicit `rgb` on the popup wins over `popupRgb`. An invalid `popupRgb` returns `nil, "popupRgb"` and creates no frame.
  - Entry options (on entry kinds): Same as `NewFieldRow` (without required `title` or `reset`, including `look` on `"check"` and `opacity` on `"color"`; for separate background, text, and icon opacity use `NewAppearanceEditor`), plus `tip` (`string`), `step` (for `"stepper"`, default `1`, `>= 0.000001`), `live` (`boolean`, `"search"` default `true`), `searchDelay` (`number >= 0`, `"search"`), `itemDrop` (`{eligible(id, link, key), accept(id, link, key), cursor?, label?}`, `"search"`).
  - Selection/command options: `title` (`string`), `icon` (`string` | `number`, required for `"icon"`), `tip` (`string`), `id` (passed to `run(id)`), `run` (`function(id)`, required for `"button"`, `"icon"`, `"row"`), `get` and `set` (required for non-command kinds), `choices` (`{id, title, disabledReason?, section?, mark?, icon?, tip?}[]`, required for `"radio"`, `"segments"`, `"tabs"`, `"dropdown"`, `"multi"`), `selected` (`function()`, command kinds), `disabled` (`function()`), `scope` (`function()`), `emphasis` (`"secondary"` on `button`/`dropdown`/`multi`; `"quiet"` on `button`/`dropdown`; `"plain"` on `button`), `align` (`"left"` | `"right"` | `"center"` on `button`/`dropdown`/`multi`), `indicator` (`boolean` on `button`/`dropdown`/`multi`), `accent` (`{r, g, b}` on `"button"`), `tabStyle` (`"underline"` on `"tabs"`), `minWidth` (`number >= 24`, default `94`), `outline` (`boolean`, `"icon"` only, default `false`), `keepOpen` (`boolean`, `"multi"` only), `format` (`function(labels)` on `dropdown`/`multi`).
- **Returns & controller**:
  - Common: `frame`, `Refresh(width?)`, `Clear()`, `Focus(indexOrKey?)`, `Blur()`.
  - Entry kinds: `inputs`, `error`, `Layout(width)`, `Commit()`, `Discard()`, plus kind-specific `plus`, `minus`, `CancelSearch()`, `FlushSearch()`, `AcceptDrop()`, `InsertLink(link)`, `slider`, `track`, `amount`, `control`, `swatch`, `percent`.
  - Selection/command kinds: `buttons`, `SetOpacity(background, text, icon, edge)` (no args resets), optional `menu`, `arrow`, `rule`; `"button"` adds `SetText(text)`, `GetText()`, `Resize(width, height)`, `SetDisabled(reason)`.
- **Common reasons**: `control`, `buttonStyle`, `popupRgb`, `kind`, `look`, `binding`, `run`, `choices`, `tabStyle`, `accent`, `emphasis`, `align`, `indicator`, `minWidth`, `icon`, `outline`, `searchDelay`, `itemDrop`, `step`, `width`, `title`, `size`, `focus`, `opacity`.

---

## `NewChoiceCards(parent, entries, read, choose, multiple, options)`
*Since minor 5*

Creates multi-column explanatory choice cards for single selection, independent toggles, or direct action cards.

- **Arguments & options (`options`)** (unknown keys in `options` are ignored):
  - `parent` (required frame), `entries` (nonempty `{id, title, description}[]`), `read` (`function(id)` returning `selected, disabled`), `choose` (`function(id, nextState)`), `multiple` (`boolean`, default `false`).
  - `options` (`table`, default `nil`):
    - `action` (`boolean`, required when `options` is passed; cannot be `true` when `multiple` is truthy): Renders direct-action cards without `(*)`/`[x]` markers and fires `choose` even when already highlighted.
- **Returns & controller**: `{frame, buttons, Refresh(width)}` (`Refresh` returns total height).
- **Common reasons**: `cards`.

---

## `NewChoices(parent, width, entries, read, choose)`
*Since minor 3*

Creates a fixed-width vertical list of explanatory choice buttons (`width >= 120`).

- **Arguments**: `parent` (required frame), `width` (`number >= 120`), `entries` (nonempty `{id, title, description}[]`), `read` (`function()` returning selected ID), `choose` (`function(id)`).
- **Returns & controller**: `{buttons = {[id] = button}, height, Refresh()}`.
- **Common reasons**: `choices`.

---

## `NewSettingsRegistry()`
*Since minor 17*

Creates a bridge to `AceConfigRegistry-3.0` so `NewFormPage` can read, validate, and commit registered AceConfig options without AceConfigDialog.

- **Arguments**: None. Requires `AceConfigRegistry-3.0` with `GetOptionsTable`, `RegisterOptionsTable`, `NotifyChange`, `RegisterCallback`, `UnregisterCallback`.
- **Returns & controller**:
  - `Register(app, source)`: Registers or reattaches to an AceConfig table/function for `app`.
  - `Subscribe(app, callback)`: Subscribes to `ConfigTableChange`; returns `stop()`.
  - `Notify(app)`: Triggers `AceConfigRegistry:NotifyChange(app)`.
  - `Resolve(app, path)`: Resolves a dense string key path (disallowing `"profiles"`), returning a binding `{info, option, Read(key, ...), Current(), Commit(key, ...), CommitIf(guard, key, ...)}`.
  - `Release()`: Unregisters callbacks and releases claimed apps.
- **Common reasons**: `AceConfigRegistry-3.0`, `released`, `app`, `unregistered`, `conflict`, `options`, `callback`, `path`, `profiles`, `busy`, `stale`, `ambiguous`, `missing`, `unsupported`, `confirm`, `handler`, `get`, `set`, `func`, `member`, `hidden`, `disabled`, `choice`, `value`, `validate`, `rejected`.

---

## `NewProfilesPage(host)`
*Since minor 16*

Creates the standard six-row Profiles page descriptor (switch shortcut, reset, create, switch existing, copy from, delete unused) for `NewSettingsWindow`.

- **Options (`host`)** (unknown keys are ignored):
  - `read` (`function()`, required): Pure read returning `{owner, active, character, names, default?, deletable?}` (raw profile keys; `deletable` is `{[key] = true}`) or `nil, localizedReason` when locked.
  - `apply` (`function(op, key, from)`, required): Runs `"switch"`, `"reset"`, `"create"`, `"copy"`, or `"delete"` and returns `true` or `false, localizedReason`.
- **Returns**: Page descriptor `{id = "profiles", title, help, render}` for `NewSettingsWindow`.
- **Common reasons**: `profiles`.

---

## `ProfileOptions(db, noDefaultProfiles)`
*Since minor 5 (compatibility helper)*

Returns `AceDBOptions-3.0:GetOptionsTable(db, noDefaultProfiles)` for legacy AceDB callers; new and migrated addons should use `NewProfilesPage`.

- **Arguments**: `db` (AceDB object with `GetProfiles`), `noDefaultProfiles` (`boolean`, optional).
- **Returns**: AceConfig options table or `nil, "AceDBOptions-3.0"`.
- **Common reasons**: `AceDBOptions-3.0`.

---

## `ProfileDisplayName(key, character, names)`
*Since minor 17*

Formats a stored profile key for display without changing the key, escaping `|` to `||` and optionally prettifying the current character's personal key.

- **Arguments**:
  - `key` (`string`, required): Stored profile key.
  - `character` (`string`, default `nil`): Current character's personal key; only keys equal to `character` are eligible for prettification.
  - `names` (`table`, default `nil`): Lookup table `{[name] = true}` of existing profile names; skips prettification if the prettier label collides with an entry in `names`.
- **Returns**: Display string or `nil, reason`.
- **Common reasons**: `name`, `profiles`.

---

## `MoneyParts(amount)`
*Since minor 6*

Splits an exact nonnegative integer copper amount (`0..9007199254740991`) into `gold, silver, copper`.

- **Arguments**: `amount` (`number`, integer in `[0, 9007199254740991]`).
- **Returns**: `gold, silver, copper` or `nil, "amount"`.
- **Common reasons**: `amount`.

---

## `MoneyCopper(gold, silver, copper)`
*Since minor 6*

Combines exact whole-number denominations into an integer copper total without carry or clamping.

- **Arguments**: `gold` (integer `>= 0`), `silver` (integer `0..99`), `copper` (integer `0..99`); total must fit in `9007199254740991`.
- **Returns**: Exact copper integer or `nil, reason`.
- **Common reasons**: `gold`, `silver`, `copper`.

---

## `NewTabbedPage(options)`
*Since minor 17*

Builds a settings page descriptor with an underline tab strip where only the active tab retains its form, subscriptions, and guards.

- **Options (`options`)** (unknown keys are ignored; if `get()` returns an unknown tab ID at render time, `render` throws `"unknown tab"`):
  - `id` (`string`, required): Unique page ID (cannot be `"profiles"` in any case).
  - `title` (`string`, required): Page title.
  - `tabs` (`table[]`, required): Nonempty array of `{id, title, render(body, width, childView, availableHeight), path?}`. No tab `id` or `path` entry may be `"profiles"` in any case.
  - `group` (`string`, default `nil`): Optional navigation group heading.
  - `help` (`string`, default `nil`): Optional subtitle text below the page heading.
  - `scope` (`function()`, default `nil`): Passed to the tab strip control.
  - `get` (`function()`, default `nil`) & `set` (`function(id)`, default `nil`): Optional controlled tab state; must be supplied together or omitted together.
- **Returning to the first tab**: Without `get`/`set`, leaving the page or closing the window resets to `tabs[1].id` automatically. With `get`/`set`, `NewTabbedPage` uses `get() or tabs[1].id` on every render, so return `nil` (or `tabs[1].id`) from `get()` and call `window.Refresh()` to go back to the first tab.
- **Returns**: Page descriptor `{id, title, group, help, render}` for `NewSettingsWindow`. Sets `window.tabs` and forwards active `window.form`.
- **Common reasons**: `tabs`, `path`, `tab`.

---

## `NewCommandList(parent, entries)`
*Since minor 17*

Displays slash-command syntax alongside help text, highlighting `<placeholder>` tokens and stacking help below each command under `420` units.

- **Arguments**: `parent` (required frame), `entries` (`{[1] = commandText, [2] = helpText}[]`, required; each element must be a pair of nonempty strings).
- **Returns & controller**: `{frame, Refresh(width)}` (`Refresh` requires `width >= 40` and returns total height or `nil, "width"`).
- **Common reasons**: `commands`, `command`, `width`.

---

## `NewSectionHeading(parent)`
*Since minor 17*

Creates a reusable section heading with an optional trailing horizontal rule.

- **Arguments**: `parent` (required frame).
- **Returns & controller**: `{frame, title, rule, Render(width, text, showRule?)}` (`Render` requires `width >= 24` and nonempty `text`, defaults `showRule` to `true`, returns height or `nil, "heading"`).
- **Common reasons**: `parent`, `heading`.

---

## `NewInlineActions(parent, options)`
*Since minor 17*

Creates a compact `56x28` Save and Cancel icon-button pair to sit beside an inline editor.

- **Options (`options`)** (unknown keys are ignored):
  - `saveTitle` (`string`, required): Localized hover tooltip for the Save button.
  - `cancelTitle` (`string`, required): Localized hover tooltip for the Cancel button.
  - `save` (`function()`, required): Called when Save is clicked.
  - `cancel` (`function()`, required): Called when Cancel is clicked.
- **Returns & controller**: `{frame, save, cancel}`.
- **Common reasons**: `actions`.
