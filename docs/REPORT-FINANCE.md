# Compare daily income and expenses

[Try the interactive report](foundation/report.html#finance/a) · [Read the Lua example](../samples/FinanceCheck.lua) · [Run the checks](../tests/release/test_finance_check.lua)

In the test addon, open `/lttreport finance`. Select Dec 18. Auction earned 26,411 copper and Vendor spent 8,600. The selected card shows a net gain of 17,811 copper. Select Dec 16 to see a gap, then Dec 17 to see a recorded zero. The seven-day net stays at 36,113 copper across six recorded days.

## Link the chart and daily values

Give each date one stable ID. Keep amounts in signed integer copper until display. A measured zero belongs in `values`. A date without observations has an empty `values` table. Keep that row in the timeline and exclude it from totals and counts.

On LTT minor 17, `NewChart` accepts two optional callbacks. `selected()` returns the ID to mark on the next render. `inspectGap(id, row)` lets the player inspect a date with no visible observation. A gap never calls `select`. With no observations anywhere, the chart displays its empty state and the daily list remains available.

```lua
local day = 18
local function selected() return day end
local function choose(id)
    day = id
    refreshReport()
end

local chart = assert(LTT.NewChart(parent, {
    kind = "bars", legend = true,
    series = {
        {id = "auction", title = L["Auction"]},
        {id = "vendor", title = L["Vendor"]},
    },
    selected = selected, select = choose, inspectGap = choose,
    visible = function(key) return shown[key] end,
    tip = function(id, row) return row.tip end,
    gapTip = function() return L["No record"] end,
    empty = L["No records in this range"],
}))
local daily = assert(LTT.NewList(parent, {selected = selected, select = choose}))
```

In `refreshReport()`, pass the same records to `chart.Render(oldestFirst, width, 140)` and `daily.Render(newestFirst, width, 155)`. Give the list a localized `title` and `trailing` amount. Call `daily.Reveal(day)` to bring the selection into view. Recompute both `NewSummaryCard` values from the host ledger. The bars share one zero line and rescale together. LTT handles drawing, hit targets and row recycling.

## Check the controls

- Change scope or range. Retain the selected date if available. The sample returns to Dec 20 when narrowing the range excludes the old date.
- Hide either series. Only the plot changes. Both sources still contribute to the net. A disabled reason explains why one series must stay visible.
- Click a summary to focus the date dropdown. Press Enter, use the arrow keys, then Enter to select or Escape to cancel. Hovering a bar and opening the report leave keyboard input alone.
- Compare full and transparent backgrounds. Keep the selection and disabled reason readable. The example uses Blizzard coin textures at full icon opacity and explicit `g s c` units at reduced opacity. Verify coin spacing on the live client.

The host owns the date range, scope, aggregation, currency text and any transaction consent. This example uses fictional data and performs no game actions.
