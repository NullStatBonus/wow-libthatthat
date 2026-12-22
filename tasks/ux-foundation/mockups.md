# Review the experience before each release

[Plan](plan.md) · [Release tasks](todo.md) · [40 validation flows](audit.md) · [UX contract v1](../../docs/UX-CONTRACT.md) · [Design review rules](../../docs/archive/ROADMAP-UX-V1.md#review-and-merge-rules)

**Required for every milestone and release, including invisible backend work, split releases and later themes.** The [baseline and M1 gallery](../../docs/foundation/index.html) is available for review. Later milestones include their own new examples. No mockup, visual selection, Lua change or release is approved by this plan. Keep a cumulative, local HTML gallery with linked scenarios and resettable fictional data. Every visible affordance must work. Record exactly what the browser simulates.

## How to review

1. Start with the live [#50 contract](https://github.com/NullStatBonus/wow-libthatthat/issues/50) and the affected clauses. State the player’s intent, conditions, host boundary and expected result. Capture the working baseline and a prospective example. Use one visual convention per comparison. Use labelled fictional mockups for design review and keep actual in-game captures in a separate evidence set.
2. Reuse settled decisions. Where a material design choice remains, supply **three working alternatives** A/B/C with identical content, dimensions, commands, locale and starting state. Allow switching without losing the scenario. Compare at full size and side by side. Change the disputed variable only. For a pure backend change, show identical screens and observable state traces without inventing visual differences.
3. Open locally in the browser. Share the release gallery, recommended option, tradeoffs, alternatives and unresolved questions with the owner. Ask agy and a separate adversarial reviewer to select independently against the contract. Record objections and reproduce them. Reject unsafe variants. Revise when none passes.
4. **Before any milestone runtime Lua**, obtain explicit owner approval for the chosen experience. Repeat for material changes. Before shipping, compare the running LTT example to the approved mock at the same size and state. Record intentional differences or return to review. Addon-specific changes later require their own working mock and approval.
5. For each scenario record expected and observed result, callback and write counts, active owner and focus, tested provider and order, client build, viewport, locale, scale and evidence link. Separate browser, simulation and native results. Record pass, fail, unverified or inapplicable with justification. A screenshot alone cannot prove input or writes.

**Every gallery** includes keyboard and mouse paths, resize while open, deterministic reset, short and long labels, no data, normal data, pending, failure, disabled reason, stale data and recovery as applicable. Verify 340, 580 and 940 px widths, short height, the smallest supported scale, black and bright scenes, grayscale, transparent surfaces, silent use and German, Russian and Chinese samples. Long text cannot cover amounts, action labels, focus or Cancel. Use no real player data or gameplay actions.

**Proposed design targets for owner review.** Agree the smallest supported game scale on each client at baseline. Test the lowest, 100% where supported and the highest. Aim for 4.5 to 1 text contrast and 3 to 1 for meaningful boundaries and focus against the effective scene. Aim for 24 × 24 UI-unit action targets. A 20-unit compact row is a stress case. If distinct controls cannot fit, grow the row or reflow. Never overlap invisible hit areas. Use a check, marker or text alongside color. At zero background test an outline or shadow for visible text without restoring an unwanted panel. Respect explicit user opacity and record any unsupported combination. These are proposed product targets, not a certification.

**Control the matrix.** Cover pairs of size, scale, language and state across the gallery. Additionally run every critical action at 340 px, short height, minimum scale, 0% background, bright and dark scenes with long German, Russian and Chinese text. Require keyboard-readable chart data and status without hover. Measure the mock and the native capture separately. Compare against B3’s baseline. Do not test only a preferred variant.

## Baseline

Lead with the inert #51/#52 merchant case. Show three bundles requested, one approved, a quote change before submit and a pending or partially confirmed result. The LTT team prepares the gallery at B5. Record minimum scale, target size, contrast, timing and estimated effort for dated owner acceptance at B6. Record the current 16 look and interaction budget for all high-priority flows. Use the same multilingual fixture and a keyboard-only replay. Include explicit evidence of current differences between a registered group, a shared form and a custom control. Capture first meaningful action, click count, visible status and what happens when the user backs out.

## M1

**Author walkthrough.** Start with “Build a supply tracker and remember my settings”. Show the generated addon, its tests and a short explanation of what shipped. No setup questionnaire. Compare a temporary tracker with the complete settings example. Put the optional project preset and inventory in developer details. Simulate an existing project with a known entry point and one with conflicting owners. The latter must keep its files untouched.

**One experience across three backends.** Compare [native WoW, Ace3 and Foundry](plan.md#three-backends-one-experience) builds of the same addon. The same six Profiles rows use the same AceDB helper. Let the reviewer replay a fixture against each simulated build outside the player window. Show selected loader, actual active modules, writes, callback counts, focus and stored values. Never present a player-facing backend switch. Verify first load, Home → Profiles → Reset → Cancel, Switch → Reload, invalid paste, corrected paste, recent plan selection, copying a redacted report and Escape. Simulate a rebuild preserving an inactive profile and a rollback. Test a missing CallbackHandler, stale module, late load and a conflicting owner. Show the existing native store, populated Foundry.DB with unsupported Profiles, registered compatibility and frozen caller separately.

**Compare** a combined import panel, an expandable recent-plan picker and a two-step choose/paste view. A successful import dispatches once. The UI must remain usable while another addon opens its report. Demonstrate idle tracker and combat-menu recovery in an input test scene. Include early decisions for a stale quote, single approval and cancelled training. Close the merchant in each service example. Show one event, one cancelled request, no purchases and a rejected late click. Show B arriving while A is active. Explicitly defer B or cancel A before showing B. Verify that a displaced A receives one result and no late click can approve it. Keep the native purchase prompt in a separate inert fixture. Show the registered bridge as a design target until M3, with missing capability explicitly simulated. No claim that a browser is running a real backend.

## M2

[Compare A, B and C](../../docs/foundation/style.html#check/compare) · [Vendor](../../docs/foundation/style.html#vendor/compare) · [Settings](../../docs/foundation/style.html#settings/compare)

**A control library authors can trust.** Show real compositions for the compact checklist, a dark vendor panel and a full settings page. Include each visual family in its normal, hovered, focused, selected, pressed, disabled and error states as applicable. Change background, edge, text and icon visibility independently at 0, 50 and 100%. Include open menus, header actions, inline currency, progress and history. Recycle the same row with a new ID and style.

**Compare** quiet text with an indicator, a recessed low-emphasis face, and an outlined compact trigger for secondary actions. Preserve Raised Steel primary actions and existing opt-in styles across all three. Compare Close at both scale limits and check the full hit area, label and safe Escape path.

## M3

[Compare A, B and C](../../docs/foundation/settings.html#kt/compare) · [Vendor price](../../docs/foundation/settings.html#st/vendors) · [Search](../../docs/foundation/settings.html#cvn/home) · [Class change](../../docs/foundation/settings.html#ddt/watch) · [Plans](../../docs/foundation/settings.html#ct/plans) · [Profiles](../../docs/foundation/settings.html#kt/profiles)

Toggle Bank to update the Copper Bar preview. Turn off Icon tint and check the disabled reason, then restore it. Choose a destination under Game Settings and run the matching command. Track opens, writes and prompts on the right. Use Change selection during a confirmation and check that stale actions cannot write. The review uses fictional data and simulated routes.

**One settings experience.** Use the five launch patterns. Open Home from a category and the same window from a slash command. Show KT bag locations, a nested integration with changing status, CT plans and destructive actions, CV search, DDT class refresh and ST provider links. Include all six shared Profiles rows, one named confirmation, a locked option, active draft, deep link, failure, Retry and return. Show a settings page with three currencies and a preview alongside live state.

**Compare** a wrapping check group, an inline disclosure and a labelled summary with a detail drawer for the same many-choice example. Keep Home first, the Addon tail and standard Profiles identical. Test callback counts, width, translation and keyboard order after a dynamic refresh.

## M4

[Compare A, B and C](../../docs/foundation/tracker.html#ct/compare) · [Compare expand icons in A](../../docs/foundation/tracker.html#ct/icons) · [Vendor HUD](../../docs/foundation/tracker.html#cv/a) · [Materials](../../docs/foundation/tracker.html#kt/a) · [Item links](../../docs/foundation/tracker.html#ddt/a) · [Sale records](../../docs/foundation/tracker.html#st/a) · [Run card](../../docs/foundation/tracker.html#card/a)

Expand a category, open More on another, then jump to a third. Only jumping should move the gold marker. Try 24 px rows, longer labels and 125% scale. The alternatives share the same fictional run. The browser simulates links, combat and protected boundaries. Native input and frame ordering remain game checks.

**A tracker that leaves gameplay alone.** Present a 380-wide checklist with 14 rows, 20-unit row height, jump, expansion and More. Pair it with a locked HUD and searchable alternatives. Refilter with focus in search, wheel over a row, page, shrink, reuse rows, open and dismiss a menu, and return to typing. Include the KT Materials inspector and shopping drawer return, an input receiving a link, a retained draft and a disappearing item.

**Compare** leading disclosure with trailing More, distinct labelled trailing actions, and a compact action area that expands on deliberate focus. Each alternative must keep independent actions accessible without hover and must preserve the current step. Browser key simulation cannot settle actual movement or combat safety.

## M5

[Recommended layout](../../docs/foundation/report.html#report/auto) · [Compare A, B and C](../../docs/foundation/report.html#report/compare) · [Merchant](../../docs/foundation/report.html#merchant/auto) · [Finance](../../docs/foundation/report.html#finance/a) · [Checklist](../../docs/foundation/report.html#checklist/a) · [Auction House](../../docs/foundation/report.html#auction/auto) · [Recovery](../../docs/foundation/report.html#recovery/a)

Select a protected stack. Change Width from 940 to 340, or turn on Short. The recommended layout keeps detail beside the report when it fits and opens a drawer in tight spaces. Press Escape to return to the item. Try 1,000 rows, sort, rescan and remove the selection. Compare the three alternatives independently at full width or together at equal smaller widths. Client labels use the same fictional data.

**A complete screen from data and actions.** Use a standalone and docked version of the same inventory report. Switch Today → Sell → Finance. Search, filter, change sort, inspect and return. Resize against the merchant window and switch docking sides. Compare a compact strip, progress, a selected row, linked signed bars, empty dates, exact daily values and a protected item. Show the same shell hosting a checklist with multiple outcome segments.

**Compare** fixed side detail, a drawer and an inline expansion at identical widths. Preserve the same selected ID, visible cost, caveats and next safe action. Check 0, 1 and 1,000 rows, no misleading interpolation, no clipped Close and no loss of position.

## M6

[Item exception](../../docs/foundation/decision.html#item/compare) · [Vendor destinations](../../docs/foundation/decision.html#route/compare) · [Merchant](../../docs/foundation/decision.html#quote/a) · [Logs](../../docs/foundation/decision.html#log/a) · [Trainer](../../docs/foundation/decision.html#trainer/a) · [Notices](../../docs/foundation/decision.html#notices/a) · [Bag marks](../../docs/foundation/decision.html#bags/a) · [Recovery](../../docs/foundation/decision.html#recovery/a)

Try **Review exception** on B, then go back and buy once. Repeat with a price change during acceptance. For vendor directions try both nearby destinations. Compare how quickly each alternative identifies the destination and the waypoint it will replace. Queue another request, finish the first and check the event trace before continuing. Change width to 340, enable Short and Long explanation and try 125% scale. Nothing in this gallery can call a live addon.

**Explain and decide safely.** Simulate a trainer warning, pinned explanation, vendor choice, log clearing, item exception, bag tint and a stack of notices. Start a sample, then deliver a real warning and a decision. Verify mute, precedence, no duplicate dialog, and expired requests. Show a KT protection warning above ST price or exclusion in both owner orders. Toggle Shift on a stationary pointer and switch items while an old response is pending. Show the evidence trace for zero hover scans and no stale rows. Cover long consequences, price change, profile switch, missing helper, retry and a native protected boundary clearly labelled as such.

**Compare** a secondary action, separate follow-up and explicit alternate-choice layout within the same use case only where a third outcome is justified. Always show lasting effects in words. Keep Cancel reachable. If the choices have different authorization rules, preserve the native boundary. Never exercise a live transaction.

## Combined review

Repeat all six galleries against the immutable proposed adoption build. Compare native WoW, Ace3 and Foundry side by side on the same task. Include a short recording of the actual starter, three package inventories, the unchanged feature diff, transition results and harness measurements. Browser controls only simulate service selection. Require evidence from real packaged services for all three. If the runtime or approved visuals change after qualification, rerun the affected checks before merging. Require both client simulations for merge and deliver a combined native replay to the owner for separate live verification. Switch between a small tracker, a dense report and accessible Settings without restarting the gallery. Test five owners together and individually. Reopen a previously dismissed layer after an error and verify there is no stale input, draft or style from another owner. Share one review index with all 40 IDs, previous selections, open risks, before/after evidence and links to the running examples. No integration request until the owner accepts the combined result.

**Decision record per milestone and release** · Version and head · mock link and revision · affected UX clauses and audit IDs · alternatives and tradeoffs · independent choices · owner selection and date · approved states · runtime comparison · native gaps · next decision. A missing approval leaves the row open.
