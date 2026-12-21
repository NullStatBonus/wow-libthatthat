# Collections and inspection

Use `NewCollectionPage` for searchable groups and items in settings, or `NewCollectionBrowser` inside an existing panel. Both share one movable inspector per browser. The addon supplies display records and owns the actions. Neither renderer requires Ace.

## One source for three views

Tree is the initial view. At 520 pixels of usable width or more it places a collapsible list beside details. Smaller panes use Back. Ledger provides profession tabs, a shortage sort, inline marking and a detail action. Gallery uses tiles and one movable inspector. Search and filters remain active across layout changes. Item selection uses both path components. Mark callbacks receive the item's shared ID.

```lua
local source = {
    groups=function()
        return {
            {id="smith", title=L["Blacksmithing"], expanded=true, skill=285},
            {id="engineer", title=L["Engineering"]},
        }
    end,
    children=function(group) return materials.Rows(group.id) end,
    categories={
        {id="endgame", label=L["Endgame"], rgb={.72,.45,1}},
        {id="leveling", label=L["Leveling"], rgb={.35,.85,.45}},
    },
    getMark=materials.ReadMark,
    setMark=materials.ChangeMark,
    detail=function(group,item) return materials.Describe(group.id,item.itemID) end,
    run=materials.RunAction,
    scope=currentProfile,
    strings=localizedCollectionLabels,
    getMode=function() return currentProfile().materialView end,
    setMode=function(mode) currentProfile().materialView=mode end,
}
-- Attach to the existing page after checking the active provider.
if lib and lib.NewCollectionPage and lib.NewCollectionBrowser then
    materialsPage.render=lib.NewCollectionPage(source)
end
```

The renderer receives body, available width, window and available height. It reuses one controller per body, available as `window.collection` while active. Open the page before using the controller. The settings window handles render failures. A registered AceConfig group is optional.

```lua
-- A standalone host keeps this controller for the lifetime of its panel.
local browser=assert(lib.NewCollectionBrowser(parent,source))
browser.Layout(width,height)
browser.SetQuery("")
browser.Select("smith","i12360")
browser.Inspect()
```

## Display records

The host supplies ordered dense arrays and stable unique string IDs. Use item IDs unique within each group. Each item needs a title. An optional numeric itemID lets one item share marks across groups. Supply icon when available. The browser uses a placeholder when absent. Return new display records or reuse cached ones. The browser sorts its own filtered array.

```lua
-- Example item. The host formats uncertain values and supplies numeric sort keys.
local item={id="i12360",itemID=12360,title=L["Arcanite Bar"],icon=132096,
    required="12–16",owned="7+",remaining="?"}
-- Example detail response. The host decides which rows and actions apply.
local detail={
    description=L["Used in high-level crafting."],
    sections={
        {title=L["Stock"],rows={{label=L["Bags"],value=2},L["Bank count incomplete"]}},
        {title=L["Recipes"],rows=recipeLines},
    },
    actions={{id="copy",label=L["Copy item ID"]}},
}
```

| Callback or field | Contract |
| --- | --- |
| groups() | Return groups with id, title and optional skill, expanded, items and actions. Default collapsed. |
| children(group) | Optional lazy alternative to group.items. Called for visible or selected groups and across groups for search. Keep this inexpensive. Only visible buttons are allocated. |
| matches(group,item,query) | Optional host matcher for localized names or links. Default is plain substring matching after Lua lowercase. |
| required, owned, remaining, shortage | First three are display strings or numbers. shortage is a nonnegative number for sorting. Omit unknown values. Never imply zero from missing stock. |
| detail(group,item) | Return description, sections and actions as needed. Section rows may be strings or label/value records. Invoked for visible inspection. |
| getMark(itemID,categoryID,groupID) | Return true, false or nil for ineligible. Optional second return is a localized disabled reason. Supply setMark(itemID,categoryID,on,groupID) for editable categories. Keep getters read-only. |
| run(actionID,groupID,itemID) | Receives nil itemID on group actions. Actions can supply disabledReason. Validate availability again before dispatch. Bind existing handlers and preserve confirmations. |
| getMode(), setMode(mode) | Optional persistence pair. Return tree, ledger or gallery. Missing or invalid preference uses Tree without a write. Only deliberate switches call setMode. Supply neither for session-only switching. |
| scope() | Optional stable owner key, such as the current profile table. Change the key when the owner changes to invalidate delayed searches and pending drawer returns. |
| strings | Localize tree, ledger, gallery, search, clear, all, none, choose, back, inspect, details, columns, empty, required, owned and remaining. Each category supplies its own label and RGB. |
| rgb, background | Optional panel color and background opacity. Zero hides the panel fill and edges. |

