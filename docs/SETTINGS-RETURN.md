# Scope, placement and merchant return

**Minor 16** · The frozen scenarios below document earlier behavior. All five addon UIs must use [NewProfilesPage](PROFILES.md), including Closest Vendor. No Ace-rendered Profiles.

[Contract UX-6 and UX-7](UX-CONTRACT.md#ux-6--settings-upgrades-and-scope) · [#56](https://github.com/NullStatBonus/wow-libthatthat/issues/56) · [#57](https://github.com/NullStatBonus/wow-libthatthat/issues/57)

## Home

Both reviewers selected A from three interactive layouts. Show character, profile or temporary test scope directly above the spending rule. Next show a dismissible explanation if an upgrade materially changes behavior. B put spending first, leaving the reader to discover a test override later. C led with the upgrade, moving the whole page on dismissal. Ordinary logins need no announcement. Keep recovery visible.

1. Open `/lttux` → **Home**. Mira’s old opacity reads 80 without writing a new key. Buying stays off. Dismiss the upgrade, open Review buying and cancel. Change characters. Corin asks each time.
2. Try test settings. Spending is off and controls are locked until Restore profile. Go back to Mira. The dismissed explanation stays dismissed in this in-memory session. Only Apply changes the sample rule. There is no gameplay action.
3. Compare the two sample command buttons with the controls. Enter 0, then 101 and Escape. Verify the last accepted value and the input error. [The reference host](../samples/Scopes.lua) uses two typed public keys. A scope generation invalidates pending edits even across A → B → A. After a failed save reread the same owner's authoritative value once. If the save itself switched owners, leave the new owner alone.

| [Pinned host checks](../tests/communications/test_scope.lua) | Evidence on both clients |
| --- | --- |
| CV | Character only, no Profiles. Bare `/cvn` targets Home and the long alias reaches Appearance → Notifications. Style control and command use one refresh each. Invalid input keeps the previous style. |
| KT | Preserve a mixed-case Materials search through all four Endgame/Leveling combinations. Compare zero, 80 and rejected 101. Open the actual Appearance route. |
| DDT | Get the raw name through the AceDBOptions wrapper, switch back from a named profile, enter and leave test settings. The live preference and character ledger survive. |
| ST | Bare `/st` targets the report, Settings targets Home and the alias reaches Profiles. Compare minprofit, preset Undo and named save/copy/reset/switch/delete without losing trades. |

The tests run in isolated disposable installs. [Real Ace3 checks](../tests/ace/test_settings.lua) exercise Home first, host pages, Appearance, available integrations, optional Advanced and Profiles, About last, compact and wide layouts, Alt+Up/Down, profile rollback after reload and a nested link with a missing provider. Close the shell before the original path opens and explain the missing provider. Keep host storage and character-only exceptions. These tests establish specific behaviors, not full adoption by any host.

## Move and dock

- **Move** uses one [NewMove session](../samples/Placement.lua) per draft. Drag the sample and choose Done once. Try Cancel, Escape, locking mid-drag, changing owners, hiding the page and interrupting with a warning. The old Done callback cannot commit for a new owner. A failed save reapplies the stored position once. Resizing or scaling clamps the display only. Reset changes one position. Keep existing host shortcuts behind the same lock.
- **Dock** uses the [merchant composition](../samples/Integration.lua) on a synthetic parent. Register KT and ST on opposite sides, reverse their order and run each alone. Choose One side to cycle the single slot, then Center. At least 326 free units are required per panel. When neither fits, both yield to the merchant. Return space and refresh the group. Closing a panel leaves the merchant open. A new visit restores both registrations.
- Search for Silk, scroll, inspect a stack and scroll its detail. Back or Escape returns to the same selection, filter and offset. Restore an active visible filter only. A hidden field must never take typing. The footer remains reachable on a short panel. The sample has no Sell endpoint.

[Release checks](../tests/release/test_scope.lua) use synthetic data. The existing [Move lifecycle](../tests/move.lua), [companion tests](../tests/ct/test_embeds.lua) and [nested scrolling tests](../tests/ct/test_standalone.lua) cover shared behavior. Verify actual drag shortcuts, native wheel routing, KT click-through, CV navigation and settings, DDT interactions, focus, scale and keyboard propagation separately on Era and Forever.
