# Changelog

## LibThatThat-1.0 minor 18 (1.0.18)

- Add optional `rgb` (`{r, g, b}`, each `0` to `1`) backdrop tinting to `NewDrawer`, `NewCompanionWindow`, native `NewCopyWindow`, `NewMultiline`, `NewConfirmation(parent, options)`, and `NewActionMenu(parent, options)` (requires minor 18, `LTTProvider(18, ...)`). Omitting `rgb` keeps the existing default look.
- Add optional `popupRgb` to `NewWindow`, `NewSettingsWindow`, `NewControl`, and `NewFieldRow` (and form items) to color menus and confirmations created inside that owner, including library-owned ones. The nearest owner that sets `popupRgb` wins, an explicit `rgb` on the popup wins over `popupRgb`, and setting only `rgb` on a window leaves its popups unchanged. `popupRgb` is read when the menu or confirmation is created.
- Return `nil, "rgb"` or `nil, "popupRgb"` without creating a frame when `rgb` or `popupRgb` is invalid. `NewWindow`, `NewSettingsWindow`, and `NewCollectionBrowser` now return `nil, "rgb"` instead of throwing `"panel"`, and `NewCollectionBrowser` returns `nil, "background"` for an invalid `background` instead of throwing.
- Return `nil, "rgb"` if `rgb` is passed to `NewCopyWindow` without `native = true`, because the Ace window has no color option.
- Return `nil, reason` (`"picker"` or `"busy"`) from `PickColor` on failure instead of `false, reason`. Across the library, `nil, reason` now always means a failed call, while `false, reason` means a valid call with nothing to do (logger `"disabled"`, field `Commit` `"clean"`).
- Make `reason` optional in `NewConfirmation` requests when `summary` is given; `label` is still required (#78). With no `reason`, the status line is hidden while Confirm is available. When `canConfirm` returns `false, why`, the status shows `label · why` and Confirm is disabled.
- Center `NewFormPage` confirmations for registered actions (`bind`, `confirm`, `target`) on the settings window instead of inside the scrolling form, so short pages do not cut off the title and description (#78). Show no failure text while the selection is valid; show `strings.unavailable · strings.stale` if the selection or scope changes, or `strings.unavailable · item.reason` (falling back to `strings.disabled`, then `"This action is no longer available."`) if the action is hidden or disabled.

## LibThatThat-1.0 minor 17 (1.0.17)

- Keep keyboard-focused navigation tooltips visible when a row refreshes.
- Use a [shared Close button](docs/CLOSE.md) with an optional Blizzard style. Settings actions use a gear.
- Fit CLI help to narrow windows and offer alternating row colors, compact dropdowns and separate sound controls.
- Add [tabbed settings and direct provider pages](docs/SETTINGS.md#related-views-on-one-page). Opt into [framed previews, collection tabs, inline actions and row separators](docs/LAYOUT.md#optional-presentation-controls).
- Measure unbroken imports and exports across wrapped lines. Keep compact window actions clear of the content and reject covered or stale card clicks.

- [Choose page order, section headings, action flow and maximum form width](docs/SETTINGS.md#form-presentation) per window. Opt into personal profile labels without altering saved keys.
- [Show segmented progress](docs/GALLERY.md#compact-progress), quiet commands, outcome accents and underlined tabs. Trackers can use plain disclosure marks and host-controlled dragging.
- [Fit commands and dropdowns](docs/LAYOUT.md) in forms, registered Settings, windows, previews and diagnostics. Sound labels its volume channel, disables it for Silent and keeps playback errors clear of the next row.

- [Icon-only commands](docs/BUTTONS.md#icon-only-commands) start without a background or border. Set `outline=true` to restore the styled face.
- [Use compact settings, navigation, About and report actions](docs/LAYOUT.md). Show the page title once in narrow Settings. Verify layout coverage on both clients for each supported install path.
- Fill the available height in native copy popups. [Multiline controls](docs/GALLERY-TEXT.md#fill-a-popup) accept the remaining space after surrounding rows. Preserve drafts, hints and actions on resize.
- [Generate a working addon](docs/TOOLING.md) with native startup, AceAddon or Foundry. Managed starters use AceDB. Standalone trackers need no database.
- Use one LTT settings window for registered options, multiselects, inline groups and confirmations. Keep profile changes and saved data in the addon.
- Control text, icon, background and edge opacity independently. Keep focus and selection visible when controls fade.
- [Build a compact tracker](docs/TRACKERS.md) with independent expand, jump and menu actions. Side buttons start borderless. Set `outline = true` to show their edges.
- Keep the selected item and editable drafts through report resizing, drawer navigation and recovery. Reject stale clicks, competing decisions and expired permissions.
- Review the evidence and [audit each addon](docs/ADOPTION.md) before updating its pin. Pin this release by its v1.0.17 tag or full commit.

## LibThatThat-1.0 minor 16 (1.0.16)

- Add [NewProfilesPage](docs/PROFILES.md) with six fixed rows, narrow layout and one named confirmation for Switch, Reset, Copy or Delete. Only hosts write data.
- Recheck context and deletion eligibility before approval. Clear pending actions and keyboard focus on leave.
- Demonstrate direct AceDB dispatch in the starter. Reserve Profiles routes for the shared renderer. Old host descriptors show an unavailable notice until migrated. Keep other registered options intact. Extend rollback and both load orders through minor 15.
- Isolate release CI from addon repositories. Keep real consumer checks in a separate manual workflow.

## LibThatThat-1.0 minor 15 (1.0.15)

- Keep idle trackers from capturing keyboard input. Only an explicit row focus installs a key handler. Leaving focus removes it.
- Update individual visible rows, sort table columns and preserve the reading position in a list with variable row heights.
- Keep grouped filter menus open, accept eligible item drops and defer expensive searches until typing pauses.
- Fit windows to a changed display and link to settings with search, highlight and a return path.
- Show selectable history, bounded paste previews and compact progress in existing windows. The addon owns validation, data, cursor actions and commits.
- Try [all eleven examples](docs/GALLERY.md) with `/lttcheck15`. Existing defaults and required runtime dependencies are unchanged.

## LibThatThat-1.0 minor 14 (1.0.14)

- Distinguish keyboard focus, selection and hover. Keep disabled labels opaque on shared commands and restore borrowed Ace styles on release.
- Add deliberate keyboard navigation and one optional `primary=true` action to [window footers](docs/BUTTONS.md#action-states). Keep Raised Steel as the default. Reserve more space for long translated words.
- Pair localized status text with separate blue, orange, rose and green stripes. Preserve all earlier signatures and host ownership of actions.

## LibThatThat-1.0 minor 13 (1.0.13)

- Make [Raised Steel](docs/BUTTONS.md) the default for action buttons. Add Gold Outline and Burnished Gold as host choices.
- Give diagnostics, exports and quick copy a shared window with independent snapshots and pooled Ace editors (#69).
- Keep Settings, Log and copy previews together with their controls on overlap, drag and refocus. Stop covered controls receiving clicks, wheel input or Escape (#71).
- Wrap narrow window actions, use shared compact Settings navigation and restore Ace command appearance when releasing a page.

## LibThatThat-1.0 minor 12 (1.0.12 candidate)

- Add [NewLogger](docs/LOGGING.md) for local timestamped history, TRACE through FATAL, debug gates, bounded storage and shared log commands. Try `/lttchat log` for six synthetic examples.
- Keep every chat title bracketed, with an optional per-addon RGB color or inherited color.
- Add [FormatChatLine](docs/COMMUNICATIONS.md#local-chat-api) for localized titles, literal text and explicit trusted links. Invalid content returns a reason and no line.
- Try four local examples with `/lttchat` in the disposable review addon. Consumer commands and logs are unchanged.

## LibThatThat-1.0 minor 11 (1.0.11)

- Choose a tint parent, drawing layer and sublevel independently of borders and badges.
- Opt into shared Shift refresh on supported item tooltips. Existing registrations survive live upgrades.
- See [examples and native acceptance](docs/ITEM-PARITY.md).

## LibThatThat-1.0 minor 10 (1.0.10)

- Recover failed settings pages in place and compose responsive forms.
- Opt into native RGB selection and reuse the preview sound selector.
- Style two-line toasts and optionally queue, animate and expire them.
- Attach independent decorations and ordered tooltip sections.
- See [examples and compatibility notes](docs/SHARED.md).

## LibThatThat-1.0 minor 9 (1.0.9)

- Show built-in coin icons on money fields. Opt into independent gold, silver and copper arrows.
- Support exact range entry, currency focus, button sizing and disabled reasons.
- Nested lists pass the wheel to the enclosing window at either limit. Drawers keep input inside.
- Compact trackers support wrapped rows and separate secondary actions.
- Report embedded and active libraries and check required methods at use time.
- Generate independent Ace3 addons and verify both client inventories and archives with [developer tools](docs/TOOLING.md).

## LibThatThat-1.0 minor 8 (1.0.8)

- Scope picker callbacks to the active edit and restore rejected slider values.
- Keep confirmation actions visible, draw dropdown arrows without font glyphs, hide unused scrollbars and recover failed drawer opens.
- Configure appearance fields independently and reuse resolved display styles in notification previews.
- Exercise CheckThat on both clients in CI and provide a disposable in-game review addon.

## LibThatThat-1.0 minor 7 (1.0.7)

- Add standalone controls, scroll areas, scrollbars, grouped bars, line charts, passive sparklines, summary cards, tables and parent-scoped drawers.
- Share field validation with settings. Clamp and scroll action menus outside nested content.
- Include a synthetic Finance gallery in the development sample and preserve older embed fallback.

## LibThatThat-1.0 minor 6 (1.0.6)

- Align ordinary registered and custom settings controls, with wrapped labels, help, reserved unit and reset slots and a stacked layout below 400 pixels of usable content.

- Add native settings fields with three independent money boxes, an appearance editor, integration pages, a filtered tracker, standalone windows, confirmations, status messages, notification previews, item cues and action menus.
- Add NewCollectionBrowser and NewCollectionPage with Tree, Ledger and Gallery, independent marks and shared inspection. Tree is the default. Hosts may persist explicit mode changes.
- Use a localized native close button for settings and companion windows. Both expose view.close and call the controller for cleanup.
- Put Home first and end with Advanced (if needed), Profiles and About. Keep other feature pages in their original order. Standalone hosts must supply a home page. Preserve direct links and omit unavailable pages.

## LibThatThat-1.0 minor 5 (1.0.5)

- Add optional standalone Ace3 settings with grouped navigation, compact picker, scoped row layout, host-rendered pages and AceDBOptions support.
- Share dark panels, responsive single or independent choice cards, feature links and expandable diagnostics across addon windows.
- Retain all minor 4 APIs and scrolling. No consumer settings migration. Native review on both clients remains open.

## LibThatThat-1.0 minor 4

- Cap new companion windows at host and screen height. Resize the list while keeping tabs, details and actions fixed.
- Add optional scrollStep and SetContentHeight for row scrolling and offset preservation. Test the merchant example with 17 stacks and up to five visible rows.
- Add NewCompanionWindow for shared Blizzard window docking, automatic side selection, overflow switching, optional tabs, scrolling, pagination, details, status and actions. Include a merchant example with a walkthrough.
- Add NewTutorial with anchored tooltips, target outlines, host-confirmed actions, progress, navigation and replay. Include three offline SellThat walkthroughs.

## LibThatThat-1.0 minor 3

- Add native settings navigation, descriptive choices, action buttons, reusable toast stacks and an expandable About view.
- Distinguish per-addon embedded pins from active LibStub registrations. Generate package metadata and include the MIT notice.
- Preserve existing calls and controllers. Consumers using new helpers require minor 3. No database migration.

## Minor 2

Added AceGUI copy windows. The [original source](https://github.com/NullStatBonus/wow-libthatthat/commit/1d40b1062bf4e596c8d2d24c25d1b7e1af0042b6) remains a compatibility fixture.

## Minor 1

Introduced independent surface opacity and transactional movement.
