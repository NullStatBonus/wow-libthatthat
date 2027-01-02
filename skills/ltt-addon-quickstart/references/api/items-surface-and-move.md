# API Reference: Items, Surface, Color & Movement

All constructors use dot calls and return `controller` or `nil, reason`. See [errors.md](../errors.md) for every reason string.

---

## `NewIconOverlay(target, options)`
*Since minor 10 · configurable tint layer/sublevel/blend since minor 11 · `redraw` and `drawn` since minor 22*

Attaches pooled tint, border, corner, and badge regions over an item button or icon texture without mutating Blizzard textures.

- **Arguments & options (`options`)** (unknown keys are ignored):
  - `target` (`frame` | `region`, required): Object with `GetParent`.
  - `options` (`table`, default `{}`):
    - `tintLayer` (`"BACKGROUND"` | `"BORDER"` | `"ARTWORK"` | `"OVERLAY"`, default `"OVERLAY"`): Draw layer for the tint texture.
    - `tintSublevel` (`number`, integer `-8..7`, default `1`): Sublevel for the tint texture.
    - `parent` (`frame`, default `target` if it has `CreateTexture`, else `target:GetParent()`): Drawing parent owning the region pool (must expose `CreateTexture`, `CreateFontString`, `HookScript`).
    - `redraw` (`function(target)`, default `nil`, since minor 22): Returns the decoration for the item that the button holds now, or `nil` for no mark. LTT hides every mark when `parent` hides. With `redraw` it asks for the current mark when `parent` shows again, and after combat when combat refused an update. Without it, call `Update` after each show.
- **Decoration table (`Update(decoration)`)**: `{color = {r, g, b} (required), opacity (0..1, required), tint? (boolean, default true), border? (boolean, default false), corner? (boolean, default false), badge? (nonempty string), blend? ("BLEND" | "ADD" | "MOD", default "BLEND"), description? (string, defaults to badge)}`.
- **Returns & controller**: `{description?, drawn, Update(decoration), Clear(), Release()}`. Defer calls on protected buttons until `PLAYER_REGEN_ENABLED`.
  - `drawn` (`boolean`, since minor 22): Whether the last call left a mark on the target. `Update` also returns `true` when it draws nothing, because the opacity is `0`, no part is on, the target is hidden or its picture is not loaded yet. Call `Update` again when the picture is there.
  - `Update` returns `nil, "combat"` for a protected button in combat. Since minor 22 the mark stays when the refused decoration is the same as the one that shows. Any other mark is hidden, because the button can hold another item.
- **Common reasons**: `target`, `options`, `layer`, `combat`, `released`, `decoration`.

---

## `NewItemCue(parent, options)`
*Since minor 6 · `itemDrop` since minor 15 · `overlay` since minor 17*

Creates an item row with icon, optional `NewIconOverlay`, badge, Shift-aware hover tooltip, left-click selection, right-click action menu, and optional item drop handling.

- **Options (`options`)** (unknown keys are ignored):
  - `select` (`function(itemID)`, default `nil`): Left-click handler.
  - `run` (`function(itemID, actionID)`, default `nil`): Right-click `NewActionMenu` handler.
  - `itemDrop` (`table`, default `nil`): `{eligible(itemID, link, rowID), accept(itemID, link, rowID), cursor?(), label?}`.
- **Item table (`Bind(data, width)`)**: `{id, title, badge, icon?, accent? ({r, g, b}, default gold), lines? = {{label, value, shift?}}, hint?, actions? = {{id, title, ...}}, disabledReason?, overlay? (NewIconOverlay decoration; requires icon)}`. Returns row height.
- **Returns & controller**: `{frame, badge, menu, Bind(data, width), AcceptDrop()?}`.
- **Common reasons**: `cue`, `itemDrop`, `item`, `decoration`, `target`, `layer`, `combat`.

---

## `NewTooltipSections()`
*Since minor 10*

Creates an isolated priority-ordered tooltip section registry for custom preview frames; `lib.ItemTooltips` is the shared singleton instance used for native game tooltips.

- **Arguments**: None.
- **Returns & controller**:
  - `Register(owner, id, priority, provide)`: Registers `provide(itemID, shift, reply)` (lowest finite `priority` renders first, tie-broken by `owner`, then `id`). `provide` returns `{heading?, icon?, separator?, rows? = {{label, value, shift?}}, status?}` or calls `reply(section)` once asynchronously. Returns `remove()`.
  - `Render(tip, item, shift, redraw?)`: Renders registered sections onto `tip` (`AddLine` / `AddDoubleLine`). Returns `true` if any section was written.
  - `Clear(tip)`: Clears active render state for `tip`.
  - `Attach(tip)`: Hooks `TooltipDataProcessor` (or `OnTooltipSetItem` fallback) plus `OnHide`/`OnTooltipCleared`. Returns `detach()`.
