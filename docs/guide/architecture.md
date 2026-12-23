# Architecture & Ownership

LibThatThat is designed so multiple independent addons can embed different revisions of the library without clobbering each other's UI, settings, or gameplay logic.

---

## Clear boundary: LTT vs. your addon

| LibThatThat owns | Your addon owns |
| --- | --- |
| Frame layout, responsive narrow/wide switching, scroll clamping | Data models, SavedVariables, defaults, and profile storage |
| Consistent dark/gold chrome, focus rings, hover/pressed/disabled states | Localized strings (including labels, help text, and error messages) |
| Safe UI state machines (Move sessions, single-slot Confirmations, draft buffers) | Business validation, eligibility checks, and actual transactions |
| Escape dismissal, keyboard navigation, and chat-focus protection | Slash commands, event registration, timers, and sound playback |
| Shared LibStub versioning and embedded-vs-active diagnostics | Protected/secure Blizzard frames and combat guards |

**Core rule:** A display state in LTT never grants permission. Always re-check eligibility, target identity, and scope inside your host callback before mutating data or executing a game action.

---

## Controller lifecycle & dot-call conventions

1. **Always use dot calls** (`controller.Refresh(width)`, `lib.NewWindow(...)`), never colon calls.
2. **Construct once per parent frame**, then call `Refresh` / `Render` / `Layout` when data or width changes. Do not construct new frames inside `OnUpdate`, bag events, or every notification.
3. **Handle `nil, reason` returns.** Invalid documented inputs return `nil, reason` without mutating state.
4. **Scope tokens invalidate stale drafts.** Pass a `scope` function returning a stable identity token (for example, `function() return db.profile end` or a fresh table per profile switch). When the token changes, LTT automatically discards unfinished drafts, cancels pending moves, and ignores stale callbacks.
5. **Clean up on page leave.** Inside `NewSettingsWindow`, register cleanup with `view.OnLeave(fn, key)` and wrap asynchronous callbacks with `view.Guard(fn)` so late replies cannot touch a closed or switched page.

---

## Multi-addon LibStub versioning

When a player runs five addons that each embed `LibThatThat-1.0`:
- **Highest integer minor wins** in `LibStub`.
- **Equal minor**: the first addon to load keeps the active table.
- **Older active copy**: another addon cannot downgrade a newer copy, and an older copy may lack newer methods or options.

Always check the active provider at the **point of use** via the generated `ns.LTTProvider`:

```lua
local lib, why = ns.LTTProvider(17, "NewCopyWindow")
if not lib then
    -- why is "missing", "older", or the missing method name
    return fallbackCopy(why)
end
```

### Checking optional features on controllers

When using a newer method on an existing controller (such as `control.SetOpacity` added in minor 17), check the method directly on the controller instance:

```lua
if control.SetOpacity then
    assert(control.SetOpacity(0, 0.8, 1, 0.5))
end
```

### Reporting embedded vs. active versions

Because another addon can supply the active LibStub copy, an embedded revision alone does not prove what is running. Use `NewAbout` and `VersionReport` with the pins generated in `Versions.lua` so support reports show both the embedded SHA-256 and the active LibStub minor.

### Shared live state

When two addons embed different LTT copies, UI built before the newer copy loaded keeps running the older code. From minor 19 on, all copies share live coordination state on the library table: window stacking order, keyboard focus, open confirmations, Escape layering over popups, inherited button styles, popup colors, form layouts, Game Settings launchers, settings registry claims, shared Profiles pages, and Shift tooltip refresh. Inherited addon styles (`lib.styles`) are shared from minor 20 on; older copies ignore them and keep the default look.

**Limit:** Shared live state works only between copies at minor 19 or later. Copies at minor 18 or earlier still keep their own state until their addon updates.

---

## Combat & protected frames

- LTT never calls protected Blizzard functions or modifies secure action buttons.
- Keyboard capture (`Focus`, `NewActionMenu`, `NewConfirmation` Escape) is automatically skipped or released in combat and never intercepts ordinary chat typing.
- For protected bag/action buttons, defer `NewIconOverlay` attach/update until `PLAYER_REGEN_ENABLED` and re-check the slot's current item first.
- Keep secure buttons (like CheckThat's card action) in host-owned secure templates; compose LTT around them for non-secure headers, trackers, and reports.
