local ct=...
ct.test("one merchant close settles a pending quote once",function(ctx)
    local ns=ctx.ns
    local replies={}
    local function request() ns.pendingQuote=function(result) replies[#replies+1]=result end end
    request()
    ctx.fire("MERCHANT_CLOSED")
    ctx.fire("MERCHANT_CLOSED")
    ctx.same(replies,{"cancelled"})
    request()
    ns.Disable()
    ctx.same(replies,{"cancelled","cancelled"})
    ns.Enable()
    ns.Enable()
    request()
    ctx.fire("MERCHANT_CLOSED")
    ctx.same(replies,{"cancelled","cancelled","cancelled"})
    ctx.same(ctx.sent(),{})
end)
