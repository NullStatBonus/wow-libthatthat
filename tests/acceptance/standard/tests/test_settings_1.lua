-- The check must find each planted fault, and nothing in an addon that follows the standard. Several files, so that none runs long.
local ct=...
local FAULTS={
    {"missing page","has the sidebar"},
    {"extra page","has the sidebar"},
    {"page cannot load","Other could not load"},
    {"tab cannot load","Appearance > Tracker could not load"},
    {"theme breaks a tab","Appearance > Tracker could not load in the theme"},
    {"no Theme tab","does not start with Theme"},
    {"Sound not last","Sound is not the last tab"},
    {"no CLI tab","has the tabs About and not About, CLI"},
    {"wrong group","has the sidebar"},
    {"window size","is 900 x 600 or sets its own size"},
    {"layout","another formLayout"},
    {"no icon","has no icon"},
    {"no page line","Home has no page line"},
    {"two sentences","page line has 2 sentences"},
    {"long page line","page line has 1"},
    {"switch","is a switch"},
    {"no number box","slider \"Wait\" has no number box"},
    {"hidden slider","slider \"Wait\" has no number box"},
    {"unit in title","has its unit in the title"},
    {"long help","help of \"Turn it on\" has 2 sentences"},
    {"long text","a text of 3 sentences"},
    {"own line","sets its own line"},
    {"title again","repeats the page title"}
}
local function run(ctx,fault)
    UIParent:SetSize(1920,1080)
    ctx.advance(1)
    local addon,list=ctx.ns.fixture(ctx,fault),{}
    ctx.advance(1)
    ctx.ns.standard(ctx,addon,function(where,why) list[#list+1]=where.." "..why end)
    return list
end
ct.test("standard/no difference in an addon that follows it",function(ctx)
    local list=run(ctx)
    if #list>0 then error(table.concat(list,"\n"),0) end
end)
for _,f in ipairs(FAULTS) do ct.test("standard/finds "..f[1],function(ctx)
    local list=run(ctx,f[1])
    for _,t in ipairs(list) do if t:find(f[2],1,true) then return end end
    error(f[1].." not found: "..table.concat(list," ; "),0)
end) end
