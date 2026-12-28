-- The check must find each planted fault. Several files, so that none runs long.
local ct=...
local FAULTS={
    {"line again","repeats the page line"},
    {"no notices section","has no Notices section"},
    {"sound on Home","has the sound setting"},
    {"indent","starts 16 from the edge"},
    {"short row","shorter than what it shows"},
    {"wrong style help","style Toast has other help"},
    {"inner gap","gap of 16 and not 8"},
    {"inner indent","rows inside a row start at 218"},
    {"own look rows","Background opacity is out of order"},
    {"wrong step","in steps of 10"},
    {"wrong limit","Size goes from 50"},
    {"old row name","old name \"Scale\""},
    {"old button name","old button name \"Preview\""},
    {"sample below","Show sample is below"},
    {"button order","Move is at the wrong place in the buttons"},
    {"example","Example is not directly above"},
    {"sound words","has no sound picker"},
    {"report words","has no \"Show debug report\""},
    {"about words","has no \"Compare the included"},
    {"status word","has the status \"Working\""},
    {"enable name","has no \"Enable Other\" below"},
    {"no status","does not start with its status"},
    {"start size","scale is 1.5"}
}
local function run(ctx,fault)
    UIParent:SetSize(1920,1080)
    ctx.advance(1)
    local addon,list=ctx.ns.fixture(ctx,fault),{}
    ctx.advance(1)
    ctx.ns.standard(ctx,addon,function(where,why) list[#list+1]=where.." "..why end)
    return list
end
for _,f in ipairs(FAULTS) do ct.test("standard/finds "..f[1],function(ctx)
    local list=run(ctx,f[1])
    for _,t in ipairs(list) do if t:find(f[2],1,true) then return end end
    error(f[1].." not found: "..table.concat(list," ; "),0)
end) end
