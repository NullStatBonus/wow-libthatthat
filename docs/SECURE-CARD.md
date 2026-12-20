# CheckThat card and combat

Run `/lttcard` in LTTReleaseCheck. [CardCheck.lua](../samples/CardCheck.lua) uses a mouse-transparent frame as a stand-in. It cannot run a command, record a verdict or certify a test. Compare the [interactive card](foundation/tracker.html#card/a).

## Host responsibilities

CheckThat owns the [protected action](https://github.com/NullStatBonus/wow-checkthat/blob/1089772d87e040afb8fecfa8404d275c802a2189/CheckThat/UI/Card.lua#L105), state driver, combat rules and current run. Give LTT an ordinary card with an empty slot. Keep the action under UIParent, outside the card's parent and anchor chains. Never pass it to LTT for styling, focus, clicks or layout.

Store one desired layout per run, including visibility. In combat, update that request only. On PLAYER_REGEN_ENABLED, recheck lockdown, consume the request once and reject a changed owner. After layout, read fresh slot coordinates and multiply by the slot's effective scale divided by UIParent's effective scale. Discard stale coordinates on dismissal. The real host must also check the current step, visibility and clipping before enabling an action.

## Review on Era and Forever

1. Open Categories. Try Pass, then Back. Add a note and press Escape to discard. Reopen, type a note and press Tab to commit and focus Save. Switch run and check the note clears.
2. In combat, request Expand, Resize and Close. Run `/lttcard` again before leaving combat. The card and marker stay put. On exit the final open, wide, expanded layout applies once. Repeat with Close last. Both disappear.
3. Reopen, queue Resize and Close in combat, then Switch run. Neither change should apply on exit. Repeat and request Expand after switching. Only the new request should apply.

[Simulated checks](../tests/release/test_card_check.lua) cover ordinary controls and placement. Check the native Close icon, foreground ordering, chat and movement in each client. With an actual CheckThat run, verify combat hiding, recovery after changing steps, and no blocked action or unintended execution. The inert example cannot validate protected behavior.
