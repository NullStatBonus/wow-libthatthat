local ct=...
-- Each clean UI load starts all three real providers. Invoke exactly one generated
-- loader after login, as for a load-on-demand addon, against the same data root.
ct.test("late startup survives native to Ace to Foundry to native and rollback",
    {checkThat="missing"},function(ctx)
    local character
    for i,loader in ipairs({"native","ace3","foundry","native"}) do
        if i>1 then ctx.reload() end
        local ns=ctx.ns
        ns[loader]("TravelKit",ns)
        ctx.fire("ADDON_LOADED","TravelKit",false)
        ctx.ok(ns.enabled,loader)
        local db=ns.db
        ctx.fire("ADDON_LOADED","TravelKit",false)
        ctx.eq(ns.db,db)
        if i==1 then
            character=db.keys.char
            db.profile.greet=true
            db.profile.unknown={zero=0}
            db:SetProfile("Away")
            db.profile.marker=123
        else
            ctx.eq(db.keys.char,character)
            ctx.eq(db:GetCurrentProfile(),"Away")
            ctx.eq(db.profile.marker,123)
            ctx.eq(db.sv.profiles.Default.unknown.zero,0)
            ctx.eq(db.sv.profiles.Default.greet,true)
            ctx.eq(db.sv.profileKeys[character],"Away")
        end
        local replies=0
        ns.pendingQuote=function(reason)ctx.eq(reason,"cancelled");replies=replies+1 end
        ctx.fire("MERCHANT_CLOSED")
        ctx.eq(replies,1)
        ctx.slash("/travelkit")
        ctx.eq(ns.window.id,"home")
    end
end)

ct.test("incompatible or absent Foundry service declines before creating data",{
    savedVariables={TravelKitDB={unknown=19}},
},function(ctx)
    local f=Foundry_1_0
    local current=f.Lifecycle.API_VERSION
    f.Lifecycle.API_VERSION=1
    ctx.ns.foundry("TravelKit",ctx.ns)
    f.Lifecycle.API_VERSION=current
    ctx.ok(not ctx.ns.enabled)
    ctx.same(TravelKitDB,{unknown=19})
    Foundry_1_0=nil
    ctx.ns.foundry("TravelKit",ctx.ns)
    Foundry_1_0=f
    ctx.ok(not ctx.ns.enabled)
    ctx.same(TravelKitDB,{unknown=19})
end)

ct.test("CallbackHandler missing at startup leaves existing data alone",{
    savedVariables={TravelKitDB={future=42}},
},function(ctx)
    local key="CallbackHandler-1.0"
    local prior=LibStub.libs[key]
    LibStub.libs[key]=nil
    ctx.ns.native("TravelKit",ctx.ns)
    ctx.fire("ADDON_LOADED","TravelKit",false)
    LibStub.libs[key]=prior
    ctx.ok(not ctx.ns.enabled)
    ctx.same(TravelKitDB,{future=42})
end)
