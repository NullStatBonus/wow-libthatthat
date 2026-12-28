# Put Close on an addon header

[Issue #88](https://github.com/NullStatBonus/wow-libthatthat/issues/88) · [UX-9](UX-CONTRACT.md#ux-9--readability-and-input) · [Interactive comparison](foundation/style.html#check/compare)

Use `NewCloseButton` on a frame your addon owns. LTT windows already include Close. The default slate button has a bronze border and an ivory ×. Hover turns the background crimson and shows the client’s localized `CLOSE` tooltip.

## Add it beside Collapse

Pass a callback that dismisses only this view. Use the returned button as a layout anchor. This example leaves a four-unit gap between targets.

```lua
local function hideChecklist()
    card:Hide()
end

local lib = ns.LTTProvider and ns.LTTProvider(17, "NewCloseButton")
local close
if lib then
    close = assert(lib.NewCloseButton(card, {onClose=hideChecklist}))
else
    -- Keep the existing native path on older or partial providers.
    close = CreateFrame("Button", nil, card, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", card, "TOPRIGHT", -4, -4)
    close:SetScript("OnClick", hideChecklist)
end

collapse:ClearAllPoints()
collapse:SetPoint("RIGHT", close, "LEFT", -4, 0)
```

Construct once per header. The slate button is 24 × 24. Set `closeStyle="glyph"` to draw the shared close glyph with lines, or `closeStyle="blizzard"` to use the client’s `UIPanelCloseButton` instead (its size varies by client). The choice applies only to this instance. The same option works on `NewWindow`, `NewSettingsWindow`, `NewCompanionWindow`, `NewCopyWindow` and the collection inspector via the browser source. Omit the option or use `"slate"` for the default.

Anchor to the button instead of assuming a width. For an ordinary window omit `inset`. It defaults to 4 units inward from the top and right edges. Zero aligns the corners. Negative values move up and right.

## Ownership

- `lib.NewCloseButton(parent, options)` returns the button. An unknown close style, a missing frame, `UIParent`, missing or invalid `options.onClose`, or a nonfinite or nonnumeric `inset` returns `nil, "close"` before construction.
- One click calls `onClose()` once. The callback decides whether to hide the frame. Keep run state, verdicts, protected actions and Escape handling in the host.
- Leave, button hide and parent hide dismiss only a tooltip owned by this button. The parent hide hook preserves existing handlers. Keep the button with its original parent.

## Verify

[Simulated checks](../tests/ct/test_close.lua) cover invalid inputs, adjacent controls, callback counts, tooltip ownership and host Escape handling. On both live clients check the full and collapsed checklist, Categories and picker at 75% and 100%. Click each target near its shared edge. Verify that the intended view closes, the active run stays available and the protected Run control retains its original behavior.
