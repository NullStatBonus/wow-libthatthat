# Shared UI readiness across the five addons

**Current requirement** · [Shared Profiles](PROFILES.md) replaces the historical AceDBOptions presentation and character-only recommendation below for all five integrations.

The eight groups identified in this audit are implemented in the [1.0.6 widget library](WIDGETS.md). The findings below describe the pre-implementation baseline. Addon-specific HTML approval and native testing remain open.

## Scope and evidence

Claude Opus 5.5 supplied a generic independent checklist for Classic addon UI. It received no repository contents. This assessment compares that checklist locally against the public library functions, internal layouts, current addon UI modules, option definitions, adapters and interaction tests. Paths below are relative to the named addon folder. These are source findings, not results from live gameplay.

## First shared components to complete

| Priority | Gap and evidence | Smallest useful change | Acceptance |
| --- | --- | --- | --- |
| 1 | **Settings rows.** SellThat UI/Settings.lua addRow, S.ResetField and S.errors implement help, field reset and invalid text. Closest Vendor Options.lua control, range and context and KeepThat Options/Options.lua colorPicker repeat presentation. Don’t Do That and CheckThat also bind ordinary Ace controls. | Extend the private row layout and expose the same label, help, error, unit, disabled reason and optional reset slot for native pages. Keep stock Ace controls and the original setter. | One edit, one callback. Invalid text stays editable. Zero, false and unknown fields survive reset of a different option. Long labels stack at narrow widths. A profile change cannot commit a stale draft. |
| 2 | **Appearance and position.** KeepThat UI/Toast.lua BeginMove, Don’t Do That UI/Toast.lua FinishMove, Closest Vendor Move.lua and Options.lua surface, CheckThat UI/Tracker.lua ApplyAppearance and SellThat UI/Preview.lua all repeat parts of the flow. | Compose ApplySurface and NewMove with a shared preview, color and independent opacity controls, scale, lock, Move, Done, Cancel and Reset position. Use the host's existing sample, getters and callbacks. | Cancel, Escape, hide and scope change restore the original placement. Done commits once. A locked frame cannot start moving. Reset position leaves appearance alone. Zero background removes all edges. Test multiple scales and two active addons. |
| 3 | **Integration overview and submenus.** SellThat UI/Settings.lua renderIntegrationsOverview and its provider pages are the reference. KeepThat Options/Options.lua StatusText and Integrations have the same provider decisions. | Build an ordered page descriptor helper around NewFeaturePage and NewSettingsWindow. One input per provider supplies stable ID, localized name, purpose, status, disabled reason and a path or custom renderer. Generate overview links and indented children together. | The overview and compact picker use the same order. Missing providers remain explainable. Opening a link cannot enable an integration. Direct links resolve to the same page. Omit the group for hosts with none. Put it before Addon. |

## Next shared surfaces

| Candidate | Source evidence | Share | Keep local |
| --- | --- | --- | --- |
| Compact tracker and ordinary list | Closest Vendor Tracker.lua, CheckThat UI/Tracker.lua rowFrame and RowMenu, SellThat UI/Widgets.lua List and UI/Report.lua | Extract reusable row recycling, stable keyed selection, secondary text, trailing actions, empty state and offset clamping from the browser once a second layout fits. Distinguish an always-visible tracker from an inspector. | Vendor ranking and navigation, run state and secure actions, auction calculations, charts and report-specific columns. |
| Standalone window header and footer | SellThat UI/Window.lua and UI/LogWindow.lua, CheckThat UI/Picker.lua, Don’t Do That UI/InfoBubble.lua, the new collection inspector | Reuse one native shell for a movable title, standard close, bounded sizing, scroll body, fixed actions, Escape, focus restoration and independent surface roles. NewPanel currently supplies only a frame and paint targets. | Persistence, positioning policy, pinned targets, protected children and availability. |
| Confirmation and status messages | Don’t Do That UI/ConfirmPopup.lua, KeepThat Core/Adapter.lua ConfirmClearLog, CheckThat Core/Adapter.lua Confirm, SellThat UI/Merchant.lua | Provide a consistent summary, reason, amount and action area for addon-owned prompts. Retain existing Ace and stock dialog behavior. Provide an inline text status with severity, optional action and a visible non-color cue. | All purchase interception, confirmation eligibility, expiration, recipient, price, state validation and execution. Never replay an action on refresh. |
| Notification and sample controls | KeepThat UI/Toast.lua, Closest Vendor Toast.lua, Don’t Do That UI/Toast.lua and UI/AlertBanner.lua, CheckThat UI/Sound.lua | Extend NewToastStack only where needed for long text, optional icon, severity and preview. Reuse a sound choice plus explicit sample action. | Queueing, deduplication, sound packs, channels, throttling, timers, narration, alert criteria and dismissal policy. |
| Item cues, legends and contextual actions | KeepThat UI/Overlay.lua and UI/Tooltip.lua, SellThat UI/Overlay.lua and UI/Rows.lua, Don’t Do That UI/Badge.lua and UI/TooltipAugment.lua, Closest Vendor Adapter.lua menu, CheckThat UI/Tracker.lua RowMenu | Share icon sizing, badges, swatch with text, label/value lines, disabled reasons and optional menu action descriptions. | Blizzard frame ownership, menu and tooltip hooks, item classification, choice availability, API differences and stale-target checks. |

