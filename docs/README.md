# Addon author handbook

[Start from scratch](../skills/ltt-addon-quickstart/references/first-addon.md) · [Add to an existing addon](INTEGRATION.md) · [Work with an agent](AGENT-GUIDE.md) · [Offline browser examples](EXAMPLES.md)

Use this handbook to pick the right LibThatThat (LTT) API for your player task and follow the path from prototype to verified ZIP. All guides target [v1.0.22](../CHANGELOG.md) (LibStub minor **22**) on Classic Era and WoW Forever.

## Pick your path

1. **First time with LTT.** [Build TrailKit](../skills/ltt-addon-quickstart/references/first-addon.md) to see a complete addon with settings, profiles, localization, dual-client tests and a verified ZIP.
2. **Adding LTT to an existing addon.** [Walk through one standalone widget](INTEGRATION.md) with no Ace3 dependency, then expand page by page.
3. **Working with an agent.** [Install and verify the quickstart skill](AGENT-GUIDE.md) so the agent recommends public APIs, produces an HTML preview for approval and checks the packaged ZIP.

## Choose an API by player task

Start with what the player needs to do. LTT draws the interface and returns user choices. Your addon owns the data, rules, localization, saved variables and protected actions.

### Lists, trackers and data

| Player task | Start with | Your addon supplies |
| --- | --- | --- |
| Watch a short list of low supplies and click an item | [`NewTracker`](../skills/ltt-addon-quickstart/references/player-tasks.md#supplies) | Thresholds, filtered counts and the click handler |
| Scroll a long list with mixed row heights | [`NewList`](GALLERY-LISTS.md) | Stable string IDs, row measurement and selection |
| Compare totals or trends over time | [`NewChart`](STANDALONE.md#charts-and-sparklines) and [`NewDataTable`](GALLERY-LISTS.md#sort-a-fixed-height-table) | Units, date boundaries, sort order and detail lookup |
| Browse grouped items as a tree, ledger or gallery | [`NewCollectionBrowser`](COLLECTIONS.md) | Groups, item IDs, filters and detail data |
| Inspect bag items and Shift tooltips | [Item cues](WIDGETS.md#item-cues-and-actions) and [tooltip parity](ITEM-PARITY.md) | Item lookup, protection rules and provider anchors |

### Inputs, settings and profiles

| Player task | Start with | Your addon supplies |
| --- | --- | --- |
| Click an action or filter a menu | [Buttons and focus](BUTTONS.md) and [action menus](GALLERY-ACTIONS.md) | Availability, disabled reasons and callbacks |
| Enter a number, percentage or gold/silver/copper price | [Standalone controls](STANDALONE.md) and [settings rows](WIDGETS.md#settings-rows-and-money) | Limits, validation, integer copper and one setter |
| Configure addon preferences | [`NewSettingsWindow`](SETTINGS.md), [fields and appearance](WIDGETS.md) and [forms, color and sound](SHARED.md) | Localization, one AceConfig tree and saved preferences |
| Switch, create, copy, reset or delete profiles | [`NewProfilesPage`](PROFILES.md) | A read-only snapshot and one approved operation handler |

### Windows, feedback and diagnostics

| Player task | Start with | Your addon supplies |
| --- | --- | --- |
| Dock a panel beside a Blizzard frame, move or restore it | [Companion windows](INTEGRATION.md#companion-windows), [movement](REFERENCE.md#move) and [position recovery](GALLERY.md#window-recovery) | The Blizzard host frame, saved coordinates and lock rules |
| Follow a multi-step scan with or without a known total | [`NewProgress` walkthrough](INTEGRATION.md#show-your-first-widget) | Scan scheduling, counts, cancellation and labels |
| Confirm a risky action or show an alert | [Decisions and status](WIDGETS.md#decisions-and-feedback) and [shared notifications](NOTICES.md) | Consequences, eligibility checks, timing and sound |
| Send events, share values, or ask another addon | [Messages between addons](MESSAGES.md) | Topic names, plain-data values, and safe defaults |
| Show players the way with an arrow and map notes | [Shared guide](GUIDE.md) | Route points, text, map notes, and when to start |
| Copy a frozen support report or read live history | [Copy snapshot](../skills/ltt-addon-quickstart/references/player-tasks.md#snapshot) and [inline history](GALLERY-TEXT.md) | Redaction allowlist, retention and validation |
| Format chat lines or record debug logs | [Local chat](COMMUNICATIONS.md#local-chat-api) and [logging](LOGGING.md) | Log levels, privacy rules and storage |
| Walk a player through a screen | [Tutorials](INTEGRATION.md#tutorials) | Approved steps and visible control anchors |

## Combine widgets into one screen

![Illustrative browser mockup of a loot browser with a selected sword in a scrolling list and its matching detail panel](images/loot.png)

*Illustrative browser mockup.* Share one stable string ID across connected views, such as a list row and its detail panel, or a chart bar and a data table row. When the player returns to the screen, restore the selection by ID and [reveal the row](GALLERY-LISTS.md#reveal-a-key-in-a-mixed-height-list). Use [a standalone window and controls](STANDALONE.md) when you need a custom layout outside Settings.

## Before you ship

1. **Audit what exists.** [Trace each player route](ADOPTION.md#start-with-an-audit) to see what code you can remove and what saved data must survive.
2. **Approve a working browser mockup.** [Build a local HTML preview](EXAMPLES.md) with fictional data and get owner approval before writing visual Lua. Check your design against the [shared UX contract](UX-CONTRACT.md).
3. **Verify the package and test both clients.** [Run the inventory check and troubleshoot issues](TOOLING.md). Test with only your addon enabled first, then check mixed LTT versions on Classic Era and WoW Forever.
4. **Check version contracts.** Before upgrading or rolling back, review the [embed contract](REFERENCE.md#embed-contract), [changelog](../CHANGELOG.md) and [roadmap](../ROADMAP.md).

## Deep reference

Older version numbers in reference titles show when a feature first appeared. Always check the active LibStub provider and required methods before calling an API.

- **Core contracts.** [Embedding, surfaces and movement](REFERENCE.md) · [Shared settings shell](SETTINGS.md) · [Profiles](PROFILES.md) · [Shared UX contract](UX-CONTRACT.md) · [Settings standard](SETTINGS-STANDARD.md) · [Commands standard](COMMANDS-STANDARD.md) · [Windows standard](WINDOWS-STANDARD.md)
- **Widget details.** [Standalone controls and charts](STANDALONE.md) · [Settings rows, trackers and cues](WIDGETS.md) · [Minor 15 interactions](GALLERY.md) · [Collections](COLLECTIONS.md) · [Buttons and focus](BUTTONS.md)
- **Contributing to LTT.** [Contributor setup](../CONTRIBUTING.md) · [Library verification](VERIFICATION.md) · [Earlier design archive](EXAMPLES.md#design-archive)
