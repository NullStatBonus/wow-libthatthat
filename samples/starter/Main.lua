local name,ns=...
local L=ns.L
local command=name:upper()

local function reply(text)
    local lib=ns.LTTProvider(17,"FormatChatLine")
    if not lib then print("["..name.."] "..text);return end
    for line in text:gmatch("[^\r\n]+") do
        local message=lib.FormatChatLine(name,line)
        if message then print(message) end
    end
end

function ns.Initialize()
    if ns.db then return true end
    local db,why=ns.OpenDatabase({profile={greet=false}})
    if not db then reply(L.Unavailable.." · "..why);return false end
    ns.db=db
    return true
end

local function home(body,width)
    if not ns.form then
        ---@type LibThatThat
        local lib=assert(ns.LTTProvider(17,"NewForm"))
        local db=ns.db
        local function available() return db==ns.db and db.sv==_G[name.."DB"] end
        ns.form=assert(lib.NewForm(body,{{kind="check",title=L["Show greeting"],
            scope=function()return db:GetCurrentProfile() end,
            disabled=function()if not available() then return L.Unavailable end end,
            get=function()return available() and db.profile.greet end,
            set=function(value)if available() then db.profile.greet=value end end}}))
        ns.form.frame:SetPoint("TOPLEFT")
    end
    return ns.form.Refresh(width)
end

local function open(msg)
    ---@type LibThatThat?, string
    local lib,why=ns.LTTProvider(17,"NewSettingsWindow","VersionReport","NewAbout","NewForm")
    if not lib then reply(L.Unavailable.." · "..why);return end
    if msg=="diagnostics" then reply(lib.VersionReport(ns.LibThatThatPins));return end
    msg=msg:lower():match("^%s*(.-)%s*$")
    msg=msg:match("^settings%s+(.+)$") or msg
    if not ns.window then
        local db,about=ns.db
        local pages={{id="home",title=L.Home,render=home}}
        do
            local provider,reason=ns.LTTProvider(16,"NewProfilesPage")
            if provider then
                pages[#pages+1]=assert(provider.NewProfilesPage(ns.ProfileActions(db)))
            else
                pages[#pages+1]={id="profiles",title=L.Profiles}
                reply(L.Profiles.." · "..reason)
            end
        end
        pages[#pages+1]={id="about",title=L.About,render=function(body,w)
            about=about or assert(lib.NewAbout(body,w,ns.LibThatThatPins,{libraries=L.Libraries,
                active=L.Active,embedded=L.Embedded,missing=L.Missing,matching=L.Matching,
                newer=L.Newer,older=L.Older}))
            about.Refresh()
            return about.height
        end}
        ns.window=assert(lib.NewSettingsWindow({app=name,title=name,addonTitle=L.Addon,native=true,
            scope=function()return db:GetCurrentProfile() end,pages=pages}))
    end
    ns.window.Open((msg=="profiles" or msg=="about") and msg or "home")
end

function ns.Start()
    ns.WatchProfiles(true)
    _G["SLASH_"..command.."1"]="/"..name:lower()
    SlashCmdList[command]=open
    if ns.db.profile.greet then reply(L["Hello!"]) end
end

function ns.Stop()
    ns.WatchProfiles(false)
    if ns.window then ns.window.Close() end
    if SlashCmdList[command]==open then
        SlashCmdList[command]=nil
        _G["SLASH_"..command.."1"]=nil
    end
    if ns.CancelQuote then ns.CancelQuote() end
end