## What to use today

| Need | Existing implementation | Boundary |
| --- | --- | --- |
| Ordinary settings | NewSettingsWindow with registered AceConfig groups | Dialog owns validation, inherited callbacks and confirmations. The private row layout handles a subset of controls. Native row parity is still open. |
| Consequential choice | NewChoiceCards or page.cards | Single selection for strategy. Independent toggles for KeepThat. Use stock controls for simple preferences. |
| Profiles | Existing AceDBOptions group or ProfileOptions | Preserve existing handlers, test-mode restrictions and storage. No new profile model for Closest Vendor or conversion of SellThat data. |
| Collections | NewCollectionPage or NewCollectionBrowser in the minor 6 candidate | Tree, Ledger and Gallery share filters, marks and detail providers. Do not force simple dropdowns or reports into this browser. |
| Selected item details | The browser's embedded or detached inspector | Shared within a browser. A standalone generic inspector without a collection is still a separate extraction candidate. |
| Custom screens | NewSettingsWindow render callback, NewFeaturePage, NewPanel and NewActions | Use existing controls and registered paths where possible. The host supplies content, actions, availability and localized text. |
| Docking and bounded lists | NewCompanionWindow | For addon panels attached to Blizzard windows. Keep fixed totals and actions outside the scrolling body. |
| Copy, About and diagnostics | NewCopyWindow, NewAbout, LibraryVersions and VersionReport | Hosts generate and redact payloads. Report embedded and active revisions accurately. Preserve fallback access. |
| Walkthroughs | Existing NewTutorial | Preserve existing guides. New content, flows and entry points remain separate addon issues. |

## Per-addon pilot order

| Addon | Start with | Highest-risk regression |
| --- | --- | --- |
| KeepThat | Verify #63 against Tree, Ledger and Gallery, then standardize integrations and appearance. | One item across two professions must share marking while retaining separate paths. Test stock uncertainty, journal refresh and older-provider fallback. |
| SellThat | Use existing overview and native advanced rows as reference cases for the reusable patterns. | Preserve Undo, currency input, preset overrides, integration permissions and sale identity. Neither navigation nor preview can trade. |
| Closest Vendor | Pilot appearance and move controls with tracker and toast, then alternative-vendor rows. | Character-only settings, locked placement and waypoint cancellation. |
| Don’t Do That | Pilot ordinary rows, test-mode disabled states and notification preview before touching prompts. | Never bypass the purchase guard or allow a repeated click to execute twice. |
| CheckThat | Pilot appearance, profile operations and non-secure picker rows. | Keep plans, evidence and logs outside profile resets. Keep secure button handling in UI/Card.lua and its host. |

## Release gate

Run a real client pass on Era and Forever for each pilot. Include short and long translations, 340/580/940 widths, small and normal UI scale, mouse, keyboard, focus return, Escape with two windows, color-independent state, zero-opacity backgrounds, missing dependencies, two embed orders, compact resize, refresh, close, reopen and rollback. Distinguish native measurements from simulator results. Repeated refresh must leave stable frame and callback counts. Test login and combat transitions with the existing host safeguards. A missing helper must leave the previous opener usable.

Defer minimap launchers, keybinding editors, generic dashboards, universal option search, cooldown widgets and shared slash routing until at least two actual consumers demonstrate the same need. SellThat already has a minimap implementation. A cross-addon dispatcher, shared preferences, protected-action queue and automatic reskinning would compromise independent ownership.
