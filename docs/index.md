# LibThatThat Documentation Hub

Welcome to **LibThatThat-1.0** (`minor 22`), an embeddable UX framework for World of Warcraft addons on Classic Era (11509) and WoW Forever (16001).

---

## Start Here

- **[Developer Quickstart & Agent Skill](guide/getting-started.md)** — Install the `ltt-addon-quickstart` agent skill, generate a new addon in 60 seconds, or embed LTT into an existing Native, Ace3, or Foundry addon.
- **[Joining Shared Notices](JOIN-NOTICES.md)** — Register on the shared notice bus, migrate old notice positions, and keep an older-LTT fallback.
- **[Messages Between Addons](MESSAGES.md)** — Send events, share values, and ask questions between addons on the shared message bus.
- **[Shared Guide](GUIDE.md)** — Show players the way with an arrow, dotted map lines, map notes, and a shared settings tab.
- **[Notices and Theme tabs](APPEARANCE-TABS.md)** — Add the standard Theme and Notices tabs to your Appearance page and migrate old toast looks.
- **[Settings standard](SETTINGS-STANDARD.md)** — Rules for window size, sidebar headings, Appearance tabs, look rows, and button names across all addons.
- **[Commands, reports and questions standard](COMMANDS-STANDARD.md)** — Rules for common chat commands, help lists, replies, debug reports, and questions.
- **[Windows standard](WINDOWS-STANDARD.md)** — Rules for title bar controls, shared glyphs, window types, and shared notices.
- **[Architecture & Ownership](guide/architecture.md)** — How LibStub versioning, `ns.LTTProvider`, host ownership, and zero-lock-in fallbacks work.
- **[Customization Guide](guide/customization.md)** — Button styles, primary/secondary emphasis, 4-channel independent opacity, disclosure icons, scale, responsive layouts, localization, and custom form widgets.
- **[Capabilities Showcase](https://nullstatbonus.github.io/ltt/)** — Rendered previews of settings, charts, companion docking, collections, trackers, and alerts.
- **[Task-to-API Quick Map](../skills/ltt-addon-quickstart/references/player-tasks.md)** — Match five common player goals directly to copyable Lua.
- **[Copyable Lua Recipes](../skills/ltt-addon-quickstart/references/recipes.md)** — Five self-contained functions for native settings, purchase confirmations, custom form widgets, trackers, and themed panels.
- **[Styling & Composition Limits](../skills/ltt-addon-quickstart/references/styling.md)** — Element-by-element styling support, current limits, and host-painted frame composition.
- **[Error Reasons & Handling](../skills/ltt-addon-quickstart/references/errors.md)** — Reference for `nil, reason` returns and safe fallback handling.

---

## Addon Archetype Recipes

End-to-end patterns extracted from five real-world addons:

| Recipe | Proven In | Key Capabilities |
| --- | --- | --- |
| [Merchant Companion & Analytics Reports](recipes/merchant-and-reports.md) | *SellThat* | Docked companion panels, charts/sparklines, sortable tables, drawers, money inputs, tutorials |
| [Collection Browser, Overlays & Tooltips](recipes/collections-and-items.md) | *KeepThat* | Tree/Ledger/Gallery browser, cross-group marks, bag icon overlays, Shift tooltip sections, toasts |
| [Compact HUD Tracker & Smart Alerts](recipes/hud-trackers-and-alerts.md) | *Closest Vendor* | Auto-fitting HUD tracker, explicit Move/Done/Cancel, 0% backdrop opacity, sound & preview pickers |
| [Safety Guards & High-Stakes Confirmations](recipes/guards-and-confirmations.md) | *Don't Do That* | Single-slot confirmations, exact copper totals, stale-state invalidation, severity banners |
| [Interactive Checklists, Diagnostics & Logs](recipes/checklists-and-logs.md) | *CheckThat* | Expand/Jump/More row actions, structured local logger, native copy windows, About version reports |

---

## API Reference

All **68 public exports** in [LibThatThat-1.0.lua](../LibThatThat-1.0.lua), grouped by UX domain with inline `since minor N` floors:

| Reference | Covers |
| --- | --- |
| [Windows & Navigation](../skills/ltt-addon-quickstart/references/api/windows-and-navigation.md) | `NewWindow`, `NewCompanionWindow`, `NewSettingsWindow`, `NewSettingsLauncher`, `NewDrawer`, `NewPanel`, `NewCloseButton`, `NewGlyph`, `NewGlyphButton`, `NewTitleControls`, `NewActions`, `NewFeaturePage`, `IntegrationPages`, `NewSettings` |
| [Settings, Forms & Profiles](../skills/ltt-addon-quickstart/references/api/settings-and-forms.md) | `NewFormPage`, `NewForm`, `NewFieldRow`, `NewControl`, `NewChoiceCards`, `NewChoices`, `NewSettingsRegistry`, `NewProfilesPage`, `ProfileOptions`, `MoneyParts`, `MoneyCopper` |
| [Lists, Tables & Collections](../skills/ltt-addon-quickstart/references/api/lists-and-collections.md) | `NewTracker`, `NewList`, `NewDataTable`, `NewCollectionBrowser`, `NewCollectionPage`, `NewScrollArea`, `NewScrollbar` |
| [Charts, Cards & Status](../skills/ltt-addon-quickstart/references/api/charts-and-status.md) | `NewChart`, `ChartLayout`, `SampleSeries`, `NewSummaryCard`, `NewProgress`, `NewLoading`, `NewStatus` |
| [Decisions, Alerts & Tutorials](../skills/ltt-addon-quickstart/references/api/decisions-and-alerts.md) | `NewConfirmation`, `NewToastQueue`, `NewToastStack`, `NewSoundPicker`, `NewNotificationPreview`, `NewActionMenu`, `NewTutorial` |
| [Items, Surface, Color & Movement](../skills/ltt-addon-quickstart/references/api/items-surface-and-move.md) | `NewIconOverlay`, `NewItemCue`, `ItemTooltips`, `NewTooltipSections`, `ApplySurface`, `NewMove`, `CapturePosition`, `FitPosition`, `NewAppearanceEditor`, `NewLookSettings`, `PickColor`, `NewThemes`, `SetStyle`, `SetButtonStyle` |
| [Diagnostics, Copy & Logging](../skills/ltt-addon-quickstart/references/api/diagnostics-and-comms.md) | `NewCopyWindow`, `NewMultiline`, `NewLogger`, `FormatChatLine`, `NewAbout`, `LibraryVersions`, `VersionReport` |

---

## Tooling, Suite Policy & Maintainers

- **[Starter, Embed & Inventory Tooling](TOOLING.md)** — `tools/starter.py`, `tools/embed.py`, and `tools/inventory.py`
- **[Shared UX Contract v1](UX-CONTRACT.md)** & **[Addon Adoption Guide](ADOPTION.md)** — Suite-wide UX clauses and migration checklists
- **[Visual Roles & Keyboard Review](VISUAL-ROLES.md)** & **[Layout Checks](LAYOUT.md)** — Accessibility, contrast, and responsive layout verification
- **[Contributing & Verification](../CONTRIBUTING.md)** — Test gates, CI workflows, and release candidate commands
- **[Support & Compatibility](../SUPPORT.md)** & **[Security Policy](../SECURITY.md)** — Where to ask, version rules, and private vulnerability reporting
