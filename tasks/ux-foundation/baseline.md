# Foundation review · baseline and M1

[Open the interactive gallery](../../docs/foundation/index.html) · [Measurements](measurements.md) · [40 flows](audit.md) · [Delivery checklist](todo.md)

## Owner decisions

20 December 2026. Keep the author-guide PR #91 separate. Pause at each milestone for the owner's decision. Resolve independent design and release findings. Merge only after green CI and both simulated clients. Pin the merged commit and runtime hash without tagging. Deliver one combined review build to the owner. Live evidence remains unverified until the owner tests it. After LTT ships, refresh the five audits, update or create each integration issue and migrate all five addons, including private SellThat. The scope is every addon-owned screen, control, notification, fallback and action surface. Preserve native security boundaries and ownership of actions, policy and saved data.

## Baseline evidence

CheckThat 1.5.0 ran [the frozen LTT 16 revision](https://github.com/NullStatBonus/wow-libthatthat/commit/617f688f80f56a14695883863dc699a361852948) on simulated Era 1.15.9.71313 and Forever 1.60.1.71427. The WoW mount was disconnected. No game directories or saved settings were used. UX-1, UX-2, UX-6, UX-9 and UX-10 govern M1. Reviewed [#50](https://github.com/NullStatBonus/wow-libthatthat/issues/50), [#51](https://github.com/NullStatBonus/wow-libthatthat/issues/51), [#52](https://github.com/NullStatBonus/wow-libthatthat/issues/52) and open [#87](https://github.com/NullStatBonus/wow-libthatthat/issues/87).

| Probe | Observed on both clients | Decision |
| --- | --- | --- |
| [UX05–06 input](../../tests/foundation/input/README.md) | 9 passes, 5 failures per client. Low confidence due to the failures. After Escape, entering combat while hidden and reopening, a visible receiver kept propagation off for W, Space and 1. Action menu, confirmation, standalone window, settings and collection inspector all reproduced it. | First fix. Reject stale keyboard capture at the point of reuse. Prefer a safe refusal with a reason where a popup cannot open safely. Keep normal input after combat. Keep #87 open for the live replay. |
| Idle tracker and grouped controls | No capture on registration or after ordinary release. A negative control detected an armed receiver. Grouped controls passed when the simulator delivered the normal combat event. | Keep regression coverage. Avoid an unproved change to the tracker. |
| [UX01–04](../../tests/foundation/surfaces/README.md) | Shared import composition worked. Real registered groups still produced Ace controls, child pages and a stock confirmation. | Prove the native import and copy paths in M1. Bind the remaining registered fields in M3. |
| [UX07–08](../../tests/foundation/surfaces/README.md) | Responsive composition, sorting, filtering and item identity worked in the small example. Simulated scrolling needed an explicit re-render. | Verify real rebind behavior and dense layouts in M4–M5. All six surface probes passed per client at partial confidence. |
| Packaging | The 16 inventory accepted a main script moved ahead of LibStub. Foundry can report the host TOC version. CallbackHandler can silently fall back to no notifications. | Validate execution order, actual module identities and abilities before opening storage. Treat a missing notification service as an error for generated settings. |
| Engineering checks | Existing standard, starter, policy and Ace suites passed, including 76 settings tests across the two simulations and eight predecessor rollback pairs. The new historical probes are separate. | Convert reproduced failures into candidate regressions. Never count a known failing baseline probe as a green candidate. |

The [cost record](measurements.md) freezes source spans and denominators. The v16 starter includes 301,811 bytes of Ace GUI and configuration directories. Five scripted builds had a median generation time of 0.136 seconds. Those figures do not measure author effort or predict native performance. Budget remains 59–94 engineering days for the LTT work, excluding host migrations. Review that range after the first real service builds.

**Dependency evidence.** Ace3 commit `ac3d1225037e0dc74e025a72342c0f7824aae147` supplies standalone AceDB 40 and CallbackHandler 8. The [Foundry 1.0.118 ZIP](https://github.com/Royaleint/Foundry/releases/download/v1.0.118/Foundry-1.0-v1.0.118.zip) matched SHA-256 `5a10fef7dc4705b2861501bb15d3be2291b8189fd6962f4fc23f8fd8f29f90b0`. Both interfaces are declared. Use the bootstrap, Events and Lifecycle in order with the MIT license. Check core API 7, Events 2 and Lifecycle 4 individually. Initial callbacks can run synchronously. Preserve the host version and store the exact dependency hash separately. Static inspection does not certify the generated packages.

## Interactive decision

The merchant example starts with three bundles of 200 arrows each, 5s per bundle, 15s total. Review and approve one bundle in two clicks. Submitting takes a third action and leaves the result pending. One changed quote, unknown price, exhausted stock, cancelled approval or merchant close must block submission. Simulate a second question and require explicit deferral. The trace distinguishes writes, submissions and observed events. No transaction is possible.

**A · Combined is recommended.** agy Neon and the independent adversarial reviewer selected A separately. Both actions are visible in a single screen. B hides the recent plans behind a disclosure. C asks for the source first. Use the same valid code `TRAIL-17` in all three. A recent selection fills the draft in one action. Only Import commits. Cancel clears the draft. The copy example must leave the editor usable.

Review findings corrected before handoff include retaining submitted prices and quantities, disallowing impossible partial results, selecting the last eligible profile, preserving profile data across package changes, returning focus after dismissal and keeping a second report nonmodal. This is a browser rehearsal. Package selection, persistence, combat and counters are simulated. The [browser test](../../tests/foundation/browser.cjs) covers the six examples, 48 layout cases and 36 narrow-screen interactions.

**Proposed targets.** Compare 340, 580 and 940 px views with 80%, 100% and 125% browser scale. Target 24 × 24 UI units for actions, 4.5 to 1 text contrast and 3 to 1 for meaningful edges and focus. Use long German, Russian and Chinese action labels and bright, dark, transparent and grayscale conditions. Browser scales are test factors. The smallest supported live scale and native contrast remain to be confirmed on each client.

## Guardrail decisions

- Verify package ownership, reachable modules, checksums, TOC and nested XML order. Test a skipped dependency, early startup and a zero-observation input. Add a policy only for facts that a repeatable evidence producer can establish.
- For keyboard and decision regressions, require measured state transitions from real Lua paths. Mutate the release behavior to verify the harness fails. A source string or a browser image cannot establish event delivery.
- Keep visual hierarchy and click effort under human review. At each release, record what failed, the enforcement mechanism, a negative test and any native cases outstanding. Keep the owner checks independent of consumer repositories.

**Approval state** · The owner approved B6 and M1 on 20 December 2026 and selected A · Combined after reviewing the gallery. The next owner checkpoint is M2.
