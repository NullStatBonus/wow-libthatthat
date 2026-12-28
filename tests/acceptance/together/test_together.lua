local ct=...

local function live(ctx)
    local lib,minor=LibStub("LibThatThat-1.0")
    ctx.ok(LTTLatest and LTTLatest.ours and lib.NewWindow==LTTLatest.newWindow,"the test build is live")
    ctx.eq(minor,LTTLatest.minor,"no addon replaced it")
    return lib
end

ct.test("every addon loads with the test build",function(ctx)
    ctx.fire("PLAYER_LOGIN")
    live(ctx)
    for _,addon in ipairs(ctx.ns.addons) do
        ctx.ok(C_AddOns.IsAddOnLoaded(addon.name),addon.name.." is loaded")
    end
end)

-- What a new visible frame says that its command opened something.
local function shown()
    local all={}
    local function walk(f,depth)
        for _,child in ipairs({f:GetChildren()}) do
            if child:IsVisible() and (child:GetWidth() or 0)>150 and (child:GetHeight() or 0)>80 then
                all[child]=true
                if depth<3 then walk(child,depth+1) end
            end
        end
    end
    walk(UIParent,1)
    return all
end

ct.test("every addon opens its window next to the others",function(ctx)
    live(ctx)
    for _,addon in ipairs(ctx.ns.addons) do
        local before=shown()
        ctx.slash(addon.open)
        ctx.advance(.5)
        local new
        for f in pairs(shown()) do new=new or not before[f] end
        ctx.ok(new,addon.name.." opens with "..addon.open)
    end
end)

ct.test("everything still works after a reload and in combat",function(ctx)
    for _=1,2 do
        ctx.reload()
        live(ctx)
        for _,addon in ipairs(ctx.ns.addons) do ctx.slash(addon.open);ctx.advance(.2) end
    end
    ctx.fire("PLAYER_REGEN_DISABLED")
    ctx.advance(1)
    ctx.fire("PLAYER_REGEN_ENABLED")
    ctx.advance(1)
    -- An addon can replace a game function on purpose. A second run without that addon checks the others.
    local replaces
    for _,addon in ipairs(ctx.ns.addons) do replaces=replaces or addon.replaces end
    ctx.assertClean({allowTaint=replaces})
end)

ct.test("a shared notice reaches every listener",function(ctx)
    local lib=live(ctx)
    local heard=0
    local spy=assert(lib.ObserveNotices("TogetherSpy",function(event) if event=="shown" then heard=heard+1 end end))
    local source=assert(lib.RegisterNotices("TogetherTest",{title="Together",saved={}}))
    ctx.eq((source.Send({type="t",title="hello",category="loot"})),true)
    ctx.advance(.5)
    ctx.eq(heard,1)
    source.Release();spy.Release()
end)
