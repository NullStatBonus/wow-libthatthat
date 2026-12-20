local ct=...
local route="__ROUTE__"
local previous=route:match("(.+)_%w+$")
local rollback=route:find("_%w+_")
local codec={}
assert(loadfile([=[__CODEC__]=]))("QR",codec)
local function path(name)return [=[__ROOT__/]=]..name.."-"..ct.client..".json" end
local options={checkThat="missing"}
if previous then
    local f=assert(io.open(path(previous),"r"))
    options.savedVariables={TrailKitDB=assert(codec.Json.Decode(f:read("*a")))}
    f:close()
end
ct.test("cold start "..route,options,function(ctx)
    local ns=ctx.ns
    ctx.ok(ns.enabled)
    ctx.slash("/trailkit")
    ctx.eq(ns.window.id,"home")
    local db=ns.db
    if not previous then
        ctx.click(ns.form.rows[1].labelButton)
        db.profile.future={zero=0,flag=false}
        db.sv.profileKeys["Another - Realm"]="Default"
        db:SetProfile("Camping")
        db.profile.extra=route
    end
    local function verify(active)
        ctx.eq(active:GetCurrentProfile(),"Camping")
        ctx.eq(active.sv.profileKeys[active.keys.char],"Camping")
        ctx.eq(active.sv.profileKeys["Another - Realm"],"Default")
        ctx.eq(active.profile.extra,route:match("^%w+"))
        ctx.eq(active.sv.profiles.Default.greet,true)
        ctx.same(active.sv.profiles.Default.future,{zero=0,flag=false})
    end
    verify(db)
    if rollback then ctx.eq(db.profile.visited,route:match("_(%w+)_"))
    elseif previous then db.profile.visited=route:match("_(%w+)$") end
    ctx.ok(ns.window.Select("profiles"))
    local p=ns.window.profiles
    ctx.click(p.reset.buttons[1])
    ctx.click(p.question.cancel)
    ctx.ok(not GetCurrentKeyBoardFocus())
    local function checkSubscription(live)
        local refresh,calls=live.window.Refresh,0
        live.window.Refresh=function()calls=calls+1;return refresh()end
        live.db:SetProfile("Default")
        ctx.eq(calls,1)
        live.db:SetProfile("Camping")
        ctx.eq(calls,2)
        live.window.Refresh=refresh
        verify(live.db)
    end
    checkSubscription(ns)
    ctx.reload()
    verify(ctx.ns.db)
    ctx.slash("/trailkit")
    checkSubscription(ctx.ns)
    local f=assert(io.open(path(route),"w"))
    assert(f:write(assert(codec.Json.Encode(ctx.ns.db.sv))))
    assert(f:close())
end)
