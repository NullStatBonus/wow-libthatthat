# Profiles in LibThatThat

Give players the same six profile controls across every LTT addon. LTT draws the rows, manages confirmations and clears pending actions when the player leaves the page, while your addon keeps full ownership of the database and permissions. Shared row labels follow the game locale (English and German today, with English fallback), while your addon supplies localized addon names, scope text and domain errors.

![TrailKit settings Profiles page showing all six shared rows for switching, resetting, creating, choosing, copying and deleting profiles](../skills/ltt-addon-quickstart/assets/images/skill-profile.png)

*Illustrative TrailKit browser mockup.* The active profile name and available choices come from your addon, and all six rows come from one `NewProfilesPage` descriptor.

## Personal profile labels

The default displays escaped profile keys. To show character names on the page, in the picker and in confirmations, set `personalProfiles=true` on the settings window. Use `lib.ProfileDisplayName(activeKey,characterKey,savedByKey)` for a matching header. Supply the same character key and set of saved names that the page sees. This returns a display string with literal pipes escaped. Keep the original key for reads and writes.

Only an identified personal key qualifies. The helper uses first and last names on regional clients or a character and realm on Era. Ambiguous names and unavailable identity fall back to the original label. It never rewrites custom names or saved assignments.

## Mount once

If your settings window currently passes `{id="profiles", path={"profiles"}}`, replace that entire entry with `NewProfilesPage`. Delete any custom Profiles renderer and any inline Ace Profiles group while keeping your existing database, test locks and change callbacks intact. Route every slash command and launcher to the same settings window.

Audit your existing profile storage, locks, callbacks and entry points before editing. See the [working AceDB adapter](../samples/starter/Main.lua) and [settings window](SETTINGS.md). Resolve the active provider after initialization.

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

Pass real page descriptors in a dense array and omit optional pages completely. By default, keep Home first, then feature pages, then Addon with optional Advanced, Profiles and About. Use `pageOrder="given"` for a custom order. Reuse this window for the sidebar, search, slash commands and Blizzard launchers. Insert the `profiles` descriptor directly with no `path`, custom renderer, extra row or host-specific button. `NewProfilesPage` returns `nil, "profiles"` when `read` or `apply` is missing. **Never render Profiles through Ace on any route.** Remove the visible `AceDBOptions` group, custom renderer and legacy opener, and never nest Profiles as an inline subgroup on another page. `ProfileOptions` remains callable for code that inspects the table, but it does not authorize an Ace UI.

Minor 16 reserves the `profiles` page ID and any path segment named `profiles`, case-insensitively. Registered, custom and legacy descriptors without `NewProfilesPage` display an unavailable notice. Opening a missing Profiles link returns `nil, "NewProfilesPage required"` without invoking your fallback. On an older or incomplete provider, explain the missing feature and keep Home and other supported pages working. Check older addons sharing the same LibStub winner before rollout, since existing windows created by older library code keep their original controllers until rebuilt.

## Read without writing

`read()` must return a fresh snapshot table, or `nil, localizedReason` when profile management is locked. Never write saved data, initialize profiles or mutate Ace tables during draw.

```lua
return {
    owner=db, active="Default", character="Branna - Realm", default="Default",
    names={"Default", "Raid", "Gathering"}, deletable={Gathering=true},
}
```

- `owner` is a stable identity for the backing store and context. Change it when switching datasets or invalidating pending prompts. `active`, `character` and optional `default` are raw nonempty strings, with the shared key defaulting to `Default`.
- `names` lists saved profile keys eligible for selection, excluding hidden or reserved profiles. LTT includes active, shared and character keys for switching (switching to an unsaved character or shared key may initialize it), while Copy lists only saved, inactive sources.
- `deletable` is a strict allowlist. Exclude every assigned key, other characters' personal profiles and all reserved keys. Omitted entries stay protected, and active, shared and current character keys are always protected. Empty Copy and Delete menus disable automatically.
- On a lock, return a localized reason and refresh. After external changes, notify AceConfigRegistry or call `window.Refresh()`. Keep profile-only locks, character data and ongoing work intact.

## Apply once

`apply(op, key, from)` receives raw profile keys. Recheck permissions, source, destination and live usage immediately before writing, then return `true` on success or `false, localizedReason` with zero mutations. Fire your existing profile callbacks once. LTT never retries a rejected operation automatically.

| Section | Row | Action after approval |
| --- | --- | --- |
| Current Profile | Active name and Switch profile | `switch` to personal, or back to shared when personal is active |
| | Reset Profile | `reset` the active profile to addon defaults |
| Choose a profile | New and Okay | `create` and select a fresh profile with defaults on Okay or Enter |
| | Existing Profiles | `switch` to the selected key without copying |
| Manage profiles | Copy From | `copy` from `key` into `from`, leaving the source intact |
| | Delete a Profile | `delete` the selected unused key |

LTT asks once for Switch, Reset, Copy and Delete. Create trims input and rejects empty, duplicate, over-50-character, control or pipe-containing names. Check host-specific and localized collisions in `apply` as well, and never overwrite data silently.

With AceDB, call `SetProfile`, `ResetProfile`, `CopyProfile` and `DeleteProfile` directly after your checks. AceDB itself never opens a dialog. Never open `AceConfigDialog`, click registered controls, call Ace confirmation wrappers or disable Ace metadata globally. A native store provides equivalent operations without a second database. Keep unrelated Save As or export actions off this page.

![TrailKit mockup asking whether to reset Default, with Cancel first](images/confirm.png)

*Illustrative TrailKit browser mockup.* Choosing **Cancel** leaves both the active profile and its settings unchanged. If you ever see two confirmations for one action, a registered Ace handler or host wrapper is still opening its own dialog.

## Verify in each addon

Preview the interactive layout with representative fictional data and get approval before editing Lua. Test narrow and wide widths, long profile names, lock reasons, empty menus, deep links and Escape. Count confirmations, writes and side effects to confirm one decision and one approved write, with zero writes on Cancel, Escape, close, navigation, lock, changed owner, changed active profile or lost eligibility. Verify `/reload`, a second character and rollback, run both CheckThat clients and mixed load orders, and record native input, appearance, taint and persistence separately.
