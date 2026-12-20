local name,ns=...
local L=ns.L
local addon=LibStub("AceAddon-3.0"):NewAddon(name)
ns.addon=addon

-- Use AceDB's operations directly. Only LTT presents a confirmation.
function ns.ProfileActions(db)
    return {
        read=function()
            local names,unused=db:GetProfiles(),{}
            for _,key in ipairs(names) do unused[key]=true end
            for character,active in pairs(db.sv.profileKeys) do
                unused[character],unused[active]=nil,nil
            end
            return {owner=db,active=db:GetCurrentProfile(),character=db.keys.char,
                names=names,deletable=unused}
        end,
        apply=function(op,key)
            if op=="switch" or op=="create" then db:SetProfile(key)
            elseif op=="copy" then db:CopyProfile(key)
            elseif op=="reset" then db:ResetProfile()
            elseif op=="delete" then db:DeleteProfile(key)
            else return false end
            return true
        end,
    }
end

function addon:OnInitialize()
    local db=LibStub("AceDB-3.0"):New(name.."DB",{profile={greet=true}},true)
    self.db=db
    local registry=LibStub("AceConfigRegistry-3.0")
    local options={type="group",name=name,args={
        home={type="group",name=L.Home,args={
            greet={type="toggle",name=L["Show greeting"],
                get=function()return db.profile.greet end,
                set=function(_,v)db.profile.greet=v end}}},
    }}
    if not ns.LTTProvider(16,"NewProfilesPage") then
        options.args.profiles=LibStub("AceDBOptions-3.0"):GetOptionsTable(db)
    end
    registry:RegisterOptionsTable(name,options)
    local function refresh() registry:NotifyChange(name) end
    for _,event in ipairs({"OnProfileChanged","OnProfileCopied","OnProfileReset","OnProfileDeleted"}) do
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
            local provider=ns.LTTProvider(16,"NewProfilesPage")
            local profiles=provider and assert(provider.NewProfilesPage(ns.ProfileActions(db)))
                or {id="profiles",title=L.Profiles}
            ns.window=assert(lib.NewSettingsWindow({app=name,title=name,addonTitle=L.Addon,
                scope=function()return db:GetCurrentProfile() end,
                pages={{id="home",title=L.Home},profiles,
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
