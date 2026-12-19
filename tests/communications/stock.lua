local bar = 12360
return function(ns,items)
    C_Container.GetContainerNumSlots = function(bag) return bag==0 and 2 or 0 end
    C_Container.GetContainerItemID = function(bag,slot) if bag==0 then return items[slot] end end
    C_Container.GetContainerItemInfo = function(bag,slot)
        local id=C_Container.GetContainerItemID(bag,slot)
        if id then
            return {itemID=id,stackCount=id==bar and 20 or 1,isLocked=false,isBound=false,quality=id==bar and 2 or 0}
        end
    end
    local function info(id)
        return id==bar and "Arcanite Bar" or "Broken Tooth",nil,1,1,0,"","",20,"",1,100
    end
    GetItemInfo,C_Item.GetItemInfo = info,info
    ns.Adapter.ItemClass=function() return 7,0,"" end
    ns.Adapter.ItemInfo=function(id) return info(id),100 end
end
