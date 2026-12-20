local name,ns=...
function ns.Initialize()
    local lib,why=ns.LTTProvider(17,"NewTracker")
    if not lib then print(name,ns.L.Unavailable,why);return false end
    ns.tracker=assert(lib.NewTracker(UIParent,{search=false,items=function()
        return {{id="linen",title=ns.L["Linen cloth"]}}
    end,select=function()print(name,ns.L["Linen cloth"])end}))
    ns.tracker.frame:SetPoint("CENTER")
    return true
end
function ns.Start()
    ns.tracker.frame:Show()
    assert(ns.tracker.Refresh(240,120))
end
function ns.Stop() ns.tracker.frame:Hide() end
