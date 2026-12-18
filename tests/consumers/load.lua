-- Appended to the test-only manifest. Capture the actual order and create
-- an instance before a later embed can upgrade the LibStub table.
local name,ns=...
LTTLoadTrace=LTTLoadTrace or {}
local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
local host={name=name,ns=ns,minor=minor,lib=lib,value=100,writes=0}
LTTLoadTrace[#LTTLoadTrace+1]=host
if name=="ClosestVendor" then
    LTTVendorCommands,LTTVendorStatus=ns.Commands,ns.Status
    host.call=function(method,...)return lib[method](...)end
    host.report=function()return lib.VersionReport(ns.LibThatThatPins)end
else
    host.call=ns.Libraries.Call
    host.report=ns.Libraries.Report
end
host.row=assert(host.call("NewFieldRow",UIParent,{
    kind="range",title="Scale",min=50,max=200,get=function()return host.value end,
    set=function(n)host.value=n;host.writes=host.writes+1 end
}))
host.row.Layout(320)

-- Build before any later embed runs. Keep the same objects for the post-load checks.
local panel=CreateFrame("Frame",nil,UIParent)
panel:SetSize(520,340)
host.settings=assert(host.call("NewSettings",panel,520,{
    {id="home",title="Home",scope="Account"},{id="about",title="About",scope="Account"}}))
host.settings.Select("about")
host.color={0,0,0}
host.picker=assert(host.call("NewFieldRow",UIParent,{
    kind="color",title="Tint",get=function()return host.color end,
    set=function(v)host.color=v end,pick=function(_,accept)host.accept=accept;return true end}))
host.picker.Layout(320)
host.picker.control:Click()
host.choice="a"
host.menu=assert(host.call("NewFieldRow",UIParent,{
    kind="choice",title="Choice",choices={{id="a",title="First"},{id="b",title="Second"}},
    get=function()return host.choice end,set=function(v)host.choice=v end}))
host.menu.Layout(320)
if minor>=7 then
    host.scroll=assert(host.call("NewScrollArea",UIParent))
    host.scroll.Refresh(240,100,500,123)
    host.drawer=assert(host.call("NewDrawer",UIParent,{back="Back",render=function()return 1000 end}))
end
