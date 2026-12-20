local ct=...
ct.test("README tracker selects once without claiming keyboard input",function(ctx)
    local example=assert(ctx.ns.example)
    local list=example.list
    list.rows[1]:Click()
    ctx.same(example.clicks,{{"Inspecting","linen"}})
    example.rows[1]=nil
    assert(list.Refresh())
    ctx.ok(not list.frame:IsKeyboardEnabled())
end)

ct.test("first widget works without Ace and reuses one meter",function(ctx)
    ctx.eq(LibStub("AceGUI-3.0",true),nil)
    ctx.slash("/lttmeter")
    local meter=assert(ctx.ns.meter)
    ctx.eq(meter.label:GetText(),"Checked 17 of 50")
    ctx.ok(math.abs(meter.fill:GetWidth()-81.6)<0.01)
    ctx.slash("/lttmeter")
    ctx.eq(ctx.ns.meter,meter)
    ctx.slash("/lttmeter hide")
    ctx.ok(not meter.frame:IsShown())
    ctx.slash("/lttmeter")
    ctx.ok(meter.frame:IsShown())
end)
