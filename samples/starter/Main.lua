local name,ns=...
local L=ns.L
local addon=LibStub("AceAddon-3.0"):NewAddon(name)
ns.addon=addon

function addon:OnInitialize()
    local db=LibStub("AceDB-3.0"):New(name.."DB",{profile={greet=true}},true)
    self.db=db
    local registry=LibStub("AceConfigRegistry-3.0")
    local options={type="group",name=name,args={
        home={type="group",name=L.Home,args={
            greet={type="toggle",name=L["Show greeting"],
                get=function()return db.profile.greet end,
                set=function(_,v)db.profile.greet=v end}}},
        profiles=LibStub("AceDBOptions-3.0"):GetOptionsTable(db),
    }}
    registry:RegisterOptionsTable(name,options)
    local function refresh() registry:NotifyChange(name) end
    for _,event in ipairs({"OnProfileChanged","OnProfileCopied","OnProfileReset"}) do
        db.RegisterCallback(self,event,refresh)
    end
    ns.settings=options
    local command=name:upper()
    _G["SLASH_"..command.."1"]="/"..name:lower()
    SlashCmdList[command]=function(msg)
        local lib,why=ns.LTTProvider(9,"NewSettingsWindow","VersionReport","NewAbout")
        if not lib then print(name,why);return end
        if msg=="diagnostics" then print(lib.VersionReport(ns.LibThatThatPins));return end
        if not ns.window then
            local about
            ns.window=assert(lib.NewSettingsWindow({app=name,title=name,addonTitle=L.Addon,
                scope=function()return db:GetCurrentProfile() end,
                pages={{id="home",title=L.Home},{id="profiles",title=L.Profiles},
                    {id="about",title=L.About,render=function(body,w)
                        if not about then
                            about=assert(lib.NewAbout(body,w,ns.LibThatThatPins,{libraries=L.Libraries,
                                active=L.Active,embedded=L.Embedded,missing=L.Missing,matching=L.Matching,
                                newer=L.Newer,older=L.Older}))
                        end
                        about.Refresh()
                        return about.height
                    end}}}))
        end
        ns.window.Open("home")
    end
end

function addon:OnEnable()
    if self.db.profile.greet then print(name,L["Hello!"]) end
end
