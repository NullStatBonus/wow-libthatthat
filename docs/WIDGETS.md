# Shared widgets in 1.0.6

Before implementing an addon change, build a fully interactive HTML mockup with realistic synthetic data, open it in a browser and wait for explicit owner approval. Follow [the review checklist](ADOPTION.md). Verify each helper on the active LibStub winner before using it. Older copies can lack these APIs.

Create each controller once. Anchor its `frame` and call its methods with dot syntax. Pass localized display strings and stable, unique string IDs. Keep data, validation, transactions, persistence, localization and protected actions in the addon. Callbacks below are ordinary functions. No widget opens at library load.

## Settings rows and money

Use the same grid as registered flat groups. At 400 pixels of usable content and above, labels and help wrap on the left. Controls end before reserved unit and reset slots even when those slots are empty. Below 400, controls stack below the text. Money stacks sooner if the three labels need extra space. Inline errors follow the field. A single click on the checkbox or its label changes the value once. Keep choice card indicators, grouped selections and collection marks inside their own components.

Use `NewFieldRow(parent, options)` on a [custom settings page](SETTINGS.md). Keep standard AceConfig controls on registered paths and share their domain getters and setters. Use the settings header's existing `undo` action to restore the previous host snapshot.

```lua
local row = assert(lib.NewFieldRow(body, {
    title = "Minimum profit", kind = "money",
    help = "Expected profit per item after fees.",
    strings = {gold="Gold", silver="Silver", copper="Copper", reset="Reset"},
    get = readProfitCopper, set = writeProfitCopper, reset = resetProfit,
    scope = activeProfileID, disabled = unavailableReason,
    validate = checkProfit, reflow = requestLayout,
}))
row.frame:SetPoint("TOPLEFT")
local height = row.Layout(width)
```

`MoneyParts(18025)` returns 1, 80, 25. Changing only silver to 42 gives `MoneyCopper(1,42,25)` equal to 14225. All boxes require whole digits. Silver and copper each accept 0–99. No carry or clamping occurs. Totals must be exact nonnegative integers up to 9007199254740991. Use the host's lower cap if applicable. Conversion failure returns nil and the failing part or "amount".

Enter, Tab or `row.Commit()` submits one validated total when changed. Shift+Tab moves backward. Escape discards drafts. `Refresh()` preserves drafts in the same scope. `Refresh(true)`, a scope change, disabling or hiding discards them. The host supplies a stable scope token and refreshes on profile changes. An invalid commit leaves the saved value intact. Use `reflow` to reposition following rows when inline errors change height.

| kind | Options and values |
| --- | --- |
| text, number | Optional unit. Number accepts min, max, integer and invalid message. |
| money | One copper amount. Localize gold, silver, copper, invalidGold and invalidCoins via strings. |
| range | Numeric min, max, optional step and unit. Changes while dragging. |
| check | Boolean with a native checkbox and clickable label. |
| choice | choices with id, title and optional disabledReason. Reads and writes an ID. |
| color | RGB array in 0–1. pick(rgb, accept) opens the host picker. Call accept(newRGB) only on acceptance. |

`validate(value)` returns true or false and a reason. `set(value)` and `reset()` may reject with false and a reason. `disabled()` returns false, nil or a reason. Pass strings.invalid for the generic error.

## Appearance

`NewAppearanceEditor(parent, options)` takes get(key), set(key,value), pick, preview(frame,width), resetPosition(), move and optional scope, strings and onError(reason). Return measured preview height from preview and reuse its children. Read color as RGB, background, text and icon as independent 0–100 percentages and scale as 75–125. Divide by 100 for ApplySurface and SetScale. Refresh(width) returns total height.

Supply the existing NewMove host with owner, locked, preview, stop, candidate, commit, apply and finish. Its locked() reads the same setting written by set("locked",value). Only Done commits position. Cancel, hide, lock and owner changes restore the saved position. Refresh immediately when ownership or lock changes. Reset affects position alone.

## Integration navigation

Append the ordered descriptors from `IntegrationPages(title, providers)` before Addon. Each provider has id, title, description, optional status(), disabled() returning an explanation, and render, path or legacy. Default child ID is integrations/providerID and default path is {"integrations", providerID}. The overview stays navigable for unavailable providers. Disable their actual operations in the host. An empty list produces no pages.

## Trackers and windows

`NewTracker(parent, options)` reads items() returning rows with id, title, optional detail, trailing text, tip and disabledReason. Call Refresh(width,height) initially and Refresh() on data changes. Minimum size is 160 by 120. Pass search=false to omit search or match(item,query) for custom filtering. Use empty for localized empty text. Optional selected() and select(id) synchronize the host. Selection survives filtering. Only the explicit actionTitle button calls run(id). Recheck eligibility in the host.

`NewWindow({title, parent, width, height, render, status, actions, closed})` provides a standalone movable window. Only title and render are required. Reuse controls in render(body,width,view) and return the full scroll height. Optional status() supplies progress text. Footer actions take title, run(view) and optional disabled(). Open(optionalEditBox) restores focus to that visible input on close. Call Refresh() after changes and Close() to dismiss. Use NewCompanionWindow for Blizzard attachments.

## Decisions and feedback

`NewStatus(parent).Render(width, kind, label, text, caption, callback)` returns height. Use info, warning, error or success and a visible severity label. Omit caption and callback for read-only status.

`NewConfirmation(parent).Open(request)` requires title, summary, label, reason, confirmTitle and confirm(). Include subject, quantity, formatted price and resulting balance in the summary where relevant. Supply cancelTitle, cancel() and canConfirm() as needed. The last returns true or false and an explanation. Refresh() and the confirm click recheck eligibility. A second Open returns nil and busy. Close(), Escape outside combat and hide cancel. Only an eligible click dispatches confirm once. Preserve stock dialogs and validate the live transaction inside the addon.

## Notification samples

`NewNotificationPreview(parent, options)` takes samples with id, title, text, optional icon and accent RGB, sounds with id, title, optional silent or disabledReason, plus get(key), set(key,value), play(soundID), preview(sample), optional strings and scope. Keys are enabled and sound. Refresh(width) returns height. Sample selection is temporary. Include severity words in text. Play is explicit and unavailable for muted, missing or silent cues. Preview should display a synthetic toast without inserting a real event.

## Item cues and actions

`NewItemCue(parent, {select,run}).Bind(item,width)` returns height. Supply id, title, icon, badge text, optional accent RGB, hint and lines with label, value and optional shift=true. Hover shows the tooltip and Shift reveals details. Left click calls select(id). Right click opens item.actions and dispatches run(itemID,actionID). Rebinding dismisses the old menu.

`NewActionMenu(parent).Open(anchor,entries,callback,width)` uses entries with id, title and optional disabledReason. Anchor to a visible control. Use arrows and Enter, click or Escape. Close() dismisses without dispatch. Keep menus short. Revalidate actions at execution.