- **Common reasons**: `provider`, `tooltip`, `unsupported`.

---

## `ItemTooltips.AttachWithShift(tip, redraw)`
*Since minor 11*

Attaches the shared `lib.ItemTooltips` manager to `tip` and refreshes it in place when Shift is pressed or released while the cursor is stationary.

- **Arguments**:
  - `tip` (`frame`, required): Tooltip frame exposing `IsShown` and `HookScript`.
  - `redraw` (`function(tip, itemID, shift)`, default `nil`): Optional fallback redraw callback when `tip:RefreshData()` and `tip:UpdateTooltip()` are unavailable (returning `false` lets another registered callback try).
- **Returns**: `detach()` function or `nil, reason`.
- **Common reasons**: `redraw`, `tooltip`, `unsupported`.

---

## `ApplySurface(targets, background, text, icon, edge)`
*Since minor 1 · independent `edge` since minor 17*

Applies normalized opacities (`0..1`) to dedicated surface roles (`fill`, `edge`, `accent`, `text`, `icon`), hiding decoration roles (`fill`, `edge`, `accent`) at `0` while keeping text and icons visible.

- **Arguments**:
  - `targets` (`table`, required; unknown keys ignored): Any subset of `fill`, `edge`, `accent`, `text`, `icon`. Each value is a frame/region (`SetAlpha`, plus `Hide`/`Show` for decoration roles) or `function(alpha, visibleDecoration)` (returning `false` fails with that role name).
  - `background`, `text`, `icon` (`number`, required, `0..1`), `edge` (`number`, optional `0..1`; defaults to `background` when omitted).
- **Returns**: `true` or `nil, reason` (`"surface"`, a failing role name `"fill"`/`"edge"`/`"accent"`/`"text"`/`"icon"`, or Lua error string if a target throws).
- **Common reasons**: `surface`.

---

## `NewMove(host)`
*Since minor 1*

Creates an explicit move-mode state machine (`Begin` → `Done` / `Cancel`) that verifies owner token and lock state immediately before committing a position.

- **Options (`host`)** (all 8 callbacks are required functions; unknown keys are ignored):
  - `owner` (`function()`): Returns the current non-nil/non-false owner token (e.g., profile or frame owner).
  - `locked` (`function()`): Must return `false` to allow starting or committing a move.
  - `preview` (`function(session)`): Enters move preview mode (return `false` to reject).
  - `stop` (`function()`): Ends drag/preview state before commit or cancel.
  - `candidate` (`function()`): Returns the candidate position to save (falsy rejects commit).
  - `commit` (`function(point, ownerToken)`): Persists the position (return `false` to reject).
  - `apply` (`function()`): Applies the saved or restored position to the frame.
  - `finish` (`function(committed)`): Final cleanup notification with boolean commit result.
- **Returns & controller**: `{Begin(), Done(session), Cancel(session)}`. `Begin()` returns a session token or `nil, reason`; `Done`/`Cancel` return `true` or `nil, reason`.
- **Common reasons**: `owner`, `locked`, `busy`, `inactive`, `rejected`, `callback`, plus missing required callback key names (`preview`, `stop`, `candidate`, `commit`, `apply`, `finish`).

---

## `CapturePosition(frame, parent, point)`
*Since minor 15*

Captures `frame`'s current offset relative to `parent` in `parent`'s coordinate units so saved positions survive scale changes.

- **Arguments**: `frame` (required), `parent` (required, different from `frame`), `point` (`"TOPLEFT"` | `"TOP"` | `"TOPRIGHT"` | `"LEFT"` | `"CENTER"` | `"RIGHT"` | `"BOTTOMLEFT"` | `"BOTTOM"` | `"BOTTOMRIGHT"`, default `"CENTER"`).
- **Returns**: `{point, x, y}` in `parent` units, or `nil, reason`.
- **Common reasons**: `bounds`, `position`.

---

## `FitPosition(frame, parent, saved)`
*Since minor 15*

Clamps a saved position table to `parent`'s bounds (keeping the top-left reachable even if `frame` exceeds `parent`) and converts offsets to `frame`'s `SetPoint` units.

