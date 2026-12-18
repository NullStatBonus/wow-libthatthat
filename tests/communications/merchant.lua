local ammo, bar = 2512, 12360

local function merchant(ctx, guarded, slots, bundle, api)
    ctx.character({player={class="HUNTER"}})
    local cv, ddt = LTTObserved.ClosestVendor, LTTObserved.DontDoThat
    local state = {bundle=bundle, calls=0, requests=0, cash=10000, units=0, open=true}
    GetMoney = function() return state.cash end
    GetInventoryItemID = function(_,slot)
        if slot==18 then return 2504 elseif slot==0 then return ammo end
    end
    GetMerchantNumItems = function() return state.open and 1 or 0 end
    GetMerchantItemLink = function()
        if state.open then return "|Hitem:2512|h[Rough Arrow]|h" end
    end
    local function instant(item)
        if item==2504 then return 2504,"Weapon","Bow","INVTYPE_RANGED",1,2,2 end
        if item==bar then return bar,"Trade Goods","Metal","",1,7,7 end
        return ammo,"Projectile","Arrow","",1,6,2
    end
    local function info() return "Rough Arrow",GetMerchantItemLink(),1,1,1,"Projectile","Arrow",200 end
    GetItemInfoInstant, C_Item.GetItemInfoInstant = instant, instant
    GetItemInfo, C_Item.GetItemInfo = info, info
    C_Item.GetItemCount = function() return state.units end
    C_Container.GetContainerNumFreeSlots = function(bag) return bag==1 and slots or 0, bag==1 and 1 or 0 end
    C_Container.GetContainerNumSlots = function(bag) return bag==1 and 3 or bag==0 and 1 or 0 end
    C_Container.GetContainerItemInfo = function(bag,slot)
        if bag==0 and slot==1 then return {itemID=bar,stackCount=20,quality=2} end
        if bag==1 and slot>slots then return {itemID=2515,stackCount=200,quality=1} end
    end
    C_Container.GetContainerItemID = function(bag,slot)
        local row=C_Container.GetContainerItemInfo(bag,slot)
        return row and row.itemID
    end
    if api=="legacy" then
        C_MerchantFrame = nil
        GetMerchantItemInfo = function() return "Rough Arrow",1,500,state.bundle,-1,true,true,false end
    else
        GetMerchantItemInfo = nil
        C_MerchantFrame = {GetItemInfo=function()
            return {name="Rough Arrow",price=500,stackCount=state.bundle,numAvailable=-1,hasExtendedCost=false}
        end}
    end

    -- Only this synthetic game endpoint changes the simulated purse and ammo.
    LTTGamePurchase = function(index,qty)
        state.calls = state.calls+1
        assert(index==1 and state.open)
        qty = qty or state.bundle
        state.units = state.units+qty
        state.cash = state.cash-500*qty/state.bundle
    end
    if ddt then
        local p = ddt.db.profile
        p.itemModes.ammo = guarded and "both" or "ah"
        p.minPrice, p.blockingConfirmations = 100,true
        ddt.Log.SetEnabled(true)
        assert(ddt.Merchant.Status(_G).gameStillCallsOurs,"purchase guard missing at login")
        p.alert.chat = slots~=0
        state.recap = p.alert.chat
    end
    if cv then
        ClosestVendorCharDB.cfg.ammoBuyEnabled = bundle==200
        ClosestVendorCharDB.cfg.ammoBuyPrompt = true
        ctx.eq(cv.Adapter.ammoSpace(ammo,"arrow"),slots*200)
    end
    local buy = BuyMerchantItem
    BuyMerchantItem = function(...)
        state.requests = state.requests+1
        return buy(...)
    end
    if LTTObserved.KeepThat then
        local p = LTTObserved.KeepThat.addon.db.profile
        p.endgame = true
        p.toastPosition = {point="CENTER",x=37,y=-54}
        ctx.eq(KeepThat_ShouldKeep(bar),true,"protected stack")
    end
    ctx.fire("MERCHANT_SHOW")
    return state
end

local function outcome(ctx,state,calls,units,cash)
    ctx.eq(state.calls,calls,"game purchase callbacks")
    ctx.eq(state.units,units,"ammo received")
    ctx.eq(state.cash,cash,"purse after purchase")
    ctx.eq(#ctx.sent(),0)
    local ddt, kt = LTTObserved.DontDoThat,LTTObserved.KeepThat
    if ddt then ctx.eq(ddt.Prompt.AlertSettings().alertChat,state.recap,"recap unchanged") end
    if kt then
        ctx.same(kt.addon.db.profile.toastPosition,{point="CENTER",x=37,y=-54})
        ctx.eq(KeepThat_ShouldKeep(bar),true)
    end
    for _,line in ipairs(ctx.said()) do
        assert(not line:find("Bought 600",1,true),"unverified receipt")
    end
end

return {open=merchant, outcome=outcome}
