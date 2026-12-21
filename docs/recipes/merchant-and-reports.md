# Recipe: Merchant Companion & Analytics Reports

> **Proven in *SellThat*** · [Interactive Report Showcase](https://nullstatbonus.github.io/wow-libthatthat/foundation/report.html) · [Tutorials Preview](https://nullstatbonus.github.io/wow-libthatthat/tutorials.html) · [Sample Code](../../samples/Integration.lua)

Use this pattern when your addon docks a review panel beside a Blizzard frame (`MerchantFrame`, Auction House) and offers a standalone analytics report with charts, sortable tables, drill-down drawers, currency thresholds, and an optional guided tour.

---

## Components composed

| Primitive | Min Minor | Role | Stays in Your Addon |
| --- | --- | --- | --- |
| `NewCompanionWindow` | 4 | Docks beside `MerchantFrame`, auto-clamps height, coordinates side-by-side with other LTT addons | Eligibility, item scanning, vendor transactions |
| `NewChart` + `NewSummaryCard` | 7 | Bar/line trends, inline row sparklines, clickable day bars, reference thresholds | Ledger math, date buckets, currency formatting |
| `NewDataTable` + `NewList` | 7 / 15 | Sortable fixed-height ledger or mixed-height list with row recycling | Filtering, sort comparator, row identity |
| `NewDrawer` | 7 | Slide-over detail view that preserves underlying scroll & filters on Back/Escape | Detail queries and actions |
| `NewFieldRow` (`kind="money"`) | 6 / 9 | Exact gold/silver/copper inputs with optional `arrows = true` (no silent carry) | Minimum profit caps and persistence |
| `NewChoiceCards` | 5 | Large explanatory cards for mutually exclusive strategy presets | Preset mapping and Undo snapshots |
| `NewTutorial` | 4 | Step-by-step anchored tour with Next, Back, Skip, and Escape | Completion flag and step triggers |

---

## 1. Dock a bounded companion panel beside `MerchantFrame`

Create the companion **once** after `MerchantFrame` exists and reuse it on subsequent visits. Tabs, status, detail area, pagination, and footer actions remain fixed while the list viewport scrolls.

```lua
local panel

function ns.OpenMerchantPanel()
    local lib, why = ns.LTTProvider(17, "NewCompanionWindow", "NewList", "NewStatus")
    if not lib then return nil, why end

    if not panel then
        panel = assert(lib.NewCompanionWindow(MerchantFrame, {
            title = L.MerchantReview,
            width = 420,
            height = 360,
            background = 0.92,
            scroll = true,
            scrollStep = 32,
            detailHeight = 64,
            status = true,
            tabs = {
                {id = "sell", title = L.ReadyToSell},
                {id = "kept", title = L.Protected},
            },
            onTab = function(id) ns.RenderMerchantTab(id) end,
            settings = {title = L.Settings, run = ns.OpenSettings},
            actions = {
                {id = "refresh", title = L.Refresh, run = ns.ScanBags},
            },
        }))
    end

    panel.Open()
    ns.RenderMerchantTab(panel.tab)
    return panel
end
```

---

## 2. Combine charts, summary cards, a sortable table, and a drill-down drawer

Keep your report mounted underneath `NewDrawer` so returning from a day's details restores the exact scroll position, filters, and focus.

```lua
function ns.BuildFinanceReport(parent, onInspectDay)
    local lib, why = ns.LTTProvider(15, "NewChart", "NewDataTable", "NewDrawer", "NewSummaryCard")
    if not lib then return nil, why end

    local drawer = assert(lib.NewDrawer(parent, {
        back = L.Back,
        render = function(body, width, dayID)
            return ns.RenderDayDetails(body, width, dayID)
        end,
    }))

    local series = {
        {id = "vendor", title = L.Vendors, color = {0.42, 0.86, 0.75}},
        {id = "auction", title = L.Auctions, color = {0.74, 0.67, 1.0}},
    }

    local chart = assert(lib.NewChart(parent, {
        kind = "bars",
        series = series,
        legend = true,
        tick = formatDayLabel,
        amount = formatCopper,
        tip = buildDayTooltip,
        gapTip = buildEmptyDayTooltip,
        select = function(dayID)
            drawer.Open(dayID, formatDayLabel(dayID))
            if onInspectDay then onInspectDay(dayID) end
        end,
        empty = L.NoHistory,
    }))

    local tableView = assert(lib.NewDataTable(parent, {
        columns = {
            {id = "day", title = L.Day, weight = 2, sortable = true},
            {id = "total", title = L.Proceeds, numeric = true, sortable = true},
        },
        select = function(dayID) drawer.Open(dayID, formatDayLabel(dayID)) end,
    }))

    chart.frame:SetPoint("TOPLEFT")
    tableView.frame:SetPoint("TOPLEFT", chart.frame, "BOTTOMLEFT", 0, -8)

    return {
        Render = function(rows, width)
            assert(chart.Render(rows, width, 150, 1))
            assert(tableView.Render(rows, width, 180))
        end,
        drawer = drawer,
    }
end
```

---

## 3. Exact currency input & strategy cards in Settings

```lua
local strategyCards = assert(lib.NewChoiceCards(body, {
    {id = "safe", title = L.SafePreset, description = L.SafePresetDesc},
    {id = "fast", title = L.FastPreset, description = L.FastPresetDesc},
}, getActivePreset, selectPreset, false)) -- false = single-select

local minProfit = assert(lib.NewFieldRow(body, {
    kind = "money",
    arrows = true,
    title = L.MinProfit,
    help = L.MinProfitHelp,
    strings = {gold = L.Gold, silver = L.Silver, copper = L.Copper, reset = L.Reset},
    get = getMinProfitCopper,
    set = setMinProfitCopper,
    reset = resetMinProfit,
    scope = getProfileScope,
    reflow = requestLayout,
}))
```

---

## Customization knobs

- **Chart threshold guides**: Pass a 5th argument `{reference = 12000, zone = 9500, color = {0.3, 0.85, 0.5}}` to `chart.Render(...)` to draw a target payout line and shaded zone.
- **Passive inline sparklines**: Mount `NewChart({kind = "spark"})` inside `NewDataTable`'s `bind(button, row, w, h)` callback (`64 × 18`) or inside `NewSummaryCard`.
- **Primary footer action**: Mark one reversible action (`Review`, not `Sell`) with `primary = true` on `NewWindow`.

## Edge cases handled for you

- **Multi-addon docking**: If another LTT addon also docks to `MerchantFrame`, LTT fills the right edge first, then left, and adds a title-bar switcher when screen space is tight.
- **Exact money math**: `NewFieldRow` (`money`) validates whole digits (`0–99` silver/copper) with zero silent carry or clamping, and discards unfinished drafts on Escape or profile switch.
- **Missing data vs. zero**: Empty `values = {}` buckets render as hoverable gaps rather than misleading zero bars.
