local ct = ...
local visit = require("merchant")
local key = "DONTDOTHAT_CONFIRM_ITEM"

local function ask(ctx,api)
    local state = visit.open(ctx,true,3,5,api)
    BuyMerchantItem(1,10)
    ctx.eq(state.requests,1)
    visit.outcome(ctx,state,0,0,10000)
    return state, assert(StaticPopup_FindVisible(key),"no guarded purchase")
end

for _,api in ipairs({"legacy","modern"}) do
    for _,button in ipairs({1,3}) do
        local action = button==1 and "Buy anyway" or "Always Allow"
        ct.test("REPRO DDT #121: stale bundle "..api.." "..action,
            {checkThat="missing",failOnError=true},function(ctx)
            local state, popup = ask(ctx,api)
            state.bundle = 1
            popup["GetButton"..button](popup):Click()
            visit.outcome(ctx,state,1,10,5000)
        end)
    end
end

for _,action in ipairs({"decline","escape","wait","close","double click"}) do
    ct.test("purchase guard "..action,{checkThat="missing",failOnError=true},function(ctx)
        local state, dialog = ask(ctx,"legacy")
        if action=="double click" then
            local data = dialog.data
            dialog:GetButton1():Click()
            StaticPopupDialogs[key].OnAccept(dialog,data)
            visit.outcome(ctx,state,1,10,9000)
            return
        elseif action=="escape" then
            StaticPopup_EscapePressed()
        elseif action=="close" then
            state.open = false
            ctx.fire("MERCHANT_CLOSED")
            if StaticPopup_FindVisible(key) then dialog:GetButton1():Click() end
        else
            if action=="wait" then
                -- The stock prompt has no timer. A long wait must not authorize it.
                ctx.eq(StaticPopupDialogs[key].timeout,0)
                ctx.advance(31)
                visit.outcome(ctx,state,0,0,10000)
            end
            dialog:GetButton2():Click()
        end
        ctx.eq(StaticPopup_FindVisible(key),nil)
        visit.outcome(ctx,state,0,0,10000)
    end)
end
