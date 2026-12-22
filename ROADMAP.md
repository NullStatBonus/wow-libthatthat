# LibThatThat release roadmap

**Current runtime** [1.0.17](#1017-ux-foundation) · **Last tag** [v1.0.17](#1017-ux-foundation) · [Adoption tracker #1](https://github.com/NullStatBonus/wow-libthatthat/issues/1) · [Player messages, diagnostics and evidence](tasks/plan.md)

Each addon ships independently and chooses its own reviewed pin. Track adoption separately from library availability.

## 1.0.17 UX foundation

**20 December 2026** · [M1 verified locally](tasks/ux-foundation/m1.md) · [M2 verified locally](tasks/ux-foundation/m2.md) · [M3 verified locally](tasks/ux-foundation/m3.md) · [M4 verified locally](tasks/ux-foundation/m4.md) · [M5 verified locally](tasks/ux-foundation/m5.md) · [M6 verified locally](tasks/ux-foundation/m6.md) · [Combined build approved](tasks/ux-foundation/qualification.md)

**Layout follow-up.** [Use the compact controls and regression checks](docs/LAYOUT.md). The owner approved a single settings title, stable report destinations, shorter controls and inline diagnostics. Direct and XML installs both require the named layout cases on Era and Forever.

**Popup follow-up.** [Compare short reports, imports and long logs](docs/foundation/popup-fit.html). The owner retained minor 17 during private development. [Use the exact runtime digest](docs/ADOPTION.md#reviewed-pins-and-rollback) and coordinate installed copies before testing. The original 40-flow evidence below remains tied to the first build.

**Adopt one addon at a time.** Re-audit each host after the library merges. Use its own interactive comparison, keep game actions with the host and verify both load orders before updating its pin. [Review the UX foundation](tasks/ux-foundation/plan.md) against [all 40 findings](tasks/ux-foundation/audit.md).

**Describe the feature once.** [Native WoW, Ace3 and Foundry](tasks/ux-foundation/plan.md#three-backends-one-experience) are the three supported starter setups. Keep existing projects on their own services and data. For new addons, generate native WoW startup by default. Managed settings include LibStub, CallbackHandler and AceDB. No other Ace module is required. A standalone widget needs no database. An optional project choice changes startup and event wiring without changing screens. Players never choose a backend.

- **Profiles** · LTT renders and confirms. AceDB manages profiles in all three generated setups. Existing capable stores stay in place.
- **Settings** · LTT renders. The host's configured backend supplies values and handles changes.
- **Events, timers, serialization and lifecycle** · Stay with the addon and its chosen services.
- **Themes and skins** · Belong to LTT and work independently of those services.

| Internal milestone | What the author gets |
| --- | --- |
| [M1](tasks/ux-foundation/todo.md#m1) | Safe input and decisions, import, copy and one starter proven against three real backends |
| [M2](tasks/ux-foundation/todo.md#m2) | Expressive style choices and consistent action, focus and opacity states |
| [M3](tasks/ux-foundation/todo.md#m3) | One settings window and launch path with shared fields and confirmations |
| [M4](tasks/ux-foundation/todo.md#m4) | Shared tracker, focus, field and return operations |
| [M5](tasks/ux-foundation/todo.md#m5) | Responsive reports, windows and dense data views |
| [M6](tasks/ux-foundation/todo.md#m6) | Safe decisions, explanations, notices and recovery |

Start with the [baseline and decisions](tasks/ux-foundation/baseline.md), [measurements](tasks/ux-foundation/measurements.md) and [working gallery](docs/foundation/index.html). Owner direction on 20 December 2026 keeps PR #91 separate. Merge reviewed roadmap work only after green CI and both client simulations. Pin by commit and runtime hash without creating a tag. The owner performs live checks on the combined build.

Each milestone and release needs a [comprehensive interactive mockup and approval](tasks/ux-foundation/mockups.md). Compare working alternatives for unresolved designs. See the [independent reviews and decisions](tasks/ux-foundation/reviews.md). [Qualification](tasks/ux-foundation/todo.md#qualification) covers one combined owner review and a single candidate pin. Complete themes and optional external skins follow separately under [#89](https://github.com/NullStatBonus/wow-libthatthat/issues/89).

## Delivery record

| Release | Merge and offline CI | Runtime bytes | CheckThat consumer results across Era and Forever |
| --- | --- | ---: | --- |
| [1.0.8](#108-consolidation) | [#27](https://github.com/NullStatBonus/wow-libthatthat/pull/27) · [f90728e](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50312376764) | 168,700 | 24 standalone and mixed, 4 notice, 2 normal dependency cases passed locally |
| [1.0.9](#109-reusable-controls) | [#28](https://github.com/NullStatBonus/wow-libthatthat/pull/28) · [03712de](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50319935548) | 179,156 | 48 standalone and mixed, 4 notice, 2 normal dependency cases passed locally |
| [1.0.10](#1010-shared-presentation--merged) | [#38](https://github.com/NullStatBonus/wow-libthatthat/pull/38) · [7e74775](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50383095971) | 207,848 | Untagged merge. 80 standalone and mixed, 4 notice and 2 normal dependency cases per pair |
| [1.0.11](#1011-item-presentation--released) | [#41](https://github.com/NullStatBonus/wow-libthatthat/pull/41) · [9d7fd38](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50395772829) | 211,886 | 120 standalone and mixed plus 6 notice and normal dependency cases per pair. Native host checks remain open |
| [1.0.12](#1012-local-chat--candidate) | [#47](https://github.com/NullStatBonus/wow-libthatthat/pull/47) · [c29cbf8](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50420081625) | 223,645 | 168 standalone and mixed, 4 notice and 2 normal dependency cases per pair. [UX v1 checks](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50431912615) use the same runtime. |
| [1.0.13](#1013-buttons-and-copy) | [#69](https://github.com/NullStatBonus/wow-libthatthat/issues/69) · [#71](https://github.com/NullStatBonus/wow-libthatthat/issues/71) | 235,293 | 224 standalone and mixed cases, 4 simultaneous notice and 2 normal dependency cases per pair. |
| [1.0.14](#1014-action-states) | [Checks](https://github.com/NullStatBonus/wow-libthatthat/actions/workflows/verify.yml) · [Hashes](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.14/SHA256SUMS) | 243,332 | 288 standalone and mixed cases, 4 simultaneous notice and 2 normal dependency cases per pair. |
| [1.0.15](#1015-reusable-interactions) | [Commit](https://github.com/NullStatBonus/wow-libthatthat/commit/v1.0.15) · [Checks](https://github.com/NullStatBonus/wow-libthatthat/actions/workflows/verify.yml) | 278,050 | 360 standalone and mixed cases, 4 simultaneous notice and 2 normal dependency cases per pair. |
| [1.0.16](#1016-shared-profiles) | [Commit](https://github.com/NullStatBonus/wow-libthatthat/commit/v1.0.16) · [Checks](https://github.com/NullStatBonus/wow-libthatthat/actions/workflows/verify.yml) | 296,261 | Manual matrix of 440 standalone and mixed cases, 4 simultaneous notice and 2 normal dependency cases per pair. |
| [1.0.17](#1017-ux-foundation) | [#92](https://github.com/NullStatBonus/wow-libthatthat/pull/92) · [Checks](https://github.com/NullStatBonus/wow-libthatthat/pull/92/checks) | 374,810 | Both simulations passed the 40 mapped flows. [Five-host rehearsal and limits](tasks/ux-foundation/qualification.md). Use the merge commit without a tag. |

[1.0.8 hashes](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.8/SHA256SUMS) · [1.0.9 hashes](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.9/SHA256SUMS)

## Compatibility checks [#19]

**From 1.0.16** · [Release CI](.github/workflows/verify.yml) checks out LTT alone. Pinned test dependencies provide the CheckThat CLI and Ace3. Standalone library, generated addon, browser, rollback and packaging tests remain automatic. Consumer repositories, both historical load orders, host inventory and saved-run replay move to [manual verification](.github/workflows/consumers.yml). Private SellThat requires explicit owner selection.

[PR #29](https://github.com/NullStatBonus/wow-libthatthat/pull/29) automated the mixed-version matrix without changing the shipped Lua. The [merged owner push](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50330741532) passed 54 KeepThat and SellThat cases, including both load orders, and verified all ten client manifests. The [public fixture run](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50326298016) passed 54 cases with KeepThat and a test-only Closest Vendor embed. Both clients rejected the deliberately wrong winner in each run.

The [Ace3 rollback test](tests/rollback/test_profiles.lua) opens settings with each minor from 8 through 15, loads minor 16 while the window is open and reloads with only the original embed. It checks the active profile, false and zero values, an unknown nested setting and changes made under the newer provider. This is offline evidence using synthetic saved data.

## 1.0.16 shared profiles

[NewProfilesPage](docs/PROFILES.md) standardizes six rows and four named confirmations for AceDB and native stores. Keep the [five host audits](docs/ADOPTION.md), interactive review, persistence and in-game checks in each adoption ticket. Profiles routes without the shared renderer stay unavailable and cannot open Ace. General registered Ace prompts remain tracked separately by [#78](https://github.com/NullStatBonus/wow-libthatthat/issues/78).

## 1.0.15 reusable interactions

[Tagged commit](https://github.com/NullStatBonus/wow-libthatthat/commit/v1.0.15) · [Runtime checksums](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.15/SHA256SUMS) · SHA-256 `822f363a827bfadc4c77bd6a4c52923537e980a40fbecab1ea79f55bebccc2ce`

The [eleven approved examples](docs/GALLERY.md) cover targeted row refresh, persistent filters, measured lists, window recovery, item drops, sortable headers, settings links, deferred search, [selectable history](https://github.com/NullStatBonus/wow-libthatthat/issues/79), [compact progress](https://github.com/NullStatBonus/wow-libthatthat/issues/80) and paste preview. Host addons own data, actions and validation. No new required dependency.

The runtime is 278,050 bytes, up 34,718 from 1.0.14. Local offline checks passed on Era and Forever. Direct and XML installs each passed 71 checks per client at HIGH confidence. Real Ace3 settings and rollback passed 96 checks. The review addon passed 82 checks with and without Ace3. Ace3 and review runs include PARTIAL confidence results.

KeepThat paired with SellThat and with a test-only Closest Vendor embed passed 360 standalone and mixed cases, four notice cases and two normal dependency cases per pair. Both clients rejected the wrong active provider. The [known host defects](docs/COMMUNICATIONS.md) still reproduce in their pinned baselines.

Review native input, scrolling, text, focus and scale with `/lttcheck15` before rollout. Track each host’s reviewed pin and native results in its adoption issue.

## 1.0.14 action states

[Approved treatment and client checklist](docs/BUTTONS.md#action-states) · [UX contract](docs/UX-CONTRACT.md)

Give keyboard focus its own visible boundary, keep disabled text readable and reserve distinct colors for statuses. One explicitly marked footer command may use Burnished Gold. Raised Steel stays the default. KeepThat upgrades from 12 including the shared copy shell and overlap fix. SellThat upgrades from corrected 13. Track native validation separately for all five addons.

## 1.0.13 buttons and copy

[Author options, Ace boundaries and native checklist](docs/BUTTONS.md) · [Runtime hashes](SHA256SUMS)

The first minor 13 build exposed a stacking problem on WoW Forever. The corrected build groups each window with its controls, handles focus changes and keeps wheel input inside the foreground panel. Repeat the [overlap checks](docs/BUTTONS.md#overlapping-windows) on both native clients. Refresh every minor 13 embed together for mixed-addon testing. LibStub keeps the first equal minor it loads.

The owner selected Raised Steel after comparing three browser variants. All five addons inherit it. Gold Outline and Burnished Gold are opt-in styles for other authors. The shared copy shell addresses the change in presentation reported in SellThat. KeepThat can retain its existing call, too. Real Ace and simulated client checks cover both report paths. Native appearance, clipboard behavior and the remaining host migrations need separate evidence. Retain minor 12 as a frozen rollback fixture.

## 1.0.12 local chat · candidate

The owner approved the [interactive preview](docs/chat-preview.html) and requested the [Lua API](docs/COMMUNICATIONS.md#local-chat-api) before the two addon pilots. Minor 12 adds [NewLogger](docs/LOGGING.md) under [#48](https://github.com/NullStatBonus/wow-libthatthat/issues/48) and per-addon RGB or inherited colors under [#49](https://github.com/NullStatBonus/wow-libthatthat/issues/49). The owner chose a consistent bracketed chat title and local `HH:MM:SS [Addon] [LEVEL] [Area] message` log entries. Addons own storage, enabled state, localization, dispatch and transactions. No production consumer has switched to this API yet.

Runtime size is 223,645 bytes, up 11,759. A ZIP containing only the runtime with Python's default DEFLATE grew from 51,379 to 54,123 bytes. On local LuaJIT 2.1, 100 timed batches of 1,000 calls after ten warm batches measured median and p95 batch averages of 0.75 and 0.87 µs per plain reply, 1.19 and 1.29 µs with one colored item link, 0.054 and 0.055 µs for disabled debug and 0.57 and 0.58 µs per write at a 300-line cap with a fixed test timestamp. Host dispatch, in-game cost and per-addon code reduction remain unmeasured.

The candidate matrix includes 168 standalone and mixed cases, four notice checks and two normal-load checks per pair across Era and Forever. The disposable addon adds `/lttchat` and `/lttchat log` for native review. Keep [#45](https://github.com/NullStatBonus/wow-libthatthat/issues/45) open for the adoption comparison.

## 1.0.11 item presentation · released

[Tag and hashes](https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.11/SHA256SUMS) · [Tag CI passed](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50395772829) · Runtime SHA-256 `643e7ed7e0ae5a096755ae88b4f7bd3c1173f4b73aa28abcc00e708d48b06791`.

The interactive four-layout mock passed browser tests and received owner approval before implementation. An upgrade fixture verifies that a live minor 10 registry keeps its providers.

[Bag tint depth #39](https://github.com/NullStatBonus/wow-libthatthat/issues/39) and [stationary Shift refresh #40](https://github.com/NullStatBonus/wow-libthatthat/issues/40) unblock two remaining [KeepThat #82](https://github.com/NullStatBonus/wow-keepthat/issues/82) adapters. Keep native checks open until verified on both clients and all three Forever providers. See the [verification plan](docs/ITEM-PARITY.md).

## 1.0.10 shared presentation · merged

[Migration guide and native review](docs/SHARED.md) · [Test addon](samples/SharedCheck.lua)

The owner approved the interactive seven-tab HTML review before implementation. #31 and #32 cover in-window settings recovery and measured forms. #33 and #34 share the native color bridge and sound selector. #35 adds rich toast rows and optional queue lifetime. #36 and #37 cover reusable icon overlays and ordered tooltip contributions.

The expanded offline matrix covers 80 standalone and mixed cases, four notification cases and two normal-load cases per host pair across both clients. [PR #38](https://github.com/NullStatBonus/wow-libthatthat/pull/38) merged at [7e74775](https://github.com/NullStatBonus/wow-libthatthat/commit/7e74775e60e308f32b32b8264b70d53dc4098844) with [green main CI](https://github.com/NullStatBonus/wow-libthatthat/actions/runs/50383095971). The untagged runtime is 207,848 bytes, SHA-256 `35630a80cb3c684b1ed0b38fd95e2febbc7d692684ab4969b2cb4b16709a13ba`. Keep real bag providers, native tooltip integration and host migrations in the consumer issues.

## Current work

**Future enhancement** · [Themes and optional skins #89](https://github.com/NullStatBonus/wow-libthatthat/issues/89) preserves the current look as the default and explores alternative palettes, scales and styles across all widgets.

1. **LTT reference work complete** · [#50–59](docs/archive/ROADMAP-UX-V1.md) delivered the [v1 contract](docs/UX-CONTRACT.md), examples and checks in PRs #60–67. The owner [tested the combined build](docs/COMBINED-REVIEW.md#native-results). The reference work used minor 12. Shared command palettes require minor 13. The focus and status refinements require 14. Reproduced host failures remain open.
2. **Independent addon reviews** · Resume new integration requests only after the [LTT readiness decision](tasks/ux-foundation/plan.md#one-readiness-decision). Recheck the [contract checklist](docs/ADOPTION.md#contract-v1-in-each-integration) against each current host. Keep [settings parity #4](https://github.com/NullStatBonus/wow-libthatthat/issues/4) and the [communications pilots #45](https://github.com/NullStatBonus/wow-libthatthat/issues/45) distinct.

## 1.0.8 consolidation

Shipped [#12], [#13], [#14], [#15], [#16], [#17] and [#18]. Picker callbacks respect the active edit session. Rejected values restore the saved percentage. Confirmation actions remain reachable, dropdowns have a single indicator and drawers recover after render errors. Native feedback also led to live color previews and second-click dropdown dismissal.

Configurable appearance [#20] and previews [#21] shipped together. The KeepThat and Closest Vendor pilots exercise field omission, visibility, disabled reasons, scale limits, text opacity and host colors.

## 1.0.9 reusable controls

| Shipped | Verified pilot |
| --- | --- |
| Diagnostics [#23] | KeepThat and SellThat report embedded and active versions separately. Optional features check the active method. |
| Controls [#24] | KeepThat exact scale entry uses range validation. SellThat can relabel and resize buttons and focus individual coins. Currency controls support native icons and optional independent arrows. |
| Compact trackers [#25] | Closest Vendor fits a 130-wide list. CheckThat fits 14 rows and expands categories independently. Hosts retain secure actions and targeting. |

Native review led to seven focused test tabs and wheel handoff at nested list boundaries. CheckThat verified both clients offline. See [the test addon](docs/VERIFICATION.md#release-candidate-checks) for native retests.

## Developer tooling

[#81](https://github.com/NullStatBonus/wow-libthatthat/issues/81) adds a [shared author and agent quickstart](skills/ltt-addon-quickstart/references/player-tasks.md) for the 1.0.15 candidate. [Verification](docs/TOOLING.md#quickstart-verification) separates automated checks from the outstanding human walkthrough. No change to the embedded library.

Shipped [inventory and starter tooling](docs/TOOLING.md) with 1.0.9. [#22] checked real registrations and packages across ten client manifests. [#26] generated two independent Ace3 projects with localized settings, diagnostics, profiles and offline tests. Each took under four seconds with dependencies installed. Runtime grew 6.2% from 1.0.8. No hosted addon must ship the build or test tools.

## Player messages and diagnostics

[Player messages, diagnostics and evidence](tasks/plan.md) compares the five addons with the December audit. Follow [tracker #42](https://github.com/NullStatBonus/wow-libthatthat/issues/42) and the [per-project checklist](tasks/todo.md). The [consumer checks](docs/COMMUNICATIONS.md) cover [chat #43](https://github.com/NullStatBonus/wow-libthatthat/issues/43) and [transactions #44](https://github.com/NullStatBonus/wow-libthatthat/issues/44). Three known host defects remain visible in CI. Next, pilot compact replies in Closest Vendor and quiet debug recording in Don’t Do That. [Decision #45](https://github.com/NullStatBonus/wow-libthatthat/issues/45) tracks actual changes in both hosts. Existing integrations can proceed on 1.0.11.

## Later decisions

- **Collection inspector stacking.** Verify the [overlap and Escape sequence](docs/COLLECTIONS.md#inspector-stacking-check) in both live clients. CheckThat reproduced the report with synthetic materials. [CheckThat #1033](https://github.com/NullStatBonus/wow-checkthat/issues/1033) limits conclusions about native stacking. Retain the visual review gate for any change.

- **Notice placement.** Test improved host defaults first. If supported combinations still overlap, pilot optional space reservations across KeepThat, Don’t Do That and Closest Vendor. Require cleanup on hide, resize and failure. Preserve manually positioned windows and each host’s notification policy.
- **Flexible confirmations.** [Compare DDT and CV](tasks/ux-foundation/todo.md#m6) before any shared third action. A permanent exception and an alternate destination need different authorization. Keep protected transactions and native decisions in the host.

## Rules for every release

- Start every addon integration with the [addon audit](docs/ADOPTION.md#start-with-an-audit). Put it first in each new adoption issue. For a new pin or expanded scope, update the affected findings before planning changes.
- Preserve compatibility for already-shipped callers and the LibStub major. Internal APIs can evolve during development. Assign each distributed runtime revision a new minor. Verify independent install, upgrade and rollback on both clients.
- For #50–59 the owner delegated LTT visual selection to [agy and independent adversarial review](docs/archive/ROADMAP-UX-V1.md#review-and-merge-rules). Production addon UI still requires a functional addon-specific HTML mock with realistic synthetic data in a browser and explicit owner approval. Repeat for material changes. Track native verification separately from simulations.
- Keep gameplay, transactions, protected actions, profiles and saved data in the addon. Prefer configurable components that preserve each addon’s workflow.
- Record results against the [success measures](docs/archive/ROADMAP-1.0.8.md#success-measures). Proposed targets include 25% less migrated adapter code, a tested starter in 30 minutes or less, and no more than 10% growth in p95 refresh time.
- In each implementation PR, update current work, shipped scope, remaining gates and evidence. At release, record the tag, commit, runtime checksum and compatibility evidence in [#1](https://github.com/NullStatBonus/wow-libthatthat/issues/1). Update this roadmap and the [consumer adoption plans](docs/archive/ROADMAP-1.0.8.md#adoption-amendments) with shipped and deferred scope.

The [December 2026 consolidation review](docs/archive/ROADMAP-1.0.8.md) preserves the source revisions, findings, effort estimates, risks and detailed acceptance criteria behind these decisions.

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
