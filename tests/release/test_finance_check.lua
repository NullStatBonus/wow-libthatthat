local ct=...
local function selection(chart)
    for _,mark in ipairs(chart.marks) do
        local _,_,_,x,y=mark:GetPoint()
        local top=chart.frame:GetHeight()-y
        if mark:IsShown() and (top==2 or top==18) and mark:GetHeight()==2 then return x end
    end
end

ct.test("Chart distinguishes inspection of a gap from selecting recorded zero and keeps legacy gaps inert",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local days={{id=16,values={}},{id=17,values={a=0,v=0}},{id=18,values={a=30,v=-10}}}
    local picked,gaps,id,locked=0,0,16,false
    local series={{id="a",title="Auction"},{id="v",title="Vendor"}}
    local opts={kind="bars",series=series,selected=function()return id end,
        gapTip=function()return "No record" end,
        disabled=function()return locked end,
        select=function(day)id=day;picked=picked+1 end,
        inspectGap=function(day,row)ctx.eq(next(row.values),nil);id=day;gaps=gaps+1 end}
    local chart=assert(lib.NewChart(UIParent,opts))
    assert(chart.Render(days,300,120))
    ctx.eq(selection(chart),0)
    ctx.click(chart.hits[1])
    ctx.eq(gaps,1);ctx.eq(picked,0)
    ctx.click(chart.hits[2])
    ctx.eq(id,17);ctx.eq(picked,1)
    assert(chart.Render(days,300,120))
    ctx.eq(selection(chart),100)
    local layout=assert(lib.ChartLayout(days,series,300,116,true))
    ctx.eq(layout.zero,29)
    ctx.eq(layout.points[3].a.y-layout.zero,87)
    ctx.eq(layout.points[3].v.y-layout.zero,-29)
    local hit=chart.hits[1]
    locked=true
    hit:Click()
    ctx.eq(gaps,1)
    locked=false
    chart.frame:Hide();hit:Click()
    ctx.eq(gaps,1)
    chart.frame:Show()
    assert(chart.Render({days[3]},300,120))
    ctx.eq(selection(chart),nil)
    ctx.click(hit)
    ctx.eq(id,18);ctx.eq(picked,2)
    assert(chart.Render(days,300,120,0))
    ctx.eq(selection(chart),nil)
    hit:Click()
    ctx.eq(gaps,1);ctx.eq(picked,2)
    chart.frame:Hide()
    opts.inspectGap=nil
    local legacy=assert(lib.NewChart(UIParent,opts))
    assert(legacy.Render(days,300,120))
    ctx.click(legacy.hits[1])
    ctx.eq(picked,2)
    legacy.frame:Hide()
    opts.inspectGap=true
    ctx.eq(lib.NewChart(UIParent,opts),nil)
end)

local function demo()
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetSize(940,800)
    parent:SetPoint("CENTER")
    return parent
end

