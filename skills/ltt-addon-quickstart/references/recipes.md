# Copyable Lua recipes

Each recipe is one self-contained function for **LibThatThat-1.0 minor 17** (`v1.0.17`). Every function uses only WoW APIs, `ns`, `name` (addon name), and `L` (a locale table returning the key for unknown keys), uses `L["..."]` for visible text, and returns `nil, reason` when `ns.LTTProvider` or a constructor fails.

## Native settings window

**When to use it:** You want a native settings window (no AceGUI, AceConfig, or AceDBOptions) with a checkbox, a copper money field, and a dropdown bound to an addon table.

```lua
function ns.RecipeSettings(store)
    local lib, why = ns.LTTProvider(17, "NewFormPage", "NewSettingsWindow")
    if not lib then return nil, why end
    if ns.recipeSettings then return ns.recipeSettings end
    local home, pageErr = lib.NewFormPage({
        id = "home",
        title = L["General"],
        scope = function() return store end,
        items = {
            {
                kind = "check",
                title = L["Show greeting"],
                get = function() return store.greet end,
                set = function(value) store.greet = value end,
            },
            {
                kind = "money",
                title = L["Minimum amount"],
                strings = {
                    gold = L["Gold"],
                    silver = L["Silver"],
                    copper = L["Copper"],
                    invalidGold = L["Enter whole gold"],
                    invalidCoins = L["Enter 0 to 99"],
                },
                get = function() return store.minCopper or 0 end,
                set = function(copper) store.minCopper = copper end,
            },
            {
                kind = "choice",
                title = L["Sort order"],
                choices = {
                    {id = "name", title = L["Name"]},
                    {id = "count", title = L["Count"]},
                },
                get = function() return store.sort end,
                set = function(id) store.sort = id end,
            },
        },
    })
    if not home then return nil, pageErr end
    local window, winErr = lib.NewSettingsWindow({
        native = true,
        app = name,
        title = L["Settings"],
        pages = {home},
    })
    if not window then return nil, winErr end
    ns.recipeSettings = window
    return window
end
```

- **Addon still owns:** Initializing and saving `store` (SavedVariables or AceDB), slash commands or launchers that call `window.Open("home")`, and any side effects when values change.
- **Expected result:** Creates the window once and returns the controller. Calling `window.Open("home")` shows the three fields; toggling the checkbox writes `store.greet`, committing coins writes an exact copper integer to `store.minCopper`, and choosing an option writes `"name"` or `"count"` to `store.sort`.
- **API reference:** [Windows & Navigation](api/windows-and-navigation.md), [Settings, Forms & Profiles](api/settings-and-forms.md), [Errors](errors.md).

## Purchase confirmation

**When to use it:** You need an explicit confirmation before an irreversible purchase and must display the exact cost in gold, silver, and copper.

```lua
function ns.RecipeConfirm(copper, accept)
    local lib, why = ns.LTTProvider(17, "NewConfirmation", "MoneyParts")
    if not lib then return nil, why end
    local gold, silver, rem = lib.MoneyParts(copper)
    if not gold then return nil, silver end
    if not ns.recipeConfirm then
        local dialog, err = lib.NewConfirmation(UIParent)
        if not dialog then return nil, err end
        ns.recipeConfirm = dialog
    end
    local ok, openErr = ns.recipeConfirm.Open({
        title = L["Confirm purchase"],
        summary = L["Buy this item now?"],
        label = L["Warning"],
        reason = L["This purchase cannot be undone."],
        total = L["Total: %dg %ds %dc"]:format(gold, silver, rem),
        cancelTitle = L["Cancel"],
        confirmTitle = L["Confirm purchase"],
        confirm = accept,
    })
    if not ok then return nil, openErr end
    return ns.recipeConfirm
end
```

- **Addon still owns:** Computing the actual copper price, rechecking merchant/bag eligibility before buying, executing the purchase inside `accept`, and handling `nil, "busy"` if another confirmation is open.
- **Expected result:** Opens a single-slot confirmation dialog showing the warning banner and pinned exact total above Cancel and Confirm, and returns the controller. `accept` runs only when the player clicks Confirm; Cancel, Escape, hide, or an invalid `copper` amount never runs `accept`.
- **API reference:** [Decisions, Alerts & Tutorials](api/decisions-and-alerts.md), [Settings, Forms & Profiles](api/settings-and-forms.md), [Errors](errors.md).

## Form with a custom widget

**When to use it:** You want to mix standard LTT form rows with a host-built custom frame inside one measured vertical layout.

```lua
function ns.RecipeCustomForm(parent)
    local lib, why = ns.LTTProvider(10, "NewForm")
    if not lib then return nil, why end
    local enabled = true
    local form
    local items = {
        {
            kind = "check",
            title = L["Enable alerts"],
            get = function() return enabled end,
            set = function(value)
                enabled = value
                if form then form.Refresh() end
            end,
        },
        {
            create = function(host)
                local box = CreateFrame("Frame", nil, host)
                local note = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                note:SetPoint("TOPLEFT", 0, 0)
                note:SetJustifyH("LEFT")
                note:SetWordWrap(true)
                return {
                    frame = box,
                    Refresh = function(width, disabledReason)
                        note:SetWidth(width)
                        note:SetText(disabledReason or (enabled and L["Alerts are on"] or L["Alerts are off"]))
                        local height = math.max(18, note:GetStringHeight() + 6)
                        box:SetSize(width, height)
                        return height
                    end,
                }
            end,
        },
    }
    local err
    form, err = lib.NewForm(parent, items)
    if not form then return nil, err end
    form.frame:SetPoint("TOPLEFT")
    local width = parent:GetWidth() or 0
    if width < 120 then width = 320 end
    local height, layoutErr = form.Refresh(width)
    if not height then return nil, layoutErr end
    return form
end
```

