-- A temporary addon that shows the shared notices. Three made-up addons send them.
-- Delete tests/demo when the feature ships.
local name,ns=...
local lib=LibStub("LibThatThat-1.0")
ns.after=lib.NewWindow
local icons="Interface\\Icons\\"
local addons={
    {id="LTTDemoLoot",title="Loot Helper",category="loot",text="Arcanite Bar x1",detail="Goes with your Blacksmithing.",image=icons.."INV_Misc_Bag_08"},
    {id="LTTDemoQuest",title="Quest Guide",text="Next: Blackrock Depths",detail="Burning Steppes",image=icons.."INV_Misc_Map_01"},
    {id="LTTDemoCoach",title="Coach",text="Save your gold",detail="This rank costs 50s. The guide says to buy only the first rank."},
}
local levels={{"very_low","Very low"},{"low","Low"},{"normal","Normal"},{"high","High"},{"emergency","Emergency"}}
local sounds={high=8959,emergency=8959} -- raid warning
local turn,count=0,0
local log,view={},nil
local function send(level,more)
    turn=turn%#addons+1
    local a=addons[turn]
    local o={type="demo",title=a.text,detail=a.detail,image=a.image,urgency=level,sound=sounds[level] and {id=sounds[level]}}
    for k,v in pairs(more or {}) do o[k]=v end
    local ok,why=a.source.Send(o)
    -- A muted notice already reaches the log as an event.
    if not ok and why~="muted" then
        table.insert(log,1,a.title..": not accepted ("..(why=="full" and "20 are already waiting" or tostring(why))..")")
        log[9]=nil
        if view and view.frame:IsShown() then view.Refresh() end
    end
end
local function numbered(level) count=count+1; send(level,{title=("%s %d"):format(level:gsub("_"," "),count)}) end

local words={shown="appeared",updated="changed",waited="waits",skipped="was skipped",muted="was muted",
    cancelled="was removed",expired="ended"}
local function heard(event,r)
    if not r.source:find("^LTTDemo") then return end
    local level=r.urgency~=r.requested and (" (%s, lowered from %s)"):format(r.urgency,r.requested) or (" (%s)"):format(r.urgency)
    table.insert(log,1,r.sourceTitle..": "..r.title.." "..words[event]..level:gsub("_"," "))
    log[9]=nil
    if view and view.frame:IsShown() then view.Refresh() end
end

-- The settings controls that any addon can offer. A left-out field is cleared, so start from Get.
local settings
local function chosen(key) return settings.Get()[key] end
local function look(changes)
    local all=settings.Get()
    for k,v in pairs(changes) do if v=="auto" then all[k]=nil else all[k]=v end end
    assert(settings.SetLook(all))
end
local function move(display)
    local ok,why=settings.Move(display)
    if not ok then
        local text={busy="Press Done or Cancel on the one you are moving.",combat="Wait until combat ends."}
        send("normal",{title="Cannot move now",detail=text[why] or why})
    end
end
local function choice(a,title,key,value)
    return {title=title,kind="check",get=function() return settings.Get().sources[a.id][key]==value end,set=function(on)
        local mine=settings.Get().sources[a.id]
        mine[key]=on and value or nil
        assert(settings.SetAddon(a.id,mine))
    end}
