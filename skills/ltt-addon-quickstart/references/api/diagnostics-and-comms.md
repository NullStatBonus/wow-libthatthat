# API Reference: Diagnostics, Copy & Logging

All constructors use dot calls and return `controller` or `nil, reason`. See [errors.md](../errors.md) for every reason string.

---

## `NewCopyWindow(gui, options)`
*Since minor 2 · shared style since minor 13 · action states since minor 14 · `native = true` since minor 17 · `rgb` since minor 18 · `style` since minor 20 · `closed` reason since minor 22*

Creates a reusable read-only copy/export window with Select All and Escape dismissal.

- **Arguments & options (`options`)** (unknown keys are ignored):
  - `gui` (`nil` when `options.native == true`, or `AceGUI-3.0` table with `Create` and `Release` in legacy mode).
  - `options` (`table`, default `nil`):
    - `native` (`boolean`, default `false`): When `true`, uses LTT's native `NewWindow` + `NewMultiline` without AceGUI (`gui` must be `nil`).
    - `buttonStyle` (`"steel"` | `"outline"` | `"gold"`, default `"steel"`): Button palette.
    - `closeStyle` (`"slate"` | `"blizzard"` | `"glyph"`, default `"slate"`, `"glyph"` since minor 21): Close button style.
    - `selectTitle` (`string`, default `nil`, native mode only): Adds a footer Select All button with this localized caption.
    - `compactActions` (`boolean`, default `nil` / `NewWindow` default `true`, native mode only): Forwarded to `NewWindow`.
    - `closed` (`function(why)`, default `nil`, native mode only): Called after the window closes and clears text. Since minor 22, `why` is as in `NewWindow`. Enter in a quick copy counts as `"button"`.
    - `rgb` (`{r, g, b}`, default `{0.055, 0.059, 0.067}`, native mode only, since minor 18): Backdrop color (`0..1`) for the native copy window and its multiline box. Default look is unchanged when absent. Passing `rgb` without `native = true` returns `nil, "rgb"` because the Ace window has no color option.
    - `style` (`table` | `string`, default `nil`, native mode only, since minor 20): Style table of color groups, role names, `fonts`, and `media`, or a built-in theme id (such as `"frostguard"`), for the native copy window. AceGUI (non-native) `NewCopyWindow` ignores `style`; only `native = true` takes it. Explicit host options win over a style. An invalid `style` returns `nil, "style"` and creates no frame.
- **Returns & controller**:
  - Both modes: `Show(kind, title, text, hint)` (`kind` is `"quick"` for single-line/no `\r`/`\n`, `"diagnostics"`, or `"export"`), `Close()`.
  - Native mode also exposes `IsOpen()` and `SelectAll()`.
- **Common reasons**: `options`, `closeStyle`, `buttonStyle`, `rgb`, `style`, `selectTitle`, `compactActions`, `AceGUI`, `busy`, `kind`, `content`, `closed`.

---

## `NewMultiline(parent, options)`
*Since minor 15 · `SetOpacity` since minor 17 · `rgb` since minor 18*

Creates an inline multi-line text control for either read-only selectable live history (`mode = "history"`) or validated paste/import input (`mode = "paste"`).

- **Options (`options`)** (unknown keys are ignored):
  - `mode` (`"history"` | `"paste"`, required): Operating mode.
  - `get` (`function()`, required for `"history"`): Returns string without NUL bytes.
  - `maxBytes` (`number`, integer `>= 1`, required for `"paste"`): Maximum accepted byte length.
  - `validate` (`function(draft)`, required for `"paste"`): Returns `valid (boolean), previewText (nonempty string)`.
  - `commit` (`function(draft)`, required for `"paste"`): Commits a valid draft; returning `false` rejects with `"commit"`.
  - `submitTitle` (`string`, required for `"paste"`): Submit button caption.
  - `cancelTitle` (`string`, required for `"paste"`): Cancel button caption.
  - `limitReason` (`string`, required for `"paste"`): Preview message when `#draft > maxBytes`.
  - `invalidReason` (`string`, required for `"paste"`): Fallback preview message when validation or commit fails.
  - `height` (`number`, `>= 48`, default `nil` for `"history"`, `112` for `"paste"`): Fixed viewport height with scrollbar; omit in `"history"` to expand to full text height.
  - `textAlpha` (`function()`, default `nil`): Returns text opacity in `0..1` (used unless overridden by `SetOpacity`).
  - `disabled` (`function()`, default `nil`): Disables editing/focus when truthy.
  - `nextField` (`function(step)`, default `nil`): Called on Tab (`1`) or Shift+Tab (`-1`).
  - `escape` (`function()`, default `nil`): Called on Escape (after `Cancel()` in paste mode).
  - `cancel` (`function()`, default `nil`): Called after `Cancel()` clears the draft in paste mode.
  - `rgb` (`{r, g, b}`, default `{0.055, 0.059, 0.067}`, since minor 18): Panel backdrop color (`0..1`) in both `"history"` and `"paste"` modes. Default look is unchanged when absent. An invalid `rgb` returns `nil, "rgb"` and creates no frame.
