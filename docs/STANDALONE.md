# Standalone widgets · LibThatThat 1.0.9

Use each component under the host frame of your choice. No settings page, window, Ace module, shared screen structure or database is required. The host supplies localized strings, validates business actions and owns navigation and state.

[Interactive Lua gallery and Finance toolbar](../samples/Integration.lua) · [Settings widgets](WIDGETS.md) · [Packaging](INTEGRATION.md)

## Mount one widget

Load after LibStub and the embedded Lua. Check the active winner when opening the surface. Keep the old renderer available if any method needed by that surface is missing. Use dot calls on controllers. Construct once per slot, anchor `frame` yourself and repaint from your model. Widths and heights use frame coordinates.

```lua
local lib, minor = LibStub:GetLibrary("LibThatThat-1.0", true)
if not lib or minor < 7 or not lib.NewControl then return openExistingToolbar() end
local source = assert(lib.NewControl(toolbar, {
    kind="segments", width=320,
    choices={{id="both",title=L.Both}, {id="v",title=L.Vendors}, {id="a",title=L.Auctions}},
    get=function() return view.channel end,
    set=function(id) view:SelectChannel(id) end,
}))
source.frame:SetPoint("LEFT")
-- Called by the host after a resize or an external model change.
local height = source.Refresh(availableWidth)
```

To try the gallery in a development addon, load samples/Integration.lua in that addon's namespace and call `local demo = assert(ns.financeExample(parent))` once on a visible, sized frame. Call `demo.Refresh(width)` initially and on resize. Allow at least 320 by 400. Toggle a source twice, change period, open a day, go Back, switch to Daily and click a row sparkline. Uses synthetic data only. Exclude the sample from production packages.

## NewControl(parent, options)

Pass the available width to `Refresh(width)` and use the returned height. In minor 17 dropdowns and multi-select triggers stop at 228 units. Buttons fit their captions within the same limit. Read `control.frame:GetWidth()` before placing the next control. For fixed geometry such as a sortable table header, `Resize(width,height)` still assigns exact dimensions. Use a row for full-width list interaction.

