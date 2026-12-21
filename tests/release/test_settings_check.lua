local ct=...
ct.test("one forms window, shared location choices and practice-only reset",function(ctx)
    local settings,panel=rawget(_G,"Settings"),rawget(_G,"SettingsPanel")
    local game=CreateFrame("Frame",nil,UIParent)
    local root,count=nil,0
    function game:Close(skip)assert(skip);self:Hide()end
    _G.Settings={}
    ctx.slash("/lttforms")
    local v=assert(ctx.ns.forms)
    local w=v.window
    ctx.ok(not v.launcher and w.frame:IsVisible())
    _G.SettingsPanel=game
    _G.Settings={
        RegisterCanvasLayoutCategory=function(canvas,title)
            ctx.eq(title,"LTT Forms")
            canvas:SetParent(game)
            return canvas
        end,
        RegisterAddOnCategory=function(canvas)root=canvas;count=count+1 end}
    ctx.slash("/lttforms")
    local rows=w.form.rows
    local tint,a,b=rows[1].control,rows[2],rows[3]
    ctx.eq(b.summary:GetText(),"Bags · Merchant")
    ctx.click(a.buttons[2])
    ctx.eq(b.summary:GetText(),"Bags · Bank · Merchant")
    ctx.click(b.toggle)
    ctx.click(b.buttons[3])
    ctx.ok(not a.buttons[3].check:GetChecked())
    ctx.click(tint)
    ctx.eq(a.buttons[1].reason,"Turn on Icon tint to change locations.")
    ctx.ok(not b.toggle:IsEnabled())
    a.buttons[1]:Click()
    ctx.ok(v.marks.bags and v.marks.bank and not v.marks.merchant)
    w.Close()
    root:Show()
    assert(v.launcher.Activate("home"))
    ctx.ok(not game:IsShown() and w.frame:IsVisible())
    ctx.slash("/lttforms")
    ctx.eq(count,1)
    ctx.eq(ctx.ns.forms.window,w)
    ctx.ok(not tint:GetChecked() and a.buttons[2].check:GetChecked())
    _G.Settings,_G.SettingsPanel=settings,panel

    ctx.click(tint)
    if LibStub("AceConfigRegistry-3.0",true) then
        ctx.eq(rows[4].frame:GetText(),"Trade tools")
        ctx.click(rows[5].control)
        ctx.advance(.1)
        ctx.ok(v.estimate)
        local reset=rows[6].buttons[1]
        ctx.click(reset)
        local prompt=w.form.prompt
        ctx.ok(prompt.frame:IsVisible())
        ctx.click(prompt.cancel)
        ctx.ok(v.estimate and v.marks.bank and v.resets==0)
        ctx.click(reset)
        ctx.click(prompt.confirm)
        prompt.confirm:Click()
        ctx.advance(.1)
        ctx.eq(v.resets,1)
        ctx.ok(v.tint and not v.estimate and not v.marks.bank and v.marks.merchant)
        ctx.ok(not a.buttons[2].check:GetChecked() and b.buttons[3].check:GetChecked())
    else ctx.eq(#rows,3) end
    w.Close()
end)
