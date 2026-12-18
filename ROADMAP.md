# LibThatThat release roadmap

**Current release** 1.0.8 · **Next target** 1.0.9 · [GitHub tracker #1](https://github.com/NullStatBonus/wow-libthatthat/issues/1)

The goal is for each addon to ship a consistent interface without copying widget code or requiring another addon. Release timing depends on compatibility evidence. Each addon chooses when to adopt a verified release.

| Target | Player and developer outcome | Release decision |
| --- | --- | --- |
| [1.0.8](#108-consolidation) | Settings reflect saved values and important actions stay reachable. | Required fixes first. Include appearance and previews together if both pilots pass. |
| [1.0.9](#109-reusable-controls) | Addons can customize controls and compact lists through supported APIs. | Ship each capability after consumer tests demonstrate which workaround it replaces. |
| [Developer tooling](#developer-tooling) | New addons start with working settings, tests and verified packages. | Publish independently of runtime releases. |
| [1.0.10 or later](#later-decisions) | Coordinate limited screen space and support additional confirmation choices where needed. | Conditional on evidence from multiple addons. No reserved release. |

## 1.0.8 consolidation

Shipped in [#27](https://github.com/NullStatBonus/wow-libthatthat/pull/27), including appearance and previews.

1. **Establish the baseline.** Run [#19] with unchanged KeepThat and SellThat embedding minors 6 and 7. Record the active provider in both load orders. Capture size, timing and memory before changing code.
2. **Protect player choices.** Fix stale picker writes [#12] and unreachable confirmation actions [#14] first. Restore rejected slider values [#13] and recover drawers after render failures [#18].
3. **Remove shared rendering defects.** Show one reliable dropdown indicator [#15] and hide scrollbars when content fits [#16]. Test with SellThat’s existing fixes still active.
4. **Make adoption reproducible.** Correct pin and rollback instructions [#17]. Document shipped and active versions separately.

**Appearance decision.** Include configurable fields [#20] and faithful previews [#21] if KeepThat can remove its replacement rows and preview repaint, and a Closest Vendor pilot preserves 50–200% scale, its 20% HUD text floor and optional fields. Existing callers must retain their defaults. If either pilot fails, move both issues to the front of 1.0.9 and release the fixes separately.

**Exit criteria.** Resolve #12–18. Pass all 24 standalone and mixed-version cases in [#19] across Classic Era and WoW Forever. Run four simultaneous notice scenarios with no new regressions. Track existing overlaps separately under [Don’t Do That #122](https://github.com/NullStatBonus/wow-dontdothat/issues/122). Verify the packaged runtime, checksum and rollback path before tagging.

## 1.0.9 reusable controls

Finish any deferred appearance work first. Evaluate each remaining change independently.

| Capability | Pilot and acceptance criteria |
| --- | --- |
| Version reporting and compatible fallbacks [#23] | After [#22], KeepThat and SellThat show the same shipped and active versions in About and diagnostics. Missing optional methods disable only the affected feature. |
| Button, focus and exact numeric editing [#24] | SellThat can relabel a button and focus each currency input without accessing private children. KeepThat can remove its percent editor overlay while preserving validation and cancellation. |
| Compact rows and secondary actions [#25] | Closest Vendor fits its 130-wide tracker. CheckThat fits 14 rows at 20 pixels each. Secondary clicks never trigger the primary action. Secure Run and waypoint behavior stay with the host. |

**Exit criteria.** Repeat the compatibility matrix with the previous release and candidate. Add each participating host as a real fixture. Demonstrate the supported path without private widget edits, measure the code removed and verify old-provider fallbacks. Defer any component that still requires a host to modify its internals.

## Developer tooling

See [the starter and package checks](docs/TOOLING.md) for [#22] and [#26]. Resolve both client manifests and nested XML, verify installed modules against registrations, then check the extracted ZIP. Require correct inventory across all ten manifest paths, including CallbackHandler. Prove a missing dependency, duplicate, modified byte or one-client omission fails verification.

Once [#19] and [#22] are available, publish the starter addon [#26]. Include Ace3, LTT, localization, host-owned profiles and settings, diagnostics, both manifests and CheckThat tests. Generate two differently named addons, install each alone and together, and verify both run without CheckThat installed. Keep build and test tools out of player packages.

## Later decisions

- **Notice placement.** Test improved host defaults first. If supported combinations still overlap, pilot optional space reservations across KeepThat, Don’t Do That and Closest Vendor. Require cleanup on hide, resize and failure. Preserve manually positioned windows and each host’s notification policy.
- **Flexible confirmations.** Keep Don’t Do That’s three-choice popup until a second host demonstrates the same need. Then evaluate an optional named action on the bounded confirmation body. Require exactly one eligible callback per completed decision.

## Rules for every release

- Preserve public APIs and the LibStub major. Publish each changed runtime with a new minor. Verify independent install, upgrade and rollback on both clients.
- Before visual implementation, open a functional addon-specific HTML mock with realistic synthetic data in a browser and record explicit owner approval. Repeat for material changes. Track native verification separately from simulations.
- Keep gameplay, transactions, protected actions, profiles and saved data in the addon. Prefer configurable components that preserve each addon’s workflow.
- Record results against the [success measures](docs/ROADMAP-1.0.8.md#success-measures). Proposed targets include 25% less migrated adapter code, a tested starter in 30 minutes or less, and no more than 10% growth in p95 refresh time.
- At release, record the tag, commit, runtime checksum and compatibility evidence in [#1](https://github.com/NullStatBonus/wow-libthatthat/issues/1). Update this roadmap and the [consumer adoption plans](docs/ROADMAP-1.0.8.md#adoption-amendments) with shipped and deferred scope.

The [December 2026 consolidation review](docs/ROADMAP-1.0.8.md) preserves the source revisions, findings, effort estimates, risks and detailed acceptance criteria behind these decisions.

[#12]: https://github.com/NullStatBonus/wow-libthatthat/issues/12
[#13]: https://github.com/NullStatBonus/wow-libthatthat/issues/13
[#14]: https://github.com/NullStatBonus/wow-libthatthat/issues/14
[#15]: https://github.com/NullStatBonus/wow-libthatthat/issues/15
[#16]: https://github.com/NullStatBonus/wow-libthatthat/issues/16
[#17]: https://github.com/NullStatBonus/wow-libthatthat/issues/17
[#18]: https://github.com/NullStatBonus/wow-libthatthat/issues/18
[#19]: https://github.com/NullStatBonus/wow-libthatthat/issues/19
[#20]: https://github.com/NullStatBonus/wow-libthatthat/issues/20
[#21]: https://github.com/NullStatBonus/wow-libthatthat/issues/21
[#22]: https://github.com/NullStatBonus/wow-libthatthat/issues/22
[#23]: https://github.com/NullStatBonus/wow-libthatthat/issues/23
[#24]: https://github.com/NullStatBonus/wow-libthatthat/issues/24
[#25]: https://github.com/NullStatBonus/wow-libthatthat/issues/25
[#26]: https://github.com/NullStatBonus/wow-libthatthat/issues/26