- **Arguments**: `frame` (required), `parent` (required, different from `frame`), `saved` (`{point, x, y}` table with finite `x`, `y` and valid anchor `point`).
- **Returns**: `{point, x, y}` in `frame` units, or `nil, reason`.
- **Common reasons**: `position`, `bounds`.

---

## `WindowSize(frame)`
*Since minor 22*

Returns the size that the player chose for a window. At a large size LTT makes the frame smaller so that it fits the screen, and `frame:GetSize()` returns that smaller size. Save the result of this call instead.

- **Arguments**: `frame` (required; `window.frame`, a frame that `FitWindow` handles, or any other frame, which returns its own size).
- **Returns**: `width, height` in frame units, or `nil, reason`. After the player pulls the corner, this is the new size.
- **Common reasons**: `frame`.

---

## `FitWindow(frame, options)`
*Since minor 22*

Keeps a window on the screen at its scale and restores a saved size. Use it for a window of LTT or for a frame of the addon.

- **Arguments & options (`options`)** (unknown keys are ignored):
  - `frame` (required): Its parent must be `UIParent`.
  - `width`, `height` (`number`, optional): The size that the player chose, from `WindowSize`. Without them the frame keeps the size it has.
  - `scale` (`number`, `0.25..2.5`, optional): Scale for a frame that has none in its style. The size from `themes.Style()` wins. LTT keeps the last value.
- **Behavior**: When the window does not fit, LTT makes the frame smaller, never below its resize bounds, and then lowers the scale, also below `100%`. The center stays in its place where possible. A new scale without `width` or `height` waits until the left mouse button is up, because the window can hold the slider. In combat, a protected frame changes after combat. Call it again after the screen size changes.
- **Returns**: `true` or `nil, reason`.
- **Common reasons**: `frame`, `options`, `scale`, `width`, `height`, `parent`, `combat`.

---

## `NewAppearanceEditor(parent, options)`
*Since minor 6 · per-field configuration since minor 8 · native `pick = true` since minor 10 · `previewTitle` since minor 17*

Builds a standard appearance editor with optional live preview stage, color/opacity/scale/lock fields, `NewMove` controls, and Reset position button.

- **Options (`options`)** (unknown keys are ignored):
  - `get` (`function(key)`, required) & `set` (`function(key, value)`, required): Read/write `"color"`, `"background"`, `"text"`, `"icon"`, `"scale"`, `"locked"`.
  - `pick` (`true` | `function(rgb, accept)`, required unless `fields.color == false`): Color picker for the `"color"` row (`true` uses `PickColor`).
  - `previewColor` (`function(rgb, done)`, default `nil`): Live color preview callback when `pick = true`.
  - `move` (`table` | `false`, required): `NewMove` host table, or `false` to omit Move/Done/Cancel buttons (and default `"locked"` row).
  - `resetPosition` (`function()` | `false`, required): Reset position callback, or `false` to omit the Reset button.
  - `preview` (`function(frame, width)`, default `nil`): Renders the live preview and returns its height.
  - `previewTitle` (`string`, default `nil`): Wraps `preview` in a gridded preview panel with this caption.
  - `fields` (`table`, default `{}`): Per-key overrides for `color`, `background`, `text`, `icon`, `scale`, `locked`. Set a key to `false` to omit it, or a table `{visible?, disabled?, get?, set?, validate?, min?, max?, step?, unit?, exact?}` (range defaults: `0..100` step `1` unit `"%"`, except `scale` defaults to `75..125`).
  - `onError` (`function(reason)`, default `nil`): Called if `move.Begin`, `move.Done`, or `move.Cancel` fails.
  - `scope` (`function()`, default `nil`), `strings` (`table`, localized field and button labels: `color`, `background`, `text`, `icon`, `scale`, `locked`, `move`, `done`, `cancel`, `resetPosition`), `reflow` (`function()`, default `nil`).
- **Returns & controller**: `{frame, rows, move?, done?, cancel?, reset?, Refresh(width?)}` (`Refresh` returns total height).
- **Common reasons**: `appearance`, `NewMove` reasons (`owner`, `locked`, `preview`, `stop`, `candidate`, `commit`, `apply`, `finish`), plus invalid field key names (`color`, `background`, `text`, `icon`, `scale`, `locked`).

---

## `NewSurfaceLook(options)`
*Since minor 22*

