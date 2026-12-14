dofile("vendor/LibStub.lua")
dofile("LibThatThat-1.0.lua")
local vendor, warning = {}, {}
assert(loadfile("samples/Vendor.lua"))("Vendor", vendor)
assert(loadfile("samples/Warning.lua"))("Warning", warning)
for _, name in ipairs({"surface", "move", "copy"}) do
    dofile("tests/"..name..".lua")(LibStub("LibThatThat-1.0"), vendor, warning)
    print(name.." passed")
end
dofile("tests/loading.lua")
dofile("tests/settings.lua")
dofile("tests/widgets.lua")
dofile("tests/charts.lua")
