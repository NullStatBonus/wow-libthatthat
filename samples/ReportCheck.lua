-- Same fictional stacks in the standalone, merchant and Auction House examples.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local money=ns.ReportMoney
local stock={
    {"Arcanite Bar",134412,"Rare",20,6500,7462},
    {"Dreamfoil",134087,"Common",8,1230,1725},
    {"Mooncloth",132895,"Rare",3,4391,7860},
    {"Star Ruby",134129,"Uncommon",2,9903,8911},
    {"Mithril Bar",133220,"Common",12,425,580},
    {"Mountain Silversage",134215,"Common",12,221,315},
    {"Enchanted Runecloth",132903,"Uncommon",6,1450,2336},
    {"Azerothian Diamond",134088,"Rare",1,17100,20104},
    {"Thorium Bar",133221,"Common",4,316,316},
    {"Black Lotus",134202,"Rare",1,62318,86792},
    {"Silk Cloth",132905,"Common",20,61,68},
    {"Large Brilliant Shard",132873,"Rare",1,10732,12490},
}
local issues={
    pending={"Checking prices","Finish sample"},disabled={"Price checks are off for this character","Enable in sample"},
    error={"Could not read the inventory","Retry"},stale={"Quote is two hours old","Refresh prices"},
    partial={"Bank counts unknown. Showing carried stacks.","Read sample bank"},
}
local pages={{id="today",title="Today"},{id="sell",title="Sell"},{id="buy",title="Buy to Resell"},{id="finance",title="Finance"}}
local function at(widget,x,y)
    widget.frame:ClearAllPoints()
    widget.frame:SetPoint("TOPLEFT",x,-y)
end
local function control(parent,o)return assert(lib.NewControl(parent,o))end

local function practiceScan(parent)
    local s={n=4,progress=lib.NewProgress(parent)}
    local function command(title,run)
        return control(parent,{kind="button",title=title,run=function()run();s.Draw(s.width,s.y)end})
    end
    s.advance=command("Advance",function()
        if s.paused then s.paused=false else s.n=(s.n+1)%13 end
        if s.n==12 then s.hidden=false end
    end)
    s.unknown=command("Unknown total",function()s.hidden=not s.hidden end)
    s.cancel=command("Cancel",function()s.paused=true end)
    s.fade=command("Hide fill",function()s.clear=not s.clear end)
    function s.Draw(width,top)
        s.width,s.y=width,top
        local state=s.paused and "Cancelled" or s.n==12 and "Complete" or s.hidden and "Total unknown" or "In progress"
        local count=s.hidden and s.n.." checked" or s.n.." / 12"
        at(s.progress,0,top)
        local y=top+s.progress.Render(width,"Prices · "..count.." · "..state,s.n,not s.hidden and 12 or nil,s.clear and 0 or 1)+4
        s.advance.SetText(s.paused and "Resume" or s.n==12 and "Restart" or "Advance")
        s.unknown.SetText(s.hidden and "Show total" or "Unknown total")
        s.fade.SetText(s.clear and "Show fill" or "Hide fill")
        local cell=(width-6)/2
        for index,button in ipairs({s.advance,s.unknown,s.cancel,s.fade}) do
            button.frame:SetShown(index==1 or index==4 or not s.paused and s.n<12)
            at(button,(index-1)%2*(cell+6),y)
            local height=button.Refresh(cell)
            if index%2==0 then y=y+height+4 end
        end
        return y
    end
    return s
end

