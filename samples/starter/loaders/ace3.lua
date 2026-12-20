local name,ns=...
local ace=LibStub("AceAddon-3.0",true)
local events=ns.events and LibStub("AceEvent-3.0",true)
if not ace or not ace.NewAddon or (ns.events and (not events or not events.RegisterEvent)) then
    print(name,ns.L.Unavailable,"Ace3")
    return
end
local addon=ace:NewAddon(name)
function addon:OnInitialize() self.ready=ns.Initialize() end
function addon:OnEnable()
    if ns.enabled or not self.ready then return end
    for event,handler in pairs(ns.events or {}) do events.RegisterEvent(self,event,handler) end
    ns.enabled=true
    ns.Start()
end
function addon:OnDisable()
    if not ns.enabled then return end
    ns.enabled=false
    for event in pairs(ns.events or {}) do events.UnregisterEvent(self,event) end
    ns.Stop()
end
function ns.Enable() addon:Enable() end
function ns.Disable() addon:Disable() end
