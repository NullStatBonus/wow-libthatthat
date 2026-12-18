local ct = ...
local visit = require("merchant")
local offer, question = "CLOSESTVENDOR_CONFIRM_AMMO", "DONTDOTHAT_CONFIRM_ITEM"
ct.test("full bags block restock",{checkThat="missing",failOnError=true},function(ctx)
    local state = visit.open(ctx,true,0,200,"legacy")
    ctx.eq(StaticPopup_FindVisible(offer),nil)
    ctx.eq(state.requests,0)
    visit.outcome(ctx,state,0,0,10000)
end)

ct.test("three requests without a guard reach the game exactly once each",
    {checkThat="missing",failOnError=true},function(ctx)
    local state = visit.open(ctx,false,3,200,"modern")
    if LTTObserved.ClosestVendor then
        visit.outcome(ctx,state,0,0,10000)
        assert(StaticPopup_FindVisible(offer)):GetButton1():Click()
    else
        for i=1,3 do BuyMerchantItem(1) end
    end
    ctx.eq(state.requests,3)
    ctx.eq(StaticPopup_FindVisible(question),nil)
    visit.outcome(ctx,state,3,600,8500)
end)