- **Returns & controller**:
  - Common: `{frame, edit, scroll?, Refresh(width, disabledReason?, availableHeight?), Focus(), SelectAll()}` (`Refresh` requires `width >= 120` and returns total height).
  - History mode adds `SetOpacity(background, text, icon, edge)`.
  - Paste mode adds `preview`, `previewScroll`, `cancel`, `submit`, `Draft()`, `SetDraft(value)`, `Cancel()`, `Submit()`.
- **Common reasons**: `multiline`, `history`, `paste`, `rgb`, `height`, `width`, `alpha`, `text`, `focus`, `busy`, `invalid`, `commit`, plus bad callback key names (`nextField`, `escape`, `cancel`, `disabled`, `textAlpha`).

---

## `NewLogger(host)`
*Since minor 12*

Creates a structured local logger (`HH:MM:SS [Addon] [LEVEL] [Area] message`) with retention trimming, optional host debug binding, and `/log` / `/debug` command handling.

- **Options (`host`)** (unknown keys are ignored):
  - `addon` (`string`, required): Addon label (no control chars, `[`, `]`, or `|`).
  - `entries` (`table` | `function()`, required): Mutable array (or getter returning it) storing string lines or `{t, msg}` records.
  - `level` (`"TRACE"` | `"DEBUG"` | `"INFO"` | `"WARN"` | `"ERROR"` | `"FATAL"` | `"OFF"`, case-insensitive, default `"DEBUG"` if `debug` is given else `"INFO"`): Initial minimum level.
  - `limit` (`number` | `function()`, default `300`, integer `>= 1`): Maximum retained entries. Passing a function disables `SetLimit`.
  - `debug` (`boolean` | `function()`, default `nil`): Debug switch (function binds `GetLevel`/`SetDebug` to host state; required as function when `setDebug` is set).
  - `setDebug` (`function(on)`, default `nil`): Persists debug toggle for `SetDebug` and `HandleCommand("debug on/off")`.
  - `recording` (`boolean` | `function()`, default `true`): When `false`, writes skip appending and return `false, "disabled"` (after `onError` for `ERROR`/`FATAL`).
  - `clock` (`function()`, default `nil`): Returns nonnegative finite timestamp; when set, entries are stored as `{t = timestamp, msg = line}`.
  - `timestamp` (`function()`, default `date("%H:%M:%S")`): Returns `"HH:MM:SS"` (`00:00:00`–`23:59:59`).
  - `onError` (`function(area, text, level)`, default `nil`): Called on `ERROR` and `FATAL` logs.
  - `onChange` (`function(action)`, default `nil`): Called after `"append"`, `"trim"`, or `"clear"`.
- **Returns & controller**:
  - Writers: `Log(level, area, text, ...)`, `Trace`, `Debug`, `Info`, `Warn`, `Error`, `Fatal`, `Add(text, ...)` (alias for `Debug("Log", ...)`), `Record` (`Info`), `Failure` (`Error`).
  - Queries & controls: `Entries()`, `Count()`, `Lines(n?)`, `GetLevel()`, `SetLevel(value)`, `IsEnabled(value?)`, `GetLimit()`, `SetLimit(n)`, `Trim()`, `Clear()`, `SetDebug(on)`, `HandleCommand(input, actions)` (`actions`: `{show(log), confirmClear(confirm, cancel)}`; handles `"log"`, `"log clear"`, `"debug on"`, `"debug off"`).
- **Common reasons**: `addon`, `entries`, `limit`, `clock`, `timestamp`, `onChange`, `onError`, `setDebug`, `recording`, `debug`, `level`, `entry`, `busy`, `stale`, `area`, `message`, `usage`, `actions`, `show`, `confirmClear`, `rejected`, `callback`.

---

## `FormatChatLine(title, ...)`
*Since minor 12*

