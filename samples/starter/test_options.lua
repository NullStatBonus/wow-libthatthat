local ct=...
local watch=require("ltt_options").watch
local command="/"..("__ADDON__"):lower()

-- A misspelled option does nothing in game. Open each screen here to catch it.
ct.test("every LibThatThat option is spelled correctly",function(ctx)
    local unknown=watch(LibStub("LibThatThat-1.0"))
    for _,page in ipairs({"home","profiles","about"}) do ctx.slash(command.." settings "..page) end
    ctx.ok(ctx.ns.form,"the home page did not open")
    ctx.eq(table.concat(unknown,"\n"),"")
end)
