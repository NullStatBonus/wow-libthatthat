local ct = ...
local commands = require("chat")
for _,provider in ipairs({1,2,3,4,5,"late"}) do
    local version = type(provider)=="number" and provider or nil
    ct.test("CheckThat API "..provider,{checkThat=version and {api=version} or provider,failOnError=true},function(ctx)
        if version then ctx.eq(CheckThat.API_VERSION,version,"active API") end
        commands(ctx)
    end)
end
