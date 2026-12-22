# Shared player experience · LTT roadmap

**Approved** · [Player experience v1](../UX-CONTRACT.md) · [Contract #50](https://github.com/NullStatBonus/wow-libthatthat/issues/50) as of 19 December 2026, 01:04 UTC · [LTT baseline c29cbf8](https://github.com/NullStatBonus/wow-libthatthat/commit/c29cbf81587cf04475aa098e9bb1f8f3fbab5b09) · [Release roadmap](../../ROADMAP.md)

Give a returning player three answers at the point of action. What needs attention? What exactly will happen? How can I back out? Routine play stays quiet. Deliver the working examples, checks and any demonstrated shared fixes in LTT before changing production addons. The owner reviews the combined result once.

## LTT reference work complete

Issues #50–59 closed with the six checkpoints below. The owner tested the [combined build](../COMBINED-REVIEW.md#native-results) and reported no corrections. All nine **/lttux** tasks use the existing minor 12 runtime. The [evidence matrix](../COMBINED-REVIEW.md#evidence-for-adoption) distinguishes the working examples from failures in pinned addons. Use the [contract checklist](../ADOPTION.md#contract-v1-in-each-integration) for each independent adoption review.

| Checkpoint | Delivery |
| --- | --- |
| A | [#60](https://github.com/NullStatBonus/wow-libthatthat/pull/60) contract, [#61](https://github.com/NullStatBonus/wow-libthatthat/pull/61) compatibility and [#62](https://github.com/NullStatBonus/wow-libthatthat/pull/62) visual review |
| B | [#63](https://github.com/NullStatBonus/wow-libthatthat/pull/63) decisions and amounts |
| C | [#64](https://github.com/NullStatBonus/wow-libthatthat/pull/64) item protection |
| D | [#65](https://github.com/NullStatBonus/wow-libthatthat/pull/65) channels and simultaneous notices |
| E | [#66](https://github.com/NullStatBonus/wow-libthatthat/pull/66) settings, Move and Dock |
| F | [#67](https://github.com/NullStatBonus/wow-libthatthat/pull/67) [practice and combined review](../COMBINED-REVIEW.md#preview-boundaries) · [#58][58] and [#59][59] |

## Delivery order

GitHub issues hold the full acceptance criteria. Each row below is a merge checkpoint. Split a checkpoint into small PRs when the examples, tests or shared fixes can be reviewed separately. Include the relevant #50 clauses, proof and remaining limits in every PR.

| Order | Player task and issues | Depends on | Proof required to advance |
| --- | --- | --- | --- |
| A | [#50][50] contract, UX-10 compatibility and the first [#59][59] review checks | Current pins | Publish all ten clauses and demonstrate that incompatible evidence and unreadable controls fail the checks. |
| B | [#51][51] approve one purchase and [#52][52] understand amounts and uncertainty | A | Every request has an outcome. An approval covers at most the exact quantity and price shown. Test stale scope and Escape here. |
| C | [#53][53] read protection before price | B | Both tooltip orders give the same advice. No excluded item gets a sell recommendation. |
| D | [#54][54] mute or change a notice, then [#55][55] receive three at once | B, C | Preserve effective preferences. Reproduce both old collisions and keep an incoming decision reachable. |
| E | [#56][56] change a setting or profile, then [#57][57] move and dock windows | B, D | Controls and commands agree. Cancel and old callbacks cannot change a different scope. A short merchant remains usable. |
| F | [#58][58] try a sample safely, finish [#59][59] across all tasks | B–E | Interrupt every sample with real input. Replay the full suite, package one test addon and publish the remaining native checks. |

## A · Establish the review and test rules

[Contract PR #60](https://github.com/NullStatBonus/wow-libthatthat/pull/60) · [CheckThat 1.4 → 1.5 replay and frozen plans](../COMMUNICATIONS.md#frozen-checkthat-replay) · The compatibility fixtures cover an independent addon on both clients and DDT’s Forever-only trainer step. These results apply to the pinned integrations.

[Visual roles and selection record](../VISUAL-ROLES.md) · [Working examples](../ux-review.html) · [Browser checks](../../tests/ux/browser.cjs)

1. Publish the reviewed v1 text in `docs/UX-CONTRACT.md`. Preserve UX-1 through UX-10, examples, host exceptions, issue map, evidence procedure and version rules. Link it from [ADOPTION](../ADOPTION.md) and [COMMUNICATIONS](../COMMUNICATIONS.md). Record the source revision. Close #50 on publication of the reviewed contract and map. Track work and native outcomes separately in #51–59 and [#1][1].
2. Begin UX-9 now. Publish the visual roles and keyboard procedure, with a functional browser comparison and repeatable failures for clipped exact totals, covered exits and focus lost after Cancel. Apply it to B–F. A final pass in F checks the combined experience.
3. Start UX-10 with [the existing plan checks](../../tests/communications.py), [evidence reader](../../tests/trackers/test_evidence.lua) and [#42][42], #43 and #44. Validating YAML alone misses saved runs and previously compiled plans. Keep chat, reviewed support copy, local logs and test evidence separate. Verify copy scope, redaction, confirmed clears and legacy commands.

| Change under test | Required comparison |
| --- | --- |
| CheckThat upgrade alone | Freeze prior addon, bridge, inputs, matching plan, already compiled artifact and saved run. Replay unchanged on the baseline and a newer pinned harness. Include a third-party fixture. Compare calls, evidence, verdict and recovery, including a negative case. No recompilation. |
| Revised addon example, bridge or plan | Test the revised combination against its declared requirements. Assert the effect separately from the evidence. For example, a declined training purchase makes zero purchase calls even if a new plan uses a fact instead of a log line. |
| Missing, late or older CheckThat | Preserve ordinary play. Expose unmet test requirements. Missing evidence stays unverified. If both sides change, run both comparisons above. |

CheckThat owns backward compatibility. Use its real replay fixtures and published interfaces. No harness changes or new mandatory dependency. Keep the prior integration runnable without requiring a revised host to emit obsolete messages.

## B · Spend exactly what was approved

[Merchant handoff and status reference](../MERCHANT-REVIEW.md) · [Interactive test addon](../../samples/Decisions.lua) · [Host assertions](../../tests/communications/test_amounts.lua)

- **UX-1** · Extend [merchant tests](../../tests/communications/) with a safe reference path alongside the original host reproductions. Drive three requests for 200 arrows each at 500 copper. Show 600 for 15s in the plan and 200 for 5s in the question. Account for every request, including explicit deferral when `NewConfirmation.Open` returns `busy`. Never replay a decline. Test two clicks, stale callbacks, A → B → A, Escape, merchant close and reopen. Revalidate at click time. Change a five-unit bundle to one before each approval path and require zero purchases and zero exception writes.
- **One decision owner** · Keep DDT’s secure three-action question and label persistent scope and duration. Exercise the two-action control, `canConfirm`, Cancel, close and legacy fallback separately. Distinguish submission from settlement. Recheck KT protection before staging. Re-review a changed sale selection. Count partial proceeds once in both bag and money event orders and retain unsold stacks.
- **UX-2** · Add a state and amount reference beside `NewStatus`. Reuse the same fixtures across Settings, review rows, tooltips and receipts. Distinguish disabled, unsupported, missing provider, loading, incomplete, stale, no matches, failure and measured zero. Refresh text and recovery together without a scan, retry or transaction. Check KT’s eight in bags with unknown then empty bank, ST’s 200c received against 80c cost, and absent cost. Cover unknown, zero, ±1c, 99c, 1s and 1g 2s 3c, exact totals, signed estimates, time and distance units. Hosts own arithmetic, thresholds and valid recovery actions.

**Checkpoint** · Exercise B with peers absent and present, both load orders and old UI. Record spend, stage, exception and settlement counts independently of displayed copy. Exercise the same scope change and top-layer dismissal in D–F.

## C · Read protection before price · UX-3

[Priority map and in-game exercise](../ITEM-PARITY.md#protection-before-price--53) · [Reference composition](../../samples/ItemAdvice.lua)

Use the [item hooks](../ITEM-PARITY.md) and KT’s existing materials priority 10. Pair them with an ST market section at 20 in a reference composition. Check the real integration flag, active mark, unavailable or unknown protection, disabled integration and either provider absent. Priority is presentation only. The seller must recheck before acting.

Show an essential warning without Shift. On Shift add known stock, missing stock, price basis and age. Compare normal and comparison tooltips, both registration orders, stationary Shift, rebuild, reused bag slots, a late reply and an older provider’s next-rebuild fallback. Assert one heading per section, original links and counts, no invented verdict, no stale tint, no hover scan or forced clear. Keep native layering and redraw evidence tied to #39 and #40.

## D · Keep notices useful without drowning out a decision

[Migration table, measured bounds, layout selection and native checklist](../NOTICES.md) · `/lttux` → Alerts and Corners

1. **UX-4** · Build the migration table and runnable examples around `NewSoundPicker` and existing notice controls. DDT can retain chat with sound and banner off. CV keeps Warning for existing users without a style, Toast for fresh installs and chat-only preferences. KT keeps None, muted, missing pack and disabled live loot distinct. Test missing keys, explicit false and a second reload. Play once on the chosen channel or show why unavailable. Check one style, at most one cue per event, independent recap, unchanged protection and no migration that turns sound on. Repaint, resolve, recur, defer through combat and change scope.
2. **UX-5** · Extend [the current height check](../../tests/consumers/test_hosts.lua) into a bounds report. Reproduce KT 140–187, DDT 160–235 and CV 200–271 at 0.25s. Require both old overlaps as a negative control. Try [DDT #122][ddt122] Y −288 as one input. Measure actual rectangles during entry, stacking, wrapping, expiry and release. Use pairs and all three, both orders, scale extremes, short screens, translation and a real decision during a preview. Cover private-source-free fixtures and the pinned hosts.

**Checkpoint** · A decision keeps its action and exit. Drop the sample first, then stale information. Defer lower-priority live information and recheck before showing. Document layouts where defaults fail. Reload a deliberately overlapping custom anchor unchanged. Reset one position only. Check for invisible input blockers. The earlier Y −288 trial cleared other previews by at least 12 units in four offline cases. Scale and translation still need proof. The host owns any default change. A positioning service needs evidence that defaults and host fallback both fail.

## E · Change a setting or position and get back safely

[Scope, commands, placement and merchant return](../SETTINGS-RETURN.md) · `/lttux` → Home, Move and Dock

1. **UX-6** · Extend [real Ace3 tests](../../tests/ace/test_settings.lua) and host command checks. Cover fresh login, upgrade with buying off and custom positions, reload, switch and rollback. Home shows effective automation, scope, exceptions and recovery. Explain a material change once. Check Home first, eligible features and Appearance, integrations when present, then Addon with optional Advanced, supported Profiles and About last. Compare sidebar, compact and keyboard navigation, aliases, nested links and a single safe fallback with a reason.
2. **Command parity** · Compare CV style changes in UI and slash commands. Preserve character scope, bare `/cvn`, ST’s bare report, `/st settings` and preset Undo. In KT accept 80, reject 101 and keep the search and all four Leveling/Endgame combinations. Test public keys, case, zero, disabled values, missing or trailing arguments and Cancel. Require one refresh on success, zero writes on reads or rejection and an authoritative reread without blind retries. Exercise profile copy, switch, reset, delete, DDT test exit and obsolete callbacks without changing other progress, stock, marks, vendors, trades or evidence.
3. **UX-7** · Reuse [Move](../../tests/move.lua) and [the companion sample](../../samples/Integration.lua). Save once, cancel on Escape, lock, owner change, hide or live interruption. Reject delayed Done. Reread on save failure. Preserve supported drag shortcuts, KT click-through and DDT actions. Clamp controls on scale or display change without rewriting a valid saved anchor. Verify position-only reset.
4. **Merchant return** · Register KT and ST companions in either order, together and alone. Force right, left, one-panel cycling and neither side fitting. Keep Blizzard accessible, recover when space returns and bound panels to the host. Check long rows, nested wheel scrolling over rows, reachable actions, return focus, filter, selection and scroll. No accidental selection or sale, duplicate callback or merchant close.

## F · Interrupt a sample and return to play

- **UX-8** · List supported samples, use labeled synthetic data and the live renderer in isolation. Compare opacity, color, scale and wrapping with live alerts off. KT tint and toast cannot mark or change stock. DDT cannot buy, train, create an exception or advance progress. ST report actions cannot trade, scan or consume Undo. CV focused previews cannot navigate. Its existing route demo restores only a waypoint it still owns.
- **Interruption** · Start twice, present a live question, fire old timers, press Escape, close, switch profiles and reopen. Check completion, Back, Skip, replay and missing targets in existing guides. Keep practice separate. Spy on actions and storage with no peers and with fallback. A sample must fail to satisfy a real plan assertion. No new onboarding tour.
- **Combined review** · Run UX-9 against the actual LTT examples through a complete player task, including invalid input and recovery. Deliver one `LTTReleaseCheck` ZIP with focused cases, a short in-game checklist and the clause matrix. Record native results after owner testing, then decide corrections and production integration timing.

## Review and merge rules

**Every design review starts with #50.** Read the live issue and compare with the accepted contract revision. Record affected clause IDs, design goal, host exceptions, scenarios, rejected options and evidence. Resolve differences explicitly. Preserve clause IDs. Changing a guarantee requires compatibility review, a new contract major and a migration path.

**Reviewer selection for LTT** · For each unresolved visual choice, build three working HTML alternatives with identical synthetic inputs and active controls. Open them in a browser. Have agy and an independent adversarial reviewer each choose and justify a candidate against #50 and #59. Require reproductions for objections. Reject unsafe candidates regardless of preference. Resolve disagreement with a focused test, revise and repeat if none pass. Record both opinions and the decision. Reuse settled visuals. Production addon UI remains behind the [separate owner review](../ADOPTION.md#browser-approval-before-addon-implementation).

**UX-9 checks from A onward** · Compare DDT’s question, ST’s merchant review and KT’s explanation. Start with client fonts, a 4-unit grid, 8/12-unit padding, 16-unit section gaps and expandable 280 × 40 informational and 320-wide decision examples. Check 340, 580 and 940 px, short heights, supported scales, long German and Russian, Chinese, links and zero, singular and plural quantities. Test light and dark scenes, grayscale, mute and zero background without residual edges. Preserve text and icon opacity, user colors and distinct category, verdict and warning meanings. Require visible focus, a non-hover path, reachable Close and Cancel, top-layer Escape where supported and restoration to the invoking control. Protect gameplay keys and secure controls.

**Evidence** · For every applicable clause record pass, fail, unverified or inapplicable with reason, consumer revision, client, plan and harness versions, surface, locale, active provider, order and source of proof. Separate the intended reference, real host observation and native result. Use simulated endpoints only. Verify absent peers, both LibStub orders, late or older features and rollback. A missing widget retains a safe path. A missing permission check blocks the action.

**Release boundary** · Use existing controls first. Keep decisions, saved data, localization, profile scope, transactions and protected input in the host. Require a failing consumer case and OpenSpec change for a runtime fix. A new optional helper needs the same unmet need demonstrated in two consumers. No global broker, shared database or required suite. Documentation, tests and examples keep minor 12. Each changed runtime gets a separate compatible minor, frozen predecessor, refreshed checksums, packaging and rollback tests per [CONTRIBUTING](../../CONTRIBUTING.md). No release tag or production rollout follows from approving the roadmap.

**Merge gate** · Run focused tests, `make test`, and applicable `make test-ace`. Require current-head LTT CI, including CheckThat offline on Classic Era and WoW Forever and packaging. From minor 16 all consumer checkouts, private SellThat checks and `make test-consumers` are manual. Wire new checks into CI. Prove each new regression check catches its negative control. Resolve review findings and merge each green PR. Update the roadmap, issue evidence and [adoption tracker][1] as work lands. Keep native font, sound, hit testing, scale, protected input and actual client performance unverified until observed.

## What the baseline proves

The [green baseline](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50421345526) uses [pinned checkouts](../../.github/workflows/verify.yml). KT `cbccea5`, CV `64f26c6` and DDT `a14f445` were branch snapshots at planning time. ST `8920ee9` and CheckThat `806f51e` also differ from their current default branches. Preserve the reproducible set and compare relevant current revisions separately. Never represent a fixture as shipped integration.

[CV #115][cv115] loses guarded orders, [DDT #121][ddt121] can accept changed bundles and [ST #102][st102] concerns auction staging after protection changes. Existing CI expects those failures to reproduce. Keep them visible alongside the safe reference. [ST #92][st92] is a closed vendor settlement regression. Keep its passing cases. A successful LTT example cannot close a host defect.

[1]: https://github.com/NullStatBonus/wow-libthatthat/issues/1
[42]: https://github.com/NullStatBonus/wow-libthatthat/issues/42
[50]: https://github.com/NullStatBonus/wow-libthatthat/issues/50
[51]: https://github.com/NullStatBonus/wow-libthatthat/issues/51
[52]: https://github.com/NullStatBonus/wow-libthatthat/issues/52
[53]: https://github.com/NullStatBonus/wow-libthatthat/issues/53
[54]: https://github.com/NullStatBonus/wow-libthatthat/issues/54
[55]: https://github.com/NullStatBonus/wow-libthatthat/issues/55
[56]: https://github.com/NullStatBonus/wow-libthatthat/issues/56
[57]: https://github.com/NullStatBonus/wow-libthatthat/issues/57
[58]: https://github.com/NullStatBonus/wow-libthatthat/issues/58
[59]: https://github.com/NullStatBonus/wow-libthatthat/issues/59
[cv115]: https://github.com/NullStatBonus/wow-closestvendor/issues/115
[ddt121]: https://github.com/NullStatBonus/wow-dontdothat/issues/121
[ddt122]: https://github.com/NullStatBonus/wow-dontdothat/issues/122
[st102]: https://github.com/NullStatBonus/wow-sellthat/issues/102
[st92]: https://github.com/NullStatBonus/wow-sellthat/issues/92