Gives one surface its own size and opacity, or lets it follow the theme. It works for a window, a panel, a tracker, a companion window and a frame of the addon. Nothing changes until `Attach`.

- **Options (`options`)** (unknown keys are ignored):
  - `get` (`function(name)`, required), `set` (`function(name, value)`, required): Read and save `scale` (`0.25..2.5`), `opacity`, `textOpacity`, `iconOpacity` (`0..1`), and `follow` (boolean). `nil` clears a value. Without a saved `follow`, the surface follows the theme only while it has no saved values.
  - `themes` (`table`, optional): The result of `NewThemes`. Without it there is no **Follow the theme**, and the surface keeps the style it has.
  - `applied` (`function(look)`, optional): Called after `Refresh`, for art that the addon draws itself. Call `Look()` in `applied` of `NewThemes` too.
- **Returns & controller**: `{Attach(target, surface?), Look(), Refresh(), NewSettings(parent, reflow?, settings?)}`.
  - `Attach(target, surface?)`: `target` is an LTT view or a frame. `surface` is the second result of `NewPanel`. Returns `true` or `nil, reason` (`frame`, `surface`, `combat`). Attach only the outer frame; LTT controls inside take text and icon opacity from it. A tracker also fades its row backgrounds and side buttons.
  - `Look()`: What shows now: `{follow, scale?, opacity?, textOpacity?, iconOpacity?}`. `textOpacity` is at least `0.2`. The saved values never change by themselves.
  - `Refresh()`: Call it after the saved values changed, such as with a new profile. In combat, a protected frame takes its size after combat.
  - `NewSettings(parent, reflow?, settings?)`: The rows of `NewLookSettings`, with its options (`get` and `set` come from here).
- **Companion windows**: A size over `100%` uses at most three quarters of the free space beside the host and the height of the screen minus 32. When a companion does not fit, LTT makes it lower, then smaller, and not below `75%` while another place has room. `view.width` and `view.height` are then the size in units of the host. A smaller size that the player chose stays.
- **Other frames**: A surface on `UIParent` stays on the screen as with `FitWindow`. Inside another frame, with an anchor to another frame, or with more than one anchor, it keeps its anchors and only its scale changes.
- **Common reasons**: `options`, `get`, `set`, `themes`, `applied`, `frame`, `surface`, `combat`.

---

## `NewLookSettings(parent, reflow, options)`
*Since minor 21 · `theme` since minor 22*

Builds the standard look settings rows (`NewForm`) for an addon's own surface, using the same labels, limits, and button order as the Theme and Notices tabs.

- **Arguments & options (`options`)** (unknown keys are ignored):
  - `parent` (`frame`, required): Parent frame.
  - `reflow` (`function()`, default `nil`): Optional reflow callback when height changes.
  - `options` (`table`, required):
    - `get` (`function(name)`, required): Reads a field value (`0..1` for opacities, `0.25..2.5` for `scale` shown as `25%` to `250%`, `{r, g, b}` for `color`, `1..20` for `rows`, `"up"`/`"down"`/`nil` for `grow`, boolean for `locked`).
    - `set` (`function(name, value)`, required): Writes a field value. A choice of `"By position"` sends `set("grow", nil)`.
    - `fields` (`table`, default `{"scale", "color", "opacity", "textOpacity", "iconOpacity"}`): List of field names to show; also accepts `"rows"`, `"grow"`, `"locked"`. The order of the list does not matter; unknown names are ignored.
    - `minimum` (`table`, default `nil`): `{name = lowestValue}` with values from `0` to `0.95`.
    - `strings` (`table`, default `nil`): Maps English text to a translation.
    - `scope` (`function()`, default `nil`): Scope token.
    - `disabled` (`function()`, default `nil`): Returns a reason string when controls are disabled.
    - `sample` (`function()`, default `nil`): Shows the **Show sample** button above the settings.
    - `move` (`function()`, default `nil`): Shows the **Move** button below the settings. Disabled while `get("locked")` is `true` and in combat.
    - `resetPosition` (`function()`, default `nil`): Shows the **Reset position** button below the settings. Disabled while `get("locked")` is `true`.
    - `defaults` (`function()`, default `nil`): Shows the **Default look** button below the settings.
    - `theme` (`function()`, default `nil`, since minor 22): Returns the look of the theme (`themes.Look`). Adds **Follow the theme** (`get("follow")`, `set("follow", on)`), which hides the size and opacity rows, and a **Default look** button. Leaves out `color` and keeps text opacity at 20% or more. `NewSurfaceLook` sets it for you.
