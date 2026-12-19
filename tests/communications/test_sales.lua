local ct = ...
local stock = require("stock")
local auction = require("auction")
ct.test("one confirmed stack, one refusal, unrelated money and late bag change",
    {checkThat="missing",failOnError=true},function(ctx)
    local ns = LTTObserved.SellThat
    local M = ns.Merchant
    local items, calls, money = {60001,60002},0,10000
    stock(ns,items)
    ns.Adapter.Money = function() return money end
    local frame = CreateFrame("Frame","MerchantFrame",UIParent)
    frame:SetSize(330,454)
    frame:SetPoint("TOPLEFT",UIParent,15,-85)
    frame:Show()
    if C_TooltipInfo then C_TooltipInfo.GetBagItem=function() return {lines={{leftText="Broken Tooth"}}} end end
    C_Container.UseContainerItem=function(bag,slot)
        calls=calls+1
        if calls==1 then
            items[slot]=nil
            money=money+100
            ctx.fire("BAG_UPDATE_DELAYED")
        end
    end
    ctx.fire("MERCHANT_SHOW")
    local function tick() for i=1,15 do ctx.advance(.1) end end
    tick()
    M.Select("grey")
    ctx.eq(#M.Selection(M.visit),2,"two eligible stacks")
    M.Sell()
    ctx.eq(calls,0,"no sale while awaiting approval")
    M.Sell()
    tick()
    ctx.eq(calls,2)
    ctx.eq(money,10100)
    ctx.eq(M.visit.received,100)
    ctx.eq(M.visit.sold,1)
    ctx.fire("MERCHANT_CLOSED")
    money=money+37
    ctx.fire("PLAYER_MONEY")
    items[1],items[2]=nil,nil
    ctx.fire("BAG_UPDATE_DELAYED")
    tick()
    local receipts=0
    for _,line in ipairs(ctx.said()) do
        if line:find("[Sell That]",1,true) and line:find("Broken Tooth",1,true) then receipts=receipts+1 end
    end
    ctx.eq(receipts,1,"only one verified stack receipt")
    ctx.eq(#ctx.sent(),0)
end)

ct.test("eligible auction stack reaches only the sell slot",{checkThat="missing",failOnError=true},
    function(ctx) auction(ctx) end)
