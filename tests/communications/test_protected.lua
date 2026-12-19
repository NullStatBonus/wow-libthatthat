local ct = ...
local auction = require("auction")
ct.test("UX-3 real integration off, unknown, eligible and protected", {checkThat="missing"},function(ctx)
    local st,kt=LTTObserved.SellThat,LTTObserved.KeepThat
    local scope,bar=kt.addon.db.profile,12360
    scope.endgame,scope.leveling=true,false
    st.Integrations.Start()
    assert(st.Integrations.SetEnabled("keepthat",true))
    ctx.eq(st.KeepThat.Hoard(bar),true)
    ctx.eq(st.KeepThat.MerchantLock(bar),"keep")
    assert(st.Integrations.SetEnabled("keepthat",false))
    ctx.eq(st.KeepThat.Hoard(bar),nil)
    ctx.eq(st.KeepThat.MerchantLock(bar),"offline")
    assert(st.Integrations.SetEnabled("keepthat",true))
    scope.endgame=false
    ctx.eq(st.KeepThat.Hoard(bar),false)
    ctx.eq(st.KeepThat.MerchantLock(bar),nil)
    KeepThat_ShouldKeep=function()return nil end
    ctx.eq(st.KeepThat.Hoard(bar),nil)
    ctx.eq(st.KeepThat.MerchantLock(bar),"offline")
end)
for _,change in ipairs({"mark","profile"}) do
    ct.test("REPRO ST #102: protection changed after sweep via "..change,
        {checkThat="missing",failOnError=true},function(ctx) auction(ctx,change) end)
end
