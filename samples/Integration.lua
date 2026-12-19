-- Load after the generated Versions.lua. The host owns parent frames, strings
-- and data access. Reuse the returned controls through profile changes.
local _, ns = ...
local stub = _G.LibStub
if type(stub) ~= "table" or type(stub.GetLibrary) ~= "function" then return end
local lib, minor = stub:GetLibrary("LibThatThat-1.0", true)
if type(minor) ~= "number" or minor < 3 or not lib or not lib.NewSettings then return end

function ns.presentation(settings, anchor, width, host)
    local pages = assert(lib.NewSettings(settings, width, {
        {id="alerts", title=host.alerts, scope=host.scope},
        {id="about", title=host.about, scope=host.version},
    }))
    local choices = assert(lib.NewChoices(pages.content.alerts, pages.width,
        host.options, host.read, host.choose))
    local stack = assert(lib.NewToastStack(anchor, 280, 4))
    local about = assert(lib.NewAbout(pages.content.about, pages.width,
        ns.LibThatThatPins, host.labels))
    pages.content.about:SetScript("OnShow", about.Refresh)
    pages.content.alerts:SetScript("OnShow", choices.Refresh)
    return pages, choices, stack, about
end

function ns.versionReport()
    return lib.VersionReport(ns.LibThatThatPins)
end

-- Call once when MerchantFrame exists. The addon supplies its own render
-- function, including a fresh page count and status on each tab change.
function ns.merchant(merchantFrame, settings, render)
    if not lib.NewCompanionWindow then return end
    local panel, tour
    local function draw(page)
        render(panel, panel.tab, page)
    end
    panel = assert(lib.NewCompanionWindow(merchantFrame, {
        title="Merchant review", width=460, height=400, background=.94,
        settings={title="Settings", run=settings},
        tabs={{id="review", title="Review"}, {id="keep", title="Marked to keep"}},
        onTab=function() draw(1) end, onPage=draw,
        scroll=true, scrollStep=32, detailHeight=72, status=true,
        actions={
            {id="refresh", title="Recheck", run=function() draw(panel.page) end},
            {id="guide", title="Walkthrough", run=function() tour.Start() end},
        },
    }))
    tour = assert(lib.NewTutorial(panel.frame, 310, {
        {id="keep", target=panel.tabs.keep, title="Marked to keep",
            text="This tab lists protected stacks.", side="BOTTOM"},
        {id="refresh", target=panel.actions.refresh, title="Recheck",
            text="Refresh this list after your bags change.", side="TOP"},
    }, {skip="Skip", back="Back", next="Next", finish="Finish"}, function(id)
        local target = id=="keep" and panel.tabs.keep or panel.actions.refresh
        if not target:IsVisible() then tour.Skip() end
    end))
    panel.tabs.keep:HookScript("OnHide", tour.Skip)
    panel.actions.refresh:HookScript("OnHide", tour.Skip)
    panel.frame:SetScript("OnHide", tour.Skip)
    panel.frame:SetScript("OnShow", function() draw(1) end)
    if panel.frame:IsVisible() then draw(1) end
    return panel, tour
end

