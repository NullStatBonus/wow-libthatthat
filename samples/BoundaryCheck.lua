-- All three exercises are session-only. No live auction, settings or checklist calls.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local function at(f,x,y)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT",x,-y)
end
local function button(parent,title,run,secondary)
    return assert(lib.NewControl(parent,{kind="button",title=title,run=run,
        emphasis=secondary and "secondary" or nil}))
end
local function row(control,w,x,y)
    at(control.frame,x,y)
    return y+control.Refresh(w)+6
end

local function checklist(parent,refresh)
    local p=lib.NewPanel(parent)
    local c={frame=p,step=7,rows={},progress=lib.NewProgress(p),message=lib.NewStatus(p)}
    local names={"Inventory","Vendor prices","Pickup warnings"}
    local kinds={"Pass","Review","Skipped","Pending"}
    local results={1,1,2,3}
    local captions,choices={},{}
    for i,name in ipairs(names) do
        local entries={}
        for j,title in ipairs(kinds) do entries[j]={id=title,title=title} end
        choices[i]=entries
        captions[i]=lib.NewProgress(p)
        c.rows[i]=assert(lib.NewControl(p,{kind="segments",choices=entries,minWidth=100,
            get=function()return c.group==i and c.selected end,
            set=function(id)c.group,c.selected=i,id; refresh()end}))
    end
    c.advance=button(p,"Advance",function()
        if c.paused then c.paused=false
        else c.step=(c.step+1)%13 end
        if c.step==12 then c.hiddenTotal=false end
        c.selected=nil
        refresh()
    end)
    c.unknown=button(p,"Unknown total",function()c.hiddenTotal=not c.hiddenTotal;refresh()end,true)
    c.cancel=button(p,"Cancel",function()c.paused=true;refresh()end,true)
    c.transparent=button(p,"Hide fill",function()c.clear=not c.clear;refresh()end,true)
    function c.render(width)
        local w=width-16
        local count=c.hiddenTotal and (c.step.." checked") or (c.step.." / 12")
        local state=c.paused and "Cancelled" or c.hiddenTotal and "Total unknown"
            or c.step==12 and "Complete" or "In progress"
        local total=not c.hiddenTotal and 12 or nil
        local y=8
        at(c.progress.frame,8,y)
        y=y+c.progress.Render(w,state.." · "..count,c.step,total,c.clear and 0 or 1)+8
        c.advance.SetText(c.paused and "Resume" or c.step==12 and "Restart" or "Advance")
        c.unknown.SetText(c.hiddenTotal and "Show total" or "Unknown total")
        c.transparent.SetText(c.clear and "Show fill" or "Hide fill")
        local active=not c.paused and c.step~=12
        c.unknown.frame:SetShown(active)
        c.cancel.frame:SetShown(active)
        local half=(w-6)/2
        local nextY=row(c.advance,half,8,y)
        y=math.max(nextY,row(c.transparent,half,14+half,y))
        if active then
            nextY=row(c.unknown,half,8,y)
            y=math.max(nextY,row(c.cancel,half,14+half,y))
        end
        local message="Choose a count to inspect an outcome."
        for i,name in ipairs(names) do
            local counts={0,0,0,0}
            for j=1,4 do
                local k=(i-1)*4+j<=c.step and results[(i+j-2)%4+1] or 4
                counts[k]=counts[k]+1
            end
            for j,item in ipairs(choices[i]) do
                item.title=kinds[j].." "..counts[j]
                item.tip=name.." · "..item.title
                if c.group==i and c.selected==item.id then message=item.tip end
            end
            local bar=captions[i]
            local n=4-counts[4]
            at(bar.frame,8,y+6)
            y=y+bar.Render(w,name.." · "..n.." of 4 checked",n,4,c.clear and 0 or 1)+10
            y=row(c.rows[i],w,8,y)
        end
        at(c.message.frame,8,y)
        return y+c.message.Render(w,"info","Practice",message)+8
    end
    function c.leave()for _,r in ipairs(c.rows) do r.Blur() end end
    return c
end

