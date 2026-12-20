# Addon author handbook

[First addon](../skills/ltt-addon-quickstart/references/first-addon.md) · [Existing addon](INTEGRATION.md) · [Agent guide](AGENT-GUIDE.md) · [Offline examples](EXAMPLES.md)

Start with what the player needs to do. The examples target [1.0.16](../CHANGELOG.md). Older version numbers in reference titles indicate when a feature appeared. Check the active provider before using it.

## Choose a widget

| Player task | Use | Your addon supplies |
| --- | --- | --- |
| Notice a shortage and inspect an item | [`NewTracker`](../skills/ltt-addon-quickstart/references/player-tasks.md#supplies) | Thresholds, counts and the click action |
| Find a row in a long list | [`NewList`](GALLERY-LISTS.md) | Stable IDs, row data and selection |
| Compare numbers or trends | [Charts and sparklines](STANDALONE.md#charts-and-sparklines) and [sortable tables](GALLERY-LISTS.md#sort-a-fixed-height-table) | Units, time boundaries and sort keys |
| Browse the same collection as tree, ledger or gallery | [`NewCollectionBrowser`](COLLECTIONS.md) | Groups, item identity and detail data |
| Inspect items in bags or tooltips | [Item cues](WIDGETS.md#item-cues-and-actions), [tint and Shift refresh](ITEM-PARITY.md) | Item lookup and provider anchors |
| Choose an action or filter a menu | [Buttons and focus](BUTTONS.md), [action menus and search](GALLERY-ACTIONS.md) | Availability, reason and callbacks |
| Enter an amount, percentage or price | [Controls](STANDALONE.md), [settings rows and money](WIDGETS.md#settings-rows-and-money) | Limits, validation, integer copper and a single setter |
| Change preferences | [`NewSettingsWindow`](SETTINGS.md), [fields and appearance](WIDGETS.md), [forms, color and sound](SHARED.md) | Localization, settings tree, preferences and playback |
| Manage profiles | [`NewProfilesPage`](PROFILES.md) | A read-only snapshot and one approved operation |
| Dock a panel, move it or restore it | [Companion windows](INTEGRATION.md#companion-windows), [movement](REFERENCE.md#move), [placement](GALLERY.md) | The Blizzard frame, saved position and lock rules |
| Follow a scan, including an unknown total | [`NewProgress` walkthrough](INTEGRATION.md#show-your-first-widget) | Counts, lifecycle and cancellation |
| Confirm a decision or see a notification | [Decisions and feedback](WIDGETS.md#decisions-and-feedback), [shared notification space](NOTICES.md) | Consequences, eligibility, timing and sound |
| Copy a fixed report or select live text | [Snapshot](../skills/ltt-addon-quickstart/references/player-tasks.md#snapshot), [history and paste](GALLERY-TEXT.md) | Safe fields, redaction and validation |
| Read chat or debug a problem | [Local chat](COMMUNICATIONS.md#local-chat-api), [logging](LOGGING.md) | Levels, privacy, storage and retention |
| Learn a workflow | [Tutorials](INTEGRATION.md#tutorials) | Approved steps and real control anchors |

## Assemble a screen

![Illustrative loot browser showing a selected sword in a scrolling list and the matching detail view](images/loot.png)

*Browser study of a loot list.* Keep one item ID for the row and detail panel. When the player returns, restore selection by ID, then [reveal the row](GALLERY-LISTS.md#reveal-a-key-in-a-mixed-height-list). Your addon owns the artwork, item rules and saved selection. Use [a window and independent controls](STANDALONE.md) for a custom layout.

## Before release

1. [Audit the integration](ADOPTION.md#start-with-an-audit). Trace the player's route, decide which code goes away and identify which data must survive.
2. [Review a working browser example](EXAMPLES.md) with fictional data and get approval for visual changes. The [UX contract](UX-CONTRACT.md) describes the behavior shared by this addon family.
3. [Check the package and diagnose failures](TOOLING.md). Test once with only this addon enabled. Then check mixed versions and both native clients.
4. For a version change, review the [embed contract](REFERENCE.md#embed-contract), [changelog](../CHANGELOG.md) and [release roadmap](../ROADMAP.md).

Working on LTT itself? See [contributor setup](../CONTRIBUTING.md), [library verification](VERIFICATION.md) and [earlier design studies](EXAMPLES.md#design-archive).
