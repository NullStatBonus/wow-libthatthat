# Error Reasons Reference

LibThatThat uses one rule across the whole library: `nil, reason` means the call failed, while `false, reason` means a valid call with nothing to do (`NewLogger` writers returning `false, "disabled"` when a level or recording is off, `NewFieldRow.Commit` returning `false, "clean"` when there is no unsaved draft, `RegisterNotices` `Send` returning `false, "disabled"` or `false, "full"`, `RegisterMessages` `Send`/`Share` returning `false, "full"`, and `RegisterNotices` `Migrate` returning `false, "migrated"` when the scope is already done). Since minor 18, `PickColor` also returns `nil, reason` on failure (`"picker"` or `"busy"`). Wrap constructors in `assert(...)` only for fixed, hard-coded inputs. Treat runtime reasons such as `busy`, `stale`, `combat`, `hidden`, `disabled`, `locked`, `unavailable`, `cancelled`, and `pending` as normal control-flow outcomes and handle them at the call site.

Some dynamic validations also return an invalid option or field key name directly (for example, `NewLogger` callback keys, `NewMove` callback keys, `NewTitleControls` `more` key, `NewAbout`/`NewTutorial` missing string keys, `NewConfirmation` invalid request field names, `RegisterNotices` option names, `Send` notice field names, `Migrate` place field names, `NoticeSettings` option and field names, `NewThemes` `SetLook` and `SettingsTab` field names, `NewTracker.Refresh` row errors, or `ApplySurface` role names). The tables below cover every literal reason string returned by `LibThatThat-1.0.lua`.

---

## Loading & dependencies

| Reason | What caused it | Fix |
| --- | --- | --- |
| `LibStub 2 required` | `LibThatThat-1.0.lua` loaded without a valid `LibStub` minor `>= 2`. | Load `Libs/LibStub/LibStub.lua` before `LibThatThat-1.0.lua` in both `.toc` files. |
| `Ace3` | Non-native `NewSettingsWindow` could not find `AceGUI-3.0`, `AceConfigRegistry-3.0`, and `AceConfigDialog-3.0` with required methods. | Pass `native = true` with rendered pages, or load those three Ace3 libraries before opening settings. |
| `AceConfigRegistry-3.0` | `NewSettingsRegistry` could not find `AceConfigRegistry-3.0` with all required methods. | Load `AceConfigRegistry-3.0` before calling `NewSettingsRegistry`, or use direct `NewFormPage` items. |
| `AceDBOptions-3.0` | `ProfileOptions` could not find `AceDBOptions-3.0` or `db:GetProfiles`. | Use `NewProfilesPage` instead, or pass a valid AceDB object with `AceDBOptions-3.0` loaded. |
| `AceGUI` | Legacy `NewCopyWindow(gui)` received a `gui` without `Create` and `Release`. | Pass `nil, {native = true}` on minor 17, or pass the loaded `AceGUI-3.0` table. |
| `NewProfilesPage required` | `NewSettingsWindow` tried to route a `profiles` page/path through legacy fallback. | Mount the descriptor from `NewProfilesPage(host)` for Profiles. |

---

## Runtime state & lifecycle

