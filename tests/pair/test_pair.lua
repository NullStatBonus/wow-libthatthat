-- Plays plans/ltt-pair.yaml the way a player does, on a simulated client.
local ct=...

local want={["shift.draws"]="1 down, 1 up"}
-- Walk the whole plan once. Judge every check when its card would.
local function walk(ctx,judge)
    local prior=LTTPrior
    local function read(key)
        local found
        for _,line in ipairs(ctx.reports()) do
            found=line:match("^%[LTTPrior%] "..key:gsub("%.","%%.").."=(.*)$") or found
        end
        judge(key,found or "no result")
    end
    -- A planted bug can break later steps too. Keep going, as a player's run does.
    local function try(run) local ok,result=pcall(run); return ok and result or not ok and tostring(result) end
    local function entry(id) judge(id,try(prior.entries[id])) end
    -- Another addon already watches Shift, so the library hears the key before the plan does.
    local other=CreateFrame("GameTooltip","LTTOtherTooltip",UIParent,"GameTooltipTemplate")
    assert(LibStub("LibThatThat-1.0").ItemTooltips.AttachWithShift(other,function() end))
    ctx.run("start",{plan="LibThatThat upgrade pair",addon="LTTPrior"})
    ctx.advance(3)
    entry("build")
    for _,case in ipairs(prior.cases) do
        prior.entries.login(case.id)
        read("upgrading."..case.id)
    end
    prior.entries.login("window")
    read("upgrading.window")
    entry("older")
    -- A player can only click what the cursor reaches.
    local function press(view)
        local button=view.button
        -- The client puts scrolled content at the top left. The simulator leaves it without a place.
        view.body:SetPoint("TOPLEFT",view.scroll)
        ctx.moveCursor(button)
        if GetMouseFoci()[1]~=button then error("the button is not under the cursor") end
        ctx.fire("GLOBAL_MOUSE_DOWN","LeftButton")
        ctx.click(button)
    end
    try(function() press(prior.older) end)
    read("older.click")
    for _,case in ipairs(prior.cases) do
        prior.entries.following(case.id)
        ctx.advance(1)
        read("following."..case.id)
    end
    entry("front")
    try(function() press(prior.back) end)
    ctx.advance(.1)
    read("front.click")
    entry("escape")
    -- The window hears the key first. It must leave it to the question on top.
    for _,part in ipairs({"window","question","window"}) do
        try(function() if prior.escape[part]:IsVisible() then ctx.key(prior.escape[part],"ESCAPE") end end)
        ctx.advance(.1)
    end
    read("escape.order")
    entry("shift")
    ctx.advance(1)
    ctx.modifier("shift",true);ctx.advance(1)
    ctx.modifier("shift",false);ctx.advance(1)
    read("shift.draws")
    entry("side")
end

ct.test("pair/plan older UI survives the upgrade and both copies act as one",function(ctx)
    -- CheckThat 1.5.0 reports taint on Forever for an empty addon. Later versions do not.
    local clean=pcall(ctx.assertClean)
    walk(ctx,function(key,value)
        local case=key:match("^upgrading%.(%w+)$")
        local promised=true
        for _,found in ipairs(LTTPrior.cases) do
            if found.id==case then promised=LTTPrior.expected>=found.from end
        end
        ctx.eq(value,want[key] or promised and "ok" or "before 19",key)
    end)
    ctx.assertClean({allowTaint=not clean})
    ctx.reload()
    ctx.ok(LTTLatest.ours and LibStub("LibThatThat-1.0").NewWindow==LTTLatest.newWindow,"the test build is live again")
    ctx.run("end",{addon="LTTPrior"})
    local _,minor=LibStub("LibThatThat-1.0")
    for id,run in pairs(LTTPrior.entries) do ctx.eq(run("look"),"start the plan first",id) end
    ctx.advance(1)
    ctx.eq(select(2,LibStub("LibThatThat-1.0")),minor,"an entry outside a run loaded a library")
end)

-- The build carries one planted bug. Its check must fail, and for the right reason.
ct.test("pair/fault the planted bug fails its check",function(ctx)
    local key,text=ctx.ns.fault,ctx.ns.symptom
    if key=="" then return end
    local got
    walk(ctx,function(id,value) if id==key then got=value end end)
    ctx.ok(got and got~=(want[key] or "ok") and got:find(text,1,true),key..": wanted "..text..", got "..tostring(got))
end)

-- Installed without LTTPrior, the test build serves every other addon and says so.
ct.test("pair/alone the test build is live and names itself",function(ctx)
    if LTTPrior then return end
    ctx.eq(LibStub("LibThatThat-1.0").NewWindow,LTTLatest.newWindow)
    local said=table.concat(ctx.said(),"\n")
    ctx.ok(said:find("test build "..ctx.ns.build.." is live (minor "..ctx.ns.minor..")",1,true),said)
    local v=assert(LibStub("LibThatThat-1.0").NewWindow({title="A",render=function() return 40 end}))
    v.Open()
    ctx.ok(v.frame:IsVisible())
end)
