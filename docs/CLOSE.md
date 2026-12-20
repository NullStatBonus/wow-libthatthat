# Put Close on an addon header

[Issue #88](https://github.com/NullStatBonus/wow-libthatthat/issues/88) · [UX-9](UX-CONTRACT.md#ux-9--readability-and-input) · [Interactive comparison](foundation/style.html#check/compare)

Use `NewCloseButton` on a frame your addon owns. LTT windows already include Close. The control uses Blizzard’s `UIPanelCloseButton` and the client’s localized `CLOSE` tooltip.

## Add it beside Collapse

Pass a callback that dismisses only this view. Use the returned button as a layout anchor. This example keeps the compact header’s three-unit overhang and leaves a four-unit gap between targets.

```lua
local function hideChecklist()
    card:Hide()
end

local lib = ns.LTTProvider and ns.LTTProvider(17, "NewCloseButton")
local close
if lib then
    close = assert(lib.NewCloseButton(card, {onClose=hideChecklist, inset=-3}))
else
    -- Keep the existing native path on older or partial providers.
    close = CreateFrame("Button", nil, card, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", card, "TOPRIGHT", 3, 3)
    close:SetScript("OnClick", hideChecklist)
end

collapse:ClearAllPoints()
collapse:SetPoint("RIGHT", close, "LEFT", -4, 0)
```

Construct once per header. The native size varies by client. Anchor to the button instead of assuming a width. For an ordinary window omit `inset`. It defaults to 4 units inward from the top and right edges. Zero aligns the corners. Negative values move up and right.

## Ownership

- `lib.NewCloseButton(parent, options)` returns the native button. A missing frame, `UIParent`, missing or invalid `options.onClose`, or a nonfinite or nonnumeric `inset` returns `nil, "close"` before construction.
- One click calls `onClose()` once. The callback decides whether to hide the frame. Keep run state, verdicts, protected actions and Escape handling in the host.
- Leave, button hide and parent hide dismiss only a tooltip owned by this button. The parent hide hook preserves existing handlers. Keep the button with its original parent.

## Verify

[Simulated checks](../tests/ct/test_close.lua) cover invalid inputs, adjacent controls, callback counts, tooltip ownership and host Escape handling. On both live clients check the full and collapsed checklist, Categories and picker at 75% and 100%. Click each target near its shared edge. Verify that the intended view closes, the active run stays available and the protected Run control retains its original behavior.
