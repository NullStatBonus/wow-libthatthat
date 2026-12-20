local ct=...
ct.test("independent addon startup and event teardown", {checkThat="missing"},function(ctx)
    local order=ctx.ns.order
    local expected=order:sub(1,1)=="S" and "SecondKit" or "FoundryKit"
    ctx.eq(Foundry_1_0.SOURCE,expected)
    local replies={}
    local function ask(host,id)
        host.pendingQuote=function(result)replies[id]=(replies[id] or 0)+1;ctx.eq(result,"cancelled") end
    end
    for name,host in pairs(StarterEvidence) do
        ctx.ok(host.enabled,name)
        ctx.eq(host.db.sv,_G[name.."DB"])
        ctx.slash("/"..name:lower())
        ctx.eq(host.window.id,"home")
        ask(host,name)
    end
    ctx.fire("MERCHANT_CLOSED")
    ctx.same(replies,{NativeKit=1,AceKit=1,FoundryKit=1,SecondKit=1})
    StarterEvidence.FoundryKit.db.profile.greet=true
    StarterEvidence.FoundryKit.Disable()
    for name,host in pairs(StarterEvidence) do
        ctx.eq(host.db.profile.greet,name=="FoundryKit")
        ask(host,name)
    end
    ctx.fire("MERCHANT_CLOSED")
    ctx.same(replies,{NativeKit=2,AceKit=2,FoundryKit=1,SecondKit=2})
end)
