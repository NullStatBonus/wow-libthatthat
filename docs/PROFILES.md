# Profiles in LibThatThat 1.0.16

Give players the same six controls wherever they manage profiles. LTT draws the rows, handles confirmations and clears pending actions when the player leaves. Your addon owns the data and permissions. The shared labels follow the game locale (English and German today, English fallback). Keep localized addon names, scope text and domain errors in the host.

![Shared Profiles page showing all six rows in a Closest Vendor browser example](images/profiles.png)

*Approved browser layout.* The active name and available choices come from the host. All six rows come from the same descriptor.

## Mount once

If you currently pass `{id="profiles", path={"profiles"}}`, replace that entire entry. Remove any custom rendering branch and inline Profiles group. Keep the existing database, test locks and change callbacks. Route every launcher to the same settings window.

Audit existing profile storage, locks, callbacks, test settings and entry points first. See the [working AceDB adapter](../samples/starter/Main.lua) and [settings window](SETTINGS.md). Resolve the active provider after initialization.

```lua
local lib, why = ns.LTTProvider(16, "NewSettingsWindow", "NewProfilesPage")
if not lib then return nil, why end
local profiles = assert(lib.NewProfilesPage({read=readProfiles, apply=applyProfile}))
local window = assert(lib.NewSettingsWindow({
    app=app, title=title, addonTitle=L.Addon, scope=currentScope,
    pages={home, appearance, advanced, profiles, about},
}))
return window.Open("profiles")
```

Supply actual page descriptors in a dense array. Omit optional pages entirely. Keep Home first, then features, then Addon with optional Advanced, Profiles and About. Reuse this window for sidebar, search, slash commands and Blizzard launchers. Insert the descriptor directly. Do not add a path, a second renderer, custom buttons or host-specific rows. `NewProfilesPage` returns `nil, "profiles"` for missing callbacks. **No Ace-rendered Profiles on any route.** Remove the visible AceDBOptions group, custom renderer and legacy opener. Do not include Profiles as an inline subgroup on another page. `ProfileOptions` remains callable for compatibility with code that needs the table. It does not authorize an Ace UI.

Minor 16 reserves the `profiles` page ID and any path segment named `profiles`, case-insensitively. Registered, custom and legacy descriptors without the shared renderer show an unavailable notice. A missing Profiles link returns `nil, "NewProfilesPage required"` without invoking the fallback. With an older or incomplete provider explain the missing feature and leave Home and other supported settings usable. Check older hosts sharing the same LibStub winner before rolling out. Existing windows created by older library code keep their original controllers until rebuilt.

## Read without writing

`read()` returns a fresh snapshot, or `nil, localizedReason` to lock management. No implicit writes, initialization on draw or mutations of Ace tables. Example with raw keys follows.

```lua
return {
    owner=db, active="Default", character="Branna - Realm", default="Default",
    names={"Default", "Raid", "Gathering"}, deletable={Gathering=true},
}
```

- `owner` is a stable identity for this store and context. Change it when changing data sets or invalidating pending work. `active`, `character` and optional `default` are raw nonempty strings. The shared key defaults to `Default`.
- `names` lists saved keys eligible for selection. Exclude hidden or reserved profiles. LTT includes active, shared and character keys for switching. Switching to an unsaved character or shared key may initialize it. Copy uses only saved, inactive sources.
- `deletable` is a positive allowlist. Exclude every assigned key, other characters' personal profiles and all reserved keys. Missing entries are protected. Active, shared and current character keys are always protected. Empty copy and delete menus are disabled.
- On a lock, supply a reason and refresh. On external changes, notify the registry or call `window.Refresh()`. Keep profile-only restrictions, character data and ongoing work intact.

## Apply once

`apply(op, key, from)` receives raw keys. Recheck permissions, source, destination and actual usage immediately before writing. Return `true` on success, or `false, localizedReason` without changing data. Preserve existing callbacks once. A rejected operation is never retried automatically.

| Section | Row | Action after approval |
| --- | --- | --- |
| Current Profile | Active name and Switch profile | `switch` to personal, or back to shared when personal is active |
| | Reset Profile | `reset` the active profile to addon defaults |
| Choose a profile | New and Okay | `create` and select a fresh profile with defaults on Okay or Enter |
| | Existing Profiles | `switch` to the selected key without copying |
| Manage profiles | Copy From | `copy` from `key` into `from`, leaving the source intact |
| | Delete a Profile | `delete` the selected unused key |

LTT alone asks once for Switch, Reset, Copy and Delete. Create trims and rejects empty, duplicate, over-50-character, control or pipe-containing names. Validate host-specific and localized collisions too. Never silently replace data.

For AceDB use `SetProfile`, `ResetProfile`, `CopyProfile` and `DeleteProfile` directly after the host checks. AceDB itself displays no dialog. Do not open AceConfigDialog, click registered controls, call their confirmation wrappers or disable their metadata globally. A native store provides equivalent operations without a second database. Keep unrelated Save As or export actions outside this page.

![Single Reset Profile confirmation naming Branna and explaining which characters lose settings, with Cancel and Reset Profile](images/confirm.png)

*Reset in the browser example.* Cancel must leave both the active profile and its values unchanged. A second prompt usually means a registered handler is still opening the Ace dialog.

## Verify in each addon

Use the approved interactive layout with representative host data in the addon review before implementation. Verify narrow and wide layouts, long names, locks, empty menus, deep links and keyboard escape. Count prompts, accepted writes and side effects. Expect one decision and one approved operation, zero changes on cancel, Escape, close, navigation, lock, changed owner, changed active profile or lost eligibility. Check reload, other characters and rollback. Run both CheckThat clients and mixed load orders. Record native input, appearance, taint and persistence separately.
