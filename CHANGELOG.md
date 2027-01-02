# Changelog

## 1.0.22 (minor 22)

- New: **Shared guide** shows players the way with an arrow. A dotted line marks the route on the world map and the minimap. Dashes mark flight legs. Only one addon guides at a time.
- New: **Guide choice** lets players pick who shows the way. Players can use TomTom, WaypointUI, the game waypoint on WoW Forever, or the LTT arrow.
- New: **Map notes** let addons show numbers, icons, circles, lines, and labels on both maps. Addons show areas on the world map only. One check box hides all notes.
- New: **Map look** lets players set the size of map glyphs on each map from 50% to 200%. An addon can choose the starting size.
- New: **Take me back** leads players back along their outdoor path of the session. It is off at first. It saves nothing.
- New: **Surface look** lets any window, panel, tracker, or side window use its own size and opacity. It can also follow the theme.
- New: **Readable theme colors** lift dim theme text to clear contrast when an addon turns this on. Addons can also lift their own text colors.
- New: **Role colors and panel fills** let addons read any role color. Addons can also change a panel fill and restore the theme color.
- New: **Neutral side windows** let addons match a side window fill to other LTT windows. Addons can also change the fill of an open side window.
- New: **One-piece addon frames** stop other addons from showing through a custom frame that holds a panel. The frame also comes forward on show or click.
- New: **Window close reasons** tell addons if the player, the addon, or a hidden interface closed a window. Questions can separate Cancel and Escape from a hidden interface.
- New: **Notice times and IDs** record the last send time and exact game time on each notice. Sending a notice also returns its ID and repeat count.
- New: **Safe outside text** lets addons double vertical bars in names, chat, and messages before showing them. Addon color codes and item links still work.
- New: **Tracker headings and warning rows** let addons add non-clickable headings at full brightness. Warning rows show a warning sign and color.
- Changed: **Version reports** include clear names for the embedded revision and file hash. The older field names stay.
- Fixed: **New notice groups** start beside the shared stack. Before, a new group started near the top of the screen. Groups with a saved place do not move.
- Fixed: **Item icon marks** redraw fresh marks when a bag reopens and keep unchanged marks in combat. Before, reopening a bag or a blocked combat update cleared marks. Addons can also tell when no mark appeared.
- Fixed: **Saved window sizes** keep the size that the player chose at large scales. Before, saving a smaller window lost its chosen size. Addons can also fit their own windows to the screen.
- Fixed: **Settings windows and questions** keep text readable at a low saved text opacity. Before, a low saved text opacity made Settings too faint to read. Saved values do not change.
- Fixed: **Tutorial tips** stay in front of their window and behind questions. Before, window content could cover a tip. Tours can also end when their window or target hides.

## 1.0.21 (minor 21)

- New: **Shared notices** put notices from every joined addon in one fair order. Urgent notices go first. A notice without a picture shows the addon icon.
- New: **Notice history** lets an addon read the last 100 notice events of the session.
- New: **Notice categories** group notices by kind in the shared stack or in their own display. An addon can also name the addon a notice belongs to.
- New: **Notice settings** let an addon give players controls to move notices and pick how many show. Players can also choose which way notices stack and mute or split them.
- New: **Shared notices window** lets any joined addon open one settings window for all notices. Players can move, mute, limit, and review recent notices there.
- New: **Notices tab** gives every addon the same settings for size, opacity, color, place, and count. Players change one addon or all of them.
- New: **Theme tab** gives every addon the same settings for theme, color, opacity, and size (25% to 250%). A change for all compatible addons switches every addon at once. Default profiles follow the shared theme.
- New: **Look settings** give an addon's trackers and windows the same size, color, and opacity controls as the Theme tab.
- New: **Shared glyphs and title bar controls** give addons shared button icons and put title buttons in fixed places. LTT ships no picture files.
- New: **Settings standard** gives every addon the same page layout, names, and buttons.
- New: **Commands standard** gives every addon the same common chat commands, help list, and replies.
- New: **Windows standard** gives every addon the same title bar, glyphs, and notice layout.
- New: **Notice migration** saves an addon's old place and look on first login. The addon joins the shared stack first. Its saved place and look return when players turn on its own group.
- New: **Profile changes** let an addon copy, reset, or remove notice settings together with its profile.
- New: **Temporary notices** let addons mark demo, sample, and test notices so history addons can leave them out.
- New: **Private notices** let addons mark sensitive notices so LTT leaves them out of recent notices. Listeners must not save or repeat them.
- New: **Addon messages** let addons send messages, share values, and ask questions through LTT.
- Changed: **Panels** on the screen come to the front when they open or when players click them.
- Fixed: **Panels, side windows, and tutorial tips** stay in one piece beside other addons. Before, art from another addon could show through them.
- Fixed: **Open windows** stay above other addons when a second LTT window opens. Before, the first window dropped behind them.
- Fixed: **Settings pages built from rows** show their help line. Before, they ignored it.
- Fixed: **Form rows** show or hide at once when another field changes their state. Before, they stayed until the next redraw.

