local _,ns=...
-- A live controller keeps the functions it was built with. Keep them the same way.
function ns.copyOf(lib)
    local copy={}
    for k,v in pairs(lib) do copy[k]=v end
    copy.ItemTooltips={}
    for k,v in pairs(lib.ItemTooltips) do copy.ItemTooltips[k]=v end
    return copy
end
