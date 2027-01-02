---
name: ltt-addon-quickstart
description: Build, integrate, audit or recommend LibThatThat (LTT) widgets for a World of Warcraft addon on Classic Era and WoW Forever. Use for new addons, migrating custom or Ace UI, styling panels, handling errors, or checking a library pin.
---

# LibThatThat quickstart

Follow these steps in order. All guides target **LibThatThat-1.0 minor 22 (`v1.0.22`)**.

1. **Pick the task.** Read [player-tasks.md](references/player-tasks.md) to match each player goal to the smallest public widget and audit an existing addon before changing it.
2. **Copy a recipe.** Start from [recipes.md](references/recipes.md) for settings, confirmations, custom form widgets, trackers, themed panels, or themed windows, follow [guide-integration.md](references/guide-integration.md) for route guidance, or generate a full project with [first-addon.md](references/first-addon.md).
3. **Look up exact options.** Check the page in `references/api/` before writing calls:
   - [windows-and-navigation.md](references/api/windows-and-navigation.md) — `NewSettingsWindow`, `NewSettingsLauncher`, `NewWindow`, `NewCompanionWindow`, `NewDrawer`, `NewPanel`, `SetOnePiece`, `NewCloseButton`, `NewGlyph`, `NewGlyphButton`, `NewTitleControls`, `NewActions`, `NewFeaturePage`, `IntegrationPages`, `NewSettings`
   - [settings-and-forms.md](references/api/settings-and-forms.md) — `NewFormPage`, `NewForm`, `NewFieldRow`, `NewControl`, `NewChoiceCards`, `NewChoices`, `NewSettingsRegistry`, `NewProfilesPage`, `ProfileOptions`, `ProfileDisplayName`, `MoneyParts`, `MoneyCopper`, `NewTabbedPage`, `NewCommandList`, `NewSectionHeading`, `NewInlineActions`
   - [lists-and-collections.md](references/api/lists-and-collections.md) — `NewTracker`, `NewList`, `NewDataTable`, `NewCollectionBrowser`, `NewCollectionPage`, `NewScrollArea`, `NewScrollbar`
   - [charts-and-status.md](references/api/charts-and-status.md) — `NewChart`, `ChartLayout`, `SampleSeries`, `NewSummaryCard`, `NewProgress`, `NewLoading`, `NewStatus`
   - [decisions-and-alerts.md](references/api/decisions-and-alerts.md) — `NewConfirmation`, `NewToastQueue`, `RegisterNotices`, `ObserveNotices`, `NoticeSettings`, `RegisterMessages`, `NewToastStack`, `NewSoundPicker`, `NewNotificationPreview`, `NewActionMenu`, `NewTutorial`
   - [items-surface-and-move.md](references/api/items-surface-and-move.md) — `NewIconOverlay`, `NewItemCue`, `ItemTooltips`, `NewTooltipSections`, `ItemTooltips.AttachWithShift`, `ApplySurface`, `NewMove`, `CapturePosition`, `FitPosition`, `WindowSize`, `FitWindow`, `NewAppearanceEditor`, `NewSurfaceLook`, `NewLookSettings`, `PickColor`, `NewThemes`, `SetStyle`, `ReadableColor`, `RoleColor`, `SetButtonStyle`, `NewGuide`
   - [diagnostics-and-comms.md](references/api/diagnostics-and-comms.md) — `NewCopyWindow`, `NewMultiline`, `NewLogger`, `FormatChatLine`, `PlainText`, `NewAbout`, `LibraryVersions`, `VersionReport`
4. **Match the addon's style.** Use [styling.md](references/styling.md) for supported tints, opacity, button palettes, and host-painted frame composition.
5. **Handle `nil, reason`.** Check [errors.md](references/errors.md) for return reasons and safe fallbacks.
6. **Test on both simulated clients.** Run focused offline tests on Classic Era and WoW Forever before packaging or playtesting.

Read `LibThatThat-1.0.lua` only when these pages have no answer, and tell the user which page was missing it.

## Hard rules

- Resolve through `ns.LTTProvider(minMinor, ...)` at use time, checking both the minimum minor and every required method.
- Never touch private child regions or pooled frames.
- The addon keeps data, SavedVariables, eligibility, localization, transactions, and protected actions.
- Use `NewProfilesPage` for profile management; never render Profiles with Ace, a custom page, or a legacy fallback.
- Ask before writing files if only advice was requested.
- Ask before publishing issues, pushing, tagging, releasing, or installing to game folders.
- For a visual change the owner has not already specified, adapt [assets/review.html](assets/review.html) with fictional data, open it in a browser, and get explicit approval before implementing Lua.

## Verification and playtests

- Run focused CheckThat offline checks on both simulated clients with `--confidence`. Confirm the intended cases ran.
- After direct checks pass, use CT Visual in a browser on Era and Forever even at HIGH confidence. Verify the affected interaction and layout. Report native checks separately.
- Once direct and browser checks pass, prepare the exact candidate for playtesting. With authorization, back up affected addon folders, preserve SavedVariables, install on both clients, verify installed files against the candidate, and give the owner the version, backup locations, and focused test steps.
- Open player-facing PRs after owner playtest approval. Count the host project's CI checks once. Rejoin active jobs and run only missing or independently required checks. Record results and get separate merge approval.
