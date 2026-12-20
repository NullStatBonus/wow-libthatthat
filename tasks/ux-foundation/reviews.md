# Roadmap review decisions

[Revised roadmap](plan.md) · [Findings](audit.md) · [Checklist](todo.md) · [Release mockups](mockups.md)

**20 December 2026.** Claude Opus 5.5 and agy Gemini Neon High independently reviewed the same five inputs. Each received the [current #50 contract](https://github.com/NullStatBonus/wow-libthatthat/issues/50), plan, checklist, mockup briefs and 40-row audit. Neither was given the other review. Their scope was the plan. They did not inspect the game, run the code or independently reproduce the original source findings.

## Milestone reviews

**M1 · 20 December 2026.** The owner selected Combined after the independent design reviews. The [implementation record](m1.md) covers corrective work from both adversarial passes, simulated evidence, cost and remaining live checks.

**M2 · 20 December 2026.** The owner selected B. [Verification and live checks](m2.md). [Compare the alternatives](../../docs/foundation/style.html#check/compare). Neon reviewed the prototype source. The independent reviewer exercised Chromium. Both chose **B · Recessed** for secondary actions. Its inset face exposes the whole clickable area while the raised command stays prominent. A looks like a link. C adds a second outline beside the primary action. Raised Steel remains the standard for normal commands.

Review caught an inherited gold edge at zero opacity, opacity multiplying across coin and number layers, missing units with hidden icons, a detached menu after row reuse and lost focus after About recovery. [Browser regressions](../../tests/foundation/style.cjs) cover those failures, independent edge choices, longer menus, blocked actions and localized currency. Disclosures open in flow in this browser example. The comparison shares one data model and cannot prove independent owners, real popup layers, font metrics, tooltip ownership or protected input. Both simulated clients passed independent window and reuse checks. Native checks remain in qualification.

**M3 · 20 December 2026.** The owner approved A · Wrap by default with B · Expand as an author option. [Compare the alternatives](../../docs/foundation/settings.html#kt/compare). The independent Chromium reviewer chose A · Wrap for the three locations. It saved one click and used 17 more vertical pixels in the 940 px comparison. Neon reviewed the source and preferred B · Expand for longer lists. C · Drawer adds another focus transition and a second place to synchronize edits.

Review found incorrect switch targets, inconsistent duplicate names, a misplaced return after a provider link, invalid price drafts after refresh, coupled provider status and a lost draft after deleting an inactive profile. Drawer changes also left other panels stale and leaked a rejection after closing. [Offline regressions](../../tests/foundation/settings.cjs) exercise these cases, both entry routes, missing bindings and Retry, disabled options, independent data and keyboard navigation. The five examples share simulated controls and fictional data. Verify actual registry callbacks, Blizzard categories, focus and persistence separately.

[M3 verification](m3.md) includes stale-target and scope tests, provider coverage and remaining game checks.

**M4 · 20 December 2026.** The owner approved A · Split with [three disclosure icons](../../docs/foundation/tracker.html#ct/icons). Boxed plus/minus is the default. The independent visual review found it easy to distinguish from the current-step triangle. Neon preferred the chevron for small targets and flagged a risk of confusing a square with a checkbox. Keep a visible plus or minus, an independent focus rim and an explicit action name in either state. The chevron and gold folder are author choices.

[Compare the alternatives](../../docs/foundation/tracker.html#ct/compare). Both reviewers prefer **A · Split**. At 380 px the independent Chromium review measured 248 px for the title in A and 202 px in B (188 px in German). In 48 layout combinations, 21 of 672 visible titles clipped in A, 100 in B and 34 in C. B spells out the actions. C needs an extra step to reveal them. Keep full titles accessible in every layout.

Neon reviewed the prototype source. Its findings covered Back from the shopping drawer, deferred changes belonging to the wrong run, stale links and color cues on transparent backgrounds. The independent browser pass also found notes surviving a run change and the wrong item after successive removals. The [browser suite](../../tests/foundation/tracker.cjs) covers the revised flows. Native chat input, secure frames and strata remain unverified.

[M4 verification](m4.md) covers the three marks, independent regression checks and native handoff. The generated tracker now tests that its first item is present when opened and reopened.

**M5 · 20 December 2026.** The owner approved the recommended responsive layout from `8201bb1`. [Try the recommended layout](../../docs/foundation/report.html#report/auto) or [compare all three](../../docs/foundation/report.html#report/compare). Neon’s source review selected **A · Fixed detail** with **B · Drawer** where the list would become cramped. The independent Chromium review reached the same conclusion. A keeps the selected row visible beside the detail at 940 px. B avoids scrolling two regions at compact widths. C keeps detail inline but pushes other rows away and takes more scrolling.

The reviewer exercised 144 individual layout cases and 96 more with automatic switching. All 240 returned to the selected row with Escape. Protection stayed visible in all 96 automatic runs. At normal height, cost and profit were visible in 48 of 48. The Refresh button needed scrolling in one Russian 125% case. Short reports can scroll to reveal more. The mock switches at 53 em or on short reports. Lua should use available space and measured content.

Review corrections move protection before prices, distinguish missing dates from zero, retain matching selections across pages, preserve compact navigation focus, and separate closing the report from closing its native host. The merchant example defers switching during a decision. The [browser tests](../../tests/foundation/report.cjs) use fictional data, with up to 1,000 stacks paged 20 at a time. They cannot prove frame recycling, actual host collisions, secure input or runtime cost.

[M5 verification](m5.md) records the fixes, active owner tests, practice flows and remaining live checks. The [measurements](measurements.md#m5-candidate) include the report and the full list separately.

**M6 · 20 December 2026.** The owner approved the recommended B for item exceptions and A for routes from `055ebd8`. Compare the [item warning](../../docs/foundation/decision.html#item/compare) and [two destinations](../../docs/foundation/decision.html#route/compare). Both reviewers selected **B · Separate follow-up** for the character’s lasting exception. It applies even if the purchase fails. A normal purchase must never set it by accident.

For directions, Neon preferred **C · Explicit choices** for distance labels and a two-button footer. The independent Chromium reviewer preferred **A · Secondary action**. I recommend A. It keeps both destinations visible without repeating them, respects [Closest Vendor’s preferred route](https://github.com/NullStatBonus/wow-closest-vendor/blob/cedde56f/ClosestVendor/Core.lua#L940) and avoids an extra step. The cost and authority of remembering an item differ from choosing a waypoint. Keep the game’s protected decisions native and use existing two-action confirmations when only one action is available.

Neon reviewed supplied sources. The Chromium reviewer exercised narrow and wide variants, translated labels, repeated keys, double clicks and competing owners. Corrections keep the consequence by the amount, give long text room to scroll, correct the action labels, isolate preview tint and reject stale item data. An old answer cannot accept the next request. A third request cannot silently displace a queued one. [Offline tests](../../tests/foundation/decision.cjs) cover all eight scenes. [Runtime verification](m6.md) covers the same races, provider order, input focus and exceptions. Both clients passed the independent decision and release probes. Live checks remain with the owner.

**Playtest update · 20 December 2026.** After finding a grainy chevron, the owner approved [borderless tracker actions](../../docs/foundation/hud.html) with boxed plus/minus for CheckThat, right chevrons for Closest Vendor and [import practice instructions](../../docs/foundation/index.html#import). Both independent reviews supported borderless controls. The browser reviewer recommended different signs for expanding and choosing a vendor. Neon preferred a chevron and a list. Keep all three expand choices. Browser tests cover restored keyboard focus, edges at zero fill and fresh counts when reopening a practice report. Use executable checks for line endpoints, row reuse and activation. Static policy cannot verify rasterization. The owner requested another live check before the PR.

**Qualification · 20 December 2026.** The owner approved the combined review for `7972b4f`. The refreshed practice build was installed on Era and Forever. This approval covers shipment of the library. It does not establish individual native results for every task. The [candidate](qualification.md) passed all 40 mapped flows on both simulated clients. The manual package rehearsal included all five pinned hosts and cold rollback. The [measurements](measurements.md#m6-and-qualification) identify the size increase at equal dependencies, latency variation and the shortfall against the Closest Vendor code reduction goal. Live input, protected actions, layering and scale remain with the owner.

## Current delivery decision

See the [M1 review](baseline.md) for findings and the two independent mockup selections. The owner approved simulation-based merges on 20 December 2026. This supersedes the earlier recommendation to require a live smoke test before M2. Every milestone still needs owner approval. Do not tag the merge or include PR #91.

## Scope change after the first two reviews

The owner clarified that application services should be swappable, that LTT should retain its own visual implementation and that a small AceDB dependency is acceptable. The [revised plan](plan.md#three-backends-one-experience) replaces the extra renderers with real native WoW, Ace3 and Foundry startup tests. The default managed starter embeds AceDB and CallbackHandler. Existing host stores remain supported. Prior reviewer comments on M1r, M1t and QR below describe earlier tasks and do not constitute approval of this scope.

## Service boundary review

**Claude Opus 5.5 and agy Gemini Neon High both supported baseline work only.** Each reviewed the revised plan, checklist, mockup brief, audit and #50 text independently. Both asked to keep M1 on hold for B6. This review covers the application services proposal. Earlier feedback about swapping renderers is preserved below for context.

| Feedback | Revision for owner review at B6 |
| --- | --- |
| Both · a second prompt could silently drop a request | UX18, M1s and M6a separate settlement from authorization. Explicitly defer the second request or cancel the first with a result before replacement. A stale click dispatches nothing. Keep UX37 native and inert. |
| Opus · a startup change alone proves too little | M1u uses one merchant-close declaration to test actual native, AceEvent and Foundry registrations, teardown and re-enable. No global event service or new renderer. |
| Both · protect an existing Foundry.DB user | M1v adds a populated H fixture. Its existing writer survives reload and rollback. The shared unavailable page handles missing profile operations. AceDB never opens that root. |
| Neon · simulations cannot qualify the minimal bundle | M1 requires real Era and Forever load, profile callbacks and persistence before M2. Compare a clean native package with the two framework packages. |
| Neon · reduce repeated testing | Use one native round trip per client at M1. Keep all six directed package changes once in automated qualification. Run the full matrix at M1, M3 and qualification, plus changes affecting shared services. |

These changes reflect the reviews. The reviewers did not run the tests or approve the resulting edits. The new baseline and milestone approvals are still open.

## First pass

**Both advised holding implementation.** They supported LTT-first delivery, the single Profiles experience and host ownership. They found that switching storage alone did not prove rendering independence, and that decisions, gameplay safety and real-host evidence came too late.

| Concern | Reviewer | Resolution |
| --- | --- | --- |
| Safety before irreversible actions | Both | B5 and M1s test #51 and #52 with an inert merchant. Validate before M3e uses destructive commands. Replay in M6. |
| Equivalent storage paths leave renderer coupling untested | Both | B4 names the interface constraints. M1r uses a recording renderer. QR requires an independent working control implementation with unchanged feature code. Keep the portability claim narrow. |
| Six intermediate contracts are premature | Both | Use six internal milestones and a single proposed version. Candidate APIs remain changeable. Only distributed runtimes need a fresh minor. No independent addon loses its old call path. |
| Building a second AceConfig interpreter | Neon | Give LTT the form definitions. M3c–e accepts explicit field bindings for #77 and #78. Avoid general option-tree translation and any automatic mixed rendering. |
| Settings and visual work too broad | Opus | Use approved default roles for M1. M2 establishes variations. M3 separates registration and launchers from fields and confirmations, with a checkpoint between them. |
| Review steps absent from the task sequence | Opus | Add opening approval and closing comparison tasks at every milestone. Show complete galleries every time. Use alternatives for disputed decisions. Keep fixed visuals in pure backend comparisons. |
| No native entry criteria or combat-specific fixture | Both | B0 names a tester and builds. B2 and M1a need native evidence before input sign-off. M4e isolates protected controls and tests deferred layout. |
| Real-world coexistence | Neon | M5p and M6c test two companions, three notices, a decision and a sample. Use existing defaults first. Share only placement if two owners demonstrate a remaining collision. |
| Regressions in old addons and test integrations | Neon | M1x explicitly replays UX-10. The provider matrix includes old-only providers, partial capabilities, both orders and independent fallback behavior. |
| Coverage gaps, especially audit 31–40 | Both | Each UX ID names implementation tasks, a closing milestone, evidence requirements and a pass condition. M5f covers tab and minimap lifecycle. M6n covers trainer filtering and reset warnings. Q0 verifies the map. |
| Unproven usability and cost | Both | Test native contrast, minimum scale, targets, keyboard and localization. Compare pinned examples and selected disposable host trials. Separate synthetic costs from native p95 and time manual work. Re-estimate after proof. |

## Where the recommendations differed

- **Alternatives.** Opus requested explicit alternatives for import. Neon cautioned against inventing three variants for an invisible backend change. Show three working import layouts, then vary the backend under the same approved screen and compare behavior. Keep a complete gallery even for a backend-only release.
- **Compatibility.** Keep the shipped Ace route where required. Avoid a generic interpreter and avoid removing the ability to migrate a registered field without duplicating its writes. Reuse approved LTT components for every new visible control.
- **Placement and budget.** Neon proposed shared slots and a hard byte cap. Verify collision behavior before adding a new shared service. Keep measured size growth as a qualification decision with an explicit exception process. Never trade away accessibility, input safety or data integrity to meet it.
- **Host trials.** Use local disposable trials for line counts. No changes to working addon branches. Private SellThat trials remain opt-in. No production changes or requests to integrate during this roadmap.

## Second independent pass

**Both supported starting baseline B0–B5 only.** They found no remaining planning blocker to measuring the current state and preparing the baseline gallery. This is advisory feedback. Owner authorization, implementation, release and adoption are separate.

Both reviewers received the revised four planning files and the same contract again, separately. Their additional recommendations are reflected below. The decision below records the second pass at that time.

| Requested correction | Recorded decision |
| --- | --- |
| Both · prove a functioning renderer early | M1r keeps the recorder. M1t swaps real construction and teardown on one representative flow before M2. QR repeats the experiment during qualification. |
| Both · baseline ownership and alignment | B3 fixes the line-count denominator. B5 assigns the baseline gallery. B6 records owner acceptance of scale, hit areas, comparison, revised estimates and M1 scope. Each milestone approval covers backend work as well as visual work. |
| Opus · stale review builds | Record every eligible file hash and identify the actual winner where possible. Reject a stale equal-minor test even when the version string appears correct. |
| Opus · compatibility with existing installations | QP requires manual testing of unchanged pinned packages with the candidate harness, both load orders and both clients. Keep private checkout selection explicit and separate from CI. |
| Neon · protection before price | UX25 and M6d verify KT and ST section ordering, Shift-only details, no hover scans and stale replies. M6g separately records bag-provider evidence. |
| Neon · live evidence versus simulation | Record pending native states explicitly. Allow offline preparation while blocking native claims, #87 closure, M4 sign-off and qualification without the required native results. |

**Limits.** These are independent design reviews of supplied documents. No reviewer certified runtime behavior, production compatibility, timelines, visuals or the availability of the game installation. All proposed releases and design changes remain subject to owner review.
