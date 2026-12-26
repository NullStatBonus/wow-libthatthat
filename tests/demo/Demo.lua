-- A temporary addon that shows the shared notices. Three made-up addons send them.
-- Delete tests/demo when the feature ships.
local name,ns=...
local lib=LibStub("LibThatThat-1.0")
ns.after=lib.NewWindow
local icons="Interface\\Icons\\"
local addons={
    {id="LTTDemoLoot",title="Loot Helper",text="Arcanite Bar x1",detail="Goes with your Blacksmithing.",image=icons.."INV_Misc_Bag_08"},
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

-- Where notices show and how many. A new registration hands these to LTT like a player's own choice.
local settings
local function look(changes)
    local saved=LTTNoticesDemoDB.look or {notices={version=1,shared={revision=0}}}
    LTTNoticesDemoDB.look=saved
    local s=saved.notices.shared
    for k,v in pairs(changes) do s[k]=v end
    s.changed,s.revision,s.writer=math.max(time(),s.changed or 0),(s.revision or 0)+1,"LTTDemoSettings"
    if settings then settings.Release() end
    settings=assert(lib.RegisterNotices("LTTDemoSettings",{title="Demo settings",saved=saved}))
end
local function chosen(key,default)
    local saved=LTTNoticesDemoDB.look
    local v=saved and saved.notices.shared[key]
    if v==nil then return default end
    return v
end
local box
local function placeBox()
    local spot=lib.FitPosition(box,UIParent,{point=chosen("point","TOP"),x=chosen("x",0),y=chosen("y",-140)})
    box:ClearAllPoints()
    box:SetPoint(spot.point,UIParent,spot.point,spot.x,spot.y)
end
local function moving(on)
    if not box then
        if not on then return end
        box=assert(lib.NewPanel(UIParent,{.1,.25,.4}))
        box:SetSize(280,56)
        box:SetFrameStrata("FULLSCREEN_DIALOG")
        box:EnableMouse(true)
        box:SetMovable(true)
        box:SetClampedToScreen(true)
        box:RegisterForDrag("LeftButton")
        local text=box:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        text:SetPoint("CENTER")
        text:SetText("Drag me. Notices start here.")
        box:SetScript("OnDragStart",box.StartMoving)
        box:SetScript("OnDragStop",function()
            box:StopMovingOrSizing()
            local _,y=box:GetCenter()
            local spot=lib.CapturePosition(box,UIParent,y<UIParent:GetHeight()/2 and "BOTTOM" or "TOP")
            if spot then look(spot) end
        end)
    end
    if on then placeBox() end
    box:SetShown(on)
end

local function choices(a)
    local saved=LTTNoticesDemoDB[a.id]
    saved.notices=saved.notices or {version=1}
    saved.notices.scopes=saved.notices.scopes or {}
    saved.notices.scopes.default=saved.notices.scopes.default or {}
    return saved.notices.scopes.default
end
local function choice(a,title,key,value)
    return {title=title,kind="check",get=function() return choices(a)[key]~=nil end,set=function(on)
        choices(a)[key]=on and value or nil
        a.source.Cancel()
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
        {title="How many show at once",kind="range",min=1,max=20,step=1,exact=true,get=function() return chosen("rows",3) end,
            set=function(v) look({rows=v}) end},
        {description=("Your screen has room for %d."):format(math.min(20,math.floor((UIParent:GetHeight()+8)/64)))},
        {title="More notices go",kind="choice",choices={{id="auto",title="Up or down, by position"},{id="up",title="Up"},{id="down",title="Down"}},
            get=function() return chosen("grow","auto") end,set=function(v) look({grow=v}) end},
        {title="Show the box to drag",kind="check",get=function() return box~=nil and box:IsShown() end,set=moving},
        {actions={{title="Back to the top center",run=function()
            look({point="TOP",x=0,y=-140})
            if box then placeBox() end
        end}}},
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
    for i,a in ipairs(addons) do
        list[#list+1]={heading=a.title}
        list[#list+1]=choice(a,"Treat as less important","maximum","low")
        list[#list+1]=choice(a,"Mute","muted",true)
        list[#list+1]={title="Show in its own place",kind="check",get=function() return choices(a).detached==true end,
            set=function(on)
                choices(a).detached,choices(a).own=on or nil,on and {point="TOPRIGHT",x=-40,y=-160-i*80} or nil
                a.source.Cancel()
            end}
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
    look({})
    for _,a in ipairs(addons) do
        LTTNoticesDemoDB[a.id]=LTTNoticesDemoDB[a.id] or {}
        a.source=assert(lib.RegisterNotices(a.id,{title=a.title,icon=a.image,saved=LTTNoticesDemoDB[a.id]}))
    end
    assert(lib.ObserveNotices(name,heard))
    ns.addons=addons
    SLASH_LTTNOTICES1="/lttnotices"
    SlashCmdList.LTTNOTICES=open
    print("Shared notices demo: type /lttnotices.")
end)
