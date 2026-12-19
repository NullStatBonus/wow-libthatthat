# Shared local logging

LibThatThat-1.0 minor 12 · [#48](https://github.com/NullStatBonus/wow-libthatthat/issues/48) · [Header colors #49](https://github.com/NullStatBonus/wow-libthatthat/issues/49) · [Interactive examples](chat-preview.html)

Use **one logger per addon**. Every new record follows one format.

```text
19:32:25 [KeepThat] [DEBUG] [Bags] Scan complete
19:32:25 [SellThat] [INFO] [Merchant] Received 100 copper
19:32:26 [Don't Do That] [WARN] [Trainer] Offer changed
```

The library owns line formatting, filtering, retention and shared command behavior. The addon supplies storage and owns recording permissions, localization, confirmation, support redaction and dispatch. No global collection, automatic chat output, polling, SavedVariables creation or file access. Each installation works independently.

## Bind after the database is ready

```lua
local lib, why = ns.LTTProvider(12, "NewLogger")
if not lib then return nil, why end
ns.failures = ns.failures or {}
local log, reason = lib.NewLogger({
    addon = "KeepThat",
    entries = function() return ns.addon.db.global.log end,
    debug = function() return ns.addon.db.profile.debug end,
    setDebug = function(on) ns.addon.db.profile.debug = on end,
    recording = function() return ns.addon.db.profile.debug end,
    limit = 300,
    onError = function(area, message, level)
        ns.failures[area] = message  -- host-owned session map
    end,
})
if not log then return nil, reason end
ns.history = log
```

This illustrates an opt-in store. Initialize the session map in the host or pass its existing failure callback. Bind the controller under a new field when an existing `ns.Log` also owns reports or other behavior. Do not replace that table until every caller is accounted for. Keep one active writer. Resolve again after a late library load or host initialization change. On older providers, retain the prior safe host path.

For continuous history, omit `recording`. Ordinary entries then persist with debug off. To retain a numeric clock, add `clock = GetTime` for elapsed seconds or `clock = time` for epoch seconds, matching the existing store. Never compare these different time bases.

## Dot-call reference

| Method | Result |
| --- | --- |
| `Trace(area, text, ...)`, `Debug(...)`, `Info(...)`, `Warn(...)`, `Error(...)`, `Fatal(...)` | Record one event at the named severity. Fatal records an event only. |
| `Log(level, area, text, ...)` | Same writer with a case-insensitive level. Unrecognized levels and writing at OFF return an error. |
| `Add(text, ...)` | Debug event with the fixed area `Log` for legacy unscoped diagnostics. |
| `Record(area, text, ...)`, `Failure(area, text, ...)` | Existing addon conventions for Info and Error respectively. Preserve any host-specific evidence wording in the message. |
| `IsEnabled(level)` | Check the active threshold and recording gate before constructing expensive text. Defaults to DEBUG. |
| `GetLevel()`, `SetLevel(level)` | Read the effective threshold or change this controller's threshold. TRACE, DEBUG, INFO, WARN, ERROR, FATAL and OFF in increasing order. No persistence. |
| `SetDebug(boolean)` | Turn debug on or off with the existing `debug log turned on` and `debug log turned off` markers. Returns the resulting boolean or `nil, reason`. Repeated on records another marker, repeated off records none. |
| `Entries()`, `Count()` | Current live storage and count. Treat the returned array as read-only. |
| `Lines(n)` | Detached text array of the newest n entries in oldest-first order, or all when omitted. Preserves old lines, repeated messages and zero values. |
| `GetLimit()`, `SetLimit(n)`, `Trim()` | Read the cap, change a static cap and trim immediately, or apply the current host cap. With a getter, change the host value and call Trim. |
| `Clear()` | Empty only the bound array in place after host authorization. No confirmation is implied by this low-level method. Use HandleCommand for player requests. |
| `HandleCommand(input, actions)` | Handle the arguments after the slash alias. See below. |

Writes return `true` after one append, `false, "disabled"` when filtered or `nil, reason` on invalid input or unavailable storage. Do not retry automatically. A failed observer cannot duplicate an append. A failed marker write may occur after the host accepted a switch. Read the host flag before replying.

## Format and storage rules

- Supply a nonempty `addon` and a dense array or getter in `entries`. Addon and area names cannot contain brackets, pipes or control characters. Messages must be nonempty single-line strings. Optional arguments use protected `string.format`. Formatting errors retain the raw format string. Do not pass player input as a format string.
- The timestamp is local `HH:MM:SS` from WoW `date`. A test or host can inject a `timestamp()` with that exact 24-hour format. Bad stamps reject the event. With `clock()` each saved entry is `{t = number, msg = line}`. Otherwise each entry is the line itself. The visible time never replaces the original numeric evidence clock. Never infer elapsed time from display text.
- `limit` is a positive integer or getter, default 300. Oldest entries leave first. Binding does not rewrite history. A live getter follows saved array replacement. Keep separate stores for separate addons.
- Defaults are INFO, debug off and recording on. `debug=true` starts at DEBUG. A `debug()` getter gates TRACE and DEBUG on every call. `setDebug(on)` is required to change that host-owned switch through LTT. An explicit `level` sets the initial threshold. The bound debug gate still wins.
- `recording` is a boolean or live getter governing all storage. For opt-in addons bind it to the appropriate existing permission. Suppressed debug skips both clocks and storage. `onError(area, message, level)` receives eligible ERROR and FATAL events even if storage is disabled. `onChange(action)` receives `append`, `trim` or `clear` after a change. Keep getters pure. Observer errors are isolated.
- Treat history as internal evidence. Never send it to chat automatically. Remove secrets and player identifiers before recording. Preview and redact support copies in the host. Keep facts, run state and localized chat independent of these lines.

## Slash and Settings parity

Register aliases in the host. Forward only the supported arguments. Each host supplies the same viewer and confirmation used by Settings.

```lua
local actions = {
    show = function(history)
        return OpenHostReport(history.Lines(), history.GetLevel())
    end,
    confirmClear = function(accept, cancel)
        return AskToClearHistory(accept, cancel)
    end,
}
local ok, result = log.HandleCommand(input, actions)
```

`OpenHostReport` and `AskToClearHistory` stand for host functions. Use `NewCopyWindow` for the reviewed report or compose a viewer with `NewWindow`. Use `NewConfirmation` for clear. Call `accept()` only on an affirmative click and `cancel()` on dismissal. A new request invalidates the prior one. Repeated confirmation, cancellation and a replaced storage array cannot clear other data. Cancel pending prompts during profile transitions even when profiles share an array. The host separately clears session failures if its policy requires that.

- `log` invokes `show` once. `log clear` requests confirmation without deleting anything on its own.
- `debug on` and `debug off` return `true, resultingBoolean` after the switch. Send one localized acknowledgement using [FormatChatLine](COMMUNICATIONS.md#local-chat-api). An off result is a successful false value.
- Unknown or extra arguments return `nil, "usage"` with no write. Missing handlers, unavailable recording switches and rejected callbacks return an error. The host handles other topics and legacy aliases first. Do not advertise a debug toggle on a continuous-only host.

## Host migration checklist

| Host | Replace locally | Keep with host |
| --- | --- | --- |
| Closest Vendor | `Log.lua` append, trim and clear. Bind 1,000 entries, opt-in recording and elapsed clock. | Character store, report header and learned places. Remove duplicate switch markers in Core when using SetDebug. |
| Don’t Do That | `Debug/Log.lua` Add, Switch and Trim. Bind the live limit, default 500, and epoch clock. Remove the technical echo printer. | Existing flag and settings, localized reply, legacy commands and confirmation policy. |
| KeepThat | `Debug/Log.lua` bounded string writes, profile-based recording and 300-line cap. | Session failures, privacy review and stock report. |
| SellThat | `Core/Init.lua` continuous 200-line history. Resolve early and saved storage via a getter and refresh the viewer via onChange. | Early-entry transfer at login, search, filtered copy, failure map and confirmed clear. |
| CheckThat | Optional shared mechanics for the 300-entry timestamped history. | CLI, evidence sources, probes, clock, facts, plans, captures, run history and all verdicts. |

Before adopting, review every exact matcher, anchored pattern, existing area prefix and timestamp renderer. The new line adds a prefix. Remove legacy timestamp decoration in the viewer, keep the original marker text in the message and verify the actual host plans. Preserve old records without migration. Test rollback with the previous embed and bindings. [Offline evidence tests](../tests/trackers/test_evidence.lua) exercise the real CheckThat reader for both shapes. Passing those tests does not establish every production matcher.

Run `/lttchat log` in the disposable LTTReleaseCheck addon for six simulated levels. It displays only synthetic events on request. Production consumers require separate adoption.
