local ct=...
local options={checkThat="missing",failOnError=true}
local function open(ctx)
    ctx.slash("/lttux")
    local ux=ctx.ns.UX
    ux.Select("Preview")
    return ux,ux.practice,ux.pages.Preview.form.rows
end
ct.test("sample yields to a live question and cannot steal it back",options,function(ctx)
    local calls=0
    local function forbidden()calls=calls+1 end
    BuyMerchantItem,BuyTrainerService,PlaySound,PostAuction=forbidden,forbidden,forbidden,forbidden
    local ux,p,r=open(ctx)
    local widget=p.preview
    local button=widget.preview
    button:Click();button:Click()
    assert(p.anchor:IsVisible() and not p.anchor:IsMouseEnabled())
    ctx.eq(p.enabled,false)
    r[2].buttons[1]:Click()
    assert(p.question.frame:IsVisible() and not p.anchor:IsVisible())
    button:Click()
    ctx.advance(7)
    assert(p.question.frame:IsVisible() and not p.anchor:IsVisible())
    local f=p.question.frame
    f:GetScript("OnKeyDown")(f,"R")
    assert(f:IsShown())
    f:GetScript("OnKeyDown")(f,"ESCAPE")
    assert(not f:IsShown() and ux.window.frame:IsVisible() and not p.anchor:IsVisible())
    ctx.eq(p.answers,1)
    button:Click();r[2].buttons[3]:Click();assert(not p.anchor:IsShown())
    button:Click();ctx.advance(7);assert(not p.anchor:IsShown())
    button:Click();ux.window.Close()
    assert(not p.anchor:IsShown() and not p.session and not p.timer)
    ctx.slash("/lttux");ctx.advance(7)
    assert(not p.anchor:IsShown() and not f:IsShown())
    ctx.eq(calls,0);ctx.eq(p.plays,0)
    p.enabled,p.sound=true,"raidwarning"
    widget.Refresh()
    p.interrupt();widget.play:Click()
    ctx.eq(calls,0);ctx.eq(p.plays,0)
    r[2].buttons[3]:Click()
    assert(p.busy and f:IsVisible(),"covered action dismissed a live decision")
    p.leave() -- The host can still invalidate a profile externally.
    ux.Refresh()
    assert(not p.busy and not f:IsVisible())
    ctx.eq(p.answers,1)
    widget.play:Click();ctx.eq(calls,1);ctx.eq(p.plays,1)
end)