## 1.0.20 (minor 20)

- New: **[Addon styles](skills/ltt-addon-quickstart/references/styling.md#give-your-addon-its-own-look)** let an addon set colors, fonts, and textures for its own windows, popups, panels, and controls.
- New: **Built-in themes** add five color themes: Hearthforge, Frostguard, Wildgrove, Arcane Spire, and Tidecaller.
- New: **Addon themes** let an addon bring its own color themes without affecting other addons.
- New: **[Theme picker](skills/ltt-addon-quickstart/references/styling.md#let-players-pick-a-theme)** lets players select a theme and changes the addon colors at once.
- New: **Loading cover** locks a frame with a moving bar during short work.
- New: **Switches** let an addon show a sliding on/off switch in place of a check box.
- New: **Colors with opacity** let players pick an opacity level in the color picker and see the percentage.
- Changed: **Check boxes** follow an addon style when the style sets box colors. Without one, they keep Blizzard art.
- Changed: **Embedded library copies** share inherited addon styles from minor 20 on. Older copies ignore them and keep the default look.
- Fixed: **Windows and settings windows** draw their page once with the final size when the size changes during a draw. Before, a window could draw its page again while it was still drawing it.
- Fixed: **Color settings** save the new color on WoW Forever when players click OK in the game color picker. Before, the OK button did not save the color.
- Fixed: **Tracker search boxes** do not send an extra search after a reset or a rejected refresh. Before, a late text event from the game could send an extra search to the addon. It could also send that search to the previous owner.
- Fixed: **Text, number, and money settings** show a value that changes outside the field on the next refresh. Before, a field could treat its own text as a player edit and keep the old value.
- Fixed: **Paste boxes** check pasted text once. Before, they could check the addon's own text a second time.

## 1.0.19 (minor 19)

- New: **[Starter option checker](docs/TOOLING.md#catch-mistyped-options)** reports mistyped options, form rows, pages, tabs, and footer actions in offline tests. It suggests the nearest name. The checker stays out of the addon package.
- New: **[Editor annotations](docs/TOOLING.md#catch-mistyped-options)** give starter projects Lua Language Server hints. The annotations file stays out of the addon package.
- Changed: **[Embedded library copies](docs/guide/architecture.md#shared-live-state)** share windows, focus, popups, styles, launchers, claims, Profiles, and Shift tooltips from minor 19 on. Before, addons with different copies could show two focus outlines, open two questions at once, and stack windows wrongly. Two copies could also redraw one item tooltip twice for one Shift press. Copies at minor 18 or earlier keep separate state until their addons update.
- Changed: **`NewForm`** names the row number and label when a row is not valid or row code throws an error. This includes errors from a custom `create` function. It does not report a `create` function that returns nothing. Before, it threw only the bare reason.
- Fixed: **Settings, copy, and tool windows, questions, and menus** stay open when a `closed` callback opens them. This includes menus and questions that belong to the new window. Before, a late hide event from the game could close the new window or popup.
- Fixed: **Item tooltips** still update a second watching addon when the first stops watching during a Shift redraw. Before, the second addon missed that update.

## 1.0.18 (minor 18)

- New: **Backdrop color (`rgb`)** works on `NewDrawer`, `NewCompanionWindow`, native `NewCopyWindow`, `NewMultiline`, `NewConfirmation`, and `NewActionMenu`. Ace `NewCopyWindow` rejects `rgb`.
- New: **Popup color (`popupRgb`)** tints menus and confirmations inside `NewWindow`, `NewSettingsWindow`, `NewControl`, `NewFieldRow`, and form items. Window `rgb` alone leaves popups unchanged.
- Changed: **Invalid color and background options** return `nil` and a reason with no frame. `NewWindow`, `NewSettingsWindow`, and `NewCollectionBrowser` threw errors before.
- Changed: **`PickColor`** returns `nil` and a reason when it fails. It returned `false` and a reason before.
- Changed: **`NewConfirmation`** lets addons omit `reason` when they provide `summary`. Without `reason`, it hides the status line while Confirm stays active.
- Fixed: **Form confirmations** hide failure text while a registered action stays valid. Before, they showed "Unavailable" even for a valid action.
- Fixed: **Form confirmations** center on the settings window instead of the scrolling form. Short pages cut off the confirmation before.
- Fixed: **`NewSettingsRegistry`** keeps addon settings working after a library upgrade. Before, addon settings did not open after a newer library copy loaded.

## 1.0.17 (minor 17)

- New: **[Shared Close button](docs/CLOSE.md)** gives windows one close control with an optional Blizzard style.
- New: **Settings pages** add [tabbed settings and direct provider pages](docs/SETTINGS.md#related-views-on-one-page).
- New: **Presentation options** add [framed previews, collection tabs, inline actions, and row separators](docs/LAYOUT.md#optional-presentation-controls).
- New: **Form layout** lets windows [choose page order, section headings, action flow, and maximum form width](docs/SETTINGS.md#form-presentation).
- New: **Personal profile labels** show character names without changing saved profile keys.
- New: **Compact visuals** add [segmented progress](docs/GALLERY.md#compact-progress), quiet commands, outcome accents, and underlined tabs.
- New: **Command lists** fit CLI help into narrow windows.
- New: **Lists and tables** offer alternating row colors.
- New: **Form controls** offer compact dropdowns and separate sound controls.
- New: **Native settings** draw registered options, multiselects, inline groups, and confirmations in one window. Addons keep ownership of profiles and saved data.
- New: **Surface opacity** controls text, icon, background, and edge opacity separately. Focus and selection stay visible when controls fade.
- New: **[Compact trackers](docs/TRACKERS.md)** support separate expand, jump, and menu actions, plain disclosure marks, and host-controlled dragging. Side buttons start borderless unless an addon sets `outline = true`.
- New: **Starter tooling** lets authors [generate a working addon](docs/TOOLING.md) with native startup, AceAddon, or Foundry. Managed starters use AceDB.
- New: **Standalone tracker starters** need no database.
- Changed: **[Addon adoption guide](docs/ADOPTION.md)** helps authors audit an addon before an upgrade.
- Changed: **Navigation tooltips** stay visible when a keyboard-focused row refreshes.
- Changed: **Settings actions** display a gear icon.
- Changed: **Import and export boxes** measure unbroken text across wrapped lines.
- Changed: **Compact window actions** stay clear of window content.
- Changed: **Choice cards** reject covered or stale clicks.
- Changed: **Commands and dropdowns** [fit cleanly](docs/LAYOUT.md) in forms, registered Settings, windows, previews, and diagnostics.
- Changed: **Sound pickers** label the volume channel and disable it for Silent. Playback errors stay clear of the next row.
- Changed: **[Icon-only commands](docs/BUTTONS.md#icon-only-commands)** start with no background or border. Addons set `outline = true` to show the styled face.
- Changed: **Compact layouts** tighten [settings, navigation, About, and report actions](docs/LAYOUT.md). Narrow Settings windows show the page title once.
- Changed: **Native copy popups** fill the available height.
- Changed: **[Multiline controls](docs/GALLERY-TEXT.md#fill-a-popup)** take the remaining height after surrounding rows. They keep drafts, hints, and actions on resize.
- Changed: **Reports and drawers** keep the selected item and drafts during resize, drawer navigation, and recovery.
- Changed: **Interactive controls** reject stale clicks, competing decisions, and expired permissions.

## 1.0.16 (minor 16)

- New: **[`NewProfilesPage`](docs/PROFILES.md)** adds a shared Profiles page with six fixed rows and a narrow layout. Only addons write profile data.
- New: **Profiles confirmations** ask once for Switch, Reset, Copy, or Delete and recheck eligibility before approval. The page clears pending actions and keyboard focus when players leave.
- New: **Starter sample** shows direct AceDB profile dispatch.
- Changed: **Profiles routes** reserve the shared renderer while other registered options stay intact. Old descriptors show an unavailable notice until authors migrate them.

## 1.0.15 (minor 15)

- New: **Lists and tables** update single visible rows and sort table columns.
- New: **Variable-height lists** (`NewList`) keep the reading position when rows refresh.
- New: **Grouped filter menus** stay open after a choice.
- New: **Item inputs** accept eligible item drops.
- New: **Search boxes** wait until typing pauses before they run a search.
- New: **Window positioning** (`CapturePosition`, `FitPosition`) fits windows when the display size changes.
- New: **Settings links** support search, target highlighting, and a return path.
- New: **Window widgets** (`NewMultiline`, `NewProgress`) add selectable history, bounded paste previews, and compact progress bars. Addons keep ownership of data, validation, cursor actions, and commits.
- New: **[Gallery examples](docs/GALLERY.md)** let authors try all eleven examples with `/lttcheck15`.
- Changed: **Idle trackers** do not capture keyboard input. Only explicit row focus adds a key handler until focus leaves.

## 1.0.14 (minor 14)

- New: **[Window footers](docs/BUTTONS.md#action-states)** add keyboard navigation and one optional `primary = true` action.
- New: **Status messages** pair localized text with blue, orange, rose, and green stripes.
- Changed: **Interactive controls** show separate visual states for keyboard focus, selection, and hover.
- Changed: **Shared buttons** keep disabled labels readable and restore borrowed Ace styles on release.
- Changed: **Window footer buttons** reserve more width for long translated words. Raised Steel stays the default style.

## 1.0.13 (minor 13)

- New: **Button styles** (`SetButtonStyle`) add Gold Outline and Burnished Gold choices.
- New: **Copy windows** (`NewCopyWindow`) share one window with separate snapshots and pooled Ace editors. They support diagnostics, exports, and quick copy.
- Changed: **Action buttons** use [Raised Steel](docs/BUTTONS.md) as the default style.
- Changed: **Layered windows** keep Settings, Log, and copy previews with their controls during overlap, drag, and refocus. Covered controls ignore clicks, wheel input, and Escape.
- Changed: **Narrow windows** wrap footer actions to fit the window width.
- Changed: **Settings windows** use shared compact navigation.
- Changed: **Ace settings pages** restore Ace button styles when a page closes.

## 1.0.12 (minor 12)

- New: **[`NewLogger`](docs/LOGGING.md)** adds local timestamped logs with TRACE through FATAL levels and bounded storage. It also adds debug gates and shared log commands.
- New: **[`FormatChatLine`](docs/COMMUNICATIONS.md#local-chat-api)** formats localized titles, literal text, and explicit trusted links. Invalid input returns `nil` and a reason.
- New: **Chat titles** show brackets with an optional per-addon RGB color or inherited color.
- New: **Chat and log examples** run with `/lttchat` and `/lttchat log` in the review addon.

## 1.0.11 (minor 11)

- New: **Icon overlays** (`NewIconOverlay`) let addons set a tint parent, layer, and sublevel apart from borders and badges. See [item overlay examples](docs/ITEM-PARITY.md).
- New: **Item tooltips** (`ItemTooltips`) support opt-in Shift refresh on supported tooltips. Existing tooltip registrations survive live library upgrades.

## 1.0.10 (minor 10)

- New: **Settings recovery** recovers failed settings pages in place.
- New: **Responsive forms** (`NewForm`) compose ordered fields, headings, and actions in custom pages. See [shared examples](docs/SHARED.md).
- New: **Color and sound pickers** add native RGB selection (`PickColor`) and a reusable preview sound picker (`NewSoundPicker`).
- New: **Toasts** (`NewToastStack`, `NewToastQueue`) support two-line styling, queueing, animation, and expiration.
- New: **Item displays** add independent icon decorations and ordered tooltip sections (`NewTooltipSections`).

## 1.0.9 (minor 9)

- New: **Money fields** show built-in coin icons and optional gold, silver, and copper arrows.
- New: **Form controls** add exact range entry, currency focus, button sizing, and disabled reasons.
- New: **Compact trackers** support wrapped rows and separate secondary actions.
- New: **Version diagnostics** (`LibraryVersions`, `VersionReport`) report embedded and active libraries and check required methods at use time.
- New: **[Developer tools](docs/TOOLING.md)** generate standalone Ace3 addons and check client inventories and archives.
- Changed: **Nested lists** pass wheel scroll to the outer window at top and bottom limits. Drawers keep input inside.

## 1.0.8 (minor 8)

- New: **Appearance editors** configure each appearance field separately.
- New: **Notification previews** reuse resolved display styles.
- Changed: **Color pickers** scope callbacks to the active edit.
- Changed: **Sliders** restore the previous value when an addon rejects a change.
- Changed: **Confirmations** keep action buttons visible.
- Changed: **Dropdowns** draw arrow indicators without font glyphs.
- Changed: **Scroll areas** hide unused scrollbars.
- Changed: **Drawers** recover cleanly when an open call fails.

## 1.0.7 (minor 7)

- New: **Standalone UI widgets** add `NewControl`, `NewScrollArea`, `NewScrollbar`, `NewSummaryCard`, `NewDataTable`, and `NewDrawer`.
- New: **Charts** (`NewChart`) add grouped bars, line charts, and passive sparklines.
- Changed: **Field validation** shares the same rules across standalone fields and settings.
- Changed: **Action menus** (`NewActionMenu`) clamp to the screen and scroll outside nested content.

## 1.0.6 (minor 6)

- New: **Native fields and windows** add `NewFieldRow` with three money boxes, `NewAppearanceEditor`, `IntegrationPages`, `NewTracker`, and `NewWindow`.
- New: **Alerts and menus** add `NewConfirmation`, `NewStatus`, `NewNotificationPreview`, `NewItemCue`, and `NewActionMenu`.
- New: **Collection views** (`NewCollectionBrowser`, `NewCollectionPage`) add Tree, Ledger, and Gallery modes with separate marks and shared inspection. Tree opens by default. Addons can save explicit mode changes.
- Changed: **Settings rows** align registered and custom controls with wrapped labels, help text, and unit and reset slots. Narrow rows under 400 pixels stack vertically.
- Changed: **Close buttons** on settings and companion windows use a localized native button (`view.close`) that runs controller cleanup.
- Changed: **Settings navigation** puts Home first, feature pages next, and Advanced, Profiles, and About last. Standalone windows require Home, omit unavailable pages, and keep direct links.

## 1.0.5 (minor 5)

- New: **Standalone settings** (`NewSettingsWindow`) add grouped navigation, a compact picker, scoped rows, custom pages, and `AceDBOptions` support.
- New: **Shared UI helpers** add dark panels (`NewPanel`), choice cards (`NewChoiceCards`), feature pages (`NewFeaturePage`), and expandable diagnostics.

## Minor 4

- New: **Companion windows** (`NewCompanionWindow`) dock to Blizzard windows with auto-side choice, overflow switching, tabs, pagination, status, and actions. They cap at host and screen height while tabs, details, and actions stay fixed.
- New: **Companion scrolling** adds `scrollStep` and `SetContentHeight` to scroll rows and keep the scroll position.
- New: **Tutorials** (`NewTutorial`) add anchored tooltips, target outlines, host-confirmed actions, progress, navigation, and replay.

## Minor 3

- New: **Native settings helpers** add `NewSettings`, `NewChoices`, `NewActions`, `NewToastStack`, and an expandable `NewAbout` view.
- New: **Package metadata** separates per-addon embedded pins from active `LibStub` versions and includes the MIT license notice.

## Minor 2

- New: **Copy windows** (`NewCopyWindow`) add reusable AceGUI copy windows.

## Minor 1

- New: **Surface opacity and movement** (`ApplySurface`, `NewMove`) add separate surface opacity and confirm-or-cancel frame movement.
