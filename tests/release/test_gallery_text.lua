local ct=...
local settings={checkThat="missing",failOnError=true}
local function open(ctx,index)
    ctx.slash("/lttcheck15")
    local g=ctx.ns.gallery
    g.select(index)
    return g
end

ct.test("apothecary filters once per typing burst and cancels on page change",settings,function(ctx)
    local g=open(ctx,8)
    local s=g.stock
    ctx.type(s.search.inputs.value,"Glimmerleaf Tincture")
    ctx.eq(s.calls,0)
    ctx.advance(.3)
    ctx.eq(s.calls,1)
    ctx.eq(s.matches,1)
    ctx.click(s.reset.buttons[1])
    ctx.eq(s.matches,8)
    ctx.type(s.search.inputs.value,"oil")
    g.select(9)
    ctx.advance(.3)
    ctx.eq(s.calls,0)
end)

ct.test("fishing journal supports reading older catches while another arrives",settings,function(ctx)
    local g=open(ctx,9)
    local j=g.journal
    j.view.scroll:SetVerticalScroll(42)
    ctx.click(j.add.buttons[1])
    ctx.eq(#j.lines,20)
    ctx.eq(j.view.scroll:GetVerticalScroll(),42)
    ctx.click(j.select.buttons[1])
    ctx.ok(j.view.edit:HasFocus())
    ctx.click(j.clear.buttons[1])
    ctx.eq(j.view.edit:GetText(),"")
    ctx.eq(j.view.scroll:GetVerticalScroll(),0)
end)

ct.test("caravan preview rejects invalid and oversized lists, clears on exit and imports locally",settings,function(ctx)
    local g=open(ctx,11)
    local m=g.manifest
    ctx.click(m.invalid.buttons[1])
    ctx.ok(not m.view.submit:IsEnabled())
    ctx.click(m.large.buttons[1])
    ctx.ok(#m.view.Draft()>192)
    ctx.ok(not m.view.Submit())
    ctx.eq(m.imports,0)
    g.select(9)
    ctx.eq(m.view.Draft(),"")
    g.select(11)
    ctx.click(m.sample.buttons[1])
    ctx.click(m.view.submit)
    ctx.eq(m.imports,1)
    ctx.eq(m.view.Draft(),"")
    ctx.eq(#ctx.sent(),0)
end)
