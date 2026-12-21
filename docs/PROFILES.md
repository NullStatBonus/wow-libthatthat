# Profiles in LibThatThat

The host owns its data and permission checks. LTT owns all six rows, prompts, navigation cleanup and compact layout. The shared labels follow the game locale (English and German today, English fallback). Keep localized addon names, scope text and domain errors in the host.

## Personal profile labels

The default displays escaped profile keys. To show character names on the page, in the picker and in confirmations, set `personalProfiles=true` on the settings window. Use `lib.ProfileDisplayName(activeKey,characterKey,savedByKey)` for a matching header. Supply the same character key and set of saved names that the page sees. This returns a display string with literal pipes escaped. Keep the original key for reads and writes.

Only an identified personal key qualifies. The helper uses first and last names on regional clients or a character and realm on Era. Ambiguous names and unavailable identity fall back to the original label. It never rewrites custom names or saved assignments.

## Mount once

Audit existing profile storage, locks, callbacks, test settings and entry points first. See the [working AceDB adapter](../samples/starter/Main.lua) and [settings window](SETTINGS.md). Resolve the active provider after initialization.

```lua
local lib, why = ns.LTTProvider(16, "NewSettingsWindow", "NewProfilesPage")
if not lib then return nil, why end
local profiles = assert(lib.NewProfilesPage({read=readProfiles, apply=applyProfile}))
local window = assert(lib.NewSettingsWindow({
    app=app, title=title, addonTitle=L.Addon, scope=currentScope,
    pages={home, features, advanced, profiles, about},
}))
return window.Open("profiles")
```

Supply actual page descriptors in a dense array. Omit optional pages entirely. The default page order is Home, features, optional Advanced, Profiles and About. Use `pageOrder="given"` for your own order. Reuse this window for sidebar, search, slash commands and Blizzard launchers. Insert the descriptor directly. Do not add a path, a second renderer, custom buttons or host-specific rows. `NewProfilesPage` returns `nil, "profiles"` for missing callbacks. **No Ace-rendered Profiles on any route.** Remove the visible AceDBOptions group, custom renderer and legacy opener. Do not include Profiles as an inline subgroup on another page. `ProfileOptions` remains callable for compatibility with code that needs the table. It does not authorize an Ace UI.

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

## Verify in each addon

Use the approved interactive layout with representative host data in the addon review before implementation. Verify narrow and wide layouts, long names, locks, empty menus, deep links and keyboard escape. Count prompts, accepted writes and side effects. Expect one decision and one approved operation, zero changes on cancel, Escape, close, navigation, lock, changed owner, changed active profile or lost eligibility. Check reload, other characters and rollback. Run both CheckThat clients and mixed load orders. Record native input, appearance, taint and persistence separately.
