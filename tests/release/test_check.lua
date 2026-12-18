local ct=...
ct.test("native review fixture opens and dismisses both dialogs", {checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck")
    local w=ctx.ns.check
    ctx.eq(w.frame:IsVisible(),true)
    for _,button in ipairs(w.buttons) do
        button:Click()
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
    w.Close();ctx.slash("/lttcheck")
    ctx.eq(w.frame:IsVisible(),true)
end)

ct.test("swatch setup, successive drags and cancel repaint the displayed preview",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck")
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
    ctx.slash("/lttcheck")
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
    ctx.slash("/lttcheck")
    local r=ctx.ns.review
    r.buttons[2].buttons[1]:Click()
    ctx.eq(r.money.inputs.silver:HasFocus(),true)
    r.apply.buttons[1]:Click()
    ctx.eq(r.apply.GetText(),"Saved")
    r.toggle.buttons[1]:Click()
    ctx.eq(r.apply.Focus(),nil)
    r.vendor.rows[1].secondary:Click()
    ctx.eq(r.vendor.selected,nil)
    r.select.buttons[1]:Click();r.select.menu.buttons[2]:Click()
    ctx.eq(r.checklist.rows[14]:IsShown(),true)
    r.checklist.rows[1].secondary:Click()
    ctx.eq(r.checklist.selected,nil)
    r.select.buttons[1]:Click();r.select.menu.buttons[3]:Click()
    ctx.eq(r.checklist.rows[14]:IsShown(),false)
end)