-- Interactive gallery fixture. Mount once on a plain frame with at least 320 x 360
-- available. No part of the sample layout is required by the widget API.
function ns.financeExample(parent)
    local active,revision=stub:GetLibrary("LibThatThat-1.0",true)
    if not active or revision<7 then return nil,"use local controls" end
    for _,method in ipairs({"NewControl","NewChart","NewDrawer","NewDataTable","NewSummaryCard"}) do
        if type(active[method])~="function" then return nil,"use local controls" end
    end
    local source,period,mode="both","7","bars"
    local series={{id="v",title="Vendors"},{id="a",title="Auction House"}}
    local sample={cards={},charts={}}
    local rows,byID,width
    local function visible(id) return source=="both" or source==id end
    local function net(r)
        if not r.values.v then return nil end
        if source=="both" then return r.values.v+r.values.a end
        return r.values[source]
    end
    local function cash(n) return n and tostring(n).."g" or "—" end
    local function day(id) return "Day "..id end
    local function tip(id,r)
        return day(id).."\n"..cash(r.values.v).." / "..cash(r.values.a).."\nNet "..cash(net(r))
    end
    local function choose(id) source=id or "both"; sample.Refresh(width) end
    sample.source=active.NewControl(parent,{kind="segments",choices={{id="both",title="Both"},series[1],series[2]},
        get=function() return source end,set=choose})
    sample.period=active.NewControl(parent,{kind="dropdown",choices={{id="7",title="7 days"},
        {id="30",title="30 days"},{id="90",title="90 days"}},get=function() return period end,
        set=function(id) period=id; sample.Refresh(width) end})
    sample.mode=active.NewControl(parent,{kind="tabs",choices={{id="bars",title="Bars"},
        {id="line",title="Lines"},{id="daily",title="Daily"}},
        get=function() return mode end,set=function(id) mode=id; sample.Refresh(width) end})
    for i,s in ipairs(series) do
        s.color=i==1 and {.42,.86,.75} or {.74,.67,1}
        sample.cards[i]=active.NewSummaryCard(parent,{id=s.id,title=s.title,color=s.color,
            selected=function() return source end,select=choose})
    end
    sample.drawer=active.NewDrawer(parent,{back="Back",render=function(body,w,id)
        local text=body.detail or body:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        body.detail=text
        text:SetPoint("TOPLEFT")
        text:SetWidth(w)
        text:SetText(tip(id,byID[id]))
        return text:GetStringHeight()+12
    end})
    local function inspect(id)
        if byID[id] and net(byID[id]) then sample.drawer.Open(id,day(id)) end
    end
    for _,kind in ipairs({"bars","line"}) do
        sample.charts[kind]=active.NewChart(parent,{kind=kind,series=series,visible=visible,
            tick=day,amount=cash,tip=tip,zero=true,select=inspect,gapTip=function() return "No observation" end})
    end
    sample.daily=active.NewDataTable(parent,{columns={{id="day",title="Day"},{id="history",title="To date"},
        {id="net",title="Net",numeric=true}},select=inspect,bind=function(button,row,w)
        button.spark=button.spark or active.NewChart(button,{kind="spark",series={{id="net",title="Net"}}})
        button.spark.frame:SetPoint("LEFT",button,"LEFT",w/3+4,0)
        button.spark.Render(row.historyRows,64,18)
    end})
    local function anchor(view,x,y)
        view.frame:ClearAllPoints()
        view.frame:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
    end
    function sample.Refresh(w)
        width=w
        local narrow=w<422
        anchor(sample.source,0,0)
        local y=sample.source.Refresh(narrow and w or w-120)+4
        anchor(sample.period,narrow and 0 or w-112,narrow and y or 0)
        local ph=sample.period.Refresh(112)+4
        y=narrow and y+ph or math.max(y,ph)
        rows,byID={},{}
        local totals={v=0,a=0}
        local daily,history,total={},{},0
        for i=1,tonumber(period) do
            local values={}
            if i%11~=4 then
                values.v=i%5==0 and 0 or i*17%41-12
                values.a=i%5==0 and 0 or i*29%67-22
                for k,n in pairs(values) do totals[k]=totals[k]+n end
            end
            local r={id=i,values=values}
            rows[i],byID[i]=r,r
            local n=net(r)
            total=total+(n or 0)
            history[#history+1]={id=i,values={net=n}}
            if #history>14 then table.remove(history,1) end
            daily[i]={id=i,day=day(i),net=cash(n),historyRows={unpack(history)},disabledReason=not n and "Missing" or nil}
        end
        local cw,ch=(w-8)/2,0
        for i,card in ipairs(sample.cards) do
            anchor(card,(i-1)*(cw+8),y)
            ch=math.max(ch,card.Render(cw,cash(totals[series[i].id]),"Net",rows))
        end
        y=y+ch+8
        anchor(sample.mode,0,y)
        y=y+sample.mode.Refresh(w)+8
        for kind,chart in pairs(sample.charts) do
            chart.frame:SetShown(mode==kind)
            if mode==kind then anchor(chart,0,y); chart.Render(rows,w,150) end
        end
        sample.daily.frame:SetShown(mode=="daily")
        if mode=="daily" then
            anchor(sample.daily,0,y)
            sample.daily.Render(daily,w,150,{day="Total",net=cash(total)})
        end
        return y+150
    end
    return sample
end
