-- The check must find each planted fault. Several files, so that none runs long.
local ct=...
local FAULTS={
    {"start theme","theme is black"},
    {"start surface","an own surface has scale 0.8"},
    {"hidden notices box","has no Notices section"},
    {"yes and no","is an on and off choice"},
    {"toast word","says toast and not notice"},
    {"minimap name","belongs on Home as"},
    {"empty row","an empty row"},
    {"high row","higher than what it shows"},
    {"wide row","ends at 886, past 806"},
    {"own slider","slider \"Speed\" has no number box"},
    {"look on Home","Home has the look of an own surface"},
    {"line in help","repeats the page line"},
    {"deep indent","starts 16 from the edge"},
    {"sound picker on Home","Home has sound settings"},
    {"inner narrow","rows inside a row end at 746"},
    {"small gap","gap of 11 and not 8"},
    {"row renamed","a look block has the row \"Zoom\""},
    {"button renamed","a look block has the button \"Relocate\""},
    {"no look block","does not use NewLookSettings"},
    {"buttons above","Size is below the buttons"},
    {"buttons in rows","Move is at the wrong place"},
    {"example last","Example is not directly above"},
    {"no Notices tab","needs Notices as its second tab"}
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
