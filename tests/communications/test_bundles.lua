local ct = ...
local visit = require("merchant")

ct.test("REPRO CV #115: three guarded orders leave one answerable prompt",
    {checkThat="missing",failOnError=true},function(ctx)
    local state = visit.open(ctx,true,3,200,"modern")
    local offer = assert(StaticPopup_FindVisible("CLOSESTVENDOR_CONFIRM_AMMO"))
    ctx.eq(state.requests,0)
    offer:GetButton1():Click()
    ctx.eq(state.requests,3,"CV requests")
    visit.outcome(ctx,state,0,0,10000)
    local prompts, receipts = 0,0
    for _,line in ipairs(ctx.said()) do
        if line:find("Requested 600 Rough Arrow",1,true) then receipts=receipts+1 end
    end
    ctx.eq(receipts,1,"request wording before approval")
    for _,entry in ipairs(LTTObserved.DontDoThat.Log.Entries()) do
        if entry.msg=="popup: shown" then prompts=prompts+1 end
    end
    ctx.eq(prompts,3,"questions shown")
    assert(StaticPopup_FindVisible("DONTDOTHAT_CONFIRM_ITEM")):GetButton1():Click()
    ctx.eq(StaticPopup_FindVisible("DONTDOTHAT_CONFIRM_ITEM"),nil)
    visit.outcome(ctx,state,1,200,9500)
end)
