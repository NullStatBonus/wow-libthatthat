-- The check must find each planted fault. Several files, so that none runs long.
local ct=...
local FAULTS={
    {"hidden look block","does not use NewLookSettings"},
    {"no sample","has no Show sample"},
    {"row twice","Size is out of order"},
    {"other direction","Stack direction has the choices"},
    {"own Theme tab","was not made by SettingsTab for this addon"},
    {"not in Integrations","has the sidebar"},
    {"no topic help","has no \"Find the right command\""},
    {"unthemed window","does not change with the theme"},
    {"blank text","an empty text"},
    {"sounds word","has the sound setting"},
    {"late start","an own row starts 16 above"},
    {"form gap","gap of 20 and not 8 between forms"},
    {"row kind","Size is a check"},
    {"no unit","Size has no unit %"},
    {"look on Notices","Appearance > Notices has the look of an own surface"},
    {"no Sound tab","has no Sound tab"},
    {"no forms","is not built with LTT forms"},
    {"form layout","a form with its own layout"},
    {"no period","does not end with a period"},
    {"toast page line","says toast and not notice"},
    {"about heading","starts with \"Fixture 1.0\""},
    {"page id","has the id extras"},
    {"no Advanced page","has no Advanced page"}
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
