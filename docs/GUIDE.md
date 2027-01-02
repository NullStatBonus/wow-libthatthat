# Shared Guide

`NewGuide` shows players the way with an arrow and dotted map lines. Only one addon guides at a time.

Your addon owns the route, the text, and when to start. LTT owns the drawing, route progress, the game waypoint, and player settings. LTT uses no protected calls. The guide works in combat.

## Smallest working example

Check `LTT.NewGuide` first, because an older library copy can load.

```lua
local LTT = LibStub("LibThatThat-1.0")
if not LTT.NewGuide then return end

local guide = assert(LTT.NewGuide({
    id = "MyAddon",
    title = "My Addon",
    settings = function() return db.profile.guide end,
    character = function() return db.char.guide end,
}))

local points = {{map = 1429, x = 0.42, y = 0.65, title = "Innkeeper"}}
local ok, why, owner = guide.Start(points)
```

Each point uses `map`, `x`, and `y` from `0` to `1`. A point with `title` is a stop. A point without `title` bends the line. Set `kind = "flight"` for dashed flight legs. Call `guide.Stop()` to end the trip and restore the player's waypoint.

Pass `character` so a reload cannot lose the player's own waypoint or tracked quest.

## When another addon guides

`Start` returns `nil, "busy", owner` while another addon runs a trip. `owner` holds `{id, title, icon}` for that addon.

Ask the player before you replace that trip. Show `owner.title` in your question. After approval, call `Start` again with `{takeOver = true}`:

```lua
if not ok and why == "busy" then
    AskToReplace(owner.title, function()
        guide.Start(points, {takeOver = true})
    end)
end
```

## Map notes

Call `guide.SetNotes(notes)` to draw notes on the maps. Each note sets `kind` to `"label"`, `"number"`, `"icon"`, `"circle"`, `"area"`, or `"line"`.

Notes stay on the maps with or without a trip. Always call `guide.SetNotes(nil)` when your task ends.

## Starting map size (`mapScale`)

Pass `mapScale` to `NewGuide` to set the starting glyph size from `0.5` to `2`. Pass one number for both maps, or `{world = 1.2, minimap = 0.8}` for each map.

The player's own setting always wins. Areas, circles, and places keep their true ground size.

## Settings tab

Add `guide.SettingsTab({strings = L})` to `NewTabbedPage`:

```lua
local page = assert(LTT.NewTabbedPage({id = "appearance", title = L["Appearance"], tabs = {
    assert(themes.SettingsTab({strings = L})),
    assert(notices.SettingsTab({strings = L})),
    assert(guide.SettingsTab({strings = L})),
}}))
```

Use `guide.NewSettings(parent, reflow, {strings = L})` for a custom page renderer. Call `guide.Refresh()` after a profile change.

## What players can change

- **Guide choice**: players pick automatic, TomTom, WaypointUI, the game waypoint on WoW Forever, or the LTT arrow.
- **Arrow**: players can hide or move the arrow, or pair it with the game marker. They set size (`25%` to `250%`) and opacity (`30%` to `100%`).
- **Maps**: players set glyph size (`50%` to `200%`) on each map. They can hide world map lines, minimap lines, notes, or the moving spark.
- **Take me back**: players can turn on outdoor path recording for `StartBack`. It is off at first.

## Limits

- **No position in instances**: the game gives no player position in instances. The guide hides there.
- **No game waypoint on Classic Era**: Classic Era has no game waypoint. Only WoW Forever has the game waypoint choice.
- **Straight lines only**: LTT draws straight lines between the points that your addon gives. LTT does not find paths.
- **World map areas**: `"area"` notes show on the world map only.
- **Session path only**: the Take me back path stays in memory only. It starts again after a flight, a portal, or another continent.

See [Items, Surface, Color & Movement](../skills/ltt-addon-quickstart/references/api/items-surface-and-move.md#newguideoptions) for the full `NewGuide` API reference.

For coding agents adding `NewGuide` to an existing addon, follow [guide-integration.md](../skills/ltt-addon-quickstart/references/guide-integration.md).
