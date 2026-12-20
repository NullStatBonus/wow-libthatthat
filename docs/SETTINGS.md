# Standalone settings

[Author handbook](README.md) · [Working starter](../samples/starter/Main.lua) · [Profiles layout and confirmations](PROFILES.md)

`NewSettingsWindow` gives your addon a consistent, resizable settings shell while keeping native Blizzard frames intact. Players see your addon emblem, title, active profile scope, optional Undo and Guide buttons and a close button above a gold rule. The left rail groups pages with a stripe and arrow on the active page, and automatically collapses into a dropdown below 580 wide or 410 high. Drag empty chrome to move, drag the lower corner to resize, press Alt+Up/Down to switch pages and press Escape outside combat to close.

## Navigation contract

Supply a localized Home page with ID `home`. It appears first in navigation. Call `window.Open("home")` to go there explicitly. Feature pages keep the order you pass them. The final **Addon** section holds **Advanced** (optional), **Profiles**, then **About**, using IDs `advanced`, `profiles` and `about`. Addons without a profile manager may omit Profiles. LTT never invents missing pages, and a missing `home` page returns `nil, "home"` before allocating a window so your original opener remains usable.

Pass `addonTitle` for the localized Addon section heading. When omitted, LTT reads the group label from Profiles, About or Advanced in that order, falling back to “Addon”. The sidebar, compact picker and keyboard navigation share one order. Deep links and reopening the last page work automatically, and your page tables stay untouched.

Settings and companion windows expose `view.close`, a native `UIPanelCloseButton` that displays the client's localized Close tooltip and calls `view.Close()` on click. Older hosts with a custom close workaround can skip it whenever `view.close` exists.

## Who draws the page?

Look at each page descriptor before you choose a migration path.

| Descriptor | What the player sees |
| --- | --- |
| `{id="home", title=L["Home"]}` with a registered group | LTT navigation around AceConfigDialog fields. Adding choice cards still leaves the other fields in Ace. |
| `{id="home", title=L["Home"], render=drawHome}` | Your renderer builds the page. Use [shared forms and controls](SHARED.md) for the standard LTT appearance. |
| `lib.NewProfilesPage({read=readProfiles, apply=applyProfile})` | LTT draws the complete Profiles page and confirms each applicable action once. |

For consistent visuals, supply a renderer for every ordinary page, including provider subpages. You can keep the registered settings and their callbacks. Check the game Settings launcher separately from the slash command. Both should lead to the same window.

## Installation and lifetime

Follow [packaging](INTEGRATION.md#package-a-copy) to load LibStub 2 once, `LibThatThat-1.0.lua` and the generated `Versions.lua`. Before constructing settings, load `CallbackHandler-1.0`, `AceGUI-3.0` (including widgets) and `AceConfig-3.0` (including Registry and Dialog), plus `AceConsole` if you use `AceConfigCmd`. Load `AceDB-3.0` for named Ace profiles. The shared Profiles page does not require `AceDBOptions`. Keep Ace3 licenses beside the modules. Release CI tests Ace3 commit `ac3d1225037e0dc74e025a72342c0f7824aae147` (GUI 41, Registry 22, Dialog 93, DBOptions 17). Test any other Ace3 mix in both load orders. Panel, feature list and choice card helpers run on native frames without Ace3.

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
