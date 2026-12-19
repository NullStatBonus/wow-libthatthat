# Item presentation · 1.0.11 native verification

Record client build, active LibStub minor, embedded pin, provider version, active skin and result for each row. Keep raw evidence local. Report results to [KeepThat #82](https://github.com/NullStatBonus/wow-keepthat/issues/82). CheckThat simulation and the review addon cannot establish native third-party compatibility. Enable only the bag provider under test. Verify that the tested host actually mounts the new APIs before counting a pass.

| Client | Bag UI | Exercise | Native result |
| --- | --- | --- | --- |
| Classic Era | Blizzard | Backpack, bags and bank | Pending |
| Forever | Blizzard | Backpack, bags and bank | Pending |
| Forever | Baganator | Live and cached views, corner widgets, skin-specific icon layers | Pending |
| Forever | Bagnon | Stack moves, sorting, counts and quality borders | Pending |
| Forever | EllesmereUI Bags | Inventory and bank repaint beneath text host labels | Pending |

Use an Arcanite Bar stack of 12. Compare 0%, 15%, 65% and 100%. Check count, border, cooldown, indicators, clicks and hover. Move between bags and bank, sort, empty the slot and reuse it with an unmarked item. Confirm no tint at zero and no stale marks. Refresh repeatedly with two owners, disable and re-enable, change profiles and reopen the bank. In combat defer protected work and recheck the current item after combat. Check for taint, Lua errors and accumulating regions.

| Stationary pointer | Era | Forever |
| --- | --- | --- |
| GameTooltip with KeepThat and SellThat | Pending | Pending |
| ItemRefTooltip from a chat link | Pending | Pending |
| Supported shopping comparisons | Pending | Pending |

Press and release each Shift key, overlap both, then toggle quickly. Stock precedes recipe details and both disappear on final release. Compare price, heading, native lines, anchoring, owner and skin before and after. Confirm one refresh per effective change, no duplicate sections and no cross-item details after rapid changes. Record any unavailable safe redraw path separately. Do not simulate mouse entry or clear unrelated lines.

## #39 · Drawing beneath counts

Require minor 11 before passing options. Older Lua functions may silently ignore extra arguments. Retain the proven host renderer on older providers. Use the same public method for previews and live icons.

```lua
local ui = ns.LTTProvider(11, "NewIconOverlay")
if not ui then return end
local anchor = textHost or button.icon or button.Icon or button
local mark, reason = ui.NewIconOverlay(anchor, {
    parent = textHost or button,
    tintLayer = textHost and "BACKGROUND" or "ARTWORK",
    tintSublevel = 1,
})
if not mark then return nil, reason end
mark.Update({color={1,.75,0}, opacity=.15, blend="ADD"})
```

The first argument anchors all regions. The optional parent owns them and their pool. Use the default drawing parent when the anchor is already on the correct frame. Supported tint layers are BACKGROUND, BORDER, ARTWORK and OVERLAY. Sublevels are integers from −8 through 7. Defaults remain OVERLAY/1. The tint alone changes depth. Badge, border, count and source texture stay independent. Attach once per owner and target. Clear before recycling or hiding the anchor, release before changing parents, and bind again when needed. On a combat refusal wait for PLAYER_REGEN_ENABLED and recheck the current item and settings. The library never queues an old item decision.

KeepThat chooses the button, icon or text host in its own integration. Blizzard, Baganator and Bagnon use the ordinary path. EllesmereUI supplies the separate text host. Do not infer a bag implementation from frame names in LTT. The [consumer fixture](../tests/consumers/test_hosts.lua) runs pinned KeepThat registration and paint code against simulated provider APIs, buttons and hooks. It substitutes a test renderer at the Overlay.Apply boundary. This exercises the proposed integration without changing KeepThat or loading third-party addons.

## Protection before price · #53

[UX-3](UX-CONTRACT.md#ux-3--protection-before-price) · [Working example](../samples/ItemAdvice.lua) · [Both orders](../tests/release/test_items.lua) · [Real integration flag](../tests/communications/test_protected.lua)

Use one section per owner and fact. KT’s materials section at priority 10 states “Keep · Blacksmithing”. ST’s market section at 20 states “Excluded from sale” only when its active integration confirms the mark. Shift adds stock, unknown bank information or an eligible stack’s price basis and age. Protection and exclusions remain visible without Shift. The Items page repeats essential information outside the tooltip.

| Material state | ST response |
| --- | --- |
| Eligible, current quote | Show the estimate for the stack. Keep cost, proceeds and quote age available. |
| Integration off | Explain how to review Settings. Avoid an inferred verdict. |
| Missing provider or unknown answer | Withdraw both exclusion and sale advice, even when the last snapshot included a verdict. |
| Unavailable or stale quote | State the uncertainty. Never promote it to an actionable price. |

Removing a presentation section and losing the protection check are independent events. Read prepared facts only. On item change or provider loss invalidate cached authority and rebuild on the owning surface. Never clear someone else's tooltip. Recheck the current slot, protection, scope and permission before staging. Ordering alone cannot prevent a transaction.

In `/lttux` open Items and compare all four states. On the native sample hover the stack, hold and release Shift, change the item and leave the page. Check the stack count, item link and return to normal behavior. The fallback shows changes on the next native rebuild. Native placement, actual provider tint layers and comparison redraw remain separate checks under #39 and #40.

## #40 · Refresh stationary tooltips

Use the shared registry for all native contributions. Keep the current host refresh on older providers. When opting in, remove the duplicate host modifier listener. The original Attach method remains available without modifier handling.

```lua
local ui = ns.LTTProvider(11, "NewTooltipSections")
local tips = ui and ui.ItemTooltips
if not tips or not tips.AttachWithShift then return end
local remove = tips.Register("KeepThat", "stock", 10, function(id)
    if id == 12360 then
        return {heading="KeepThat", rows={
            {label="Stock", value="12", shift=true},
            {label="Recipe", value="Arcanite Reaper", shift=true},
        }}
    end
end)
local detach, why = tips.AttachWithShift(GameTooltip, refreshOwnedItem)
if not detach then remove() return nil, why end
-- On disable call detach() and remove().
```

Attach separately to each supported item link and shopping tooltip. A single event listener samples the effective Shift state across both keys. It stops on the final detach. A main tooltip refresh can already rebuild comparisons. Each affected tooltip requests a single redraw, regardless of the number of attached owners.

Native RefreshData with usable data takes priority, followed by UpdateTooltip. An optional fallback receives (tooltip, itemID, shiftDown). It must verify owner and item context before requesting a safe, full redraw. Return false to decline and let the next owner try. Do not clear foreign lines, simulate OnEnter, or repurpose a foreign tooltip with SetHyperlink. The [review example](../samples/SharedCheck.lua) sets its own hyperlink only while the sample owns the frame.

A safe redraw must trigger the normal native clear and item callbacks. When unavailable, the existing content stays until a native rebuild. Old replies are invalidated. Compare with KeepThat’s current adapter on each supported surface before removing its fallback. Record any unsupported item context in #40.

## Quick review

Run /lttcheck with the CI addon enabled. On Overlays, try all four intensities and recycle twice. On Tooltips, hold the pointer over Arcanite Bar and press and release Shift. Expect Stock and Recipe together and a single SellThat price throughout. The review uses synthetic marks and stock data. It does not modify the installed bag addons.
