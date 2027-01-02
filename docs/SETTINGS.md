# Standalone settings

Players see the addon emblem, title, active scope, optional Undo and Guide actions, and close button above a gold rule. The left rail groups pages. A stripe and arrow mark the current page. At less than 580 wide or 410 high, a dropdown replaces the rail. The selected page in the compact picker replaces the wide heading. Help stays above the scrolling body. Start custom pages with their content. [Choose a layout and test it](LAYOUT.md) and follow the [Settings standard](SETTINGS-STANDARD.md). Drag empty chrome to move, use the lower corner to resize, Alt+Up/Down to change pages and Escape outside combat to close. Keep native Blizzard surfaces intact.

## Navigation contract

By default, supply a localized Home page with ID `home`. It appears first in navigation. Call `window.Open("home")` to go there explicitly. Feature pages keep the order you pass them. The final **Addon** section holds **Advanced** (optional), **Profiles**, then **About**, using IDs `advanced`, `profiles` and `about`. Addons without a profile manager may omit Profiles. LTT never invents missing pages, and a missing `home` page returns `nil, "home"` before allocating a window so your original opener remains usable.

Pass `addonTitle` for the localized Addon section heading. When omitted, LTT reads the group label from Profiles, About or Advanced in that order, falling back to “Addon”. The sidebar, compact picker and keyboard navigation share one order. Deep links and reopening the last page work automatically, and your page tables stay untouched.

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
- **Window sizing and chrome**: Pass `width`, `height`, `parent`, `rgb`, `buttonStyle`, or `closeStyle` on `NewSettingsWindow` to override the defaults (`940 × 620`, `UIParent`, charcoal fill `{0.055, 0.059, 0.067}`, `"steel"` buttons, `"slate"` close button; minimum size `340 × 270`). Use `window.surface.SetEdgeColor(r, g, b)` to recolor the 1px border, and treat pane children as private.

For local navigation, `NewControl` with `kind="tabs", tabStyle="underline"` measures the translated titles and wraps the tabs. Call `window.ScrollToTop()` when choosing a new destination that shares a scrolling page. Keep the selected tab and content on ordinary refresh.

## Who draws the page?

Look at each page descriptor before you choose a migration path.

| Descriptor | What the player sees |
| --- | --- |
| `{id="home", title=L["Home"]}` with a registered group | LTT navigation around AceConfigDialog fields. Adding choice cards still leaves the other fields in Ace. |
| `{id="home", title=L["Home"], render=drawHome}` | Your renderer builds the page. Use [shared forms and controls](SHARED.md) for the standard LTT appearance. |
| `lib.NewProfilesPage({read=readProfiles, apply=applyProfile})` | LTT draws the complete Profiles page and confirms each applicable action once. |

For consistent visuals, supply a renderer for every ordinary page, including provider subpages. You can keep the registered settings and their callbacks. Check the game Settings launcher separately from the slash command. Both should lead to the same window.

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

Pass `display` in the window's `pages`. The first tab opens by default. Without `get` and `set`, leaving the page or closing the settings window resets the page back to the first tab automatically. To support deep links, supply both `get()` and `set(id)`. Store the chosen ID in the addon and refresh the window after a change; `NewTabbedPage` falls back to the first tab whenever `get()` returns `nil`, so clear your stored tab ID to `nil` (or set it to `tabs[1].id`) when leaving or reopening and call `window.Refresh()`. A tab switch scrolls to the top and runs the previous child's `OnLeave` callbacks. Use the child's `Guard` for delayed work. Profiles stays a separate `NewProfilesPage`.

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

To show a unit on a `range`, `number`, or `text` setting linked to saved data, pass `unit` on the item instead of putting the unit in `title`:

```lua
-- Direct field linked to saved data
local opacity = {kind = "range", title = L.Opacity, min = 0, max = 100, step = 5, exact = true, unit = "%",
    get = function() return store.current.opacity end,
    set = function(v) store.current.opacity = v end}

-- Bound AceConfig range or input
local bound = {bind = {"display", "opacity"}, exact = true, unit = "%"}
```

Without `exact = true`, `range` appends `unit` to the slider's value text. With `exact = true` (and on `number` and `text`), `unit` sits in the unit slot beside the input box.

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

That confirmation is centered on the settings window instead of inside the scrolling form, so short pages do not clip its title or description. While the selection and scope stay valid, it shows no failure line. If the selection or scope changes, Confirm is disabled and the status line shows `strings.unavailable · strings.stale`. If the action is hidden or disabled, it shows `strings.unavailable · item.reason`, or `strings.disabled`, or `"This action is no longer available."`.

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

Register your AceConfig tree once without an inline Ace Profiles group. Normalize launcher aliases to canonical page IDs, and save your original opener before routing slash commands or Blizzard launchers. Construct the settings window once after registration and database setup, then reuse that controller across opens. On construction failure, ordinary pages may fall back to `originalOpen`, while **Profiles is always excluded from fallback**. A failed render, unknown ID or `legacy = true` page closes the window and calls `fallback` once, so avoid adding a second fallback at the call site.