Minor 17 adds [secondary button and menu styling](BUTTONS.md#secondary-actions) and [independent opacity](BUTTONS.md#independent-opacity). Use the public methods on each owner. Earlier versions keep their standard styling.

Use `kind` below. Read through get and commit through set. Programmatic changes update the host value followed by Refresh(width), which reads without dispatching a change. Pass disabled() returning a reason or nil and optional scope() returning an identity token. Use tip for help. Controls return nil and a reason for invalid configurations. Refresh returns the measured height. Clear hides the control and clears anchors. Re-anchor, show and refresh for reuse with the same bindings.

| kind | Options and interaction |
| --- | --- |
| button, icon, row | title, optional icon texture and tip, run(id), optional selected() boolean. Supply localized help. [Icon-only commands](BUTTONS.md#icon-only-commands) require an icon texture and start bare in minor 17. Set `outline=true` for a styled button face. |
| toggle, disclosure | title, get() boolean and set(boolean). The host decides which content opens. |
| check | Standard native checkbox. Position any label in the host. |
| segments, tabs, radio | choices with unique string id, title and optional disabledReason. Read and set an ID. Groups wrap at minWidth (default 94). |
| dropdown, multi | Same choices. Click the trigger again to close without changing the selection. For multi, get(id) returns a boolean and set(id,checked) updates only that option. Optional format(selectedTitles) supplies the compact caption. Assign a fresh choices array and refresh when options change. |
| text, number, money | Enter or Tab submits, Escape discards. Commit() validates the current draft. Discard() rereads the host. Refresh preserves an unfinished same-scope draft. Use number with min, max, integer and optional unit. Money takes whole copper, with three independent labeled boxes and no automatic carry. |
| search | Live text by default. Set live=false for explicit commit. The clear button submits an empty string. |
| stepper | Numeric input with decrement and increment, bounds and step (default 1). |
| range | Native slider with min, max, optional step and unit. |
| color | RGB array of three values in 0–1. Supply pick(rgb,accept) to open the host's picker and call accept only on acceptance. |

Button controllers provide SetText(text), GetText(), Resize(width,height) and SetDisabled(reason). Pass nil to restore availability. Money controls and settings rows show built-in coin icons beside localized denomination labels. Money controls expose Focus("gold"), Focus("silver") and Focus("copper"). Set `arrows=true` on a money control or field row for three equal boxes with independent up and down buttons. Arrow keys also step the focused field. Each step validates the full draft and calls the host setter once for a valid change. Gold stops at zero. Silver and copper stay within 0–99 without carrying or borrowing. Omit arrows for the previous layout. Range controls accept exact=true for typed entry.

For input fields use [the field validation contract](WIDGETS.md). No routine Reset buttons. Reserve room for inline errors and remeasure following controls after reflow. Minimum widths are 156 for money, 104 for stepper, 96 for range, 88 for color with `opacity=true`, 76 for search, 40 for check with `look="switch"`, and 36 for color. Allow another 56 for an input unit. Button and grouped controls support explicit Focus(index) outside combat. Arrows move the highlight, Enter or Space activates and Escape or Blur() releases keyboard focus. Reuse NewActionMenu for independent context commands. Its Open(anchor,entries,callback,width) returns the item ID through callback. Popups are screen-clamped and scroll long menus. Escape and arrow keys work outside combat.

## Charts and sparklines

```lua
local sources = {
    {id="v",title=L.Vendors,color={.42,.86,.75}},
    {id="a",title=L.Auctions,color={.74,.67,1}},
}
local chart = assert(lib.NewChart(plotParent, {
    kind="bars", series=sources, legend=true, visible=isSourceVisible,
    tick=formatDate, amount=formatMoney, tip=dayTooltip, gapTip=missingTooltip,
    select=openDay, disabled=disableReason, empty=L.NoHistory,
}))
chart.frame:SetPoint("TOPLEFT")
chart.Render({
    {id=1, values={v=12000,a=-4500}},
    {id=2, values={v=0,a=0}},
    {id=3, values={}},
    {id=4, values={v=7000}},
}, width, 150, 1)
```

- Use kind bars, line or spark. Series order and color remain stable while visible(seriesID) filters them. Bars include zero. Use zero=true for signed lines. Optional legend and tick(id,row) labels are omitted in small plots. amount(value) formats scale labels. Hosts retain precise numbers and format tooltip text. Supply tip(id,row) and gapTip(id,row) returning strings. A full-height hit calls select(id,row) once for an observed key, including zero. A gap has no selection.
- Supply an ordered dense array. Use unique numeric or string IDs, finite numbers in values and one row per time bucket. Omit missing values, including carried prices. Empty values mark a missing bucket. Optional strictly increasing numeric time on every row controls horizontal spacing. joined=false breaks the line before that row. Use joined={v=false} for a per-series break. Pass explicit continuity for downsampled data. Use an empty bucket for an independently hoverable gap.
- Render(rows,width,height,opacity,guides) accepts opacity 0–1. At zero there are no marks or input targets. A fifth argument such as `{reference=12000,zone=9500,color={.3,.85,.5}}` draws a reference line and shaded threshold on the same scale. Compute these amounts in the host. Clear() hides pooled marks and releases hit data.
- A spark is always passive. Use it at 64 × 18 in a row and 60 × 22 in a summary. Use passive=true for other charts when input belongs to the parent. Render a line at merchant detail size for selectable prices. Rendering uses native lines with a texture fallback.
- **Fixed vs. changeable options:** `kind` (`"bars"`, `"line"`, `"spark"`) and `series` (series IDs and colors) are fixed when `NewChart` is created. Pass every series up front and use `visible(seriesID)` to hide or show series between renders. Create a second `NewChart` only when switching `kind` or changing the set of series IDs or colors. Every `Render(rows, width, height, opacity, guides)` call can change `rows`, dimensions, `opacity`, and `guides`, and runs all callbacks (`visible`, `selected`, `disabled`, `tick`, `amount`, `tip`, `gapTip`, `select`, `inspectGap`) fresh; `legend`, `zero`, `passive`, and `empty` are also read from the options table on each `Render`.
- ChartLayout(rows,series,width,height,zero,guides) returns bottom-left coordinates, bounds and the optional baseline. SampleSeries(rows,key,limit) is an optional single-series reducer for limits of at least four. It keeps endpoints and each bucket's minimum and maximum in order, preserves discontinuities and returns original row references. Use the original series for exact tables and hoverable missing buckets.

## Other independent views

| Constructor | Host contract |
| --- | --- |
| NewSummaryCard(parent, options) | Supply id, title, optional icon, tip, color, selected() returning the active ID and select(id). A second click returns nil to clear isolation. Render(width,amountText,secondaryText,rows,opacity) returns height. Card ID matches its spark series. |
| NewDataTable(parent, options) | columns contain unique id, title, optional positive weight and numeric=true for right alignment. Render(rows,width,height,totals,offset) accepts preformatted cells keyed by column ID, stable row.id, optional tip and disabledReason. Fixed headers and optional totals surround a scrolling pool. Supply select(id,row), selected(), optional empty text and bind(button,row,width,rowHeight) to reuse custom children such as a passive sparkline. Rebind or hide each child every time. Host owns sorting and which columns fit. |
| NewDrawer(parent, options) | Supply back text, render(body,width,key,view) returning extent, optional closed(key). Open(key,title,restoreFocus) overlays that parent. Close, Back or Escape dismisses it. Supply a function to restore focus. Keep the original view mounted to preserve filters and scroll. Refresh remeasures content. |
| NewScrollArea(parent) | Anchor frame and place children on body. Refresh(width,height,contentHeight,optionalOffset) clamps offset and reserves 28 pixels for the standard scrollbar. Nested tables and trackers scroll first. At either limit the enclosing LTT viewport takes the wheel. Drawers isolate their content. |
| NewScrollbar(parent, options) | Standalone vertical slider. Bind get and set to the host pixel offset. Refresh(viewportHeight,contentHeight) updates bounds without a callback. |

## SellThat coverage

The [minor 15 gallery](GALLERY.md) adds measured lists, sortable headers, delayed searches, persistent menus, inline history, paste previews and compact progress.

Reuse an existing host container wherever possible. The following mappings are independent migration options.

| Current responsibility | Available primitive | Stays in SellThat |
| --- | --- | --- |
| UI/Widgets.lua Button, Check, Dropdown, MultiDropdown | NewControl, NewActionMenu | Labels, permissions, all-items semantics and callbacks |
| UI/Widgets.lua List | NewList for measured rows, NewDataTable for uniform rows, Invalidate for visible updates | Row measurement, filtering, ordering, selection and which ID to reveal |
| Live log and scan status | NewMultiline in history mode, NewProgress | Retention, redaction, scan state, labels and cancellation |
| UI/Twin.lua comparison | segments, dropdown, NewSummaryCard, NewChart bars | Channel, date range, totals, tooltip content and navigation |
| UI/Report.lua detail, daily tables and row history | NewChart line or spark, NewDataTable, NewDrawer | Ledger grouping, retained scroll state, downsampling and drill-down decisions |
| UI/Merchant.lua | NewChart line with reference, existing NewCompanionWindow | Payout and threshold calculations, docking, eligibility and transactions |
| Settings and existing windows | NewFieldRow, NewSettingsWindow, NewWindow, NewStatus, NewConfirmation | Profiles, approved layout, validation and protected actions |

The gallery is one composition. Do not import its example data, tab order or workflow into SellThat. Each consumer still needs its own approved interactive browser review.
