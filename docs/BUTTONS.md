# Button styles and copy windows

[Issue #69](https://github.com/NullStatBonus/wow-libthatthat/issues/69) · [Player contract](UX-CONTRACT.md) · [Integration checklist](ADOPTION.md#contract-v1-in-each-integration) · [Native snapshots](#native-snapshots)

**Raised Steel is the default for labeled commands.** KeepThat, SellThat, Closest Vendor, Don’t Do That and CheckThat should omit the option. No player setting or SavedVariables migration is required. Existing LTT calls get the new presentation when constructed with active minor 14. Previously opened windows keep their original implementation.

The owner reviewed all three designs against black and charcoal backgrounds, including SellThat’s five log actions, copy previews, KeepThat exports and Profiles. The letter is a review label. Use the lowercase value in Lua.

| Design | `buttonStyle` | Contract role | Idle treatment |
| --- | --- | --- | --- |
| A · Gold Outline | `"outline"` | `command.subtle` | Cream label, dark face and gold edge |
| B · Raised Steel | `"steel"` | `command.standard` | Cream label, raised slate face and brighter upper edge |
| C · Burnished Gold | `"gold"` | `command.prominent` | Dark label, gold face and pale rim |

## Author choice

Use a local constant across independently created windows. Check the active provider through the generated namespace at construction time. A shared LibStub instance serves multiple addons. Avoid changing its methods or putting a style on UIParent.

```lua
local style = "outline"
local lib, reason = ns.LTTProvider(14, "SetButtonStyle", "NewWindow", "NewCopyWindow")
if not lib then return nil, reason end

local report = assert(lib.NewWindow({
    title = L["Report"], buttonStyle = style, render = renderReport,
    actions = {{title = L["Refresh"], run = refreshReport}},
}))
local copy = assert(lib.NewCopyWindow(gui, {buttonStyle = style}))
```

- `NewWindow`, `NewSettingsWindow`, `NewCompanionWindow`, `NewControl` and `NewFieldRow` accept `buttonStyle` on their options table. `NewCopyWindow(gui)` keeps the existing call and accepts an optional second options table.
- For other controls inside your own frame, call `lib.SetButtonStyle(root, style)` before creating them. Commands use the closest styled ancestor. Pass nil to remove that root’s override for future controls. Existing controls keep their original appearance. Invalid styles return nil and `"buttonStyle"`. Do not bind a shared Blizzard parent.
- Check the actual method at use time. Keep safe fallbacks with older or missing libraries. An existing minor 12 chat or logging call can keep its lower capability requirement.
- Labeled commands have an idle boundary, hover, pressed and disabled feedback. Lists, informational cards and navigation keep their selection marks. Test a narrow log with two rows of actions. Changing width must leave the status and scrollable report reachable.

## Icon-only commands

Use `kind="icon"` for a familiar symbol with a localized tooltip. In minor 17 the icon has no background or rim by default. Hover and press show a short gold line below it. Keyboard focus shows a cyan line above it.

```lua
local settings = assert(lib.NewControl(toolbar, {
    kind = "icon", icon = 136243, title = L["Settings"],
    width = 28, run = openSettings,
}))
settings.frame:SetPoint("RIGHT")
```

The glyph is 20 units square. The default hit area is 32 by 28. Pass `width` at creation to choose another width of at least 24 units. A later refresh can shrink the target to fit available space. Set `outline=true` to restore the styled button face and focus ring. A bare icon follows the icon channel of `SetOpacity`. Fill and edge values cannot add a background or border to it. A labeled `kind="button"` with an icon retains its normal styling.

## Secondary actions

Use this on minor 17 for actions like Filter, Pin or Cancel when a more important action is nearby. The [comparison](foundation/style.html#check/compare) shows the approved Recessed treatment beside a raised command. Use [NewCloseButton](CLOSE.md) for Close in your own header. A standard LTT window already has one.

```lua
local filter = assert(lib.NewControl(parent, {
    kind="dropdown", emphasis="secondary", align="right", indicator=true,
    title=L.Categories, choices=categories, get=currentCategory, set=chooseCategory,
    format=function(labels) return labels[1] or L.Categories end,
}))
filter.frame:SetPoint("TOPRIGHT")
filter.Refresh(180)
```

- Use `emphasis="quiet"` on a button for a text action without a persistent face. Set `indicator=true` for a menu hint. The host supplies the menu behavior. Use a three-component RGB `accent` to add a passive mark alongside the label. Keep the meaning in text.
- Apply `emphasis="secondary"` on a button, dropdown or multi-select trigger. Omit it to inherit the regular palette. A `NewWindow` footer action can use secondary emphasis or `primary=true`. Keep one primary action. A footer that explicitly sets `primary=true` still uses the existing gold treatment.
- Set `align` to `"left"`, `"center"` or `"right"`. Omit it to keep existing alignment. Set `indicator=false` on a menu trigger to remove the arrow and reclaim label width. Give every command an identifying localized label. The whole rectangle stays clickable.
- Request keyboard focus only after deliberate player input. A blocked secondary trigger returns `nil, reason`. Enter or Space opens its menu with focus on the selected choice. Up and Down wrap. Escape returns focus to the launcher if still available. A menu opened by pointer closes without taking keyboard focus. Repeating a click closes it.
- Use `SetText` and `Resize` on a button, `format(labels)` on menu triggers and `Refresh(width)` after binding changes. Return a complete localized label. The host owns values, permissions and callbacks.

## Independent opacity

```lua
-- Apply a transparent fill, 75% text, full icons and a 50% edge.
if filter.SetOpacity then
    assert(filter.SetOpacity(0, .75, 1, .5))
end
```

Require the method on the **active controller**. Pass fill, text, icon and optional edge in the range 0–1. Omit the edge to follow the fill on an existing border. An explicit edge can also draw a rim on an otherwise flat row. Invalid input returns `nil, "opacity"` and preserves the previous values. `SetOpacity()` releases the override. Apply once to each owner. Never dim the parent or walk child regions.

| Controller | What changes |
| --- | --- |
| `NewControl` for button, icon, row, dropdown, multi, segments, tabs, radio, disclosure and toggle | Face, edge, label and icon. Detached menus follow their trigger. The disclosure arrow follows the label. Focus, selection and transient press cues remain distinct. |
| `NewActionMenu` | Panel, visible and reused rows and section text. Hidden text dismisses the menu. |
| `NewSummaryCard` | Title, amount, detail, optional icon, fill and edge. Sparkline opacity stays with `Render`. A visible icon can identify a source when text is hidden. |
| `NewProgress` | Fill and track follow background, label follows text. Reset resumes the latest opacity supplied to `Render`. Unknown totals stay hidden. |
| `NewMultiline` in history mode | Panel, edge and editor text. When hidden, the editor releases focus and the scroll area yields the wheel. Reset resumes the existing `textAlpha` callback. |

On a plain `NewPanel`, use the returned targets with `lib.ApplySurface(surface, fill, text, icon, edge)`. Supplying only the first three levels keeps the previous contract. Data text, controls and charts inside the panel still need their own individual assignment. A zero-text action without a visible identifying icon cannot take focus or dispatch. Keep opacity controls visible outside the affected area so players can recover.

## Action states

The 1.0.14 review selected **A for interaction states**. The 1.0.13 palette remains **B, Raised Steel**. Use the API names in code. All five addons keep Steel. No global theme switch is needed.

- Focus uses an ice-blue perimeter over a dark keyline. Hover on Steel is cool and pressing darkens the face. A selection mark continues to identify the selected item while focus moves.
- A disabled command has a solid slate face and legible light text. Give `NewControl` buttons a localized `SetDisabled(reason)` and clear it with `SetDisabled(nil)`. Keep important blockers visible in the status or summary as well. Do not dim a parent or reskin the underlying frame.
- Use `NewStatus(parent).Render(width, kind, prefix, text, caption, callback)`. Supply localized words even in color. The stripe uses sky blue for `info`, orange for `warning`, rose for `error` and green for `success`. Keep selection gold distinct. No sound or color is needed to interpret the text.

A window may offer one recommended, reversible next step. Omit `primary` on ordinary actions. Never infer it from action order or translated labels. Leave Clear, Reset, purchases and confirmations unaccented. If every command is gold, an inset stripe still identifies the primary.

```lua
local lib, reason = ns.LTTProvider(14, "NewWindow")
if not lib then return nil, reason end
local report = assert(lib.NewWindow({
    title = L["Report"], render = renderReport,
    actions = {
        {title = L["Refresh"], run = refreshReport},
        {title = L["Review"], primary = true, run = reviewSnapshot},
    },
}))
report.Open()
```

`primary` accepts a boolean. Multiple true values or a non-boolean return `nil, "primary"`. The flag changes appearance only. A host may deliberately call `report.FocusAction(2)` from its navigation path after opening. Use the one-based index in the original action list. An unavailable action returns `nil, "focus"`. Avoid automatic focus on open. Arrows skip unavailable actions. Enter or Space invokes the focused command once and ends focus. Escape leaves focus, then closes the window. `report.BlurAction()` leaves focus explicitly. Menus, confirmations and other foreground windows clear it. Confirmation highlights the safe exit without binding Enter to acceptance.

Keep the host’s current filter, selection, scroll position and validation. When returning from details, reveal the selected item and its current price or warning before restoring focus. Use the host's existing navigation. No new global key binding is required.

### Review and native checks

The owner, agy and the independent reviewer selected A using [UX-9](UX-CONTRACT.md). The gold underline blended into Burnished Gold. Side rails crowded short controls. The working browser comparison covered five tasks, three designs, three layouts and four label sets, including German, Russian and Chinese. Task copy was English. The revised narrow example kept the price visible on return and stopped splitting words unnecessarily. [Client simulations](../tests/ace/test_states.lua) exercise focus, colors, disabled state, layout and input isolation.

On Era and Forever, test both backgrounds, all author palettes, grayscale, narrow and wide layouts, and UI scales of 75% and 100%. Verify the ring survives clipping, hover and pressed states differ, and the localized reason remains readable. Type into a search box with a report open. Cover it with a confirmation or another addon. Escape should dismiss only the intended layer. Reopen and repeat in the opposite load order. Check the host’s own actions and tab order with native input. Record client builds, language and results separately.

## Native snapshots

Minor 17 can open a read-only report directly. Keep one controller per purpose. Choose the size with the first kind, compact for `quick` and larger for `diagnostics` or `export`. Localize the title, optional action and hint. Allowlist fields in the host before handing LTT the report.

```lua
local report, why = lib.NewCopyWindow(nil, {
    native=true, selectTitle=L["Select all"], closed=onReportClosed,
})
if not report then return nil, why end
return report.Show("diagnostics", L.Diagnostics, safeText, L["Select and copy"])
```

`Show` selects the snapshot. `quick` accepts one line and closes on Enter. Escape or `Close()` clears the editor, notifies the optional `closed` callback once and restores the previous visible editor unless another editor took focus. `Close()` is idempotent. Failed notification returns `nil, "closed"` after cleanup. Use `IsOpen()` and `SelectAll()` without inspecting private frames. `NewMultiline` supports live history and editable paste. See the [combined import example](../samples/ImportCheck.lua).

## Ace boundaries

The stock outer Ace frame caused the jump from SellThat Log to Visible events and Support summary. The private copy container uses the shared panel, heading, close control and action styles. AceGUI still owns the pooled editor and its native scrolling. An adapter exposing only Create and Release retains its own frame path.

The compact Settings picker uses LTT. Embedded Ace execute buttons borrow the host presentation while the pane owns them. Legacy Ace fields retain their original bindings. Only the shared LTT Profiles page presents profile decisions. Release restores the original button labels and hides the temporary decoration. A direct AceGUI frame, standalone AceConfigDialog, Blizzard category, secure button or unrelated third-party widget keeps its own presentation.

| Host | Check after embedding | Work that remains in the host |
| --- | --- | --- |
| [SellThat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) | `UI/LogWindow.lua` → `LW.Copy` already calls the helper. Test Visible events and Support summary separately. | Keep filters, redaction, snapshot source, native fallback and irreversible clear policy. |
| [KeepThat #82](https://github.com/NullStatBonus/wow-keepthat/issues/82) | `Debug/Export.lua` → `Export.Show` already uses the helper. Check export and quick copy, plus compact Profiles. | Keep the existing fallback for failed or missing helpers and the current profile rules. |
| [Closest Vendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) | Route the read-only report in `Report.lua` through the shared helper. | Move the standalone options opener to shared Settings. Preserve character scope, Blizzard launchers and elapsed clocks. |
| [Don’t Do That #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) | Replace direct report construction in `Debug/Export.lua` on the supported path. | Use shared Settings for the addon window. Retain the guard, native protected choices and host-owned privacy rules. |
| [CheckThat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817) | Use the helper for read-only exports and shared Settings for addon pages. | Keep import editable with its own plan selector and validation. The offline runner remains independent of LTT. |

## Verification

[Real Ace tests](../tests/ace/test_actions.lua) cover independent windows, interrupted edits, old callbacks, pooled reuse, compact navigation, action layout and an ordinary Ace button outside the pane. [Rollback](../tests/rollback/test_profiles.lua) preserves existing profiles. Use the [contract evidence procedure](UX-CONTRACT.md#how-to-verify-adoption) for each host.

On Classic Era and WoW Forever, open a filtered log at narrow width and low UI scale. Check the title, copy hint, readable idle buttons and full scrolling region. Open a snapshot, allow another event, manually select part of the text and copy to a local editor. Verify exact Unicode and line breaks. Escape should leave the log and its filter intact. Test simultaneous owners and a quick copy closed by Enter. Check one compact Profiles page and an unrelated Ace window for style leakage. Record these native results separately from simulations.

## Overlapping windows

[Issue #71](https://github.com/NullStatBonus/wow-libthatthat/issues/71) applies to the original minor 13 build at `2f13487`. Replace any copies of that build, including test addons, before mixed testing. Check the packaged [SHA-256](../SHA256SUMS). LibStub keeps the first copy at the same minor. A version display of 13 alone cannot distinguish these builds.

Keep the existing constructors. LTT handles layering, focus and wheel boundaries. Avoid setting strata, raising individual controls or adding an input shield in the host.

1. Test Classic Era and WoW Forever at 100% and 75% scale. Open `/st settings about`, then `/st log`. Search for `login`, scroll down, and drag Log left and down so its close icon sits behind a centered preview.
2. Open Support summary. Inspect the covered Log close icon, scroll arrows and Settings navigation. Select text and click and scroll over those locations. Only the foreground preview should respond. Confirm the copy in a local editor.
3. Press Escape and verify Log retains the filter and scroll position. Repeat with Visible events. Click an exposed control on the other window, drag and refocus. The entire window should come forward. Escape must reach the active window.
4. Open a KeepThat export alongside the SellThat preview. Close in both orders, reopen with changed text and check independent selection and contents. Verify any confirmation stays above its owner and cancel without clearing data.

Record client build, scale, package pins, load order, painting and input separately. The [real Ace regression tests](../tests/ace/test_stacking.lua) exercise simulated levels and targeting. Native drawing and clipboard behavior require a game client.
