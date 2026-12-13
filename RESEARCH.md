# LibThatThat embedded library decision

12 December 2026 · Local source review and LuaJIT experiment · [Next session goal](GOAL.md)

**Build a small embedded library for surface opacity and explicit position changes.** Start with two independent consumers simulated inside this project. Players install each addon as usual. Each addon ships a pinned copy. LibStub selects one compatible implementation at runtime. Each consumer owns every frame, profile, command and player decision.

The strongest reason to share code is consistency when state changes. A background set to zero must lose its border while the text remains readable. A profile switch during a drag must never write the previous position into the new profile. The common design guide can describe those rules. Executable tests can enforce them across addons.

## Evidence from five working trees

These are local snapshots, including uncommitted work. Versions come from the addon manifests. The short commits identify the base only. Recheck the working files before adoption. Links assume sibling folders under ~/projects.

| Consumer | Evidence | Consequence for the library |
| --- |---|---|
| Closest Vendor 1.14.2 · 00b75ff | [Move.lua](../wow-closest-vendor/ClosestVendor/Move.lua) already injects lock, placeholder, stop, save, apply and finish. Begin cancels an active move. [Toast.lua](../wow-closest-vendor/ClosestVendor/Toast.lua) and [Tracker.lua](../wow-closest-vendor/ClosestVendor/Tracker.lua) use it with different previews. | First fixture. Use percentages, hide at zero, allow restart, keep synthetic tracker rows and account versus character storage in the host. Exercise two independent surfaces in one addon. |
| Don’t Do That 1.1.0 · daf3b28 | [Style.lua](../wow-dontdothat/DontDoThat/UI/Style.lua) lines 11–59 separate background and content alpha and provide native control fallbacks. [Toast.lua](../wow-dontdothat/DontDoThat/UI/Toast.lua) lines 130–150 and 193–219 handle warning interruption, profile changes and relative scale. | Second fixture. Use normalized values and grouped ink. A real warning must displace a sample immediately. Host owns priority, timing, sound and conversion to UIParent coordinates. |
| KeepThat 0.8.0 · bac3b3c | [Toast.lua](../wow-keepthat/KeepThat/UI/Toast.lua) lines 131–145 use legacy toastOpacity fallbacks, separate ink, a 0.45 accent factor and parent fade. Lines 169–207 guard Done by profile and lock. Repeated Begin is idempotent. [Presentation.lua](../wow-keepthat/KeepThat/Core/Presentation.lua) owns migration. | Counterexample to mandatory restart. Test a second Begin with no side effects. Preserve the accent multiplier and avoid applying fade twice. Leave legacy data interpretation local. |
| SellThat 0.23.0 · 6cde7cd | [Widgets.lua](../wow-sellthat/SellThat/UI/Widgets.lua) lines 18–33 cache text and icon alpha, use weak references and exempt chart regions. [Report.lua](../wow-sellthat/SellThat/UI/Report.lua) around line 1353 hides a fill at zero and writes color texture alpha otherwise. [Preview.lua](../wow-sellthat/SellThat/UI/Preview.lua) reuses production rendering. | Stress case for newly created rows at unchanged alpha. Retain local registration and caching. Preserve Settings v4, report navigation, reason order, trade confirmations and separate projected and realized values. No auction API in the library. |
| CheckThat 1.4.0 · ac60a69 | [Card.lua](../wow-checkthat/CheckThat/UI/Card.lua) lines 55–79 remove the backdrop at zero and style border, labels, segments and bars. [Tracker.lua](../wow-checkthat/CheckThat/UI/Tracker.lua) also updates presentation. | Test backdrop removal and restoration as a host strategy. Leave secure placement, click handling, execution, scheduling and evidence capture alone. Adopt last so the verification tool stays independent. |

Cross-check [KeepThat’s presentation contract](../wow-keepthat/DESIGN.md), [SellThat’s integration guide](../wow-sellthat/docs/design-integration.md), [suite style review](../wow-addon-style-review/REVIEW.md) and [earlier library survey](../shared-addon-resources/LIBRARY-EXPLORATION.md). The survey predates these versions. Its inventory is historical. Use the current manifests when packaging.

## What earns a shared implementation

