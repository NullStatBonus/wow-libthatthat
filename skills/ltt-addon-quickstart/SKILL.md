---
name: ltt-addon-quickstart
description: Choose, audit or integrate LibThatThat (LTT) widgets for a new or existing World of Warcraft addon on Classic Era and WoW Forever. Use for widget recommendations, direct Ace replacement, shared Profiles, version and packaging checks, interactive mockups and tested starter addons.
---

# LibThatThat for addon authors

Match your response to the player task and the exact scope the user asked for. Keep recommendations and audits read-only. Stop after review when asked for a browser mockup. Never push, publish, deploy, merge, tag or open external issues unless the user explicitly asks.

1. Read [the shared task guide](references/player-tasks.md). Use the full reviewed commit for new projects. Default to native startup, rendered pages and a native report on minor 17. Choose a different loader only for a known project requirement. Keep existing loaders when integrating. Honor a requested revision or a consumer's installed version. Distinguish current, proposed and unknown capabilities. Check actual source and public docs when available. Never infer availability from a mock, an issue or a version string alone.
2. Audit before suggesting changes. For a new project capture task, trigger, scope, clients, data, effects and unknowns. For an existing one trace the command, event or launcher through actual wrappers, Ace registration and presentation, private access, duplicate controls, native behavior and fallbacks. Compare both manifests, packaged revision/hash and the active LibStub provider when observable. Cite files and symbols. Identify what to keep, remove or defer. Ask only about unknowns that change the choice.
3. Choose the smallest supported composition. Distinguish public components, composition, addon logic, Blizzard behavior and reusable gaps. Preserve host decisions, profiles, saved data, transactions and protected actions. Require NewProfilesPage for profile management. Never render Profiles with Ace, a custom page or a legacy fallback. Never patch pooled widgets or add a dependency to imitate an available control.
4. For a gap, inspect the requested source and [existing issues](https://github.com/NullStatBonus/wow-libthatthat/issues?q=is%3Aissue) including closed reports. If inaccessible, say what remains unverified. Give a safe fallback plus the smallest reproduction and pass condition. Draft an issue only if requested. Obtain separate authorization to publish it.

## Pick the first working example

For “remember a preference per profile”, use the [managed starter](references/first-addon.md#generate-an-approved-starter). For “show a temporary supply list”, use [the tracker](references/first-addon.md#temporary-tracker). Both include a working feature, both manifests and tests. Ask about player behavior when needed. Leave framework selection out of the default path. Existing hosts use the [migration notes](references/player-tasks.md#existing-addons-on-17).

## Answer compactly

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
