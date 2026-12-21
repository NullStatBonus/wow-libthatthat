# Standalone settings

Players see the addon emblem, title, active scope, optional Undo and Guide actions, and close button above a gold rule. The left rail groups pages. A stripe and arrow mark the current page. At less than 580 wide or 410 high, a dropdown replaces the rail. The selected page in the compact picker replaces the wide heading. Help stays above the scrolling body. Start custom pages with their content. [Choose a layout and test it](LAYOUT.md). Drag empty chrome to move, use the lower corner to resize, Alt+Up/Down to change pages and Escape outside combat to close. Keep native Blizzard surfaces intact.

## Navigation contract

By default, supply a localized Home page with ID `home`. It appears first. Feature pages keep their relative order. The final **Addon** section contains **Advanced** (when needed), **Profiles**, then **About**. Use IDs `advanced`, `profiles` and `about`. Hosts without a profile manager can omit Profiles. The library never creates missing pages. A missing Home returns `nil, "home"` before allocating a standalone window, so the original opener remains available.

Pass `addonTitle` for the localized Addon heading. Otherwise the library uses the group label on Profiles, About or Advanced in that priority order, then “Addon”. The sidebar, compact picker and keyboard navigation use the same order. Explicit deep links and reopening the last page still work. Host page tables stay unchanged.

Settings and companion windows expose `view.close`, the [shared Close button](CLOSE.md). Hover shows the client's localized Close hint. Clicking calls `view.Close()` for cleanup. Hosts with an older workaround should skip it when this handle exists.

For an author-defined structure, pass `pageOrder="given"` to `NewSettingsWindow`. It copies your order and group labels and opens on the first page, even without Home. The launcher follows that order for the categories you supply. With no categories it targets the first page. The smaller `NewSettings(parent,width,pages,"given")` accepts the same order. The reserved Profiles renderer still protects profile operations.

## Form presentation

Choose only the options your window needs. Omit them to keep the existing presentation.

```lua
local window = assert(lib.NewSettingsWindow({
    app=app, title=title, native=true, pages=pages, pageOrder="given",
    formLayout={actions="flow", headings="rule", maxWidth=520},
    personalProfiles=true,
}))
```

