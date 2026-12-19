local ct = ...
local auction = require("auction")
for _,change in ipairs({"mark","profile"}) do
    ct.test("REPRO ST #102: protection changed after sweep via "..change,
        {checkThat="missing",failOnError=true},function(ctx) auction(ctx,change) end)
end
