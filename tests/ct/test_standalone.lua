local ct=...
local function fixture()
    local p=CreateFrame("Frame",nil,UIParent)
    p:SetSize(340,210)
    p:SetPoint("CENTER")
    return LibStub("LibThatThat-1.0"),p
end

ct.test("independent toolbar, menu clamping, refresh, disabled and changed choices",function(ctx)
    local lib,p=fixture()
    local choices={{id="both",title="Both"},{id="v",title="Vendors"},{id="a",title="Auction House"}}
    local value,calls,locked="both",0,false
    local o={choices=choices,get=function() return value end,set=function(n) calls=calls+1;value=n end,
        disabled=function() return locked and "Unavailable" end}
    for _,kind in ipairs({"radio","tabs","segments","dropdown"}) do
        o.kind=kind
        value="both"
        local v=assert(lib.NewControl(p,o))
        v.Refresh(300)
        ctx.eq(calls,0)
        if v.menu then
            v.buttons[1]:Click()
            ctx.eq(v.menu.frame:IsShown(),true)
            v.menu.buttons[2]:Click()
        elseif kind=="tabs" then
            assert(v.Focus())
            local key=v.frame:GetScript("OnKeyDown")
            key(v.frame,"RIGHT")
            key(v.frame,"ENTER")
        else v.buttons[2]:Click() end
        ctx.eq(value,"v")
        ctx.eq(calls,1)
        locked=true
        v.Refresh(105)
        v.buttons[1]:Click()
        ctx.eq(calls,1)
        locked,calls=false,0
        v.Clear()
    end
    local menu=lib.NewActionMenu(p)
    for i=4,80 do choices[i]={id="k"..i,title=string.rep("Long name ",4)} end
    menu.Open(p,choices,o.set)
    ctx.ok(menu.frame:GetHeight()<=370)
    local key=menu.frame:GetScript("OnKeyDown")
    key(menu.frame,"UP")
    ctx.ok(menu.scroll:GetVerticalScroll()>0)
    key(menu.frame,"ESCAPE")
    ctx.eq(calls,0)
    local flags={}
    local multi=lib.NewControl(p,{kind="multi",choices=choices,get=function(k) return flags[k] end,
        set=function(k,b) flags[k]=b;calls=calls+1 end})
    local choice=lib.NewFieldRow(p,{kind="choice",title="Source",choices=choices,get=o.get,set=o.set})
    for _,control in ipairs({choice,multi}) do
        local trigger=control.control or control.buttons[1]
        trigger:Click()
        ctx.eq(control.menu.frame:IsShown(),true)
        trigger:Click()
        ctx.eq(control.menu.frame:IsShown(),false)
        ctx.eq(calls,0)
    end
    multi.buttons[1]:Click()
    multi.menu.buttons[2]:Click()
    ctx.eq(flags.v,true)
    ctx.eq(calls,1)
    p:Hide()
end)

ct.test("input primitives commit once and update silently",function(ctx)
    local lib,p=fixture()
    local value,calls=2,0
    local function control(kind)
        return assert(lib.NewControl(p,{kind=kind,title="Field",get=function() return value end,
            set=function(n) value=n;calls=calls+1 end,min=0,max=100000,run=function() calls=calls+1 end,
            icon=1234,pick=function(_,accept) accept({1,0,0}) end}))
    end
    local step=control("stepper")
    step.plus:Click()
    ctx.eq(value,3)
    step.minus:Click()
    ctx.eq(value,2)
    local money=control("money")
    value=12345
    money.Refresh(220)
    ctx.eq(money.inputs.gold:GetText(),"1")
    local box=money.inputs.silver
    box:SetText("5")
    box:GetScript("OnTextChanged")(box,true)
    money.Commit()
    ctx.eq(value,10545)
    ctx.eq(calls,3)
    value=""
    local search=control("search")
    box=search.inputs.value
    box:SetText("ore")
    box:GetScript("OnTextChanged")(box,true)
    ctx.eq(value,"ore")
    search.plus:Click()
    ctx.eq(value,"")
    value=20
    control("range").Refresh(140)
    control("number").Refresh(140)
    ctx.eq(calls,5)
    value=false
    control("check").control:Click()
    ctx.eq(value,true)
    value={0,0,0}
    control("color").control:Click()
    ctx.eq(value[1],1)
    value=false
    for _,kind in ipairs({"button","icon","row","toggle","disclosure"}) do
        local n=calls
        control(kind).buttons[1]:Click()
        ctx.eq(calls,n+1)
    end
    p:Hide()
end)

