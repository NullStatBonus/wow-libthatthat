local ct=...

ct.test("market coalesces bids and ignores unrelated prices",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck15")
    local g=ctx.ns.gallery
    g.select(1)
    local m=g.market
    ctx.click(m.matching.buttons[1])
    ctx.advance(.1)
    ctx.eq(m.status:GetText(),"20 bids · 1 row updated")
    ctx.eq(m.view.buttons[2].cells[3]:GetText(),"2g 37s")
    ctx.click(m.other.buttons[1])
    ctx.advance(.1)
    ctx.eq(m.status:GetText(),"100 bids · 0 rows updated")
    ctx.eq(m.view.buttons[2].cells[3]:GetText(),"2g 37s")
    g.window.Close()
end)

ct.test("journal jumps preserve selection and notes preserve the top entry",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck15")
    local g=ctx.ns.gallery
    g.select(3)
    local j=g.expedition
    ctx.click(j.middle.buttons[1])
    local top=j.view.Anchor()
    ctx.ok(top>490 and top<=500)
    ctx.eq(j.status:GetText(),"Selected #1 of 1,000")
    ctx.click(j.view.buttons[1])
    ctx.click(j.notes.buttons[1])
    ctx.eq(j.view.Anchor(),top)
    ctx.click(j.last.buttons[1])
    ctx.ok(j.view.Anchor()>990)
    ctx.click(j.first.buttons[1])
    ctx.eq(j.view.Anchor(),1)
    ctx.eq(j.status:GetText(),"Selected #"..top.." of 1,000")
    g.window.Close()
end)

ct.test("ledger heading clicks retain the selected good and total",{checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck15")
    local g=ctx.ns.gallery
    g.select(6)
    local t=g.ledger.view
    local price=t.headerControls.price.buttons[1]
    local total=t.totals[3]:GetText()
    ctx.eq(t.buttons[1].cells[1]:GetText(),"Astral shard")
    ctx.click(t.buttons[1])
    ctx.click(price)
    ctx.eq(t.buttons[1].cells[1]:GetText(),"Sunbloom")
    ctx.ok(t.buttons[6].mark:IsShown())
    ctx.click(price)
    ctx.ok(t.buttons[1].mark:IsShown())
    ctx.eq(t.totals[3]:GetText(),total)
    g.window.Close()
end)
