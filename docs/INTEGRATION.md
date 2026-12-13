# Integrate LibThatThat-1.0 minor 3

Use one reviewed pin and ship one complete change per addon. The [preview](../preview.html) shows the requested product experience. The shared library implements presentation primitives. Each addon session supplies its domain-specific pages, content and actions.

## Package a copy

Use Git and Python 3.9+ at build time. A player needs only the resulting addon. Choose a reviewed 40-character SHA from the private repository and save it in the consumer build configuration. Do not resolve a moving branch during packaging.

```sh
git clone https://github.com/NullStatBonus/wow-libthatthat.git
cd wow-libthatthat
git checkout --detach "$PIN"
python3 tools/embed.py build/embed --revision "$PIN" --ace /path/to/host/Libs
```

Omit `--ace` for a host without Ace3. Point it at the exact module tree you ship and load. The builder reads nested Ace*-3.0.lua declarations, including AceConfig submodules. It rejects unrecognized declarations and duplicates. A partially loaded upstream Ace distribution will overstate the inventory. Stage only loaded modules. Check versions against the packaged manifests.

The builder checks HEAD and source bytes against the requested revision and [checksums](../SHA256SUMS), then writes into a new directory. Review the tool in a clean checkout. Record the tag when available, full commit, checksums and license in the addon repository. Keep credentials outside the package. Check in the verified output if downstream builds lack private repository access.

Merge the generated Libs tree into the addon staging tree. Compare an existing LibStub with the pinned copy before reusing it. Include the MIT file beside the library. Load the following scripts once per addon in both the Vanilla and Camelot manifests, before host initialization. Keep existing Ace modules in dependency order and load AceGUI widgets before opening copy windows.

```text
Libs/LibStub/LibStub.lua
Libs/LibThatThat-1.0/LibThatThat-1.0.lua
Libs/LibThatThat-1.0/Versions.lua
```

For XML use Script file entries in the same order. The generated Versions.lua runs even when a newer library wins. It writes only to the addon's private namespace. [Package examples](../tests/packages.py) cover both formats.

## Bind the UI

Use [samples/Integration.lua](../samples/Integration.lua) as a host adapter. Copy it into the host or adapt its functions. Load it after Versions.lua. Use dot calls throughout. Provide two host-created frames, a settings viewport and a toast anchor. The following example assumes an English locale and an existing profile accessor. Substitute localized strings and the addon's existing keys and setters.

```lua
local _, ns = ...
if not ns.presentation then return end -- retain the host's unavailable state
local pages, choices, stack, about = ns.presentation(settingsFrame, toastAnchor, 640, {
    alerts = "Notifications", scope = "Current profile",
    about = "About", version = addonName .. " " .. addonVersion,
    options = {
        {id="toast", title="Compact toast", description="Show a short alert beside your tracker."},
        {id="chat", title="Chat", description="Keep messages in the chat history."},
    },
    read = function() return currentProfile().notification end,
    choose = function(id) return setNotification(id) end,
    labels = {libraries="Library versions", embedded="Embedded", active="Active",
        missing="Missing", older="Older", newer="Newer", matching="Matching"},
})
assert(stack.Render({{text="Arcanite Bar × 1", icon=134459, accent={0.3,0.7,1}}}, 0.8, 1, 1))
```

The icon argument is a texture ID or path. Resolve item icons in the host. Build controls once per owning frame and refresh through host events. Never construct new frames on every notification. Keep controls inside a suitably sized or scrolling host viewport. The width supplied at construction is the layout width in UI units.

| Call | Contract |
|---|---|
| `NewSettings(parent, width, pages)` | Width ≥400. Give each page a unique string id, title and scope. First page opens. Attach controls to `content[id]` using returned `width`. Call `Select(id)` to navigate. Invalid IDs leave the current pane intact. |
| `NewChoices(parent, width, entries, read, choose)` | Width ≥120. Each key choice has id, title and description. Selection comes from read() after every click, including rejection. Call Refresh() after a profile switch. Buttons and total height are exposed. Keep routine controls compact. |
| `NewActions(parent, width, actions)` | One row of equal buttons with 8-unit gaps. Supply id, title and run per action. Allow ≥88 units per button plus gaps. Anchor the row beside previews or below the moving surface. Host owns lock, reset and confirmation behavior. |
| `NewToastStack(parent, width, capacity)` | Width ≥120. Render a dense array in display order plus background, text and icon alpha in [0,1]. Each row needs text, with optional icon and RGB accent. Rows wrap, use 28-unit icons and 8-unit gaps. Invalid snapshots are rejected before rendering. Render an empty list to clear. Host owns expiry, priority and capacity decisions. |
| `LibraryVersions(pins)` | Fresh rows with major, embedded, active, status, embedded revision and file sha256. Status is matching, newer, older or missing. Never derive a loaded commit from a minor. |
| `VersionReport(pins)` | Generate multiline diagnostic text with embedded SHA-256, known source revision, active minor and comparison status. |
| `NewAbout(parent, width, pins, strings)` | Width ≥180. First pin stays visible. Toggle shows module minors and known source revision. Refresh() queries LibStub again. Use the page scope for addon version. |
| `ApplySurface`, `NewMove`, `NewCopyWindow` | See [opacity and move callbacks](../README.md#surface) and [copy contract](../RETROFIT.md). |

Use dense lists, valid WoW frames and synchronous callbacks. Invalid documented inputs normally return nil and a reason. Native frame failures and host callback errors may throw. Surface failures can leave partial updates. Redraw from the authoritative profile. Apply the user's existing opacity and display preferences before defaults. Show alternative vendor arrows, Shift explanations and trade decisions in host code.

## About and diagnostics

Keep LibThatThat visible without a command. The expanded list must include every Ace3 library actually loaded by the addon. Append `ns.versionReport()` to redacted diagnostic text before opening the copy window. Leave importable data untouched. The summary shows the embedded revision when known. The report includes full embedded hashes. A newer active revision can come from another addon. Missing helper or GUI support must leave an actionable host status or fallback.

## Release checklist

- [ ] Review the [addon issue](../openspec/changes/plan-addon-adoption/tasks.md), OpenSpec change, approved scenes and current profile behavior. Include all required settings, notifications, positioning, About and diagnostics in the same release.
- [ ] Package independently on both clients. Test both mixed-version orders, disabled peers and reload. Compare embedded metadata with actual files, then open About and export diagnostics after a later upgrade.
- [ ] Exercise long translations, small UI scales, keyboard and mouse, profile changes, combat, stale callbacks, canceled and confirmed moves, notification expiry and clipboard fidelity. Check for taint and unexpected writes.
- [ ] Run native regression tests, offline fixtures and independent Conftest holdouts. Report screenshots, measured overhead and outstanding live checks. Preserve data and settings through rollback.
- [ ] Roll back host calls and package pins together. Reload, verify existing SavedVariables and test with a newer copy still active. A lower embedded minor cannot downgrade an existing registry entry.