local channels={{id="v",title="Vendors"},{id="a",title="Auction House"}}
local rows={{id="zero",values={v=0,a=0}},{id="gap",values={}},{id="day",values={v=21,a=-7}},
    {id="next",values={v=-5,a=5}}}
ct.test("charts reuse resources, keep zero day hits and clear gaps, disabled and hidden marks",function(ctx)
    local lib,p=fixture()
    local calls,last,one,locked=0,nil,false,false
    local function pick(id) last=id; calls=calls+1 end
    for _,kind in ipairs({"bars","line","spark"}) do
        local v=lib.NewChart(p,{kind=kind,series=channels,legend=true,zero=true,select=pick,
            tick=tostring,gapTip=function() return "Missing" end,disabled=function() return locked end,
            visible=function(k) return k=="v" or not one end})
        ctx.ok(v.Render(rows,340,120))
        local first=v.marks[1]
        v.Render(rows,340,120)
        ctx.eq(v.marks[1],first)
        if kind=="spark" then ctx.eq(#v.hits,0)
        else
            v.hits[1]:Click()
            ctx.eq(last,"zero")
            v.hits[2]:Click()
            ctx.eq(calls,1)
            v.hits[3]:Click()
            ctx.eq(last,"day")
            calls=0
        end
        one=true
        v.Render({rows[3]},64,18)
        if v.hits[2] then ctx.eq(v.hits[2]:IsShown(),false) end
        locked=true
        v.Render(rows,64,18)
        for _,b in ipairs(v.hits) do ctx.eq(b:IsShown(),false) end
        one,locked=false,false
        v.Render(rows,60,22,0)
        for _,pool in ipairs({v.marks,v.lines,v.labels,v.hits}) do
            for _,r in ipairs(pool) do ctx.eq(r:IsShown(),false) end
        end
        v.Render({},60,22)
        ctx.eq(calls,0)
    end
    local card=lib.NewSummaryCard(p,{id="v",title="Vendors",select=pick,selected=function() return last end})
    card.Render(160,"1g","Net",rows)
    card.frame:Click()
    ctx.eq(last,"v")
    card.frame:Click()
    ctx.eq(last,nil)
    p:Hide()
end)

ct.test("scrolling table reuses rows, detail restores focus and preserves host position",function(ctx)
    local lib,p=fixture()
    local selected,closed,focus=nil,0,0
    local t=lib.NewDataTable(p,{columns={{id="date",title="Day"},{id="net",title="Net",numeric=true}},
        select=function(id) selected=id end})
    local data={}
    for i=1,300 do data[i]={id=i,date="Day "..i,net="10g"} end
    assert(t.Render(data,340,180,{date="Total",net="3000g"},56))
    ctx.ok(#t.buttons<10)
    t.buttons[1]:Click()
    ctx.eq(selected,3)
    local d=lib.NewDrawer(p,{back="Back",render=function(_,_,id) ctx.eq(id,3);return 900 end,
        closed=function() closed=closed+1 end})
    assert(d.Open(selected,"Details",function() focus=focus+1 end))
    d.frame:GetScript("OnKeyDown")(d.frame,"ESCAPE")
    ctx.eq(closed,1)
    ctx.eq(focus,1)
    ctx.eq(t.scroll:GetVerticalScroll(),56)
    t.Render({},180,120)
    ctx.eq(t.buttons[1]:IsShown(),false)
    ctx.eq(t.scroll:GetVerticalScroll(),0)
    local a=lib.NewScrollArea(p)
    a.Refresh(240,100,500,450)
    ctx.eq(a.frame:GetVerticalScroll(),400)
    local s=lib.NewScrollbar(p,{get=function() return 200 end,set=function() error("write") end})
    s.Refresh(100,500)
    s.Refresh(100,10)
    p:Hide()
end)

ct.test("gallery composes on a plain host and switches modes at three widths",function(ctx)
    local _,p=fixture()
    local demo=assert(ctx.ns.financeExample(p))
    for i,w in ipairs({340,580,940}) do
        p:SetSize(w,450)
        ctx.ok(demo.Refresh(w)<=450)
        demo.period.buttons[1]:Click()
        demo.period.menu.buttons[i]:Click()
        demo.cards[1].frame:Click()
        demo.mode.buttons[2]:Click()
        demo.charts.line.hits[1]:Click()
        ctx.eq(demo.drawer.frame:IsShown(),true)
        demo.drawer.back:Click()
        demo.mode.buttons[3]:Click()
        local row=demo.daily.buttons[1]
        ctx.eq(#row.spark.hits,0)
        row:Click()
        ctx.eq(demo.drawer.frame:IsShown(),true)
        demo.drawer.back:Click()
        demo.mode.buttons[1]:Click()
    end
    p:Hide()
end)

ct.test("chart guides, hidden series, gaps and programmatic value changes",function(ctx)
    local lib,p=fixture()
    local show=true
    local chart=lib.NewChart(p,{kind="line",series=channels,amount=tostring,
        visible=function() return show end})
    assert(chart.Render(rows,240,90,1,{zone=1,reference=14}))
    ctx.ok(chart.labels[1]:IsShown())
    show=false
    assert(chart.Render(rows,240,90))
    for _,t in ipairs(chart.marks) do ctx.eq(t:IsShown(),false) end
    local n=2
    local slider=lib.NewControl(p,{kind="range",min=0,max=10,get=function() return n end,
        set=function() error("programmatic setter") end})
    n=8
    slider.Refresh(220)
    ctx.eq(slider.slider:GetValue(),8)
    p:Hide()
end)

ct.test("nested sale rows hand wheel to window only at scroll limits",function(ctx)
    local lib,p=fixture()
    local outer=lib.NewScrollArea(p)
    outer.frame:SetPoint("TOPLEFT") -- a scroll frame without a place has no range
    outer.Refresh(340,180,800,100)
    local t=lib.NewDataTable(outer.body,{columns={{id="sale",title="Sale"}}})
    t.frame:SetPoint("TOPLEFT")
    local rows={}
    for i=1,30 do rows[i]={id=i,sale="Sale "..i} end
    local function wheel(delta,inner,parent)
        t.scroll:GetScript("OnMouseWheel")(t.scroll,delta)
        ctx.eq(t.scroll:GetVerticalScroll(),inner)
        ctx.eq(outer.frame:GetVerticalScroll(),parent)
    end
    t.Render({rows[1],rows[2],rows[3]},300,168,{sale="Total"})
    ctx.advance(.05)
    wheel(-1,0,132)
    wheel(1,0,100)
    t.Render(rows,300,168,{sale="Total"})
    wheel(1,0,68)
    wheel(-1,32,68)
    t.Render(rows,300,168,{sale="Total"},728)
    wheel(-1,728,100)
    wheel(1,696,100)
    local drawer=lib.NewDrawer(outer.body,{back="Back",render=function()return 20 end})
    assert(drawer.Open(1,"Sale details"))
    drawer.scroll:GetScript("OnMouseWheel")(drawer.scroll,-1)
    ctx.eq(outer.frame:GetVerticalScroll(),100)
    drawer.Close()
    p:Hide()
end)
