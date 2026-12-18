-- Each invocation receives one or two verified load lists in a new Lua process.
local hosts, lib = {}
for i = 1, #arg, 6 do
    local name, ns = arg[i], {}
    for j = i+1, i+5 do assert(loadfile(arg[j]))(name, ns) end
    local current, minor = LibStub:GetLibrary("LibThatThat-1.0")
    assert(minor == 11 and (not lib or current == lib))
    hosts[name], lib = ns, current
    dofile("tests/copy.lua")(lib)
    dofile("tests/presentation.lua")(lib, ns, name)
    local writes, paints = 0, 0
    local slot = setmetatable({}, {__newindex=function() writes=writes+1 end})
    local f = {bg={}, ink={}, character=slot, profile={toast=slot}, generation={},
        scale=1, parentScale=1, locked=false, combat=false}
    function f.bg:Hide() paints=paints+1 end
    function f.bg:Show() end
    function f.bg:SetAlpha() end
    function f.preview(id) f.session=id end
    function f.stop() end
    function f.anchor() return {point="TOP", relPoint="TOP", x=0, y=0} end
    function f.apply() end
    function f.finish() f.session=nil end
    if name == "Vendor" then assert(ns.paint(f, 0, 100))
    else assert(ns.paint(f, {bg=0, text=1})) end
    ns.bind(f, "toast")
    assert(f.cancel(assert(f.begin())) and writes == 0)
    assert(f.done(assert(f.begin())) and writes == 1 and paints == 1)
end
if hosts.Vendor and hosts.Warning then
    dofile("tests/surface.lua")(lib, hosts.Vendor, hosts.Warning)
    dofile("tests/move.lua")(lib, hosts.Vendor, hosts.Warning)
end
