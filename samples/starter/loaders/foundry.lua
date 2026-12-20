local name,ns=...
local f=rawget(_G,"Foundry_1_0")
local ok,events,lifecycle=pcall(function()
    assert(f.API_VERSION>=7)
    return f:RequireModule("Events",2),f:RequireModule("Lifecycle",4)
end)
if not ok or type(events)~="table" or type(events.New)~="function"
        or type(lifecycle)~="table" or type(lifecycle.New)~="function" then
    print(name,ns.L.Unavailable,"Foundry")
    return
end
local life=lifecycle:New(ns,name)
if not life then return end
local initialized,loggedIn,controller
function ns.Enable()
    if ns.enabled or not initialized or not loggedIn then return end
    if ns.events then
        controller=events:New(name)
        for event,handler in pairs(ns.events) do
            controller:Register(event,handler)
            if not controller:IsRegistered(event) then
                controller:Destroy()
                print(name,ns.L.Unavailable,event)
                return
            end
        end
    end
    ns.enabled=true
    ns.Start()
end
function ns.Disable()
    if not ns.enabled then return end
    ns.enabled=false
    if controller then controller:Destroy();controller=nil end
    ns.Stop()
end
life:OnAddonLoaded(function() initialized=ns.Initialize();ns.Enable() end)
life:OnLogin(function() loggedIn=true;ns.Enable() end)
life:OnLogout(ns.Disable)