- **Returns & controller**: `{frame, Refresh(width)}` as from `NewForm`, or `nil, reason`.
- **Common reasons**: `parent`, `reflow`, `options`, `get`, `set`, the name of a bad option, `minimum`, `fields`.

---

## `PickColor(original, accept, preview, options)`
*Since minor 10 · `nil, reason` on failure since minor 18 · `options.opacity` since minor 20*

Opens Blizzard's `ColorPickerFrame` safely across Classic Era and WoW Forever with single-session ownership.

- **Arguments & options (`options`)** (unknown keys are ignored):
  - `original` (`{r, g, b}` | `{r, g, b, a}` in `0..1`, required): Starting color. A missing `a` means `1` when `options.opacity = true`.
  - `accept` (`function(newRGB)`, required): Called only on OK; receives `{r, g, b}`, or `{r, g, b, a}` when `options.opacity = true`.
  - `preview` (`function(rgb, done)`, default `nil`): Called live with `done = false` and once on close with `done = true`; receives `{r, g, b}`, or `{r, g, b, a}` when `options.opacity = true`.
  - `options` (`table`, default `nil`):
    - `opacity` (`boolean`, default `false`, since minor 20): Shows the game color picker's opacity bar and passes `{r, g, b, a}` to `accept` and `preview`.
- **Returns**: `true, cancelFn` on open, or `nil, reason` (`"picker"`, `"busy"`, or a Lua error string).
- **Common reasons**: `picker`, `busy`.

---

## `NewThemes(options)`
*Since minor 20 · shared theme, look & settings tab since minor 21 · `readable` since minor 22*

Lists the themes that one addon offers, reads its saved choice, changes every window made with `Style()` at once, and builds a settings field or tab for it.

- **Options (`options`)** (unknown keys are ignored):
  - `get` (`function()`, required): Returns the saved theme id or `nil`.
  - `set` (`function(id)`, required): Saves the chosen theme id.
  - `themes` (`table`, optional): List of `{id, title, style}` tables that this addon brings. Themes stay in this addon and never show in another addon.
  - `builtin` (`boolean`, default `true`): Set `false` to hide the five built-in themes. Built-in ids stay reserved even with `builtin = false`.
  - `applied` (`function(style)`, optional): Runs after the windows changed, so the addon can recolor what it draws itself. Receives the style table from `Style()`. Wrong type returns `nil, "applied"`.
  - `strings` (`table`, optional): Translated text `{title?, help?, classic?, applying?}` and any built-in theme id (`"hearthforge"`, `"frostguard"`, `"wildgrove"`, `"arcane-spire"`, `"tidecaller"`). `applying` defaults to `"Applying theme"`. Default `help` is `"Changes the colors of this addon."`. When passed, `strings` must be a table and each supplied text must not be empty.
  - `id` (`string`, optional, since minor 21): Stable addon id for sharing one theme with other compatible addons.
  - `addon` (`string`, optional, since minor 21): Display name for the addon. Defaults to `id`.
  - `saved` (`table`, optional, since minor 21): Account-wide saved table. LTT writes only `saved.sharedTheme`.
  - `readable` (`boolean`, default `false`, since minor 22): Set `true` to lift every theme text color that is hard to read to a contrast of 4.5. See `ReadableColor`.
  - `look` (`function()`, optional, since minor 21): Returns the active profile's look table (for `shared`, `color`, `opacity`, `textOpacity`, `iconOpacity`, `scale`).