- **Addon still owns:** Backing state for both rows, calling `form.Refresh(width)` when container width or external data changes, and ensuring `create` returns one table `{frame, Refresh}` whose `Refresh` returns a nonnegative height (`0` hides the row).
- **Expected result:** Lays out the checkbox above the custom status row and returns the form controller. Toggling the checkbox refreshes the form and updates the custom row text.
- **API reference:** [Settings, Forms & Profiles](api/settings-and-forms.md), [Errors](errors.md).

## Compact tracker

**When to use it:** You want a short, clickable list of tracked items with counts and no idle keyboard capture.

```lua
function ns.RecipeTracker(parent, inspect)
    local lib, why = ns.LTTProvider(15, "NewTracker")
    if not lib then return nil, why end
    local rows = {
        {id = "linen", title = L["Linen Cloth"], trailing = "2 / 8"},
        {id = "wool", title = L["Wool Cloth"], trailing = "1 / 6"},
        {id = "silk", title = L["Silk Cloth"], trailing = "0 / 4"},
    }
    local tracker, err = lib.NewTracker(parent, {
        search = false,
        rowHeight = 20,
        empty = L["Nothing to show"],
        items = function() return rows end,
        select = inspect,
    })
    if not tracker then return nil, err end
    tracker.frame:SetPoint("TOPLEFT")
    local ok, refreshErr = tracker.Refresh(260, 120)
    if not ok then return nil, refreshErr end
    return tracker
end
```

- **Addon still owns:** Building the live item list with unique nonempty string IDs, calling `tracker.Refresh()` when counts change, and deciding what `inspect(id)` opens.
- **Expected result:** Displays three compact rows inside `parent` and returns the tracker controller. Clicking a row calls `inspect(id)` with `"linen"`, `"wool"`, or `"silk"`, while chat keeps normal keyboard input.
- **API reference:** [Lists, Tables & Collections](api/lists-and-collections.md), [Errors](errors.md).

## Themed panel

**When to use it:** You want your addon's own panel colors, border, font, and flat button look while keeping LTT's panel surface and button behavior.

```lua
function ns.RecipeThemedPanel(parent, theme)
    local lib, why = ns.LTTProvider(17, "NewPanel", "NewControl")
    if not lib then return nil, why end
    if type(theme) ~= "table" or type(theme.panel) ~= "table"
        or type(theme.accent) ~= "table" or type(theme.font) ~= "string" then
        return nil, "theme"
    end
    local panel, surface = lib.NewPanel(parent, theme.panel)
    if not panel then return nil, surface end
    local ok, edgeErr = surface.SetEdgeColor(theme.accent[1], theme.accent[2], theme.accent[3])
    if not ok then return nil, edgeErr end
    panel:SetPoint("TOPLEFT")
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetFont(theme.font, 16, "")
    title:SetTextColor(theme.accent[1], theme.accent[2], theme.accent[3])
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText(L["Ledger"])
    local face = CreateFrame("Frame", nil, panel)
    face:SetPoint("TOPLEFT", 12, -38)
    local fill = face:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints()
    fill:SetColorTexture(theme.accent[1], theme.accent[2], theme.accent[3], 0.2)
    local control, ctrlErr = lib.NewControl(face, {
        kind = "button",
        title = L["Open"],
        width = 160,
        run = function() end,
    })
    if not control then return nil, ctrlErr end
    local painted, opErr = control.SetOpacity(0, 1, 1, 0)
    if not painted then return nil, opErr end
    control.frame:SetPoint("TOPLEFT")
    local height, sizeErr = control.Refresh(160)
    if not height then return nil, sizeErr end
    face:SetSize(control.frame:GetWidth(), height)
    panel:SetSize(220, height + 50)
    return panel, control
end
```

- **Addon still owns:** Defining `theme = {panel = {r, g, b}, accent = {r, g, b}, font = "path"}`, wiring the button's `run` callback and `disabled` state, positioning `panel`, and repainting `fill` if the addon wants custom hover or disabled backgrounds.
- **Expected result:** Creates a tinted `NewPanel` with `theme.accent` edges, a host-owned title using `theme.font`, and a flat host-painted button whose LTT fill and border are hidden via `SetOpacity(0, 1, 1, 0)`, then returns `panel, control`.
- **API reference:** [Windows & Navigation](api/windows-and-navigation.md), [Settings, Forms & Profiles](api/settings-and-forms.md), [Items, Surface, Color & Movement](api/items-surface-and-move.md), [Styling](styling.md), [Errors](errors.md).
