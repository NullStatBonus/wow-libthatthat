/* Comprehensive real LibThatThat-1.0.lua capability & archetype demos */
window.LTT_DEMOS = [
  {
    id: "settings",
    title: "Settings & Profiles",
    subtitle: "NewSettingsWindow · NewFormPage · NewProfilesPage · NewAbout",
    archetype: "Zero-Ace3 native settings with shared Profiles & About diagnostics",
    lua: `local lib = LibStub("LibThatThat-1.0")

local store = {
    active = "Default",
    profiles = {
        Default = { greet = true, minCopper = 12500, mode = "toast", marks = { bags = true, bank = false } },
        Raid    = { greet = false, minCopper = 50000, mode = "chat",  marks = { bags = true, bank = true } },
    },
}
local function cur() return store.profiles[store.active] end

local home = assert(lib.NewFormPage({
    id = "home", title = "Home",
    scope = function() return cur() end,
    items = {
        { heading = "General" },
        { kind = "check", title = "Show login greeting",
          help = "Display a one-line status summary when entering the world.",
          get = function() return cur().greet end,
          set = function(on) cur().greet = on; print("greet = " .. tostring(on)) end },
        { kind = "money", arrows = true, title = "Minimum profit",
          help = "Exact copper threshold before suggesting an item for sale.",
          strings = { gold = "Gold", silver = "Silver", copper = "Copper", reset = "Reset" },
          get = function() return cur().minCopper end,
          set = function(c) cur().minCopper = c; print("minCopper = " .. tostring(c)) end,
          reset = function() cur().minCopper = 12500; print("Reset minCopper") end },
        { kind = "choice", title = "Alert style",
          choices = {
              { id = "toast", title = "Compact toast" },
              { id = "chat",  title = "Chat line only" },
          },
          get = function() return cur().mode end,
          set = function(id) cur().mode = id; print("mode = " .. id) end },
        { kind = "multi", title = "Show item marks in",
          choices = {
              { id = "bags", title = "Bags" },
              { id = "bank", title = "Bank" },
          },
          get = function(k) return cur().marks[k] end,
          set = function(k, on) cur().marks[k] = on; print("marks." .. k .. " = " .. tostring(on)) end },
    },
}))

local profiles = assert(lib.NewProfilesPage({
    read = function()
        local names, del = {}, {}
        for k in pairs(store.profiles) do
            names[#names + 1] = k
            if k ~= "Default" and k ~= store.active then del[k] = true end
        end
        table.sort(names)
        return { owner = store, active = store.active, character = "Branna - Whitemane", default = "Default", names = names, deletable = del }
    end,
    apply = function(op, key, from)
        if op == "switch" or op == "create" then
            store.profiles[key] = store.profiles[key] or { greet = true, minCopper = 12500, mode = "toast", marks = { bags = true } }
            store.active = key
        elseif op == "reset" then
            store.profiles[store.active] = { greet = true, minCopper = 12500, mode = "toast", marks = { bags = true } }
        elseif op == "copy" and from and store.profiles[from] then
            local src = store.profiles[from]
            store.profiles[store.active] = { greet = src.greet, minCopper = src.minCopper, mode = src.mode, marks = { bags = src.marks.bags, bank = src.marks.bank } }
        elseif op == "delete" then
            store.profiles[key] = nil
        end
        print("Profile op: " .. op .. " -> active=" .. store.active)
        return true
    end,
}))

local about = {
    id = "about", title = "About",
    render = function(body, width)
        if not body.about then
            body.about = assert(lib.NewAbout(body, width, {
                { major = "LibThatThat-1.0", minor = 17, revision = "7972b4f810c4d2cb2d15b9388f729ea57778a6a2", sha256 = "4b1cc7055a6ee2d61b7eb65f81a9f5832933bc9caa8498b9b67a475856e4f7f5" },
            }, { libraries = "Embedded libraries", embedded = "Embedded", active = "Active", matching = "Matching" }))
            body.about.frame:SetPoint("TOPLEFT")
        end
        return body.about.height or 160
    end,
}

local win = assert(lib.NewSettingsWindow({
    native = true,
    app = "PlaygroundAddon",
    title = "TrailKit",
    addonTitle = "Addon",
    buttonStyle = PLAYGROUND_STYLE,
    scope = function() return "Profile: " .. store.active end,
    pages = { home, profiles, about },
}))
win.Open("home")`
  },
  {
    id: "reports",
    title: "Charts, Tables & Drawers",
    subtitle: "NewChart · NewSummaryCard · NewDataTable · NewDrawer",
    archetype: "Proven in SellThat — bars, sparklines, sortable ledger & slide-over details",
    lua: `local lib = LibStub("LibThatThat-1.0")

local rows = {
    { id = "mon", day = "Mon", total = "14g 20s", values = { vendor = 62000, auction = 80000 } },
    { id = "tue", day = "Tue", total = "22g 50s", values = { vendor = 45000, auction = 180000 } },
    { id = "wed", day = "Wed", total = "—",       values = {} },
    { id = "thu", day = "Thu", total = "18g 90s", values = { vendor = 79000, auction = 110000 } },
    { id = "fri", day = "Fri", total = "31g 40s", values = { vendor = 94000, auction = 220000 } },
}
local series = {
    { id = "vendor",  title = "Vendors",  color = { 0.42, 0.86, 0.75 } },
    { id = "auction", title = "Auctions", color = { 0.74, 0.67, 1.00 } },
}
local sortCol, sortAsc = "day", true

local win
win = assert(lib.NewWindow({
    title = "Finance Report · Last 5 Days",
    width = math.min(680, PLAYGROUND_WIDTH - 40),
    height = 510,
    buttonStyle = PLAYGROUND_STYLE,
    status = function() return "Click any bar or table row to open the slide-over detail drawer" end,
    actions = {
        { title = "Refresh", run = function() print("Refreshed ledger"); win.Refresh() end },
        { title = "Export CSV", primary = true, run = function() print("Exported 5 days to CSV") end },
    },
    render = function(body, width)
        if not body.built then
            body.drawer = assert(lib.NewDrawer(body, {
                back = "Back to report",
                render = function(db, dw, key)
                    if not db.status then
                        db.status = assert(lib.NewStatus(db))
                        db.status.frame:SetPoint("TOPLEFT")
                    end
                    return db.status.Render(dw, "info", "Day detail · " .. tostring(key),
                        "Confirmed sales and auction proceeds for " .. tostring(key) .. ". Closing returns to the exact scroll & filter state.")
                end,
            }))
            local function inspect(id)
                print("Inspect day: " .. tostring(id))
                body.drawer.Open(id, "Details · " .. tostring(id))
            end
            body.cardA = assert(lib.NewSummaryCard(body, { id = "auction", title = "Auctions", color = { 0.74, 0.67, 1 }, select = function(id) print("Filter: " .. tostring(id)) end }))
            body.cardV = assert(lib.NewSummaryCard(body, { id = "vendor",  title = "Vendors",  color = { 0.42, 0.86, 0.75 }, select = function(id) print("Filter: " .. tostring(id)) end }))
            body.chart = assert(lib.NewChart(body, {
                kind = "bars", series = series, legend = true,
                tick = function(_, r) return r.day end,
                amount = function(v) return math.floor(v / 10000) .. "g" end,
                tip = function(_, r) return r.day .. ": " .. r.total end,
                gapTip = function(_, r) return r.day .. ": No recorded sales" end,
                select = inspect,
            }))
            body.grid = assert(lib.NewDataTable(body, {
                columns = {
                    { id = "day",   title = "Day",      weight = 2, sortable = true },
                    { id = "total", title = "Proceeds", numeric = true, sortable = true },
                },
                sorted = function() return sortCol, sortAsc end,
                sort = function(col, asc)
                    sortCol, sortAsc = col, asc
                    print("Sort by " .. col .. " (" .. (asc and "asc" or "desc") .. ")")
                    body.grid.Render(rows, width, 130)
                end,
                select = inspect,
            }))
            body.built = true
        end
        local half = math.floor((width - 8) / 2)
        body.cardA.frame:ClearAllPoints()
        body.cardA.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, 0)
        local ch = body.cardA.Render(half, "59g 00s", "4 active days", rows, 1)
        body.cardV.frame:ClearAllPoints()
        body.cardV.frame:SetPoint("TOPLEFT", body, "TOPLEFT", half + 8, 0)
        body.cardV.Render(half, "28g 00s", "5 vendor visits", rows, 1)

        local y = ch + 8
        body.chart.frame:ClearAllPoints()
        body.chart.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y)
        body.chart.Render(rows, width, 125, 1)

        y = y + 133
        body.grid.frame:ClearAllPoints()
        body.grid.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y)
        body.grid.Render(rows, width, 130)
        return y + 138
    end,
}))
win.Open()`
  },
  {
    id: "companion",
    title: "Companion Docking",
    subtitle: "NewCompanionWindow docked beside MerchantFrame",
    archetype: "Proven in SellThat — bounded scroll, tabs, detail pane & multi-addon docking",
    lua: `local lib = LibStub("LibThatThat-1.0")

-- Simulated Blizzard MerchantFrame on the left
local merchant = CreateFrame("Frame", "DemoMerchantFrame", UIParent)
merchant:SetSize(250, 380)
merchant:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 24, -60)
local bg = merchant:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetColorTexture(0.11, 0.13, 0.17, 0.96)
local border = merchant:CreateTexture(nil, "BORDER")
border:SetAllPoints()
border:SetColorTexture(0.32, 0.36, 0.44, 0.25)
local mtitle = merchant:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
mtitle:SetPoint("TOPLEFT", 14, -14)
mtitle:SetText("Blizzard MerchantFrame")
local msub = merchant:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
msub:SetPoint("TOPLEFT", 14, -44)
msub:SetWidth(220)
msub:SetText("NewCompanionWindow docks cleanly beside any Blizzard host frame, inherits visibility, and coordinates space with other LTT addons.")

local tabData = {
    sell = {
        "Linen Cloth x 20  ·  2s 60c",
        "Rough Stone x 15  ·  1s 50c",
        "Cracked Bill x 8  ·  3s 20c",
        "Ruined Pelt x 12  ·  1s 80c",
    },
    kept = {
        "Arcanite Bar x 4  ·  Keep (Blacksmithing)",
        "Runecloth x 20  ·  Keep (Tailoring)",
    },
}

local panel
local function renderTab(id)
    local items = tabData[id] or {}
    panel.lines = panel.lines or {}
    for i = 1, math.max(#items, #panel.lines) do
        local fs = panel.lines[i]
        if not fs then
            fs = panel.content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            fs:SetPoint("TOPLEFT", 8, -((i - 1) * 28 + 6))
            panel.lines[i] = fs
        end
        if items[i] then fs:SetText(items[i]); fs:Show() else fs:Hide() end
    end
    panel.SetContentHeight(#items * 28 + 8)
    panel.status:SetText(#items .. (id == "sell" and " stacks ready to sell" or " protected stacks"))
    print("Switched companion tab -> " .. id)
end

panel = assert(lib.NewCompanionWindow(merchant, {
    title = "Merchant Review",
    width = 360,
    height = 380,
    background = 0.94,
    scroll = true,
    scrollStep = 28,
    detailHeight = 46,
    status = true,
    buttonStyle = PLAYGROUND_STYLE,
    tabs = {
        { id = "sell", title = "Ready to Sell" },
        { id = "kept", title = "Protected" },
    },
    onTab = renderTab,
    settings = { title = "Settings", run = function() print("Open merchant settings") end },
    actions = {
        { id = "scan", title = "Rescan", run = function() print("Rescanned bags") end },
        { id = "sell", title = "Sell Gray Items", run = function() print("Sold 4 gray stacks (9s 10c)") end },
    },
}))
local det = panel.detail:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
det:SetPoint("TOPLEFT", 6, -6)
det:SetText("Estimated payout: 9s 10c · Protected items are never staged.")
panel.Open()
renderTab("sell")`
  },
  {
    id: "collections",
    title: "Collection Browser",
    subtitle: "NewCollectionBrowser · Tree · Ledger · Gallery",
    archetype: "Proven in KeepThat — 3 views, search, filters & shared cross-group marks",
    lua: `local lib = LibStub("LibThatThat-1.0")

local marks = { ["12360:endgame"] = true, ["14047:leveling"] = true }
local catalog = {
    smith = {
        { id = "s12360", itemID = 12360, title = "Arcanite Bar", icon = 132096, required = "12", owned = "7", remaining = "5", shortage = 5 },
        { id = "s12359", itemID = 12359, title = "Thorium Bar",  icon = 134459, required = "40", owned = "40", remaining = "0", shortage = 0 },
    },
    tailor = {
        { id = "t14047", itemID = 14047, title = "Runecloth",    icon = 132889, required = "60", owned = "22", remaining = "38", shortage = 38 },
        { id = "t12360", itemID = 12360, title = "Arcanite Bar", icon = 132096, required = "2",  owned = "7",  remaining = "0",  shortage = 0 },
    },
}

local source = {
    groups = function()
        return {
            { id = "smith",  title = "Blacksmithing", expanded = true, skill = 285 },
            { id = "tailor", title = "Tailoring",     expanded = true, skill = 300 },
        }
    end,
    children = function(g) return catalog[g.id] or {} end,
    categories = {
        { id = "endgame",  label = "Endgame",  rgb = { 0.72, 0.45, 1.0 } },
        { id = "leveling", label = "Leveling", rgb = { 0.35, 0.85, 0.45 } },
    },
    getMark = function(itemID, cat) return marks[tostring(itemID) .. ":" .. cat] == true end,
    setMark = function(itemID, cat, on)
        marks[tostring(itemID) .. ":" .. cat] = on
        print("Marked item " .. itemID .. " [" .. cat .. "] = " .. tostring(on))
    end,
    detail = function(g, item)
        return {
            description = "Shared crafting material tracked across professions.",
            sections = {
                { title = "Inventory", rows = { { label = "Owned", value = item.owned }, { label = "Needed", value = item.required } } },
            },
            actions = { { id = "copy", label = "Copy item ID" } },
        }
    end,
    run = function(action, gid, itemID) print("Action: " .. action .. " item=" .. tostring(itemID)) end,
    strings = {
        tree = "Tree", ledger = "Ledger", gallery = "Gallery", search = "Search materials...",
        clear = "Clear", all = "All", none = "Unmarked", choose = "Filter", back = "Back",
        inspect = "Inspect", details = "Details", columns = "Columns", empty = "No matching items",
        required = "Need", owned = "Have", remaining = "Short",
    },
}

local win = assert(lib.NewWindow({
    title = "KeepThat · Materials Browser",
    width = math.min(680, PLAYGROUND_WIDTH - 40),
    height = 480,
    buttonStyle = PLAYGROUND_STYLE,
    render = function(body, width)
        if not body.browser then
            body.browser = assert(lib.NewCollectionBrowser(body, source))
            body.browser.frame:SetPoint("TOPLEFT")
        end
        return body.browser.Layout(width, 400)
    end,
}))
win.Open()`
  },
  {
    id: "tracker",
    title: "Compact HUD Tracker",
    subtitle: "NewTracker · Jump / Expand / More · NewActionMenu",
    archetype: "Proven in Closest Vendor & CheckThat — 3-action rows & zero chat capture",
    lua: `local lib = LibStub("LibThatThat-1.0")

local current, expanded, outlined = "arrows", { arrows = true }, false
local tracker, menu, win

win = assert(lib.NewWindow({
    title = "Supply HUD & Checklist Tracker",
    width = math.min(500, PLAYGROUND_WIDTH - 40),
    height = 420,
    buttonStyle = PLAYGROUND_STYLE,
    status = function() return "Selected: " .. tostring(current) .. " · Click left arrow to expand, right icon for menu" end,
    actions = {
        { title = "Toggle Outlines", emphasis = "secondary", run = function()
            outlined = not outlined
            tracker.SetOutline(outlined)
            print("Outlines = " .. tostring(outlined))
        end },
    },
    render = function(body, width)
        if not body.built then
            menu = assert(lib.NewActionMenu(body))
            tracker = assert(lib.NewTracker(body, {
                rowHeight = 22,
                search = true,
                expandIcon = "chevron",
                items = function()
                    local rows = {
                        {
                            id = "arrows", title = "Thorium Headed Arrows", trailing = "120 / 2000",
                            tip = "Click to navigate to nearest ammo vendor",
                            expand = { title = "Toggle nearby vendors", expanded = expanded.arrows },
                            secondary = { icon = "more", title = "Vendor actions" },
                        },
                    }
                    if expanded.arrows then
                        rows[#rows + 1] = { id = "arrows/sw", title = "  Stormwind · Marda Weller (42 yd)" }
                        rows[#rows + 1] = { id = "arrows/if", title = "  Ironforge · Bryllia Ironbrand" }
                    end
                    rows[#rows + 1] = {
                        id = "cloth", title = "Heavy Runecloth Bandage", trailing = "4 / 20",
                        secondary = { icon = "chevron", title = "Other sources" },
                    }
                    rows[#rows + 1] = {
                        id = "repair", title = "Armor Durability", trailing = "72%",
                        secondary = { icon = "more", title = "Repair options" },
                    }
                    return rows
                end,
                selected = function() return current end,
                select = function(id) current = id; print("Jump -> " .. id); win.Refresh() end,
                expand = function(id) expanded[id] = not expanded[id]; print("Expand -> " .. id); tracker.Refresh() end,
                secondary = function(id)
                    local anchor = tracker.Anchor(id, "secondary", menu.Close)
                    if anchor then
                        menu.Open(anchor, {
                            { id = "waypoint", title = "Set waypoint" },
                            { id = "ignore",   title = "Ignore for this session" },
                        }, function(act) print("Menu [" .. id .. "] -> " .. act) end)
                    end
                end,
            }))
            tracker.frame:SetPoint("TOPLEFT")
            body.built = true
        end
        assert(tracker.Refresh(width, 300))
        return 310
    end,
}))
win.Open()`
  },
  {
    id: "appearance",
    title: "Appearance & Surface",
    subtitle: "NewAppearanceEditor · ApplySurface (0% HUD) · NewMove",
    archetype: "Independent 4-channel opacity (fill / edge / text / icon) & scale",
    lua: `local lib = LibStub("LibThatThat-1.0")

local cfg = { background = 60, text = 100, icon = 100, scale = 100, locked = false }
local win

win = assert(lib.NewWindow({
    title = "Appearance & Surface Opacity",
    width = math.min(580, PLAYGROUND_WIDTH - 40),
    height = 480,
    buttonStyle = PLAYGROUND_STYLE,
    actions = {
        { title = "0% Transparent HUD", emphasis = "secondary", run = function()
            cfg.background = 0; cfg.text = 100; cfg.icon = 100
            print("Applied 0% backdrop — fill & edge hidden, text & icon stay 100%")
            win.Refresh()
        end },
        { title = "Reset Defaults", run = function()
            cfg.background = 60; cfg.text = 100; cfg.icon = 100; cfg.scale = 100
            print("Restored default appearance")
            win.Refresh()
        end },
    },
    render = function(body, width)
        if not body.editor then
            body.editor = assert(lib.NewAppearanceEditor(body, {
                get = function(k) return cfg[k] end,
                set = function(k, v) cfg[k] = v; print("Set " .. k .. " = " .. tostring(v)) end,
                fields = { color = false, scale = { min = 75, max = 125, step = 5, unit = "%" } },
                move = false,
                resetPosition = false,
                preview = function(frame, w)
                    if not frame.box then
                        frame.box = CreateFrame("Frame", nil, frame)
                        frame.box:SetPoint("TOPLEFT", 0, 0)
                        frame.fill = frame.box:CreateTexture(nil, "BACKGROUND")
                        frame.fill:SetAllPoints()
                        frame.fill:SetColorTexture(0.08, 0.11, 0.16, 1)
                        frame.edge = frame.box:CreateTexture(nil, "BORDER")
                        frame.edge:SetPoint("TOPLEFT"); frame.edge:SetPoint("TOPRIGHT"); frame.edge:SetHeight(2)
                        frame.edge:SetColorTexture(0.95, 0.78, 0.42, 1)
                        frame.icon = frame.box:CreateTexture(nil, "ARTWORK")
                        frame.icon:SetSize(28, 28); frame.icon:SetPoint("LEFT", 12, 0)
                        frame.icon:SetTexture(132382)
                        frame.label = frame.box:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                        frame.label:SetPoint("LEFT", frame.icon, "RIGHT", 10, 0)
                        frame.label:SetText("Live HUD Preview · Thorium Arrows (120 / 2000)")
                    end
                    frame.box:SetSize(w, 52)
                    lib.ApplySurface({ fill = frame.fill, edge = frame.edge, text = frame.label, icon = frame.icon },
                        cfg.background / 100, cfg.text / 100, cfg.icon / 100)
                    return 56
                end,
            }))
            body.editor.frame:SetPoint("TOPLEFT")
        end
        return body.editor.Refresh(width)
    end,
}))
win.Open()`
  },
  {
    id: "cards",
    title: "Choice Cards & Scan",
    subtitle: "NewChoiceCards · NewProgress · NewItemCue · NewIconOverlay",
    archetype: "Strategy cards, indeterminate-to-determinate progress & rich item cues",
    lua: `local lib = LibStub("LibThatThat-1.0")

local strategy = "balanced"
local scanned, total = 0, nil
local win

win = assert(lib.NewWindow({
    title = "Choice Cards, Progress & Item Cues",
    width = math.min(620, PLAYGROUND_WIDTH - 40),
    height = 490,
    buttonStyle = PLAYGROUND_STYLE,
    actions = {
        { title = "Advance Scan", primary = true, run = function()
            if not total then total = 50; scanned = 18
            elseif scanned < total then scanned = math.min(total, scanned + 16)
            else scanned = 0; total = nil end
            print("Scan state: " .. tostring(scanned) .. " / " .. tostring(total or "unknown"))
            win.Refresh()
        end },
    },
    render = function(body, width)
        if not body.built then
            body.cards = assert(lib.NewChoiceCards(body, {
                { id = "safe",     title = "Conservative", description = "Only flag items with verified auction history and high margin." },
                { id = "balanced", title = "Balanced",     description = "Combine vendor payout floor with recent realm postings." },
            }, function() return strategy end, function(id)
                strategy = id; print("Selected strategy -> " .. id); win.Refresh()
            end, false))
            body.cards.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, 0)

            body.progress = assert(lib.NewProgress(body))

            body.cue = assert(lib.NewItemCue(body, {
                select = function(id) print("Clicked item cue: " .. id) end,
                run = function(itemID, act) print("Item action: " .. itemID .. " -> " .. act) end,
            }))
            body.built = true
        end

        local h1 = body.cards.Layout and body.cards.Layout(width) or body.cards.height or 140
        body.progress.frame:ClearAllPoints()
        body.progress.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -(h1 + 14))
        local labelText = total and ("Scanning auction prices: " .. scanned .. " of " .. total) or "Preparing bag & auction scan (total unknown)..."
        local h2 = body.progress.Render(width, labelText, scanned, total)

        body.cue.frame:ClearAllPoints()
        body.cue.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -(h1 + h2 + 28))
        local h3 = assert(body.cue.Bind({
            id = "i12360",
            title = "Arcanite Bar",
            icon = 132096,
            badge = "KEEP",
            accent = { 0.45, 0.78, 1.0 },
            hint = "Hover for tooltip · Right-click for actions",
            lines = {
                { label = "Protection", value = "Blacksmithing (Endgame)" },
                { label = "In Bags",    value = "7", shift = true },
            },
            actions = {
                { id = "inspect", title = "Inspect recipes" },
                { id = "exclude", title = "Allow sale once" },
            },
        }, width))
        return h1 + h2 + h3 + 40
    end,
}))
win.Open()`
  },
  {
    id: "confirm",
    title: "Confirmations & Alerts",
    subtitle: "NewConfirmation · NewStatus · NewToastStack · NewSoundPicker",
    archetype: "Proven in Don't Do That — single-slot confirmations & alert controls",
    lua: `local lib = LibStub("LibThatThat-1.0")

local confirm = assert(lib.NewConfirmation(UIParent))
local cfg = { sound = "raid", channel = "SFX" }

local function openPurchaseGuard()
    local g, s, c = lib.MoneyParts(185000)
    local total = string.format("%dg %ds %dc", g, s, c)
    local ok, why = confirm.Open({
        title = "Don't Do That · Confirm Training",
        label = "Expensive purchase",
        summary = "Train Rank 4 Arcane Intellect from Wizard Trainer?",
        reason = "You are saving 100g for your Level 40 Mount (currently 84g 12s).",
        total = "Total cost: " .. total,
        confirmTitle = "Train Anyway",
        cancelTitle = "Cancel",
        confirm = function() print("Confirmed purchase ONCE (" .. total .. ")") end,
        cancel = function() print("Cancelled safely — 0 copper spent") end,
    })
    if ok then print("Opened single-slot confirmation dialog")
    else print("Confirmation blocked: " .. tostring(why)) end
end

local win = assert(lib.NewWindow({
    title = "Safety Guards & Alerts",
    width = math.min(560, PLAYGROUND_WIDTH - 40),
    height = 440,
    buttonStyle = PLAYGROUND_STYLE,
    actions = {
        { title = "Trigger Confirmation", primary = true, run = openPurchaseGuard },
    },
    render = function(body, width)
        if not body.built then
            body.status = assert(lib.NewStatus(body))
            body.status.frame:SetPoint("TOPLEFT")
            body.sound = assert(lib.NewSoundPicker(body, {
                sounds = {
                    { id = "none", title = "Silent (visual only)", silent = true },
                    { id = "raid", title = "Raid Warning" },
                    { id = "bell", title = "Auction Bell" },
                },
                channels = { { id = "Master", title = "Master" }, { id = "SFX", title = "SFX" } },
                get = function(k) return cfg[k] end,
                set = function(k, v) cfg[k] = v; print("Set " .. k .. " = " .. tostring(v)) end,
                play = function(id, ch) print("Play cue: " .. id .. " on " .. ch); return true end,
                strings = { sound = "Alert sound", play = "Play", missing = "Missing" },
            }))
            body.toastAnchor = CreateFrame("Frame", nil, body)
            body.toastAnchor:SetSize(math.min(360, width), 100)
            body.toasts = assert(lib.NewToastStack(body.toastAnchor, math.min(360, width), 3))
            body.built = true
        end
        local h1 = body.status.Render(width, "warning", "Guard active",
            "High-cost trainer spells require explicit confirmation before spending gold.",
            "Test guard", openPurchaseGuard)
        body.sound.frame:ClearAllPoints()
        body.sound.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -(h1 + 12))
        local h2 = body.sound.Refresh(width)
        body.toastAnchor:ClearAllPoints()
        body.toastAnchor:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -(h1 + h2 + 24))
        body.toasts.Render({
            { text = "Arcanite Bar x 1 · Keep (Blacksmithing)", icon = 132096, accent = { 0.45, 0.78, 1.0 } },
            { text = "Thorium Arrows low (120 left)", icon = 132382, accent = { 0.95, 0.72, 0.28 } },
        }, 0.85, 1, 1)
        return h1 + h2 + 124
    end,
}))
win.Open()`
  },
  {
    id: "diagnostics",
    title: "Diagnostics, Copy & Tour",
    subtitle: "NewCopyWindow · NewMultiline · NewLogger · NewTutorial",
    archetype: "Proven in CheckThat & SellThat — zero-AceGUI copy, logs & guided tours",
    lua: `local lib = LibStub("LibThatThat-1.0")

local entries = {}
local log = assert(lib.NewLogger({
    addon = "CheckThat",
    entries = entries,
    debug = true,
    limit = 100,
}))
log.Info("Plan", "Loaded %d verification steps", 22)
log.Debug("Bags", "Scanned %d slots in 1.4ms", 64)
log.Warn("Merchant", "Price quote refreshed before staging")
log.Error("Network", "Optional provider Auctionator not loaded")

local pins = {
    { major = "LibThatThat-1.0", minor = 17, revision = "7972b4f810c4d2cb2d15b9388f729ea57778a6a2", sha256 = "4b1cc7055a6ee2d61b7eb65f81a9f5832933bc9caa8498b9b67a475856e4f7f5" },
}
local copyWin = assert(lib.NewCopyWindow(nil, { native = true, selectTitle = "Select all" }))
local win, guide

local function openExport()
    local payload = table.concat(log.Lines(), "\\n") .. "\\n\\n" .. lib.VersionReport(pins)
    copyWin.Show("diagnostics", "Diagnostics Export", payload, "Press Ctrl+C / Cmd+C to copy")
    print("Opened native copy window (" .. #entries .. " log lines)")
end

win = assert(lib.NewWindow({
    title = "Structured Logger, Copy & Guided Tour",
    width = math.min(600, PLAYGROUND_WIDTH - 40),
    height = 430,
    buttonStyle = PLAYGROUND_STYLE,
    actions = {
        { title = "Start Tour", emphasis = "secondary", run = function()
            if not guide then
                guide = assert(lib.NewTutorial(UIParent, 310, {
                    { id = "log", target = win.body, side = "BOTTOM", title = "1. Structured Local History",
                      text = "NewLogger formats timestamped [Addon] [LEVEL] [Area] lines with automatic retention." },
                    { id = "export", target = win.buttons[3], side = "TOP", title = "2. Zero-AceGUI Copy Window",
                      text = "NewCopyWindow({native=true}) opens a read-only export dialog with Select All and Escape close." },
                }, { back = "Back", skip = "Skip", next = "Next", finish = "Finish" },
                function(id) print("Tutorial step -> " .. id) end,
                function(done) print("Tutorial closed (completed=" .. tostring(done) .. ")") end))
            end
            guide.Start()
        end },
        { title = "Append Log", emphasis = "secondary", run = function()
            log.Info("Demo", "Appended event at %.1fs", GetTime())
            print("Appended line #" .. log.Count())
            win.Refresh()
        end },
        { title = "Open Copy Window", primary = true, run = openExport },
    },
    render = function(body, width)
        if not body.history then
            body.history = assert(lib.NewMultiline(body, {
                mode = "history",
                height = 240,
                get = function() return table.concat(log.Lines(), "\\n") end,
            }))
            body.history.frame:SetPoint("TOPLEFT")
        end
        return body.history.Refresh(width, 240)
    end,
}))
win.Open()`
  },
];
