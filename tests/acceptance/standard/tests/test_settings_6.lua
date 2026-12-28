-- The check must find each planted fault. Several files, so that none runs long.
local ct=...
local FAULTS={
    {"no Appearance page","has no Appearance page"},
    {"Debug not last","Debug is not the last tab"},
    {"group order","out of order"},
    {"no shared notices","does not send shared notices"},
    {"notices without icon","registers its notices without its icon"},
    {"notices with another icon","registers its notices with another icon"},
    {"no shared theme","does not join the shared theme"},
    {"no window","no settings window"},
    {"box for data","only supplies data but has a check box"},
    {"topic help not listed","without topic help"},
    {"start color","the background has its own color"},
    {"line breaks only","an empty text"},
    {"look row on Home","has the look row \"Size\" outside a look block"},
    {"toast in a choice","says toast and not notice: Small toasts"},
    {"toast box","says toast and not notice: Toast"},
    {"padded control","an own row starts 16 above"},
    {"padded form","an own row starts 16 above"},
    {"box hidden by its row","has no Notices section"},
    {"no Home page","does not start with the Home page"},
    {"Theme tab without rows","does not show \"Size\""},
    {"About tabs not listed","needs the tabs About and CLI"}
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
