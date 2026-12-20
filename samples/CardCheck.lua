-- Disposable host. No real test result, saved data or protected button.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local v={owner=1,applied=0,saved=""}
ns.card=v
local current,pending,request={}

local function label(parent,font,text,x,y)
    local t=parent:CreateFontString(nil,"OVERLAY",font)
    t:SetPoint("TOPLEFT",x,y)
    t:SetJustifyH("LEFT")
    t:SetText(text)
    return t
end

local function renderDrawer(body,w,key)
    if not v.note then
        v.hint=label(body,"GameFontHighlight","",0,0)
        v.note=assert(lib.NewControl(body,{kind="text",title="Run note",
            scope=function()return v.owner end,get=function()return v.saved end,
            set=function(value)v.saved=value;v.summary:SetText(value~="" and value or "No saved note")end,
            escape=v.drawer.Close,nextField=function()v.save.Focus()end}))
        v.note.frame:SetPoint("TOPLEFT",0,-26)
        v.save=assert(lib.NewControl(body,{kind="button",title="Save",run=function()
            local ok,why=v.note.Commit()
            if ok or why=="clean" then v.drawer.Close() end
        end}))
        v.save.frame:SetPoint("TOPLEFT",v.note.frame,"BOTTOMLEFT",0,-8)
    end
    local editing=key=="note"
    v.note.frame:SetShown(editing)
    v.save.frame:SetShown(editing)
    v.hint:SetWidth(w)
    v.hint:SetText(editing and "Run note" or "Sample only. No result recorded and no run certified.")
    return editing and 34+v.note.Refresh(w)+v.save.Refresh(w) or v.hint:GetStringHeight()
end

local function build()
    local f=lib.NewPanel(UIParent)
    v.frame=f
    f:SetFrameStrata("DIALOG")
    f:SetPoint("CENTER")
    f:EnableMouse(true)
    local function control(o)
        o.width=114
        return assert(lib.NewControl(f,o))
    end
    local function secondary(title,run)
        return control({kind="button",emphasis="secondary",title=title,run=run})
    end
    local function paused()return InCombatLockdown() and "Leave combat first" end
    local function header()
        v.header:SetText("CheckThat   ·   Run "..v.owner.."   ·   Step 2 of 4")
    end
    v.header=label(f,"GameFontNormal","",12,-15)
    header()
    local selected={quests=true,items=true}
    v.categories=control({kind="multi",emphasis="secondary",disabled=paused,
        choices={{id="quests",title="Quests"},{id="items",title="Items"}},
        format=function()return "Categories"end,get=function(id)return selected[id]end,
        set=function(id,on)selected[id]=on end})
    v.categories.frame:SetPoint("TOPRIGHT",-40,-7)
    v.close=assert(lib.NewCloseButton(f,{onClose=function()request("close")end}))
    label(f,"GameFontNormalLarge","Check the quest log",12,-47)
    label(f,"GameFontHighlight","Open the log and verify the highlighted objective.",12,-72)
    v.slot=lib.NewPanel(f,{.09,.1,.12})
    v.slot:SetPoint("TOPLEFT",12,-96)
    -- Ordinary mouse-transparent sibling. LTT only lays out the empty slot.
    v.marker=CreateFrame("Frame",nil,UIParent)
    v.marker:SetFrameStrata("DIALOG")
    v.marker:SetFrameLevel(f:GetFrameLevel()+2)
    local caption=label(v.marker,"GameFontHighlight","Host control · Open quest log\nProtected action · inert example",0,-5)
    caption:SetJustifyH("CENTER")
    caption:SetWidth(260)
    v.marker:SetSize(260,42)
    v.drawer=assert(lib.NewDrawer(f,{back="Back",render=renderDrawer,closed=function()
        v.note.Blur()
        v.note.Discard()
    end}))
    for _,title in ipairs({"Pass","Fail","Skip"}) do
        v[title:lower()]=control({kind="button",title=title,disabled=paused,
            run=function()v.drawer.Open("result","Practice result")end})
    end
    v.expand=secondary("Expand",function()request("expanded")end)
    v.resize=secondary("Resize",function()request("wide")end)
    v.add=secondary("+ Add note",function()
        if not paused() and v.drawer.Open("note","Add a note") then v.note.Focus() end
    end)
    v.setup=label(f,"GameFontHighlight","Setup · Use a quest with two objectives. Close the log after checking both.",12,-225)
    v.summary=label(f,"GameFontHighlightSmall","No saved note",12,0)
    v.summary:SetMaxLines(1)
    v.status=label(f,"GameFontNormalSmall","",12,0)
    v.switch=secondary("Switch run",function()
        v.owner,v.saved,pending=v.owner+1,"",nil
        v.categories.Refresh()
        v.summary:SetText("No saved note")
        v.status:SetText("Run changed · queue cleared")
        header()
    end)
    v.switch.frame:SetPoint("BOTTOMRIGHT",-12,12)
end

local function apply(target)
    if not v.frame then build() end
    current=target
    local f,m=v.frame,v.marker
    m:ClearAllPoints()
    if target.closed then m:Hide();f:Hide();return end
    local width=target.wide and 580 or 380
    local cell=(width-38)/3
    local function row(y,...)
        for i,c in ipairs({...}) do
            c.Refresh(cell)
            c.frame:SetPoint("TOPLEFT",12+(i-1)*(cell+7),-y)
        end
    end
    v.slot:SetSize(width-24,44)
    row(149,v.pass,v.fail,v.skip)
    v.expand.SetText(target.expanded and "Collapse" or "Expand")
    row(184,v.expand,v.resize,v.add)
    v.setup:SetShown(target.expanded)
    v.setup:SetWidth(width-24)
    local height=288+(target.expanded and v.setup:GetStringHeight()+10 or 0)
    f:SetSize(width,height)
    v.summary:SetWidth(width-24)
    v.summary:SetPoint("TOPLEFT",12,60-height)
    v.status:SetPoint("TOPLEFT",12,32-height)
    v.status:SetText("Applied after combat · "..v.applied)
    f:Show()
    -- Convert fresh slot coordinates to UIParent units. Never anchor to a card child.
    local x,y=v.slot:GetCenter()
    if not x or not y then m:Hide();return end
    local scale=v.slot:GetEffectiveScale()/UIParent:GetEffectiveScale()
    m:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x*scale,y*scale)
    m:Show()
end

function request(op)
    local t=pending or {owner=v.owner,expanded=current.expanded,wide=current.wide,closed=current.closed}
    if op=="open" or op=="close" then t.closed=op=="close" else t[op]=not t[op] end
    if not InCombatLockdown() then pending=nil;apply(t);return end
    pending=t
    if v.status then
        v.status:SetText(t.closed and "Queued · Close" or "Queued · "..(t.wide and "Wide" or "Compact")
            ..(t.expanded and " · Expanded" or " · Collapsed"))
    end
end

local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_REGEN_DISABLED" then
        if v.frame then v.drawer.Close();v.categories.Refresh() end
    elseif not InCombatLockdown() then
        if v.frame then v.categories.Refresh() end
        if not pending then return end
        local t=pending
        pending=nil
        if t.owner==v.owner then v.applied=v.applied+1;apply(t) end
    end
end)
SLASH_LTTCARD1="/lttcard"
SlashCmdList.LTTCARD=function()request("open")end
