# Visual roles and keyboard review

[Contract UX-9](UX-CONTRACT.md#ux-9--readability-and-input) · [Issue #59](https://github.com/NullStatBonus/wow-libthatthat/issues/59) · [Working samples](ux-review.html)

| Role | Starting point in the client | Keep visible |
| --- | --- | --- |
| Task heading | GameFontNormalLarge | Item, quantity and exact decision price, or the protection reason |
| Body | GameFontHighlight | Consequence and next step in one complete localized phrase |
| Supporting detail | GameFontHighlightSmall | Scope, freshness, unit or basis. Move secondary details behind an explicit button when needed. |
| Warning | GameFontNormal with plain words | Protection before price. “Leveling” is a category, “Save your gold” is a verdict, “Low ammo” is a warning. |
| Action | Native button with a visible focus indicator | Keep Cancel or Close reachable while the body scrolls. Focus the safe exit on a question. Separate a lasting exception from a one-time choice. |

Start on a 4-unit grid with 8 units inside compact rows, 12 inside a panel and 16 between sections. Compare a 280 × 40 notice with a 320-wide decision. Expand for content and measured font height. Keep native controls, user colors, original links and counts. Pass distinct background, text and icon settings to `ApplySurface`. A zero background removes fill and edges unless the owner explicitly supplies an independent edge level on minor 17. Check the player’s chosen colors over the actual scene. Browser fixtures use system fonts and synthetic scenes.

## Design contract

[design-contract.json](design-contract.json) names every color, font and texture the library paints, plus the main sizes. Each role entry has a name, a group and the LTT Classic default. `data` lists fixed values that a theme never sets. A theme can set a whole group or one role, such as `table.row.selected`. Color groups include `surface`, `muted`, `currency` (coins) and `progress` (work under way). Font groups include `glyph` (characters used as button icons). From minor 20, addons can set these roles and groups with a style via `SetStyle` or a constructor `style` option, and offer a theme picker with `NewThemes` that changes window colors live.

The contract status is `frozen`. Roles, groups and values are permanent from minor 19. We can only add. `tests/test_design.py` fails when the library paints something without a role. `site` is the widget family that the inventory reports, which can differ from the element name when a shared helper draws it.

Sizes follow the font and scale of the client. Font roles name the game font object, so a theme changes the object and not a point size. Layout offsets inside an element are not part of the contract.

Button roles use meaning names: `command.standard` is `"steel"`, `command.prominent` is `"gold"` and `command.subtle` is `"outline"`. The public `buttonStyle` option keeps `"steel"`, `"gold"` and `"outline"`.

## LTT Classic

This is the appearance baseline for [#89](https://github.com/NullStatBonus/wow-libthatthat/issues/89), measured against [minor 16](../tests/fixtures/minor16.lua). The name identifies the reference look. It is the default look when an addon sets no style or a player picks LTT Classic. [Compare the controls](foundation/style.html) with the same data in three layouts. [Button variants](BUTTONS.md) and the new secondary emphasis are separate choices.

| Role or state | Reference treatment | What must survive a restyle |
| --- | --- | --- |
| Surface | RGB .055/.059/.067, one-unit .53/.41/.24 rim at .85 alpha, .55/.41/.21 rule at .60 | Fill and accent follow background. Edge defaults to background and accepts a separate level. Check zero over both bright and dark scenery. |
| Heading and body | GameFontNormalLarge, GameFontHighlight, cream 1/.94/.81 and gold .96/.76/.39 | Whole localized phrases, quantity, unit, source and scope. Measure again after scaling. |
| Secondary and icon | GameFontHighlightSmall, GameFontNormalSmall, GameFontDisableSmall for placeholders | Scale once. Keep text and icon alpha independent. Preserve host media, counts and non-color cues. |
| Command | Raised Steel, Gold Outline or Burnished Gold. Steel top .28/.32/.38, bottom .11/.14/.18, rim .56/.61/.66, label 1/.95/.86 | Steel remains the default. Recessed is opt-in for secondary actions. The upper edge, label, disclosure arrow and entire click rectangle must agree. |
| Hover and press | Steel hover .64/.85/1 at .21, other palettes 1/.88/.64 at .16, black pressed overlay .22 | Hover ends on leave. Press and keyboard focus are different states. |
| Active and selected | Gold title, three-unit stripe or explicit check on the relevant row | Preserve identity and mark on transparent backgrounds. Clear on reuse. Selection does not transfer keyboard ownership. |
| Disabled and focused | Disabled face .141/.157/.18 with .702/.733/.78 ink. Focus ring .635/.886/1 against .03/.06/.09 | Show reason and reject input when disabled. Keep focus independent of background and visible without hover. |
| Information, warning, error and success | Status bar .478/.796/1, 1/.596/.243, 1/.471/.537 or .51/.898/.675, respectively | Always include words. A retry restores a usable control. A pending action never claims success. |

## Widget families

The table maps the entire library entry surface, including helpers with no frame. Dimensions are UI units before host scale. See the [source inventory](#repeat-the-inventory) for every literal, texture path, template and offset. The last column identifies elements to retest when their parent moves, hides or changes owner.

| Family | Entry points | Defaults and exceptions | Detached or reused elements |
| --- | --- | --- | --- |
| Local output | `PlainText`, `FormatChatLine`, `NewLogger`, `RegisterMessages` | Mint 8ee6c2 bracketed header. Log storage and addon messages have no visual treatment. | Preserve links and host header overrides. |
| Surface | `ApplySurface`, `NewPanel`, `SetOnePiece` | Fill, edge, accent, text and icon. The four rim segments share one edge level. | Never fade a parent and its children twice. |
| Placement | `CapturePosition`, `FitPosition`, `WindowSize`, `FitWindow`, `NewMove` | Parent-relative units and effective scale. No separate paint. | Restore original position on cancelled movement. |
| Commands | `NewThemes`, `SetStyle`, `ReadableColor`, `RoleColor`, `SetButtonStyle`, `NewActions` | Shared palette, one-unit edges, focus ring and 28-high action bar with 8-unit gaps. | Resolve style at creation. Remove borrowed decorations on release. |
| Header | `NewCloseButton`, `NewGlyph`, `NewGlyphButton`, `NewTitleControls` | Slate × with localized Close tooltip; optional `closeStyle="blizzard"` or `"glyph"`. Default standalone inset 4. Shared line glyphs (`glyph.any.line`), with the gear using the game's picture (`glyph.media.settings`) in the same color, default to 16 inside 24 × 24 buttons (`titlebar.button.*`, optional `quiet=true`). Title controls sit 4 from top-right, 4 apart: close, settings, lock, more. | Dismiss only the owned GameTooltip. Closing a window leaves the activity running. Call `Refresh()` after external lock changes. |
| Windows | `NewWindow` | DIALOG, default 940 × 620, minimum 340 × 270, size grip 18, measured 24 or 30 action rows. | Stack in 32-level increments. Preserve other windows’ focus. |
| Companion | `NewCompanionWindow` | HIGH, minimum request 320 × 120, fill .06/.08/.11, 12-unit side padding. | Recalculate against Blizzard host and siblings. Keep the pinned footer clear of scrolling rows. |
| Copy | `NewCopyWindow` | Quick 440 × 200 on legacy Ace, 440 × 270 on native. Larger reports start at 640 × 460. | Clear snapshot, selection and hooks before reuse. Keep legacy Ace acquisition isolated. |
| Choices | `NewChoices`, `NewChoiceCards` | Legacy list uses UI-Listbox-Highlight2. Card deck starts at 66 high, one column below 164 per entry, gap 8. | Reread selection and availability after dispatch. |
| Settings | `NewSettings`, `NewSettingsWindow`, `NewSettingsLauncher`, `NewSettingsRegistry`, `NewFeaturePage`, `NewTabbedPage`, `NewCommandList`, `NewSectionHeading`, `ProfileDisplayName`, `IntegrationPages` | Legacy navigation 160 wide. Shell uses 32-unit icon, measured headings, compact picker and scope. | Restore keyed edits, menu, reveal mark and retry. Release legacy pane styling with its Ace lease. |
| Profiles | `NewProfilesPage`, `ProfileOptions` | Six rows in three .133/.157/.176 groups. Stack below 460. Success .55/.9/.72, failure 1/.55/.61. | Native confirmation and profile menus. The legacy option table supplies no visible Profiles screen. |
| Diagnostics | `LibraryVersions`, `VersionReport`, `NewAbout` | Expandable list with 26-high toggle. Preserve which module is active. | Refresh details from the current provider without reusing another host’s pins. |
| Controls | `NewControl` | Button, icon, row, toggle, disclosure, check (box or 40 × 20 switch), segments, tabs, radio, dropdown, multi, text, number, money, search, stepper, range and color. Group width defaults to 94, disclosure art 12 × 6. | Rebind mark, arrow, disabled help, focus and menu. Keep the full target when the indicator is omitted. |
| Fields | `NewFieldRow`, `NewForm`, `NewFormPage`, `NewInlineActions`, `NewLookSettings`, `NewSurfaceLook`, `MoneyParts`, `MoneyCopper`, `PickColor` | InputBoxTemplate, UICheckButtonTemplate (or styled box / 40 × 20 switch), 22-unit slider thumb, 12-unit coin icons, 24 × 16 arrows. Inline errors 1/.58/.48. | Exact entry, reset, unit, validation and native picker preview. Cancel restores the prior color. |
| Appearance | `NewAppearanceEditor`, `NewNotificationPreview` | Default width 320. Default scale range 75–125%, separate visibility levels. | Reuse one preview per host. Keep the movement sample separate from live notices. |
| Sound | `NewSoundPicker` | Default width 320. Highlight label, small reason, menu and Play command. | Clear stale choices and availability. Playback stays with the host. |
| Menu | `NewActionMenu` | FULLSCREEN_DIALOG, default width 220, 160 minimum request, scroll region up to 360 high. | Anchored to UIParent. Close on second click, Escape or owner hide. Rebind recycled items and headings. |
| Approval | `NewConfirmation` | FULLSCREEN_DIALOG, body up to 420 wide, measured heading, detail and status above fixed actions. | Recheck eligibility, top-layer Escape and one decision per request. |
| Guidance | `NewTutorial`, `NewGuide` | DIALOG, .045/.065/.09 fill at .98 alpha, two-unit outline 5 outside the target. | Return focus and remove the target outline on exit. |
| Feedback | `NewProgress`, `NewLoading`, `NewStatus` | Six-unit .19/.24/.29 track, .51/.9/.68 fill. Loading covers its parent with a .55 black scrim, centered panel and moving bar. Status has a measured message and optional 28-high action. | Keep the progress caption independent. Unknown progress has no fraction. Loading closes when its parent hides and leaves game keys alone. |
| History | `NewMultiline` | ChatFontNormal, 6 × 4 text inset, default paste height 112, preview 48. | Keep selection, rejected drafts, inline reasons and Cancel usable. Clear retired content. |
| Scrolling | `NewScrollArea`, `NewScrollbar` | UIPanelScrollFrameTemplate or 16-wide custom track with 16 × 22 knob. | Forward the wheel over focused and recycled rows. Clamp after reflow. |
| Tracker | `NewTracker` | Default row height 46. Compact rows use GameFontHighlightSmall. | Recheck focus, search, selection, detail and row actions after reuse. |
| Collections | `NewCollectionBrowser`, `NewCollectionPage` | Tree, ledger and gallery. 23 or 38 item icon, fallback 134400. Inspector up to 430 × 530. | Detached DIALOG inspector, item tooltip, reused row and breadcrumb. Keep the original item on return. |
| Charts | `SampleSeries`, `ChartLayout`, `NewChart` | Mint .42/.86/.75, violet .74/.67/1 or host series colors. Labels use GameFontHighlightSmall. | Reuse marks, lines, labels, guides and hits. Preserve unknown gaps. |
| Summary | `NewSummaryCard` | 20-unit icon, GameFontNormalLarge amount, 60 × 22 spark below the amount when narrower than 240. | Preserve the selected mark, tip and chart data when the face fades. |
| Rows | `NewDataTable`, `NewList` | Default table row 28, UI-SortArrow 10 × 9, measured list rows. | On recycle clear row identity, sort hint, detail, cell hits and selection. |
| Detail | `NewDrawer` | Parent level +20, large title with Back beside it. | Keep the previous view mounted and restore its focus. |
| Notices | `NewToastStack`, `NewToastQueue`, `RegisterNotices`, `ObserveNotices`, `NoticeSettings` | Black default fill, white title, .8 gray subtitle, 28-unit icon. Minimum height 44 with icon or 32 without. | Keep host tint, scale and placement. Clear expired icons and queued state at scope changes. |
| Item | `NewItemCue`, `NewIconOverlay` | Cue icon 34, small badge, pooled overlay at OVERLAY sublevel 1 by default. | Item actions, Shift tip, alternate tint parent and recycled badge. Preserve protected-frame boundaries. |
| Tooltip | `NewTooltipSections`, `ItemTooltips`, `ItemTooltips.AttachWithShift` | Native tooltip, 14-unit heading icon, white labels and 1/.82/.4 values. | Track tooltip owner and Shift redraw. Remove only the registered contribution. |

## Repeat the inventory

Run from a clean checkout. The first command is also part of `make test-standard`.

```sh
python3 -B tests/test_roles.py
python3 -B tests/test_roles.py --inventory
python3 -B tests/test_roles.py --changes
```

[The scanner](../tests/test_roles.py) lists the source line, family, categories and expression. Shared helpers appear at their definition. The **number** category deliberately includes unmatched numeric constants so multiline sizing and spacing arithmetic remain reviewable. Some entries are data limits or counters. The change report removes source line numbers before comparing with 16. It includes new native copy and header paths, independent opacity and optional secondary emphasis. Review those alongside the unchanged palette and focus checks.

This is source evidence. Compare normal, hovered, pressed, focused, selected, disabled and error states with unchanged calls in both clients. Repeat with one host using opt-in styling and the other using defaults. Open a menu, reuse a row and dismiss the front layer. Check that the second host and borrowed controls retain their original appearance. Preserve the host’s existing appearance settings on rollback. Native font metrics, contrast over scenery and protected input require live review.

## Design selection

Three working alternatives for each surface used the same data. A led with the task, B with the amount, C with the reason. Reviewers applied #50 UX-1–5 and UX-9 independently.

| Surface | agy | Adversarial | Decision |
| --- | --- | --- | --- |
| DDT guard | C | A | A with a pinned summary of the bundle and exact copper. Show which character, item, duration and immediate purchase the third action affects. Keep that protected control in the host. |
| ST review | C | A | A with item name, expected proceeds and protected stack count before committing. |
| KT explanation | C | C | C. The bank recovery step is visible without Shift. Leave sale eligibility to ST. |
| CV notice | B | B | B. Lead with the low count and next step. No implicit navigation. |

At 340 × 380 the original DDT example needed 14 pixels of scrolling in A and 73 in B and C. A put the ST question 16 pixels from the top of its content, compared with 97 in C. In a short German window the lasting exception scrolled the total out of view. Pin item, quantity and copper above the scrolling explanation for both purchase and sale. Verify the amount and safe exit with each committing control focused. The review controls and editor are simulation tools. The native transient notice stays non-blocking.

## Repeat the review

1. Open the HTML in a browser. Try every task at 340, 580 and 940 px, including short heights. Compare English, German, Russian and Chinese. Inspect mixed item names, zero, singular and plural. Turn off color and sound. Check the reason, price, consequence and exit over both backgrounds with fill on and off.
2. Start with keyboard focus on the task. Open Details, enter 121, reject it, press Escape and verify focus returns to Details. Escape again dismisses only the sample. Replay returns focus to the safe exit. Check a valid size, including 120, and scroll to all actions. Ordinary gameplay keys must remain untouched in game.
3. Run `node tests/ux/browser.cjs` with Playwright Core and Chromium. CI uses its installed Chrome. The test exercises 48 task, language and size combinations. Check a 4.5 to 1 text contrast floor on the panel and against the gradient stops at zero background, including grayscale. Inject poor contrast, clipping, covered dismissal and missing focus to verify that the detector fails closed.
4. Record surface, locale, scale, client, build, result and remaining uncertainty. Separate browser geometry from offline Lua and native proof. Test real fonts, Escape layering out of combat, input propagation, item links, mute, opacity, focus return and secure input on both clients. Never approve a real transaction as part of this review.
