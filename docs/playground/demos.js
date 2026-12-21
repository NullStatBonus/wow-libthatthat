/* Real LibThatThat-1.0.lua archetype demos */
window.LTT_DEMOS = [
  {
    id: "settings",
    title: "Settings & Profiles",
    subtitle: "NewSettingsWindow · NewFormPage · NewProfilesPage",
    archetype: "Zero-Ace3 native settings with Profiles & About",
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
        if op == "switch" then
            store.profiles[key] = store.profiles[key] or { greet = true, minCopper = 12500, mode = "toast", marks = { bags = true } }
            store.active = key
        elseif op == "create" then
            store.profiles[key] = { greet = true, minCopper = 12500, mode = "toast", marks = { bags = true } }
            store.active = key
        elseif op == "reset" then
            store.profiles[store.active] = { greet = true, minCopper = 12500, mode = "toast", marks = { bags = true } }
        elseif op == "delete" then
            store.profiles[key] = nil
        end
        print("Profile op: " .. op .. " (" .. tostring(key or store.active) .. ")")
        return true
    end,
}))

local about = {
    id = "about", title = "About",
    render = function(body, width)
        if not body.about then
            body.about = assert(lib.NewAbout(body, width, {
                { major = "LibThatThat-1.0", embedded = 17, revision = "1.0.17", sha256 = "4b1cc7055a6ee2d6" },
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
    title: "Merchant & Analytics",
    subtitle: "NewChart · NewSummaryCard · NewDataTable · NewDrawer",
    archetype: "Proven in SellThat — charts, KPI cards, tables & drill-down",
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

local win
win = assert(lib.NewWindow({
    title = "Finance Report · Last 5 Days",
    width = math.min(680, PLAYGROUND_WIDTH - 40),
    height = 480,
    buttonStyle = PLAYGROUND_STYLE,
    status = function() return "Click any bar or table row to inspect that day" end,
    actions = {
        { title = "Refresh", run = function() print("Refreshed ledger"); win.Refresh() end },
        { title = "Export CSV", primary = true, run = function() print("Exported 5 days") end },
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
                    return db.status.Render(dw, "info", "Day detail: " .. tostring(key),
                        "Confirmed sales and auction proceeds for " .. tostring(key) .. ". Underlying filters and scroll stay preserved.")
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
            local sortCol, sortAsc = "day", true
            body.grid = assert(lib.NewDataTable(body, {
                columns = {
                    { id = "day",   title = "Day",      weight = 2, sortable = true },
                    { id = "total", title = "Proceeds", numeric = true, sortable = true },
                },
                sorted = function() return sortCol, sortAsc end,
                sort = function(col, asc)
                    sortCol, sortAsc = col, asc
                    print("Sort by " .. col .. " (" .. (asc and "asc" or "desc") .. ")")
                    body.grid.Render(rows, width, 150)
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

        local y = ch + 10
        body.chart.frame:ClearAllPoints()
        body.chart.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y)
        body.chart.Render(rows, width, 145, 1)

        y = y + 155
        body.grid.frame:ClearAllPoints()
        body.grid.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y)
        body.grid.Render(rows, width, 150)
        return y + 160
    end,
}))
win.Open()`
  },
  {
    id: "collections",
    title: "Collection Browser",
    subtitle: "NewCollectionBrowser (Tree · Ledger · Gallery)",
    archetype: "Proven in KeepThat — 3 views from 1 data source",
    lua: `local lib = LibStub("LibThatThat-1.0")

local marks = { ["12360:endgame"] = true, ["14047:leveling"] = true }
local catalog = {
    smith = {
        { id = "s12360", itemID = 12360, title = "Arcanite Bar",   icon = 132096, required = "12", owned = "7", remaining = "5", shortage = 5 },
        { id = "s12359", itemID = 12359, title = "Thorium Bar",    icon = 134459, required = "40", owned = "40", remaining = "0", shortage = 0 },
    },
    tailor = {
        { id = "t14047", itemID = 14047, title = "Runecloth",      icon = 132889, required = "60", owned = "22", remaining = "38", shortage = 38 },
        { id = "t12360", itemID = 12360, title = "Arcanite Bar",   icon = 132096, required = "2",  owned = "7",  remaining = "0",  shortage = 0 },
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
    height = 470,
    buttonStyle = PLAYGROUND_STYLE,
    render = function(body, width)
        if not body.browser then
            body.browser = assert(lib.NewCollectionBrowser(body, source))
            body.browser.frame:SetPoint("TOPLEFT")
        end
        return body.browser.Layout(width, 390)
    end,
}))
win.Open()`
  },
  {
    id: "tracker",
    title: "Compact HUD Tracker",
    subtitle: "NewTracker · Jump / Expand / More · NewActionMenu",
    archetype: "Proven in Closest Vendor & CheckThat",
    lua: `local lib = LibStub("LibThatThat-1.0")

local current, expanded, outlined = "arrows", { arrows = true }, false
local tracker, menu

local win = assert(lib.NewWindow({
    title = "Supply HUD & Checklist Tracker",
    width = math.min(460, PLAYGROUND_WIDTH - 40),
    height = 420,
    buttonStyle = PLAYGROUND_STYLE,
    status = function() return "Selected: " .. tostring(current) .. " · Click left to expand, right for menu" end,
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
                select = function(id) current = id; print("Jump -> " .. id); tracker.Refresh() end,
                expand = function(id) expanded[id] = not expanded[id]; tracker.Refresh() end,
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
        assert(tracker.Refresh(width, 310))
        return 320
    end,
}))
win.Open()`
  },
  {
    id: "confirm",
    title: "Confirmations & Alerts",
    subtitle: "NewConfirmation · NewStatus · NewToastStack · NewSoundPicker",
    archetype: "Proven in Don't Do That — high-stakes safety guards",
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
    if not ok then print("Confirmation blocked: " .. tostring(why)) end
end

local win = assert(lib.NewWindow({
    title = "Safety Guards & Alerts",
    width = math.min(540, PLAYGROUND_WIDTH - 40),
    height = 420,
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
            body.toastAnchor:SetSize(math.min(340, width), 100)
            body.toasts = assert(lib.NewToastStack(body.toastAnchor, math.min(340, width), 3))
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
        return h1 + h2 + 120
    end,
}))
win.Open()`
  },
  {
    id: "diagnostics",
    title: "Diagnostics & Copy",
    subtitle: "NewCopyWindow (native) · NewLogger · VersionReport",
    archetype: "Proven in CheckThat — zero-AceGUI exports & structured logs",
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
    { major = "LibThatThat-1.0", embedded = 17, revision = "1.0.17", sha256 = "4b1cc7055a6ee2d6" },
}
local copyWin = assert(lib.NewCopyWindow(nil, { native = true, selectTitle = "Select all" }))

local function openExport()
    local payload = table.concat(log.Lines(), "\\n") .. "\\n\\n" .. lib.VersionReport(pins)
    copyWin.Show("diagnostics", "Diagnostics Export", payload, "Press Ctrl+C / Cmd+C to copy")
    print("Opened native copy window (" .. #entries .. " log lines)")
end

local win = assert(lib.NewWindow({
    title = "Structured Logger & Native Copy",
    width = math.min(580, PLAYGROUND_WIDTH - 40),
    height = 420,
    buttonStyle = PLAYGROUND_STYLE,
    actions = {
        { title = "Append Log Line", emphasis = "secondary", run = function()
            log.Info("Demo", "Player clicked append at %.1fs", GetTime())
            print("Appended line #" .. log.Count())
            win.Refresh()
        end },
        { title = "Open Copy Window", primary = true, run = openExport },
    },
    render = function(body, width)
        if not body.history then
            body.history = assert(lib.NewMultiline(body, {
                mode = "history",
                get = function() return table.concat(log.Lines(), "\\n") end,
            }))
            body.history.frame:SetPoint("TOPLEFT")
        end
        return body.history.Refresh(width)
    end,
}))
win.Open()`
  },
];