- **Returns & controller**: `{choices, Selected(), Joined(), Join(on), Look(all?), SetLook(fields, all?), Migrate(old), Style(options?), Refresh(), Select(id), SelectShared(id), Field(), NewSettings(parent, reflow?, options?), SettingsTab(options?)}`.
  - `choices`: Ordered list of `{id, title}` entries, starting with `"classic"` (`"LTT Classic"`).
  - `Selected()`: Returns the current theme id, or `"classic"` when nothing valid is saved. An unknown saved id gives the default look and stays saved, so a theme that comes back works again.
  - `Joined()`: Returns `true` when `look.shared` is `true`, or when `look.shared` is `nil`, the addon has the default look and no own theme, and a shared theme was set (also on a new profile or character). An own theme or look, also from an older version, stays. `look.shared` is `false` after going back.
  - `Join(on)`: Sets `look.shared` to `true` or `false` for this profile, refreshes windows, and returns `true` or `nil, reason`. Setting `false` returns this addon to its own theme so later shared changes from sharing addons leave it alone.
  - `Look(all?)`: Returns `{theme, color?, opacity?, textOpacity?, iconOpacity?, scale?}` or `nil, "shared"`. `all = true` reads all compatible addons, `false` this addon, `nil` the one that shows now.
  - `SetLook(fields, all?)`: Updates look fields (`color`, `opacity`, `textOpacity`, `iconOpacity`, `scale` in `0.25..2.5` for `25%` to `250%`; `false` clears a field). `all` chooses all compatible addons (`true`), this addon (`false`), or the one that shows now (`nil`). A shared `textOpacity` is at least `0.2` (`20%`). A change for all compatible addons switches every addon at once. Returns `true` or `nil, reason` (including `"protected"` for values that the game hides).
  - `Migrate(old)`: Moves old look fields (`color`, `opacity`, `textOpacity`, `iconOpacity`, `scale` in `0.25..2.5`) into the active profile's `look` table once for each look table (pass `nil` when nothing changed). Returns `true`, `false, "migrated"` when this look table moved before, or `nil, reason` (`look`, `fields`, `protected` for values that the game hides, or the name of a bad field).
  - `Style(options?)`: Always returns a table (empty for LTT Classic). Pass it unchanged as `style`, or to `SetStyle`, so the window follows later choices. Carries opacity and size in `style.look`; an older copy ignores it. When a window would not fit the screen at a large size, LTT reduces its frame size (never below its smallest size) so its content still grows to the chosen size; its old frame size returns at a smaller setting. Pass `{look = false}` for a panel made with LTT that has its own size and opacity settings, such as a tracker: it follows the theme colors, but not the opacity and size of the Theme tab. A copy, or a style with changes added, does not follow. Call `Style()` again for each window or pass the same table.
  - `Refresh()`: Shows the saved theme now on every window made with `Style()`. Call it after the addon changes the saved choice itself, for example on a profile change. Returns `true`. Does nothing when the theme already shows. Open windows are locked for about half a second with an `"Applying theme"` popup, then unlock; popups opened from them follow.
  - `Select(id)`: Calls `set(id)`, ends the shared theme for this addon when `set` does not return `false`, calls `Refresh()`, and returns what `set` returns, or `nil, "theme"` for an unknown id.
  - `SelectShared(id)`: Picks `"classic"` or a built-in theme id for all compatible addons, making every joined addon share when the calling addon does not share yet and leaving out addons with `look.shared = false` when it already shares. Returns `true` or `nil, reason`.
  - `Field()`: Returns a form item (`kind = "choice"`) for `NewForm`, `NewFormPage`, or `NewFieldRow`. Default help is `"Changes the colors of this addon."`. A choice changes every window made with `Style()` at once, without `/reload`.
  - `NewSettings(parent, reflow?, {strings?})`: Builds the standard theme settings as one form row for custom page renderers. Returns `{frame, Refresh(width)}` or `nil, reason`.
  - `SettingsTab({id?, title?, before?, after?, visible?, scope?, strings?, app?, registry?, formStrings?})`: Returns a tab for `NewTabbedPage`, or `nil, reason`.
- **Text opacity (since minor 22)**: Below `0.7`, settings windows, questions, `decision` windows and the menus opened from them draw their text at `0.7`, so the player can always read them. The saved value and every other window stay as they are.
- **Limits**: Colors change live. Fonts and textures (`fonts`, `media`) of a theme change for controls made later, or after a reload. Explicit `rgb` and `popupRgb` of the addon stay. Colors the addon paints itself need `applied`.
- **Common reasons**: `themes`, `theme`, `strings`, `applied`, `look`, `id`, `addon`, `saved`, `shared`, `migrated`, `fields`, `protected`, `color`, `opacity`, `textOpacity`, `iconOpacity`, `scale`.

---

## `SetStyle(root, style)`
*Since minor 20*

Sets or clears the inherited style for future LTT controls created under `root`.

