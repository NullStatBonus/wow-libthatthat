# LTT first · a complete UX foundation for addon authors

**Active plan · 20 December 2026** · [Baseline](baseline.md) · [Measurements](measurements.md) · [Three backend choices](plan.md#three-backends-one-experience) · [Independent reviews](reviews.md) · [Releases](../../ROADMAP.md) · [40 audit findings](audit.md) · [Implementation checklist](todo.md) · [Mockups and approvals](mockups.md)

**Ship the library first.** Keep PR #91 separate. Pause for the owner's review at each milestone. Validate with the two simulated clients, resolve independent adversarial findings and require green CI before merging. Prepare one combined in-game build for the owner to validate. After LTT ships, re-audit all five hosts, update or open their integration issues, then implement and merge their approved migrations. Include private SellThat. Preserve independent addon releases.

## What success feels like

An author building a vendor review supplies the items, their stable IDs, prices, protection reasons and allowed actions. LTT lays out the rows and details, keeps the selected item visible, measures translated labels, explains disabled commands and returns focus when details close. The author decides whether a sale is legal and executes it. The same controls should make a checklist or supply tracker feel familiar while leaving each addon’s workflow and voice intact.

A well-designed screen needs **no manual coordinates inside a standard control**, no custom border textures, no search through pooled children and no keyboard or scrollbar patches. Authors can combine controls, supply custom content and choose supported styles. They should not have to assemble six separate widgets to get one standard transaction question or Profiles page.

## Three backends, one experience

**An author asks for a tracker with shared settings.** The starter supplies a working addon with a localized command, both manifests, the standard settings window, Profiles, About, a package inventory and a test. The author edits the rows and the allowed actions. No framework questionnaire, lifecycle script, hand-written profile adapter, event forwarding or measurement code. The quickstart skill and human guide follow the same path.

**Four ownership rules**

- **Profiles** — LTT draws the six rows and issues the only confirmation. AceDB manages profiles in every new standard package. The addon decides eligibility and owns the saved data.
- **Settings** — LTT draws the fields. The configured host supplies current values, handles approved changes and refreshes the view. The standard starter wires these operations.
- **Events, timers, serialization and lifecycle** — Stay with the addon and its chosen services. Only connect the work the example needs. Do not build equivalents in LTT.
- **Themes and skins** — Belong to LTT. The same choices, sizing, focus and interactions apply across all setups. A visual change never forces a storage or framework change.

**Make AceDB the one required database for generated managed settings.** Load LibStub → CallbackHandler-1.0 → AceDB-3.0 before the starter initializes its database. LibStub already ships with LTT. CallbackHandler gives us profile notifications. AceDB itself needs neither AceAddon nor any Ace UI. No AceConfig, AceGUI, AceDBOptions, AceConsole or whole Ace3 bundle is required for this path. An addon using a single control or a transient window pulls in no database. Existing host stores keep their data and may continue to satisfy the existing read/apply contract. No new profile engine or automatic conversion.

**Default at generation time.** Keep the existing project's declared services. The zero-setup promise applies to new generated projects. An existing host needs an audit and may need a small connection to its own code. For a new project with no preference, use native WoW startup and add the small AceDB bundle only for managed settings. An existing Ace3 or Foundry project keeps its own startup. An optional project preset selects a different setup for a new build. No per-page option, runtime competition, download in game or player setting.

| Destination | What starts the addon | What is packaged for a standard settings example |
| --- | --- | --- |
| Native WoW · new default | A small host loader uses the addon's own load event and waits for login where needed | LTT and the common database bundle. No additional framework. |
| Ace3 | Use the host's AceAddon initialization and enable hooks | Same bundle plus AceAddon for a new Ace3 project. Add AceEvent only for declared events. No automatic GUI modules. |
| Foundry | Use real [Foundry lifecycle hooks](https://github.com/Royaleint/Foundry/blob/v1.0.118/Modules/Lifecycle.lua#L570-L635) for addon load and login | Same bundle plus the pinned bootstrap, Events and Lifecycle. Exclude Foundry.DB and its UI modules from the generated addon. |

**What changes when you switch.** The starter connects load, login and any declared game events to the same feature handlers. For example, a shopping feature declares that merchant closure cancels its pending quote. A native frame, AceEvent or [Foundry Events](https://github.com/Royaleint/Foundry/blob/v1.0.118/Modules/Events.lua#L136-L165) delivers that event. The addon still decides what cancels. No common event bus, timer service, serializer or new module system in LTT. The initial promise covers startup, event registration and cleanup. We make no claim of equal timer or serialization APIs. Arbitrary backend calls elsewhere in an addon still need their own migration.

**One decision per project.** The starter reads explicit project metadata or its own recorded build selection. For existing projects without metadata, the audit identifies the real entry point and writer. A vendored folder or a global registered by another addon proves neither. If ownership is ambiguous, leave the project untouched and ask only which entry point to keep. Record the selected modules, revisions, checksums, licenses and reason in the existing package inventory. A repeat build uses the same selection. Reject incompatible versions before packaging. Changing a preset must leave commands, page IDs, feature source, SavedVariables names and data intact. Changing the database or an existing addon's wider use of a framework is separate migration work.

**Why this split works.** The [pinned AceDB source](https://github.com/WoWUIDev/Ace3/blob/ac3d1225037e0dc74e025a72342c0f7824aae147/AceDB-3.0/AceDB-3.0.lua#L359-L362) supplies a no-op callback fallback. In isolated LuaJIT with simulated WoW functions, AceDB 40 created, switched, copied, reset and deleted profiles with LibStub alone. Adding CallbackHandler 8 delivered two switch and one each copy, reset and delete notifications. No other Ace modules loaded. This is a dependency check only. [Foundry v1.0.118](https://github.com/Royaleint/Foundry/blob/v1.0.118/Foundry-1.0.toc#L1) lists both target interfaces, but [its database rejects named-profile operations](https://github.com/Royaleint/Foundry/blob/v1.0.118/Modules/DB.lua#L194-L205). Preserve one writer per saved variable. Never open an existing Foundry database with AceDB as a side effect of adding LTT.

## Six milestones, one release

| Milestone | Player outcome and proof | Library work | Risk | Engineering days |
| --- | --- | --- | --- | ---: |
| [Baseline](todo.md#baseline) | Inventory all 40 flows, replay the top eight and the merchant decision | Freeze 16, compare setup and dependency costs, test input first | Low | 5–7 |
| [M1](todo.md#m1) | Import, switch profiles and copy a report unchanged across three setups | Safe decisions and input, UX-10, optional Ace UI bridge, three small host loaders and one starter | High | 12–19 |
| [M2](todo.md#m2) | Identify actions, selection and keyboard focus on any background | Visual defaults, compact actions, Close, independent opacity. #74, #86, #88 | Medium | 6–9 |
| [M3](todo.md#m3) | Open the right settings page from any route and edit once | Launchers, then native forms, inline groups and scoped confirmations. #4, #75, #77, #78, #85 | High | 9–14 |
| [M4](todo.md#m4) | Filter, jump, expand, inspect and return without losing position or chat | Supported tracker and collection operations, form focus, #83 and #87 regression | High | 6–10 |
| [M5](todo.md#m5) | Scan and compare a dense report on a small or large screen | Responsive windows, lists, cards, charts and merchant composition | High | 8–13 |
| [M6](todo.md#m6) | Read a warning and choose safely even during a preview | Prompt, notice, explanation, tint and failure parity. #39, #40 | High | 7–12 |
| [Qualification](todo.md#qualification) | Try the whole product at one revision | Three packaged starters, skill, interoperability and owner review | Medium | 6–10 |

**Target 1.0.17, pinned by merged commit and runtime hash.** Six internal milestones, each with a separate mockup, code review and comparison. Keep the candidate on an isolated integration branch. Do not merge distinct unreleased runtime builds into a shipping branch or distribute them as interchangeable minor 17 copies. Identify each review build by commit. Merge after approval, review and green CI. Do not create a tag. If an urgent fix must ship first, freeze it with its own minor, redo the baseline and advance the candidate. Every distributed runtime change keeps the LibStub versioning rule.

**59–94 engineering days** for one developer, including examples, mockups, tests and documentation. These are scenario-based ranges with significant uncertainty. They exclude host adoption, owner review, scheduling and live playtest time. The prior 55–88 day estimate covered two storage examples and an extra renderer. Removing the renderer offsets part of the work to verify three real packages and their startup behavior. Re-estimate at B6, after M1 and at each major proof. A failed hypothesis can reduce or split scope. Every split release keeps the same mockup and evidence requirements. Full adoption stays on hold.

**Why this order.** Prove safe decisions and input before settings edits or report actions. Use approved visual roles in the first example and expose broader variation only after its defaults work. Set the visual rules before rebuilding settings and dense screens. Reuse the resulting controls for reports and decisions. Reproduce focus and combat failures immediately. A confirmed gameplay-input blocker takes precedence and can ship as a narrow compatible fix without authorizing a new adoption round.

## Internal APIs and compatibility

LTT and the five addons share an internal contract. Iterate on names, signatures, layout and ownership freely in candidate builds. Rework or discard an experiment if it makes authors learn backend details. Keep one set of supported calls for the chosen solution. No commitment to publishing a general framework, supporting arbitrary third-party adapters or retaining unused candidate APIs.

Keep existing shipped callers working because LibStub can supply a newer copy to an independently installed older addon. Freeze a representative 16 caller, including lossless storage and documented errors. If an older entry point needs to go, inventory all shipped callers and design a transition before removal. A provisional example must never be the only test of compatibility.

## How to keep services swappable

**Keep framework choices outside the widget library.** Generate or reuse the host's startup wiring. Start the same feature once when data and game APIs are ready and unregister its events on teardown. LTT knows what to display and when a decision is valid. It never chooses an addon framework or initializes a database. Keep LibStub 2 for library version selection.

| Today at [v1.0.16][source] | Required outcome |
| --- | --- |
| [Settings construction][settings] unconditionally looks up AceGUI, AceConfigRegistry and AceConfigDialog. [Building a window][pane] registers an Ace container. | Make standard pages independent of all three. Load the optional bridge for existing registered pages only. Isolate registration, hidden-pane restoration, callbacks and destruction there. |
| [Pages without a renderer][routes] pass their registered path to AceConfigDialog. An LTT title bar can still contain Ace fields. | Make the LTT route the default for generated screens. Bind supported options to shared controls, report the exact unsupported field and offer a shared custom body. Never silently switch renderers. Keep prior callers’ documented legacy behavior. |
| [Copy windows][copy] expect a GUI object with acquisition and release. CT proxies the object to observe close. | Provide an explicit native copy route with the same read-only behavior, selection, lifecycle and focus. Keep existing signatures, invalid-call results and release semantics. One controller per host slot. |
| [ProfileOptions][oldprofiles] reads AceDBOptions. [NewProfilesPage][profiles] already accepts host actions. | Preserve the existing option table or `nil, "AceDBOptions-3.0"` result for legacy callers. A reserved route shows the shared page or an unavailable message. Never render that table as Profiles. Always mount the six-row LTT page. Test the standard AceDB setup and retain an existing host-store fixture. An alternate backend never gets to supply a Profiles UI. |
| [TrailKit][starter] assumes AceAddon, AceDB and AceConfig. [The generator][generator] requires an Ace directory. | Generate one feature and include the chosen host loader. Reuse the existing ProfileActions pattern, add scoped refresh and retain the existing CLI and legacy example. Inventory, diagnostics, licenses, both manifests and tests must match what actually shipped. |

### Smallest useful interface

These are design constraints for review. No new API names are promised.

1. **Describe one screen.** Use existing controls, page IDs, stable row IDs, localized strings, values, choices, optional visibility and disabled reasons. Bindings expose read, validate, apply and change notification only where needed. Displaying or refreshing a value never writes it. Keep the existing page renderer escape hatch.
2. **Wire once in the starter.** A shared host helper connects read, apply and refresh to the existing Profiles page and fields. Create no global service registry. Coalesce a self-notification with the initiating edit, handle external changes once and release subscriptions with their owner. The host can override eligibility and error handling without rewriting a screen.
3. **Keep data boundaries.** Own defaults, schema, permission, migration and rollback in the addon. Use one database instance per owner and storage root. A profile switch invalidates any stale draft, decision or delayed reply that could write to the wrong scope. No automatic translation of arbitrary option trees.
4. **Keep one renderer.** LTT owns layout, input, measurement, visual roles, accessibility and control lifetime. Verify actual interactions on the same LTT widgets across the three host setups. A swappable application backend does not require interchangeable GUI toolkits or a second renderer.
5. **Make failures explicit.** A missing optional adapter cannot break other pages. Give the host an actionable reason, retry or a safe read-only state. Never open a second settings window on a new-style route. Preserve unsaved input if safe. Never replay an operation during recovery. Compatibility callers retain their supported fallback except Profiles.

## Proof of replaceability

**Change only the host wiring.** Generate the same addon three times. Compare the feature, screen, localization and profile helper files byte for byte. Only loader, dependencies, inventory and resulting manifests may differ. Run the same journey through the real packaged dependencies. A fake can force faults, never certify a backend. No alternate widget renderer is required.

| Fixture | What varies | Required proof |
| --- | --- | --- |
| N · native WoW | Default loader and minimum database bundle | Starts without AceAddon, AceConfig, AceGUI, AceDBOptions or Foundry. No calls to those modules. |
| A · Ace3 | AceAddon startup, AceEvent for the event example and the same database bundle | No parallel startup frame or GUI acquisition. Enable and re-enable cannot duplicate handlers. |
| F · Foundry | Real Foundry startup with the same database bundle | No second database, settings system or GUI. Record actual active module versions with different installed copies. |
| H · existing host | A host-owned plain store using existing read/apply | Existing data and policy survive. No Ace acquisition. Also test a stateless window with no storage. |
| C · registered compatibility | Selected fields read from an existing AceConfig group | Same controls and results with only one writer. No automatic traversal of arbitrary option trees. |
| D · frozen caller | Unchanged addon and original dependencies | Retain earlier ordinary pages and documented failure behavior. Profiles always uses the shared component. |

**Pass N, A and F separately, then together.** Load before and after login. Open Home, change one field, reject an invalid value, cancel Reset, switch profiles, copy and delete, reload, import, select report text and dismiss. Compare visible content, focus, reads, writes, active profile, notifications, subscriptions and teardown. Independent owners use distinct storage. Use one native → Ace3 → Foundry → native round trip per client before M2. Cover all six directional changes on disposable fixtures once in automated qualification. Preserve false, zero, unknown keys, inactive profiles and character mappings. Reopen the original package to prove rollback. Do not promise automatic migration of unrelated addon code.

**Also test an existing Foundry.DB owner under H.** On a disposable populated save, add an LTT field using the existing writer. Check one update and reload, then revert to the original package. Never initialize AceDB against that root. If a host requests Profiles without sufficient operations, show the standard unavailable state and keep other settings accessible. This compatibility check is separate from generating a new F project.

**Failure is local.** Reject a missing selected service in the package check. At runtime, decline affected work before data creation, explain the missing dependency and keep independent features usable. Never silently choose another backend or create a fresh database. No automatic replay of a failed write. Do not mark a destination supported until it passes the [qualification matrix](todo.md#provider-matrix) on both clients.

## A distinctive look today, themes later

Start from [visual roles](../../docs/VISUAL-ROLES.md), [buttons](../../docs/BUTTONS.md) and the [UX contract](../../docs/UX-CONTRACT.md). Every release updates the same style inventory and demonstrates complete player journeys.

| Author intent | Default LTT behavior | Supported variation |
| --- | --- | --- |
| Show the next action | Raised Steel, visible border, legible label, obvious focus and safe disabled reason | Gold Outline, Burnished Gold, quiet text trigger, icon plus label or compact disclosure. Keep click targets and keyboard access. |
| Scan a list or compare numbers | Measured heading, aligned values and units, visible selected state, single-scroll ownership, clear empty and partial states | Compact or comfortable density, optional columns and detail drawer, card or table composition, host-provided labels and value formatting |
| Adjust a setting | Consistent labels, inputs and help, right-aligned controls, wrapping for narrow widths, validation beside the field | Optional ranges, increments, typed entry, units and opt-in reset. Never add reset to every line. Preserve independent gold, silver and copper fields. |
| Explain a state or decision | Client fonts, plain-language reason, readable hierarchy, exact quantity, scope and consequence, accessible Cancel | Host icon, wording, category accents and muted presentation. No meaning conveyed by color, sound or hover alone. |
| Move between views | One active layer, deterministic tab order, Escape closes the top eligible layer, focus returns to a visible invoker | Docked, standalone, compact or expanded. Preserve host position, user scale, focus and selection. |

**Now.** Record the current appearance as the baseline for **LTT Classic**. Centralize repeated visual roles and opt-in variants in the library. Carry them through nested forms, dropdowns, drawers, tooltips, dialogs and recycled rows. Start from a 4-unit grid, 8/12-unit row and panel padding and 16-unit section gaps. Measure actual client fonts and reflow. Do not force a report, checklist and notification into the same composition. A minimal use case should require data, actions and a parent, with no palette or geometry configuration.

**Later · [#89](https://github.com/NullStatBonus/wow-libthatthat/issues/89).** Keep full theme selection out of this adoption prerequisite. Inventory every control and hard-coded style first. Prove the unchanged default, then compare complete compact dark, spacious high-clarity and textured fantasy treatments plus high contrast. Preserve explicit per-host appearance, scope inheritance to a window, apply scale once and restore defaults cleanly. Test two differently styled addons, popups and recycled controls together. Evaluate opt-in, removable external skins separately for supported LTT surfaces. No required external UI, global Ace reskin, protected-frame edits or implicit player settings. Apply the same mockup review to themes and skins.

## How to decide what enters LTT

Use the smallest supported composition that passes the actual flow. First write a working example, then reproduce any failure. Require the same unmet need in two independent consumers before adding an optional helper. A confirmed defect in an existing contract can be fixed on one reproduction. A specialised host presentation can remain when a shared composition already meets the reusable need. Record a reason, owner and verification for every exception.

- **LTT** owns consistent interaction, layout, rendering, safe focus, validation presentation, accessibility and lifecycle. Keep the embedded runtime in one file and preserve shipped call sites. Host loaders and the standard storage helper ship only in the generated addon that uses them.
- **Developer tooling** owns inventories, starter generation, browser studies, skill guidance, example fixtures, package checks and compatibility reports. The generator and test tools never ship to players.
- **Host or Blizzard** owns policies, protected input, game actions, command dispatch, native attachment, localization, eligibility and saved data. A renderer cannot authorize a purchase, verdict or lasting exception.

## Coexistence

Test five synthetic owners in one UI. Show an actionable question, a short shared merchant anchor, two companions, KT loot, DDT advice, CV low ammo and an incoming preview. The decision and safe exit stay reachable, the sample yields first, and repeated updates do not restart live notices. A companion must use a free side, offer an explicit alternate view or stay safely reachable when there is no space. Never move a manually placed window to win a slot.

Start with supported positioning and deterministic defaults. If two real owners still collide, evaluate a minimal, optional placement API scoped to the active LibStub instance and UI parent. Store only opaque owner handles, bounds, priority and lifetime. Release on hide, error, owner change and teardown. Never share decisions, content, persistence or event policy. Test absent peers, late upgrade and both load orders. Retain a safe standalone path.

## One readiness decision

All [40 rows](audit.md) must have reproducible evidence on both simulated clients or an explicitly accepted native boundary. Missing evidence stays open. Every reusable capability must be proven through supported LTT calls, every legacy exception isolated and the [mockup record](mockups.md) complete. No requests to repin at intermediate releases.

| Measure | Baseline and proposed gate |
| --- | --- |
| Simplicity | Compare the same tasks in disposable snapshots of CT import and CV tracker. Count production adapter lines excluding embeds, generated files and tests. Target ≥25% net reduction per migrated path. Keep synthetic measurements separate. Zero private row lookups, forced child styling, duplicate dialogs or keyboard patches on the supported path. Count remaining legacy code separately. |
| Author effort | From one feature request, generate the default addon with zero required framework prompts, manual dependency copies, service imports in screens or hand-written startup, profile or measurement code. Rebuild all three setups with zero changes to feature files. Compare source, generated code and dependencies separately so moving code into a template cannot hide cost. |
| Author time | Time matched first-feature trials against 16 for a human and an agent-assisted author. Include setup and manual fixes. Reach an independently installable tested addon within 30 minutes of hands-on work and aim for ≥50% less effort. Report timed edits, downloads and review waits separately. Treat one run per path as an observation. Repeat with independent users before claiming typical savings. |
| Player quality | All core tasks work first with defaults. No clipping, residual edges at zero background, lost drafts, trapped focus or unexplained disabled actions. One successful edit produces one write. Read, redraw, failed validation, dismissal and stale actions produce zero writes. |
| Size and cost | Compare the same host and toolchain with 16 (296,261 runtime bytes) and the immediate predecessor. Report runtime, compressed ZIP and installed bytes separately. Flag the cumulative growth budget at 10% runtime (29,626 bytes) or 5% ZIP. Require a measured explanation, scope reduction or explicit exception before qualification. Keep the agreed same-dependency comparison. Also publish separate dependency bytes and startup cost per preset, including the fixed AceDB cost. Reject unused UI modules in the default ZIP. |
| Responsiveness | Same device and client, warm up, then five runs of 100 refreshes and 100 open/close cycles. Report native and simulated runs separately. Target native p95 refresh ≤110% of baseline, retained memory after GC ≤105%, no growing pools, timer, handler or frame counts and no idle polling. Use simulated changes above 10% to trigger investigation. They cannot certify native speed. Reproduce #85 separately on Home and the current shared Profiles path. |
| Compatibility | Run the full [provider matrix](todo.md#provider-matrix) at M1, M3 and qualification on both clients. Use targeted checks between them unless shared service wiring changes. Count distinct cells, including expected degradation on older providers. Record late upgrade, negative controls, real service substitutions, rollback and native results separately. Zero unexplained failures. |

**Go** requires QP compatibility evidence in simulations for the five unchanged hosts, one owner-approved combined review, reviewed green CI, immutable commit, runtime hash and an integration recipe per addon. Keep live-only evidence pending for the owner. Hold the combined adoption request if a reusable flow still needs a workaround or an unreviewed visual compromise. Document the failing case and rerun it. Recheck latest sources before migration. Consumer validation stays independent of release CI.

[source]: https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.16/LibThatThat-1.0.lua
[settings]: https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.16/LibThatThat-1.0.lua#L2568-L2572
[pane]: https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.16/LibThatThat-1.0.lua#L2089-L2090
[routes]: https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.16/LibThatThat-1.0.lua#L2272-L2302
[copy]: https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.16/LibThatThat-1.0.lua#L452-L464
[oldprofiles]: https://github.com/NullStatBonus/wow-libthatthat/blob/v1.0.16/LibThatThat-1.0.lua#L1632-L1637
[profiles]: ../../docs/PROFILES.md
[starter]: ../../samples/starter/Main.lua
[generator]: ../../tools/starter.py
