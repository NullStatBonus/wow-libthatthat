# Lists and sortable tables

LibThatThat 1.0.15 adds targeted updates to `NewDataTable` and `NewList`. Use
dot calls. Keep each row ID stable and unique within a view. Valid IDs are
nonblank strings and finite numbers. Two views can show the same ID.

## Update a visible row

Keep the row object passed to `Render`. Change its display fields in place,
then call `view.Invalidate(id)`. This returns `true` for a queued update,
`false` for an absent or hidden row and `nil, "id"` for an invalid key.
Multiple calls for one key share a single repaint on the next timer turn.
Only that row is rebound, including its tooltip if open. Scrolling, hiding
or rendering cancels queued work for previous bindings.

```lua
local function itemNameArrived(id, name)
    local row = byID[id]
    if not row then return end
    row.title = name
    row.tip = name
    ledger.Invalidate(id)
end
```

Call `Render` again after replacing rows, changing order, sizes, totals,
filters or selection. Render fresh data when reopening a hidden view.
The host registers events, owns caches and rejects stale responses before
changing its data. The library does no fetching, polling or saving.

## Sort a fixed-height table

Set `sortable=true` on individual columns. Supply both `sorted()` and
`sort(id, direction)`. At render time `sorted()` returns the active column
ID and `"asc"` or `"desc"`, or no values for an unsorted table. Other
states fail with `nil, "sort"`. Each sortable column needs at least 26
pixels after weighting the usable width.

```lua
local rows = {
    {id="ore", title="Duskiron", cost=536, price="5g 36s"},
    {id="gem", title="Tide opal", cost=1744, price="17g 44s"},
}
local total = {title="Total", price="22g 80s"}
local selected, key, direction, ledger
local function render() return ledger.Render(rows, 350, 180, total) end
ledger = assert(lib.NewDataTable(parent, {
    columns = {
        {id="title", title="Item"},
        {id="price", title="Price", numeric=true, sortable=true},
    },
    selected = function() return selected end,
    select = function(id) selected=id; render() end,
    sorted = function() return key, direction end,
    sort = function(id, dir)
        table.sort(rows, function(a, b)
            if a.cost==b.cost then return a.id<b.id end
            if dir=="desc" then return a.cost>b.cost end
            return a.cost<b.cost
        end)
        key, direction = id, dir
        render()
    end,
}))
assert(render())
```

One activation requests one sort. The first request on a numeric column
is descending, on a text column ascending. Activating the current column
reverses the request. Keep the previous state and omit the render to
reject it. For asynchronous sorting, render only the accepted result.
The indicator reflects the host's last rendered state. To give a heading
explicit keyboard focus call `ledger.FocusHeader("price")`. Enter or Space
uses the same action as a click. Escape releases focus. Display-only
headings return `nil, "header"`.

## Reveal a key in a mixed-height list

![Browser study of a scrolling loot list with the selected Emberglass Blade fully visible and the same item in the detail pane](images/loot.png)

*Browser example.* After a reload, verify both the selected item and its position. A correct detail panel alone cannot tell you whether the selected row scrolled into view.


```lua
local rows = {
    {id="route", title="Northern ridge", heading=true},
    {id="pass", title="Bring the sealed dispatches to the quartermaster."},
    {id="camp", title="Search the abandoned camp."},
}
local selected, journal
journal = assert(lib.NewList(parent, {
    measure = function(row, width)
        if row.heading then return 26 end
        return width < 300 and 56 or 40
    end,
    selected = function() return selected end,
    select = function(id, row)
        if row.heading then return end
        selected = id
        journal.Render(rows, 320, 100)
    end,
}))
assert(journal.Render(rows, 320, 100))
assert(journal.Reveal("camp"))
local topID, inset = journal.Anchor()
```

`Render(rows, width, height[, offset])` accepts a dense sequence, width
of at least 100 and height of at least 24. Each call measures once per row
at `width - 28` to reserve the scrollbar. Return a finite row height of
at least 16 including the one-pixel gap. An invalid measurement returns
`nil, "height"` and keeps the previous view. Include a string `title`
for the standard label, which can wrap to two lines. Supply optional
`tip`, `disabledReason`, `empty` (on the list) or `disabled()` (on the list).

For custom content, `bind(button, row, width, height)` runs after the
standard label and selection state. Create children once and update or
hide every child on each bind. The pool reuses buttons across keys.
Keep actions in `select(id, row)` and selection in `selected()`.

`Anchor()` returns the first visible ID and the pixel inset, or nil for an
empty list. A new render preserves that key through reordering and changes
in width, clamped to the row and scroll range. Missing anchors start at
the top. An explicit nonnegative pixel offset overrides restoration.
`Reveal(id)` scrolls only as far as needed, aligns oversized entries to the
top and returns `nil, "id"` for a missing row. It never selects or activates
the entry. Expand groups and change filters in the host first.
