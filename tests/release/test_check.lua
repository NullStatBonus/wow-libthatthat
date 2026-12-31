local ct=...
ct.test("native review fixture opens and dismisses both dialogs", {checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck9")
    local w=ctx.ns.check
    ctx.eq(w.frame:IsVisible(),true)
    ctx.ns.tabs.buttons[7]:Click()
    for _,button in ipairs(ctx.ns.prompts) do
        button.buttons[1]:Click()
        local found=false
        for _,f in ipairs({w.frame:GetChildren()}) do
            if f:IsVisible() and f:GetFrameStrata()=="FULLSCREEN_DIALOG" then
                assert(f:GetHeight()<=UIParent:GetHeight())
                f:GetScript("OnKeyDown")(f,"ESCAPE")
                found=true
            end
        end
        assert(found)
    end
    w.Close();ctx.slash("/lttcheck9")
    ctx.eq(w.frame:IsVisible(),true)
end)

ct.test("swatch setup, successive drags and cancel repaint the displayed preview",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck9")
    local picker,info,r,g,b={},nil
    function picker:GetColorRGB() return r,g,b end
    function picker:SetupColorPickerAndShow(options)
        info=options
        r,g,b=info.r,info.g,info.b
        info.swatchFunc()
    end
    ColorPickerFrame=picker
    local fill=ctx.ns.toast.rows[1].fill
    local paint=fill.SetColorTexture
    local seen
    fill.SetColorTexture=function(self,red,green,blue,alpha)
        seen={red,green,blue}
        paint(self,red,green,blue,alpha)
    end
    ctx.ns.editor.rows.color.control:Click()
    r,g,b=1,0,0
    info.swatchFunc()
    ctx.same(seen,{1,0,0},"first drag")
    r,g,b=0,0,1
    info.swatchFunc()
    ctx.same(seen,{0,0,1},"second drag")
    info.cancelFunc()
    ctx.same(seen,{info.r,info.g,info.b},"restore original background")
end)

ct.test("clicking the period twice dismisses without changing the selection",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck9")
    ctx.ns.tabs.buttons[6]:Click()
    local period=ctx.ns.period
    local trigger=period.buttons[1]
    trigger:Click()
    ctx.eq(period.menu.frame:IsShown(),true)
    trigger:Click()
    ctx.eq(period.menu.frame:IsShown(),false)
    ctx.eq(trigger.title:GetText(),"Today")
    trigger:Click()
    period.menu.buttons[2]:Click()
    ctx.eq(trigger.title:GetText(),"Last 30 days")
    ctx.eq(period.menu.frame:IsShown(),false)
end)

ct.test("public currency focus, reusable buttons and compact tracker review",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck9")
    local tabs=ctx.ns.tabs.buttons
    tabs[2]:Click()
    local r=ctx.ns.review
    r.buttons[2].buttons[1]:Click()
    ctx.eq(r.money.inputs.silver:HasFocus(),true)
    for _,key in ipairs({"gold","silver","copper"}) do
        local n=tonumber(r.money.inputs[key]:GetText())
        r.money.arrows[key].up:Click()
        ctx.eq(tonumber(r.money.inputs[key]:GetText()),n+1)
        r.money.arrows[key].down:Click()
    end
    ctx.eq(r.price:GetText(),"Price · 12g 40s 0c")
    r.test.buttons[1]:Click()
    ctx.eq(r.test.GetText(),"Clicked")
    r.toggle.buttons[1]:Click()
    ctx.eq(r.test.Focus(),nil)
    tabs[3]:Click()
    ctx.ns.vendor.rows[1].secondary:Click()
    ctx.eq(ctx.ns.vendor.selected,nil)
    tabs[4]:Click()
    local list=ctx.ns.checklist
    ctx.eq(list.rows[14]:IsShown(),true)
    list.rows[1].secondary:Click()
    ctx.eq(list.selected,nil)
    tabs[5]:Click()
    ctx.ns.about.toggle:Click()
    ctx.eq(ctx.ns.about.detail:IsShown(),true)
    tabs[1]:Click()
    ctx.eq(ctx.ns.editor.frame:IsVisible(),true)
    ctx.eq(r.money.frame:IsVisible(),false)
end)

ct.test("Sales passes wheel to the test page while tabs stay fixed",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck9")
    local ns=ctx.ns
    ns.tabs.buttons[6]:Click()
    ctx.advance(.1) -- the game answers a scroll range one frame after the page is drawn
    local scroll=ns.sales.scroll
    local wheel=scroll:GetScript("OnMouseWheel")
    wheel(scroll,-1)
    ctx.eq(ns.area.frame:GetVerticalScroll(),32)
    ctx.eq(ns.check.scroll:GetVerticalScroll(),0)
    ns.period.buttons[1]:Click()
    ns.period.menu.buttons[2]:Click()
    ctx.advance(.1)
    wheel(scroll,-1)
    ctx.eq(scroll:GetVerticalScroll(),32)
    ctx.eq(ns.area.frame:GetVerticalScroll(),0)
    ns.tabs.buttons[1]:Click()
    ctx.eq(ns.sales.frame:IsVisible(),false)
    ctx.eq(ns.area.frame:GetVerticalScroll(),0)
end)

ct.test("shared presentation review opens all seven tabs at three widths",function(ctx)
    ctx.slash("/lttcheck")
    local ns=ctx.ns
    for i=1,7 do
        ns.sharedTabs.buttons[i]:Click()
        for _,b in ipairs(ns.sharedPage.rows[1].buttons) do
            b:Click()
            assert(ns.sharedPage.height>0)
        end
        if i==2 then ns.sharedPage.rows[2].buttons[2]:Click() end
        if i==5 then
            ns.sharedPage.rows[2].buttons[2]:Click()
            ns.sharedPage.rows[3].buttons[1]:Click()
            ns.sharedPage.rows[3].buttons[2]:Click()
        end
    end
    ns.shared.Close()
end)

ct.test("demo plays ready check on Master and raid warning on SFX only on request",function(ctx)
    local calls={}
    PlaySound=function(id,channel)
        calls[#calls+1]=id.."/"..channel
        return true
    end
    ctx.slash("/lttcheck")
    ctx.ns.sharedTabs.buttons[4]:Click()
    local rows=ctx.ns.sharedPage.rows
    ctx.eq(#calls,0)
    rows[3].play:Click()
    rows[4].buttons[1]:Click()
    rows[3].play:Click()
    rows[4].buttons[1]:Click()
    rows[6].play:Click()
    ctx.eq(table.concat(calls,","),"8960/Master,8959/SFX")
end)

ct.test("bag count survives tint and the hover sample tracks Shift",function(ctx)
    ctx.slash("/lttcheck")
    local ns=ctx.ns
    ns.sharedTabs.buttons[6]:Click()
    local strengths=ns.sharedPage.rows[3].buttons
    for i,button in ipairs(strengths) do
        button:Click()
        local alpha=({0,.15,.65,1})[i]
        for _,slot in ipairs(ns.slots) do
            ctx.eq(slot.count:GetText(),"12")
            local found=0
            for _,region in ipairs({slot.count:GetParent():GetRegions()}) do
                local layer,sub=region:GetDrawLayer()
                if (layer=="ARTWORK" or layer=="BACKGROUND") and sub==1 then
                    found=found+1
                    ctx.eq(region:IsVisible(),alpha>0)
                    if alpha>0 then
                        ctx.eq(region:GetWidth(),58)
                        ctx.eq(region:GetHeight(),58)
                        ctx.eq(region:GetBlendMode(),"BLEND")
                        assert(math.abs(region:GetAlpha()-alpha)<1/255)
                    end
                end
            end
            ctx.eq(found,1)
        end
    end
    local recycle=ns.sharedPage.rows[5].buttons[1]
    recycle:Click()
    recycle:Click()
    ctx.eq(ns.slots[4].count:GetText(),"3")
    strengths[4]:Click()
    ctx.eq(ns.slots[4].count:GetText(),"12")
    ns.sharedTabs.buttons[7]:Click()
    ns.hover:GetScript("OnEnter")(ns.hover)
    local short=GameTooltip:NumLines()
    ctx.modifier("shift",true)
    ctx.eq(GameTooltip:NumLines(),short+2)
    ctx.modifier("shift",false)
    ctx.eq(GameTooltip:NumLines(),short)
    ns.hover:GetScript("OnLeave")(ns.hover)
    ctx.eq(GameTooltip:IsShown(),false)
end)

ct.test("local chat examples dispatch exactly once and invalid replies stay quiet",
    {checkThat="missing",failOnError=true},function(ctx)
    local before=#ctx.said()
    ctx.slash("/lttchat")
    local lines=ctx.said()
    ctx.eq(#lines,before+4)
    ctx.eq(lines[before+1],"|cff33ffcc[Closest Vendor]|r Unknown command. Type /cvn help.")
    ctx.eq(lines[before+2],"|cffff6666[Don't Do That]|r Debug recording on. Repeat the issue, then type /ddt log.")
    ctx.eq(lines[before+3],"|cffeebe6a[SellThat]|r Selected 20 × |cff1eff00|Hitem:12360|h[Arcanite Bar]|h|r")
    ctx.eq(lines[before+4],"|cff8ee6c2[KeepThat]|r Profile ||cffff0000Bank||r selected.")
    ctx.slash("/lttchat long")
    ctx.eq(#ctx.said(),before+5)
    assert(ctx.said()[before+5]:find("verfügbaren",1,true))
    ctx.slash("/lttchat empty")
    ctx.slash("/lttchat invalid")
    ctx.eq(#ctx.said(),before+5)
    ctx.slash("/lttchat log")
    ctx.eq(#ctx.said(),before+11)
    for i,name in ipairs({"TRACE","DEBUG","INFO","WARN","ERROR","FATAL"}) do
        local line=ctx.said()[before+5+i]
        assert(line:match("^%d%d:%d%d:%d%d %[LTTReleaseCheck%] %["..name.."%] %[Sample%] .+"))
    end
    ctx.eq(#ctx.sent(),0)
end)
