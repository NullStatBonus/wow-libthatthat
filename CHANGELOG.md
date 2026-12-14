# Changelog

## LibThatThat-1.0 minor 5 (1.0.5 candidate)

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