local function makeRows(v)
    local data,byID={},{}
    local protected=0
    for id=1,v.count do
        if not v.gone[id] then
            local name,icon,tier,n,base,price=unpack(stock[(id-1)%#stock+1])
            local unit=price+(id%4)*v.scans
            local locked=(id-1)%12==0
            if locked then protected=protected+1 end
            local cost,profit=n*base,n*(unit-base)
            local row={id=id,title=name,icon=icon,tier=tier,locked=locked,n=n,unit=unit,cost=cost,profit=profit,
                detail=n.." x  #"..id.."  ·  "..(locked and "Protected" or tier),
                extra="Cost "..money(cost,true),trailing="Profit "..money(profit,true,true)}
            row.tip=name.." · "..row.detail.."\nCost "..money(cost).."\nEstimated profit "..money(profit,false,true)
            row.key=(name.." #"..id):lower()
            data[#data+1],byID[id]=row,row
        end
    end
    v.data,v.byID,v.protected=data,byID,protected
end

local pageSize=20
local function filter(v)
    local rows={}
    local query=v.query:lower():match("^%s*(.-)%s*$")
    v.record=nil
    for _,r in ipairs(v.data) do
        if (v.quality=="all" or v.quality==r.tier or v.quality=="locked" and r.locked)
            and r.key:find(query,1,true) then
            rows[#rows+1]=r
            if v.selected==r.id then v.record=r end
        end
    end
    local key=v.sort
    if key~="bag" then
        table.sort(rows,function(a,b)
            if a[key]==b[key] then return a.id<b.id end
            if key=="profit" then return a[key]>b[key] end
            return a[key]<b[key]
        end)
    end
    v.rows,v.batch=rows,1
    for i,row in ipairs(rows) do
        if row.id==v.selected then v.batch=math.ceil(i/pageSize);break end
    end
end

local function drawDetail(v,parent,w,id)
    local r=v.record
    if not r or r.id~=id then return 0 end
    local d=v.detail
    if not d then
        d={item=lib.NewItemCue(parent,{}),caution=lib.NewStatus(parent),
            values=lib.NewDataTable(parent,{columns={{id="basis",title="Stack"},{id="amount",title="Estimate",numeric=true,weight=1.25}}}),
            refresh=control(parent,{kind="button",title="Refresh estimate",run=function()v.Rescan()end})}
        v.detail=d
    end
    local y=0
    local function add(widget,h)at(widget,0,y);y=y+h+6 end
    add(d.item,d.item.Bind({id=tostring(id),icon=r.icon,title=r.title,badge=r.tier.." · "..r.n.." items · #"..id},w))
    local reason=r.locked and "Protected by KeepThat. Excluded from sale." or r.profit<0 and "Estimated loss. Compare costs." or "Fees may change."
    local issue=issues[v.state]
    reason=reason.." "..(issue and issue[1] or "Quoted 4 min ago.")
    add(d.caution,d.caution.Render(w,(r.locked or issue or r.profit<0) and "warning" or "info","Estimate",reason))
    d.refresh.SetText(issue and issue[2] or "Refresh estimate")
    assert(d.values.Render({{id=1,basis="Stack cost",amount=money(r.cost,true)},
        {id=2,basis="Per item",amount=money(r.unit,true)},
        {id=3,basis="Proceeds",amount=money(r.unit*r.n,true)},
        {id=4,basis="Profit",amount=money(r.profit,true,true)}},w,140))
    add(d.values,140)
    add(d.refresh,d.refresh.Refresh(w))
    return y
end

function ns.ReportCheck(parent,reflow)
    local root=CreateFrame("Frame",nil,parent)
    local v={frame=root,count=24,scans=0,gone={},page="sell",quality="all",sort="bag",
        query="",selected=1,inspect=true,picks=0,state="ready"}
    local stage=CreateFrame("Frame",nil,root)
    local catalog=CreateFrame("Frame",nil,stage)
    catalog:SetPoint("TOPLEFT")
    local today=CreateFrame("Frame",nil,root)
    local w,h,changing
    local function refresh()
        if reflow then reflow() elseif v.window then v.window.Refresh() elseif w then v.Refresh(w,h) end
    end
    local function refilter()
        filter(v)
        v.reveal=true
        refresh()
    end
    function v.Load(n)
        v.count,v.gone,v.scans,v.selected,v.inspect=n,{},0,nil,false
        v.query,v.quality,v.sort,v.state="","all","bag","ready"
        makeRows(v)
        refilter()
    end
    function v.Rescan(remove)
        if remove and v.selected then v.gone[v.selected]=true end
        v.scans=v.scans+1
        v.state="ready"
        makeRows(v)
        refilter()
    end
    function v.State(state)
        v.state=state
        refresh()
    end
    function v.Page(page)
        v.page=page
        refresh()
    end
    local function nav(kind)
        return control(root,{kind=kind,choices=pages,minWidth=118,
            get=function()return v.page end,set=v.Page})
    end
    v.tabs,v.compact=nav("tabs"),nav("dropdown")
    v.card=assert(lib.NewSummaryCard(today,{title="Review inventory",id="sell",icon=134412,select=v.Page}))
    local overview=lib.NewFeaturePage({{id="finance",title="Finance",description="Compare income and expenses",run=function()v.Page("finance")end}})
    local features=CreateFrame("Frame",nil,today)
    v.scan=practiceScan(today)
    local function dropdown(key,choices)
        return control(catalog,{kind="dropdown",choices=choices,emphasis="secondary",align="left",
            get=function()return v[key] end,set=function(value)v[key]=value;refilter()end})
    end
    v.search=control(catalog,{kind="search",title="Find a stack or #ID",
        tip="Find a stack or #ID",get=function()return v.query end,set=function(text)
            if not v.showing and (stage:GetWidth()<699 or stage:GetHeight()<335) then v.inspect=false end
            v.query=text
            refilter()
        end})
    v.filter=dropdown("quality",{{id="all",title="All qualities"},{id="Common",title="Common"},{id="Rare",title="Rare"},
        {id="Uncommon",title="Uncommon"},{id="locked",title="Protected"}})
    v.order=dropdown("sort",{{id="bag",title="Bag order"},{id="profit",title="Highest profit"},
        {id="cost",title="Lowest cost"},{id="title",title="Name A–Z"}})
    v.message=lib.NewStatus(catalog)
    v.list=assert(lib.NewList(catalog,{selected=function()return v.selected end,select=function(id,r)
        if v.byID[id]~=r then return end
        v.selected,v.record,v.inspect,v.picks=id,r,true,v.picks+1
        v.reveal=true
        v.search.Blur()
        refresh()
    end}))
    v.detailFrame=assert(lib.NewDrawer(stage,{back="Back to items",sideWidth=306,minListWidth=385,minHeight=335,
        render=function(body,width,id)return drawDetail(v,body,width,id)end,
        closed=function(id)
            if changing or not root:IsVisible() then return end
            v.inspect=false
            refresh()
            v.list.Reveal(id)
        end}))
    local function close()
        changing=true
        v.detailFrame.Close()
        v.showing=nil
        changing=nil
    end
    local function clear()
        v.query,v.quality="","all"
        refilter()
    end
    v.range=lib.NewProgress(catalog)
    v.rows,v.batch={},1
    v.pager={}
    for i,title in ipairs({"<<","<",">",">>"}) do
        local function target()
            local last=math.ceil(#v.rows/pageSize)
            return ({1,v.batch-1,v.batch+1,last})[i],last
        end
        v.pager[i]=control(catalog,{kind="button",title=title,emphasis="secondary",
            tip=({"First page","Previous page","Next page","Last page"})[i],
            disabled=function()
                local page,last=target()
                if page<1 or page>last or page==v.batch then return "Already at this end" end
            end,
            run=function()
                v.batch=target()
                v.inspect=false
                refresh()
            end})
    end
    local function notice()
        local issue=issues[v.state]
        if issue then return issue[1],issue[2],function()v.State("ready")end end
        if v.selected and not v.byID[v.selected] then
            return "Stack #"..v.selected.." left the inventory. Nothing was substituted.","Dismiss",
                function()v.selected,v.inspect=nil,false;refresh()end
        end
        if #v.data==0 then return "No stacks in this inventory","Load 24 stacks",function()v.Load(24)end end
        if #v.rows==0 then return "No matching stacks","Clear filters",clear end
        if v.inspect and not v.record then return "Selected stack outside this filter","Clear filters",clear end
    end
    local function inventory(width,height)
        stage:SetSize(width,height)
        local msg,caption,run=notice()
        local available=v.state=="ready" or v.state=="stale" or v.state=="partial"
        local id=available and v.inspect and v.record and v.record.id
        if v.showing~=id or not v.detailFrame.frame:IsShown() then
            close()
            if id and stage:IsVisible() then
                assert(v.detailFrame.Open(id,"Stack #"..id))
                v.showing=id
            end
        elseif id then assert(v.detailFrame.Refresh()) end
        local space,beside=v.detailFrame.AvailableWidth()
        if v.showing and not beside then
            v.search.Blur()
            catalog:Hide()
            return height
        end
        catalog:Show()
        catalog:SetSize(space,height)
        local y=0
        v.message.frame:SetShown(msg~=nil)
        if msg then
            at(v.message,0,0)
            y=v.message.Render(space,"warning","Inventory",msg,caption,run)+6
        end
        local show=available and #v.data>0
        for _,c in ipairs({v.search,v.filter,v.order}) do c.frame:SetShown(show) end
        local hasRows=show and #v.rows>0
        v.list.frame:SetShown(hasRows)
        v.range.frame:SetShown(hasRows)
        local paging=#v.rows>pageSize
        for _,btn in ipairs(v.pager) do btn.frame:SetShown(hasRows and paging) end
        if not show then v.search.Blur();return math.max(height,y) end
        local wide=space>=496
        local filterWidth=wide and 152 or (space-6)/2
        at(v.search,0,y)
        local searchHeight=v.search.Refresh(wide and space-316 or space)
        if not wide then y=y+searchHeight+4 end
        at(v.filter,space-filterWidth*2-6,y)
        at(v.order,space-filterWidth,y)
        y=y+math.max(v.filter.Refresh(filterWidth),v.order.Refresh(filterWidth),wide and searchHeight or 0)+6
        if hasRows then
            local first=(v.batch-1)*pageSize+1
            local slice={}
            for i=first,math.min(#v.rows,first+pageSize-1) do slice[#slice+1]=v.rows[i] end
            at(v.range,0,y)
            local line=v.range.Render(paging and space-152 or space,
                first.."–"..(first+#slice-1).." of "..#v.rows,0)
            if paging then
                for index,btn in ipairs(v.pager) do
                    at(btn,space-148+(index-1)*38,y)
                    line=math.max(line,btn.Refresh(34))
                end
            end
            y=y+line+4
            at(v.list,0,y)
            local room=math.max(74,height-y)
            assert(v.list.Render(slice,space,room))
            if v.record and (v.reveal or space~=v.lastWidth) then v.list.Reveal(v.record.id) end
            v.lastWidth=space
            v.reveal=nil
            y=y+room
        end
        return math.max(y,height)
    end
    function v.Refresh(width,height)
        w,h=width,height
        if v.placement and v.placement.token then
            for _,f in ipairs({v.tabs.frame,v.compact.frame,today,stage}) do f:Hide() end
            if v.finance then v.finance.frame:Hide() end
            root:SetSize(width,height)
            return height
        end
        local navControl=w>=500 and v.tabs or v.compact
        v.tabs.frame:SetShown(navControl==v.tabs)
        v.compact.frame:SetShown(navControl==v.compact)
        at(navControl,0,0)
        local y=navControl.Refresh(w)+8
        local show=v.page=="sell" or v.page=="buy"
        if not show then v.search.Blur();v.list.Blur();close() end
        today:SetShown(v.page=="today")
        stage:SetShown(show)
        if v.finance then v.finance.frame:SetShown(v.page=="finance") end
        if show then
            stage:SetPoint("TOPLEFT",0,-y)
            y=y+inventory(w,math.max(136,h-y))
        elseif v.page=="finance" then
            v.finance=v.finance or ns.FinanceCheck(root,refresh)
            at(v.finance,0,y)
            y=y+v.finance.Refresh(w)
        else
            today:SetPoint("TOPLEFT",0,-y)
            at(v.card,0,0)
            local pos=v.card.Render(w,#v.data.." stacks",v.protected.." protected · "..(#v.data-v.protected).." available for review",{})+8
            features:SetPoint("TOPLEFT",0,-pos)
            local fh=overview(features,w,v)
            features:SetSize(w,fh)
            pos=pos+fh
            pos=v.scan.Draw(w,pos)
            today:SetSize(w,pos)
            y=y+pos
        end
        root:SetSize(w,y)
        return y
    end
    function v.Close()
        close()
        v.list.Blur()
        v.search.Blur()
    end
    root:HookScript("OnHide",v.Close)
    makeRows(v)
    filter(v)
    return v
end

local function placement(v)
    local frame=v.window.frame
    local m={saves=0}
    local function position()return lib.CapturePosition(frame,UIParent)end
    local function apply(point)
        local fit=lib.FitPosition(frame,UIParent,point)
        if not fit then return false end
        frame:ClearAllPoints()
        frame:SetPoint(fit.point,UIParent,fit.point,fit.x,fit.y)
    end
    local move=assert(lib.NewMove({
        owner=function()return v end,locked=InCombatLockdown,
        preview=function(token)
            m.token=token
            v.frame:RegisterEvent("PLAYER_REGEN_DISABLED")
            m.saved=position()
            return m.saved~=nil
        end,
        stop=function()frame:StopMovingOrSizing()end,candidate=position,
        commit=function(point)m.saves=m.saves+1;m.saved=point end,
        apply=function()return apply(m.saved)end,
        finish=function()
            v.frame:UnregisterEvent("PLAYER_REGEN_DISABLED")
            m.token=nil
            m.drawer.Close()
            if frame:IsVisible() then v.window.Refresh() end
        end}))
    local function nudge(x,y)
        return function()
            local p=position()
            if p then p.x,p.y=p.x+x,p.y+y;apply(p) end
        end
    end
    function m.Cancel()if m.token then move.Cancel(m.token) end end
    v.frame:SetScript("OnEvent",function(_,event)
        if event=="PLAYER_REGEN_DISABLED" then m.Cancel() end
    end)
    m.drawer=assert(lib.NewDrawer(v.frame,{back="Cancel",closed=m.Cancel,
        render=function(parent,w)
            local y=0
            local function add(key,title,run)
                local b=m[key] or control(parent,{kind="button",title=title,run=run})
                m[key]=b
                at(b,0,y)
                y=y+b.Refresh(w)+4
            end
            add("left","Left",nudge(-8,0))
            add("right","Right",nudge(8,0))
            add("up","Up",nudge(0,8))
            add("down","Down",nudge(0,-8))
            add("reset","Reset position",function()apply({point="CENTER",x=0,y=0})end)
            add("done","Done",function()move.Done(m.token)end)
            return y
        end}))
    function m.Begin()
        if not m.token and move.Begin() then
            v.Close()
            v.window.Refresh()
            if not m.drawer.Open("move","Move by 8") then m.Cancel() end
        end
    end
    return m
end

local function open()
    local window=assert(lib.NewWindow({title="Inventory · Practice",width=940,height=560,
        actions={{title="Move",run=function()
            local v=ns.report
            v.placement=v.placement or placement(v)
            v.placement.Begin()
        end,disabled=function()if InCombatLockdown() then return "Unavailable in combat" end end}},
        render=function(body,w,owner,h)
            local v=ns.report
            if not v then
                v=ns.ReportCheck(body)
                ns.report=v
                v.window=owner
                at(v,0,0)
            end
            return v.Refresh(w,h)
        end,closed=function()
            ns.report.Close()
            if ns.report.placement then ns.report.placement.Cancel() end
        end}))
    window.frame:SetResizeBounds(340,270,math.max(340,UIParent:GetWidth()-32),math.max(270,UIParent:GetHeight()-32))
    window.Open()
end

-- A practice merchant can be moved to either edge without touching MerchantFrame.
local function merchant()
    local m={frame=lib.NewPanel(UIParent)}
    local host=m.frame
    host:SetFrameStrata("DIALOG")
    host:SetSize(300,510)
    local function position()
        host:ClearAllPoints()
        if m.right then host:SetPoint("RIGHT",UIParent,"RIGHT",-20,0)
        else host:SetPoint("LEFT",UIParent,"LEFT",20,0) end
    end
    position()
    local p=assert(lib.NewCompanionWindow(host,{title="Inventory · Practice",width=420,height=510,
        scroll=true,headerHeight=100,onClose=function()m.report.Close()end}))
    m.panel=p
    m.scan=practiceScan(p.header)
    m.scan.Draw(p.header:GetWidth(),0)
    local function refresh()
        p.Refresh()
        if not p.frame:IsVisible() then m.report.Close();return end
        p.SetContentHeight(m.report.Refresh(p.content:GetWidth(),p.scroll:GetHeight()))
    end
    m.report=ns.ReportCheck(p.content,refresh)
    at(m.report,0,0)
    function m.Open()
        host:Show()
        p.Open()
        refresh()
    end
    local note=lib.NewStatus(host)
    at(note,12,32)
    local y=note.Render(276,"info","Merchant · Practice","Offers and sales are disabled.")+46
    local function command(title,run)
        local b=control(host,{kind="button",title=title,run=run})
        at(b,12,y)
        y=y+b.Refresh(276)+8
        return b
    end
    m.side=command("Swap side",function()m.right=not m.right;position();refresh()end)
    m.short=command("Shorter merchant",function()
        m.small=not m.small
        host:SetHeight(m.small and 350 or 510)
        m.short.SetText(m.small and "Taller merchant" or "Shorter merchant")
        refresh()
    end)
    m.resume=command("Reopen companion",m.Open)
    m.close=lib.NewCloseButton(host,{onClose=function()m.report.Close();host:Hide()end})
    return m
end

SLASH_LTTREPORT1="/lttreport"
SlashCmdList.LTTREPORT=function(arg)
    if arg=="merchant" then
        if ns.report then ns.report.window.Close() end
        ns.reportMerchant=ns.reportMerchant or merchant()
        return ns.reportMerchant.Open()
    end
    if ns.reportMerchant then
        ns.reportMerchant.report.Close()
        ns.reportMerchant.frame:Hide()
    end
    if not ns.report then open() else ns.report.window.Open() end
    local v=ns.report
    if arg=="0" or arg=="1" or arg=="1000" then v.Load(tonumber(arg))
    elseif issues[arg] then v.State(arg)
    elseif arg=="remove" then v.Rescan(true)
    elseif arg=="finance" or arg=="today" then v.Page(arg)
    else v.window.Refresh() end
end