| Reason | What caused it | Fix |
| --- | --- | --- |
| `busy` | Re-entrant or overlapping operation: `NewLogger` called from inside `onChange`/`onError`/`setDebug`; `NewMove.Begin` during transition; `NewCopyWindow` Show/Close while busy or a decision dialog is open; `NewSettingsWindow` Close/Select/Open while leaving a page; `NewSettingsLauncher` while publishing/activating; `NewSettingsRegistry` Resolve/CommitIf re-entrancy; `NewWindow({decision = true})` or `NewConfirmation` while another decision is open; `NewDrawer.Open` while already open; `NewMultiline.Cancel` during commit; `PickColor` while `ColorPickerFrame` is already shown; `NoticeSettings.Move` while another notice move is active; `NewGuide` `Start` or `StartBack` while another addon guides without `takeOver = true`, or while the replaced addon starts a trip in `changed` (returns `nil, "busy", {id, title, icon}`). | Defer or ignore re-entrant calls; wait for the active decision, drawer, color picker, notice move, or callback to finish; for `NewGuide`, ask the player before you call again with `takeOver = true`. |
| `stale` | State changed before commit: `NewLogger` entries table replaced or `confirmClear` token superseded; `NewSettingsRegistry` revision, tree, option descriptor, or `CommitIf` guard changed. | Re-read current state or re-resolve the binding and ask the player to confirm again. |
| `combat` | `InCombatLockdown()` is active during `NewSettingsLauncher` publish/Activate, `NewIconOverlay` attach/Update on a protected frame, `FitWindow`, `SetOnePiece` or `NewSurfaceLook` `Attach` on a protected frame, or `NoticeSettings.Move`. | Defer launcher, protected overlay, or notice move work until `PLAYER_REGEN_ENABLED`. |
| `hidden` | Target or parent is not visible: `NewSettingsWindow.Reveal` (missing scroll/widget or unmounted/hidden frame); `NewSettingsRegistry` commit on hidden option; `NewActionMenu.Open` while opacity text is `0`; `NewWindow({decision = true}).Open`, `NewConfirmation.Open`, or `NewLoading.Open` while parent is hidden. | Show the parent/target before opening or revealing, or skip the action while hidden. |
| `disabled` | Action or option is disabled: `NewSettingsWindow.Reveal` on a disabled Ace widget; `NewSettingsRegistry` commit on an option whose `disabled` (or post-validate `hidden`/`disabled`) is truthy; `NewLogger` writers (returning `false, "disabled"`) when the level or recording is off; `RegisterNotices` `Send` (returning `false, "disabled"`) while the source is off; `NewGuide` `StartBack` while `settings.back` is not `true`. | Respect the disabled state and refresh UI before retrying, or enable the logger or notice source; for `NewGuide`, let the player turn on **Take me back** in the guide settings. |
| `clean` | `NewFieldRow.Commit` (returning `false, "clean"`) was called when there was no unsaved draft. | Commit only after an edit, or treat `"clean"` as a no-op. |
| `locked` | `NewMove` checked `host.locked()` and it did not return `false`; `RegisterNotices` `Migrate` or `SetLook` or `NoticeSettings.SetAddon` received a non-boolean `locked`; `NoticeSettings.SetAddon` tried to move a locked addon place; or `NoticeSettings.Move` or `MoveAddon` targeted a locked place. | Unlock the frame or notice place before moving it, or pass a boolean or `nil` for `locked`. |
| `inactive` | `NewMove.Done` or `Cancel` was called while busy, inactive, or with a stale session token. | Pass the active token returned by `Begin()` once per session. |
| `pending` | `NewSettingsLauncher` tried to close Blizzard's `SettingsPanel`, but it remained shown (for example, unsaved Blizzard prompt). | Let the player dismiss Blizzard's Game Settings panel, then activate again. |
| `cancelled` | `NewConfirmation.Refresh` noticed the dialog was closed or replaced while `canConfirm` ran. | Treat the confirmation as cancelled and do not proceed. |
| `closed` | Native `NewCopyWindow.SelectAll` called while closed, or `closed` callback threw during `Close()`. | Call `SelectAll` only while `IsOpen()` is true, and fix errors in the `closed` callback. |
| `released` | `NewSettingsRegistry` method called after `Release()`, `NewIconOverlay.Update` called after `Release()`, or a `RegisterNotices`, `NoticeSettings`, or `RegisterMessages` handle method called after `Release()`. | Do not reuse a released controller or handle; create a new one if needed. |
| `registered` | `RegisterNotices`, `ObserveNotices`, `NoticeSettings`, or `RegisterMessages` received an `id` that already has a live registration or the reserved `id` `"LibThatThat"`; `NewGuide` received an `id` that already has a live guide; or `RegisterMessages` `Answer` registered a topic that already has an answer on this addon. | Release the existing handle or answer first, or use a unique `id` other than `"LibThatThat"`. |
| `protected` | `PlainText`, `RegisterNotices`, `ObserveNotices`, `NoticeSettings`, `RegisterMessages`, or a notice/message handle received (or an `Answer` callback returned) a value marked as protected by the game; or the game hides `saved.notices` or its version (returning `handle, "protected"` on registration and `nil, "protected"` on read-only writes, `Migrate`, `Move`, or `Reset`). | Pass and return plain, non-secret values, and treat a `"protected"` notice handle as read-only. |
| `version` | `RegisterNotices` or `NoticeSettings` found `saved.notices` written by a newer library (returning `handle, "version"`), or `Migrate`, a read-only `NoticeSettings` write/`Move`/`Reset`, or `SetAddon` changing `detached` on a newer-version source ran. | Treat the handle (or that source's `detached` setting) as read-only and do not write until the addon runs on a matching library version. |
| `migrated` | `RegisterNotices` `Migrate` (returning `false, "migrated"`) ran for a scope that was already migrated, or `NewThemes` `Migrate` ran for a look table that already moved. | Treat `"migrated"` as a normal no-op; each scope or look table migrates once. |
| `full` | `RegisterNotices` `Send` (returning `false, "full"`) ran while the source already holds 20 active notices and no lower-priority notice could be dropped (a lower-priority waiting notice is dropped first, or a shown one only for an `"emergency"`); or `RegisterMessages` `Send`/`Share` (returning `false, "full"`) ran while 1000 messages are already waiting in the queue. | Wait for notices to expire, use `key` to update in place, stop flooding messages from inside a listener, or treat `"full"` as a normal drop. |
| `depth` | `RegisterMessages` `Send`/`Share` exceeded 16 chained messages triggered by listeners, or `Ask`/`AskAll` exceeded 8 nested questions. | Break recursive message or question chains before sending or asking again. |
| `none` | `RegisterMessages` `Read(from, topic)` found no registered addon `from` or no shared value for `topic` (including `"*"`); or an `Answer` callback returned `nil` (no answer to this question), causing `Ask` to return `nil, "none"` and `AskAll` to record `"none"` in `failed`. | Treat `"none"` as no current value (for `Read`, listen for future `Share` updates) or no answer (for `Ask`/`AskAll`, never treat it as `"no"` and choose a safe default). |
| `nobody` | `RegisterMessages` `Ask(from, topic, question)` found no registered addon `from` (missing or not loaded yet) or no `Answer` handler for `topic`. | Treat `"nobody"` as no answer (never as `"no"`) and choose a safe default. |
| `error` | `RegisterMessages` `Ask` or `AskAll` caught an error thrown by the answering addon's callback (errors also go to `geterrorhandler`). | Treat `"error"` as no answer, choose a safe default, and fix the bug in the answering callback. |
| `muted` | `RegisterNotices` `Send` (returning `true, "muted"`) ran while the source, `origin` addon, or category was muted; or `NoticeSettings.SampleAddon` (returning `nil, "muted"`) targeted a muted addon or category. | Treat `"muted"` from `Send` as a normal player mute without showing a fallback, or unmute the addon or category before showing a sample. |
| `failed` | `NewWindow({decision = true})` `Refresh`/`Open` caught a render error, or `NewConfirmation` layout/refresh failed. | Inspect the render or `canConfirm` callback for thrown errors and keep a safe fallback. |
| `rejected` | Host callback returned `false` in `invoke` (`NewMove`, `NewLogger.HandleCommand`) or `NewSettingsRegistry` `set`/`func` returned `false`. | Surface or log the host rejection; do not assume the change persisted. |
| `unavailable` | `NewSettingsLauncher` lacked Blizzard `Settings` registration APIs, entered combat, lost its active view, or targeted an invisible/unknown key. | Keep the addon's slash command working as the fallback opener. |
| `unsupported` | `NewSettingsRegistry` encountered a `tristate` field or unsupported option type; `NewTooltipSections.Attach` found neither `TooltipDataProcessor` nor `OnTooltipSetItem`. | Use supported option types (no tristate) and attach only to tooltips supporting item hooks. |
| `owner` | `NewMove` checked `host.owner()` and received `nil`, `false`, or a token different from the session's starting owner. | Return a stable non-nil/non-false owner token while a move session is active. |

---

## Common frames, layout, focus & styling

| Reason | What caused it | Fix |
| --- | --- | --- |
| `parent` | `FitWindow` got a frame whose parent is not `UIParent`. Missing or invalid `parent`/`root` frame in `SetButtonStyle`, `SetStyle` (both reject `UIParent` or missing `GetParent`), `NewLoading` (rejects `nil` or `UIParent`), `NewGlyph`, `NewGlyphButton`, `NewTitleControls` (rejects `UIParent` or missing `CreateTexture`), `NewActionMenu`, `NewProgress`, `NewStatus`, `NewConfirmation`, `NewScrollArea`, `NewSectionHeading`, `NewSettings`, `SettingsTab`, or `NewLookSettings`. | Pass a valid addon frame (never `nil`, and never `UIParent` for `SetButtonStyle`, `SetStyle`, `NewLoading`, or `NewTitleControls`). |
| `frame` | `WindowSize` received a value without `GetSize`, or `FitWindow` received a value without `GetSize` or `GetParent`; or `SetOnePiece` received `UIParent` or a value that is not a frame; or `RoleColor` received a `frame` without `GetParent`; or `NewSurfaceLook` `Attach` received `UIParent` or no frame. | Pass the frame itself, such as `window.frame`. |
| `scale` | `NewThemes` `SetLook` or `Migrate`, or `FitWindow` received a `scale` outside `0.25..2.5`. | Pass a number in `0.25..2.5`, or omit it. |
| `size` | Dimension or opacity out of bounds: `NewGlyph` (`size` outside `8..128`), `NewProgress.Render`/`RenderSegments`, `NewConfirmation` viewport too small, `NewControl.Resize` (`< 24x16`), `NewScrollArea.Refresh` (`< 48x48`), `NewScrollbar.Refresh` (`h < 32`), `NewChart.Render` (`< 6x6` or bad opacity), `NewDataTable.Render` (`w < 100`, `h < 2*rowHeight+48`, sortable column `< 26`), `NewList.Render` (`w < 100`, `h < 24`), `NewDrawer` (`sideWidth < 200`, `minListWidth < 100`, `minHeight < 100`). | Pass dimensions and offsets meeting the component's documented minimums and bounds. |
| `width` | `FitWindow` `width` is not a number above `0`. Width below minimum: `NewToastStack.SetWidth` (`< 120`), `NewAbout.Refresh` (`< 180`), `NewFieldRow.Layout` compact width too small, `NewNotificationPreview.Refresh`, `NewControl.Refresh` (below kind minimum), `NewCommandList.Refresh` (`< 40`), `NewForm.Refresh` (`< 120`), `NewSoundPicker.Refresh` (`< 64`), `NewMultiline.Refresh` (`< 120`). | Provide at least the minimum width for that component. |
| `height` | `FitWindow` `height` is not a number above `0`. Height invalid or too small: `NewCompanionWindow` content area `< 48`, `NewDataTable` `rowHeight < 18`, `NewList` `measure` returned `< 16` or non-finite, `NewDrawer.Refresh` `render` returned `< 0`, `NewMultiline` `height < 48` or negative `availableHeight`. | Increase window/row height or return a finite height `>=` the minimum from `measure`/`render`. |
| `bounds` | `CapturePosition` or `FitPosition` received an invalid anchor point, missing/equal frames, or invalid/non-positive scale/dimensions. | Pass distinct laid-out frames with positive effective scale and a valid anchor point name. |
| `position` | `CapturePosition` got non-finite screen coordinates, or `FitPosition` received a non-table `saved` or non-finite `saved.x`/`saved.y`. | Ensure frames are anchored before capturing and `saved` contains finite `x` and `y`. |
| `focus` | Target cannot take focus (hidden, covered by a modal, in combat, disabled, keyboard focus elsewhere, or invalid index/ID) in `NewFieldRow.Focus`, `NewWindow.FocusAction`, `NewTracker.Focus`/`FocusSearch`, `NewControl.Focus`, `NewDataTable`/`NewList.Focus`, or `NewMultiline.Focus`/`SelectAll`. | Check visibility, enabled state, and combat before calling `Focus`; ignore when blocked. |
| `surface` | `NewSurfaceLook` `Attach` received a second value that is not a table; `ApplySurface` received a non-table `targets` or an opacity outside `0..1`. | Pass a targets table and numbers in `[0, 1]` for `background`, `text`, `icon`, and optional `edge`. |
| `opacity` | `SetOpacity` received channel values outside `0..1`, or `NewFieldRow` / `NewControl` (`kind = "color"`) received a non-boolean `opacity`. | Pass numbers in `[0, 1]` for `background`, `text`, `icon`, and optional `edge` (or no arguments to reset) to `SetOpacity`, or pass `true`, `false`, or `nil` for color `opacity`. |
| `panel` | `NewPanel` received missing `parent` or `rgb` not a 3-number `{r, g, b}` table in `0..1`. | Pass a valid `parent` and omit `rgb` or supply `{r, g, b}` with each value in `[0, 1]`. |
| `rgb` | Invalid `{r, g, b}` (`0..1`) passed to `NewWindow`, `NewSettingsWindow`, `NewCollectionBrowser`, `NewDrawer`, `NewCompanionWindow`, `NewCopyWindow`, `NewMultiline`, `NewConfirmation`, `NewActionMenu`, or `NewLoading`; or `rgb` passed to `NewCopyWindow` without `native = true`. No frame is created. | Omit `rgb` or supply `{r, g, b}` with each value in `[0, 1]`, and use `native = true` on `NewCopyWindow`. |
| `popupRgb` | Invalid `{r, g, b}` (`0..1`) passed to `NewWindow`, `NewSettingsWindow`, `NewControl`, or `NewFieldRow` (or a form item). No frame is created. | Omit `popupRgb` or supply `{r, g, b}` with each value in `[0, 1]`. |
| `role` | `RoleColor` received a name that is not a color role of the design contract. Groups, fonts and media have no color there. | Use a role name such as `"surface.panel.fill"`. |
| `color` | `ReadableColor` `color` is not `{r, g, b}` in `0..1`; `FormatChatLine` `color` not `false` or 6-digit hex; `NewPanel` `SetEdgeColor` or `SetFill` channel outside `0..1`; `NewGlyph.SetColor` color not valid `{r, g, b}` in `0..1` (or `nil`); `NewChart` series `color` not valid `{r, g, b}` in `0..1`. | Use 6 hex digits (or `false`) for chat lines, and `{r, g, b}` values in `[0, 1]` for panels, glyphs, and charts. |
| `buttonStyle` | Unrecognized `buttonStyle` in `NewCopyWindow`, `SetButtonStyle`, `NewCompanionWindow`, `NewSettingsWindow`, `NewFieldRow`, `NewWindow`, or `NewControl`. | Use `"steel"`, `"outline"`, `"gold"`, or `nil`. |
| `closeStyle` | Unrecognized `closeStyle` in `NewCopyWindow`, `NewCompanionWindow`, `NewSettingsWindow`, `NewCollectionBrowser`, or `NewWindow`. | Use `"slate"`, `"blizzard"`, `"glyph"`, or `nil`. |
| `close` | `NewCloseButton` received invalid `parent` (or `UIParent`), missing `onClose` function, bad `closeStyle`, or non-finite `inset`; `NewTitleControls` received a non-function `options.close`; or `NewTracker.Anchor` got a non-function `close` callback. | Pass a valid non-`UIParent` frame and function `onClose`/`close`. |
| `glyph` | `NewGlyph`, `NewGlyph.Set`, `NewGlyphButton`, or `NewGlyphButton.SetGlyph` received an unknown or non-string glyph name. | Pass one of the permanent glyph names (`"settings"`, `"close"`, `"more"`, `"search"`, `"lock"`, `"unlock"`, `"plus"`, `"minus"`, `"folder"`, `"folder-open"`, `"chevron-left"`, `"chevron-right"`, `"chevron-up"`, `"chevron-down"`, `"help"`, `"warning"`). |
| `button` | `NewGlyphButton` received a non-table `options`, blank `title`, non-function `run`, or non-boolean `quiet`. | Pass `{glyph, title, run}` with a nonempty `title`, a function `run`, and an optional boolean `quiet`. |
| `background` | `ReadableColor` `background` is not `{r, g, b}` in `0..1`; `NewCompanionWindow` `options.background` or `NewCollectionBrowser` `source.background` is not a number in `0..1`. | Omit `background` or pass a number in `[0, 1]`. |
| `outline` | `NewTracker` `options.outline` or `SetOutline` argument is not a boolean, or `NewControl` set `outline` on a non-`"icon"` kind or non-boolean value. | Pass a boolean, and only use `outline` on `NewTracker` or `NewControl({kind = "icon"})`. |
| `emphasis` | `NewWindow` action combined `emphasis` with `primary` or used a value other than `"secondary"`; `NewControl` used an unsupported `emphasis` for that `kind`. | Use `"secondary"` on non-primary buttons/dropdowns/multi, `"quiet"` on button/dropdown, or `"plain"` on button. |
| `accent` | `NewControl` set `accent` on a kind other than `"button"` or passed an invalid `{r, g, b}` table. | Only pass `accent = {r, g, b}` (`0..1`) on `kind = "button"`. |
| `style` | In `SetStyle`, `NewPanel`, `NewWindow`, `NewSettingsWindow`, `NewCompanionWindow`, `NewActionMenu`, `NewConfirmation`, `NewLoading`, or native `NewCopyWindow`: `style` is not a table or built-in theme id, a color group has a bad color, or `fonts`/`media` is not a table or gives a known group a bad value (a single role with a bad value and unknown names are ignored). Also: `FormatChatLine` title table contained forbidden `style` key; `NewToastStack.Render` or `NewNotificationPreview.Refresh` received a non-table `style`, bad `scale` (`< 0.001` or `width/scale < 60`), or invalid color/tint `{r, g, b}`. | Pass a built-in theme id or a table with `0..1` `{r, g, b}` or `{r, g, b, a}` colors for groups and valid `fonts`/`media` tables, remove `style` from `FormatChatLine`, or pass a valid toast style. |
| `themes` | `NewSurfaceLook` `themes` is not a result of `NewThemes`; `NewThemes` received a non-table `options`, missing `get` or `set` function, or a non-table `themes` list. | Pass an options table with `get` and `set` functions and an optional table list of themes. |
| `theme` | `NewThemes` found a theme entry that is not a table, has a blank `id` or `title`, has an invalid `style`, or reuses an existing `id`; or `Select(id)` received an unknown `id`. | Give each theme a unique nonempty `id`, a nonempty `title`, and a valid `style` table, and pass only known ids to `Select`. |
| `applied` | `NewThemes` or `NewSurfaceLook` received a non-function `options.applied`. | Pass a `function(style)` or omit `applied`. |
| `strings` | `NewThemes`, `NewSettings`, or `SettingsTab` received a non-table `strings`, or a blank or non-string label entry (such as `title`, `help`, `classic`, `applying`, or a built-in theme id label in `NewThemes`). | Pass a table of nonempty strings for `strings` or omit it. |
| `reflow` | `NewSettings` (of `RegisterNotices` or `NewThemes`) or `NewLookSettings` received a `reflow` that is not a function. | Pass a `function()` or omit `reflow`. |
| `saved` | `NewThemes`, `RegisterNotices`, or `NoticeSettings` received no `saved` table, or one that is not a table. | Pass a SavedVariables table for `saved`. |
| `shared` | `NewThemes` `Join`, `SelectShared`, `Look(true)`, or `SetLook(fields, true)` was called without `id`, `saved`, and `look` in the `NewThemes` options; or `NoticeSettings.MoveAddon` targeted an addon that is in the shared stack. | Pass `id`, `saved`, and `look` in the `NewThemes` options before using shared theme methods, or move the shared stack with `Move()` / detach the addon before calling `MoveAddon`. |
| `minimum` | `NewLookSettings` received a `minimum` value that is not a number from `0` to `0.95`. | Pass the lowest allowed value as a fraction, such as `{textOpacity = 0.2}`. |
| `sample` | `SettingsTab` or `NewSettings` received a `sample` that is not a boolean or a function, or `NewLookSettings` received a `sample` that is not a function. | Pass the function that shows the addon's sample, or `false` for no button in `SettingsTab`. |

---

## Windows, companions, drawers & pages

| Reason | What caused it | Fix |
| --- | --- | --- |
| `window` | `NewCompanionWindow` got invalid `host`, `options`, `title`, `width < 320`, `height < 120`, or non-boolean `scroll`/`status`; `NewWindow` got non-table `host`, blank `title`, or non-function `render`. | Provide valid host/options tables, nonempty `title`, valid dimensions, and a `render` function. |
| `controls` | `NewTitleControls` received a non-table `options`, non-boolean `quiet`, or no requested controls (invalid `more` returns `"more"`); or `NewWindow` / `NewCompanionWindow` received an invalid `controls` table (empty, contains `close`, or has invalid `settings`, `more`, `lock`, or `titles`). | Pass at least one valid control (`settings`, `lock`, or `more`, plus `close` on `NewTitleControls` only) and optional boolean `quiet` or table `titles`. |
| `lock` | `NewTitleControls` received an `options.lock` value that is not a table with `get` and `set` functions. | Pass `{get = fn, set = fn}` or omit `lock`. |
| `titles` | `NewTitleControls` received an `options.titles` value that is not a table. | Pass a table of tooltip strings `{close?, settings?, lock?, unlock?, more?}` or omit `titles`. |
| `decision` | `NewWindow` `host.decision` is neither `nil` nor boolean. | Pass `true`, `false`, or `nil`. |
| `minHeight` | `NewWindow` `host.minHeight` is not a number `>= 120`. | Omit `minHeight` (defaults to `270`) or pass a number `>= 120`. |
| `compactActions` | `NewCopyWindow` or `NewWindow` `compactActions` is neither `nil` nor boolean. | Pass `true`, `false`, or `nil`. |
| `action` | `NewActions` / `NewCompanionWindow` action entry failed `{id, title, run}` validation; `NewWindow` action entry lacked nonempty `title` or function `run`. | Give every action a nonempty `title`, function `run`, and unique `id` where required. |
| `actions` | `NewLogger.HandleCommand` received non-table `actions`; `NewActions`/`NewCompanionWindow` lacked `parent`, non-empty `actions`, or width `>= 96 * #actions - 8`; `NewWindow`/`NewNotificationPreview` got non-table or invalid `actions`; `NewInlineActions` lacked valid `parent`, `saveTitle`, `cancelTitle`, `save`, or `cancel`. | Pass a valid `actions` table with enough width and all required fields/callbacks. |
| `primary` | `NewWindow` action had non-boolean `primary` or more than one action set `primary = true`. | Set `primary = true` on at most one footer action. |
| `header` | `NewCompanionWindow` `headerHeight < 1`, or `NewDataTable.FocusHeader` called with an unknown/non-sortable column ID. | Pass `headerHeight >= 1`, and call `FocusHeader` only with a `sortable = true` column ID. |
| `detail` | `NewCompanionWindow` `detailHeight < 1`. | Omit `detailHeight` or pass a number `>= 1`. |
| `scrollStep` | `NewCompanionWindow` set `scrollStep` without `scroll = true` or with value `< 1`. | Set `scroll = true` and `scrollStep >= 1`. |
| `onClose` | `NewCompanionWindow` `options.onClose` is neither `nil` nor a function. | Pass a function or omit `onClose`. |
| `drawer` | `NewDrawer` lacked valid `parent`, `options`, nonempty `back`, or function `render`; `Open` got blank `title`, `nil` `id`, or hidden `parent`. | Pass valid constructor options and open only with non-nil `id`, nonempty `title`, and visible `parent`. |
| `back` | `NewSettingsWindow.Back()` called when no `Reveal` return callback is stacked. | Call `Back()` only after a `Reveal(..., restore)` call. |
| `tabs` | `NewCompanionWindow` `tabs` invalid, too narrow for `96 * #tabs - 8`, or missing `onTab`; `NewTabbedPage` got invalid `id`/`title`/`tabs`, `"profiles"` ID, non-function `scope`, or only one of `get`/`set`. | Provide valid unique tabs, enough width, `onTab` (companion), and paired `get`/`set` (tabbed page). |
| `tab` | `NewTabbedPage` tab entry lacked a `render` function or used a `"profiles"` ID/path. | Give every tab a `render` function and never route `"profiles"` through a tab. |
| `tabStyle` | `NewCollectionBrowser` or `NewControl` set `tabStyle` to a value other than `"underline"` (or on a non-`"tabs"` control). | Use `tabStyle = "underline"` only on `NewCollectionBrowser` or `NewControl({kind = "tabs"})`. |
| `providers` | `IntegrationPages` received blank `title`, non-table `providers`, invalid provider entries (`id`, `title`, `description`), or `options` without boolean `direct`. | Pass nonempty `title`, valid provider entries, and optional `{direct = boolean}`. |
| `heading` | `NewSectionHeading.Render` got `width < 24` or blank `text`. | Pass `width >= 24` and a nonempty string `text`. |
| `commands` | `NewCommandList` lacked `parent` or received non-table `entries`. | Pass a valid `parent` frame and an array of `{command, help}` pairs. |
| `command` | A `NewCommandList` entry was not a table with two nonempty strings `{v[1], v[2]}`. | Ensure every entry is `{commandText, helpText}` with nonempty strings. |

---

## Settings window, launchers & profiles

| Reason | What caused it | Fix |
| --- | --- | --- |
| `settings` | `NewSettings` lacked valid `parent`, `width >= 400`, or valid `pages` with `scope`; `NewCompanionWindow` `settings` lacked `{title, run}`; `NewTitleControls` received a non-function `options.settings`; `NewSettingsWindow` lacked valid `host`, `app`, `title`, or `pages`; `NewWindow` action had non-boolean `settings` or combined `settings = true` with `primary`/`emphasis`. | Supply valid required fields and do not combine `settings = true` with `primary` or `emphasis`. |
| `page` | `NewSettings.Select` got unknown page ID; `NewCompanionWindow` `onPage` not a function; `NewSettingsWindow` `NewSearch` restore failed to reopen origin page; `NewFormPage` got invalid `host`, `id`, `"profiles"` ID, `title`, empty/non-table `items`, or non-function `scope`. | Use valid registered page IDs and required `NewFormPage` fields (and never use `"profiles"` as a form page ID). |
| `pageOrder` | `NewSettings` `order` or `NewSettingsWindow` `pageOrder` was neither `nil` nor `"given"`. | Pass `"given"` or omit the option. |
| `home` | Default page ordering in `NewSettingsWindow` or `NewSettingsLauncher` did not include a page with `id = "home"` (first in launcher). | Add a `home` page first, or set `pageOrder = "given"`. |
| `addonTitle` | `NewSettingsWindow` resolved `addonTitle` (or Addon group label) to an invalid/blank string. | Pass a nonempty `addonTitle` string or omit it to use `"Addon"`. |
| `fallback` | `NewSettingsWindow` `host.fallback` is neither `nil` nor a function. | Pass a function or omit `fallback`. |
| `native` | `NewSettingsWindow` `host.native` is neither `nil` nor boolean. | Pass `true`, `false`, or `nil`. |
| `recovery` | `NewSettingsWindow` `host.recovery` is not a table or has invalid `message` (function), `retry` (nonempty string), or `report` (function). | Pass a valid `recovery` table or omit it. |
| `render` | A `NewSettingsWindow` page set `page.render` to a non-function. | Pass a `function(body, width, view, height)` or omit `render` in non-native mode. |
| `renderer` | Native `NewSettingsWindow` (`native = true`) received a page without `render` or with `legacy = true` (returns `nil, "renderer", page.id`). | Give every page a `render` function and remove `legacy = true` in native mode. |
| `personalProfiles` | `NewSettingsWindow` `host.personalProfiles` is neither `nil` nor boolean. | Pass `true`, `false`, or `nil`. |
| `profiles` | `NewSettingsRegistry` tried to resolve a `"profiles"` group/key; `ProfileDisplayName` received non-table `names`; `NewProfilesPage` lacked `host` with functions `read` and `apply`. | Manage Profiles exclusively via `NewProfilesPage({read = ..., apply = ...})` and pass a table or `nil` for `names`. |
| `name` | `ProfileDisplayName` received a blank or non-string `key`. | Pass a nonempty profile key string. |
| `targets` | A `NewSettingsWindow` page set `targets` on a `legacy` page or passed invalid target entries (`id`, `title`). | Only attach valid `targets` arrays to non-legacy pages. |
| `target` | `NewSettingsWindow` target definition had invalid `aliases`/`resolve`/`disabled`/`expand`/`path`, or `Reveal` got unknown page/target or missing `resolve`; `NewIconOverlay` received invalid `target` or drawing `parent`. | Provide valid `target` fields (including `resolve` on rendered pages) and a valid frame/region with `GetParent` for overlays. |
| `alias` | A `NewSettingsWindow` target's `aliases` array contained a blank or non-string entry. | Use nonempty strings for all `aliases`. |
| `search` | `NewSettingsWindow.NewSearch` received non-table `options` or non-function `options.unavailable`. | Pass a table (or `nil`) with an optional function `unavailable`. |
| `launcher` | `NewSettingsLauncher` lacked a valid `window` (`Open`, `HasPage`) or `options` (`app`, `title`, `action`, optional function `open`). | Pass a `NewSettingsWindow` controller and valid `app`, `title`, and `action` strings. |
| `categories` | `NewSettingsLauncher` `categories` failed entry validation or contained non-dense/extra keys; `NewCollectionBrowser` `source.categories` is not a table. | Pass a dense array of valid category tables. |
| `category` | `NewSettingsLauncher` category had invalid `key`/`action`, duplicate `key`, or `id` not in `window.HasPage` (returns `nil, "category", page.id`); `NewCollectionBrowser` category lacked valid `id`, `label`, or `rgb`; `RegisterNotices` or `Send` received a `category` that is not a string (or `nil`); `NoticeSettings.SetCategory` received a blank or non-string `category`. | Match category `id`s to existing window pages with unique keys, supply `{id, label, rgb}` for collection categories, or pass a nonempty string (or `nil` where optional) for notice `category`. |
| `publish` | `NewSettingsLauncher` failed while registering Blizzard Game Settings categories, or a previous publish threw after registering the root category. | Fall back to slash commands; do not retry after a partial publish. |
| `conflict` | `NewSettingsLauncher` re-registered `app` with a different window or category list; `NewSettingsRegistry` found another owner/getter already registered for `app`. | Reuse the exact same window/categories or options source, or use a distinct app name. |
| `unregistered app` | Non-native `NewSettingsWindow` had a non-rendered, non-legacy page whose `host.app` was not registered in `AceConfigRegistry-3.0`. | Register `host.app` before calling `NewSettingsWindow`, or use `native = true` with rendered pages. |

---

## Settings registry & AceConfig binding

| Reason | What caused it | Fix |
| --- | --- | --- |
| `app` | `NewSettingsRegistry` received a blank or non-string `app` name. | Pass a nonempty app name string. |
| `unregistered` | `NewSettingsRegistry` method targeted an `app` not registered through this registry (or `RegisterOptionsTable` left no getter). | Call `registry.Register(app, source)` first. |
| `options` | `NewSurfaceLook`, `NewCopyWindow`, `NewConfirmation`, `NewActionMenu`, `NewLoading`, `NewIconOverlay`, `FitWindow`, `NewSettings`, `SettingsTab`, or `NewLookSettings` received non-table `options` (or `NewCopyWindow` got non-nil `gui` / non-function `closed` in native mode); `NewSettingsRegistry` received invalid `source` or getter failed/returned a non-group table. | Pass a valid options table (and in native `NewCopyWindow`, pass `nil` for `gui`); return a `type = "group"` table from AceConfig getters. |
| `callback` | `NewSettingsRegistry.Subscribe`, `ObserveNotices`, or `RegisterMessages` `Listen`/`Answer` got a non-function `callback`, or `CommitIf` caught an error thrown by the AceConfig callback. | Pass a function for `callback` and fix exceptions inside AceConfig `get`/`set`/`func`/`validate` handlers. |
| `path` | Invalid key path in `NewSettingsWindow` (`page.path` / `target.path`), `NewSettingsRegistry.Resolve` (empty, non-dense, control chars, or non-group intermediate), `NewTabbedPage` (`tab.path`), or `NewFormPage` (`item.bind`). | Use a nonempty dense array of plain nonempty strings pointing through `"group"` nodes. |
| `ambiguous` | `NewSettingsRegistry.Resolve` found the same path key in more than one `option.plugins` table. | Disambiguate plugin option keys so each path key matches at most one plugin. |
| `missing` | `NewSettingsRegistry.Resolve` reached a missing/non-table node along `path`. | Verify every key in `path` exists in the current options tree. |
| `confirm` | `NewSettingsRegistry.Resolve` encountered a non-execute field option with `confirm` set (only `execute` options support `confirm`). | Remove `confirm` from non-execute AceConfig fields or handle confirmation in the host. |
| `handler` | `NewSettingsRegistry.Resolve` found a string method name (e.g., `get = "MyGetter"`) that does not resolve to a function on `option.handler`. | Set `handler` on the group/option and ensure the named method is a function. |
| `get` | `NewSettingsRegistry.Resolve` found a field option without a function `get`, or `NewLookSettings` or `NewSurfaceLook` received a `get` that is not a function. | Define a `get` function (or valid handler method) on the option or parent group, or pass a `get` function to `NewLookSettings`. |
| `set` | `NewSettingsRegistry.Resolve` found a field option without a function `set`, or `NewLookSettings` or `NewSurfaceLook` received a `set` that is not a function. | Define a `set` function (or valid handler method) on the option or parent group, or pass a `set` function to `NewLookSettings`. |
| `func` | `NewSettingsRegistry.Resolve` found an `execute` option without a function `func`. | Define a `func` function (or valid handler method) on the execute option. |
| `member` | `NewSettingsRegistry` `binding.Read` requested a non-readable key, or `Commit`/`CommitIf` requested a key other than `"set"`/`"func"` (or missing on the descriptor). | Read only supported AceConfig attributes and commit `"set"` for fields or `"func"` for execute options. |
| `choice` | `NewSettingsRegistry` commit for `select`/`multiselect` passed a key absent from `values` (or `values` was not a table). | Commit only keys present in the current `values` table. |
| `value` | `NewSettingsRegistry` commit received a value failing type or range checks (`boolean` for toggle/multiselect, `string` for input, in-bounds number for range, `0..1` channels for color); or `RegisterMessages` `Send`, `Share`, `Ask`, `AskAll`, or an `Answer` callback passed or returned non-plain data (functions, frames, metatables, table keys, loops, >8 table levels, or >1000 entries). | Convert and validate values to the option's expected Lua type and bounds, or pass only plain data within message limits. |
| `validate` | `NewSettingsRegistry` commit failed `option.pattern` or `option.validate` returned `false`/`nil`. | Fix the input or return a localized reason string from `option.validate`. |
| `registry` | `NewFormPage` had a `bind` item without valid `host.app` and `host.registry` (`Resolve` and `Subscribe` functions; returns `nil, "registry", i`). | Pass `app` and a `NewSettingsRegistry()` controller on `host`. |

---

## Forms, fields, controls & money

| Reason | What caused it | Fix |
| --- | --- | --- |
| `form` | `NewForm` lacked `parent` or received non-table `items`. | Pass a valid `parent` frame and an `items` array. |
| `formLayout` | `NewSettingsWindow` `host.formLayout` or `NewForm` `options` had invalid `headings` (not `"rule"`), `actions` (not `"flow"`), or `maxWidth` (`< 120`). | Omit invalid keys or use `headings = "rule"`, `actions = "flow"`, and `maxWidth >= 120`. |
| `field` | `NewFieldRow` (or entry `NewControl`) lacked valid `parent`, `options`, `get`/`set`, or (for `NewFieldRow`) nonempty `title`. | Pass `parent`, `get`, `set`, and nonempty `title` (on `NewFieldRow`). |
| `fieldKey` | `NewForm` or `NewFormPage` had a blank, duplicate, or disallowed `fieldKey` (cannot be set on `actions`, `heading`, or `description` items). | Give editable/custom items unique nonempty `fieldKey` strings. |
| `layout` | `NewSettingsWindow.Reveal` could not compute fallback scroll offset because a child lacked `TOPLEFT` anchoring to its parent; `NewFormPage` item had `layout` other than `"wrap"` or `"expand"` (returns `nil, "layout", i`). | Anchor custom scroll children with `TOPLEFT` and use `layout = "wrap"` or `"expand"`. |
| `item` | Invalid item entry: `NewToastStack.Render`/`NewToastQueue.Push` bad toast item; `NewItemCue.Bind` bad `{id, title, badge, actions?}`; `NewFormPage` non-table entry in `items` (returns `nil, "item", i`). | Pass valid item tables matching the component's required fields. |
| `multi` | `NewFormPage` direct `kind = "multi"` item lacked valid `choices`, nonempty `title`, or `get`/`set` functions (returns `nil, "multi", i`). | Supply `title`, nonempty `choices`, `get`, and `set` on direct multi-select items. |
| `binding` | `NewControl` (non-command selection kind) or `NewScrollbar` lacked valid `parent`/`get`/`set`; `NewFormPage` `bind` item used a `"profiles"` path, non-function `target`, or conflicted with `create`/`actions`/`get`/`set`/`heading`/`description`/`scope` (returns `nil, "binding", i`). | Provide `get` and `set` for bound controls, and remove direct-mode keys from `NewFormPage` `bind` items. |
| `control` | `NewControl` lacked `parent` or received non-table `options`. | Pass a valid `parent` frame and `options` table. |
| `kind` | Invalid `kind` in `NewCopyWindow.Show` (must be `"diagnostics"`, `"export"`, or `"quick"`), `NewFieldRow`, `NewControl`, or `NewChart` (`"bars"`, `"line"`, `"spark"`). | Pass one of the documented `kind` strings for that API. |
| `look` | `NewFieldRow` (or entry `NewControl`) `kind = "check"` received a `look` value other than `"box"`, `"switch"`, or `nil`; or `NewThemes` received a non-function `look`, or `Migrate`, `SetLook`, or `Join` ran without a look table. | Pass `"box"`, `"switch"`, or `nil` for check controls, or provide a `look` function returning a look table for `NewThemes`. |
| `choices` | Missing or invalid `choices`/`entries` array (must be nonempty with unique `id` and nonempty `title`, plus `description` for `NewChoices`) in `NewChoices`, `NewFieldRow`, or `NewControl`. | Pass a nonempty dense array of entries with unique nonempty `id` and `title`. |
| `cards` | `NewChoiceCards` got invalid `options` (`action` not boolean, or `action = true` with `multiple`), missing `parent`/`read`/`choose`, or bad `entries`; `NewSettingsWindow` `page.cards` failed `{id, title, description}` validation. | Pass valid `{id, title, description}` cards and do not combine `multiple = true` with `options.action = true`. |
| `compact` | `NewFieldRow` (or entry `NewControl`) `options.compact` is neither `nil` nor boolean. | Pass `true`, `false`, or `nil`. |
| `escape` | `NewFieldRow` (or entry `NewControl`) `options.escape` is neither `nil` nor a function. | Pass a function or omit `escape`. |
| `enter` | `NewFieldRow` (or entry `NewControl`) `options.enter` is not a function or was passed on a `kind` other than `nil`/`"text"`. | Only pass a function `enter` on text fields. |
| `range` | `NewFieldRow` (or entry `NewControl`) `kind = "range"` lacked numeric `min`/`max` with `max > min` or `step >= 0.000001`; `ChartLayout` produced a non-finite `high - low` span. | Ensure `min < max`, `step >= 0.000001`, and finite chart values whose span does not overflow. |
| `picker` | `NewFieldRow` (or entry `NewControl`) `kind = "color"` lacked `pick = true` or a `pick` function; `PickColor` got an invalid `original` RGB, non-function `accept`, or an unavailable `ColorPickerFrame`. | Pass `pick = true` (native `PickColor`) or a custom `function(rgb, accept)`, and pass a valid `{r, g, b}` and `accept` function to `PickColor`. |
| `align` | `NewControl` set `align` on a non-trigger kind or to a value other than `"left"`, `"right"`, or `"center"`. | Only pass `"left"`, `"right"`, or `"center"` on `button`, `dropdown`, or `multi`. |
| `indicator` | `NewControl` set `indicator` on a non-trigger kind or to a non-boolean value. | Only pass a boolean `indicator` on `button`, `dropdown`, or `multi`. |
| `minWidth` | `NewControl` `options.minWidth` is not a number `>= 24`. | Omit `minWidth` (defaults to `94`) or pass a number `>= 24`. |
| `run` | `NewControl` command kind (`"button"`, `"icon"`, `"row"`) lacked a function `options.run`. | Provide a `run` callback function. |
| `icon` | `NewControl({kind = "icon"})` omitted `options.icon`. | Pass a texture path or file ID in `options.icon`. |
| `title` | `FormatChatLine` received an invalid `title` (blank, control chars, or brackets); `NewControl.SetText` got blank text; `NewGlyphButton.SetGlyph` got a blank or non-string `title`; `NewList.Render` row had non-string `title`. | Pass a nonempty string (and no control chars or `[`/`]` for `FormatChatLine`). |
| `step` | `NewTutorial` step lacked valid unique `id`, `target` with `GetPoint`, valid `side`, nonempty `title`/`text`, or boolean `action`; `NewControl({kind = "stepper"})` had `step < 0.000001`. | Fix the invalid tutorial step fields or pass `step >= 0.000001` on steppers. |
| `amount` | `MoneyParts` received a value that is not a whole integer in `[0, 9007199254740991]`. | Pass an exact nonnegative integer copper count. |
| `gold` | `MoneyCopper` received invalid `gold` (not a whole integer `>= 0`) or the combined copper total exceeded `9007199254740991`. | Pass a whole nonnegative gold integer that keeps total copper within exact integer bounds. |
| `silver` | `MoneyCopper` received `silver` outside integers `0..99`. | Pass an integer from `0` to `99`. |
| `copper` | `MoneyCopper` received `copper` outside integers `0..99`. | Pass an integer from `0` to `99`. |

---

## Lists, tables, trackers & collections

| Reason | What caused it | Fix |
| --- | --- | --- |
| `tracker` | `NewTracker` lacked `parent`, table `options`, or function `options.items`. | Pass a valid `parent` frame and `options` with an `items` function. |
| `expandIcon` | `NewTracker` `options.expandIcon` was not `"plain"`, `"box"`, `"chevron"`, `"folder"`, or `nil`. | Use one of the four supported icon styles or omit it (defaults to `"box"`). |
| `drag` | `NewTracker` provided only one of `onDragStart` and `onDragStop`. | Provide both `onDragStart` and `onDragStop` functions, or omit both. |
| `fit` | `NewTracker` `options.fit` is neither `nil` nor boolean. | Pass `true`, `false`, or `nil`. |
| `row` | `NewTracker` had `rowHeight < 16` or non-function `secondary`; `NewList.Render` had invalid built-in/navigation row fields (blank `title`, bad `detail`/`extra`/`trailing`/`icon`/`tip`, or disallowed `icon`/`extra`/`trailing` in `navigation = true`). | Use `rowHeight >= 16`, function `secondary`, and valid row fields for the chosen list mode. |
| `searchDelay` | `NewCollectionBrowser`, `NewTracker`, or search `NewControl` received a negative or non-numeric `searchDelay`. | Pass a number `>= 0` (seconds) or omit `searchDelay`. |
| `list` | `NewList` lacked valid `parent`/`options`, had non-function `measure`, set `bind` without `measure` (or non-function `bind`), or combined `navigation = true` with `measure` (or non-boolean `navigation`). | Pair `bind` with `measure`, and do not combine `navigation = true` with `measure`. |
| `data` | `NewDataTable.Render` or `NewList.Render` received non-table `data` (or non-table `total` in `NewDataTable`). | Pass a table array for `data` and a table (or `nil`) for `total`. |
| `id` | `Invalidate` received an invalid row ID; `NewDataTable.Render`/`NewList.Render` found a row with missing, invalid, or duplicate `id`; `NewList.Reveal` did not find `id` in the rendered list; `RegisterNotices`, `ObserveNotices`, `NoticeSettings`, or `NewThemes` received a blank or non-string `id`; or `RegisterMessages` received a blank, non-string, or `"*"` `id`. | Pass a unique nonempty string `id` (never `"*"` for `RegisterMessages`, or finite number for list/table rows), and reveal only rendered IDs. |
| `alternating` | `NewDataTable` or `NewList` `options.alternating` is neither `nil` nor boolean. | Pass `true`, `false`, or `nil`. |
| `columns` | `NewDataTable` lacked `parent`, table `options`, or nonempty valid `options.columns` (`id`, `title`). | Pass a nonempty `columns` array with unique `id` and nonempty `title`. |
| `rowSeparator` | `NewDataTable` `options.rowSeparator` is neither `nil` nor boolean. | Pass `true`, `false`, or `nil`. |
| `weight` | A `NewDataTable` column had `weight < 0.01` (or non-numeric). | Omit `weight` (defaults to `1`) or pass a number `>= 0.01`. |
| `sort` | `NewDataTable` had a `sortable = true` column without both `sort` and `sorted` functions, or `sorted()` returned an unknown/non-sortable column ID or direction other than `"asc"`/`"desc"`. | Supply both `sort` and `sorted`, and return `nil, nil` or a sortable column ID with `"asc"` or `"desc"`. |
| `collection` | `NewCollectionBrowser` lacked valid `parent`, table `source`, function `groups`, or function `detail`. | Pass `parent` and a `source` table with `groups` and `detail` functions. |
| `marks` | `NewCollectionBrowser` had `#categories > 0` without both `getMark` and `setMark` functions. | Provide both `getMark` and `setMark` when `categories` is nonempty. |
| `itemDrop` | `NewItemCue` or search `NewControl` `options.itemDrop` lacked `eligible` and `accept` functions, or had invalid `cursor` (function) or `label` (nonempty string). | Supply `{eligible = fn, accept = fn}` with optional function `cursor` and nonempty `label`. |

---

## Charts, cards, progress & status

| Reason | What caused it | Fix |
| --- | --- | --- |
| `chart` | `ChartLayout` got `width < 1`, `height < 1`, or invalid `rows`/`series`; `NewChart` lacked valid `parent`, `options`, or nonempty `series`. | Pass valid positive dimensions, nonempty `series`, and rows with unique IDs and numeric `values`. |
| `series` | `SampleSeries` got `limit < 4` (or non-integer) or invalid `rows`/`key`; `NewSummaryCard` failed to create its embedded sparkline (invalid `id`, `title`, or `color`). | Pass integer `limit >= 4` and valid series/card `id`, `title`, and `color`. |
| `time` | `SampleSeries` or `ChartLayout` found `time` set on only some rows, non-increasing timestamps (`rows[i].time <= rows[i-1].time`), or overflowed X coordinate math. | Supply strictly increasing finite `time` values on either all rows or none. |
| `guides` | `ChartLayout` (or `NewChart.Render`) received a non-table `guides` argument. | Pass a table `{reference?, zone?, color?}` or `nil`. |
| `selected` | `NewChart` `options.selected` is neither `nil` nor a function. | Pass a function returning the selected row ID, or omit `selected`. |
| `inspectGap` | `NewChart` `options.inspectGap` is neither `nil` nor a function. | Pass a `function(id, row)` or omit `inspectGap`. |
| `card` | `NewSummaryCard` lacked valid `parent`, table `options`, or function `options.select`. | Pass `parent` and `options` with a `select` function. |
| `summary` | `NewSummaryCard.Render` received `width < 120` or blank `text`. | Pass `width >= 120` and nonempty primary `text`. |
| `progress` | `NewProgress.Update` (or `Render`) called before `Render` set a width, or received blank `text`, non-finite `current`, or non-finite `total`. | Call `Render` first and pass nonempty `text` with finite numbers (or `nil` for `total`). |
| `segments` | `NewProgress.RenderSegments` got blank `text`, empty/non-table `segments`, `#segments * 3 > width`, invalid segment `{base, parts, tip?}`, invalid part `{fraction, color}`, or part fractions summing `> 1`. | Pass nonempty `segments` fitting `width`, valid RGB colors, and part fractions in `0..1` summing `<= 1`. |
| `status` | `NewStatus.Render` got unknown `kind` (not `"info"`, `"warning"`, `"error"`, `"success"`), blank `prefix`/`text`, or `caption` without function `callback`. | Use a valid tone, nonempty strings, and pass `callback` whenever `caption` is set. |

---

## Decisions, alerts, menus & tutorials

| Reason | What caused it | Fix |
| --- | --- | --- |
| `request` | `NewConfirmation.Open` received non-table `request`, missing `confirm` function, or non-function `cancel`/`canConfirm`. | Pass a request table with function `confirm` and optional functions `cancel` and `canConfirm`. |
| `queue` | `NewToastQueue` failed underlying `NewToastStack` creation or received invalid `options` (`duration < 0.01`, negative/non-integer `limit`, or negative `fade`/`glide`). | Pass valid stack arguments, `duration >= 0.01`, integer `limit >= 0`, and nonnegative `fade`/`glide`. |
| `stack` | `NewToastStack` lacked `parent`, `width >= 120`, or integer `capacity >= 1`; `Render` got non-table `items`, `#items > capacity`, or opacities outside `0..1`. | Respect capacity/width bounds and pass opacities in `[0, 1]`. |
| `sound` | `NewSoundPicker` lacked valid `parent`/`get`/`set`, function `play`, optional function `reflow`, or valid `channels` entries. | Pass `parent`, `get`, `set`, `play`, and valid optional `reflow`/`channels`. |
| `notifications` | `NewNotificationPreview` lacked valid `parent`/`get`/`set`, valid `samples` (toast items), valid `sounds`, function `play`/`preview`, or valid optional `showAudio`, `previewWidth >= 120`, `previewTitle`, `reflow`, `channels`, or `appearance`. | Verify all required options and that every sample satisfies toast item rules. |
| `menu` | `NewActionMenu.Open` got missing/hidden `anchor`, invalid `entries`, non-function `callback`, `width < 1`, or non-boolean `keepOpen`. | Open against a visible `anchor` with nonempty `{id, title}` entries and a callback function. |
| `section` | A `NewActionMenu` entry set `item.section` to a blank or non-string value. | Pass a nonempty string for `section` or omit it. |
| `restore` | `NewActionMenu.Open` received a non-function `restore` argument. | Pass a function or omit `restore`. |
| `tutorial` | `NewTutorial` lacked `parent`, `width >= 300`, nonempty `steps`, table `strings`, or optional functions `onStep`/`onClose`. | Supply valid `parent`, `width >= 300`, nonempty `steps`, `strings`, and optional callbacks. |
| `appearance` | `NewAppearanceEditor` lacked valid `parent`/`get`/`set`, valid `previewTitle`/`fields`/`preview`, `pick` (when `fields.color ~= false`), or `resetPosition` (function or `false`). | Pass required callbacks, `pick` (or `fields.color = false`), and `resetPosition` (or `false`). |
| `temporary` | `RegisterNotices` or `Send` received a non-boolean `temporary` value, a keyed repeat changed `temporary`, or `NoticeSettings.SetAddon` passed `detached = true` for a temporary source. | Pass `true`, `false`, or `nil` for `temporary`, keep the same flag on repeats with the same `key`, and do not detach a temporary source. |
| `private` | `RegisterNotices` or `Send` received a non-boolean `private` value, or a keyed repeat changed the `private` flag. | Pass `true`, `false`, or `nil` for `private`, and keep the same flag on repeats with the same `key`. |
| `type` | `RegisterNotices` `Send` got a blank or non-string `type`, or a keyed repeat used a different `type`. | Pass a nonempty string `type` and keep the same `type` for repeats with the same `key`. |
| `scope` | `RegisterNotices`, `SetScope`, `CopyScope`, or `ForgetScope` received a blank or non-string scope (or `CopyScope` received `nil`). | Pass a nonempty string scope (or `nil` for `"default"` in `RegisterNotices`/`SetScope`, or the active scope in `ForgetScope`). |
| `display` | `NoticeSettings.SetDisplay` received a blank or non-string `displayId`, or `NoticeSettings.Move` targeted a blank, non-string, or nonexistent `displayId`. | Pass a nonempty string `displayId` (and create the display with `SetDisplay` before calling `Move`). |
| `fields` | `NoticeSettings` `SetLook`, `SetDisplay`, `SetCategory`, or `SetAddon`, `NewThemes` `SetLook` or `Migrate`, or `NewLookSettings` received a `fields` argument that is not a table (or `nil` for `SetLook`, `SetAddon`, or `NewThemes` `Migrate`). | Pass a table of fields (or `nil` only to remove a display or clear a category). |
| `place` | `RegisterNotices` `Migrate(old)` received a non-`nil` `old` value that is not a table. | Pass `nil` when not moved or locked, or `{point, x, y, locked?}` from `CapturePosition(frame, UIParent, "TOP")`. |
| `point` | `NoticeSettings.SetAddon` received incomplete `point`, `x`, `y` values (neither all three values nor all three `false`); or `RegisterNotices` `Migrate` or `NoticeSettings` `SetLook`, `SetDisplay`, or `SetAddon` received an invalid anchor `point`. | Pass all three of `point`, `x`, `y` with a valid anchor point (or all three `false` in `SetAddon` for a new free place). |
| `topic` | `RegisterMessages` `Send`, `Share`, `Read`, `Listen`, `Answer`, `Ask`, or `AskAll` received a blank or non-string `topic`. | Pass a nonempty string `topic`. |
| `from` | `RegisterMessages` `Read`, `Listen`, or `Ask` received a blank or non-string `from`. | Pass a nonempty addon `id` string (or `"*"` in `Listen`). |

---

## Items, overlays & tooltips

| Reason | What caused it | Fix |
| --- | --- | --- |
| `cue` | `NewItemCue` lacked `parent` or received non-table `options`. | Pass a valid `parent` frame and `options` table. |
| `decoration` | `NewItemCue.Bind` (with `overlay`) lacked valid `icon` or valid `overlay` decoration; `NewIconOverlay.Update` received an invalid decoration table (`color`, `opacity`, `blend`, `badge`). | Provide valid `color = {r, g, b}`, `opacity` in `0..1`, optional `blend` (`"BLEND"`/`"ADD"`/`"MOD"`), nonempty `badge`, and `icon` on `NewItemCue`. |
| `layer` | `NewIconOverlay` received invalid `tintLayer` (not `"BACKGROUND"`, `"BORDER"`, `"ARTWORK"`, `"OVERLAY"`) or `tintSublevel` (not an integer in `-8..7`). | Use a valid draw layer and integer sublevel from `-8` to `7`. |
| `provider` | `NewTooltipSections.Register` received blank `owner`/`id`, non-function `provide`, or non-finite `priority`. | Pass nonempty `owner` and `id`, finite numeric `priority`, and function `provide`. |
| `tooltip` | `NewTooltipSections.Attach` got a `tip` without `HookScript`, or `ItemTooltips.AttachWithShift` got a `tip` without `IsShown`. | Pass a valid tooltip frame such as `GameTooltip` or a comparison tooltip. |
| `redraw` | `ItemTooltips.AttachWithShift` received a `redraw` that is not a function. | Pass a function or omit `redraw`. |

---

## Diagnostics, copy, multiline, chat & logging

| Reason | What caused it | Fix |
| --- | --- | --- |
| `about` | `NewAbout` lacked `parent`, `width >= 180`, table `strings`, or valid `pins`. | Pass valid `parent`, `width >= 180`, valid `pins`, and a `strings` table. |
| `copy` | `NewAbout` or `NewFeaturePage` set only one of `strings.copyTitle` and `strings.onCopy`, or passed invalid values for them (or set them without `pins`). | Provide both nonempty `copyTitle` and function `onCopy` together with `pins`, or omit both. |
| `pins` | `LibraryVersions` (or `VersionReport`) received a non-table or empty `pins` array. | Pass a nonempty array of pin tables. |
| `pin` | A `LibraryVersions` pin lacked unique whitespace-free `major`, integer `minor >= 0`, valid 40-hex `revision`, or valid 64-hex `sha256`. | Fix the malformed pin entry in `Versions.lua`. |
| `features` | `LibraryVersions` `pin.features` was not a table; `NewFeaturePage` `entries` was invalid (empty is only allowed with compact About+Copy). | Pass a table for `pin.features` and valid `{id, title, description}` entries for `NewFeaturePage`. |
| `feature` | A `LibraryVersions` feature lacked unique `id` matching `^[%w_-]+$`, nonempty `method`, or `minimum >= 0`. | Fix the feature descriptor fields in the pin table. |
| `selectTitle` | Native `NewCopyWindow` received a blank or non-string `options.selectTitle`. | Pass a nonempty string or omit `selectTitle`. |
| `content` | `NewCopyWindow.Show` got blank `title`/`hint`, non-string or NUL-containing `text`, or line breaks (`\r`/`\n`) in `kind = "quick"`. | Pass nonempty `title`/`hint`, NUL-free `text`, and use `"diagnostics"`/`"export"` for multi-line text. |
| `multiline` | `NewMultiline` lacked `parent` or received non-table `options`. | Pass a valid `parent` frame and `options` table. |
| `history` | `NewMultiline` (not `mode = "paste"`) did not set `mode = "history"` with a function `get`. | Pass `mode = "history"` and a `get` function. |
| `paste` | `NewMultiline({mode = "paste"})` lacked integer `maxBytes >= 1`, functions `validate`/`commit`, or nonempty strings `submitTitle`, `cancelTitle`, `limitReason`, `invalidReason`. | Provide all required paste-mode options. |
| `alpha` | `NewMultiline.Refresh` got a `textAlpha()` value outside `0..1`. | Return a number in `[0, 1]` from `textAlpha()`. |
| `text` | `PlainText` got a value that is not a string; `FormatChatLine` got a non-string/non-link argument or control characters in text; `NewMultiline.Refresh` (history) or `SetDraft` (paste) got non-string/NUL text or text rejected by the EditBox; `NewLoading` or `NewLoading.Open` got a blank or non-string `text`. | Pass clean strings without control characters (chat), NUL bytes (multiline), or blank/non-string text (`NewLoading`). |
| `invalid` | `NewMultiline.Submit` called while busy, validating, hidden, covered, or with a draft that failed `validate()`. | Submit only when the editor is visible and the current draft passes `validate()`. |
| `commit` | `NewMultiline.Submit` failed because `options.commit(draft)` threw or returned `false`. | Fix the error in `commit` or let the player revise the draft. |
| `link` | `FormatChatLine` `{link = ...}` was not a valid control-char-free WoW hyperlink (`|Htype:data|h[label]|h`, optional `|cAARRGGBB...|r`). | Pass a genuine WoW hyperlink string inside `{link = ...}`. |
| `empty` | `FormatChatLine` had no visible non-whitespace text or links after `title`; `NewGuide` `StartBack` has no recorded outdoor path, or the player is within 20 yards of its start. | Include at least one visible string or link argument; for `NewGuide`, record an outdoor path first or treat `"empty"` as no path yet. |
| `addon` | `NewLogger` lacked table `host` or had invalid `host.addon` (blank, control chars, `[`, `]`, or `|`); `NoticeSettings` `SetAddon`, `MoveAddon`, or `SampleAddon` received a blank, non-string, or unregistered `sourceId`; `NewThemes` received a blank or non-string `addon` option. | Pass a plain nonempty addon name without brackets, pipes, or control characters (`NewLogger`), a currently registered notice source ID (`NoticeSettings`), or a nonempty string `addon` (`NewThemes`). |
| `entries` | `NewLogger` lacked table/function `host.entries`, or `host.entries()` did not return a table during `Entries`/`Count`/`Lines`/`update`/`SetDebug`. | Provide a mutable table or a getter that always returns one. |
| `entry` | `NewLogger.Lines` encountered an entry that was neither a string nor a table with string `msg`. | Store only logger-produced entries in `host.entries`. |
| `level` | `NewLogger` constructor, `SetLevel`, or `Log` received an unrecognized level (or `"OFF"` on a write). | Use `"TRACE"`, `"DEBUG"`, `"INFO"`, `"WARN"`, `"ERROR"`, `"FATAL"`, or `"OFF"` (for threshold only). |
| `limit` | `NewLogger` `host.limit`, `Lines(n)`, `GetLimit`, or `SetLimit(n)` received a non-integer or `< 1` value (or `SetLimit` called when `host.limit` is a function). | Pass an integer `>= 1` (or `0`/`nil` to `Lines` for all), and do not call `SetLimit` with a function-backed limit. |
| `debug` | `NewLogger` set `host.setDebug` without a function `host.debug` (or `host.debug` was neither boolean nor function). | Pair `setDebug` with a `debug` getter function. |
| `setDebug` | `NewLogger.SetDebug` got a non-boolean, was called on a function-bound `debug` without `setDebug`, or `host.setDebug` threw / did not update `host.debug()`. | Pass a boolean and ensure `host.setDebug(on)` updates the value returned by `host.debug()`. |
| `area` | `NewLogger` write received a blank `area` or one containing control chars, `[`, `]`, or `|`. | Pass a plain nonempty area label. |
| `message` | `NewLogger` write received a non-string, blank, or control-character-containing message. | Pass a single-line nonempty message string without control characters. |
| `timestamp` | `NewLogger` `host.timestamp()` did not return a valid `"HH:MM:SS"` string (`00:00:00`–`23:59:59`). | Return `"HH:MM:SS"` in 24-hour format or omit `timestamp`. |
| `clock` | `NewLogger` `host.clock()` did not return a finite nonnegative number. | Return a finite number `>= 0` (e.g., `GetTime` or `time`). |
| `usage` | `NewLogger.HandleCommand` received a non-string, control chars, or a command other than `"log"`, `"log clear"`, `"debug on"`, `"debug off"`. | Pass only supported subcommands or print your addon's slash usage on `"usage"`. |
| `show` | `NewLogger.HandleCommand("log", actions)` lacked a function `actions.show`. | Supply `actions.show = function(log) ... end`. |
| `confirmClear` | `NewLogger.HandleCommand("log clear", actions)` lacked a function `actions.confirmClear`. | Supply `actions.confirmClear = function(confirm, cancel) ... end`. |

---

## Guides

| Reason | What caused it | Fix |
| --- | --- | --- |
| `points` | `NewGuide` `Start` received no list of points, or a point with a bad `map`, `x`, `y`, `title`, `detail` or `kind`. The third value is the number of that point. | Pass at least one `{map, x, y}` with coordinates from `0` to `1`. |
| `map` | `NewGuide` received a place on a map that has no world position in this client. The third value is the number of that entry. | Use the map ID of a zone, a city or a continent. |
| `character` | `NewGuide` received a `character` that is neither a table nor a function. | Pass a saved table of this character or omit it. |
| `changed` | `NewGuide` received a `changed` that is not a function. | Pass a function or omit it. |
| `reducedMotion` | `NewGuide` received a `reducedMotion` that is not a function. | Pass a function that returns a boolean or omit it. |
| `mapScale` | `NewGuide` received a `mapScale` that is not a number from `0.5` to `2`, or a table with such a number for `world` or `minimap`. | Pass a number, a table `{world?, minimap?}` or omit it. |
| `notes` | `NewGuide` `SetNotes` received a list that is not a table, or a note with an unknown `kind` or a bad or missing field. The third value is the number of that note. | Check the fields of that `kind`. |