end
local function logLines(parent)
    local frame=CreateFrame("Frame",nil,parent)
    local text=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    text:SetPoint("TOPLEFT")
    text:SetJustifyH("LEFT")
    return {frame=frame,Refresh=function(width)
        text:SetWidth(width)
        text:SetText(#log>0 and table.concat(log,"\n") or "Nothing yet. Press a button above.")
        frame:SetSize(width,text:GetStringHeight()+4)
        return text:GetStringHeight()+4
    end}
end
local function items()
    local one={}
    for i,level in ipairs(levels) do one[i]={title=level[2],run=function() send(level[1]) end} end
    local list={
        {heading="Send one notice"},{actions=one},
        {description="In a fight, Very low and Low wait until it ends."},
        {description="Seconds to read: Very low 2, Low 2.5, Normal 2.95, High 3.35, Emergency 3.7. Each then fades for 0.4 seconds."},
        {heading="Where and how many"},
        {title="How many show at once",kind="range",min=1,max=20,step=1,exact=true,get=function() return chosen("rows") end,
            set=function(v) look({rows=v}) end},
        {description=("Your screen has room for %d."):format(math.min(20,math.floor((UIParent:GetHeight()+8)/64)))},
        {title="More notices go",kind="choice",choices={{id="auto",title="Up or down, by position"},{id="up",title="Up"},{id="down",title="Down"}},
            get=function() return chosen("grow") or "auto" end,set=function(v) look({grow=v}) end},
        {actions={{title="Open the notice settings",run=function() addons[1].source.OpenSettings() end}}},
        {actions={{title="Move the notices",run=function() move() end},
            {title="Back to the top center",run=function() look({point="TOP",x=0,y=-140}) end}}},
        {title="Loot in its own stack",kind="check",get=function() return settings.Get().displays.loot~=nil end,set=function(on)
            assert(settings.SetDisplay("loot",on and {title="Loot"} or nil))
            assert(settings.SetCategory("loot",on and {display="loot"} or nil))
        end},
        {actions={{title="Move the loot stack",run=function() move("loot") end}},
            visible=function() return settings.Get().displays.loot~=nil end},
        {actions={{title="Put everything in one stack",run=function() assert(settings.Reset()) end}}},
        {heading="Try a situation"},
        {actions={
            {title="Six at once",run=function()
                for _,level in ipairs({"normal","normal","low","high","normal","low"}) do numbered(level) end
            end},
            {title="Twenty at once",run=function()
                for i=1,20 do numbered(({"low","normal","high"})[i%3+1]) end
            end},
            {title="Four emergencies",run=function() for _=1,4 do numbered("emergency") end end},
            {title="Same one again",run=function()
                count=count+1
                turn=0
                send("normal",{key="same",title="Copper Ore x"..count})
            end},
            {title="Long text",run=function()
                send("normal",{title=("A very long title "):rep(6),detail=("A long explanation that does not fit. "):rep(6)})
            end},
            {title="Clear all",run=function() for _,a in ipairs(addons) do a.source.Cancel() end end},
        }},
    }
    for _,a in ipairs(addons) do
        list[#list+1]={heading=a.title}
        list[#list+1]=choice(a,"Treat as less important","maximum","low")
        list[#list+1]=choice(a,"Mute","muted",true)
        list[#list+1]=choice(a,"Show in its own place","detached",true)
    end
    list[#list+1]={heading="What happened, newest first"}
    list[#list+1]={create=logLines}
    return list
end
local function open()
    if not view then
        local form
        -- Keep clear of the notices at the top center, also on a small screen.
        local width=math.max(340,math.min(430,(UIParent:GetWidth()-280)/2-24))
        view=assert(lib.NewWindow({title="Shared notices demo",width=width,height=600,render=function(body,width)
            if not form then
                form=assert(lib.NewForm(body,items(),function() end))
                form.frame:SetPoint("TOPLEFT")
            end
            return form.Refresh(width)
        end}))
        view.frame:ClearAllPoints()
        view.frame:SetPoint("LEFT",UIParent,"LEFT",12,0)
    end
    if view.frame:IsShown() then view.Close() else view.Open() end
end
ns.open=open

local f=CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent",function()
    if not lib.RegisterNotices then
        print("Shared notices demo: another addon loaded a newer LibThatThat without shared notices.")
        return
    end
    -- LibStub keeps the first copy of one version, which can be an older test build.
    if ns.before==ns.after and select(2,LibStub("LibThatThat-1.0"))==ns.minor then
        print("Shared notices demo: another addon loaded its own copy of this LibThatThat version. If no notices"
            .." appear, turn off !LTTLatest and reload.")
    end
    LTTNoticesDemoDB=LTTNoticesDemoDB or {}
    LTTNoticesDemoDB.settings=LTTNoticesDemoDB.settings or LTTNoticesDemoDB.look or {}
    LTTNoticesDemoDB.look=nil
    settings=assert(lib.NoticeSettings("LTTDemoSettings",{saved=LTTNoticesDemoDB.settings,
        changed=function() if view and view.frame:IsShown() then view.Refresh() end end}))
    ns.settings=settings
    for _,a in ipairs(addons) do
        LTTNoticesDemoDB[a.id]=LTTNoticesDemoDB[a.id] or {}
        a.source=assert(lib.RegisterNotices(a.id,{title=a.title,icon=a.image,category=a.category,saved=LTTNoticesDemoDB[a.id]}))
    end
    assert(lib.ObserveNotices(name,heard))
    ns.addons=addons
    SLASH_LTTNOTICES1="/lttnotices"
    SlashCmdList.LTTNOTICES=open
    print("Shared notices demo: type /lttnotices.")
end)
