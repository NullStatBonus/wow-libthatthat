local stock = require("stock")
local bar = 12360
return function(ctx,change)
    local ns,kt = LTTObserved.SellThat,LTTObserved.KeepThat
    stock(ns,{bar})
    local db = kt and kt.addon.db
    if db then
        db.profile.endgame,db.profile.leveling = false,false
        ctx.eq(KeepThat_ShouldKeep(bar),false)
    end
    local cfg = ns.db.settings
    cfg.scanMin, cfg.house = 1,"faction"
    local history={}
    for day=10,1,-1 do
        history[#history+1]=ns.Core.Today()-day
        history[#history+1]=10000
    end
    ns.db.prices[bar]=history
    Auctionator = {Database={db={["12360"]={}}},API={v1={
        GetAuctionPriceByItemID=function(_,id) if id==bar then return 10000 end end,
        GetAuctionAgeByItemID=function() return 0 end,
    }}}
    ns.Integrations.Start()
    ns.Core.Sweep()
    local row = assert(ns.Core.NextUnstagedSell(),"no initial sell opportunity")
    ctx.eq(row.itemID,bar)
    ctx.eq(row.qty,20)
    if change then
        assert(db,"missing KeepThat profile")
        if change=="profile" then db:SetProfile("Protected") else db.profile.endgame=true end
        ctx.eq(KeepThat_ShouldKeep(bar),true)
        ctx.eq(ns.KeepThat.MerchantLock(bar),"keep")
    end
    local staged=0
    ns.state.atAH=true
    ItemLocation = {CreateFromBagAndSlot=function(_,bag,slot) return {bag=bag,slot=slot} end}
    AuctionHouseFrame = {SetPostItem=function(_,location)
        ctx.eq(location.bag,0)
        ctx.eq(location.slot,1)
        staged=staged+1
    end}
    GetAuctionSellItemInfo = function()
        if staged>0 then return "Arcanite Bar",nil,20,nil,nil,nil,nil,nil,nil,bar end
    end
    ns.Report.Sell(row)
    ctx.eq(#ctx.sent(),0)
    ctx.eq(staged,1,"stack handed to sell slot")
end
