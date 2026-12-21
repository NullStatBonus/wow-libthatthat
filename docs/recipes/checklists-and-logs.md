# Recipe: Interactive Checklists, Diagnostics & Logs

> **Proven in *CheckThat*** · [Interactive Tracker Showcase](https://nullstatbonus.github.io/wow-libthatthat/foundation/tracker.html) · [Chat & Log Preview](https://nullstatbonus.github.io/wow-libthatthat/chat-preview.html) · [Sample Code](../../samples/TrackerCheck.lua)

Use this pattern when your addon manages structured step lists (test plans, attunement/quest checklists, raid prep), records structured local debug logs with `/log` slash commands, and lets players copy sanitized diagnostics or inspect library versions.

---

## Components composed

| Primitive | Min Minor | Role | Stays in Your Addon |
| --- | --- | --- | --- |
| `NewTracker` | 6 / 17 | Three-action rows: Title (Jump), Left button (`expand`), Right button (`secondary` More menu) + optional paging | Checklist state, step eligibility, secure card actions |
| `NewLogger` | 12 | Timestamped structured history (`TRACE`..`FATAL`), retention cap, and built-in `HandleCommand` for `log`/`debug` | Storage array, redaction, confirmation prompt, slash registration |
| `FormatChatLine` | 12 | Consistent bracketed local chat replies with literal text and trusted game links | Printing to `DEFAULT_CHAT_FRAME` |
| `NewCopyWindow` (`native = true`) | 17 | Zero-AceGUI read-only copy dialog with Select All and Escape close | Redacting and assembling the export text |
| `NewMultiline` | 15 | Inline live history viewer (`mode = "history"`) or editable paste/import preview (`mode = "paste"`) | Retention, validation, import parsing |
| `NewAbout` / `VersionReport` | 3 / 9 | Expandable embedded-vs-active library version panel and diagnostic text block | Passing `Versions.lua` pins and localized labels |

---

## 1. Expandable checklist tracker with Jump, Expand, and More

Only clicking the row title changes selection (`Jump`); `expand` and `secondary` run independently.

```lua
local tracker, menu
local currentID, expanded = "step1", {step1 = true}

function ns.BuildChecklist(parent)
    local lib, why = ns.LTTProvider(17, "NewTracker", "NewActionMenu")
    if not lib then return nil, why end

    menu = assert(lib.NewActionMenu(parent))
    tracker = assert(lib.NewTracker(parent, {
        rowHeight = 20,
        search = false,
        expandIcon = "chevron", -- "box" | "chevron" | "folder"
        items = function()
            local rows = {{
                id = "step1",
                title = L.BagSearch,
                trailing = "2 / 4",
                expand = {title = L.ToggleGroup, expanded = expanded.step1},
                secondary = {icon = "more", title = L.MoreActions},
            }}
            if expanded.step1 then
                rows[2] = {id = "step1/a", title = L.TypePartialName}
            end
            return rows
        end,
        selected = function() return currentID end,
        select = function(id) currentID = id; tracker.Refresh() end,
        expand = function(id) expanded[id] = not expanded[id]; tracker.Refresh() end,
        secondary = function(id)
            local anchor = tracker.Anchor(id, "secondary", menu.Close)
            if anchor then
                menu.Open(anchor, {
                    {id = "skip", title = L.SkipStep},
                    {id = "reset", title = L.ResetStep},
                }, function(actionID) ns.HandleStepAction(id, actionID) end)
            end
        end,
    }))
    tracker.frame:SetPoint("TOPLEFT")
    assert(tracker.Refresh(360, 280))
    return tracker
end
```

---

## 2. Structured local logger + slash command parity

```lua
local lib = ns.LTTProvider(12, "NewLogger", "FormatChatLine")
if lib then
    ns.history = assert(lib.NewLogger({
        addon = "MyChecklist",
        entries = function() return ns.db.global.log end,
        debug = function() return ns.db.profile.debug end,
        setDebug = function(on) ns.db.profile.debug = on end,
        limit = 300,
    }))

    ns.history.Info("Plan", "Loaded %d steps", 12)
    -- Output line: 19:32:25 [MyChecklist] [INFO] [Plan] Loaded 12 steps
end

-- Handle `/myaddon log`, `/myaddon log clear`, `/myaddon debug on|off`:
function ns.HandleLogSlash(args)
    local ok, res = ns.history.HandleCommand(args, {
        show = function(h) ns.OpenDiagnosticsCopy(table.concat(h.Lines(), "\n")) end,
        confirmClear = function(accept, cancel) ns.AskClearLog(accept, cancel) end,
    })
    if ok and type(res) == "boolean" then
        print(lib.FormatChatLine("MyChecklist", res and L.DebugOn or L.DebugOff))
    end
end
```

---

## 3. Native copy window + About diagnostics (zero AceGUI)

```lua
local copyWin

function ns.OpenDiagnosticsCopy(redactedLog)
    local lib, why = ns.LTTProvider(17, "NewCopyWindow", "VersionReport")
    if not lib then return nil, why end

    if not copyWin then
        copyWin = assert(lib.NewCopyWindow(nil, {
            native = true,
            selectTitle = L.SelectAll,
        }))
    end

    local payload = redactedLog .. "\n\n" .. lib.VersionReport(ns.LTTPins)
    return copyWin.Show("diagnostics", L.Diagnostics, payload, L.PressCtrlC)
end
```

---

## Customization knobs

- **Disclosure icon styles**: Switch `expandIcon` between `"box"` (boxed +/-), `"chevron"` (rotating arrow), and `"folder"` (gold folder).
- **Paged checklists**: Supply `page = function(dir) ... return true end` on `NewTracker` so mouse-wheel scrolling at the top/bottom edge advances pages cleanly.
- **Inline live history or paste validation**: Use `NewMultiline(parent, {mode = "history", get = readLog})` for a live embedded log box, or `mode = "paste"` to preview and validate imported text before committing.

## Edge cases handled for you

- **Secure button boundary**: Keep any Blizzard secure action buttons in host-owned templates; `NewTracker` stays non-secure and releases keyboard focus automatically on combat or Escape.
- **Format safety**: `NewLogger` uses protected `string.format` and rejects bracket/pipe injection in addon or area names.
- **Clean copy lifecycle**: `NewCopyWindow` (`native = true`) clears its snapshot on `Close()`, restores focus, and requires zero AceGUI widgets.
