local ct=...
ct.test("UX-2 reads measured sources and exact money without assuming zero", {checkThat="missing"}, function(ctx)
    local kt,st=LTTObserved.KeepThat,LTTObserved.SellThat
    assert(kt or st)
    if kt then
        local stock=kt.Stock
        ctx.eq(stock.Source(nil,120),"missing")
        ctx.eq(stock.Source({unavailable=true},120),"unavailable")
        ctx.eq(stock.Source({t=100,items={[12360]="0"}},120),"missing")
        local state,items,at=stock.Source({t=100,items={[12360]=8}},120)
        ctx.eq(state,"counted");ctx.eq(items[12360],8);ctx.eq(at,100)
        state,items,at=stock.Source({t=120,items={}},120)
        ctx.eq(state,"counted");ctx.eq(items[12360] or 0,0);ctx.eq(at,120)
        ctx.eq(stock.Source({t=120,items={}},120+stock.EXPIRY),"missing")
    end
    if st then
        local money=st.Format.Money
        ctx.eq(money(nil),"unknown")
        for _,v in ipairs({{0,"0c"},{1,"1c"},{-1,"-1c"},{99,"99c"},{100,"1s"},{10203,"1g 2s 3c"}}) do
            ctx.eq(money(v[1],"compact"),v[2])
        end
        ctx.eq(money(200,"compact"),"2s")
        ctx.eq(money(200-80,"compact"),"1s 20c")
    end
    ctx.eq(#ctx.sent(),0)
end)
