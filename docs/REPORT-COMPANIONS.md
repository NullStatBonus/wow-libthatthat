# Keep a scan visible beside the merchant

[Merchant comparison](foundation/report.html#merchant/auto) · [Companion options](INTEGRATION.md#companion-windows) · [Two-owner and five-owner checks](../tests/ct/test_report_companions.lua)

Use `NewCompanionWindow` once per owner and Blizzard frame. On minor 17, `headerHeight` reserves a fixed region above the list and below any tabs. `detailHeight` keeps the summary below the list. The optional `onClose()` runs after a player dismisses the visible companion with its Close button. Resize, cycling to a peer, hiding the merchant and calling `panel.Close()` leave this callback alone.

## Mount a report

Call after the merchant frame exists. The sample dimensions match [SellThat’s vendor flow](../tests/foundation/evidence/audit.md#15--st--merchant-scan-and-rows). Localize all labels in the addon.

```lua
local LTT, minor = LibStub:GetLibrary("LibThatThat-1.0", true)
if not LTT or minor < 17 or not LTT.NewCompanionWindow then
    return openStandaloneReport()
end

local panel = assert(LTT.NewCompanionWindow(MerchantFrame, {
    title = L["Vendor review"], width = 526, height = 454,
    headerHeight = 56, detailHeight = 174,
    scroll = true, scrollStep = 32,
    onClose = cancelVisitPreview,
}))

local progress = assert(LTT.NewProgress(panel.header))
progress.frame:SetPoint("TOPLEFT")
local totals = assert(LTT.NewStatus(panel.detail))
totals.frame:SetPoint("TOPLEFT")

local function render(snapshot)
    progress.Render(panel.header:GetWidth(), snapshot.label, snapshot.checked, snapshot.count)
    local extent = renderStacks(panel.content, panel.content:GetWidth(), snapshot.rows)
    panel.SetContentHeight(extent)
    totals.Render(panel.detail:GetWidth(), "info", snapshot.summary, snapshot.reason)
end
```

`renderStacks` is your report's composition callback. Reuse LTT rows and return their total measured height, including spacing. For a list that already scrolls, omit `scroll` and `scrollStep`. Render `NewList` or `NewDataTable` into the bounded `panel.content` and use its current width and height on resize. Keep a single scrolling viewport. Leave the frame anchors, scroll child and Close script to LTT.

A 454-unit companion shows five 32-unit rows. At 342 units the list shrinks to 48. Below that, the fixed controls and list no longer fit and this layout hides. A fresh visit or resize can restore it. Never infer a sale, consent or cancellation of a pending transaction from visibility. The addon owns that state.

## When screen space runs out

- The existing dock tries right then left and can put multiple companions on one side. A numbered title button cycles when only one fits. Call `panel.Refresh()` after custom repositioning.
- Keep a direct way to open the same report in a standalone `NewWindow` when no edge fits. Use the same selection and draft. Close the docked view before switching and preserve the player’s position with `NewMove`. A manual window keeps its own coordinates. Reapply the owner’s preference on a new visit.
- Different addons can share the same Blizzard parent and LibStub provider. They never need to inspect each other’s decisions or frames. Each owner dismisses its own failed view. Keep nonessential previews out of active merchant visits. Live alerts keep their own lifetimes and yield available space to the purchase question.
- In game, test scale changes, short merchants, cancellation, both load orders, wheel input above rows and a player-moved window. The [coexistence fixture](../tests/ct/test_report_companions.lua) uses synthetic owners. The KeepThat companion in the comparison illustrates a second owner, without claiming that KeepThat ships a merchant panel.
