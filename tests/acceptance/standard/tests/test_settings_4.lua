-- The check must find each planted fault. Several files, so that none runs long.
local ct=...
local FAULTS={
    {"empty tab","Appearance > Tracker shows nothing"},
    {"no sound picker","has no sound picker"},
    {"two forms","2 separate forms"},
    {"wide form","rows are 690 wide"},
    {"low form","the first row is at 172"},
    {"shifted form","rows start at 216"},
    {"hidden report button","has no \"Show debug report\""},
    {"topic words","has another text below"},
    {"status as text","does not start with its status"},
    {"row before enable","has no \"Enable Other\" below"},
    {"blank profiles","Profiles shows nothing"},
    {"wide About","About > About rows are 690 wide"},
    {"blank page","Home shows nothing"},
    {"sidebar heading","has the sidebar"},
    {"no profile","does not show the profile"},
    {"theme cannot change","cannot change to Frostguard"},
    {"sound not listed","plays a sound, but addons.json has no \"sound\""},
    {"notices not listed","addons.json says that it does not"},
    {"report not listed","says that it has no report"},
    {"start notice","notice opacity is 0.5"},
    {"no minimap box","has no \"Show the minimap button\""},
    {"box elsewhere","has no Notices section"},
    {"box without a name","has no Notices section"}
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
