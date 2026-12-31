local ct=...
local function open(ctx,id)
    ctx.slash("/lttux")
    local ux=ctx.ns.UX
    ux.Select(id)
    return ux,ux.pages[id].form.rows
end
local function typeText(box,value)
    box:SetText(value)
    box:GetScript("OnTextChanged")(box,true)
end

ct.test("Home protects the active character, command parity and test overrides",function(ctx)
    local ux,r=open(ctx,"Home")
    local s=ux.scope
    ctx.eq(s.active.buy,false);ctx.eq(s.opacity(),80)
    assert(r[2].frame:IsShown())
    r[3].buttons[1]:Click();assert(not r[2].frame:IsShown())
    ctx.eq(s.writes,1)
    r[4].buttons[1]:Click();ux.rule.cancel:Click()
    r[4].buttons[1]:Click();ux.rule.frame:GetScript("OnKeyDown")(ux.rule.frame,"ESCAPE")
    assert(ux.window.frame:IsVisible() and not ux.rule.frame:IsShown())
    ctx.eq(s.writes,1)
    local box=r[7].inputs.value
    typeText(box,"101");assert(not r[7].Commit())
    ctx.eq(s.active.opacity,nil);ctx.eq(s.opacity(),80);ctx.eq(s.writes,1)
    typeText(box,"0");assert(r[7].Commit());ctx.eq(s.active.opacity,0)
    r[9].buttons[1]:Click();ctx.eq(s.active.opacity,80)
    r[8].control:Click();r[8].menu.buttons[1]:Click()
    ctx.eq(s.active.style,"toast")
    r[8].control:Click();r[8].menu.buttons[2]:Click()
    r[9].buttons[2]:Click();ctx.eq(s.active.style,"toast")
    ctx.eq(s.writes,6)
    local token=s.owner
    typeText(box,"32");r[5].buttons[1]:Click()
    ctx.eq(s.name,"Corin");ctx.eq(box:GetText(),"100")
    box:GetScript("OnEnterPressed")(box)
    ctx.eq(s.writes,6)
    r[5].buttons[2]:Click();ctx.eq(s.active.buy,false)
    assert(not r[4].buttons[1]:IsEnabled())
    assert(not s.command("set appearance.toast.text-opacity 0"))
    r[5].buttons[3]:Click();ctx.eq(s.active.buy,true)
    r[5].buttons[1]:Click()
    ctx.eq(s.name,"Mira");assert(not r[2].frame:IsShown())
    assert(not s.write("buy",true,token));ctx.eq(s.writes,6)
    r[4].buttons[1]:Click();ux.rule.confirm:Click()
    ctx.eq(s.active.buy,true);ctx.eq(s.writes,7)
end)

ct.test("typed host entry rejects malformed inputs and rereads after ambiguous writes",function(ctx)
    local ux=open(ctx,"Home")
    local changes=0
    local store={Main={buy=false,oldOpacity=0,x=11},Alt={buy=false},history={stock=3,marks=4,trades=5,vendors=2,evidence=6}}
    function store.save(name,k,v)store[name][k]=v end
    for _=1,2 do
        local s=ux.Scope(store,function()changes=changes+1 end)
        s.select("Main");ctx.eq(s.opacity(),0);ctx.eq(store.Main.opacity,nil)
        s.select("Alt");ctx.eq(s.opacity(),100);ctx.eq(store.Alt.opacity,nil)
        s.select("Main");ctx.eq(s.active.x,11)
        for _,args in ipairs({"","buy on","marks 0","appearance.toast.text-opacity",
            "appearance.toast.text-opacity 101","appearance.toast.text-opacity -1","appearance.toast.text-opacity 1 extra",
            "appearance.notification-style Toast","appearance.notification-style toast tail"}) do
            assert(not s.command("set "..args))
        end
        ctx.eq(s.writes,0)
    end
    local s=ux.Scope(store,function()changes=changes+1 end)
    s.select("Main")
    assert(s.command("set appearance.toast.text-opacity 80"));ctx.eq(changes,1)
    store.save=function()return false end
    assert(not s.command("set appearance.toast.text-opacity 10"));ctx.eq(s.active.opacity,80)
    store.save=function()store.Main={opacity=71,buy=false,x=11};error("reply lost")end
    assert(not s.command("set appearance.toast.text-opacity 71"))
    ctx.eq(s.writes,3);ctx.eq(changes,3);ctx.eq(s.active.opacity,71)
    store.Alt.buy=true
    store.save=function()s.select("Alt",true)end
    assert(not s.command("set appearance.toast.text-opacity 21"))
    assert(s.testing and not s.active.buy and s.active~=store.Alt)
    ctx.eq(s.writes,4);ctx.eq(changes,3)
    ctx.same(store.history,{stock=3,marks=4,trades=5,vendors=2,evidence=6})
end)