Use dot calls. Layout(width,height) needs at least 200 pixels wide and reserves at least 188 pixels high. It returns the consumed height. Refresh() rereads the providers. Call it on journal, inventory, icon or profile changes. In settings, Registry:NotifyChange(app) also refreshes the active renderer. Close() hides the browser and inspector. Layout reopens it.

SetQuery(text) resets list offsets. Filter(0) shows all, Filter(1..N) uses a category index and Filter(N+1) selects unmarked items. Select(groupID,itemID) expands the path and returns false if missing. A deep link can clear a conflicting filter first. SetGroup(id) selects a Ledger tab. Sort() toggles highest shortage first with unknown values last. SetMode(mode) changes the view. Inspect() opens the selected item. Back() restores the compact list. Click a row or use arrows and Enter from search. Closing the inspector leaves the owner open.

## Return from a drawer

In minor 17, call `browser.Suspend()` before opening a drawer. It cancels pending search edits, releases typing, hides the inspector and returns a one-use function. Pass that function to `NewDrawer` through its `Open` call. The drawer calls it on Back or Escape. Call it yourself if opening fails.

```lua
-- During page render, with one drawer per body.
view.OnLeave(drawer.Close, "shopping")

-- When the player opens Shopping lists from the active page.
local resume = view.collection.Suspend()
local back = view.Guard(function()
    -- Refresh first if opening the drawer changed the page height.
    if view.Refresh() then resume() end
end)
local ok, why = drawer.Open("lists", L["Shopping lists"], back)
if not ok then back() end
return ok, why
```

With unchanged page geometry use `view.Guard(resume)` directly. A standalone panel can pass `resume` directly. Keep the browser mounted under the drawer. Hiding it, leaving the page, changing scope or calling `Suspend()` again retires the previous return.

Back rereads the collection. It reopens the inspector only for the original visible group and item in the same layout. A removed item returns to the filtered list, even if another profession still has the same item ID. Closing the inspector restores search only if it previously had focus and typing is still free. The host owns availability checks, exports and confirmations. It never needs to access the search field or inspector.

## Inspector stacking check

At 940 × 690, open Materials, search for Arcanite Bar, switch to Gallery and select Blacksmithing's item 12360. The inspector should cover the underlying controls. Check that Tree, Ledger, Gallery and search neither draw through it nor receive a click inside it. Check an inspector action and drag the inspector across the toolbar. Press Escape once. The settings window should keep the original query, selected profession and item.

Repeat after a resize and a drawer round trip. Start typing in chat before closing the inspector and verify that typing stays in chat. Earlier simulations placed the inspector below Tree and search after `Raise()`. Minor 17 uses the shared window stack. [Pointer and keyboard tests](../tests/ct/test_collection_return.lua) cover simulated ordering. Verify paint and input on both live clients.

## Adoption and rollback

Pin a reviewed commit with the required helpers using the [packaging guide](INTEGRATION.md). Retain the matching generated Versions.lua, license and checksum. For rollback restore the previous renderer and dependency together. No profile conversion is necessary. Test mixed load orders, both clients and one consumer alone.

[KeepThat #63](https://github.com/NullStatBonus/wow-keepthat/issues/63) owns the addon integration. Map existing material nodes to display records and call their getters, setters and copy/export handlers. Keep search state separate from saved preferences. Test the same item under two professions, switching modes after filtering, data invalidation, partial stock and a profile-specific preference. Keep current guides unchanged.
