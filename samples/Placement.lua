-- UX-7. Disposable frames only. Never attach to Blizzard's merchant.
local _,ns=...
local ux=ns.UX
function ux.Placement(parent)
    local m={saved={x=28,y=48},owner={},saves=0,locked=false}
    local frame=ux.lib.NewPanel(parent)
    m.frame=frame
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetSize(280,100)
    frame:Hide()
    local status=ux.lib.NewStatus(frame)
    status.frame:SetPoint("TOPLEFT",8,-8)
    local function paint(x,y)
        local scale=frame:GetScale()
        local w,h=parent:GetWidth()/scale,parent:GetHeight()/scale
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT",parent,"TOPLEFT",math.max(0,math.min(x/scale,w-frame:GetWidth())),
            -math.max(0,math.min(y/scale,h-frame:GetHeight())))
    end
    local function apply()paint(m.saved.x,m.saved.y)end
    local function offset()
        local s=frame:GetScale()
        return frame:GetLeft()*s-parent:GetLeft(),parent:GetTop()-s*frame:GetTop()
    end
    local function commit(point)
        m.saves=m.saves+1
        if m.fail then return false end
        m.saved=point
        return true
    end
    local move=ux.lib.NewMove({
        owner=function()return m.owner end,locked=function()return m.locked or InCombatLockdown()end,
        preview=function(id)
            m.session=id
            apply()
            frame:EnableMouse(true);frame:EnableKeyboard(true);frame:SetPropagateKeyboardInput(true)
            frame:Show()
        end,
        stop=function()frame:StopMovingOrSizing()end,
        candidate=function()
            paint(offset())
            local x,y=offset()
            return {x=x,y=y}
        end,
        commit=commit,
        apply=apply,finish=function()
            m.session=nil
            frame:EnableMouse(false);frame:EnableKeyboard(false);frame:Hide()
        end})
    m.done=move.Done
    function m.cancel()if m.session then move.Cancel(m.session) end end
    function m.reset()
        if m.locked or InCombatLockdown() then return false end
        m.cancel()
        local ok=commit({x=28,y=48})
        apply()
        return ok
    end
    function m.resize()m.cancel();apply()end
    function m.lock(v)m.locked=v;if v then m.cancel()end end
    function m.begin()
        m.cancel()
        local id=move.Begin()
        if id then
            m.actions.buttons.done:SetScript("OnClick",function()move.Done(id)end)
            m.actions.buttons.cancel:SetScript("OnClick",function()move.Cancel(id)end)
        end
        return id
    end
    local h=status.Render(264,"info","Move sample","Drag this tracker. Done saves its position.")
    local footer=CreateFrame("Frame",nil,frame)
    footer:SetPoint("TOPLEFT",8,-h-12);footer:SetSize(264,28)
    m.actions=ux.lib.NewActions(footer,264,{{id="done",title="Done",run=function()end},
        {id="cancel",title="Cancel",run=m.cancel}})
    frame:SetHeight(h+22+m.actions.height)
    frame:SetClampedToScreen(true)
    frame:SetScript("OnDragStart",function()
        if m.session and not m.locked and not InCombatLockdown() then frame:StartMoving() end
    end)
    frame:SetScript("OnDragStop",frame.StopMovingOrSizing)
    frame:SetScript("OnKeyDown",function(_,key)
        if InCombatLockdown() then return end
        frame:SetPropagateKeyboardInput(key~="ESCAPE")
        if key=="ESCAPE" then m.cancel() end
    end)
    frame:SetScript("OnHide",m.cancel)
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:RegisterEvent("DISPLAY_SIZE_CHANGED")
    frame:RegisterEvent("UI_SCALE_CHANGED")
    frame:SetScript("OnEvent",function()if m.session then m.resize() end end)
    return m
end

ux.Page("Move",function()
    local m=ux.Placement(UIParent)
    ux.move=m
    local note="Drag the sample. Close it without saving with Escape."
    return {
        ux.Status(function()return "info","Sample tracker",note end),
        ux.Actions("Move sample",function()m.begin()end,"Reset position",m.reset),
        {kind="check",title="Lock placement",get=function()return m.locked end,set=m.lock},
        ux.Actions("Interrupt with warning",function()
            m.cancel();note="Live warning simulated. Draft discarded.";ux.Refresh()
        end,"Switch owner",function()
            m.cancel();m.owner={};m.saved,m.other=m.other or {x=80,y=56},m.saved
            note="Changed character. Move again to see its saved position.";ux.Refresh()
        end)
    },m.cancel
end)

