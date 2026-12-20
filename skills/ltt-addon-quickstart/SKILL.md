---
name: ltt-addon-quickstart
description: Choose, audit or integrate LibThatThat (LTT) widgets for a new or existing World of Warcraft addon on Classic Era and WoW Forever. Use for widget recommendations, direct Ace replacement, shared Profiles, version and packaging checks, interactive mockups and tested starter addons.
---

# LibThatThat for addon authors

Match your response to the player task and the exact scope the user asked for. Keep recommendations and audits read-only. Stop after review when asked for a browser mockup. Never push, publish, deploy, merge, tag or open external issues unless the user explicitly asks.

## Pick the right reference

- **Recommend a widget.** Read [Player tasks](references/player-tasks.md) for tested Lua recipes, minimum LibStub minors, dependencies, fallbacks and alternatives.
- **Audit, upgrade or debug an existing addon.** Read [Offline integration guide](references/integration.md) for provider checks, TOC load order, the `NewProfilesPage` contract, failure modes and host ownership. Trace real source files and packaging before suggesting removals.
- **Create a new addon from scratch.** Read [TrailKit walkthrough](references/first-addon.md) to generate, test and package a starter. Never run the starter generator over an existing project.
- **Prototype a visual change.** Adapt the [interactive browser example](assets/review.html) with fictional data outside the shipping addon folder. Follow [Review before coding](references/first-addon.md#review-before-coding), list what is simulated and wait for explicit owner approval before editing visual Lua.

## Work from evidence

- **New features.** Identify the trigger, visible result, data source, target clients and side effects before choosing a widget.
- **Existing addons.** Follow every slash command, event and Blizzard launcher to its actual frame, getter and writer. Inspect Classic Era and WoW Forever manifests, packaged ZIP files and any observed LibStub provider separately. Cite exact files and symbols, and mark unobserved items unknown.
- **Pin discipline.** Check every recommended method and option against the addon's target LTT revision. Respect the current pin unless the user authorizes an upgrade.
- **Minimal public composition.** Choose the smallest public LTT API that fits. Keep persistence, localization, transactions and protected actions in the host. Never touch pooled controls or add extra dependencies that the chosen widgets do not require.
- **Trace the visible controls.** Inspect each page descriptor and launcher. A registered group without a renderer uses AceConfigDialog inside the LTT shell. Identify custom controls, hooks into widget internals and fallback-only paths separately from database and registry calls.
- **Profiles rule.** Require `NewProfilesPage` (minor 16) on every Profiles route. Never render Profiles through Ace, add a custom renderer, stack a second confirmation or fall back to legacy Profiles UI.
- **Missing capabilities.** When a real shared gap exists, check existing LTT issues if accessible (or report that issue search is unavailable). Provide the closest public API, a safe fallback, a minimal reproduction and an observable pass condition.

## Structure your reply

1. Lead with one concrete API choice per player task and explain why it fits.
2. Link the matching recipe or reference, name the minimum LibStub minor and every required method, and show what data flows into callbacks.
3. For existing addons, list what duplicated code to remove and what host logic to keep.
4. End with the smallest observable check for Classic Era and WoW Forever. For approved implementations, report the exact verification commands, ZIP check results and remaining native client checks separately from simulated runs.
