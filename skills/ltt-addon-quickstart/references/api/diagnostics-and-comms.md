# API Reference: Diagnostics, Copy & Logging

All constructors use **dot calls** and return `controller` or `nil, reason`.

---

## `NewCopyWindow(gui, options)`
*Since minor 2 · shared style since minor 13 · action states since minor 14 · `native = true` since minor 17*

Read-only text export window with Select All and Escape dismissal.

- **Native mode (recommended, minor 17)**: Pass `nil` for `gui` and `{native = true, selectTitle = L.SelectAll, closed = onClosed}`—requires **zero AceGUI**.
- **Legacy AceGUI mode**: Pass your loaded `AceGUI-3.0` table as `gui` and optional `{buttonStyle = ...}`.
- **Methods**: `Show(kind, title, text, hint)` (`kind = "quick"` for compact, `"diagnostics"` or `"export"` for larger), `Close()`, `IsOpen()`.

---

## `NewMultiline(parent, options)`
*Since minor 15 · `SetOpacity` since minor 17*

Inline multi-line text control for live history viewing (`mode = "history"`, read-only selectable log) or editable paste/import previews (`mode = "paste"`, validate before commit).

- **Options**: `mode = "history" | "paste"`, `get()`, optional `set()`, `validate()`, `textAlpha`.
- **Methods**: `Refresh(width)`, `SetOpacity(fill, text, icon, edge)`.

---

## `NewLogger(host)`
*Since minor 12*

Structured per-addon local logger (`HH:MM:SS [Addon] [LEVEL] [Area] message`) with retention cap, debug gate, and built-in slash command handler.

- **Host options**: `addon`, `entries` (dense array or getter), optional `debug()`, `setDebug(on)`, `recording()`, `limit` (default `300`), `clock` (`GetTime` or `time`), `timestamp()`, `level`, `onError(area, msg, level)`, `onChange(action)`.
- **Writer methods**: `Trace`, `Debug`, `Info`, `Warn`, `Error`, `Fatal`, `Log(level, area, text, ...)`, `Add(text, ...)`, `Record(area, text, ...)`, `Failure(area, text, ...)`.
- **Query & control methods**: `IsEnabled(level)`, `GetLevel()`, `SetLevel(level)`, `SetDebug(bool)`, `Entries()`, `Count()`, `Lines(n)`, `GetLimit()`, `SetLimit(n)`, `Trim()`, `Clear()`, `HandleCommand(input, {show, confirmClear})` (handles `log`, `log clear`, `debug on`, `debug off`).

---

## `FormatChatLine(title, ...)`
*Since minor 12*

Formats consistent bracketed local chat replies (`[Addon] message`) while keeping literal text safe and allowing explicit trusted game links.

---

## `NewAbout(parent, width, pins, strings)`
*Since minor 3 · feature floor diagnostics since minor 9*

The About panel (`width ≥ 180`) compares embedded and active versions for the libraries in `pins`. Call `Refresh()` after all addons load.

With [the Settings update](https://github.com/NullStatBonus/wow-libthatthat/pull/97), add `heading`, `purpose`, `gettingStarted`, `guide`, `libraryHelp`, `library` and `status` to `strings` for a single-column summary with all versions visible. Omit `heading` to keep the expandable view.

---

## `LibraryVersions(pins)`
*Since minor 3*

Returns fresh diagnostic rows for each pin with `major`, `embedded`, `active`, `status` (`"matching"`, `"newer"`, `"older"`, `"missing"`), `revision`, `sha256` and `features`.

---

## `VersionReport(pins)`
*Since minor 3*

Generates a multi-line plain-text diagnostic block (embedded SHA-256, known source revision, active LibStub minor, and comparison status) ready to append to redacted support exports in `NewCopyWindow`.
