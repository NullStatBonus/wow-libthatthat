# A decision covers only what the player saw

[UX-1 and UX-2](UX-CONTRACT.md) · [Working sample host](../samples/Decisions.lua) · [CheckThat cases](../tests/release/test_decisions.lua) · [Host observations](COMMUNICATIONS.md#transaction-evidence)

## Merchant

In the disposable review addon type `/lttux`. Request three bundles. Choose Buy once. Until Confirm delivery, the submitted order is pending and spend is zero. Confirm delivery twice. One delivery costs exactly 5s. Review next, Cancel, then review the last one and press Escape. All three outcomes stay visible. No real endpoint is bound.

| Signal | Host responsibility |
| --- | --- |
| CV requests 600 arrows | Show the whole plan as 3 × 200 for 15s. Pass one subject, quantity, bundle price, permission and owner generation to the question. DDT owns a configured guard. Never open a competing prompt. |
| `NewConfirmation.Open` returns true | Associate this opening with one request. Revalidate in `canConfirm` and immediately before dispatch. Invalidate on merchant close, scope change or replacement. Returning to the same character does not revive an earlier opening. |
| `nil, "busy"` | Keep the visible question. Record the other request as deferred. Require a new explicit review with a new callback. Other errors leave the operation blocked until safely reviewed. |
| Cancel, Escape, owner hide | Consume the opening without buying or writing an exception. Ignore late callbacks including Cancel. Never retry a decline. |
| Approval | Consume once. Report submission separately from the observed result. Preserve pending observations across UI teardown. Never grant a new action from an observation. |
| Host needs secure input | Keep the game’s secure action and question. LTT may explain the outcome without simulating hardware input or granting permission. |

Try Review sale, then simulate one Bag update and one Payment in either order. Only the two observations for the same pending operation can confirm one stack. The next review quotes two remaining stacks for 28s. The simulation uses a constant unit price and one successful stack per request. Actual selection, freshness, protection checks, money attribution, expiry and settlement belong to ST. Query KT again before auction staging when protection is enabled. Unknown protection cannot grant permission.

## When a decision needs more than Yes and No

[Practice addon](../samples/DecisionCheck.lua) · [Both-client checks](../tests/release/test_decision_check.lua) · [Review both designs](foundation/decision.html#item/compare)

Run `/lttdecision item`. **Buy once** permits this attempt only. **Review exception** opens a separate question that names the item, character, immediate purchase and lasting effect. **Back** returns without granting permission. **Always allow** records the exception even if the sample purchase later fails. The host chooses the policy and must explain it before acceptance.

Run `/lttdecision route`. Cancel or replace the existing waypoint with one of two named destinations. Only the preferred destination gets primary emphasis. For a single destination use `/lttdecision single`. Test `quote`, `log`, `cvlog` and `settings` for the same two-action question with different hosts.

Use `NewWindow({decision=true, ...})` on minor 17 for these multi-action screens. Its footer actions have independent handlers. It shares one visible decision slot with `NewConfirmation`. Keep a request object in the host and capture its identity in every callback. Revalidate the subject and terms on activation. On Close, release or explicitly defer the request. To change steps, invalidate the old handlers, close the old window and check the next Open result. A normal window remains independent.

For either component, `nil, "busy"` means **blocked**. Explain who must finish first or offer Review next. Never coerce that outcome to purchase permission, report success or automatically show a second approval under a repeated click. On hidden, invalid or failed presentation, clear the host’s outstanding prompt and offer a safe retry. A failed initial Open need not call Cancel. Older embeds cannot coordinate across all copies. Preserve the existing safe gate until the active provider supports the requested behavior.

See also [trainer and notice lifetime](DECISION-NOTICES.md), [bag and tooltip ownership](DECISION-BAGS.md) and [recovery when a capability fails](DECISION-RECOVERY.md).

## Status and amounts

`NewStatus.Render` takes a visual tone, localized prefix and complete phrase. Give it a caption and callback only when the host can perform the recovery. Tone alone does not identify a state. Render the reason and action from the same current snapshot. A redraw must not scan, retry or start a transaction.

| Input | Display and safe recovery |
| --- | --- |
| Feature off, unsupported client or missing provider | Distinguish the user setting, client limit and missing dependency. Only a supported feature can be enabled. |
| Loading, missing part, stale quote, failed read | Give the relevant reason and source age. An unread bank can be opened. A quote 2 h old needs a refresh before use. A failed read is not a measured zero. |
| Empty filter versus counted empty source | Clear search only for a filter. `Stock.Source` must report counted before an absent item becomes zero. Keep KT's eight bag items visible in either case. |
| ST cost and proceeds | Use exact copper for decisions. 200c received against 80c cost is +1s 20c. Before settlement say estimated. Without cost show profit unknown. Preserve negative and sub-silver values. Avoid the projected format for decisions. |
| Travel and freshness | State yards and elapsed time units explicitly. Hosts supply thresholds and policy. |

On Amounts cycle through all 14 inputs. Compare the four text samples and try Open sample bank and Clear search. The same snapshot feeds all four. These are reference phrases, separate from [the pinned host model tests](../tests/communications/test_amounts.lua). Localize the whole phrase with the actual unit, bundle, total, sign and singular or plural form.

## Evidence boundary

The pinned [real-host runs](../tests/communications.py) exercise missing peers, opposite orders, old presentation paths, refusal and out-of-order settlement. The sample checks the intended outcomes with native-style guard spies and the real LTT two-action control. CV #115, DDT #121 and ST #102 remain known failures in their pinned revisions. Keep those observations separate from ST #92, which already passes. Never transact in a live session to run this check.
