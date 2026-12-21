# A compact tracker with three actions

[Try the two trackers](foundation/hud.html) · [Compare the marks](foundation/tracker.html#ct/icons) · [Practice addon](../samples/TrackerCheck.lua) · [Widget index](WIDGETS.md#trackers-and-windows)

Minor 17 adds an optional left button to `NewTracker`. Use the title for Jump, the left button for Expand and the right button for More. Only the title changes selection. Existing title-only and title-plus-secondary rows work as before.

## Start with a snapshot

Use a stable, unique string ID for each row. Translate names, tips and reasons in the host. A row can disable Jump and still let the player read its steps.

```lua
local tracker
local menu = LTT.NewActionMenu(parent)
local current, open = "bags", false

local function items()
    local rows = {{
        id = "bags", title = "Bag search", trailing = "2 / 4",
        tip = "Jump to Bag search",
        expand = {title = open and "Collapse Bag search" or "Expand Bag search", expanded = open},
        secondary = {icon = "more", title = "More for Bag search"},
    }}
    if open then
        rows[2] = {id = "bags/query", title = "Enter a partial item name"}
    end
    return rows
end

tracker = assert(LTT.NewTracker(parent, {
    rowHeight = 20, search = false, items = items,
    selected = function() return current end,
    select = function(id) current = id end,
    expand = function(id)
        open = not open
        tracker.Refresh()
    end,
    secondary = function(id)
        local anchor = tracker.Anchor(id, "secondary", menu.Close)
        if anchor then
            menu.Open(anchor, {{id = "cancel", title = "Cancel"}}, function() end)
        end
    end,
}))
tracker.frame:SetPoint("TOPLEFT")
assert(tracker.Refresh(380, 280))
```

The host supplies the steps, step eligibility and menu actions. Recheck the current run, target and permission when a player activates an action. To position a menu or picker, pass the temporary anchor directly to its open method. Never cache or modify it. `Anchor(id, part, close)` resolves a visible ID and optionally registers one dismissal callback for the next rebind or hide. Close the menu when its owner closes too. A rejected refresh retires old actions.

## Choose a disclosure

Set `expandIcon` on the tracker at construction. All four choices keep the same hit area and use native textures. Set the label and `expanded` on each row. Omit `expand` on rows without children.

| Option | Collapsed | Expanded |
| --- | --- | --- |
| `"box"` (default) | Boxed plus | Boxed minus |
| `"plain"` | Plus | Minus |
| `"chevron"` | Right | Down |
| `"folder"` | Closed gold folder | Open folder with a lighter angled flap |

Use `secondary = {icon = "more", title = "More for Bag search"}` for an action menu or `secondary = {icon = "chevron", title = "Other vendors for Food"}` for a picker. The picker arrow always points right. The left chevron rotates when expanded. Omit `icon` to display the title as text. Localize the title even when using an icon. Unknown secondary icons cause `Refresh` to return `nil, "secondary"`.

Side buttons have no idle fill or outline by default. Set `outline = true` at construction or call `tracker.SetOutline(true)` to show edges. Call `tracker.SetOutline(false)` to hide them again. Only booleans are valid. This changes neither the current row nor the keyboard focus ring. The box in boxed plus/minus is part of that icon.

Specify `disabledReason` independently on the row, `expand` or `secondary`. Provide a complete localized `tip` when shortening a title or using an icon. `Focus(visibleIndex, part)` accepts `"primary"`, `"expand"` or `"secondary"`. Omit the part for the title. The old `true` argument still selects the secondary action. A successful call returns `true, label`. A blocked action returns `nil, reason, label` so the host can display both in its status area. Unavailable focus returns `nil, "focus"`.

To support dragging from the primary row, supply both `onDragStart(id)` and `onDragStop(id)`. Return true from the start callback when the host accepts the drag. The release then skips row activation. The host checks modifiers and permissions and owns movement.

Use Focus only on explicit request. Enter or Space runs that action once. Escape, combat, dismissal and refresh release the row's keyboard handler. Refresh never acquires keyboard focus. Keep ordinary HUDs passive.

## Fit and page

- For a HUD use `search=false, fit=true, rowHeight=20`. Read `local ok, height = tracker.Refresh(width, maximumHeight)`. When it fits, size your HUD to that height plus its header and padding. A fitted HUD rejects delayed scrollbar updates and releases the wheel unless you provided `page`. Longer content restores both the wheel and a scrollbar inside the cap. A later `Refresh()` retains the cap. Use the title as the drag handle with `NewMove`. [Working fixture](../tests/ct/test_tracker_hosts.lua).
- For a picker, leave search enabled. `onQuery(query, visibleSelectionId)` fires after a search is applied. The ID is nil if the selection is outside the filter. By default a selection survives filtering. A host that clears hidden picks can clear its own selected value and refresh. `FocusSearch()` respects chat. `Reset()` cancels queued search, clears search focus, query and internal selection and returns to the top without a query callback. Clear the host's selected ID too if supplying `selected()`.
- For a paged checklist, return the current page from `items()`. A wheel first scrolls within that page. At the edge `page(direction)` receives +1 for next or −1 for previous. Return true only after handling the change. A declined wheel can scroll an outer LTT viewport. Call `Refresh(nil, nil, true)` after a page change to start at the top. Reuse the current offset for expansion and More.

## Check in game

In the combined review addon run `/ltttracker`. Expand one row, open More on another and jump to a third. Only Jump should move the current step. Compare all three marks and toggle Outlines. In the compact vendor example, select a row for the nearest vendor and its right arrow for alternatives. Narrow the window, try a locked title, then close with a menu open and type in chat. Repeat at low and high UI scale. Use [the separate card exercise](SECURE-CARD.md) to check the host boundary during combat.