-- The button represents an addon attachment to a game-owned minimap.
-- Use a mock parent so the exercise cannot affect the player's real map.
local function launcher(parent,open)
    local map=lib.NewPanel(parent)
    map:SetSize(58,58)
    local b=CreateFrame("Button",nil,map)
    b:SetSize(26,26)
    b:SetNormalFontObject(GameFontNormalLarge)
    b:SetText("S")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    b:RegisterForDrag("LeftButton")
    b:SetMovable(true)
    local x,y,moving=14,0
    local function place()
        b:ClearAllPoints()
        b:SetPoint("CENTER",map,"CENTER",x,y)
    end
    local function stop()
        if moving then b:StopMovingOrSizing();moving=false;place() end
        if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
    end
    b:SetScript("OnEnter",function()
        GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
        GameTooltip:SetText("Open sample report or drag to move")
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",function()if GameTooltip:IsOwned(b) then GameTooltip:Hide() end end)
    b:SetScript("OnClick",function()if b:IsVisible() and not moving then open() end end)
    b:SetScript("OnDragStart",function()
        if b:IsVisible() then moving=true;b:StartMoving() end
    end)
    b:SetScript("OnDragStop",function()
        if not moving then return end
        local pos=lib.CapturePosition(b,map)
        if pos then
            local radius=math.sqrt(pos.x^2+pos.y^2)
            if radius>0 then x,y=14*pos.x/radius,14*pos.y/radius end
        end
        stop()
    end)
    b:SetScript("OnHide",stop)
    place()
    return map,b,stop
end

local function auction(parent,refresh)
    local p=lib.NewPanel(parent)
    local a={frame=p,visit=0,scans=0,side=1,hosts={lib.NewPanel(p),lib.NewPanel(p)}}
    local header,browse=lib.NewStatus(p),lib.NewStatus(p)
    local function showReport()a.tab="report";refresh()end
    local map,launch,stop=launcher(p,showReport)
    a.launcher=launch
    a.mount=lib.NewPanel(p)
    a.strip=lib.NewPanel(a.mount)
    local reminder=lib.NewStatus(a.strip)
    local function detach()
        if a.report then a.report.Close() end
        a.mount:Hide()
        a.mount:ClearAllPoints()
        a.mount:SetParent(p)
        a.hosts[1]:Hide()
        a.hosts[2]:Hide()
    end
    function a.leave()
        stop()
        detach()
        a.live=nil
    end
    local function visit()
        a.visit=a.visit+1
        a.live,a.tab,a.dismissed=true,"report",false
    end
    a.close=lib.NewCloseButton(p,{onClose=function()a.leave();a.live=false;refresh()end})
    a.reopen=button(p,"Reopen Auction House",function()visit();refresh()end)
    a.change=button(p,"Change host",function()detach();a.side=3-a.side;refresh()end,true)
    a.tabs=assert(lib.NewControl(p,{kind="tabs",minWidth=76,
        choices={{id="browse",title="Browse"},{id="report",title="SellThat"}},
        get=function()return a.tab end,set=function(id)a.tab=id;refresh()end}))
    a.dismiss=lib.NewCloseButton(a.strip,{onClose=function()a.dismissed=true;refresh()end})
    a.sample=button(a.strip,"Refresh sample",function()a.scans=a.scans+1;refresh()end,true)
    function a.render(width)
        if a.live==nil then visit() end
        for _,f in ipairs({header.frame,map,a.close,a.change.frame,a.tabs.frame}) do f:SetShown(a.live) end
        a.reopen.frame:SetShown(not a.live)
        browse.frame:SetShown(a.live and a.tab=="browse")
        local w=width-16
        if not a.live then return row(a.reopen,w,8,8)+2 end
        at(map,8,8)
        at(header.frame,72,8)
        local h=header.Render(w-98,"info","Visit "..a.visit,(a.side==1 and "Main" or "Alternate").." sample host")
        local y=math.max(h,58)+14
        y=math.max(row(a.tabs,w-114,8,y),row(a.change,108,w-100,y))
        if a.tab=="browse" then
            detach()
            at(browse.frame,8,y)
            return y+browse.Render(w,"info","Browse","Native auction controls stay inert.")+8
        end
        local host=a.hosts[a.side]
        at(host,8,y)
        host:Show()
        if a.mount:GetParent()~=host then a.mount:SetParent(host) end
        at(a.mount,0,0)
        a.mount:Show()
        a.report=a.report or ns.ReportCheck(a.mount,refresh)
        local top=0
        a.strip:SetShown(not a.dismissed)
        if not a.dismissed then
            at(a.strip,0,0)
            at(reminder.frame,0,2)
            local status=a.scans==0 and "4 min ago" or "Sample refresh "..a.scans
            top=reminder.Render(w-34,"info","Last check",status)+4
            top=row(a.sample,w-16,8,top)
            a.strip:SetSize(w,top)
        end
        at(a.report.frame,0,top)
        local height=top+a.report.Refresh(w,300)
        a.mount:SetSize(w,height)
        host:SetSize(w,height)
        return y+height+8
    end
    return a
end

local function recovery(parent,refresh)
    local p=lib.NewPanel(parent)
    local r={frame=p,draft="",status=lib.NewStatus(p)}
    r.note=assert(lib.NewFieldRow(p,{kind="text",title="Local draft",
        get=function()return r.draft end,set=function(text)r.draft=text end}))
    r.history=assert(lib.NewMultiline(p,{mode="history",height=110,get=function()
        return "[09:40:07] [SellThat] Opened report\n[09:40:12] [SellThat] Character [hidden]\n[09:40:15] [SellThat] Refresh requested"
    end}))
    function r.leave()
        r.note.Commit()
        r.note.Blur()
        r.history.frame:Hide()
        r.reading=false
    end
    local function probe(minor,helper)
        if minor<17 then r.failure="older"
        elseif not pcall(helper) then r.failure="missing"
        else r.failure=nil end
        refresh()
    end
    local function retry()probe(17,function()return true end)end
    r.missing=button(p,"Remove helper",function()probe(17,function()error("Unavailable")end)end,true)
    r.older=button(p,"Older provider",function()probe(16)end,true)
    r.log=button(p,"Read redacted history",function()
        if not r.reading then r.note.Commit();r.note.Blur() end
        r.reading=not r.reading
        refresh()
    end)
    function r.render(width)
        local w=width-16
        local y=8
        for _,f in ipairs({r.status.frame,r.note.frame,r.missing.frame,r.older.frame}) do f:SetShown(not r.reading) end
        r.history.frame:SetShown(r.reading)
        if r.reading then
            y=row(r.history,w,8,y)
        else
            at(r.note.frame,8,y)
            y=y+r.note.Layout(w)+8
            local half=(w-6)/2
            y=math.max(row(r.missing,half,8,y),row(r.older,half,14+half,y))
            at(r.status.frame,8,y)
            local message=r.failure=="missing" and "Helper unavailable. Draft kept."
                or r.failure=="older" and "Older provider. Draft kept." or "Draft kept for this session."
            y=y+r.status.Render(w,r.failure and "error" or "success","Report",message,
                r.failure and "Retry",retry)+8
        end
        r.log.SetText(r.reading and "Return to draft" or "Read redacted history")
        return row(r.log,w,8,y)+2
    end
    return r
end

local function practice()
    local v={page="check"}
    local function refresh() v.window.Refresh() end
    local function leave()v[v.page].leave()end
    local function render(body,w)
        if not v.nav then
            v.check=checklist(body,refresh)
            v.auction=auction(body,refresh)
            v.recovery=recovery(body,refresh)
            v.nav=assert(lib.NewControl(body,{kind="tabs",minWidth=92,
                choices={{id="check",title="Checklist"},{id="auction",title="Auctions"},{id="recovery",title="Recovery"}},
                get=function()return v.page end,set=function(id)leave();v.page=id;refresh()end}))
        end
        local y=row(v.nav,w,0,0)
        local page=v[v.page]
        for _,p in ipairs({v.check,v.auction,v.recovery}) do p.frame:SetShown(p==page) end
        at(page.frame,0,y)
        local h=page.render(w)
        page.frame:SetSize(w,h)
        return y+h
    end
    v.window=assert(lib.NewWindow({title="Practice · outcomes and attachments",width=530,height=580,
        render=render,closed=leave,status=function()return "Sample only · no posting or saved results"end}))
    return v
end

SLASH_LTTBOUNDARY1="/lttboundary"
SlashCmdList.LTTBOUNDARY=function(msg)
    ns.boundary=ns.boundary or practice()
    local v=ns.boundary
    v.window.Open()
    local index=tonumber(msg)
    if v.page=="check" and v.check.rows[index] then v.check.rows[index].Focus() end
end