Formats a bracketed local chat line (`[Addon] message`), escaping literal `|` in text while permitting explicit `{link = ...}` game links.

- **Arguments**:
  - `title`: Nonempty string without control chars or `[`/`]`, or `{title = string, color = "rrggbb" | false}` (default color `"8ee6c2"`; passing `style` returns `nil, "style"`).
  - `...`: One or more strings (no control chars; `|` escaped to `||`) or `{link = "|Htype:data|h[label]|h"}` (optional `|cAARRGGBB...|r` wrapper). Must contain at least one visible non-whitespace character or link.
- **Returns**: Formatted string or `nil, reason`.
- **Common reasons**: `style`, `color`, `title`, `text`, `link`, `empty`.

---

## `PlainText(text)`
*Since minor 22*

Doubles every `|`, so the game shows text from outside the addon as it is and reads no codes in it. Use it once, for names, chat, messages from other addons and input, before the text goes into a label, a tooltip or a notice.

- **Arguments**: `text` (required `string`).
- **Returns**: The safe string, or `nil, reason`: `"protected"` for a value that the game hides, `"text"` for a value that is not a string.
- **Keep your own codes**: Use it only on the outside part: `"|cffffd100" .. lib.PlainText(name) .. "|r"`. Colors and item links in the addon's own text still work. An item link from the game must not go through it. `FormatChatLine` already doubles `|`, so give it the raw text.
- **Common reasons**: `protected`, `text`.

---

## `NewAbout(parent, width, pins, strings)`
*Since minor 3 · feature floor diagnostics since minor 9 · single-column summary since minor 17*

Renders an About and library version comparison panel (`width >= 180`) using `LibraryVersions(pins)`.

- **Arguments & `strings`** (unknown keys in `strings` are ignored):
  - `parent` (required frame), `width` (`number >= 180`), `pins` (valid `LibraryVersions` array).
  - `strings` (`table`, required):
    - Always required: `libraries`, `embedded`, `active`, `missing`, `older`, `newer`, `matching`.
    - Optional copy button (must pass both or neither): `copyTitle` (`string`), `onCopy` (`function()`).
    - Expandable mode (`heading == nil`): Optional `available` (default `"Available"`), `unavailable` (default `"Unavailable"`). Shows first pin on top and toggles remaining pins, revisions, and features.
    - Summary mode (`heading ~= nil`): Renders a single-column About summary with all library rows visible; also requires `heading`, `purpose`, `gettingStarted`, `guide`, `libraryHelp`, `library`, `status`.
- **Returns & controller**:
  - Expandable mode: `{title, detail, toggle, copyControl?, height, Refresh(width?)}`.
  - Summary mode: `{form, cells, copyControl?, height, Refresh(width?)}`.
- **Common reasons**: `about`, `copy`, `width`, plus missing `strings` key names (`libraries`, `embedded`, `active`, `missing`, `older`, `newer`, `matching`, `heading`, `purpose`, `gettingStarted`, `guide`, `libraryHelp`, `library`, `status`) and `LibraryVersions` reasons.

---

## `LibraryVersions(pins)`
*Since minor 3 · `features` since minor 9*

Compares embedded library pins against live LibStub (and `Foundry_1_0` API levels) and reports status and feature availability.

- **Arguments**: `pins` (`table[]`, required, nonempty): Each pin has `major` (unique nonempty string without whitespace), `minor` (integer `>= 0`), optional `revision` (40 hex chars), optional `sha256` (64 hex chars), optional `features` (`{id (unique [%w_-]+), method, minimum? (>= 0), title?}[]`).
- **Returns**: Dense array of `{major, embedded, active?, status ("matching" | "newer" | "older" | "missing"), revision?, sha256?, features = {{id, title, available}}}` or `nil, reason`.
- **Common reasons**: `pins`, `pin`, `features`, `feature`.

---

## `VersionReport(pins)`
*Since minor 3 · `embeddedRevision` & `embeddedSHA256` since minor 22*

Builds a newline-separated plain-text diagnostic report from `LibraryVersions(pins)` suitable for `NewCopyWindow` exports.

- **Arguments**: `pins` (same format as `LibraryVersions`).
- **Fields**: `embeddedRevision` and `embeddedSHA256` (since minor 22) describe the copy inside the addon, not the active one. `source` and `sha256` are the older names of the same two values. `activeSource` is always `unknown`.
- **Returns**: Plain-text string or `nil, reason`.
- **Common reasons**: `pins`, `pin`, `features`, `feature`.