- **Arguments**: `root` (frame with `GetParent`, cannot be `UIParent`), `style` (`table` | `string` | `nil` to clear). A string selects a built-in theme by id (`"hearthforge"`, `"frostguard"`, `"wildgrove"`, `"arcane-spire"`, or `"tidecaller"`); an unknown string returns `nil, "style"`. Style keys are color groups or single role names from [design-contract.json](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.22/docs/design-contract.json), plus optional `fonts` and `media` tables. Returns `nil, "style"` when `style` is not a table or built-in id, a color group has a bad color, or `fonts`/`media` is not a table or gives a known group a bad value. A single role with a bad value and every unknown name are ignored. In `media`, `highlight`, `thumb`, and `icon` work as groups (`icon` replaces every picture that LTT supplies, though a host icon still wins; a single role such as `"settings.media.coin"` is usually the better choice). LTT copies the table, so later edits have no effect. The nearest styled parent wins as a whole; styles do not merge. Call before you create child controls.
- **Returns**: `true` or `nil, reason`.
- **Common reasons**: `parent`, `style`.

---

## `ReadableColor(color, background)`
*Since minor 22*

Returns a text color with a contrast of at least 4.5 on a background. It moves a color that is hard to read toward white or black, only as far as needed, and returns any other color unchanged. Use it for text that the addon paints itself.

- **Arguments**: `color` and `background` (required `{r, g, b}` with values in `0..1`).
- **Returns**: `r, g, b` or `nil, reason`.
- **Readable mode**: Pass `readable = true` to `NewThemes`, or set `style.readable = true` in a style table, and LTT draws its own text this way. It uses one color that reads on the window and on a row of the theme. The values in `Style()` do not change. Buttons, icons, tooltips and the player's text opacity stay as they are. An older copy ignores the option.
- **Common reasons**: `color`, `background`.

---

## `RoleColor(role, frame)`
*Since minor 22*

Reads the color of a role from [design-contract.json](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.22/docs/design-contract.json), so the addon does not copy it.

- **Arguments**: `role` (required `string`, such as `"surface.panel.fill"`; groups, fonts and media have no color here), `frame` (optional frame or region). Without `frame` you get the default. With `frame` you get the color that LTT paints there now, from the nearest style. Read it again after a theme change, such as in `applied` of `NewThemes`.
- **Returns**: `r, g, b, a` or `nil, reason`. `a` is `1` when the role has no opacity, and includes the text or icon opacity of the player. Readable mode is not applied; use `ReadableColor` for that.
- **Common reasons**: `role`, `frame`.

---

## `SetButtonStyle(root, style)`
*Since minor 14*

Sets or clears the inherited button palette for future LTT controls created under `root`.

- **Arguments**: `root` (frame/table with `GetParent`, cannot be `UIParent`), `style` (`"steel"` | `"outline"` | `"gold"` | `nil` to clear).
- **Returns**: `true` or `nil, reason`.
- **Common reasons**: `parent`, `buttonStyle`.

---

## `NewGuide(options)`
*Since minor 22*

Shows the way to a place. The addon owns the route, its words and when to start. LTT owns the drawing, the progress along the route, the one waypoint of the game and the player's settings. Only one trip is active across all addons. It needs no protected call, so it also works in combat.

- **Options (`options`)** (unknown keys are ignored):
  - `id` (`string`, required): Addon folder name. Each `id` has one guide.
  - `title` (`string`, required): Addon name. Another addon can show it when this trip is active.
  - `icon` (`string` | `number`, default `nil`): Icon of the addon.
  - `settings` (`table` | `function()`, required): Saved table for the player's choices, or a function that returns it, such as a profile. LTT writes only the fields listed below.
  - `character` (`table` | `function()`, default `settings`): Saved table of this character. LTT keeps the player's own waypoint and tracked quest there during a trip, so a reload cannot lose them. While it has no table yet, TomTom and the LTT arrow can still show the way. The waypoint of the game and WaypointUI wait for the table.
  - `strings` (`table`, default `nil`): Maps English text to a translation.
  - `changed` (`function(what, detail)`, default `nil`): Hears `"started"`, `"point"` with the new point number, `"arrived"`, or `"stopped"` with `"stopped"` (the host), `"replaced"` (another addon) or `"player"` (the player set another waypoint).
  - `reducedMotion` (`function()`, default `nil`): Returns `true` when the player wants less motion.
  - `style` (`table` | `string`, default `nil`): Style or theme id for the guide of this addon.
  - `mapScale` (`number` | `table`, default `1`): Size of everything this addon draws on the maps, from `0.5` to `2`. A table `{world?, minimap?}` sets each map. The player's own choice wins. Areas, circles and places keep their true ground size.
