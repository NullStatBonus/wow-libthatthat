# Windows standard

Every addon that uses LibThatThat follows these rules on Classic Era and WoW Forever.

## Title bar controls

Every window puts its title bar controls in the same places.

- Order from the right edge: close, settings, lock, more.
- Each button is `24` by `24`.
- Each button sits `4` units from the top, `4` from the right edge, and `4` apart.
- A control that is not there leaves no gap.
- Only the controls that the addon asks for show.

Use `controls` on `NewWindow` and `NewCompanionWindow`. The window always adds its own close button, so do not pass `close` in `controls`.

Use `NewTitleControls` on a frame that your addon owns, such as a tracker. Call `Refresh()` after the lock changes elsewhere.

Pass `closeStyle = "glyph"` on any window or close button that takes `closeStyle`. It draws the shared close glyph instead of `"slate"`. On `NewSettingsWindow`, `closeStyle = "glyph"` puts the close button `4` units from the top and right edge. The older styles stay at `11`.

When a window uses `controls` or `closeStyle = "glyph"`, LTT also draws glyphs on its own buttons inside. This replaces `×`, `<`, `>`, `+`, and `−` on page buttons, clear search, and steppers.

## Window types

### Main window

- Place the title `14` units from the left edge.
- Put search in the first row when the window has search.
- Put the main button in gold at the bottom right.
- Put other footer buttons to the left of the main button.

### Side window

- Put page buttons at the bottom right as `chevron-left` and `chevron-right`.
- Use `controls` on `NewCompanionWindow` to place settings, lock, and more beside close.
- A side window decides for itself about glyphs. It does not take them from the window next to it.

### Report and copy window

- Show only the close button in the title bar.
- Do not add a gear button.

### Question

- Show no title bar, no close button, and no gear button.
- Put **Cancel** on the left and the action button on the right.
- Press Escape to mean **Cancel**.

### Menu

- Use `chevron-right` to mark a row that opens another list.

### Tracker

- Use `NewTitleControls` with `quiet = true` so the buttons have no box.
- Keep the same button places from the right edge.
- Place the lock button to the left of the gear button.

## Glyphs

LTT draws all glyphs with lines. There are no picture files.

Glyph names are permanent:

| Name | Meaning |
| --- | --- |
| `settings` | Open settings (gear). |
| `close` | Close a window or clear a field. |
| `more` | Open a menu of more actions (ellipsis). |
| `search` | Search or filter. |
| `lock` | Position is locked. |
| `unlock` | Position is unlocked. |
| `plus` | Add or increase. |
| `minus` | Remove or decrease. |
| `folder` | Closed group. |
| `folder-open` | Open group. |
| `chevron-left` | Back or previous. |
| `chevron-right` | Next, closed section, or a row that opens another list. |
| `chevron-up` | Up or collapse. |
| `chevron-down` | Open section or drop-down. |
| `help` | Show help. |
| `warning` | Warning sign (since minor 22). |

Use `lib.NewGlyph(parent, name, size)` to draw a glyph (`16` by default, `8` to `128`). It follows the theme role `glyph.any.line`. Call `SetColor({r, g, b})` for an own color, or `SetColor(nil)` to follow the theme again.

Use `lib.NewGlyphButton(parent, options)` for a `24` by `24` button with a `16`-unit glyph. Pass `title` for the tooltip and `run(button)` for clicks. Set `quiet = true` on trackers to hide the button box.

### Main window with controls

```lua
local view = assert(lib.NewWindow({
    title = "My Addon",
    render = RenderBody,
    controls = {
        settings = OpenSettings,
        more = function(button) OpenMenu(button) end,
    },
    actions = {
        { title = "Export", run = ExportData },
        { title = "Save", run = SaveData, primary = true },
    },
}))
```

### Tracker with title controls

```lua
local controls = assert(lib.NewTitleControls(trackerFrame, {
    close = function() trackerFrame:Hide() end,
    settings = OpenSettings,
    lock = {
        get = function() return db.profile.locked end,
        set = function(locked) db.profile.locked = locked end,
    },
    more = function(button) OpenTrackerMenu(button) end,
    quiet = true,
}))
```

## Notices

Every shared notice follows the same layout and rules:

- Size is `280` by `56`, with `8` units between notices.
- Icon is `32` by `32`, placed `12` units from the left edge.
- Show one title line and at most two detail lines.
- Show the level bar on the left edge.
- Show the most important notice first.
- Show up to `3` notices at once at the start.
- Play at most one sound for each change.
- Register with the same icon as the settings window. Send `image` only for a picture of the item or place. Without `image`, LTT shows the icon of the `origin` addon when it is registered, else the icon of the source.

## How the check works

- `tests/acceptance/standard/Windows.lua` holds the rules.
- `tests/acceptance/standard/tests/test_windows.lua` plants faults to prove each rule.
- `make acceptance` runs the check on all addons on Classic Era and WoW Forever.
- The check catches own gear pictures, typed `×`, `<`, and `>`, wrong button places, and wrong button sizes.

See also [Settings standard](SETTINGS-STANDARD.md) and [Commands, reports and questions standard](COMMANDS-STANDARD.md).
