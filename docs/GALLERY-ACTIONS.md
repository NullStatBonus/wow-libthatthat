# Filter menus, item drops and search

These options require LibThatThat minor 15. Leave them out for immediate searches, plain action menus and ordinary text entry. Keep Blizzard-owned menus and protected actions under their normal owners.

## Keep a filter menu open

`lib.NewActionMenu(parent).Open(anchor, entries, choose, width, keepOpen)` takes a visible anchor, an ordered array of unique string IDs and titles, and a callback receiving one ID. Width is optional. Pass `true` last to keep the menu open, preserve scroll and keyboard focus and reread checks and disabled reasons after each action. The default closes before dispatch. Use `Close()` before replacing the entries or changing their order.

On minor 17, a keyboard launcher may pass a sixth argument, `restore`. The menu starts on the first marked item if present. Escape closes the menu and calls `restore()` once. Check that the launcher can still accept focus before restoring it. Omit this argument for pointer clicks. A [secondary dropdown or multi-select](BUTTONS.md#secondary-actions) handles this automatically.

```lua
local menu = assert(lib.NewActionMenu(parent))
local herbs, sort = true, "price"
local entries = {
    {id="herbs", title="Herbs", section="Show", mark="check",
        checked=function() return herbs end},
    {id="price", title="Unit price", section="Sort by", mark="radio",
        checked=function(id) return sort == id end},
    {id="name", title="Name", mark="radio",
        checked=function(id) return sort == id end,
        disabledReason=function() if namesPending() then return "Loading names" end end},
}
local function openFilters(anchor)
    if menu.frame:IsShown() then menu.Close() return end
    menu.Open(anchor, entries, function(id)
        if id == "herbs" then herbs = not herbs else sort = id end
        refreshStock(herbs, sort)
    end, 200, true)
end
```

`section` places a noninteractive heading before an entry. `mark` accepts `"check"` or `"radio"`. `checked` is a boolean or a function of the ID. `disabledReason` accepts text or a function of the ID returning text or nil. Up and Down move between entries. Enter activates. Space also activates in stay-open menus. Escape dismisses the menu.

`NewControl(parent, {kind="multi", keepOpen=true, ...})` supports the same headings and marks on `choices`. Supply `get(id)` and `set(id, on)`. A radio choice requests `true`, a checkbox requests its inverse. The host owns exclusivity, sort order and filtering. Clicking the trigger a second time closes the menu.

## Opt into item drops

Pass `itemDrop` to `NewControl` with `kind="search"` or to `NewItemCue`. Keep eligibility checks side-effect free. Hover and activation each read the cursor. An eligible target shows an outline and tooltip. Search accepts a left click, a drop or Enter. A cue accepts a left click or drop. Keyboard handlers may also call `view.AcceptDrop()`.

```lua
local query = ""
local search = assert(lib.NewControl(parent, {
    kind="search", width=230,
    get=function() return query end,
    set=function(text) query=text refreshStock(text) end,
    itemDrop={
        label="Use this reagent",
        eligible=function(id, link, targetID) return isReagent(id) end,
        accept=function(id, link, targetID)
            local name = reagentName(id)
            if not name then return false end
            query = name
            refreshStock(query)
        end,
    },
}))
```

The cursor reader defaults to `GetCursorInfo()`. Supply `itemDrop.cursor()` for a synthetic source returning `"item", positiveIntegerID, optionalLink`, or nil for an empty cursor. Both callbacks receive that ID, the optional link and the bound cue ID or nil for search. LTT invokes `accept` once per eligible activation. Return false to preserve a draft. Success reloads search text through `get()`. `AcceptDrop()` returns success and cursor kind. Hidden, disabled, unsupported and stale targets reject the drop. Typing and pasted text use the ordinary text path. The host decides whether to clear the cursor. LTT installs no global hooks.

## Delay expensive filtering

```lua
local tracker = assert(lib.NewTracker(parent, {
    items=readStock, searchDelay=0.18, scope=activeProfileID,
}))
tracker.Refresh(280, 220)
```

Set `searchDelay` in seconds on a standalone search control, tracker options or collection browser source. Zero or omission preserves immediate behavior. Standalone `live=false` keeps manual submission. A positive delay replaces any pending timer for that view on each edit. Enter flushes before selection. Collection arrow navigation also flushes. Escape cancels pending input and retains the control’s usual Escape behavior, including clearing tracker search. Hiding the field cancels its timer. Programmatic collection `SetQuery(text)` remains immediate.

Delayed views expose `FlushSearch()` and `CancelSearch()`. Call the latter before recycling a visible view. An optional `scope()` getter returning a stable host key discards pending input if the key changes before delivery. Filtering, data reads and profile changes remain host responsibilities.

Use `/lttcheck15` in the disposable review addon. Page 2 exercises grouped filters, page 5 uses fictional items with a synthetic cursor, and page 8 demonstrates delayed search. Verify real cursor behavior separately in game.
