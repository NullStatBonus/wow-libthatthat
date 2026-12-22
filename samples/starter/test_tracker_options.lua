local ct=...
local watch=require("ltt_options").watch

-- A misspelled option does nothing in game. Build each screen here to catch it.
ct.test("every LibThatThat option is spelled correctly",function(ctx)
    local ns=ctx.ns
    local unknown=watch(LibStub("LibThatThat-1.0"))
    ns.Disable()
    ns.Initialize()
    ns.Enable()
    ctx.eq(table.concat(unknown,"\n"),"")
end)
