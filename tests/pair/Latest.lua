-- Carries the library build under development. It loads before other addons, so they use it.
local name,ns=...
local lib,minor=LibStub("LibThatThat-1.0")
-- Before.lua kept what was there. The same function afterwards means that our copy did not load.
local ours=ns.before~=lib.NewWindow
LTTLatest={build=ns.build,minor=ns.minor,ours=ours,copy=ns.copyOf(lib),newWindow=lib.NewWindow}
local f=CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent",function()
    local live,number=LibStub("LibThatThat-1.0")
    if ours and live.NewWindow==LTTLatest.newWindow then
        print(("LibThatThat test build %s is live (minor %d)."):format(ns.build,ns.minor))
    else
        print(("LibThatThat test build %s is NOT live. Another addon loaded minor %d."):format(ns.build,number))
    end
end)
