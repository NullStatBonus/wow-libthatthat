# Shared addon UX contract · v2

**Classic Era and WoW Forever** · [Source #50](https://github.com/NullStatBonus/wow-libthatthat/issues/50) · [Delivery roadmap](../ROADMAP.md) · [Adoption](ADOPTION.md) · [Communications](COMMUNICATIONS.md)

A returning player should see what needs attention, what it costs and how to back out without checking four windows. Ordinary play should require no extra setup, daily review or routine acknowledgements.

Applies to Closest Vendor (CV), Don’t Do That (DDT), KeepThat (KT) and SellThat (ST). CheckThat follows the same Profiles requirement in its addon UI and remains an independent test harness. Each new CheckThat release must continue to support prior integrations. Examples use synthetic data and proposed English copy. Each host localizes complete messages.

## Review and delivery

Start with [#51](https://github.com/NullStatBonus/wow-libthatthat/issues/51) and [#52](https://github.com/NullStatBonus/wow-libthatthat/issues/52). A stopped purchase or an unverified price has the greatest consequence for a short session. Use [#59](https://github.com/NullStatBonus/wow-libthatthat/issues/59) during each visual review. Track the host rollout separately from LTT’s examples and tests.

- UX-1 · [#51](https://github.com/NullStatBonus/wow-libthatthat/issues/51) · Merchant approvals, cancellation and settlement
- UX-2 · [#52](https://github.com/NullStatBonus/wow-libthatthat/issues/52) · Unknown stock, stale prices and exact amounts
- UX-3 · [#53](https://github.com/NullStatBonus/wow-libthatthat/issues/53) · Item protection and market advice
- UX-4 · [#54](https://github.com/NullStatBonus/wow-libthatthat/issues/54) · Sound, visual notices and recap
- UX-5 · [#55](https://github.com/NullStatBonus/wow-libthatthat/issues/55) · Simultaneous alerts
- UX-6 · [#56](https://github.com/NullStatBonus/wow-libthatthat/issues/56) · Settings, command parity and profile scope
- UX-7 · [#57](https://github.com/NullStatBonus/wow-libthatthat/issues/57) · Move, docking and return
- UX-8 · [#58](https://github.com/NullStatBonus/wow-libthatthat/issues/58) · Previews, demos and practice
- UX-9 · [#59](https://github.com/NullStatBonus/wow-libthatthat/issues/59) · Visual roles, keyboard and translation
- UX-10 · Test prior integrations on newer CheckThat releases and revised integrations with their matching plans. Reuse [#42](https://github.com/NullStatBonus/wow-libthatthat/issues/42), [#43](https://github.com/NullStatBonus/wow-libthatthat/issues/43) and [#44](https://github.com/NullStatBonus/wow-libthatthat/issues/44)

Record each review against v2 and the current issue text. For design choices and release gates, follow [the adoption guide](ADOPTION.md).

## Ownership and adoption

- **LTT** supplies optional controls, presentation rules, examples and repeatable checks. Start with existing APIs. Demonstrate the same gap in two consumers before adding an optional helper. LTT has no shared database and requires no suite install. LTT offers one optional shared notice bus ([#110](https://github.com/NullStatBonus/wow-libthatthat/issues/110), not released yet). Each addon chooses whether to join. An addon that does not join keeps its own notices.
- **Hosts** own data, freshness, identity, permissions, localization, saved choices, transactions, callbacks and secure input. A display state never grants permission. Inspect the active provider and feature at the point of use. An embedded version alone cannot prove availability. Missing UI support must leave the previous safe path available. An unavailable check required for an action must leave that action blocked.
- **Versioning.** Clause IDs are stable. Add optional cases within v2. Changing a shared UX guarantee requires a compatibility review, a new contract major and a migration path. Addon integrations and test plans version independently. This document does not change the LibStub minor or authorize a release. Record adoption by clause, consumer revision, client and evidence in [#1](https://github.com/NullStatBonus/wow-libthatthat/issues/1). Each addon can upgrade or roll back independently.

## Changes in v2

- **What changed.** Contract v2 allows one optional shared notice bus in LTT ([#110](https://github.com/NullStatBonus/wow-libthatthat/issues/110)). The shared bus is not released yet.
- **Why.** Notices from several addons overlap on screen when each addon manages its own stack.
- **Compatibility.** Nothing changes for an addon that does not join. Every UX clause keeps its ID and guarantees. LTT keeps saved positions.
- **Migration path.** Each addon moves over in its own release. See [the shared notices design](../openspec/changes/shared-notices/design.md).

## UX-1 · One owner for each decision

One live question per decision. Show the action, subject, quantity, exact total, consequence and safe exit. Label a lasting exception separately from one-time approval. Recheck identity, units, cost, scope and protection immediately before acting. Dismissal, stale callbacks and repeated clicks cannot authorize another action. A busy prompt cannot silently replace or drop an outstanding request. Settle or explicitly defer each request. A submitted operation is still pending until the host observes its outcome.

**Merchant example.** CV requests three bundles of 200 arrows at 5s each. DDT owns any configured purchase question. One bundle approval covers 200 arrows and 5s only. A quote change cancels that approval. KT marks 20 Arcanite Bars while ST is reviewing them. With protection enabled, ST rechecks before staging and excludes the stack. ST reports only confirmed sales, once. Closing the merchant invalidates pending approvals. Each host still works alone.

## UX-2 · Same meaning and amounts on every surface

Use a state, plain-language reason and a safe next step when one exists. Keep availability, freshness and outcome separate. A missing value cannot be converted to zero. Show actual units, source age when material, exact copper at decision time and a sign for changes. Distinguish unit, bundle and total, cost, proceeds and profit.

| Situation | Example shown to the player |
| --- | --- |
| Disabled / unsupported / dependency missing | “Auction House is off. Open Settings.” / “Unavailable on this client.” / “Auctionator is unavailable.” |
| Loading / incomplete / stale | “Checking stock…” / “8 in bags. Bank unknown. Open your bank to refresh.” / “Last price 2h ago. Refresh before buying.” |
| No matches / measured zero / failure | “No materials match. Clear search.” / “0 in bank, checked now.” / “Couldn’t read stock. Reopen the bank.” |
| Estimate / request / confirmed partial result | “Estimated profit +1s 20c.” / “Requested 3 bundles.” / “Sold 3 of 5 stacks for 42s. Review the remaining 2.” |

On refresh remove obsolete reasons and actions together. Never offer Retry unless the host can retry safely. Reopening a view cannot resubmit a transaction.

## UX-3 · Protection before price

Keep native links, counts and tooltip behavior. Put protection or restrictions first, then the recommendation and reason, then optional details on Shift. Keep essential warnings visible without Shift, hover, color or sound. Use stable section order regardless of load order. Only the host that owns a fact states it.

**Example.** KT shows “Keep · Blacksmithing” above ST’s “Excluded from sale”. Shift adds known stock, unknown bank and any valid price basis. No competing “Sell now”, repeated heading or scan triggered by hovering. An old reply must never decorate the next item.

## UX-4 · Independent notices and sound

Separate the decision from on-screen text, sound and optional recap. Preserve the effective enabled and muted combinations on upgrade. One visual style and at most one cue per event per selected channel. Coalesce repeated refreshes, allow distinct attempts and recheck deferred notices after combat. A suppressed notice never suppresses a required question.

**Example.** CV uses Toast for new installs and Warning for existing users without a saved style. Switching styles leaves its tracker and buying rules intact. DDT can show a silent warning with the guard still active. KT can preview a toast while live loot alerts remain off.

## UX-5 · Simultaneous surfaces

At supported default placements keep transient notifications readable together and clear of required actions. Real decisions take priority over samples. Defer or discard obsolete informational updates before covering a prompt. Respect saved positions, including intentional overlaps. Do not silently reposition a player’s custom layout.

**Example.** Show KT loot, DDT advice and CV low ammo together. The purchase question remains clickable. A repeated bag update does not restart all three alerts.

## UX-6 · Settings, upgrades and scope

Home shows effective automation, scope and important exceptions. Explain consequential changes once with a recovery path. On ordinary login stay quiet. Keep bare commands, aliases and deep links. `settings` targets Home, `settings <page>` a supported page. Keep Home → host features and Appearance → integrations if present → Addon with Advanced if needed, Profiles where supported and About. Compact, keyboard and sidebar navigation expose the same eligible pages.

**Settings header.** Show the addon name above the localized `Profile: <name>` line. Pass the title and a live `scope` callback to `NewSettingsWindow`. Escape literal pipes once for display. Keep the stored key unchanged. Update the header after a profile change, even on a custom page. Keep login messages in chat. Use `Test settings` for temporary settings. If profile storage cannot be used safely, show `Profile: Unavailable`, retain the Profiles route and explain the lock without writing data.

**Profiles · required from LTT 1.0.16.** All five addons and future hosts offering profile management mount [`NewProfilesPage`](PROFILES.md) unchanged. Use the same six rows from every entry point. No Ace-rendered Profiles, custom replacement, fallback dialog or second manager. Use AceDB for storage or retain the native store. LTT alone confirms Switch, Reset, Copy and Delete. Hosts check eligibility, then perform one approved operation. Cancel, Escape, stale selections and unavailable data cause zero writes. If the descriptor is missing, explain that Profiles is unavailable and keep unrelated settings accessible.

Use the same validation and side effects for a control and its public command. Reading, invalid input and Cancel write nothing. On success refresh once. On failure reread authoritative state, preserve the prior value if rejected and avoid blind retries. Keep disabled values and explain why. Scope every switch, copy, reset, delete and temporary override. Preserve unrelated progress, data and evidence.

**Example.** `/cvn` opens Home for this character. `/st` retains its normal report. KT’s Endgame and Leveling choices can both be on or off. DDT test settings leave character progress intact. Returning from a test restores the correct live scope.

## UX-7 · Move, dock and return

Use Move for explicit placement changes. Done commits once. Cancel, Escape, locking or a scope switch discard the draft and show the current saved position. Reset position affects placement alone. Keep valid existing shortcuts. Clamp visible controls after resizing or scaling. Preserve selection, scroll and focus on return. Closing a companion leaves its Blizzard host open.

**Example.** Move CV’s tracker and cancel. A delayed Done cannot move the next character’s tracker. Dock KT and ST beside a short merchant window. Keep both reachable even when only one fits at a time.

## UX-8 · Preview, demo and practice

`preview` names supported samples and shows one on request. Use the live style with labeled sample data. `demo` covers several surfaces and can be interrupted. Keep existing guides skippable and replayable. Never let sample input buy, sell, post, change live decisions, certify a test or consume a real approval.

**Example.** KT previews tint without marking a bag item. DDT previews a warning without adding an exception. CV’s existing route demo explicitly uses real waypoints. Restore the prior waypoint while the demo still owns it and preserve a newer player selection. Focused previews never navigate.

## UX-9 · Readability and input

[Visual roles and keyboard checks](VISUAL-ROLES.md) · [Interactive examples](ux-review.html)

Use consistent heading, body, secondary text, warning and action roles, client fonts and localized whole phrases. Keep host-specific meanings and saved appearance. At zero background opacity remove fill and edges independently of text and icons. Provide visible focus, plain words for color or audio cues, a non-hover route to critical details and a reachable dismiss action. Escape dismisses the active layer safely where supported. Do not intercept gameplay keys or modify protected controls.

**Example.** KT’s “Leveling”, DDT’s “Save your gold” and CV’s “Low ammo” retain different meanings in grayscale. Long labels wrap without hiding price, action or Cancel. ST’s report returns to the invoking row after closing details.

## UX-10 · Communications and CheckThat compatibility

Follow [#42](https://github.com/NullStatBonus/wow-libthatthat/issues/42), [#45](https://github.com/NullStatBonus/wow-libthatthat/issues/45), [#48](https://github.com/NullStatBonus/wow-libthatthat/issues/48) and [#49](https://github.com/NullStatBonus/wow-libthatthat/issues/49) for local replies, support copy and history. Keep localized player text, reviewed support exports, local history and test evidence separate. Copy only the previewed scope. Keep identities, custom profile names and hidden history out of shared diagnostics. Confirm new irreversible clears and limit them to the named store. Preserve legacy commands.

**CheckThat owns backward compatibility.** Upgrading CheckThat alone must keep a previously working integration usable. Hold the addon, bridge, matching plan and test inputs fixed. The newer harness must honor the earlier API calls, plan formats, evidence semantics and saved runs without requiring authors to edit, recompile or republish their integrations. This applies to third-party addons too.

**Addon authors can change their integrations and plans.** An addon release may replace its bridge, change log paths, formats, clocks, retention or wording, introduce facts and revise or replace plans. Ship matching tests and declare any new CheckThat requirements. There is no requirement to keep emitting old evidence, support every historical plan against the new addon or make an older CheckThat understand new features.

**Example.** DDT’s `plans/dontdothat.purchases.yaml` checks `^confirm: declined ` when the player cancels training. A CheckThat upgrade must still recognize that line with the original addon and plan. A newer DDT can instead report a run fact such as `purchase.result=declined` and ship a plan that checks it. The new release can retire the old line. In the offline test, check separately that no training purchase occurred. A missing observation cannot prove a pass.

| What changes | Acceptance check |
| --- | --- |
| CheckThat only | Replay prior addon and plan pairs unchanged, including previously compiled plans. Check calls, evidence matching, verdicts and saved run recovery against the same inputs. Include a negative case. |
| Addon, integration or plan | Test the revised combination against its declared CheckThat requirements. Check the intended behavior and failure cases. Update affected fixtures with the change. |
| CheckThat is absent, late or too old for a new feature | Ordinary gameplay still works. Skip unavailable calls and surface unmet test requirements. Missing evidence stays unverified. |

## How to verify adoption

Start with the [addon audit](ADOPTION.md#start-with-an-audit) before design or implementation. Use its baseline and decisions for the checks below.

1. Record each applicable clause as pass, fail, unverified or inapplicable with a reason. Compare the same synthetic inputs before and after, with relevant peers absent and present, both LibStub load orders, older active APIs where supported and rollback. Use [#19](https://github.com/NullStatBonus/wow-libthatthat/issues/19), [#43](https://github.com/NullStatBonus/wow-libthatthat/issues/43) and [#44](https://github.com/NullStatBonus/wow-libthatthat/issues/44). Existing defect reproductions are evidence of a gap until the corrected behavior passes.
2. Run applicable offline fixtures on both clients. Assert visible text, focus, calls, changes and forbidden side effects. Use the UX-10 check for each component that changed. When both change, run the prior integration against the new harness separately from the revised integration. No live trades for testing.
3. Follow the existing [adoption review](ADOPTION.md) for visual changes. Check narrow and short layouts, long translations, scaling, muted audio and keyboard interaction. Record native font, sound, geometry and protected-input results separately from simulation.

## Existing work

[#4](https://github.com/NullStatBonus/wow-libthatthat/issues/4) owns the settings shell and Profiles. [#39](https://github.com/NullStatBonus/wow-libthatthat/issues/39) and [#40](https://github.com/NullStatBonus/wow-libthatthat/issues/40) own native item checks. [#42](https://github.com/NullStatBonus/wow-libthatthat/issues/42) owns communications and reports, including the work in PR [#47](https://github.com/NullStatBonus/wow-libthatthat/pull/47). [#1](https://github.com/NullStatBonus/wow-libthatthat/issues/1) tracks independent releases. Keep host-specific fixes and release decisions in their existing repositories.
