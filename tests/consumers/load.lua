-- Appended to the test-only manifest. Capture the actual order and create
-- an instance before a later embed can upgrade the LibStub table.
local name,ns=...
LTTLoadTrace=LTTLoadTrace or {}
local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
local host={name=name,ns=ns,minor=minor,lib=lib,value=100,writes=0}
LTTLoadTrace[#LTTLoadTrace+1]=host
host.row=assert(ns.Libraries.Call("NewFieldRow",UIParent,{
    kind="range",title="Scale",min=50,max=200,get=function()return host.value end,
    set=function(n)host.value=n;host.writes=host.writes+1 end
}))
host.row.Layout(320)