- **Returns & controller**: `{Start(points, options), Stop(), Active(), Status(), Lock(locked), Sample(shown), SetNotes(notes), StartBack(options), NewSettings(parent, reflow, options), SettingsTab(options), Refresh(), Release()}`, or `nil, reason`.
  - `Start(points, options)`: Starts a trip. Each point is `{map, x, y, title?, detail?, kind?, goal?}` with `x` and `y` from `0` to `1`. A point with a `title` is a stop, one without is a bend of the line. `kind` tells how the player gets there: `"walk"` (default), `"flight"` or any other word. The last point is always the goal. LTT copies the list. Returns `true`, `nil, "points", index`, `nil, "map", index`, or `nil, "busy", {id, title, icon}` while another addon has a trip. `options.takeOver = true` ends that trip. Ask the player first.
  - `Stop()`: Ends the trip of this addon and gives the waypoint back. Returns `true`.
  - `Active()`: Returns `true` while this addon has the trip.
  - `Status()`: Returns `{state, arrow, moving, trail, point?, points?, title?, provider?, distance?, back?}`. `state` is `"off"`, `"active"`, `"hidden"` (the game gives no position, such as in an instance), `"away"` (another continent) or `"arrived"`. `provider` is `"tomtom"`, `"waypointui"`, `"native"` or `"ltt"`. `distance` is the length of the rest of the route in yards. `arrow` is `true` while the LTT arrow shows for this trip. `moving` is `true` while the player can move the arrow. `trail` is the number of recorded points for `StartBack`.
  - `Lock(locked)`: `false` lets the player move the arrow with the mouse or the arrow keys. Any other value locks it and saves the place. Returns `true`.
  - `Sample(shown)`: Shows or hides a sample arrow and a sample route. Without a value it switches. Returns `true`.
  - `SetNotes(notes)`: Replaces the notes of this addon on the maps. They show with or without a trip, so clear them with `SetNotes(nil)` when your task ends. `{}` removes them too. Each note is `{kind, map, title?, detail?, ...}`, and its tooltip on the world map shows `title` and `detail`. LTT copies the list. Returns `true`, `nil, "notes", index` or `nil, "map", index`.
    - `"label"`: a word beside a small mark at `x`, `y`. `title` is required.
    - `"number"`: a `number` at `x`, `y`.
    - `"icon"`: an `icon` at `x`, `y`: `"flight"`, `"danger"`, or a texture path or ID.
    - `"circle"`: a circle with a `radius` in yards at `x`, `y`. `danger = true` gives it a hatch and a warning mark.
    - `"area"`: a shaded outline through 3 or more `points` of `{x, y}`. World map only.
    - `"line"`: a dotted line through 2 or more `points` of `{x, y}`.
  - `StartBack(options)`: Leads the player back along the outdoor path of this session, while `settings.back` is on. Takes `takeOver` and returns the same as `Start`, or `nil, "disabled"` while the setting is off and `nil, "empty"` without a path. The path stays in memory only. It starts again after a flight, a portal or another continent.
  - `NewSettings(parent, reflow, options)`: Builds the settings of the guide as a custom form row. `options.strings` maps English text to a translation (default: the `strings` of the guide). Returns `{frame, Refresh(width)}` or `nil, reason`.
  - `SettingsTab(options)`: Returns the same settings as a ready page for `NewTabbedPage`, with the same options as `RegisterNotices` `SettingsTab` except `sample`.
  - `Refresh()`: Reads the settings again. Call it after the host changes them itself or changes the profile.
  - `Release()`: Ends everything for this addon. Returns `true` and is safe to call twice.
- **Saved fields** (each is optional; `nil` means the default; LTT saves `waypoint` in the `character` table, and all other fields in the `settings` table): `provider` (`"auto"`, `"tomtom"`, `"waypointui"`, `"native"` or `"ltt"`), `waypoint` (what LTT must give back after a reload), `marker` (`"both"` shows the arrow together with the marker of the game), `arrow` (`false` hides the arrow), `scale` (`0.25` to `2.5`), `opacity` (`0.3` to `1`), `position` (`{point, x, y}`), `worldScale` and `minimapScale` (`0.5` to `2`, default the `mapScale` of the addon), `world` (`false` hides the lines and the recorded path on the world map), `minimap` (`false` hides the lines on the minimap), `spark` (`false` stops the moving spark), `notes` (`false` hides the notes, the numbers and the flight icons), `back` (`true` records the path for `StartBack`).
- **Common reasons**: `options`, `id`, `title`, `settings`, `character`, `strings`, `changed`, `reducedMotion`, `style`, `mapScale`, `registered`, `protected`, `released`, `points`, `map`, `busy`, `notes`, `disabled`, `empty`, `parent`, `reflow`.
