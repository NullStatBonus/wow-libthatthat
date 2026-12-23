# Addon integration and adoption

[Player experience v1](UX-CONTRACT.md) · [Shared settings contract](SETTINGS.md) · [Packaging and diagnostics](INTEGRATION.md) · [Library issue 4](https://github.com/NullStatBonus/wow-libthatthat/issues/4)

Each addon ships independently. The acceptance test starts with what a player sees after opening Settings. Embedding a new file or decorating a few existing widgets leaves the adoption incomplete.

**Next integration round follows the LTT merge.** After the library ships, audit and update or create one integration issue per project, then migrate KeepThat, SellThat, Closest Vendor, Don’t Do That and CheckThat. All addon-owned presentation uses LTT. Include startup, errors, missing-dependency states, attached windows, alternate entry points and secondary actions. Prove those paths without Ace-rendered controls, host-built replacements or child-frame patches. Record native or protected boundaries and the exact reason with a test. The host retains eligibility, storage, commands and transactions. Each addon remains independently releasable.

**Startup choices.** Three supported backends share one LTT presentation. Preserve each existing addon's working storage, data ownership and lifecycle by default. Adoption never requires a database migration or backend selection in each screen. See [startup and migration](TOOLING.md#startup-and-migration-reference).

## Start with an audit

Every new LTT integration starts with an audit. Record the findings in the addon's integration issue **before planning the migration, building mockups, changing the embedded pin or writing integration code**. For an upgrade or an extension, link the previous audit and check what changed. For a new addon, map the intended player tasks and flag anything that has no implementation yet.

1. **Establish the baseline.** Identify the addon revision, shipped package and proposed LTT revision. Compare both client manifests and packaged dependencies. Distinguish the embedded minor and hash from the active LibStub provider. Mark anything you could not verify.
2. **Trace each player task.** Start at the command, launcher or event. Follow factories, adapters, registered Ace groups, pooled controls and fallbacks to what the player sees. Include Settings, other windows, notifications, item cues, chat and reports. Check disabled, empty, error and cancellation paths. Use [#50](https://github.com/NullStatBonus/wow-libthatthat/issues/50) and the [contract](UX-CONTRACT.md) to identify applicable checks.
3. **Check public API coverage.** Compare the actual call path with the target LTT source and examples. Flag duplicate widgets, direct Ace presentation, private frame access and workarounds. Verify that a standalone widget also supports the required binding before counting a registered page as covered. Preserve host ownership of gameplay, protected actions, profiles and saved data.
4. **Resolve each finding.** Name the public API to reuse or compose and the code it replaces. Explain any host or Blizzard exception. For a reusable gap, search existing LTT issues first. Link or file one with a minimal reproduction, closest API, missing behavior, affected consumers and measurable acceptance checks. Record a safe fallback and which work can proceed independently.

Copy this table into the issue. Include a row for each affected task, even when the current implementation already meets the contract.

| Player task and entry point | Current code and evidence | Public API or gap issue | Remove, retain or defer and why | Era and Forever checks |
| --- | --- | --- | --- | --- |
| Example · Change where KeepThat shows marks | [Registered multiselect](https://github.com/NullStatBonus/wow-keepthat/blob/e7a8538598a9722c19a230798f5df83102c8af21/KeepThat/Options/Options.lua#L144-L153) | [#77](https://github.com/NullStatBonus/wow-libthatthat/issues/77) tracks registered layout | Keep the existing Ace binding until LTT supports it | One write per edit, none on redraw. Turning tint off preserves choices. |

The audit is complete when each task has a decision, evidence or an explicit unknown, and a way to verify the result. Use it to scope the browser review below. Carry the same findings into [release verification](INTEGRATION.md#release-checklist).

## Browser approval before addon implementation

Generate a fully functional addon-specific HTML mock with realistic synthetic data for every affected [widget](WIDGETS.md). Open it in the browser for owner review. Wire every control, simulate side effects locally and exercise normal, empty, invalid, unavailable and cancellation states. Check keyboard input, short heights and widths of 340, 580 and 940 pixels.

Wait for explicit owner approval before writing addon implementation code. Record the approved version and scope in the issue or PR. Reopen material changes for approval. Screenshots, static controls and library examples alone do not satisfy this requirement. Keep mock files and raw reports local.

## Contract v1 in each integration

Read [#50](https://github.com/NullStatBonus/wow-libthatthat/issues/50) and the [v1 contract](UX-CONTRACT.md) before reviewing a design. Apply it to the actual player task, including any custom page. The [nine reference tasks](COMBINED-REVIEW.md) show how a host can compose the existing runtime. Keep the sample controllers, synthetic data and test commands out of production packages.

| Clauses | Available building blocks | Evidence from the addon |
| --- | --- | --- |
| [UX-1, UX-2 · Decisions and amounts](MERCHANT-REVIEW.md) | `NewConfirmation`, `NewStatus`, `MoneyParts`, `MoneyCopper` | Show exact units and total. Exercise busy, stale, declined, duplicate, pending and partial results. Recheck authority before acting. Retain native protected and three-action prompts. |
| [UX-3 · Item protection](ITEM-PARITY.md) | `NewIconOverlay`, `NewItemCue`, `ItemTooltips.Register`, `ItemTooltips.AttachWithShift` | Show restrictions before prices in both load orders. Clear recycled visuals. Recheck eligibility independently of the tooltip. |
| [UX-4, UX-5 · Alerts](NOTICES.md) | `NewSoundPicker`, `NewNotificationPreview`, `NewToastQueue`, `NewToastStack` | Preserve existing muted combinations and positions. Test a burst, missing sound, a sample after a live warning and a decision during overlap. Hosts own event identity and placement. |
| [UX-6, UX-7 · Settings and return](SETTINGS-RETURN.md) | `NewSettingsWindow`, registered Ace pages, `NewMove`, `NewCompanionWindow`, `NewScrollArea` | Compare command and click effects. Reject callbacks after scope changes. Confirm one save, safe Cancel and return to the same selection, scroll and focus. |
| [UX-8 · Safe practice](COMBINED-REVIEW.md#preview-boundaries) | Reuse the live components with isolated callbacks and sample data. | Interrupt with live input. Verify zero real actions, saved changes or test credit. Replay only on request. No new walkthrough. |
| [UX-9 · Readability](VISUAL-ROLES.md) | [Shared controls](WIDGETS.md), [collections](COLLECTIONS.md) and [windows](STANDALONE.md) | Verify long translations, visible keyboard focus, reachable exits, muted audio, grayscale and zero backdrop opacity. |
| [UX-10 · Communications and compatibility](COMMUNICATIONS.md) | `FormatChatLine`, [`NewLogger`](LOGGING.md), `NewCopyWindow`, `NewAbout`, `LibraryVersions`, `VersionReport` | Separate player replies, local history, reviewed exports and test evidence. Replay unchanged integrations on harness upgrades. Test revised plans with their matching addon. |

In the PR, map each clause to a surface, mounted API, removed code or remaining exception, and a test result. Record **pass**, **fail**, **unverified** or **inapplicable** with a reason per client. Keep native and offline results separate. Link reusable gaps to LTT with the call site, reproduction, closest public API and missing behavior. Continue independent work while the gap is open.

## Navigation across all five addons

Home comes first. Keep feature pages in host order. End with one localized **Addon** heading containing **Advanced** when needed, **Profiles**, then **About**. All five adopters mount [NewProfilesPage](PROFILES.md) directly. The adapter reads raw keys and performs approved operations. LTT alone confirms switch, reset, copy and delete. Remove Ace-rendered Profiles from every route, including fallback, nested groups and launchers. If the page is unavailable, report that and keep other settings usable. Use the canonical page IDs in the [navigation contract](SETTINGS.md#navigation-contract). Verify the sidebar, compact picker, keyboard order and every existing direct link.

## Reviewed pins and rollback

The current release is [v1.0.20](https://github.com/NullStatBonus/wow-libthatthat/tree/v1.0.20) (LibStub minor 20). Its `LibThatThat-1.0.lua` SHA-256 is `78f624f619066b5c44cf03d5edb1db797460086fa458984f1e5dd91edb9c9a03`. Minor 19 is the compatibility floor for shared live state. See the [compatibility contract](../AGENTS.md#compatibility-contract).

The original [v1.0.7 rollback baseline](https://github.com/NullStatBonus/wow-libthatthat/tree/v1.0.7) is commit `06e198c875420d309f4d92053410b2b1fa3543a3`, SHA-256 `f4eda72841e5e593a4565fb21df0c31d2959b66349ae12f99ec369ce40833226`. Retain coverage with minor 7 still active and with minor 8 winning in both load orders.

The first 1.0.17 qualification used commit `58845a4b` at merge. The owner retained private minor 17 for the popup and [compact layout fixes](LAYOUT.md). The updated runtime SHA-256 is `4b1cc7055a6ee2d61b7eb65f81a9f5832933bc9caa8498b9b67a475856e4f7f5`. LibStub keeps the first equal minor loaded. Replace all installed development copies together and restart before testing. A minor check alone cannot identify these fixes. Use the full merge commit from the adoption issue. Compare the embedded copy with the active provider and check every required method. Keep Raised Steel for normal actions. Tracker side buttons start borderless.

The previous [v1.0.16](https://github.com/NullStatBonus/wow-libthatthat/tree/v1.0.16) runtime has SHA-256 `d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43`. Keep the complete prior host package for rollback.

The chat and logging APIs first appeared in the merged **1.0.12 candidate**, LibStub minor 12, [commit `c29cbf81587cf04475aa098e9bb1f8f3fbab5b09`](https://github.com/NullStatBonus/wow-libthatthat/tree/c29cbf81587cf04475aa098e9bb1f8f3fbab5b09). Runtime SHA-256 is `2834d4e826bfec49f652c3c6bb7cd9cff872112a1d0e35eea0377be5317f3467`. The UX v1 reference work leaves those bytes unchanged. See the [release record](../ROADMAP.md) for prior pins.

Keep each host’s approved baseline until it reviews a new pin. Verify the commit with `git rev-parse HEAD`, run `shasum -a 256 -c SHA256SUMS` and [compare the packaged files](TOOLING.md) against staging. Record the approved pin, extracted ZIP revision and active LibStub minor separately in [the adoption tracker](https://github.com/NullStatBonus/wow-libthatthat/issues/1). Check required methods and controller capabilities at use time even when minors match.

Review the [1.0.10 migration guide](SHARED.md) before building custom presentation. KeepThat #82 and #83 cover the initial migration. SellThat #73 can reuse recovery, forms, swatches, alerts and tooltip sections. Closest Vendor #104 can supply vendor tooltip data. Don’t Do That #117 can use fixed-channel sound and reusable alerts. CheckThat #817 can opt into settings recovery and measured forms. Use the pin and review scope approved for each host before switching.

## Required in each addon PR

1. Record the current entry points, option paths, profile scope, validators, actions, live callbacks and reset boundaries. Make an anonymized fixture with an explicit false, zero, missing optional key, unknown nested field and a different character override. Include default and customized profiles where supported. Record the effective values and the serialized data before touching presentation.
2. Pin the reviewed commit above or a separately approved successor. Run the embed builder in that checkout with the consumer's loaded Ace modules. Compare LibStub, keep one copy, install Lua, license and generated Versions.lua in both TOCs or the common XML. Package no fixtures or development files. List the commit, runtime SHA-256 and active versus embedded minors in the PR. Refresh About after all addons load.
3. Use one `NewSettingsWindow` with `native=true`. Route slash aliases, key bindings, minimap actions, [Blizzard launchers](LAUNCHERS.md) and deep links into the same instance. Preserve page, focus and search arguments. Reuse [registered options](REGISTRY.md) as data sources. Use [shared recovery](DECISION-RECOVERY.md) on failure. Keep the old renderer in the rollback package only.
4. Localize every visible string. Supply the real emblem, neutral title, active scope, grouped page names, concise help and only supported actions. Show a decision or summary first. Put ordinary controls in rows. Use cards only for choices that need an explanation. Match the same dark surface, cream text, gold rule, spacing, selection mark and plain-language status on other addon-owned windows. Keep Blizzard frames unchanged.
5. Retain the registered option factory, inherited handlers, profile callbacks, hidden and disabled gates, confirmation and validation. Never set defaults while drawing. Never write from a preview. Keep only one setter per edit. Refresh the open page after external changes using the existing registry notification. Keep data, sorting, timers and side effects in the host. Compose lists, graphs and previews with public LTT controls. Reuse frames on refresh.
6. Exercise the [release checks](#release-checks) independently. Prove that normal, unavailable, error and retry routes have no parallel UI. Record each game-owned boundary and its regression test.

## SellThat

Related work includes [merchant issue 73](https://github.com/NullStatBonus/wow-sellthat/issues/73). Preserve bounded merchant scrolling and tutorial behavior when replacing the embed.

- In SellThat/UI/Settings.lua adapt S.PAGES and retain feature order. Map label to title, preserve group, sub and integration IDs. Keep S.Resolve(page,focus) before dispatch, restore S.controls[focusKey] after draw and preserve the existing Open return convention. Retire `buildFrame` after exercising provider failure and Retry. Keep S.page, S.focus, S.errors and IsShown consistent even when a sidebar click bypasses the slash handler.
- Split the existing S.Redraw page dispatch from its frame sizing. Pass each renderer its body and available width. Call clearBody on that body, reuse its existing pools, return measured height and apply appearance. Avoid subtracting the old sidebar twice. Keep S.Redraw as the refresh entry point for settings changes. Guard the old S.frame and S.body references so closing the new window cannot redraw a stale body.
- Home retains strategy cards and the live item, budget and profit summary. Use NewChoiceCards in single mode if replacing native cards. Read the current preset from the existing comparison logic, including custom combinations. Send a deliberate selection to S.SelectPreset once. Preserve minPoints, minProfit, minMarginBp, budgetBp and the optional budgetCopper override. Use S.CanUndo and S.Undo for title Undo. A repaint cannot consume its snapshot.
- Advanced keeps S.SetText and S.SetValue validation, units, errors and deep links. Keep Ignored items, Appearance and all empty states. Integrations can use NewFeaturePage linking to integrations/auctionator, integrations/keepthat, integrations/checkthat, integrations/tsm and integrations/outside. Keep the availability, read permissions and unavailable-provider text in their existing renderers. Opening an integration must never enable it.
- Bind the shared page to the native store. Preserve ns.Core.ActiveProfile, ListProfiles, CharacterProfileOn, SwitchProfile and S.ProfileChanged on success only. Keep Save As semantics separate from New. Preserve duplicate-name checks. Avoid an AceDB mirror. Keep About version details and expandable library pins.
- Reuse NewPanel on UI/Report.lua surfaces while retaining UI/Widgets.lua pools, report selection, sort state, filters, live values and existing confirmations. Keep vendor tabs, status, details and actions fixed while scrolling rows. Test long lists beside a short Blizzard window and a side switch near either screen edge.
- Verify a changed preset updates summary immediately, Undo restores the previous overrides exactly once, invalid numeric text changes nothing, switching profile clears stale undo according to current behavior, and Save As survives reload. Exercise each child page with its optional dependency present and absent.

## KeepThat

Continue [issue 82](https://github.com/NullStatBonus/wow-keepthat/issues/82). Make the standalone window visible from Options.Open. Preserve the existing registration of Options.Tree as a function.

- In KeepThat/Options/Options.lua use app KeepThat. Order pages home, materials, integrations, appearance, advanced, profiles and about. Use Options.IsOpen, Close and Open consistently across all launch routes. Keep Options.MaterialsLauncher, OpenSearch, OpenMaterial, CollapseMaterials and page-specific deep links. Preserve profession journal changes that invalidate the tree. Never cache one startup copy of dynamic groups.
- On Home bind Endgame and Leveling to two independent LTT choices with the labels from Options.Home. Retain the profileToggle callbacks. Show independent checkbox marks. Both on, either alone and both off are legal. Preserve noCategories and noSurfaces hints. Keep the guide action connected to the existing practice data and completion state.
- Use the existing materials group inside the new pane. Keep profession hierarchy, generated item controls, search, clear, no matches, current skill, counts, swatch legend, exceptions and per-item markings. Preserve the selected profession, query, item and offset on compatible refreshes. If the old deep link depends on a global Ace tree, route that link through the old opener until its nested selection is supported. Do not flatten or duplicate the materials database.
- Keep current scope in the title. Preserve move cancellation, Default versus db.keys.char values and test settings restrictions in the shared adapter. Bypass old prompts. Preserve advanced diagnostics, debug settings, integration availability and About.
- Apply shared surfaces to the addon-owned preview, toast and merchant lists. Retain host-owned swatches, mark semantics, icon opacity, drag lock, placeholder, cancel and reset. Verify zero background removes edges without hiding the icon or text.
- Test the sequence Endgame only → both → Leveling only → neither → Endgame only. Check each stored value, hint and effect after every click, refresh and reload. Test search during profession updates, a per-item exception, cancelling and confirming scope switches, disabled integrations and guide replay. Verify the live profile is untouched during practice.

## Closest Vendor

Continue [issue 104](https://github.com/NullStatBonus/wow-closestvendor/issues/104).

- In ClosestVendor/Options.lua retain O.Register(cfg,defaults,onChange,class,pickColor,note), O.tree, O.APP and O.Refresh. Wrap O.Open(_,page) after registration succeeds. Keep the existing failure message and Blizzard category launchers. Use home followed by O.SUBPAGES in order for restock, navigation, appearance, advanced, profiles and about.
- Translate O.PATHS into actual group paths. ammo, reagents and supplies live under restock. sound, notifications and status-window map to appearance/sound, appearance/notices and appearance/hud. Keep child eligibility conditional on the character and available APIs. Do not expose hidden routes through static sidebar entries.
- Use the shared manager. Preserve existing character values during adoption. Keep threshold validation, allowed zeroes, class and reagent lists, restock decisions, notification style and sound dependencies, navigation availability and color-picker cancellation. Preserve onChange exactly once.
- Use shared panels for the tracker and alternatives. Show destination, reason and availability as text. Keep vendor selection, distances, waypoint updates, ranking and actual navigation in the addon. Preserve black fill, independent opacity and tracker scale. Move shows a placeholder, Done commits, Escape and Cancel restore, and Lock blocks all drag paths.
- Verify every nested link, no destination, multiple vendors, a disabled waypoint provider, muted sounds, preview with no live rows and a reload on another character. Opening settings cannot select a vendor, set a waypoint or play a notification.

## Don’t Do That

Continue [issue 117](https://github.com/NullStatBonus/wow-dontdothat/issues/117).

- In DontDoThat/Options/Options.lua use the registered DontDoThat root built by Options.Root and the order from Options.Pages. Retain Options.PanelTables, the existing parent and child app names, Options.Open and all launcher links. Cover home, watch, progress, appearance, advanced, profiles and about.
- Keep tier and watch controls tied to the current rules. Use single-choice cards only for mutually exclusive policies. Preserve item and trainer explanations, exclusions, class constraints, progress, overrides and warning previews. Do not let preview actions call purchase handlers or advance progress.
- Adapt Options.Profiles to the shared page. Preserve raw keys, test-mode locks and callbacks without re-creating wrapped groups. Keep character progress independent of profile data.
- Reuse the dark panel and action treatment on warnings and confirmation windows. Keep the item, cost, reason, consequence, explicit confirm and safe cancel visible at minimum size. Preserve current guards, event order, timeout, cancellation and exactly-once purchase behavior.
- Test normal and test mode, character progress across a profile switch, hidden controls, denied actions, expired confirmations, double clicks, Escape, trainer and merchant paths. Verify no purchase, warning acknowledgement or progress write on open, refresh or preview.

## CheckThat

- In CheckThat/Options/Options.lua use the registered CheckThat app, Options.Build, Options.PAGES and Options.Open. Preserve home, plans, appearance, advanced, profiles and about, plus existing Blizzard entry points. Keep the runner and developer CLI independent of the settings UI.
- Route Options.Profiles to the shared descriptor and refresh after each successful change. Keep plans, selected run, results, logs, recordings and evidence outside preference operations.
- Compose the category picker, checklist and report with shared [trackers](TRACKERS.md), fields and lists. Reuse the same title, section, status and action cues. Keep category expansion, selected step, check states, result text, report filtering, scroll, keyboard copy and export selection. Long logs must scroll without pushing actions away. No profile operation can start, stop, mark or erase a run.
- Verify settings with no plan, during an active checklist and after a completed run. Compare plan and run identifiers, logs and results before and after each profile operation, cancellation and reload. Confirm the CLI and addon tests still run without any other That addon installed.

## Release checks

- Compare the old and new UI on Classic Era and Forever at normal and low UI scale, narrow and wide widths, short screens and long translations. Record both settings and one other addon-owned window. Confirm emblem, scope, visible selection without color, text wrapping, scroll reachability, focus, hover, disabled state, keyboard navigation, Escape and close/reopen. Check Blizzard and unrelated Ace widgets for style leaks.
- Open each launcher and deep link, navigate all pages, resize, notify, close and reload without editing. Compare effective values and persistent keys against the baseline. Account for normal AceDB serialization separately. Verify only the intended keys and one callback per accepted edit. Invalid input, rejected confirmations and disabled choices change nothing.
- Run with the addon alone, two windows open, both load orders, equal minor, an older embed and a newer active provider. Exercise missing helpers, a failing custom renderer, closed-window notifications and repeated pool reuse. Confirm the prior UI still opens and old preferences survive.
- Compare warm refresh time, allocation and package size. Keep raw profiles, measurement dumps and captures local. Report simulation and native results separately. Document remaining gaps by page.
- For rollback restore the original opener, renderer and previous package pin together. Test rollback alone and with the newer provider winning in both load orders. Never downgrade the shared LibStub table. Confirm previous settings, active scope and unknown fields survive. Never delete SavedVariables as part of recovery.