ct.test("Move cancels interruptions, rejects previous Done and saves once",function(ctx)
    local ux,r=open(ctx,"Move")
    local m=ux.move
    local first=m.begin()
    local late=m.actions.buttons.done:GetScript("OnClick")
    r[4].buttons[2]:Click()
    local current=m.begin()
    late();assert(m.session==current and current~=first);ctx.eq(m.saves,0)
    m.actions.buttons.done:Click()
    ctx.eq(m.saves,1);assert(not m.done(current))
    local saved=m.saved
    for _,exit in ipairs({
        function()m.actions.buttons.cancel:Click()end,
        function()m.frame:GetScript("OnKeyDown")(m.frame,"ESCAPE")end,
        function()m.lock(true);assert(not m.begin() and not m.reset());m.lock(false)end,
        function()m.frame:GetScript("OnEvent")(m.frame,"PLAYER_REGEN_DISABLED")end,
        function()r[4].buttons[1]:Click()end,
        function()m.frame:Hide()end,
        function()ux.Select("Home")end
    }) do
        assert(m.begin())
        m.frame:GetScript("OnDragStart")(m.frame)
        exit()
        assert(not m.session and not m.frame:IsMouseEnabled())
        ctx.eq(m.saves,1);assert(m.saved==saved)
    end
    m.fail=true
    assert(not m.done(m.begin()))
    ctx.eq(m.saves,2);assert(m.saved==saved)
end)

ct.test("Move clamps display only and resets only this position",function(ctx)
    local ux=open(ctx,"Move")
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetSize(1200,800);parent:SetPoint("BOTTOMLEFT")
    local m=ux.Placement(parent)
    m.saved={x=880,y=640};m.audio="SFX";m.other={x=22,y=39}
    m.frame:SetAlpha(.7)
    local alpha=m.frame:GetAlpha()
    m.begin()
    parent:SetSize(580,420);m.frame:SetScale(2);m.resize();m.begin()
    assert(m.frame:GetRight()*2<=580 and m.frame:GetBottom()>=0)
    ctx.eq(m.saved.x,880);ctx.eq(m.saved.y,640)
    m.reset()
    ctx.eq(m.frame:GetWidth(),280);ctx.eq(m.frame:GetScale(),2)
    ctx.eq(m.frame:GetAlpha(),alpha);ctx.eq(m.audio,"SFX");ctx.eq(m.other.x,22)
    ctx.eq(m.saved.x,28)
end)

ct.test("short merchant, cycling and return preserve filter, scroll and focus",function(ctx)
    local ux=open(ctx,"Dock")
    local k,s="KeepThat","SellThat"
    for _,order in ipairs({{k,s},{s,k},{k},{s}}) do
        local d=ux.Dock(order)
        local a,b=d.first,d[order[2]]
        d.place(350,350,246);d.host:Show()
        ctx.eq(a.panel.side,"RIGHT")
        if b then ctx.eq(b.panel.side,"LEFT") end
        d.place(350,0,228)
        ctx.eq(a.panel.side,"LEFT")
        assert(a.panel.frame:GetHeight()<=228)
        if b then
            a.panel.cycle:Click();assert(b.panel.frame:IsVisible())
            b.panel.cycle:Click();ctx.eq(a.opened,0);ctx.eq(b.opened,0)
            ctx.eq(a.selected,1);ctx.eq(b.selected,1)
        end
        d.place(0,0,228)
        assert(d.host:IsVisible() and not a.panel.frame:IsVisible())
        d.place(0,350,228)
        assert(a.panel.frame:IsVisible() and a.panel.actions.inspect:IsVisible())
        local box=a.search.inputs.value
        typeText(box,"unknown");assert(not a.panel.actions.inspect:IsEnabled())
        typeText(box,"Silk")
        ctx.eq(a.query,"Silk")
        a.search.Focus();a.panel.actions.inspect:Click();a.drawer.back:Click()
        assert(box:HasFocus())
        ctx.advance(.1) -- the game answers a scroll range one frame after the page is drawn
        local offset=a.panel.scroll:GetVerticalScrollRange()
        assert(offset>60)
        a.panel.scroll:SetVerticalScroll(offset)
        local button=a.list[8].button
        local function reachable()
            local scroll=a.panel.scroll
            -- CheckThat has no absolute rect for a scroll child. Measure the
            -- two TOPLEFT offsets in content space against the current viewport.
            local _,_,_,_,rowY=a.list[8].frame:GetPoint()
            local _,_,_,_,buttonY=button:GetPoint()
            local top=-rowY-buttonY-scroll:GetVerticalScroll()
            assert(button:IsVisible() and top>=0 and top+button:GetHeight()<=scroll:GetHeight()+1,
                ("button %.1f..%.1f, viewport height %.1f"):format(top,top+button:GetHeight(),scroll:GetHeight()))
        end
        reachable()
        button:Click()
        ctx.eq(a.selected,8)
        local drawer=a.drawer
        assert(drawer.frame:IsVisible())
        local wheel=drawer.scroll:GetScript("OnMouseWheel")
        wheel(drawer.scroll,-1)
        ctx.eq(drawer.scroll:GetVerticalScroll(),32)
        drawer.back:Click()
        ctx.eq(a.panel.scroll:GetVerticalScroll(),offset)
        ctx.eq(a.query,"Silk");ctx.eq(a.selected,8);assert(not box:HasFocus())
        reachable()
        assert(button.title:GetText():find("Selected",1,true))
        a.panel.close:Click();assert(d.host:IsShown() and not a.panel.frame:IsShown())
        d.host:Hide();d.place(350,350,228);d.host:Show()
        assert(a.panel.frame:IsVisible() and (not b or b.panel.frame:IsVisible()))
        a.panel.actions.inspect:Click()
        ctx.eq(a.opened,3)
        drawer.frame:GetScript("OnKeyDown")(drawer.frame,"ESCAPE")
        assert(a.panel.frame:IsVisible() and not drawer.frame:IsShown())
        a.panel.actions.inspect:Click()
        d.host:Hide()
        assert(not drawer.frame:IsVisible())
    end
end)
