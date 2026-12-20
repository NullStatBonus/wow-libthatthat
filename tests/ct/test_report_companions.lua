local ct=...
local function provider()return LibStub("LibThatThat-1.0") end
local function merchant(width,height)
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetSize(width,height)
    f:SetPoint("CENTER")
    return f
end

ct.test("UX15 merchant scan and totals stay fixed above and below 17 scrolling stacks",function(ctx)
    local host=merchant(220,500)
    host:ClearAllPoints()
    host:SetPoint("TOPLEFT",UIParent,"TOPLEFT",18,-40)
    local lib=provider()
    local dismissals=0
    local panel=assert(lib.NewCompanionWindow(host,{title="SellThat",width=526,height=454,
        headerHeight=56,detailHeight=174,scroll=true,scrollStep=32,
        onClose=function()dismissals=dismissals+1 end}))
    local header=assert(panel.header,"needs a fixed scan header")
    local scan=assert(lib.NewProgress(header))
    scan.frame:SetPoint("TOPLEFT")
    scan.Render(header:GetWidth(),"Prices · 5 of 17",5,17,0)
    local detail=assert(lib.NewStatus(panel.detail))
    detail.frame:SetPoint("TOPLEFT")
    detail.Render(panel.detail:GetWidth(),"info","17 stacks","Held items excluded")
    assert(panel.SetContentHeight(17*32))
    ctx.eq(header:GetHeight(),56)
    ctx.eq(panel.scroll:GetHeight(),5*32)
    ctx.eq(panel.scroll:GetTop(),header:GetBottom())
    ctx.eq(panel.detail:GetTop(),panel.scroll:GetBottom()-8)
    ctx.ok(scan.label:IsVisible() and scan.label:GetAlpha()==1)
    local scanTop=scan.frame:GetTop()
    panel.scroll:SetVerticalScroll(12*32)
    ctx.eq(scan.frame:GetTop(),scanTop)
    host:SetHeight(342)
    panel.Refresh()
    ctx.eq(panel.frame:GetHeight(),342)
    ctx.eq(scan.frame:GetTop(),scanTop)
    ctx.eq(panel.scroll:GetHeight(),48)
    ctx.eq(panel.detail:GetTop(),panel.scroll:GetBottom()-8)
    ctx.eq(panel.scroll:GetVerticalScroll(),12*32)
    host:SetHeight(341)
    panel.Refresh()
    ctx.ok(not panel.frame:IsVisible())
    host:SetHeight(500)
    panel.Refresh()
    ctx.eq(panel.frame:GetHeight(),454)
    ctx.eq(panel.scroll:GetVerticalScroll(),12*32)
    ctx.eq(dismissals,0)
    ctx.click(panel.close)
    panel.close:GetScript("OnClick")(panel.close)
    ctx.eq(dismissals,1)
    ctx.ok(host:IsVisible() and not panel.frame:IsVisible())
    panel.Open()
    panel.Close()
    ctx.eq(dismissals,1)
    host:Hide()
    host:Show()
    ctx.ok(panel.frame:IsVisible())
    host:Hide()
end)

ct.test("UX15 invalid fixed regions never claim a slot",function(ctx)
    local host=merchant(250,550)
    for _,bad in ipairs({-1,0,897,"56",math.huge,0/0}) do
        local panel=provider().NewCompanionWindow(host,{title="Trial",width=320,height=200,headerHeight=bad})
        ctx.eq(panel,nil)
    end
    ctx.eq(provider().NewCompanionWindow(host,{title="Trial",width=320,height=200,onClose=true}),nil)
    local panel=assert(provider().NewCompanionWindow(host,{title="Trial",width=320,height=200,headerHeight=48}))
    ctx.eq(panel.content:GetTop(),panel.header:GetBottom())
    ctx.eq(panel.content:GetHeight(),96)
    ctx.eq(panel.side,"RIGHT")
    ctx.ok(not panel.cycle:IsVisible())
    host:Hide()
end)

-- Each owner sees only its own state, the Blizzard host and the shared provider.
local function companion(host,name)
    return assert(provider().NewCompanionWindow(host,{title=name,width=320,height=400}))
