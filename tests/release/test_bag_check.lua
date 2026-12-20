local ct=...
ct.test("Bag practice retains warnings in both orders and rejects old price replies",function(ctx)
    ctx.slash("/lttbags")
    local v=ctx.ns.bags
    local function button(b)ctx.click(b.buttons[1]) end
    local function text()return v.info.message:GetText()end
    for _,order in ipairs({"kt","st"}) do
        if order=="st" then button(v.order) end
        ctx.eq(v.first,order)
        local keep=text():find("Keep · Blacksmithing",1,true)
        ctx.ok(keep and keep<text():find("Excluded from sale",1,true))
        ctx.ok(not text():find("Bank unknown"))
        ctx.modifier("shift",true)
        ctx.ok(text():find("Bank unknown"))
        ctx.modifier("shift",false)
        ctx.ok(not text():find("Bank unknown"))
    end
    button(v.exclude)
    ctx.ok(text():find("50s"))
    button(v.delay)
    ctx.click(v.leaf.frame)
    ctx.click(v.bar.frame)
    button(v.reply)
    ctx.eq(v.rejected,1)
    ctx.ok(text():find("50s"))
    button(v.delay)
    button(v.reply)
    ctx.ok(text():find("55s"))
    button(v.detail)
    ctx.ok(text():find("Bank unknown"))
    v.window.Close()
end)

ct.test("Bag sample tint stays separate through provider changes and reopening",function(ctx)
    ctx.slash("/lttbags")
    local v=ctx.ns.bags
    local function alpha(cue)
        for _,r in ipairs({cue.frame:GetRegions()}) do
            if r.GetBlendMode and r:GetBlendMode()=="ADD" and r:IsShown() then return r:GetAlpha() end
        end
        return 0
    end
    v.window.frame:SetSize(340,350)
    v.window.Refresh()
    ctx.click(v.sample.buttons[1])
    for i=1,5 do
        ctx.click(v.provider.buttons[1]);ctx.click(v.provider.menu.buttons[i])
        ctx.eq(v.source,tostring(i))
        for _,a in ipairs({0,15,65,100}) do
            v.tint.slider:SetValue(a)
            ctx.ok(math.abs(alpha(v.preview)-a/100)<.004)
            ctx.ok(math.abs(alpha(v.bar)-.65)<.004)
            ctx.eq(alpha(v.leaf),0)
        end
    end
    ctx.click(v.delay.buttons[1])
    v.window.Close()
    ctx.slash("/lttbags")
    ctx.eq(v.waiting,nil)
    ctx.ok(not v.preview.frame:IsVisible())
    ctx.ok(math.abs(alpha(v.bar)-.65)<.004)
    v.window.Close()
end)
