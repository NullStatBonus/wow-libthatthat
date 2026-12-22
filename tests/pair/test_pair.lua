-- Plays plans/ltt-pair.yaml the way a player does, on a simulated client.
local ct=...

local function last(ctx,key)
    local found
    for _,line in ipairs(ctx.reports()) do
        found=line:match("^%[LTTPairOld%] "..key:gsub("%.","%%.").."=(.*)$") or found
    end
    return found
end
-- Walk the whole plan once. Judge every check when its card would.
local function walk(ctx,judge)
    local function read(key) judge(key,last(ctx,key) or "no result") end
    local function entry(id) judge(id,ctx.entry(id)) end
    ctx.run("start",{plan="LibThatThat upgrade pair"})
    entry("build");entry("before");entry("upgrade")
    pcall(ctx.click,ctx.ns.olderButton)
    read("older.click")
    for _,stage in ipairs({"candidate","following"}) do
        for _,case in ipairs(ctx.ns.cases) do
            ctx.entry(stage,case.id)
            ctx.advance(3)
            read(stage.."."..case.id)
        end
    end
    entry("escape")
    local open=ctx.ns.escape
    -- The window hears the key first. It must leave it to the question on top.
    for _,frame in ipairs({open.window,open.question,open.window}) do
        if frame:IsVisible() then ctx.key(frame,"ESCAPE") end
    end
    read("escape.first")
    entry("shift")
    ctx.modifier("shift",true);ctx.advance(.1)
    ctx.modifier("shift",false);ctx.advance(1)
    read("shift.draws")
    entry("side");entry("close")
    ctx.reload()
    read("fresh")
    ctx.assertClean({allowTaint=true}) -- CheckThat 1.5.0 reports taint on Forever for an empty addon
    judge("clean",#ctx.ns.copies==1 and "ok")
    ctx.run("end")
end
local want={["older.click"]="2",["escape.first"]="question",["shift.draws"]="2"}

ct.test("pair/plan older UI survives the upgrade and both copies act as one",function(ctx)
    walk(ctx,function(key,value) ctx.eq(value,want[key] or "ok",key) end)
end)

-- The build carries one planted bug. Its check must fail, and for the right reason.
ct.test("pair/fault the planted bug fails its check",function(ctx)
    local key,text=ctx.ns.fault,ctx.ns.symptom
    if key=="" then return end
    local got
    walk(ctx,function(id,value) if id==key then got=value end end)
    ctx.ok(got and got~=(want[key] or "ok") and got:find(text,1,true),key..": wanted "..text..", got "..tostring(got))
end)