ct.test("Finance links day, gap, exact amounts and scope without changing totals on series toggles",function(ctx)
    local host=demo()
    local width=940
    local v
    local function refresh()v.Refresh(width)end
    v=assert(ctx.ns.FinanceCheck(host,refresh))
    v.frame:SetPoint("TOPLEFT")
    refresh()
    ctx.eq(v.total,36113);ctx.eq(v.count,6);ctx.eq(v.day,18)
    local focus=assert(v.dayChoice.Focus())
    ctx.ok(focus)
    v.dayChoice.frame:GetScript("OnKeyDown")(v.dayChoice.frame,"ESCAPE")
    ctx.eq(v.day,18)
    ctx.click(v.chart.hits[3])
    ctx.eq(v.day,16);ctx.eq(v.net,nil)
    ctx.click(v.chart.hits[4])
    ctx.eq(v.day,17);ctx.eq(v.net,0)
    ctx.click(v.period.buttons[1])
    ctx.click(v.period.menu.buttons[2])
    ctx.eq(v.range,14)
    ctx.click(v.chart.hits[2])
    ctx.eq(v.day,8);ctx.eq(v.net,-1287)
    ctx.click(v.scope.buttons[1])
    ctx.click(v.scope.menu.buttons[2])
    ctx.eq(v.day,8);ctx.eq(v.net,-772)
    local total=v.total
    ctx.click(v.vendor.buttons[1])
    ctx.ok(not v.visible.vendor and v.visible.auction)
    ctx.eq(v.net,-772);ctx.eq(v.total,total)
    ctx.eq(v.auction.buttons[1]:IsEnabled(),false)
    ctx.click(v.vendor.buttons[1])
    ctx.click(v.auction.buttons[1])
    ctx.click(v.chart.hits[4])
    ctx.eq(v.day,10);ctx.eq(v.net,3360)
    ctx.eq(v.total,total)
    for _,w in ipairs({290,340,580,940}) do
        width=w
        refresh()
        ctx.eq(v.day,10)
        ctx.ok(math.abs(selection(v.chart)-(58+3*(w-58)/14))<.01)
        ctx.ok(v.frame:GetHeight()>0)
    end
    ctx.click(v.period.buttons[1])
    ctx.click(v.period.menu.buttons[1])
    ctx.eq(v.day,20)
    host:Hide()
end)

ct.test("Finance reflows the exact selected date and releases keyboard focus on selection",function(ctx)
    local host=demo()
    local v
    local function refresh()v.Refresh(290)end
    local function key(frame,k)frame:GetScript("OnKeyDown")(frame,k)end
    v=assert(ctx.ns.FinanceCheck(host,refresh))
    v.frame:SetPoint("TOPLEFT")
    refresh()
    ctx.ok(v.daily.Focus(18))
    key(v.daily.frame,"ESCAPE")
    assert(v.daily.Reveal(16))
    assert(v.daily.Focus(16))
    key(v.daily.frame,"ENTER")
    ctx.eq(v.day,16);ctx.eq(v.net,nil)
    ctx.ok(not v.daily.frame:IsKeyboardEnabled())
    v.SetOpacity(0,1,0,.5)
    ctx.click(v.detail.frame)
    key(v.dayChoice.frame,"ENTER")
    local menu=v.dayChoice.menu.frame
    key(menu,"UP")
    key(menu,"ENTER")
    ctx.eq(v.day,17);ctx.eq(v.net,0)
    ctx.ok(not menu:IsVisible() and not v.dayChoice.frame:IsKeyboardEnabled())
    local found
    for _,b in ipairs(v.daily.buttons) do
        if b:IsVisible() and b.mark:IsShown() then
            ctx.eq(b.info:GetText(),"Net  0g 0s 0c")
            ctx.eq(b.fill:GetAlpha(),0);ctx.eq(b.mark:GetAlpha(),1)
            found=true
        end
    end
    ctx.ok(found and selection(v.chart))
    ctx.click(v.vendor.buttons[1])
    ctx.eq(v.auction.buttons[1].reason,"Keep one series visible.")
    v.SetOpacity(0,0,0,0)
    ctx.eq(v.daily.Focus(17),nil)
    ctx.eq(selection(v.chart),nil)
    host:Hide()
end)

ct.test("Report money preserves signed copper, missing data and units with icons hidden",function(ctx)
    local money=ctx.ns.ReportMoney
    ctx.eq(money(nil,true,true),"No record")
    ctx.eq(money(0,false,true),"0g 0s 0c")
    ctx.eq(money(10203,false,true),"+1g 2s 3c")
    ctx.eq(money(10203,false,false),"1g 2s 3c")
    ctx.eq(money(-1,false,true),"-0g 0s 1c")
    local text=money(-101,true,true)
    ctx.ok(text:match("^%-0|T.*GoldIcon.*1|T.*SilverIcon.*1|T.*CopperIcon"))
end)