local function attach(host,name)
    local p={query="",selected=1,opened=0}
    local lib=ux.lib
    local render
    local function detail()
        if not p.selected then return end
        local offset=p.panel.scroll:GetVerticalScroll()
        local inSearch=offset==0 and p.search.inputs.value:HasFocus()
        p.opened=p.opened+1
        p.search.inputs.value:ClearFocus()
        p.drawer.Open(p.selected,"Stack "..p.selected,function()
            render()
            p.panel.scroll:SetVerticalScroll(offset)
            if inSearch then p.search.Focus() end
        end)
    end
    local panel=assert(lib.NewCompanionWindow(host,{title=name,width=320,height=360,
        scroll=true,scrollStep=32,actions={{id="inspect",title="Inspect stack",run=detail}}}))
    p.panel=panel
    panel.frame:SetFrameStrata(host:GetFrameStrata())
    local empty=lib.NewStatus(panel.content)
    local protected=name=="KeepThat"
    function render()
        local width=panel.content:GetWidth()
        local y=p.search.Refresh(width)+8
        local first,selected
        for i,row in ipairs(p.list) do
            local item=(i%2==1 and "Runecloth" or "Silk Cloth").." · "..i
            local shown=item:lower():find(p.query:lower(),1,true)
            row.frame:SetShown(shown~=nil)
            if shown then
                first=first or i
                if p.selected==i then selected=i end
                row.frame:ClearAllPoints();row.frame:SetPoint("TOPLEFT",0,-y)
                y=y+row.Render(width,"info",item,protected and "Protected · Keep this crafting material." or
                    "Review only · No sale will occur.", (i==p.selected and "Selected · " or "").."Inspect "..i,
                    function()p.selected=i;detail()end)+8
            end
        end
        empty.frame:SetShown(not first)
        if not first then
            empty.frame:SetPoint("TOPLEFT",0,-y)
            y=y+empty.Render(width,"info","No matches","Clear the filter to see every stack.")
        end
        p.selected=selected or first
        panel.actions.inspect:SetEnabled(first~=nil)
        panel.SetContentHeight(y)
    end
    p.search=lib.NewControl(panel.content,{title="Filter stacks",kind="search",get=function()return p.query end,
        set=function(v)p.query=v;render()end})
    p.search.frame:SetPoint("TOPLEFT")
    p.list={}
    for i=1,8 do p.list[i]=lib.NewStatus(panel.content) end
    p.drawer=lib.NewDrawer(panel.frame,{back="Back",render=function(parent,w,id)
        parent.lines=parent.lines or {}
        local y=0
        for i=1,8 do
            local t=parent.lines[i] or lib.NewStatus(parent)
            parent.lines[i]=t
            t.frame:ClearAllPoints();t.frame:SetPoint("TOPLEFT",0,-y)
            y=y+t.Render(w,"info","Stack "..id.." · Sample "..i,
                "Protected crafting material. Review available stock before leaving the merchant.")+8
        end
        return y
    end})
    render()
    return p
end

function ux.Dock(order)
    local host=ux.lib.NewPanel(UIParent)
    host:SetFrameStrata("FULLSCREEN_DIALOG");host:EnableMouse(true);host:Hide()
    local scene={host=host}
    function scene.place(left,right,h)
        host:ClearAllPoints()
        host:SetSize(UIParent:GetWidth()-left-right,h)
        host:SetPoint("TOPLEFT",UIParent,"TOPLEFT",left,-40)
        if scene.first then scene.first.panel.Refresh() end
    end
    local function layout(single)
        local side=math.max(0,(UIParent:GetWidth()-300)/2)
        if (single or side<326) and UIParent:GetWidth()>=626 then scene.place(0,326,246)
        else scene.place(side,side,math.min(360,UIParent:GetHeight()-52)) end
        host:Show()
    end
    scene.open=layout
    host:SetSize(300,360)
    host:SetPoint("CENTER")
    local form=ux.lib.NewForm(host,{{heading="Sample merchant"},
        ux.Status(function()
            if UIParent:GetWidth()<626 then return "warning","No side fits","Widen the display to recover both panels." end
            return "info","Review only","Use the numbered arrow when one panel fits."
        end),
        ux.Actions("One side",function()layout(true)end,"Center",function()layout(false)end),
        ux.Actions("Leave merchant",function()host:Hide()end)})
    form.frame:SetPoint("TOPLEFT",12,-12)
    form.Refresh(272)
    for _,name in ipairs(order) do
        scene[name]=attach(host,name)
        scene.first=scene.first or scene[name]
    end
    return scene
end
ux.Page("Dock",function()
    local d=ux.Dock({"KeepThat","SellThat"})
    ux.dock=d
    return {{heading="Two independent merchant companions"},
        ux.Status(function()return "info","Review","Filter stacks and open details. Back returns to the filter. A closed panel returns on the next visit."end),
        ux.Actions("Open merchant",function()d.open(false)end,"One panel",function()d.open(true)end)},
        function()d.host:Hide()end
end)
