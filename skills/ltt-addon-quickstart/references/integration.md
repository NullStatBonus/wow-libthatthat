# Integrate an existing addon

This reference works with the installed skill alone. Use [player tasks](player-tasks.md) for the widget recipes and [TrailKit](first-addon.md) for new projects, tool setup and browser approval.

## Audit first

Trace each command, event and Blizzard launcher to the page, widget, getter and writer. Identify direct Ace rendering, duplicated wrappers, access to pooled frames and native exceptions. Record the player's expected result, current file and symbol, proposed API, code to remove, retained host responsibilities and one check per client. Keep unobserved facts marked unknown.

Example finding for a scan on minor 14: a label shows current counts correctly. Keep the label and the host scheduler. The meter needs minor 15, so recommend [`NewProgress`](player-tasks.md#scan) only after an approved upgrade. A simulated bar does not establish that the installed addon can create one.

## Stage one copy

Target **1.0.16**, LibStub major `LibThatThat-1.0`, minor **16**. The [published source](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/LibThatThat-1.0.lua) is `617f688f80f56a14695883863dc699a361852948`. Runtime SHA-256 is `d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43`.

Use a clean source checkout at the chosen full Git commit. From a separate build directory run `python3 "$LTT/tools/embed.py" ltt-stage --revision "$PIN"`. Use a fresh destination. For Ace hosts add `--ace /absolute/path/to/staged-addon/Libs` pointing only to the modules the host loads. The builder inventories them. It does not install Ace.

Retain one compatible LibStub 2 and the LTT license. In `Addon_Vanilla.toc` (11509) and `Addon_Camelot.toc` (16001) or the equivalent nested XML, load these once and in order.

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
```

Load remaining dependencies before code that consumes them. CallbackHandler precedes Ace modules. Keep licenses and version records. Never depend on another addon to supply a library. Keep tests, skills, tools and review HTML outside the shipped folder.

## Check the provider

```lua
local _, ns = ...
local lib, why = ns.LTTProvider(16, "NewSettingsWindow", "NewProfilesPage")
if not lib then return nil, why end
```

Use dot calls. Check on construction. `missing` means no usable provider, `older` means the active minor is too low and a method name means that method is missing. Older helpers may check only one method. Inspect the helper or check one method per call. A failed lookup must leave unrelated features usable.

`Versions.lua` records the packaged copy. The active minor can come from another addon. The first copy at the same minor wins. A later upgrade replaces functions in place while existing controllers retain old closures. Compare embedded and active minors independently and verify the shipped hash. Never infer the winning commit from a minor alone.

| Need | Minimum for this behavior | Required API and dependency |
| --- | --- | --- |
| Standalone edit or button | 7 | `NewControl`. Raised Steel styles require 13. |
| Diagnostic snapshot | 13 for shared styling | `NewCopyWindow` and AceGUI with Frame, EditBox and MultiLineEditBox |
| Compact tracker without idle keyboard capture | 15 | `NewTracker`. Focus only on deliberate request. |
| Inline text or a progress meter | 15 | `NewMultiline` or `NewProgress`. On older copies keep a safe label or verified status control. |
| Shared profiles | 16 | `NewSettingsWindow`, `NewProfilesPage`, AceGUI, AceConfigRegistry and AceConfigDialog for ordinary pages |

Construct once per owning frame and refresh from real data. Keep IDs stable. Use `local gui = LibStub("AceGUI-3.0", true)` before `lib.NewCopyWindow(gui)`. Passing the lookup inline also passes the minor as options. Create companion windows only after the Blizzard frame exists. Respect combat restrictions and native controls.

## Settings and Profiles

Register one settings tree. Route every launcher into one window. Order Home, feature pages, then Addon with optional Advanced, Profiles and About. Ordinary registered pages may use Ace. A custom body supplies `render(body, width, window, height)` and returns its content height. Clear transient state with `window.OnLeave`. Re-read after changes. Never write during drawing.

For profile management insert `assert(lib.NewProfilesPage({read=readProfiles, apply=applyProfile}))` directly in `pages`. The ID and path segment `profiles` are reserved, case-insensitively. No inline Ace group, custom renderer, extra row, old settings window or second confirmation. If unavailable, explain the missing feature. Keep the other pages accessible.

```lua
-- Example snapshot returned by readProfiles(). Use the host's actual keys.
return {
    owner = db, active = "Default", character = "Branna - Realm",
    default = "Default", names = {"Default", "Raid", "Gathering"},
    deletable = {Gathering = true},
}
```

Read a fresh snapshot or return `nil, localizedReason` if locked. Keep `owner` stable until context changes. Omit hidden test profiles. Explicitly allow deletion of unused named profiles only. Protect assigned, reserved, shared, active and personal names, including other characters.

`applyProfile(op, key, from)` must recheck permissions and the active key just before writing. Return `true` or `false, localizedReason`. Preserve callbacks exactly once. The host can call AceDB directly or use equivalent native storage.

| Operation | Meaning | AceDB example |
| --- | --- | --- |
| `switch` | Select `key` | `db:SetProfile(key)` |
| `create` | Create a unique name with defaults and select it | `db:SetProfile(key)` after collision checks |
| `copy` | Replace active `from` with a copy of source `key` | `db:CopyProfile(key)` |
| `reset` | Restore the active profile's defaults | `db:ResetProfile()` |
| `delete` | Remove the still-unused named key | `db:DeleteProfile(key)` |

LTT asks once for switch, reset, copy and delete. Expect zero writes on Cancel, Escape, navigation, stale identity or revoked access. Verify the six shared rows, lock reasons, two characters, reload and rollback. Keep protected actions and unrelated character data independent.

## Verify the handoff

Use `python3 "$LTT/tools/inventory.py" "$ADDON" --verify "$ZIP"` on a trusted stage and final archive. Exercise affected actions on both simulated clients, then distinguish live checks for appearance, focus, taint and persistence. Automatic LTT CI runs the library in isolation. Real consumer matrices and inventories are manual. Report any missing environment, test or pin with its consequence.
