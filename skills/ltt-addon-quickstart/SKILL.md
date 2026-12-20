---
name: ltt-addon-quickstart
description: Choose, audit or integrate LibThatThat (LTT) widgets for a new or existing World of Warcraft addon on Classic Era and WoW Forever. Use for widget recommendations, direct Ace replacement, shared Profiles, version and packaging checks, interactive mockups and tested starter addons.
---

# LibThatThat for addon authors

Start with the requested player task and the requested scope. Advice and audits are read-only. A request for a mock ends at review. Do not infer permission to publish, deploy, merge or tag from a request for implementation.

## Choose the right reference

- **Recommend a widget** · [Player tasks](references/player-tasks.md) maps intent to a tested Lua recipe, dependencies, limits and alternatives.
- **Audit, upgrade or debug an existing addon** · [Offline integration guide](references/integration.md) covers provider checks, load order, Profiles, failures and ownership. Trace real source and packaging before recommending replacements.
- **Start an addon** · [TrailKit walkthrough](references/first-addon.md) builds, tests and verifies a starter. Preserve existing projects. Never run the generator over them.
- **Prototype a visual change** · Adapt the [interactive example](assets/review.html) with fictional data. Follow [review before coding](references/first-addon.md#review-before-coding). Open it locally, describe simulated behavior and obtain explicit owner approval before visual implementation.

## Decide from evidence

For new work identify the trigger, visible result, data, clients and side effects. For existing work follow the command, event or launcher to the actual frame and callbacks. Compare both manifests, packaged files and observed LibStub provider separately. Cite files and symbols. Mark unavailable evidence unknown. Check the chosen revision against the API. Respect the host's current pin unless an upgrade is authorized.

Use the smallest public composition. Keep persistence, transactions and protected actions in the host. Require `NewProfilesPage` for Profiles on every route. No Ace-rendered Profiles, replacement renderer, extra confirmation or fallback to legacy UI. Never patch pooled controls.

If a real gap remains, check existing reports including closed issues when accessible. Give the closest public API, safe fallback, a minimal reproduction and an observable pass condition. Report when the issue search is unavailable. Only file an issue with authorization.

## Answer the author

Lead with one choice per task. Explain why, link the matching example, name the required methods and minor, show what data flows into the callback, and identify code to keep or remove. Finish with the smallest observable check for each client. For approved implementation, include package verification, results and remaining native checks. Preserve approvals and ask only about decisions that would change the work.
