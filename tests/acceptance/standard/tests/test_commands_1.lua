-- The check must find each planted fault, and nothing in an addon that follows the standard. Several files, so that none runs long.
local ct=...
local COMMANDS={
    {"long command text","needs one sentence of at most 60"},
    {"command text","says \"Open settings.\" and not \"Open a settings page.\""},
    {"command order","is not in the order of the standard"},
    {"own command last","comes after the common commands"},
    {"lost command","but addons.json lists"},
    {"no help command","does not have /fixture help"},
    {"no slash","\"extra\" does not start with /fixture"},
    {"command twice","has /fixture more twice"},
    {"no bare command","CLI does not start with /fixture"},
    {"topics first","comes after the topic help"},
    {"too many commands","More than 14 belong in topic help"},
    {"topics not listed","has topic help, but addons.json does not say so"},
    {"no command list","has no list of commands"},
    {"no chat title","does not start with [Fixture]"},
    {"settings elsewhere","does not open Home"},
    {"page does not open","does not open that page"},
    {"page reply","and not \"Unknown page. Pages: \""},
    {"short help","has the line \"/fixture get"},
    {"help form","has the line \"/fixture - Open the window.\""},
    {"long help list","Thanks for reading"},
    {"unknown reply","says \"Try again.\""},
    {"silent topic","does not help"},
    {"no demo","is an unknown command"},
    {"no key list","does not list the settings"},
    {"get form","has a line that is not key = value"},
    {"get reply","says \"100\" and not \"size = 100\""},
    {"set does nothing","/fixture set size 100 says \"nil\""},
    {"setting reply","says \"What?\""}
}
local function commands(ctx,fault)
    ctx.advance(1)
    local addon,list=ctx.ns.commandFixture(ctx,fault),{}
    ctx.ns.commands(ctx,addon,function(where,why) list[#list+1]=where.." "..why end)
    return list
end
ct.test("standard/no difference in commands that follow it",function(ctx)
    local list=commands(ctx)
    if #list>0 then error(table.concat(list,"\n"),0) end
end)
for _,f in ipairs(COMMANDS) do ct.test("standard/finds "..f[1],function(ctx)
    local list=commands(ctx,f[1])
    for _,t in ipairs(list) do if t:find(f[2],1,true) then return end end
    error(f[1].." not found: "..table.concat(list," ; "),0)
end) end
