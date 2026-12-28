-- The check must find each planted fault. Several files, so that none runs long.
local ct=...
local COMMANDS={
    {"silent status","says nothing"},
    {"debug reply","says \"Recording.\""},
    {"debug off reply","says \"Off.\""},
    {"no report","opens no report window"},
    {"report closes","cannot open the report"},
    {"report title","has the report title \"Fixture log\""},
    {"report line","has the report line \"Copy it.\""},
    {"empty report","has an empty report"},
    {"no report button","cannot press Show debug report"},
    {"no clear button","cannot press Clear recording"},
    {"no question","asks no question"},
    {"question title","asks \"Clear?\""},
    {"no summary","does not say what goes away"},
    {"long question","explains it in 3 sentences"},
    {"question button","has the clear button \"Clear\""},
    {"cancel button","has no Cancel button"},
    {"disabled button","log clear cannot press Clear recording"},
    {"clears on cancel","answers after Cancel"},
    {"silent clear","does not answer only \"Recording cleared.\""},
    {"clear reply","does not answer only \"Recording cleared.\""},
    {"vague question","has the vague button \"Accept\""},
    {"vague button","has the vague button \"Yes\""},
    {"empty style","Window Fixture debug report does not follow the theme"},
    {"own color","CopyWindow has a color of its own"},
    {"unthemed question","Confirmation does not follow the theme"},
    {"no theme","SettingsWindow Fixture does not follow the theme"},
    {"other cancel","has \"Back\" and not Cancel"},
    {"set says more","/fixture set size 100 says \"size = 100\" and 1 more lines"}
}
local function commands(ctx,fault)
    ctx.advance(1)
    local addon,list=ctx.ns.commandFixture(ctx,fault),{}
    ctx.ns.commands(ctx,addon,function(where,why) list[#list+1]=where.." "..why end)
    return list
end
for _,f in ipairs(COMMANDS) do ct.test("standard/finds "..f[1],function(ctx)
    local list=commands(ctx,f[1])
    for _,t in ipairs(list) do if t:find(f[2],1,true) then return end end
    error(f[1].." not found: "..table.concat(list," ; "),0)
end) end