ct.test("stale callbacks, missing provider and previous profile are inert",options,function(ctx)
    local ux=open(ctx)
    local timers,cancelled={},0
    local function later(_,f)
        timers[#timers+1]=f
        return {Cancel=function()cancelled=cancelled+1 end}
    end
    local p=ux.Practice(ux.window.frame,later)
    local fallback=p.widget(ux.window.frame,{})
    fallback.Refresh(320)
    assert(fallback.message:GetText():find("unavailable"))
    local b=fallback.button
    b:Click();b:Click()
    ctx.eq(cancelled,1)
    timers[1]();assert(p.anchor:IsVisible())
    p.interrupt()
    timers[2]();b:Click();assert(p.question.frame:IsVisible() and not p.anchor:IsVisible())
    p.question.cancel:Click()
    b:Click();p.leave();b:Click()
    timers[3]();assert(p.anchor:IsVisible())
    timers[4]();assert(not p.anchor:IsVisible())
    ctx.eq(cancelled,3);ctx.eq(p.answers,1)
    b:Click();p.leave();timers[5]()
    assert(not p.timer and not p.session and not p.anchor:IsVisible())
end)

ct.test("late answers cannot replace the active owner's question",options,function(ctx)
    local ux=open(ctx)
    local p=ux.Practice(ux.window.frame,function() error("unexpected preview")end)
    local current
    p.question.Open=function(request)current=request;return true end
    p.question.Close=function()if current then current.cancel()end end
    assert(p.interrupt())
    local old=current
    p.leave()
    assert(p.interrupt() and current~=old)
    old.confirm();old.cancel()
    assert(p.busy and not p.sample({text="Stale sample"}));ctx.eq(p.answers,0)
    current.cancel();current.confirm()
    assert(not p.busy);ctx.eq(p.answers,1)
end)

ct.test("configured and isolated examples share appearance with no implicit playback",options,function(ctx)
    local ux,p=open(ctx)
    local widget=p.preview
    local style=p.style
    for _,scale in ipairs({.5,1,2}) do
        style.scale=scale
        style.background=scale==1 and 0 or .75
        style.text=.65;style.icon=.5
        widget.Refresh(320*scale)
        widget.preview:Click()
        local sample,standalone=widget.stack.rows[1],p.stack.rows[1]
        assert(sample:GetParent()~=standalone:GetParent())
        ctx.eq(standalone:GetScale(),scale);ctx.eq(standalone:GetHeight(),sample:GetHeight())
        ctx.eq(standalone.message:GetText(),sample.message:GetText())
        assert(standalone.message:GetText():find("Sample",1,true))
        ctx.eq(standalone.fill:IsShown(),style.background>0)
        ctx.eq(standalone.accent:IsShown(),style.background>0)
        for _,key in ipairs({"message","icon","fill"}) do
            ctx.eq(standalone[key]:GetAlpha(),sample[key]:GetAlpha())
        end
        ctx.eq(p.style.scale,scale);ctx.eq(p.plays,0)
        p.dismiss()
    end
    widget.rows.sample.control:Click();widget.rows.sample.menu.buttons[2]:Click()
    widget.preview:Click()
    assert(p.stack.rows[1].message:GetText():find("Low ammo",1,true))
    assert(not p.stack.rows[1].icon:IsShown())
    for _,text in ipairs({"Vorräte auffüllen · Unzureichende Munition für die nächste Reise",
        "Недостаточно стрел для следующего путешествия","需要补充弹药 · 还剩 32 支箭"}) do
        p.sample({text="Sample · "..text,subtitle="|Hitem:12360|h[Arcanite Bar]|h × 1"})
        local row=p.stack.rows[1]
        assert(row.message:GetText():find(text,1,true))
        assert(row:GetHeight()>=row.message:GetStringHeight()+row.subtitle:GetStringHeight()+16)
    end
    ux.Select("Home");assert(not p.anchor:IsVisible())
end)

ct.test("combined review traverses all tabs, cleans up and returns to the editor",options,function(ctx)
    local ux=open(ctx)
    local expected={"Merchant","Amounts","Items","Alerts","Corners","Home","Move","Dock","Preview"}
    ctx.eq(#ux.tabs,#expected)
    for _,width in ipairs({940,580,340}) do
        ux.window.frame:SetSize(width,400)
        ux.Refresh()
        for i,id in ipairs(expected) do
            ctx.eq(ux.tabs[i].id,id)
            local b=ux.selector.buttons[i]
            assert(b:IsVisible());b:Click()
            assert(ux.pages[id].form.frame:IsVisible())
            for other,page in pairs(ux.pages) do
                if other~=id and page.form then assert(not page.form.frame:IsShown()) end
            end
            if id=="Move" then assert(ux.move.begin())
            elseif id=="Dock" then ux.dock.open(true)
            elseif id=="Preview" then ux.practice.preview.preview:Click() end
        end
        assert(not ux.dock.host:IsShown() and not ux.move.frame:IsShown())
        ux.Select("Home")
        local field=ux.pages.Home.form.rows[7]
        local box=field.inputs.value
        assert(field.Focus())
        box:SetText("101");box:GetScript("OnTextChanged")(box,true)
        box:GetScript("OnEnterPressed")(box)
        assert(box:HasFocus() and field.error:GetText()~="")
        box:GetScript("OnEscapePressed")(box)
        assert(not box:HasFocus())
        ctx.eq(box:GetText(),"80");ctx.eq(ux.scope.writes,0)
        assert(ux.window.frame:IsVisible() and not ux.practice.anchor:IsVisible())
    end
    ux.window.Close()
end)
