# Add `NewGuide` to an existing addon

Add LibThatThat (LTT) route guidance (`NewGuide`, minor 22) to an existing WoW addon in order.

## 1. When to use it, and when not

Use `NewGuide` for outdoor routes: arrow, dotted world map and minimap lines, map notes, and settings. It needs no protected calls and works in combat. One addon guides at a time.

Do not use it for:

- **Pathfinding**: LTT draws straight lines only; it does not find paths.
- **Instances**: no player position exists; the guide hides.
- **Classic Era game waypoints**: only WoW Forever has one.

**Check:** confirm the task is outdoor guidance with known coordinates.

## 2. Before you code

Find five items in the host:

1. **Stops and coordinates**: source of map IDs and `x`, `y`. Use host data only; never invent coordinates. Scale `x` and `y` to `0..1`, not `0..100` (divide `0..100` values by `100`).
2. **Saved tables**: profile table (`settings`) and per-character table (`character`) for waypoint recovery on reload.
3. **Settings window**: `NewTabbedPage` or custom form, plus profile-change hooks.
4. **Trip triggers**: player actions that start and end a trip.
5. **Old navigation code**: arrows, map pins, TomTom, WaypointUI, or `C_Map.SetUserWaypoint` calls to remove.

Ask the owner:

- When a trip starts and stops.
- Which map notes to show (`label`, `number`, `icon`, `circle`, `area`, `line`) and when to clear them.

**Check:** record all five findings and both answers before coding.

## 3. Steps

1. **Embed minor 22.** Load `LibThatThat-1.0.lua` and `Versions.lua` (`ns.LTTProvider`) first in both `.toc` files. **Check:** `ns.LTTProvider(22, "NewGuide")` returns `lib, minor`.
2. **Copy this file.** Replace `"My Addon"` and pass stops to `ns.StartRoute`. **Check:** the file compiles cleanly.
3. **Wire hooks.** Call `ns.InitGuide(db)` after saved data loads, `ns.StartRoute`/`ns.StopRoute` on actions, and `ns.OnProfileChanged()` on profile switches. **Check:** minor `< 22` returns `nil, "older"` safely.

```lua
local addonName, ns = ...
local L = ns.L

local guide, confirmDialog

local function buildPoints(stops)
    local points = {}
    for i, stop in ipairs(stops or {}) do
        points[i] = {
            map = stop.map,
            x = stop.x, -- 0..1
            y = stop.y,
            title = stop.title, -- nil for bend
            detail = stop.detail,
            kind = stop.kind, -- "walk" or "flight"
        }
    end
    return points
end

local function onChanged(what, detail)
    if what == "started" then
        ns.tripPoint = 1
    elseif what == "point" then
        ns.tripPoint = detail
    elseif what == "arrived" or what == "stopped" then
        ns.tripPoint = nil
        if guide then guide.SetNotes(nil) end
    end
    if ns.UpdateGuideUI then ns.UpdateGuideUI(what, detail) end
end

function ns.InitGuide(db)
    if guide then return guide end
    local lib, why = ns.LTTProvider(22, "NewGuide")
    if not lib then return nil, why end
    local created, err = lib.NewGuide({
        id = addonName,
        title = L["My Addon"],
        settings = function()
            db.profile.guide = db.profile.guide or {}
            return db.profile.guide
        end,
        character = function()
            db.char.guide = db.char.guide or {}
            return db.char.guide
        end,
        strings = L,
        changed = onChanged,
    })
    if not created then return nil, err end
    guide, ns.guide = created, created
    return guide
end

local function askTakeOver(owner, points, notes)
    local lib, why = ns.LTTProvider(17, "NewConfirmation")
    if not lib then return nil, why end
    if not confirmDialog then
        local dialog, err = lib.NewConfirmation(UIParent)
        if not dialog then return nil, err end
        confirmDialog = dialog
    end
    return confirmDialog.Open({
        title = L["Replace route?"],
        summary = L["Replace %s route?"]:format(owner.title),
        label = L["Active guide"],
        reason = L["Other route stops."],
        cancelTitle = L["Cancel"],
        confirmTitle = L["Replace"],
        confirm = function()
            if guide and guide.Start(points, {takeOver = true}) then
                guide.SetNotes(notes)
            end
        end,
    })
end

function ns.StartRoute(stops, notes)
    if not guide then return nil, "unavailable" end
    local points = buildPoints(stops)
    local ok, why, detail = guide.Start(points)
    if ok then return guide.SetNotes(notes) end
    if why == "busy" then return askTakeOver(detail, points, notes) end
    if why == "points" or why == "map" then
        return nil, why, detail -- bad stop index
    end
    return nil, why
end

function ns.StopRoute()
    if not guide then return true end
    guide.Stop()
    guide.SetNotes(nil)
    return true
end

function ns.OnProfileChanged()
    if guide then guide.Refresh() end
end
```

## 4. Settings

Mount Guide settings only when `ns.guide` exists:

- **`NewTabbedPage`** (**Appearance**, after **Theme** and **Notices**):
  `tabs[#tabs + 1] = assert(ns.guide.SettingsTab({strings = L}))`
- **Custom form**:
  `local row = assert(ns.guide.NewSettings(parent, reflow, {strings = L}))` and call `row.Refresh(width)`.

Skip both when `ns.guide` is `nil`.

**Check:** open Settings on both clients and confirm changes save to `db.profile.guide`.

## 5. Rules

- Do not draw your own arrow, map pins, or call TomTom or WaypointUI for the same trip.
- Do not set, clear, or track the game waypoint.
- Do not call `takeOver = true` without the player's yes via `NewConfirmation`.
- Do not auto-start at login and replace another addon's trip.
- Do not write LTT saved fields (`provider`, `marker`, `arrow`, `scale`, `opacity`, `position`, `worldScale`, `minimapScale`, `world`, `minimap`, `spark`, `notes`, `back`, `waypoint`).
- Do not poll `Status()` to draw; use `changed`.
- Do not log character names or chat text.

## 6. Tests to write

Write CheckThat tests for Classic Era and WoW Forever:

1. **Start**: `StartRoute` sets `Active()` true and fires `changed("started")`.
2. **Arrive**: reaching stops fires `changed("point", i)` and `changed("arrived")`, clearing notes.
3. **Stop**: `StopRoute` clears `Active()`, map lines, and notes.
4. **Busy**: `guide.Start` returns `nil, "busy", owner`. `ns.StartRoute` opens `NewConfirmation` and returns the result of `Open`. Confirm takes over, and cancel keeps the active route.
5. **Older copy**: minor `< 22` loads and opens Settings with no error.
6. **Instance**: `IsInInstance()` true with nil `UnitPosition()` sets `Status().state` to `"hidden"`.
7. **Reload**: `character.waypoint` restores the waypoint on `PLAYER_ENTERING_WORLD`.
8. **Profile change**: switching profiles and calling `OnProfileChanged` reads the new table.
9. **Player waypoint (WoW Forever)**: prior pin and tracking return on `Stop` or arrival (Classic Era has no `C_Map.GetUserWaypoint`).

**Browser check:** run CT Visual on Era and Forever for the Guide tab and trigger; check layout, clipping, overlap, and interaction.

**In-game check:** install on both clients, set a pin on WoW Forever, start and stop one route, and confirm lines, notes, and pin return.

## 7. Done when

- Host data gives `0..1` coordinates; old navigation code is gone.
- One guide creates after saved data loads, handles `busy`/`points`/`map`, clears notes, and refreshes on profile change.
- Settings mount on minor 22 and skip on older copies.
- All nine tests, CT Visual, and one in-game check pass on both clients.
