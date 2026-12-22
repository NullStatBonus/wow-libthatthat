# API Reference: Items, Surface, Color & Movement

All constructors use **dot calls** and return `controller` or `nil, reason`.

---

## `NewIconOverlay(target, options)`
*Since minor 10 · configurable tint/blend since minor 11*

Attaches independent tint, border, corner badge, and accessible description layers to an item button or icon texture without mutating Blizzard textures.

- **Methods**:
  - `Update({color = {r, g, b}, opacity = 0..1, tint = true, border = true, corner = false, badge = "!", blend = "BLEND" | "ADD" | "MOD", description = "..."})`
  - `Clear()` (call when recycling or emptying a slot)
  - `Release()` (unbinds pooled regions)
- Defer attach/update on protected buttons until `PLAYER_REGEN_ENABLED`.

---

## `NewItemCue(parent, options)`
*Since minor 6 · `itemDrop` since minor 15 · overlay tint since minor 17*

Rich item row with icon, badge, accent bar, hover tooltip with Shift details, left-click selection (`select(id)`), right-click action menu (`run(itemID, actionID)`), and optional drag-and-drop (`itemDrop`).

- **Method**: `Bind(item, width)` (returns height).

---

## `ItemTooltips` & `NewTooltipSections()`
*Since minor 10 · stationary Shift refresh since minor 11*

Shared priority-ordered `GameTooltip` section manager (`lib.ItemTooltips`) so multiple addons render protection, stock, and price sections in a deterministic order regardless of load order.

- **`Register(owner, sectionID, priority, provider)`**: Lowest priority renders first. `provider(itemID, shift, reply)` returns `{heading, separator, icon, rows = {{label, value, shift = true}}, status}` or `nil` (or invokes `reply(section)` once for deferred data). Returns a `remove()` function.
- **`Attach(tooltip)`**: Hooks `TooltipDataProcessor` (with `OnTooltipSetItem` fallback). Attach comparison tooltips separately. Returns a `detach()` function.
- **`NewTooltipSections()`**: Creates an isolated instance for live host preview frames (`Render(preview, itemID, shift, redraw)`).

---

## `ApplySurface(targets, background, text, icon, edge)`
*Since minor 1 · independent `edge` since minor 17*

Applies independent normalized opacity (`0..1`) to dedicated layers in order: `fill`, `edge`, `accent`, `text`, `icon`.

- At `0`, decoration layers (`fill`, `edge`, `accent`) hide completely while `text` and `icon` stay visible.
- Omitting `edge` makes edges follow `background`.
- Any role may be a frame/texture or a callback `function(alpha, visibleDecoration)`.

---

## `NewMove(host)`
*Since minor 1*

Safe explicit placement state machine (`Begin` → `Done` / `Cancel`) with generation and lock verification immediately before commit.

- **Eight synchronous callbacks (`host`)**: `owner()`, `locked()`, `preview(id)`, `stop()`, `candidate()`, `commit(point, generation)`, `apply()`, `finish(success)`.
- **Methods**: `Begin()` → `sessionID | nil, reason`; `Done(id)` → `true | nil, reason`; `Cancel(id)` → `true | nil, reason`.
- Stale session IDs, locked frames, combat, Escape, and profile switches cancel safely without corrupting saved positions.

---

## `CapturePosition(frame, parent, point)` & `FitPosition(frame, parent, saved)`
*Since minor 15*

Scale-safe position capture and clamping helpers:
- `CapturePosition(frame, UIParent, "TOPLEFT")` returns `{point, x, y}` in parent units.
- `FitPosition(frame, UIParent, saved)` returns clamped offsets in the moving frame's units for `SetPoint`, keeping the top-left reachable even for oversized windows.

---

## `NewAppearanceEditor(parent, options)`
*Since minor 6 · per-field configuration since minor 8 · native `pick = true` since minor 10*

Turnkey color, background/text/icon opacity, scale, lock, Move/Done/Cancel, and Reset position editor with live preview slot.

- **Options**: `get(key)`, `set(key, val)`, `pick` (`true` for native picker or custom function), `preview(frame, width)`, `move` (or `false`), `resetPosition` (or `false`), `scope()`, `strings`, `onError(reason)`, and optional `fields = {color = false, text = {min, max, disabled}, scale = {min, max, step, unit, exact}}`.
- **Method**: `Refresh(width)` (returns total height).

---

## `PickColor(original, accept, preview)`
*Since minor 10*

Opens Blizzard's native RGB color picker safely across Classic Era and WoW Forever with single-session tracking across hosts. Calls `preview(rgb, done)` transiently and `accept(newRGB)` only on OK. Returns `opened, cancelFn`.

---

## `SetButtonStyle(root, style)`
*Since minor 14*

Sets the button palette (`"steel"`, `"outline"`, or `"gold"`) for future LTT controls created under `root` (never bind `UIParent` or a shared Blizzard frame). Pass `nil` to clear.
