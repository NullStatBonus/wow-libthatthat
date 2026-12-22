# Reports inside a game window

[Practice addon](../samples/BoundaryCheck.lua) · [Two-client checks](../tests/release/test_boundary_check.lua) · [Merchant companion](REPORT-COMPANIONS.md)

Run `/lttboundary` in the practice build. The three exercises use fictional data. No Auction House visit, transaction, real log or saved checklist is required.

## Keep outcomes readable

In [Checklist](foundation/report.html#checklist/a), choose **Hide fill**, **Unknown total**, **Advance**, **Cancel** and **Resume**. The count stays at eight through cancellation and resume. **Show total** restores the denominator. **Show fill** restores the bars. Advance to twelve, then restart to see all steps pending.

Use `NewProgress(parent)` for each fraction. Call `Render(width, label, checked, total, opacity)` on layout and `Update(label, checked, total)` for changes between layouts. Supply a short localized label with the state and count. Pass `nil` for an unknown total to hide the track and fill. Setting opacity to zero leaves the label visible. The host owns progress, cancellation and resumption.

The browser comparison scales each colored segment to its count. The Lua example uses a labelled table of `NewControl` segments beneath each category. Pass, Review, Skipped and Pending remain legible even at zero. Each row accounts for four checks. Select a count for the category and outcome. With Checklist open, use `/lttboundary 1` to focus Inventory, `/lttboundary 2` for Vendor prices or `/lttboundary 3` for Pickup warnings. Use the arrow keys and Enter. Inspecting a count never records a verdict.

## Attach the same report

In [Auctions](foundation/report.html#auction/auto), dismiss the reminder, switch to Browse and drag **S** on the simulated minimap. Dragging leaves Browse active. Click **S** to reopen the report. **Change host** moves it to the second parent. Resize and switch to Finance. The scroll extent follows the measured report height. Close the sample Auction House and reopen it. The reminder returns once per visit. **Refresh sample** only increments a counter.

Keep the real tab, minimap anchor, bag attachment and action dispatch in the host. Mount one report in a `NewPanel` and request outer layout whenever its contents change. Use `NewStatus`, `NewControl` and `NewCloseButton` for the reminder. On leaving a tab, stop any active drag, release owned tooltips and focus, hide the mount, clear its anchors and return it to a neutral parent. Keep dismissal state until the visit ends. Check native drag, clipping, close buttons and chat focus in both live clients.

## Recover within the current window

In [Recovery](foundation/report.html#recovery/a), type a local note. Try **Remove helper** and **Older provider** independently. Read the sample redacted history, return to the draft and retry. Both faults are simulated inside the example. Neither changes LibStub. Keep retry in the same window with `NewStatus` and expose only already-redacted text to `NewMultiline` in history mode. When the library itself is absent, the host needs a safe way to report the failure without constructing another settings UI.

### SellThat trace for [UX33](../tests/foundation/evidence/audit.md#33--st--old-settings-and-log-windows)

The baseline is SellThat `68b862bf` with [embedded minor 16][pin]. These source links require repository access. Tests ran manually on a disposable archive with the embedded Lua checksum verified. No consumer checkout is required in library CI.

**Potential removal.** Both [Era][era] and [Forever][forever] load `UI/SettingsPane.lua` before `UI/Settings.lua`. Loading exports [the pane constructor][pane]. A runtime search found no external call to it. The vendor and auction flags control page content at `Settings.lua` lines 742 and 1423. Appearance uses [the separate preview][preview]. Wrapping `SettingsPane.New` with a counter before login recorded zero calls on both clients through Home, Vendors, Auctions, Appearance, Profiles and the log with both flags off and then on. Repeat the check at migration time before removing the pane and both manifest entries.

**Executed fallbacks.** [Settings routing][route] calls `Settings.Open`. On first open, [the shared builder][builder] checks minor 7, integration links, field rows and a valid settings constructor. Profile support separately checks [minor 16][profiles]. [The open path][open] reuses a cached frame. With the constructor throwing, both clients showed the old settings frame and kept it after restoring the helper and reopening. Check the visible frame and `S.shared`, since the return string alone cannot distinguish these paths.

[Log routing][logroute] dispatches through [the logger or direct open][command]. [Window selection][log] also checks changing factories and minor. Advertising minor 6 in a fresh fixture selected both native windows. Removing `NewWindow` alone selected native log. Within a shared window, [history][history] uses a native editor with minor 14 or a missing or incomplete minor 15 helper. Search and [copy preview][copy] have separate fallback paths. Retest those when migrating.

Four host regression cases cover [settings fallback][settingsTest], [history fallback][historyTest] and [both log windows][logTest]. Three fresh probes per client covered the baseline, throwing settings constructor and older minor. Strict CheckThat simulations passed with partial confidence from nil reads. Live game validation remains open.

[pin]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/Libs/LibThatThat-1.0/Versions.lua#L3
[era]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/SellThat_Vanilla.toc#L78-L86
[forever]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/SellThat_Camelot.toc#L78-L86
[pane]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/SettingsPane.lua#L7-L43
[preview]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Settings.lua#L1217-L1227
[route]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/Core/Slash.lua#L51-L58
[builder]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Settings.lua#L1750-L1813
[profiles]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Settings.lua#L935-L938
[open]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/Settings.lua#L1894-L1926
[logroute]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/Core/Slash.lua#L295-L298
[command]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/LogWindow.lua#L231-L242
[log]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/LogWindow.lua#L344-L363
[history]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/LogWindow.lua#L279-L310
[copy]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/SellThat/UI/LogWindow.lua#L155-L174
[settingsTest]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/tests/ct/test_settings_draft.lua#L198
[historyTest]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/tests/ct/test_libraries.lua#L364
[logTest]: https://github.com/NullStatBonus/wow-sellthat/blob/68b862bf4f3f8de73fc478f60050bda2aa16492b/tests/ct/test_ltt_runtime.lua#L403