```lua
-- Existing app, localized L, db, originalOpen and tree are host-owned.
local lib = ns.LTTProvider(16, "NewSettingsWindow", "NewProfilesPage")
local registry = LibStub("AceConfigRegistry-3.0", true)
-- readProfiles and applyProfile implement the host contract in PROFILES.md.
local window
if lib and registry and registry:GetOptionsTable(app) then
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
    if not window and id and id:lower()=="profiles" then return nil,"NewProfilesPage required" end
    if not window then return originalOpen(id) end
    return window.Open(id)
end
```

**What to expect and how to diagnose issues.** Use dot calls on the returned controller. `Open(id)` opens the previous or first page, `Select(id)` also opens a closed window, `Refresh()` redraws only while visible, and `Close()` hides the frame, releases pooled Ace widgets, cancels pending refreshes and unregisters change hooks. Position, size and host-owned page bodies stay in memory across opens. Read `window.frame`, `window.id` and `window.surface`, and treat pane children as private. Pass `width`, `height`, `parent` or `rgb` to override the defaults of 940 × 620, `UIParent` and charcoal fill (minimum 340 × 270). If `NewSettingsWindow` returns `nil, "home"`, add the `home` page descriptor. If Profiles shows an unavailable notice, verify you inserted `NewProfilesPage` directly rather than a registered Ace path.

## Page contract

For searchable groups with item details, use [NewCollectionPage](COLLECTIONS.md). Custom `render` callbacks receive available height as their fourth argument.

| Input | Presentation and behavior |
| --- | --- |
| Page descriptors | Unique nonblank `id` and `title` with optional `group`, `sub` and `help`. Use localized labels and include only pages the host permits. Group headings are visual. |
| AceConfig group | `path` defaults to `{id}`. Pass the full group key sequence for nested pages. AceConfigDialog resolves inheritance, method handlers, order, dynamic values, validation, confirmation and visibility while keeping restrictions on the controls themselves. |
| Flat groups | Ordinary checkboxes, color pickers, sliders, dropdowns and edits share the [custom row](WIDGETS.md) grid. At 400 px of content width, wrapped labels and help sit left while controls align right ahead of unit and reset slots. Below 400 px, controls stack under the text. Static descriptions appear inline, and Ace retains tooltips, validation and input handling. Buttons, headers, grouped choices, image toggles and multiselect keep their native layout. This private layout restores Ace anchors and captions before reuse. |
| Nested groups, plugins, custom widgets | Dialog keeps its own tree, tabs, inline groups and callbacks. Set `legacy = true` when a control relies on a specific original parent, full-tree navigation or an unsupported lifecycle. |
| Independent toggle cards | Set `page.cards` to ordered `{id, title, description}` entries matching unique direct boolean toggle keys placed together in option order. Every option must be visible and provide `GetValue`. Any missing, ambiguous or tri-state option falls back to original controls. Use localized static copy, and leave dynamic labels as ordinary controls. |
| Custom body | `render(body, width, view)` owns its children and returns a nonnegative pixel height. Because it may run on every resize, allocate frames once per body, reflow on call, hide unused controls and stop timers or previews when the body hides. Native-only pages may pass an app name without a registered Ace tree. |
| Notifications | Call `Registry:NotifyChange(app)` after external edits or profile changes. Updates coalesce to the next tick while visible. Standard EditBox drafts survive a same-page, same-scope refresh when `scope` returns a unique string per profile. Custom inputs own their focus, validation and drafts. |

Keep saved state in your addon. Getters must tolerate missing keys without writing defaults on read. Never call a setter inside `render`, a resize hook or a refresh handler. Let AceConfigDialog deliver user edits once, handle its own validation errors and run its own confirmations for non-Profiles pages.

## Profiles and shared components

From minor 16, mount [NewProfilesPage](PROFILES.md) for all profile management. It supplies the complete six-row Profiles descriptor and every confirmation prompt while preserving your host checks and approved operations. Never render Profiles through Ace or a custom body. Any registered `profiles` path without `NewProfilesPage` displays an unavailable notice. Protect all fallback routes and keep one database.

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

`NewFeaturePage` returns a page renderer. Omit both diagnostics arguments when building a features overview, or supply `ns.LibThatThatPins` and [NewAbout](INTEGRATION.md#about-and-diagnostics) strings for expandable library diagnostics. Each row opens its matching page or invokes `run`, with optional `status()` text and `enabled()` gating. `NewPanel` returns a frame plus fill and edge targets so titles, controls and icons can stay crisp while the background fades.

`NewChoiceCards` takes unique `{id, title, description}` entries. `read(id)` returns `selected, disabled`, and `change(id, nextSelected)` fires once on an eligible click. Pass `false` for a single choice or `true` for independent toggles, then call `Refresh` after your addon accepts or rejects the edit. Cards match the tallest measured height and stack below 164 px per card. Reserve cards for major choices and keep routine preferences in compact rows.

## Verification

Run `make test` and `make test-ace ACE_LIBS=/path/to/Libs` against an unmodified Ace3 tree. The Ace target builds a disposable addon and runs CheckThat on both Classic Era and WoW Forever. See [adoption gates](ADOPTION.md) for native verification and rollback, and keep screenshots, local profiles and timing reports out of Git.