- `actions="flow"` groups consecutive visible action rows from the left, wrapping at the available width. Default groups each occupy a row and align right.
- `headings="rule"` gives each section a quiet heading and separator. Set `rule=false` on one heading to omit the line. Use `lib.NewSectionHeading(parent).Render(width,text[,rule])` in a custom page and advance by the returned height.
- `maxWidth` limits the width of `NewFormPage` and Profiles. Custom renderers still receive the available width. Values below 120 are rejected.
- Nested forms inherit the window's action and heading choices. An independent form can select them with `lib.NewForm(parent,items,changed,{actions="flow",headings="rule"})`. Neither window changes other addons.
- `personalProfiles=true` enables [personal profile labels](PROFILES.md#personal-profile-labels). It changes display only.

For local navigation, `NewControl` with `kind="tabs", tabStyle="underline"` measures the translated titles and wraps the tabs. Call `window.ScrollToTop()` when choosing a new destination that shares a scrolling page. Keep the selected tab and content on ordinary refresh.

## Rendered pages

On minor 17, pass `native=true` for pages that use LTT controls directly. This path never requests AceGUI, AceConfig or AceDBOptions. The [starter](../samples/starter/Main.lua) shows a working toggle, localized Home, standard Profiles and About.

```lua
local shell, why, pageID = lib.NewSettingsWindow({
    native=true, app=name, title=L.Title, addonTitle=L.Addon,
    pages={{id="home", title=L.Home, render=renderHome}},
})
if not shell then return nil, why, pageID end
shell.Open("home")
```

`renderHome(body, width, window, height)` creates controls once per body, refreshes them and returns the measured content height. An unbound or legacy page returns `nil, "renderer", pageID` at construction. A failed render offers Retry. Localize failures through `recovery`. Register cleanup with `window.OnLeave(fn, key)`. During cleanup, reopening or navigating returns `nil, "busy"`. Use `window.Guard(fn)` for callbacks that could outlive the current page.

Obtain the active provider and build [Profiles](PROFILES.md) and its window together. A descriptor created before a LibStub upgrade belongs to its earlier renderer. The new shell deliberately treats an unrecognized Profiles renderer as unavailable. Rebuild the descriptor from the active provider. Keep the current window if already mounted. AceDB manages the generated profiles. An addon with another existing store keeps its own writer.

## Related views on one page

Use `NewTabbedPage` when the player stays on one settings page and changes the controls beneath the heading. Each child supplies an ID, title and render function. Existing form pages work as children.

```lua
local display = assert(lib.NewTabbedPage({
    id = "display", title = "Display",
    tabs = {warningsPage, soundPage},
    scope = currentProfile,
}))
```

Pass `display` in the window's `pages`. The first tab opens by default. To support deep links, supply both `get()` and `set(id)`. Store the chosen ID in the addon and refresh the window after a change. A tab switch scrolls to the top and runs the previous child's `OnLeave` callbacks. Use the child's `Guard` for delayed work. Profiles stays a separate `NewProfilesPage`.

For independent providers, `lib.IntegrationPages(title, providers, {direct=true})` returns one page per provider under the group heading. Each keeps its `integrations/<id>` route. Map any old overview link to a provider in the addon. Show status and availability inside each page. Omit the option to retain the overview.

## Form pages

Try `/lttforms` in the [review addon](../samples/SettingsCheck.lua). Check Bank in Wrap. Expand the second group and confirm Bank is checked there too. Turn Icon tint off and back on. The locations survive. Reopen the same window from Game Settings → AddOns → LTT Forms. With the registry included, try cancelling and accepting Reset practice. No profile or game data changes.

Use `NewFormPage` for a measured page of [form fields](WIDGETS.md), headings, actions and sections. Use `render` for a custom layout like a browser or dashboard. Both live in the same window.

### Direct callbacks without Ace

Pass your existing data accessors. The first example needs only LibStub and LTT. `store` is the addon's existing settings object and `L` holds its translations.

```lua
local home = assert(lib.NewFormPage({
    id="home", title=L.Home, scope=function() return store.current end,
    items={
        {kind="multi", title=L.Locations, help=L.LocationHelp,
            choices={{id="bags", title=L.Bags}, {id="bank", title=L.Bank}},
            disabled=function()
                if not store.current.tint then return L.EnableTint end
            end,
            get=function(key) return store.current.marks[key] end,
            set=function(key, on) store.current.marks[key]=on end},
    },
}))
local window = assert(lib.NewSettingsWindow({
    native=true, app=name, title=L.Title, pages={home},
}))
window.Open("home")
```

Wrap shows each choice directly. For a longer list add `layout="expand", choose=L.ChooseLocations` to the same field. Its summary shows selected labels while collapsed. Each choice can supply `disabledReason`. Keys identify choices through reorder and resize. The scope callback must return the same token until the active data changes. Call `window.Refresh()` on an external change. Never focus an editor or a choice just because a page opened.

### Registered fields

Keep the [original callbacks](REGISTRY.md). Specify the fields and order in LTT. A bound group displays its heading. Name child fields explicitly. A description participates in the same visibility checks as its control. This lets a provider show either its help or the reason it is unavailable. The host can place native fields and its own LTT compositions beside registered fields.

```lua
local page = assert(lib.NewFormPage({
    app=app, registry=registry, id="plans", title=L.Plans,
    scope=function() return db.profile end,
    strings={disabled=L.Unavailable, empty=L.NoChoices,
        stale=L.SelectionChanged, failed=L.ActionFailed},
    items={
        {bind={"plans", "provider"}},
        {bind={"plans", "provider", "enabled"}, reason=L.NeedsProvider},
        {bind={"plans", "provider", "help"}},
        {bind={"plans", "remove"}, confirmTitle=L.Remove,
            target=function() return plans[selectedID] end},
    },
}))
```

Use a stable token for the current data owner and a separate token for the selected record. Return nil for a missing target. Supply both for a confirmation. The registered `confirm` callback can return a localized question for the current record. A fixed question uses `confirm=true` and `confirmText`. LTT owns the single prompt. Host code must still authorize the operation at execution time. A changed record, revision, page or owner cancels the pending write. Use [NewProfilesPage](PROFILES.md) for every profile operation.

The window can translate a missing-field report and offer Retry. Map the diagnostic to a known label. Keep raw errors out of player text.

```lua
local recovery = {
    retry=L.Retry,
    message=function(id, title, diagnostic)
        if type(diagnostic)=="string" and diagnostic:find("plans.provider.enabled",1,true) then
            return L.ProviderUnavailable
        end
        return L.PageUnavailable:format(title)
    end,
    report=function(id, phase, diagnostic)
        recordFailure(id, phase, diagnostic)
    end,
}
```

Pass `recovery=recovery` to `NewSettingsWindow`. Repair the source, call `registry.Notify(app)` and let the player retry. A malformed binding fails the page before exposing any partial editing surface. An unrelated page still works. [Category launchers](LAUNCHERS.md) and host slash commands should open this same window.

## Installation and lifetime

**Compatibility reference for older callers only.** The five addon migrations use `native=true` and [registered fields](#registered-fields). Keep one LTT window on error. The example below documents the previous AceConfigDialog path for existing callers that omit `native=true`.

Follow [packaging](INTEGRATION.md#package-a-copy). Load LibStub 2 once, LibThatThat and generated Versions.lua. Before constructing settings, load CallbackHandler-1.0, AceGUI-3.0 including widgets and AceConfig-3.0 including Registry and Dialog. Include AceConsole for AceConfigCmd when using the full bundle. For named Ace profiles load AceDB-3.0. The shared Profiles page does not require AceDBOptions. Keep Ace3 licenses with the addon. The tested Ace3 commit is `ac3d1225037e0dc74e025a72342c0f7824aae147` with GUI 41, Registry 22, Dialog 93 and DBOptions 17. Test any other embedded combination in both load orders. The panel, feature list and card helpers use native frames independently.

Register the existing tree once. Keep the original open function before routing slash commands or Blizzard launcher buttons. Build once per addon after registration and database initialization. Reuse the controller across opens. The constructor returns a controller or nil and a reason. For ordinary pages the caller can open the original page on construction failure. Profiles is always excluded from fallback. A failed render, unknown ID or legacy page closes the window and calls the supplied fallback once. Avoid a second fallback at the call site.

```lua
-- Existing app, localized L, db, originalOpen and tree are host-owned.
local lib = LibStub("LibThatThat-1.0", true)
local registry = LibStub("AceConfigRegistry-3.0", true)
-- readProfiles and applyProfile implement the host contract in PROFILES.md.
local window
if lib and lib.NewSettingsWindow and lib.NewProfilesPage and registry and registry:GetOptionsTable(app) then
    window = lib.NewSettingsWindow({
        app=app, title=addonTitle, icon=addonIcon, addonTitle=L["Addon"],
        scope=function() return db:GetCurrentProfile() end,
        guide={title=L["Guide"], run=function() guide.Open() end},
        undo={title=L["Undo"], enabled=canUndo, run=undo},
        fallback=function(id, reason) if id~="profiles" then originalOpen(id) end end,
        pages={
            {id="home", title=L["Home"], group=L["Setup"], help=L["Choose features"]},
            {id="sound", title=L["Sound"], sub=true, path={"appearance","sound"}},
            assert(lib.NewProfilesPage({read=readProfiles, apply=applyProfile})),
            {id="report", title=L["Report"], render=function(body,width,view)
                -- Reuse host controls, return measured content height in pixels.
                return report.Draw(body,width,view.Refresh)
            end},
            {id="advanced", title=L["Advanced"], legacy=true},
            {id="about", title=L["About"]},
        },
    })
end
local function open(id)
    if not window and id=="profiles" then return nil,"NewProfilesPage required" end
    if not window then return originalOpen(id) end
    return window.Open(id)
end
```

Use dot calls. Open(id) defaults to the previous or first page. Select(id) also opens a closed window. Refresh() redraws only a visible page. Close() hides the frame, releases pooled Ace widgets, cancels pending refresh and unregisters changes. The window retains its host-owned page bodies, position and size in memory. Access window.frame for visibility, window.id for the page and window.surface for chrome. Treat pane children as private. Pass width, height, parent or rgb to override the default 940 × 620, UIParent and charcoal fill. Minimum size is 340 × 270.

## Page contract

For searchable groups with item details, use [NewCollectionPage](COLLECTIONS.md). The fourth render argument supplies the available height.

| Input | Presentation and behavior |
| --- | --- |
| Page descriptors | Unique nonblank id and title, optional group, sub, help. Use localized labels. Include only pages the host permits. Group headings are visual. |
| AceConfig group | path defaults to {id}. Pass the full existing group key sequence for nested pages. AceConfigDialog resolves the registered tree, inheritance, method handlers, info path, order, dynamic values, validation, confirmation and visibility. Keep restrictions on the controls themselves. |
| Flat groups | Ordinary checkboxes, color pickers, sliders, dropdowns and edits share the [custom row](WIDGETS.md) grid. At 400 pixels of usable content, wrapped labels and help sit left and controls share a right edge before fixed unit and reset slots. Below 400, controls stack below the text. Static descriptions appear inline. Ace retains dynamic tooltips, validation and input handling. The original checkbox spans label and mark. Buttons, headers, grouped choices, image toggles and multiselect keep their native layout. Cards and collection marks remain integrated. This private layout restores Ace anchors and captions before reuse. |
| Nested groups, plugins, custom widgets | Dialog retains its own tree, tabs, inline groups and callbacks. Use legacy=true when a control relies on a particular original parent, full-tree navigation or unsupported lifecycle. |
| Independent toggle cards | Set page.cards to ordered {id,title,description} records matching unique direct boolean toggle keys. Place them together in option order. Every option must be visible and have GetValue. If any is absent, ambiguous or tri-state the page keeps its original controls. Supply localized stable card copy. For dynamic labels leave the original controls. |
| Custom body | render(body,width,view) owns children and returns nonnegative height. It can run on every resize. Allocate once per body, reflow and hide unused controls. Stop timers or previews on body visibility loss. Native pages may use an app name without a registered tree. Register any Ace groups normally. |
| Notifications | Use Registry:NotifyChange(app) for external edits or profile changes. Changes coalesce to the next tick while visible. Standard EditBox drafts survive a same-page, same-scope refresh. Supply a unique scope string per profile. Custom inputs own focus, validation and drafts. |

Keep storage in the host. A getter must tolerate absent keys without creating defaults on read. Do not run a setter in render, a sizing hook or a notification. Let Dialog deliver a user edit. Do not invoke it again in a refresh handler. It owns its error handling and confirmations. Backend errors caught by Ace itself may require explicit legacy routing.

## Profiles and shared components

On minor 16 use [NewProfilesPage](PROFILES.md) for all five integrations. It supplies the entire Profiles descriptor and all prompts. Preserve host checks and approved operations. Do not render profiles through Ace or a custom body. A registered `profiles` path without the descriptor shows an unavailable notice. Protect all host fallback routes. Keep one database.

```lua
local features = assert(lib.NewFeaturePage({
    {id="sound", title=L["Sound"], description=L["Choose alert sounds"],
     status=currentSound},
    {id="preview", title=L["Preview"], description=L["Play a sample"],
     enabled=canPreview, run=preview},
}, ns.LibThatThatPins, aboutStrings))
-- Use {id="about",title=L["About"],render=features} in pages.
local panel, layers = lib.NewPanel(parent, {0,0,0})
panel:SetAllPoints(parent)
layers.text, layers.icon = titleRegion, iconRegion
lib.ApplySurface(layers, 0, 1, .8)
local deck = assert(lib.NewChoiceCards(panel, choices, read, change, false))
deck.frame:SetPoint("TOPLEFT", 12, -40)
local height = deck.Refresh(availableWidth)
```

NewFeaturePage returns a renderer. Omit both diagnostics arguments for an integrations overview. Rows open the matching page or invoke run. Optional status() returns text and enabled() controls access. Use [NewAbout](INTEGRATION.md#about-and-diagnostics) strings for expandable diagnostics. NewPanel returns a frame plus fill and edge targets. Keep the title, controls and icons outside any background-only fade. Supply text and icon targets for independent opacity.

NewChoiceCards takes unique {id,title,description} entries. read(id) returns selected and disabled. change(id,nextSelected) runs once on an eligible click. Use false for a single non-deselectable choice, true for independent toggles. Refresh after the host accepts or rejects a change. Cards share the tallest measured height and stack below 164 pixels per choice. Selection includes a mark and a stripe. Use ordinary compact rows for routine settings.

## Verification

Run `make test` and `make test-ace ACE_LIBS=/path/to/Libs` with an unmodified Ace3 tree. The second target creates a disposable addon and runs CheckThat on both clients. See [adoption gates](ADOPTION.md) for native verification and rollback. Keep screenshots, local profiles and timing reports out of Git.
