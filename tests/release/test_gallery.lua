local ct=...

ct.test("gallery pages resize and revisit without growing new controllers",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck15")
    local g=ctx.ns.gallery
    local before=g.market
    for _,w in ipairs({340,630}) do
        g.window.frame:SetWidth(w)
        for i=1,11 do
            assert(g.select(i))
            ctx.ok(g.window.body:GetHeight()>80)
        end
    end
    assert(g.select(1))
    ctx.eq(g.market,before)
    g.window.Close()
end)

ct.test("position recovery and progress do not affect gameplay",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck15")
    local g=ctx.ns.gallery
    assert(g.select(4))
    local v=g.move
    ctx.click(v.shrink.buttons[1])
    ctx.click(v.scale.buttons[1])
    ctx.click(v.restore.buttons[1])
    local _,parent,_,x,y=v.tracker:GetPoint(1)
    ctx.eq(parent,v.area)
    ctx.ok((x+v.tracker:GetWidth())*v.tracker:GetScale()<=v.area:GetWidth()+1)
    ctx.ok((-y+v.tracker:GetHeight())*v.tracker:GetScale()<=v.area:GetHeight()+1)
    assert(g.select(10))
    local s=g.survey
    ctx.click(s.advance.buttons[1])
    ctx.ok(s.bar.label:GetText():find("46 of 90",1,true))
    ctx.click(s.unknown.buttons[1])
    ctx.eq(s.bar.track:IsShown(),false)
    ctx.click(s.stop.buttons[1])
    ctx.eq(s.bar.frame:IsShown(),false)
    ctx.click(s.advance.buttons[1])
    ctx.eq(s.bar.frame:IsShown(),true)
    g.window.Close()
end)

ct.test("settings search enters a real settings body or explains missing Ace3",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck15")
    local g=ctx.ns.gallery
    g.select(7)
    ctx.click(g.launch.buttons[1])
    if LibStub:GetLibrary("AceConfigDialog-3.0",true) then
        ctx.eq(g.settings.id,"home")
        ctx.click(g.search.rows[1])
        ctx.eq(g.settings.id,"alerts")
        ctx.ok(g.settings.highlight:IsVisible())
        assert(g.settings.Back())
        ctx.eq(g.settings.id,"home")
    else
        ctx.eq(g.settings,nil)
        ctx.ok(g.linkHelp:GetText():find("Enable Ace3",1,true))
    end
    g.window.Close()
end)
