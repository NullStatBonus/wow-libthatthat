# LibThatThat consolidation roadmap · 18 December 2026

See the [release roadmap](../../ROADMAP.md) for current sequencing. This review records the evidence and proposed scope as of 18 December 2026.

Proposal for [#1](https://github.com/NullStatBonus/wow-libthatthat/issues/1). No release, migration, approval or runtime fix is implied by issue status.

**Proposed 1.0.8 consolidation · 18 December 2026**

1. Start [libthatthat #19](https://github.com/NullStatBonus/wow-libthatthat/issues/19) with unchanged KeepThat (embedded minor 6) and SellThat (embedded minor 7). Fix [libthatthat #12](https://github.com/NullStatBonus/wow-libthatthat/issues/12) and [libthatthat #14](https://github.com/NullStatBonus/wow-libthatthat/issues/14) first, then [libthatthat #13](https://github.com/NullStatBonus/wow-libthatthat/issues/13), [libthatthat #15](https://github.com/NullStatBonus/wow-libthatthat/issues/15), [libthatthat #16](https://github.com/NullStatBonus/wow-libthatthat/issues/16), [libthatthat #17](https://github.com/NullStatBonus/wow-libthatthat/issues/17) and [libthatthat #18](https://github.com/NullStatBonus/wow-libthatthat/issues/18). Require mixed-version proof before tagging a new minor. Do not alter v1.0.7.
2. Include [libthatthat #20](https://github.com/NullStatBonus/wow-libthatthat/issues/20) and [libthatthat #21](https://github.com/NullStatBonus/wow-libthatthat/issues/21) together if KT and CV prove compatibility. Otherwise ship the fixes first and move both to 1.0.9.
3. Run [libthatthat #22](https://github.com/NullStatBonus/wow-libthatthat/issues/22) separately, then [libthatthat #26](https://github.com/NullStatBonus/wow-libthatthat/issues/26). Target [libthatthat #23](https://github.com/NullStatBonus/wow-libthatthat/issues/23), [libthatthat #24](https://github.com/NullStatBonus/wow-libthatthat/issues/24) and [libthatthat #25](https://github.com/NullStatBonus/wow-libthatthat/issues/25) for 1.0.9 after pilots. Keep [libthatthat #4](https://github.com/NullStatBonus/wow-libthatthat/issues/4) as the settings umbrella.
4. Coordinate placement in [dontdothat #122](https://github.com/NullStatBonus/wow-dontdothat/issues/122). Defer a global placement service and additional dialog actions pending host evidence.

Reviewed checkouts and plans differ. KT 08dec92 embeds 6, ST 8920ee9 embeds 7. CV 3fa86da, DDT a14f445 and CT 806f51ec have adoption plans only. Recheck extracted packages before changing pins. Follow-ups are [keepthat #82](https://github.com/NullStatBonus/wow-keepthat/issues/82) · [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817).

## Evidence and limits

The two local research notes, `wow-research/ltt-gap-review.md` and `addon-opportunities.md`, supplied hypotheses. The review checked issue bodies, approval comments, local code and package inputs independently. These are checkout revisions, not assumed default branches or installed player ZIPs. SellThat 0.34 and CV 1.16 cited in the notes were unavailable in these checkouts.

| Project and reviewed revision | Path to inspect | Issues |
|---|---|---|
| LTT 1.0.7 `06e198c8` | [LibThatThat-1.0.lua](https://github.com/NullStatBonus/wow-libthatthat/blob/06e198c875420d309f4d92053410b2b1fa3543a3/LibThatThat-1.0.lua) | [#1](https://github.com/NullStatBonus/wow-libthatthat/issues/1), [#4](https://github.com/NullStatBonus/wow-libthatthat/issues/4), [#12](https://github.com/NullStatBonus/wow-libthatthat/issues/12), [#13](https://github.com/NullStatBonus/wow-libthatthat/issues/13), [#14](https://github.com/NullStatBonus/wow-libthatthat/issues/14), [#15](https://github.com/NullStatBonus/wow-libthatthat/issues/15), [#16](https://github.com/NullStatBonus/wow-libthatthat/issues/16), [#17](https://github.com/NullStatBonus/wow-libthatthat/issues/17) |
| KeepThat (KT) 1.0.0 `08dec92c` | [KeepThat/Options/Appearance.lua](https://github.com/NullStatBonus/wow-keepthat/blob/08dec92c63b548aa8a171cf386e6b25487073117/KeepThat/Options/Appearance.lua) | [#58](https://github.com/NullStatBonus/wow-keepthat/issues/58), [#61](https://github.com/NullStatBonus/wow-keepthat/issues/61), [#63](https://github.com/NullStatBonus/wow-keepthat/issues/63), [#64](https://github.com/NullStatBonus/wow-keepthat/issues/64), [#82](https://github.com/NullStatBonus/wow-keepthat/issues/82) |
| SellThat (ST) 0.33.0 `8920ee9a` | [SellThat/UI/Widgets.lua](https://github.com/NullStatBonus/wow-sellthat/blob/8920ee9ab150303db804c6cd95b1e2a01d2bf633/SellThat/UI/Widgets.lua) | [#67](https://github.com/NullStatBonus/wow-sellthat/issues/67), [#73](https://github.com/NullStatBonus/wow-sellthat/issues/73), [#102](https://github.com/NullStatBonus/wow-sellthat/issues/102) |
| Closest Vendor (CV) 1.14.3 `3fa86da2` | [ClosestVendor/Tracker.lua](https://github.com/NullStatBonus/wow-closestvendor/blob/3fa86da2d094a376d17133f22113602a29c1a199/ClosestVendor/Tracker.lua) | [#104](https://github.com/NullStatBonus/wow-closestvendor/issues/104), [#115](https://github.com/NullStatBonus/wow-closestvendor/issues/115) |
| Don’t Do That (DDT) 1.1.1 `a14f4452` | [DontDoThat/UI/ConfirmPopup.lua](https://github.com/NullStatBonus/wow-dontdothat/blob/a14f4452e103aa8e3850e0a33bdb3b87104b8d35/DontDoThat/UI/ConfirmPopup.lua) | [#117](https://github.com/NullStatBonus/wow-dontdothat/issues/117), [#121](https://github.com/NullStatBonus/wow-dontdothat/issues/121), [#122](https://github.com/NullStatBonus/wow-dontdothat/issues/122) |
| CheckThat (CT) 1.5.0 `806f51ec` | [CheckThat/UI/Tracker.lua](https://github.com/NullStatBonus/wow-checkthat/blob/806f51ec482719320e281de100aca0445d0fbcfd/CheckThat/UI/Tracker.lua) | [#817](https://github.com/NullStatBonus/wow-checkthat/issues/817) |

KT’s Versions.lua names 3ea3432. ST embeds 06e198c. The reviewed LTT runtime SHA-256 is `f4eda72841e5e593a4565fb21df0c31d2959b66349ae12f99ec369ce40833226`. Check actual artifacts again before pinning. All five trees reference Ace3 ac3d122. A common provenance label cannot establish identical loaded modules.

Temporary CheckThat probes asserted the **presence** of defects on Era 11509 and Forever 16001. Both matched the observations for #12, #13, #14, the table case of #16 and #18. #15 rests on source and previous ST native evidence. #17 is a documentation comparison. No fresh in-game run. The probes are review evidence only. #19 should turn them into permanent tests of correct behavior.

For coexistence, a test-only dependency manifest requested both KT/ST orders alongside CV and DDT, with optional dependencies disabled to stress the reverse order. ST ordinarily declares KT as optional. After `/cvn preview notice`, `/ddt preview toast` and `/kt preview toast`, advance 0.25 s. Four runs found minor 7 and overlapping default frames. Live KT loot notices are opt-in. Order was requested through dependencies, so capture actual initialization order in CI. The simulator inferred a color picker API. Check native behavior independently.

## Release rules

Use both Classic Era and WoW Forever. Keep public APIs and LibStub upgrades compatible. Each addon ships independently and owns its actions, profiles and data. For visual changes, first open a fully interactive HTML mock with realistic synthetic data in a browser, exercise all states and record explicit owner approval before implementation. Reapprove material changes. No added walkthroughs or routine row resets.

Keep LibThatThat-1.0 and current call shapes. Give each published runtime a unique increasing minor. Test old closures and upgraded library tables. Do not require a globally installed addon, a new shared database or synchronized releases. Rollback restores a host’s previous pinned package and verifies its capabilities under a still-newer active provider. Never force a LibStub downgrade.

Home comes first. Under Addon, show Advanced only when needed, then Profiles and About. Support provider submenus and custom pages. Ace3 binds the host’s profile store. Preserve saved variables, migrations, gameplay, protected actions, transaction eligibility, localization and application flow in each host. Exercise narrow, normal and short layouts, keyboard, disabled, empty, error and populated states during HTML review.

P0 blocks its stated release or host safety path. P1 removes repeated work. P2 requires more evidence. S means a localized change, M spans components or a pilot, L needs a multi-repository harness. Risk rates compatibility, independently of effort. Estimates and budgets are proposals.

## 1.0.8 essential fixes and proof

### Gate LTT releases with real consumers in both LibStub load orders · [#19](https://github.com/NullStatBonus/wow-libthatthat/issues/19)

**P0 · 1.0.8 · Shared CI / CheckThat · effort / compatibility risk L / low**

Single-addon fixtures miss upgrades of a live library and simultaneous windows. With real KT and ST embeds, minor 7 won in both simulated dependency orders. That alone does not prove existing objects still work.

Replace duplicated manual load-order smoke setup. Keep host business tests and native verification.

**Acceptance**

Use immutable source revisions and isolated copies with original host Lua. Record actual order, loaded modules and hashes. Run the matrix below on Era and Forever. Fail on wrong winner, stale callbacks, lost state, duplicate UI, unexpected errors or skipped cells. Deliberately break the winner assertion to prove CI fails. Keep fixtures outside packages.

Run KT 6 + ST 7, KT 6 + ST with candidate, KT with candidate + ST 7, and candidate + candidate. For each combination run both dependency orders on both clients (16 cells). Add KT and ST each alone with original and candidate on each client (8 cells). Require 24/24. Exercise normal declared dependencies too. Use reversed order only as an explicit stress fixture. Inspect old instances created before upgrade and new instances after it, including picker, range, settings, menus, scrolling, drawer and diagnostics.

Add four simultaneous KT/ST/CV/DDT preview runs across both clients and orders. Record collisions under [DDT #122](https://github.com/NullStatBonus/wow-dontdothat/issues/122) until host defaults change. Block new regressions immediately. Next tier adds CT as a real player addon, provider absent/disabled, same minor with missing method, rollback, and one real packaged fixture per new adopter. Simulations do not certify native fonts, secure actions or combat.

**Dependencies**

Seed with 6/7 now. Add candidate before release. No other addon required to install or ship.

**Consumers**  [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) · [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817) · [dontdothat #122](https://github.com/NullStatBonus/wow-dontdothat/issues/122)

### Invalidate stale picker sessions · [#12](https://github.com/NullStatBonus/wow-libthatthat/issues/12)

**P0 · 1.0.8 · LTT · effort / compatibility risk M / medium**

On both clients, open A, Clear, show and refresh, reopen A, accept new red then old blue. Two writes left blue selected.

Avoid per-host stale callback guards. KT Core/Adapter.lua sends live changes and confirmation through the same callback.

**Acceptance**

Invalidate on hide, Clear, supersession and scope changes including A→B→A. Reject delayed or duplicate final answers and disabled writes. Preserve multiple distinct current live edits and avoid double-writing the final value. Prove legacy Ace callbacks and a new edit after reuse.

**Dependencies**

Independent. Gate [libthatthat #20](https://github.com/NullStatBonus/wow-libthatthat/issues/20).

**Consumers**  [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117)

### Bound confirmations and keep decisions reachable · [#14](https://github.com/NullStatBonus/wow-libthatthat/issues/14)

**P0 · 1.0.8 · LTT · effort / compatibility risk M / medium**

Synthetic 12-line summary plus 12-line reason measured about 440 high on a 940×410 screen in both simulations. Players could lose the action footer.

Avoid host truncation or custom scroll shells. Preserve DDT StaticPopup for three choices.

**Acceptance**

Fit available height, scroll only text, remeasure changing eligibility and keep both actions visible. Verify long translations, normal size, Escape, hide, repeat click and stale requests. At most one host action after revalidation.

**Dependencies**

Coordinate overflow behavior with [libthatthat #16](https://github.com/NullStatBonus/wow-libthatthat/issues/16). Additional actions are a separate decision.

**Consumers**  [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) · [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73)

### Restore rejected range changes · [#13](https://github.com/NullStatBonus/wow-libthatthat/issues/13)

**P0 · 1.0.8 · LTT · effort / compatibility risk S / low**

Both range constructors left thumb at 175 beside 100 and Locked after a rejected setter. Players see conflicting values.

Avoid local thumb resynchronization and repeated setter calls.

**Acceptance**

For validation and setter failure restore getter, thumb and label without recursive writes. Keep error through layout. Next valid edit writes once and clears error. Exercise inline and row controls.

**Dependencies**

Independent. Gate [libthatthat #20](https://github.com/NullStatBonus/wow-libthatthat/issues/20) and [libthatthat #24](https://github.com/NullStatBonus/wow-libthatthat/issues/24).

**Consumers**  [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817)

### Recover NewDrawer after a host renderer throws · [#18](https://github.com/NullStatBonus/wow-libthatthat/issues/18)

**P0 · 1.0.8 · LTT · effort / compatibility risk S / low**

NewDrawer.Open stores key before Refresh (1.0.7, line 3997). On both simulated clients a renderer exception on first open left the hidden drawer busy even after Close. Players otherwise lose access to details until reload.

Avoid consumer recreation or private state cleanup. No existing workaround counted.

**Acceptance**

Throw on first render, catch at the caller, Close, then open another ID successfully. Preserve error visibility and invalid-height results. No stale focus callback. Reject concurrent opens while a valid drawer is open. Normal close restores focus once.

**Dependencies**

Independent. Include in the release matrix.

**Consumers**  [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73)

### Render a reliable dropdown affordance · [#15](https://github.com/NullStatBonus/wow-libthatthat/issues/15)

**P0 · 1.0.8 · LTT · effort / compatibility risk M / high**

selectionControl.Refresh appends U+25BE. ST UI/Widgets.lua (136–171) removes it, wraps Refresh and draws its own indicator. Native evidence comes from ST docs/library-verification.md.

Retire only the dropdown shim once old-provider fallback is covered. Preserve the distinct right-facing navigation indicator.

**Acceptance**

Show one indicator at narrow widths, with long labels, disabled state, selection and repeated refresh. Test unchanged ST with candidate loaded first and last. If additive capability selection is needed, retain a legacy path. Verify native font rendering separately.

**Dependencies**

[libthatthat #19](https://github.com/NullStatBonus/wow-libthatthat/issues/19) blocks release on duplicate arrows. Never require simultaneous ST upgrade.

**Consumers**  [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104)

### Show scrollbars only on overflow · [#16](https://github.com/NullStatBonus/wow-libthatthat/issues/16)

**P0 · 1.0.8 · LTT · effort / compatibility risk M / medium**

NewDataTable with 3→30→3 rows showed a bar for all three states, including 84 content pixels inside 144. Unneeded bars reduce usable width.

Remove ST W.ScrollOverflow calls for covered tables and drawers after parity. Keep the host’s choice of scroll region.

**Acceptance**

Test tables and drawers below, exactly at and above extent, resize and shrink, stock bar present or absent, clamped offsets, fixed totals and reachable last row. Repeat with ST fallback active.

**Dependencies**

Coordinate with [libthatthat #18](https://github.com/NullStatBonus/wow-libthatthat/issues/18) and [libthatthat #14](https://github.com/NullStatBonus/wow-libthatthat/issues/14).

**Consumers**  [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817)

### Correct pin and rollback guidance · [#17](https://github.com/NullStatBonus/wow-libthatthat/issues/17)

**P0 · 1.0.8 · LTT docs · effort / compatibility risk S / low**

docs/ADOPTION.md still prescribes minor 6 while adoption plans target 7. Readers cannot tell planned, shipped and active copies apart.

Remove conflicting instructions and per-consumer pin guesswork.

**Acceptance**

Document reviewed 1.0.7 pin, SHA and verification, retain historical examples and future candidate separately. Check docs against tag, bytes, required methods and rollback with newer active provider. Do not retag or silently repin.

**Dependencies**

Start now. Refresh at release after artifact verification.

**Consumers**  [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) · [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817)

## 1.0.8 high-value additions with a separate exit gate

### Configure appearance fields independently without replacing editor rows · [#20](https://github.com/NullStatBonus/wow-libthatthat/issues/20)

**P1 · 1.0.8 · LTT · effort / compatibility risk M / medium**

NewAppearanceEditor (3171) fixes scale at 75–125%, requires move and picker callbacks and assumes a common field set. KT, CV, DDT and CT allow 50–200%. CV HUD text has a 20% floor. Players should retain their full legal range.

Remove KT Options/Appearance.lua replacement rows and visibility patches (102–116). Retain host conversion, validation and availability rules. Prevent three more copies.

**Acceptance**

Default options reproduce 1.0.7. Allow per-field omission, dynamic visibility, enabled state with localized reason, units, min/max and positive step relative to min. Exercise 50–200 by 5, 20–100 and a fractional step. Reject invalid bounds before binding. Hidden fields need no handlers or layout space. Disabled fields never write. Support no icon, no picker and no movement/reset independently. Refresh on scope change without writes.

**Dependencies**

After [libthatthat #12](https://github.com/NullStatBonus/wow-libthatthat/issues/12) and [libthatthat #13](https://github.com/NullStatBonus/wow-libthatthat/issues/13). Pilot with KT and a CV configuration. Split to 1.0.9 if old callers regress.

**Consumers**  [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) · [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817)

### Render notification previews with the host’s actual appearance · [#21](https://github.com/NullStatBonus/wow-libthatthat/issues/21)

**P1 · 1.0.8 · LTT · effort / compatibility risk M / medium**

NewNotificationPreview passes full opacity to the stack. KT changes fill and targets after Refresh. ST UI/Settings.lua (1145–1176) manages its own sample. Settings can misrepresent the real result.

Delete KT Options/Appearance.lua (123–132) Refresh replacement and private repaints. Replace only equivalent ST sample painting after parity, preserving content and workflow.

**Acceptance**

Feed the same resolved style to preview and display. Compare background tint and opacity, text and icon opacity independently at 0, midpoint and 100%, accent, icon absence, scale 50/100/200%, long wrapping and changed profile. No clipping, compounded alpha, saves, sound, dispatch or movement. Preserve omitted-option behavior.

**Dependencies**

Agree on field semantics with [libthatthat #20](https://github.com/NullStatBonus/wow-libthatthat/issues/20). Test independently of editor and notice placement.

**Consumers**  [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) · [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117)

## Independent developer tooling

### Derive dependency inventory from both manifests and verify final addon ZIPs · [#22](https://github.com/NullStatBonus/wow-libthatthat/issues/22)

**P1 · independent tooling · Shared build tooling · effort / compatibility risk L / low**

tools/embed.py omitted CallbackHandler in 5/5 local library trees. Filename discovery cannot distinguish available files from loaded modules. Incorrect inventories undermine diagnostics and reproducible installs.

Replace common logic in KT and ST tools/library_pins.py (97 combined lines to inspect), per-project inventory fixes and duplicated archive checks. Keep each consumer’s release configuration.

**Acceptance**

Resolve Vanilla and Camelot TOCs, nested XML and direct loads in order. Compare actual LibStub registrations with declared metadata and provenance, including CallbackHandler, one compatible LibStub, Ace modules, LTT and licenses. Verify hashes, paths, case, versions, load order and excluded dev files in extracted ZIPs. Repeat builds produce identical inventories. Missing module, tampered byte, duplicate and one-client omission each fail. Exercise five trees without forcing a new embed.

**Dependencies**

Can start now. Use pinned local inputs and a versioned tool. No runtime dependency or change to shipped pins.

**Consumers**  [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) · [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817) · [keepthat #14](https://github.com/NullStatBonus/wow-keepthat/issues/14) · [sellthat #99](https://github.com/NullStatBonus/wow-sellthat/issues/99)

### Publish a standalone two-client Ace3 and LTT starter with CheckThat smoke tests · [#26](https://github.com/NullStatBonus/wow-libthatthat/issues/26)

**P1 · independent tooling · Shared developer tooling · effort / compatibility risk M / low**

samples/Integration.lua and CheckThat examples cover separate pieces. New addons repeat registration, localization, diagnostics, packaging and test wiring before their first feature.

Replace copied scaffolding and common CheckThat registration examples across KT/ST Integrations/CheckThat.lua and CV/DDT CheckThat.lua. Existing addons can keep adapters. No production test dependency.

**Acceptance**

Generate two differently named installs from a clean checkout. Ship Ace3, LTT, fallback locale and translated key, host-owned saved data and profile binding, one working setting, diagnostics and both manifests. Test persistence, upgrade, missing optional CheckThat, coexistence and first feature on both clients. Verify ZIPs, names, slash commands and globals are isolated. Publish a timed setup transcript.

**Dependencies**

After [libthatthat #22](https://github.com/NullStatBonus/wow-libthatthat/issues/22) and [libthatthat #19](https://github.com/NullStatBonus/wow-libthatthat/issues/19). Use current VersionReport until [libthatthat #23](https://github.com/NullStatBonus/wow-libthatthat/issues/23) ships. Keep generator and tests outside runtime.

**Consumers**  [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) · [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817) · [checkthat #1006](https://github.com/NullStatBonus/wow-checkthat/issues/1006)

## 1.0.9 candidates after pilot review

### Unify embedded and active library reporting with optional feature checks · [#23](https://github.com/NullStatBonus/wow-libthatthat/issues/23)

**P1 · 1.0.9 candidate · LTT + generated host bootstrap · effort / compatibility risk M / medium**

KT Core/Libraries.lua and ST UI/Libraries.lua separately handle discovery, missing methods and diagnostics. Active minor can exceed the embedded copy. Equal-minor 4 copies may differ in scrolling support.

Consolidate shared portions of 116 lines via LibraryVersions and VersionReport plus a small host-side preflight that works when LTT is absent. Keep host fallback decisions and labels.

**Acceptance**

About and copyable diagnostics agree on module, shipped minor, known source, active minor and feature availability after load. Never infer active SHA from embedded SHA. Exercise missing, older, equal with missing method, newer, failed lookup and rollback in both orders. Missing optional features degrade without disabling unrelated actions.

**Dependencies**

Consume [libthatthat #22](https://github.com/NullStatBonus/wow-libthatthat/issues/22) inventory. Reuse existing APIs. No parallel registry or automatic upgrade.

**Consumers**  [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) · [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [dontdothat #117](https://github.com/NullStatBonus/wow-dontdothat/issues/117) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817)

### Expose supported button, focus and exact-value editing operations · [#24](https://github.com/NullStatBonus/wow-libthatthat/issues/24)

**P1 · 1.0.9 candidate · LTT · effort / compatibility risk M / medium**

ST UI/Widgets.lua (73–109) reparents shared.buttons[1], replaces label methods and adjusts child anchors. UI/Settings.lua (549) reaches into money inputs. KT Core/Adapter.lua (475+) overlays an EditBox on row.amount and wraps Refresh. Internal layout changes can break editing and focus.

Remove button extraction, private input traversal and KT A.EditPercent overlay where equivalent. Preserve ST model IDs, currency conversion and KT validation.

**Acceptance**

Prove a single button can resize, relabel, disable and receive focus without detachment. Focus a requested gold, silver or copper input through a supported operation. Opt-in exact numeric entry shares slider limits, step, error and getter. Enter commits once, Escape cancels, rejection restores, hidden controls lose focus. Both pilots use zero private child edits for these paths.

**Dependencies**

After [libthatthat #13](https://github.com/NullStatBonus/wow-libthatthat/issues/13) and [libthatthat #20](https://github.com/NullStatBonus/wow-libthatthat/issues/20). Reuse existing actions and Focus wherever sufficient. Deliver each operation only with its pilot.

**Consumers**  [sellthat #73](https://github.com/NullStatBonus/wow-sellthat/issues/73) · [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64)

### Compose compact tracker rows with an independent secondary action · [#25](https://github.com/NullStatBonus/wow-libthatthat/issues/25)

**P1 · 1.0.9 candidate · LTT · effort / compatibility risk M / medium**

NewTracker uses a 160×120 minimum and 46-high rows. CV Tracker.lua uses width 130 and rows starting at 16 that grow. CT UI/Tracker.lua uses 20-high rows, 14 per page and a separate expand affordance. Fixed geometry wastes screen space.

Replace common row measurement, hit regions, reuse and action layout. CV retains arrow, routing and targeting. CT retains paging policy, row menu, secure Run and combat handling.

**Acceptance**

Default dimensions unchanged. Fit a 130-wide CV sample and 14 CT rows at width 380. Reflow long text at both scale extremes. Separate focus, tooltip and disabled reason for secondary action. Each click fires exactly one current callback after reuse. No protected frame creation, reparenting or movement by LTT.

**Dependencies**

After [libthatthat #16](https://github.com/NullStatBonus/wow-libthatthat/issues/16). Approve both host examples before promoting a shared primitive. Preserve existing trackers until parity.

**Consumers**  [closestvendor #104](https://github.com/NullStatBonus/wow-closestvendor/issues/104) · [checkthat #817](https://github.com/NullStatBonus/wow-checkthat/issues/817)

## Shared screen space and later decisions

[#122](https://github.com/NullStatBonus/wow-dontdothat/issues/122) · P0 · host defaults and shared regression · S / low. Simultaneous real preview commands on simulated Era and Forever put KT, DDT and CV 140, 160 and 200 px below the top. Vertical intersections were about 26–27 px and 34–35 px at defaults. Check rectangles in [libthatthat #19](https://github.com/NullStatBonus/wow-libthatthat/issues/19), both load orders, each addon alone, all pairs and all three. Require zero intersection for supported default stacks, no off-screen text, stable repeated previews and exact preservation of moved anchors after reload. Record larger scales and long translations separately.

If default placement still fails under supported combinations, pilot opt-in LTT reservations with two hosts. Recompute on scale/resize, release on hide or error, preserve manually placed windows and degrade locally when unavailable. No shared saved data, queue, sound or suppression policy. Keep Blizzard companion docking independent.

**P2 · 1.0.10 or later · LTT · L / high.** If host defaults fail, reuse the existing LibStub instance to reserve rectangles among willing hosts. Existing companion ownership is keyed by Blizzard host and does not cover free notices. Replace duplicated collision offsets only after proving KT, DDT and CV can coexist with no required peer. Test old providers, both orders, simultaneous bursts, 50–200% scale, safe bounds, cleanup and manual positions. If space runs out, report lack of space to the host. Do not take over queues or automatically reposition unrelated trackers.

**P2 · flexible dialogs · LTT candidate under DDT #117 · M / high.** DDT alone currently demonstrates a third decision. Keep its Blizzard popup. If an approved second host needs this, compose an optional named action with the bounded #14 body. Retire only custom button layout, preserve the old two-action contract, and verify accept, optional Always Allow, cancel, hide, Escape, disabled reason and changed eligibility yield at most one current host callback. No default destructive choice. Never persist permission in LTT.

**P2 · chart data preparation · ST #73 · S / medium.** ST UI/Widgets.lua:656 reconstructs rows from Plot.Layout dots and gaps for NewChart. Try feeding source rows directly on the shared path to save allocations. Remove the round trip only if gap tooltips, guides, selection, timestamps, money formatting and fallback match on empty, sparse and dense samples and refresh timing improves. Keep numeric-zero IDs and synthetic selection semantics in ST. No second chart abstraction.

**P2 · test registration · shared starter #26 · S / low.** Compare CT detection, registration, slash commands and report handling in KT/ST integration modules and CV/DDT CheckThat.lua. Put one minimal optional integration example in the starter. Replace copied boilerplate only where two adopters can register once with CT present, absent or loaded late and preserve distinct command names. Keep CT-specific helpers with CT tooling.

## Adoption amendments

**keepthat [#82](https://github.com/NullStatBonus/wow-keepthat/issues/82)** · [keepthat #58](https://github.com/NullStatBonus/wow-keepthat/issues/58), [keepthat #61](https://github.com/NullStatBonus/wow-keepthat/issues/61), [keepthat #63](https://github.com/NullStatBonus/wow-keepthat/issues/63) and [keepthat #64](https://github.com/NullStatBonus/wow-keepthat/issues/64) remain closed. The reviewed release/keepthat-1.0 checkout at 08dec92 embeds minor 6 despite the later adoption plan. Record the extracted ZIP’s shipped hash and minor, the approved pin and the active winner separately. Preserve v3 scope, native profiles and Materials Tree default with Ledger and Gallery switching.

After [libthatthat #20](https://github.com/NullStatBonus/wow-libthatthat/issues/20) and [libthatthat #21](https://github.com/NullStatBonus/wow-libthatthat/issues/21) are released and independently approved, replace the four row substitutions and preview.Refresh patch in Options/Appearance.lua. Test 50–200%, disabled reasons, position-only reset, explicit Play, live Ace picker updates and stale responses. Keep A.EditPercent until [libthatthat #24](https://github.com/NullStatBonus/wow-libthatthat/issues/24) covers exact entry. Test alone and with ST in both orders using [libthatthat #19](https://github.com/NullStatBonus/wow-libthatthat/issues/19). Accept when old saved values survive upgrade and rollback, no duplicate writes occur, preview matches display and no private row or fill mutation remains in migrated paths. Packaging work follows [libthatthat #22](https://github.com/NullStatBonus/wow-libthatthat/issues/22) and [keepthat #14](https://github.com/NullStatBonus/wow-keepthat/issues/14).

**sellthat [#73](https://github.com/NullStatBonus/wow-sellthat/issues/73)** · Keep approval 73.1 on 1.0.7 and [sellthat #67](https://github.com/NullStatBonus/wow-sellthat/issues/67) as history. Test unchanged UI/Widgets.lua with an independently loaded candidate under [libthatthat #19](https://github.com/NullStatBonus/wow-libthatthat/issues/19). Require one dropdown arrow, correct short/long Finance overflow, reachable totals and a drawer that reopens after render errors ([libthatthat #15](https://github.com/NullStatBonus/wow-libthatthat/issues/15), [libthatthat #16](https://github.com/NullStatBonus/wow-libthatthat/issues/16) and [libthatthat #18](https://github.com/NullStatBonus/wow-libthatthat/issues/18)). Only retire dropdown and W.ScrollOverflow shims once the supported provider or tested fallback covers them. Keep right-facing navigation and merchant docking.

Evaluate [libthatthat #21](https://github.com/NullStatBonus/wow-libthatthat/issues/21) and [libthatthat #24](https://github.com/NullStatBonus/wow-libthatthat/issues/24) separately before removing button extraction and private money focus. Compare direct chart rows against Model/Plot.lua for gaps, hover and fallback before deleting any conversion. Preserve SellThat’s flow and host ownership of transactions. [sellthat #102](https://github.com/NullStatBonus/wow-sellthat/issues/102) and [sellthat #97](https://github.com/NullStatBonus/wow-sellthat/issues/97) proceed independently.

**closestvendor [#104](https://github.com/NullStatBonus/wow-closestvendor/issues/104)** · Use [libthatthat #20](https://github.com/NullStatBonus/wow-libthatthat/issues/20) and [libthatthat #21](https://github.com/NullStatBonus/wow-libthatthat/issues/21) as pilots for 50–200% scale, HUD text minimum 20%, optional icon and independent opacity. Keep current HUD until [libthatthat #25](https://github.com/NullStatBonus/wow-libthatthat/issues/25) fits width 130, rows growing from 16, separate selection and explicit waypoint action. Test notice coexistence with KT and DDT under [dontdothat #122](https://github.com/NullStatBonus/wow-dontdothat/issues/122) and [libthatthat #19](https://github.com/NullStatBonus/wow-libthatthat/issues/19). Preserve moved anchors. Pilot [libthatthat #22](https://github.com/NullStatBonus/wow-libthatthat/issues/22) on both manifests. [closestvendor #115](https://github.com/NullStatBonus/wow-closestvendor/issues/115) remains a separate host purchase fix. Never make navigation or buying an LTT side effect.

**dontdothat [#117](https://github.com/NullStatBonus/wow-dontdothat/issues/117)** · Use [libthatthat #20](https://github.com/NullStatBonus/wow-libthatthat/issues/20) and [libthatthat #21](https://github.com/NullStatBonus/wow-libthatthat/issues/21) for the actual 50–200% appearance range. Verify [dontdothat #122](https://github.com/NullStatBonus/wow-dontdothat/issues/122) with simultaneous CV and KT notices under [libthatthat #19](https://github.com/NullStatBonus/wow-libthatthat/issues/19). Keep the existing three-choice item StaticPopup including optional Always Allow. Use LTT two-action confirmations only where equivalent after [libthatthat #14](https://github.com/NullStatBonus/wow-libthatthat/issues/14). Exercise cancellation, Escape, stale requests and exactly one eligible host callback. Recheck bundle and price under [dontdothat #121](https://github.com/NullStatBonus/wow-dontdothat/issues/121) independently. No LTT purchase or policy logic.

**checkthat [#817](https://github.com/NullStatBonus/wow-checkthat/issues/817)** · Use [libthatthat #20](https://github.com/NullStatBonus/wow-libthatthat/issues/20) for 50–200% scale without requesting unsupported movement or picker callbacks. Keep checklists and reports on ordinary shared rows and test shrinking lists under [libthatthat #16](https://github.com/NullStatBonus/wow-libthatthat/issues/16). Pilot [libthatthat #25](https://github.com/NullStatBonus/wow-libthatthat/issues/25) only after 14 rows at 20 high, paging and independent expand/menu actions work. Keep UI/Card.lua secure Run host-owned and unchanged in combat. Distinguish CheckThat as the runner from CheckThat as a loaded addon under [libthatthat #19](https://github.com/NullStatBonus/wow-libthatthat/issues/19). Test both roles, standalone packaging under [libthatthat #22](https://github.com/NullStatBonus/wow-libthatthat/issues/22) and About under [libthatthat #23](https://github.com/NullStatBonus/wow-libthatthat/issues/23).

## Host safety and optional connections

Keep these release decisions independent of LTT. Code inspection supports the hazards below. The transaction examples come from the research notes and existing issues. They were not replayed in this review. Add the real pairs to #19 after the basic matrix. No host validation should be removed for the sake of reducing line count.

| Host priority, effort / risk | Evidence and value | Acceptance and removable work |
|---|---|---|
| ST #102 with KT · P0 S / medium | Core/Core.lua NextUnstagedSell needs current protection at staging. Avoid acting on stale marks. | Mark a selected 20-bar stack protected before staging. Require zero staging calls, with an unchanged control still working. Reuse the host’s eligibility predicate. No actual auction sale inferred. |
| DDT #121 · P0 S / high | Intercepts/Merchant.lua:75–85 rereads the quote without comparing bundle size. Prevent unexpected spend. | Ten units at 1,000 per bundle changing from five to one cost 5,000 instead of 1,000. Reject stale acceptance, zero purchase calls, fresh valid request once. Replace partial comparison with a complete host quote check. |
| CV #115 with DDT · P0 M / high | Ammo.lua and Reagents.lua loop while Adapter.lua treats successful invocation as completion. A guard can defer orders. | With warnings on, approve three 200-arrow requests without losing or doubling any. Cancel, timeout or changed stock stops safely. With warnings off, normal three orders still work. Remove reliance on synchronous completion. |

Optional P2 host experiments follow safety work. No LTT APIs or hard dependencies. Each must behave as before when the other host is absent.

- KT → ST protection reason (S / low). Explain why a stack is protected without duplicating policy. Retain protected, unprotected and unknown. Never infer surplus from incomplete counts. Test all three and unchanged fallback.
- DDT → ST mount reserve (M / medium). Avoid entering the same budget twice. With 110 available, 100 reserved and 25 spending cap, allow at most 10 when opted in. Preserve the normal cap when off. No transfer of funds or new shared state.
- DDT → CV vendor lookup (S / low). Save a manual search after a declined eligible auction. Only explicit selection opens one matching result. No automatic waypoint or purchase. No action on unknown items or missing CV.

## Success measures

Proposed release measures, to calibrate before refactoring

- Record production lines removed minus replacement lines per migrated path, excluding embeds, tests and generated files. Target ≥25% net reduction in migrated adapters, zero row substitutions or preview overrides for KT, zero dropdown and overflow shims on ST’s supported path. Count retained fallbacks separately.
- Time two clean first-feature builds with identical requirements, current process vs starter. Include both manifests, localization, diagnostics, package and tests. Target ≤30 minutes and ≥50% less hands-on time. Track manual edits and approval wait separately.
- Compare same-tool ZIPs and installed bytes per client against identical hosts with 1.0.7. Target ≤5% compressed addon growth and ≤10% LTT runtime growth for 1.0.8. Explain any exception before release. No test assets in packages.
- On the same client and hardware after warm-up, compare 5 runs of 100 refreshes and 100 open/close cycles. Target p95 CPU ≤110% of baseline, no growing frame, handler or timer counts after pooling, no new idle polling and ≤5% retained memory growth after GC. Native profiling and native visual checks are separate from offline results.
- Require 24/24 core compatibility cells, 4/4 coexistence runs with no new failures and zero known overlaps once DDT #122 lands. Track actual vs planned pins and archive hashes for every adopter.

Baseline opportunities include 97 lines in two pin scripts and 116 lines in two library adapters. These are inspection pools, not promised deletions. The 1.0.7 Lua file measures 161,795 raw bytes and 38,764 bytes with zlib level 9, versus 130,140 and 31,141 for minor 6. This is a compression proxy. Record actual ZIP size, runtime, memory and timed onboarding baselines before implementation. Inventory misses currently affect 5/5 trees. Target zero misses across ten manifest paths.

**First decision** · Capture #19 against the unchanged hosts and start #12 and #14 in parallel. They protect saved choices and player control. Then prove #20 and #21 eliminate KT patches before the next three adopters copy them.