1. **Surface opacity has the widest reach.** All five consumers separate persistent decoration from readable content. They differ in rendering. A shared rule can dispatch independent fill, edge, text and icon values to caller-supplied targets. It must leave semantic visibility, color selection and animation to each host.
2. **Position changes have the highest data integrity value.** Three consumers expose a similar preview and commit sequence. Closest Vendor already has a roughly twenty-line solution. Sharing only pays if the new helper also prevents stale writes and duplicate completion with less repeated host code. Reuse its small callback boundary. Avoid a drag framework.
3. **Native button and font fallback are candidates for later.** Compare Don’t Do That Style with [Closest Vendor Presentation](../wow-closest-vendor/ClosestVendor/Presentation.lua). Require two equivalent uses and a demonstrable fallback defect or maintenance saving before adding a factory. Keep localization, focus order, dimensions, typography and action callbacks in the host.
4. **Keep design decisions in the guide.** Navigation, task ordering, density, alert meaning, preview content, color defaults and command vocabulary depend on the product. Shared visual rules do not require a shared settings window. Existing Ace components already provide configuration infrastructure.

A documentation-only approach costs least and remains preferable for any helper whose adapters reproduce the entire original logic. An embedded library adds version testing and vendoring overhead but allows independent installation. A standalone ThatThat would add an installation and availability dependency. Revisit it only with evidence of a suite-wide need such as simultaneous alerts obscuring one another, an agreed priority policy and a tested degraded mode. No global alert queue, shared database or event broker in this project.

## Proposed first contract

Names below illustrate responsibilities. Freeze the smallest interface after writing the two fixtures.

### ApplySurface

- Accept explicit finite values in [0, 1]. Convert percentages in the host. A saved value of 1 can mean 1% or 100%, so magnitude cannot identify the unit. Resolve missing settings and legacy fallbacks before calling. Reject malformed required inputs before touching any targets.
- Apply background to dedicated fill, border and accent layers. At zero remove all three. Restore only owned decoration on a positive value. Never show a hidden window, absent row or disabled indicator. A backdrop host may need to reinstall its original backdrop before tinting.
- Give text and icons independent values. A host can supply the same value for both. Never multiply a child twice by setting both its group and its own alpha. Apply texture alpha or region alpha once. Preserve the parent fade, current scale, hidden state and host-specific multipliers.
- Take explicit references or callbacks. Allow missing optional roles. Report unsupported required operations to the host. Avoid traversing arbitrary frame trees, caching host frames globally, registering events or polling. Newly attached regions must receive current values even when settings did not change.
- Test 0, 0.01, 0.5, 1, repeated application, positive → zero → positive, absent methods, invalid inputs and a throwing renderer. A render failure may leave partial visual changes. The host must be able to repaint from its own settings.

### NewMove

| Event | Required result |
|---|---|
| Begin while locked | Refuse without changing the saved position or creating a preview. |
| Begin while idle | Capture a host-supplied ownership token and show a disposable preview. No write. |
| Begin while active | Default to returning the active session. A host that needs restart can explicitly cancel first. |
| Cancel, Escape, hide, new warning, profile switch or lock | Host signals cancellation. Stop dragging, discard tentative state, apply current saved position and finish once. |
| Done | Stop dragging, validate the candidate and recheck ownership and lock immediately before invoking the host commit once. Reapply saved state and finish. |
| Late event, duplicate Done or reentrant callback | Ignore stale sessions. A callback cannot commit twice or cancel a newer preview. |

Use a fresh session identity for each Begin and a host generation token that changes even on profile A → B → A. The host owns anchor serialization, valid points, finite offsets, scale, clamping, combat restrictions, reset policy and persistence. The library must never touch SavedVariables. A host commit must validate before mutation and perform one complete write. If it throws after writing, the library cannot guarantee rollback. Return a failure, perform safe cleanup, never retry automatically and let the host read back authoritative state. Test callback failures at setup, stop, commit and cleanup. Release references when a session ends.

## Packaging and load-order experiment

