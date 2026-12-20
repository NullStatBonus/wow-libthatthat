# Integrate an existing addon

This self-contained reference works offline with the installed skill alone. Use [player tasks](player-tasks.md) for tested widget recipes and [TrailKit](first-addon.md) for new projects, tool setup and browser approval.

## Audit first

Before editing any existing addon, trace every slash command, event and Blizzard launcher to its frame, getter and writer. Flag direct Ace rendering, duplicated wrappers, access to pooled frames and native exceptions. For each finding, record the player's expected result, current file and symbol, proposed public API, code to delete, retained host responsibilities and one observable check per client. Mark anything you cannot observe directly as unknown.

Consider a scan view on an addon pinned to minor 14. If an existing label already displays counts accurately, keep that label and the host scheduler. Because [`NewProgress`](player-tasks.md#scan) requires minor 15, recommend it only after an approved upgrade. A simulated bar in a mockup never proves the installed addon can create one.

## Stage one copy

Target **1.0.16**, LibStub major `LibThatThat-1.0`, minor **16**. The [published source](https://github.com/NullStatBonus/wow-libthatthat/blob/617f688f80f56a14695883863dc699a361852948/LibThatThat-1.0.lua) is `617f688f80f56a14695883863dc699a361852948` with runtime SHA-256 `d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43`.

Start from a clean LTT checkout at that full Git commit. From a separate build directory run `python3 "$LTT/tools/embed.py" ltt-stage --revision "$PIN"` into a fresh destination. For Ace hosts, append `--ace /absolute/path/to/staged-addon/Libs` pointing only at the Ace modules your manifests actually load. That flag inventories those modules in `Versions.lua` without installing extra files.

Keep one compatible LibStub 2 and the LTT license in the package. In both `Addon_Vanilla.toc` (11509) and `Addon_Camelot.toc` (16001), or the equivalent nested XML, load these three files once in order.

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
```

Load remaining dependencies before any file that calls them, with CallbackHandler ahead of Ace modules. Keep licenses and version records alongside the libraries. Never rely on another addon to supply a library, and keep tests, skills, tools and review HTML outside the shipped addon folder.

## Check the provider

```lua
local _, ns = ...
local lib, why = ns.LTTProvider(16, "NewSettingsWindow", "NewProfilesPage")
if not lib then return nil, why end
```

Use dot calls and check at construction time. A failed lookup must leave unrelated addon features usable.

- **`missing`** means LibStub found no usable `LibThatThat-1.0` provider. Verify both TOC manifests load `LibStub.lua`, `LibThatThat-1.0.lua` and `Versions.lua` in order.
- **`older`** means the active LibStub minor is lower than requested. Check your embedded copy and test with only your addon enabled.
- **A method name** means that function is absent from the active provider. Older consumer helpers sometimes check only one method, so inspect the helper or check every required method explicitly.

`Versions.lua` records what your addon packaged, while the active minor at runtime may come from another addon. The first copy at the same minor wins, and a later upgrade replaces functions in place while existing controllers retain their original closures. Compare embedded and active minors separately, verify the shipped SHA-256 hash and never infer the winning commit from a minor alone.

| Need | Minimum minor | Required API and dependency |
| --- | --- | --- |
| Standalone edit or button | 7 | `NewControl`. Raised Steel styles require 13. |
| Diagnostic snapshot | 13 for shared styling | `NewCopyWindow` plus AceGUI with Frame, EditBox and MultiLineEditBox |
| Compact tracker without idle keyboard capture | 15 | `NewTracker`. Focus only on deliberate player action. |
| Inline history or a progress meter | 15 | `NewMultiline` or `NewProgress`. On older copies keep a safe label or verified status control. |
| Shared profiles | 16 | `NewSettingsWindow`, `NewProfilesPage`, AceGUI, AceConfigRegistry and AceConfigDialog for ordinary pages |

Construct once per owning frame and refresh from authoritative host data using stable string IDs. Always assign `local gui = LibStub("AceGUI-3.0", true)` before calling `lib.NewCopyWindow(gui)` so the minor is not passed as `options`. Create companion windows only after their Blizzard host frame exists, and respect combat restrictions and native controls.

## Settings and Profiles

Register one AceConfig tree and route every launcher into one settings window. Order pages as Home, feature pages, then Addon containing optional Advanced, Profiles and About. A page with only a registered path hands its fields to AceConfigDialog. For a consistent LTT appearance, compose shared forms and controls in each page renderer, including integration subpages. A custom body implements `render(body, width, window, height)` and returns its measured content height. Clear transient state in `window.OnLeave`, re-read after changes and never write saved data during drawing.

For profile management, insert `assert(lib.NewProfilesPage({read=readProfiles, apply=applyProfile}))` directly into `pages`. Both the ID and any path segment named `profiles` are reserved, case-insensitively. Never use an inline Ace group, custom renderer, extra row, old settings window or second confirmation. If `NewProfilesPage` is unavailable, explain the missing feature and keep other pages accessible.

```lua
-- Example snapshot returned by readProfiles(). Use the host's actual keys.
return {
    owner = db, active = "Default", character = "Branna - Realm",
    default = "Default", names = {"Default", "Raid", "Gathering"},
    deletable = {Gathering = true},
}
```

Return a fresh snapshot from `readProfiles()`, or return `nil, localizedReason` when profile management is locked. Keep `owner` stable until the backing store or context changes. Omit hidden test profiles, and mark only unused named profiles in `deletable`. Always protect assigned, reserved, shared, active and personal names, including other characters.

`applyProfile(op, key, from)` must recheck permissions and the active key right before writing, then return `true` or `false, localizedReason` while firing callbacks exactly once. Call AceDB methods directly or run equivalent native store operations.

| Operation | Meaning | AceDB example |
| --- | --- | --- |
| `switch` | Select `key` | `db:SetProfile(key)` |
| `create` | Create a unique name with defaults and select it | `db:SetProfile(key)` after collision checks |
| `copy` | Replace active `from` with a copy of source `key` | `db:CopyProfile(key)` |
| `reset` | Restore the active profile's defaults | `db:ResetProfile()` |
| `delete` | Remove the still-unused named key | `db:DeleteProfile(key)` |

LTT asks once for switch, reset, copy and delete. Expect zero writes on Cancel, Escape, navigation, stale identity or revoked access. Verify the six shared rows, lock reasons, two characters, reload and rollback while keeping protected actions and unrelated character data independent.

## Verify the handoff

Run `python3 "$LTT/tools/inventory.py" "$ADDON" --verify "$ZIP"` against the trusted stage and final archive. Exercise every affected action on both simulated clients, then record live client checks separately for appearance, focus, taint and persistence. LTT's automatic CI tests the library in isolation, while real consumer matrices and inventories are manual. Report any missing environment, test or pin along with what remains unverified.
