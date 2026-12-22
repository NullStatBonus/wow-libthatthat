# Copy and export retrofit · minor 2 and later

Keep each addon’s slash commands, translation, data filtering, recording, retention, confirmation and fallback. Replace only the final display step. One local controller per host is enough when reports replace each other. Use separate controllers for views that must coexist.

The [KeepThat diagnostics trial](../../pilots/README.md) exercises both report entry points in a private build.

## Adapter

Embed the exact [pinned files](../../SHA256SUMS) following [the packaging contract](../../README.md#embed-contract). Load the host’s existing AceGUI Frame, MultiLineEditBox and EditBox widgets before showing a copy view. No second Ace stack is required. Look up the compatible table when opening a report so a later embed can supply the capability.

```lua
-- Host-local. originalShow is the existing display path, retained during the pilot.
local copy
local function showText(kind, title, text, hint)
    if not copy then
        local stub = _G.LibStub
        if type(stub) == "table" and type(stub.GetLibrary) == "function" then
            local lib, minor = stub:GetLibrary("LibThatThat-1.0", true)
            local gui = stub:GetLibrary("AceGUI-3.0", true)
            if type(lib) == "table" and type(minor) == "number" and minor >= 2 and type(lib.NewCopyWindow) == "function" then
                copy = lib.NewCopyWindow(gui)
            end
        end
    end
    if copy and copy.Show(kind, title, text, hint) then return true end
    return originalShow(title, text)
end

-- Example inside the existing debug-report handler
showText("diagnostics", title, report, L["Press Ctrl+A to select everything, then Ctrl+C to copy."])
```

With minor 13, [the copy shell](../BUTTONS.md) matches the host window. Optional `NewCopyWindow(gui, {buttonStyle="outline"})` sets the presentation for one controller. Omit the option for Raised Steel. Only the host chooses the snapshot and what to redact.

`NewCopyWindow(gui)` returns a controller or nil and a reason. Use dot calls. `Show(kind, title, text, hint)` and `Close()` return true or nil and a reason. The host owns the controller and supplies plain strings, including localized title and keyboard instructions. Do not put links or custom markup in the title or hint. No automatic chat, file, network or clipboard output. Only pass text the player should see and copy.

| Kind | Initial size | Use |
|---|---|---|
| diagnostics | 640 × 460 | Read-only multiline snapshot of the host report |
| export | 640 × 460 | Exact host-serialized text, including newlines |
| quick | 440 × 200 | Single-line ID, command or link. Enter also closes |

Both multiline modes use the same scrolling control. All three select the text on opening and restore it after an edit. The title and hint must contain visible text. Empty payloads are allowed. Embedded NULs and multiline quick values fail validation before replacing the current window. A valid request closes the old view before creating a new one. Missing widgets, unsupported edit controls or incomplete text readback fail the request. Use the host fallback with the original payload. A failed edit restoration closes the view.

Escape closes the focused edit control and window. The frame close button and host `copy.Close()` release the same lease. Retain host handling for unfocused Escape where required. Do not keep widget references or hook pooled widgets. Call Close when the owning scope ends. The helper neither writes profiles nor clears logs. Editable import and irreversible confirmations stay separate.

Construction fails with `AceGUI` for a missing adapter. Show rejects `kind` or `content` errors before replacing a window. Nested operations return `busy`. Widget construction and readback errors may include the underlying Lua failure. Report a localized host message and preserve the payload. Close is idempotent.

## One release per addon

Ship the complete [integration checklist](../INTEGRATION.md#release-checklist) together. The historical diagnostics trial is useful for testing copy behavior only. CheckThat adoption stays deferred.

| Order | Host | Copy integration | Preserve |
|---|---|---|---|
| 1 | KeepThat | Wrap Debug/Export.lua for `/kt log` | Existing short link popup until quick-copy parity is confirmed |
| 2 | Closest Vendor | Replace the Ace branch of Report.lua for `/cvn log` | Native and chat fallbacks, diagnostic-only clearing |
| 3 | Don’t Do That | Pass Debug/Export.Build output to the controller | `/ddt log` and `/ddt export` alias, Escape integration, redaction and chat fallback |
| 4 | SellThat | Offer a copy snapshot of the formatted log | Keep `/st log` refresh, clear, scroll position and live appearance in the host |

Compare copied text byte for byte before adding the version block. Preserve structured export schemas. Keep diagnostic metadata out of importable strings. Remove superseded display code where safe and preserve fallback routes required by the host. Roll back adapter and package pin together. Reload and retest beside an addon shipping a newer minor.

## Settings direction

Use SellThat’s neutral page title, visible scope, black and charcoal panels, gold section labels and leading selection edge. Keep settings trees and controls native to their host. Large selectable buttons earn space where players compare meaningful outcomes, such as price history versus profit targets or a compact toast versus a wide warning. Give each a name, a clear effect, and a visible selected state. Keep ordinary checkboxes, sliders, small actions and dropdowns compact. The [browser preview](mockups/preview.html) illustrates this direction. Settings rendering remains outside the library.

## Verification

`make test-standard` uses only project fixtures. It exercises the original pinned minor 1 file, the original minor 2, minor 3, a synthetic compatible minor 4 and a separate major. It runs copy tests for each direct and XML install on Vanilla 11509 and Camelot 16001. The pool double covers five host examples, long Unicode reports, exact structured text, short links, focus, selection, read-only recovery, replacement, simultaneous controllers, stale events, cleanup, missing widgets and partial setup failures.

Optional additional check from the project root, with an existing local AceGUI path.

```sh
luajit tests/acegui.lua ../wow-keepthat/KeepThat/Libs/AceGUI-3.0
```

The same check passed against all five current sibling copies of AceGUI. It runs actual AceGUI constructors and pooling with simulated game frames. It does not certify the clients. On both clients verify scaling, resizing, scrolling, Unicode, item links, click and keyboard selection, full copy, Escape with and without focus, simultaneous reports, stale callbacks and ordinary Ace edits after release. Check for Lua errors, blocked actions and unintended data exposure before adoption.
