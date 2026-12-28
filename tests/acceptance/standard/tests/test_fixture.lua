-- The check must find each planted fault, and nothing in an addon that follows the standard.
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
    {"window size","is 900 x 600"},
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
    {"title again","repeats the page title"},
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
    {"wrong limit","Size goes from 25"},
    {"old row name","old name \"Scale\""},
    {"old button name","old button name \"Preview\""},
    {"sample below","Show sample is below"},
    {"button order","Move is at the wrong place"},
    {"example","Example is not directly above"},
    {"sound words","has no sound picker"},
    {"report words","has no \"Show debug report\""},
    {"about words","has no \"Compare the included"},
    {"status word","has the status \"Working\""},
    {"enable name","has no \"Enable Other\" below"},
    {"no status","does not start with its status"},
    {"start size","scale is 1.5"},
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
    {"row renamed","has the row \"Zoom\""},
    {"button renamed","has the button \"Relocate\""},
    {"no look block","does not use NewLookSettings"},
    {"buttons above","Size is below the buttons"},
    {"buttons in rows","Move is at the wrong place"},
    {"example last","Example is not directly above"},
    {"no Notices tab","needs Notices as its second tab"},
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
    {"sound not listed","addons.json has no \"sound\""},
    {"notices not listed","addons.json says that it does not"},
    {"report not listed","says that it has no report"},
    {"start notice","notice opacity is 0.5"},
    {"no minimap box","has no \"Show the minimap button\""},
    {"box elsewhere","has no Notices section"},
    {"box without a name","has no Notices section"},
    {"hidden look block","does not use NewLookSettings"},
    {"no sample","has no Show sample"},
    {"row twice","Size is out of order"},
    {"other direction","Stack direction has the choices"},
    {"own Theme tab","does not show \"Size\""},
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
    {"no Advanced page","has no Advanced page"},
    {"no Appearance page","has no Appearance page"},
    {"Debug not last","Debug is not the last tab"},
    {"group order","out of order"},
    {"no shared notices","does not send shared notices"},
    {"no shared theme","does not join the shared theme"},
    {"no window","no settings window"},
    {"box for data","only supplies data but has a check box"},
    {"topic help not listed","without topic help"},
    {"start color","the background has its own color"}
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

local COMMANDS={
    {"command text","says \"Open settings.\""},
    {"command order","is not in the order"},
    {"own command last","comes after the common commands"},
    {"no help command","has no /fixture help"},
    {"no chat title","does not start with [Fixture]"},
    {"no theme","does not take the theme"},
    {"short help","has no line \"/fixture status"},
    {"long help list","has 1 lines that the CLI tab does not have"},
    {"silent status","says nothing"},
    {"setting reply","says \"What?\""},
    {"debug reply","says \"Recording.\""},
    {"no report","opens no report window"},
    {"report title","has the title \"Fixture log\""},
    {"report line","has the line \"Copy it.\""},
    {"no question","asks nothing"},
    {"question title","has the title \"Clear?\""},
    {"long question","has a summary of 3 sentences"},
    {"question button","has the button \"Clear\""},
    {"silent clear","does not say \"Recording cleared.\""},
    {"unknown reply","says \"Try again.\""},
    {"no slash","\"extra\" is not a command"}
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
