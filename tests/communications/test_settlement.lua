local ct = ...
for _,first in ipairs({"bags","cash"}) do
    ct.test("partial sale with "..first.." first, then expired inventory change",
        {checkThat="missing",failOnError=true},function(ctx)
        local ns = LTTObserved.SellThat
        local held, copper, id = 8, 5000, 4306
        ns.db.settings.merchantWindow = false
        ns.Adapter.Money = function() return copper end
        ns.Adapter.BagStacks = function() return {{itemID=id,qty=held}},true end
        ns.Core.VendorSellPrice = function() return 100 end
        ns.Core.RecordPurchase(id,held,320,"invoice",ns.Core.Now())
        ctx.fire("MERCHANT_SHOW")
        local function update(kind)
            if kind=="bags" then
                held = held-2
                ctx.fire("BAG_UPDATE_DELAYED")
            else
                copper = copper+200
                ctx.fire("PLAYER_MONEY")
            end
        end
        local postings = ns.db.ledger.postings
        update(first)
        ctx.advance(.4)
        ctx.eq(#postings,0,"one event cannot confirm a sale")
        update(first=="bags" and "cash" or "bags")
        ctx.fire("PLAYER_MONEY")
        ctx.fire("BAG_UPDATE_DELAYED")
        ctx.eq(#postings,1)
        ctx.eq(postings[1].realized,120,"200 copper less two 40 copper units")
        update("bags")
        ctx.advance(3)
        update("cash")
        ctx.fire("MERCHANT_CLOSED")
        ctx.eq(#postings,1,"expired bag change must not earn credit")
        ctx.eq(#ctx.sent(),0)
    end)
end