All five working trees contain the same LibStub.lua under the addon's Libs/LibStub directory. SHA-256 is 26401bc42c26d1d1b6f7ad9410aa464edcbe4d32d74ebadeeecd8c0110236f7d. Compare [LibStub source](../wow-sellthat/SellThat/Libs/LibStub/LibStub.lua), [SellThat embeds](../wow-sellthat/SellThat/embeds.xml) and [Closest Vendor direct loading](../wow-closest-vendor/ClosestVendor/ClosestVendor_Vanilla.toc). Four consumers use embeds.xml. Closest Vendor lists libraries directly in both TOCs. The reviewed targets are Vanilla 11509 and Camelot 16001.

I used LuaJIT with SellThat’s real LibStub, a fresh registry per case and a dummy library with a revision function. For each load I reloaded LibStub, called NewLibrary and replaced the function only when registration succeeded. I kept both the first table and the first function reference.

| Minor load order | Final table revision | Cached first function | Table identity preserved |
|---|---|---|---|
| 1 then 2 | 2 | 1 | Yes |
| 2 then 1 | 2 | 2 | Yes |
| 2 then 2 | 2 | 2 | Yes |

This proves registration behavior only. It does not verify a future library, client rendering or existing session compatibility. Consumers should retain the library table and resolve methods at call time. Existing move sessions need a stable contract until completion. Test an upgrade mid-drag explicitly.

- Use LibThatThat-1.0 as the LibStub major and a strictly increasing integer minor. Return immediately on equal or older registration. Keep initial distribution in one Lua file to avoid mixing modules from different copies. Validate dependencies before registration. LibStub does not roll back a failed initialization.
- Within one major keep existing calls and live objects compatible. Use a different major for breaking changes. No shared mutable consumer state, event frame, global settings or host-specific initialization in the winning copy.
- Ship a pinned file after LibStub and before consumer UI in both load paths. Record revision, source, checksum, license and any patches. Verify redistribution terms before copying upstream code. Avoid a second Ace stack, standalone TOC, runtime downloads or a required CheckThat install.
- Test each host alone. A missing or outdated embed must fail package verification even if another addon could mask it in game. Use capability checks and host-owned fallback behavior. Reverting one embed may still leave a newer copy active from another addon. Roll back the host integration independently and test after a clean reload.

## Evidence required before adoption

Use [Closest Vendor movement tests](../wow-closest-vendor/tests/test_move.lua), [Don’t Do That toast tests](../wow-dontdothat/tests/toast_test.lua), [KeepThat toast tests](../wow-keepthat/tests/test_toast.lua), [SellThat geometry tests](../wow-sellthat/tests/ct/test_geometry.lua) and [CheckThat card tests](../wow-checkthat/tests/test_card.lua) as read-only behavioral references. Create local fixtures that run without sibling checkouts. Include the current source assumptions in each fixture.

1. Run headless tests for both hosts separately and together, two surfaces on one host, opposite load orders, duplicate copies, distinct majors, wrong or missing dependencies and a live session crossing an upgrade. Assert exact write counts and target calls. Test no cross-host changes when only one host switches profile.
2. Build clean sample packages for XML and direct TOC loading. Check both clients, order, paths, case, checksums and absence of development files. Report fixture results separately from real addon results.
3. Compare original host logic with the proposed adapters. Record lines removed versus added per host, duplicated conditions eliminated, new callbacks and failure modes. Count shared library code separately. If a helper only forwards values and saves no repeated decisions, keep the cases and recommend against adopting that helper.
4. Obtain separate approval before touching any consumer. Pilot Closest Vendor and Don’t Do That one at a time. Run their own gates and test each alone, then together. Evaluate KeepThat next, SellThat selectively, CheckThat last. Each adoption should be reversible without a database migration.
5. On Classic Era and WoW Forever verify opaque → transparent → opaque, independent ink, parent fade, late rows, UI scale and reload. Drag then cancel, drag then confirm, switch profiles, lock during a move, interrupt with a real warning and check combat restrictions. Confirm settings and saved positions survive reload. Check for Lua errors, blocked actions and unwanted frame visibility. These checks remain unrun.

**Decision after the pilot** — adopt each helper independently only if both host examples preserve behavior, remove repeated decisions and keep solo installation safe. The central risk is that one incompatible update can affect every loaded consumer. Compatibility tests and narrow ownership are the release criteria.
