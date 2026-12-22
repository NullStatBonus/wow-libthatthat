# Keep a useful way back

[Try the comparison](foundation/decision.html#recovery/a) · [Practice addon](../samples/RecoveryCheck.lua) · [Regression tests](../tests/release/test_recovery_check.lua) · [Pinned audit](../tests/foundation/evidence/audit.md#31--kt--debug-report-fallback)

Open `/lttrecovery`. Change the minimum-price draft to `14g`, then choose **Simulate failure**. Check that the editor loses focus and the draft remains readable. **Restore helper** prepares a retry. **Retry** reopens the same view without applying the price. Closing the practice window preserves this draft for the session.

Try **Missing helper**, **Render failed** and **Older provider** on each of the seven example routes. Two addons exercise the copy path. Select text in a report, try to change it, then press Escape. Only fictional, redacted information should appear. For the tracker, notice and preview, check for the pending step, 18s warning and unchanged Lakeshire waypoint. The practice controls never send chat, change a setting, play a sound or run a game action.

## Author checklist

1. Keep the draft, authorized owner, last redacted snapshot and outstanding warning in the addon. A profile change must never transfer private data to a new owner.
2. Before a request, check the active provider’s minor **and** the required methods. Protect construction and rendering. Handle a thrown error, a nil return or an incomplete controller. Treat failure as local to that route. Keep other usable pages available.
3. Release the failed view’s input and hide partial content. Use one `NewStatus` in the surviving shell. Explain what is still known and what the player can do. Never echo the exception, draft, raw report or imported text to chat.
4. Offer **Retry** only for presentation. Recheck the active provider and current owner, then reopen the same route. Redraw and resize must never repeat a failed attempt. A transaction, setting write, navigation change or verdict requires a fresh authorized action.

For an isolated report on minor 17, prefer `NewCopyWindow(nil, {native=true})`. Check the returned controller and protect `Show`. It owns selection and Escape. Keep one controller and close it on owner changes. In an existing window use `NewMultiline` with `mode="history"` and a getter for the redacted snapshot. The practice addon uses a modal on explicit copy and an inline reader for copy recovery. A history failure keeps the last redacted line in the original window.

## When the serving copy is older

The practice shell always uses the installed library. The condition selector simulates one route losing its helper. The following choices apply to a real host.

| Serving copy | Safe behavior |
| --- | --- |
| 17 with a partial helper | Keep the healthy window. If copy fails, allow inline selection. If history fails, preserve safe text in status. If neither reader works, explain how to retry without printing the report. Keep drafts isolated and pause unavailable actions. |
| 15–16 | Use a working `NewMultiline` history reader in the host. Leave native copy unavailable. Use the older tracker only with verified input behavior. Minor 16 can provide the standard Profiles page. |
| 14 | Keep a short redacted status in a healthy shell. Defer the selectable report and keyboard tracker. Preserve the current step, warning and route in the host. Suppress unavailable previews. |
| 1–13 or absent | Decline new presentation contracts. Use the existing host’s local command response for a fixed explanation and an update or reload instruction. Keep safe data available for a later attempt. Avoid acquiring another UI dependency during recovery. |

For every minor, keep existing profile data under the host’s control. Without the shared Profiles page, decline that route. Do not open AceConfigDialog or construct a replacement editor.

## Changes to verify during adoption

These are decisions against the [audited snapshots](../tests/foundation/evidence/audit.md). Re-audit current addon heads before removing any code. The linked consumer tests describe existing behavior. Some assertions will need to change.

| Audit | Pinned finding and required handoff |
| --- | --- |
| 31 · KeepThat | [Export tests](https://github.com/NullStatBonus/wow-keepthat/blob/ff82f02ed87fe5179e444e1621e856b6ea297157/tests/test_export.lua#L143-L158) expect manual AceGUI after loss of the copy method or creation failure. Replace those assertions with redacted access and successful retry. Use the [shared mark](DECISION-BAGS.md) for eligible slots. |
| 32 · Don’t Do That | [Export.Show](https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Debug/Export.lua#L261-L328) can open a manual Ace editor or pass the whole report to chat. Replace both with one local response. If the toast fails, retain the warning as plain text once. Keep preview and live delivery independent. |
| 33 · SellThat | The [two-manifest trace](REPORT-BOUNDARIES.md#sellthat-trace-for-ux33) found no caller for the old pane. The settings and log fallbacks still execute. Preserve drafts and confirmed sales through failure. Recheck the dormant file separately. |
| 34 · CheckThat | [Settings](https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/tests/test_options_ltt.lua#L290-L296) already reject legacy Profiles. Replace the ordinary Ace fallback and [legacy tracker](https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/tests/test_tracker_picker_ltt.lua#L107-L109). Pause the picker with the last known step. Separate read-only diagnostics from editable imports. |
| 35 · Closest Vendor | [Report.Show](https://github.com/NullStatBonus/wow-closestvendor/blob/cedde56fae6f4825c63caf68993bf44ff9ac5179/ClosestVendor/Report.lua#L45-L60) builds a local edit box after failure. Retire it and the older HUD and toast renderers. Preserve the active waypoint. A failed preview cannot initiate navigation. |
| 36 · Don’t Do That | A permanent exception is distinct from a single purchase. Show the consequence in a separate review. The [host records the exception before the purchase result](https://github.com/NullStatBonus/wow-dontdothat/blob/6a7bbba42ba2fd95a09db83867d27cc9ebe171c7/DontDoThat/Intercepts/ItemGuard.lua#L466-L480). Retain native purchase and reset authority. |
| 37 · Closest Vendor | Both destinations can be direct choices. Keep merchant purchases separate. Recheck request, merchant, price, quantity and stock before any purchase. Failure, dismissal and retry never buy. |
| 38 · SellThat | Keep the [auction attachment and launcher](REPORT-BOUNDARIES.md#attach-the-same-report) under host control. Detach and release input on Browse or Close. Keep the hardware-event action separate. |
| 39 · CheckThat | Follow the [secure card boundary](SECURE-CARD.md). No protected attributes or clicks from layout, focus, retry or practice. |
| 40 · Don’t Do That | Keep trainer filtering and interception attached to the Blizzard controls. A failed explanation must never enable, invoke or replace a protected action. |

The [recovery suite](../tests/release/test_recovery_check.lua) exercises all 21 route and fault pairs and two isolated helper failures. Separate simulations loaded the practice source alone with frozen minors 14, 15 and 16 on both clients. Those checks cover local fallback behavior. The versions below 14 are a conservative host policy. Actual addon adoption, native keyboard handoff and live client results remain separate checks.