end
local function notice(corner,title)
    local anchor=CreateFrame("Frame",nil,UIParent)
    anchor:SetPoint(corner,UIParent,corner)
    local events={}
    local q=assert(provider().NewToastQueue(anchor,240,1,{duration=3,limit=0,
        notify=function(_,event)events[#events+1]=event end}))
    assert(q.Push({title=title}))
    anchor:SetSize(240,q.stack.height)
    return {anchor=anchor,queue=q,events=events}
end
local function outside(a,b)
    local x,y=a:GetEffectiveScale(),b:GetEffectiveScale()
    return a:GetLeft()*x>=b:GetRight()*y or b:GetLeft()*y>=a:GetRight()*x
        or a:GetTop()*x<=b:GetBottom()*y or b:GetTop()*y<=a:GetBottom()*x
end

ct.test("UX15 two companions, live merchant decision and three timed notices beat a preview",function(ctx)
    for _,first in ipairs({"KeepThat","SellThat"}) do
        local host=merchant(120,228)
        local a=companion(host,first)
        local b=companion(host,first=="KeepThat" and "SellThat" or "KeepThat")
        local kt=notice("TOPLEFT","KeepThat · 20 bars")
        local cv=notice("TOPRIGHT","Closest Vendor · 32 arrows")
        local ddt=notice("BOTTOMLEFT","Don't Do That · Save your gold")
        local alerts={kt,cv,ddt}
        local purchases,cancelled=0,0
        local dialog=assert(provider().NewConfirmation(host))
        local request={title="Buy 200 arrows?",summary="One bundle · 5s. Practice only.",
            label="One purchase",reason="The guard stays enabled.",confirmTitle="Buy once",
            confirm=function()purchases=purchases+1 end,cancel=function()cancelled=cancelled+1 end}
        assert(dialog.Open(request))
        local sample=assert(provider().NewToastStack(UIParent,240,1))
        local function preview()
            -- CheckThat postpones its nonessential sample during a merchant visit.
            if host:IsVisible() then return false end
            return sample.Render({{title="CheckThat · Sample"}},1,1,1)
        end
        ctx.ok(not preview())
        ctx.eq(sample.height,0)
        ctx.ok(not dialog.Open(request))
        ctx.advance(1.5)
        for _,scale in ipairs({.75,1,1.25}) do
            host:SetScale(scale)
            a.Refresh()
            ctx.ok(a.frame:IsVisible() and b.frame:IsVisible())
            ctx.ok(outside(a.frame,b.frame) and outside(a.frame,host) and outside(b.frame,host))
            for _,panel in ipairs({a,b}) do
                ctx.eq(panel.frame:GetHeight(),host:GetHeight())
                ctx.eq(panel.frame:GetEffectiveScale(),host:GetEffectiveScale())
            end
            for i,n in ipairs(alerts) do
                n.queue.Refresh()
                ctx.ok(outside(n.anchor,dialog.frame))
                for j=1,i-1 do ctx.ok(outside(n.anchor,alerts[j].anchor)) end
            end
            ctx.moveCursor(dialog.cancel)
            ctx.ok(GetMouseFoci()[1]==dialog.cancel)
        end
        ctx.advance(1.6)
        for _,n in ipairs(alerts) do
            ctx.eq(table.concat(n.events,","),"show,expire")
            n.anchor:Hide()
        end
        ctx.click(dialog.cancel)
        ctx.eq(cancelled,1)
        assert(dialog.Open(request))
        host:Hide()
        ctx.eq(cancelled,2)
        ctx.ok(not a.frame:IsVisible() and not b.frame:IsVisible() and not dialog.frame:IsVisible())
        ctx.eq(purchases,0)
        preview()
        ctx.ok(sample.height>0)
        sample.Render({},0,0,0)
    end
end)

ct.test("UX15 no edge and a failed report retain an independent manual window and the healthy peer",function(ctx)
    local host=merchant(240,220)
    local gear=companion(host,"KeepThat")
    local st=assert(provider().NewCompanionWindow(host,{title="SellThat",width=320,height=400,
        onClose=function()error("failed owner callback")end}))
    local closed=0
    local standalone=assert(provider().NewWindow({title="SellThat",width=340,height=300,
        render=function()return 36 end,closed=function()closed=closed+1 end}))
    local function manual()
        st.Close()
        standalone.Open()
        standalone.frame:ClearAllPoints()
        standalone.frame:SetPoint("TOPLEFT",UIParent,"TOPLEFT",10,-20)
    end
    local function place(left,right)
        host:ClearAllPoints()
        host:SetSize(UIParent:GetWidth()-left-right,220)
        host:SetPoint("LEFT",UIParent,"LEFT",left,0)
        gear.Refresh()
    end
    place(0,0)
    ctx.ok(not st.frame:IsVisible() and not gear.frame:IsVisible())
    manual()
    local pos=provider().CapturePosition(standalone.frame,UIParent)
    local function unchanged()
        local p=provider().CapturePosition(standalone.frame,UIParent)
        ctx.eq(p.point,pos.point)
        ctx.eq(p.x,pos.x)
        ctx.eq(p.y,pos.y)
        ctx.ok(standalone.frame:IsVisible() and not st.frame:IsVisible())
    end
    place(356,340)
    ctx.ok(gear.frame:IsVisible() and outside(standalone.frame,gear.frame))
    unchanged()
    place(358,0)
    ctx.eq(gear.side,"LEFT")
    unchanged()
    standalone.Close()
    ctx.eq(closed,1)
    st.Open()
    ctx.ok(st.frame:IsVisible() and st.cycle:IsVisible())
    local ok,why=pcall(st.close:GetScript("OnClick"),st.close)
    ctx.ok(not ok and tostring(why):find("failed owner callback",1,true))
    ctx.ok(gear.frame:IsVisible() and not gear.cycle:IsVisible())
    ctx.ok(host:IsVisible() and not st.frame:IsVisible())
    host:Hide()
    host:Show()
    ctx.ok(gear.frame:IsVisible())
    st.Open()
    ctx.ok(st.frame:IsVisible())
    host:Hide()
end)
