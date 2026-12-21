# Recipe: Compact HUD Tracker & Smart Alerts

> **Proven in *Closest Vendor*** · [Interactive HUD Showcase](https://nullstatbonus.github.io/wow-libthatthat/foundation/hud.html) · [Style & Opacity Showcase](https://nullstatbonus.github.io/wow-libthatthat/foundation/style.html) · [Sample Code](../../samples/Vendor.lua)

Use this pattern when your addon displays an always-visible HUD (low supplies, nearest vendors, objectives) with explicit `Move`/`Done`/`Cancel` repositioning, 0% backdrop transparency, sound/channel selection, and safe alert previews.

---

## Components composed

| Primitive | Min Minor | Role | Stays in Your Addon |
| --- | --- | --- | --- |
| `NewTracker` | 6 / 17 | Compact auto-fitting HUD rows (`fit = true`) with optional secondary picker button | Vendor ranking, bag counts, waypoint/navigation calls |
| `NewMove` | 1 | Safe `Begin` → `Done` / `Cancel` drag state machine with generation & lock guards | Frame dragging, saving anchor, lock flag |
| `CapturePosition` / `FitPosition` | 15 | Scale-safe position capture and screen-edge clamping | Persisting `{point, x, y}` |
| `ApplySurface` | 1 / 17 | Independent `fill`, `edge`, `accent`, `text`, and `icon` opacity (`0..1`) | User opacity preferences and defaults |
| `NewSoundPicker` & `NewNotificationPreview` | 6 / 10 | Sound/channel chooser with explicit Play and synthetic toast preview | Audio playback, mute checks, alert triggers |

---

## 1. Auto-fitting HUD tracker with a secondary alternatives picker

An idle `NewTracker` installs **zero keyboard handlers**, so players can always type in chat without interference.

```lua
local hud, menu

function ns.BuildSupplyHUD(parent)
    local lib, why = ns.LTTProvider(17, "NewTracker", "NewActionMenu")
    if not lib then return nil, why end

    menu = assert(lib.NewActionMenu(parent))
    hud = assert(lib.NewTracker(parent, {
        search = false,
        fit = true,
        rowHeight = 20,
        empty = L.StockedUp,
        items = function()
            return {
                {
                    id = "arrows",
                    title = L.ThoriumArrows,
                    trailing = "120 / 2000",
                    tip = L.ClickToNavigate,
                    secondary = {icon = "chevron", title = L.OtherVendors},
                },
            }
        end,
        select = function(id) ns.SetWaypointFor(id) end,
        secondary = function(id)
            local anchor = hud.Anchor(id, "secondary", menu.Close)
            if anchor then
                menu.Open(anchor, ns.ListAlternativeVendors(id), function(vendorID)
                    ns.SetWaypointToVendor(vendorID)
                end)
            end
        end,
    }))

    hud.frame:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -28)
    local ok, contentHeight = hud.Refresh(240, 180)
    if ok then parent:SetHeight(contentHeight + 36) end
    return hud
end
```

---

## 2. Explicit `Move` / `Done` / `Cancel` with screen clamping

`NewMove` guarantees that a locked frame, profile switch, Escape key, or stale delayed click can never corrupt a saved position.

```lua
local move = assert(lib.NewMove({
    owner = function() return ns.activeProfileToken end,
    locked = function() return ns.db.profile.locked == true or InCombatLockdown() end,
    preview = function(id) ns.ShowDragPlaceholder(id) end,
    stop = function() hudFrame:StopMovingOrSizing() end,
    candidate = function()
        return lib.CapturePosition(hudFrame, UIParent, "TOPLEFT")
    end,
    commit = function(pos)
        ns.db.profile.position = pos
    end,
    apply = function()
        local fitted = lib.FitPosition(hudFrame, UIParent, ns.db.profile.position)
        if fitted then
            hudFrame:ClearAllPoints()
            hudFrame:SetPoint(fitted.point, UIParent, fitted.point, fitted.x, fitted.y)
        end
    end,
    finish = function() ns.HideDragPlaceholder() end,
}))

-- Wire to your Move / Done / Cancel buttons:
local sessionID = move.Begin()
-- Inside Done button:   move.Done(sessionID)
-- Inside Cancel/Escape: move.Cancel(sessionID)
```

---

## 3. Independent 0% backdrop HUD opacity

```lua
local ok, why = lib.ApplySurface({
    fill = hudFrame.fill,
    edge = hudFrame.border,
    text = hudFrame.title,
    icon = hudFrame.icon,
}, cfg.bgPercent / 100, cfg.textPercent / 100, cfg.iconPercent / 100, cfg.edgePercent / 100)
```

At `0`, `fill` and `edge` hide completely while `text` and `icon` stay sharp and visible.

---

## 4. Sound & channel picker with safe preview

```lua
local picker = assert(lib.NewSoundPicker(parent, {
    sounds = ns.ListSoundCues,
    channels = {{id = "Master", title = L.Master}, {id = "SFX", title = L.SFX}},
    get = function(k) return ns.db.profile.alert[k] end,
    set = function(k, v) ns.db.profile.alert[k] = v end,
    scope = function() return ns.db.profile end,
    disabled = function() return not ns.db.profile.alert.enabled and L.AlertsOff or nil end,
    muted = ns.GetChannelMutedReason,
    play = function(soundID, channel) return ns.PlayCueOnce(soundID, channel) end,
    strings = {sound = L.SoundCue, play = L.Play, missing = L.SoundMissing},
}))
```

---

## Customization knobs

- **Borderless vs. outlined side buttons**: Side buttons on `NewTracker` start borderless; call `hud.SetOutline(true)` if you want visible button borders.
- **Fixed sound channel**: Pass `channel = "SFX"` instead of `channels = {...}` to `NewSoundPicker` when your addon uses a single audio channel.
- **HUD scale + opacity**: Combine `NewAppearanceEditor` with `fields = {color = false, scale = {min = 50, max = 200, step = 5, unit = "%"}}`.

## Edge cases handled for you

- **Stale drag protection**: If the player switches profiles or enters combat mid-drag, `NewMove` cancels cleanly and restores the authoritative saved position.
- **Oversized/offscreen recovery**: `FitPosition` keeps the top-left corner reachable even after resolution or UI-scale changes.
- **Wheel release**: When `fit = true` and all rows fit inside the cap, `NewTracker` releases the mouse wheel so scrolling passes through naturally.
