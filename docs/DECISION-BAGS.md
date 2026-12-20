# Show protection before price

[Compare the controls](foundation/decision.html#bags/a) · [Practice code](../samples/BagCheck.lua) · [Item contract](ITEM-PARITY.md) · [Live checks](ITEM-PARITY.md#item-presentation--1011-native-verification)

Open `/lttbags` in the practice addon. Select the bar, then switch the registration order. The first line stays **Keep · Blacksmithing**. Show a price or an exclusion, hold Shift without moving, then release. Use **Shift details** to inspect the same cached facts without holding a key. Delay a price, select Peacebloom, return to the bar and deliver the old answer. The rejection count should increase once. Delay and deliver again without moving. The current price can change.

Open **Preview tint**. Move from 0% to 100%. Only the sample changes. The two clickable item rows use a title with an explicit count and a badge. The provider selector describes the expected draw layer on synthetic slots. It does not load bag addons or attach to live inventory.

## Replace a hand-drawn preview

On minor 17, `NewItemCue` accepts an optional `overlay` in its binding. Supply the same [decoration](ITEM-PARITY.md#39--drawing-beneath-counts) used for live items. The cue owns its icon and clears the previous mark when reused. A malformed decoration leaves the prior binding intact.

```lua
local preview = assert(LTT.NewItemCue(parent, {}))
preview.frame:SetPoint("TOPLEFT")
local height = assert(preview.Bind({
    id = "sample", icon = itemIcon,
    title = itemName, badge = L["Sample"],
    overlay = {color = {.65, .32, 1}, opacity = percent / 100, blend = "ADD"},
}, width))
```

Use this for KeepThat’s sample icon and Don’t Do That’s marked training examples. Use `NewIconOverlay` directly on native anchors supplied by the host. A host must choose the slot, detect its owner and retry with the current item after combat. A preview must never borrow that slot. Older providers can still display the item and textual verdict. Omit the optional decoration and clearly label unavailable tint previews.

## Share only live item sections

Use `LTT.ItemTooltips` for native tooltips and a private `NewTooltipSections()` for practice. Register protection at priority 10, then the recommendation or exclusion at 20. Read prepared facts only. Keep eligibility and invalidation in the addon. A late answer must match the item **and** the current request, even when the original item returns. Only a surface owner can request a safe redraw. When unavailable, keep the current native lines until the next rebuild. See [stationary Shift](ITEM-PARITY.md#40--refresh-stationary-tooltips).

## Verification on 20 December 2026

The [cue and delayed reply tests](../tests/ct/test_bag_owners.lua) and [practice checks](../tests/release/test_bag_check.lua) cover rebinding, invalid input, hide/show, order, tint and item changes. The [native tooltip fixture](../tests/ct/test_item_parity.lua) covers stationary modifiers and duplicate callbacks. CheckThat 1.5.0 passed the practice cases on both simulated clients at HIGH.

An isolated probe loaded the pinned KeepThat `ff82f02e` and SellThat `68b862bf` tooltip and adapter files with fixture settings, facts and a synthetic game tooltip. Their existing priorities already placed protection first in both orders on both clients. A separate disposable KeepThat package with the candidate runtime passed its 13 existing tooltip and overlay checks and four additional backpack and bank checks. Both probes report PARTIAL due to absent optional globals or simulated item information. No third-party provider ran live.

| Surface | Era 1.15.9.71313 | Forever 1.60.1.71427 | What still needs live verification |
| --- | --- | --- | --- |
| Blizzard bags and bank | Simulated | Simulated | Bag moves, counts, bank close and reuse |
| Bagnon 12.1.10 | Simulated | Simulated | Sorting, cached stacks, quality borders |
| Baganator 860 | Simulated | Simulated | Live and cached buttons, corner widgets and skins |
| EllesmereUI Bags 9.8.6 | Interface 11509 absent from this version | Simulated | Inventory and bank redraw beneath text overlays |

Version references come from [KeepThat’s provider inventory](https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/docs/contracts.md#ellesmereui-bags-ellesmereuibags-986). The simulations exercised synthetic button shapes and the pinned host paint callbacks. No installed provider version or live combination was verified. Record the actual version and skin before testing. Repeat Shift, 0/15/65/100% tint, stacking, count visibility, hover, click, combat, replacement and disable/re-enable with each supported combination.
