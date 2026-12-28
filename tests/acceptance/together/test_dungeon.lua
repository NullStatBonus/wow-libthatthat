-- Every addon works in a dungeon, where the game hides who a creature is.
local ct=...
local PLATES={{name="Trogg",guid="Creature-0-4372-0-55-1234-0000A1B2C3"},{name="Shaman",guid="Creature-0-4372-0-55-1235-0000A1B2C4"}}
-- Only Blizzard's own code asks for these two. Nobody has read them in the game, so this is an assumption.
local function assume(ctx)
    if select(4,GetBuildInfo())>=16000 then ctx.state({adventureJournal={canBeShown=false},petJournal={}}) end
end
ct.test("no addon fails near creatures in a dungeon",function(ctx)
    assume(ctx)
    ctx.character({instance={name="Cave",type="party"},nameplates=PLATES})
    ctx.advance(6)
    local list={}
    local function fire(event,...)
        local ok,why=pcall(ctx.fire,event,...)
        if not ok then list[#list+1]=event.." "..tostring((...)or "")..": "..tostring(why) end
    end
    fire("PLAYER_ENTERING_WORLD",false,false)
    for i=1,#PLATES do fire("NAME_PLATE_UNIT_ADDED","nameplate"..i) end
    fire("PLAYER_TARGET_CHANGED")
    fire("UPDATE_MOUSEOVER_UNIT")
    fire("PLAYER_REGEN_DISABLED")
    fire("UNIT_THREAT_LIST_UPDATE","nameplate1")
    fire("PLAYER_REGEN_ENABLED")
    for i=1,#PLATES do fire("NAME_PLATE_UNIT_REMOVED","nameplate"..i) end
    ctx.advance(6)
    if #list>0 then error(table.concat(list,"\n"),0) end
end)
ct.test("the simulator hides who a creature is in a dungeon",function(ctx)
    if select(4,GetBuildInfo())<16000 then return end
    assume(ctx)
    ctx.character({instance={name="Cave",type="party"},nameplates=PLATES})
    assert(issecretvalue(UnitGUID("nameplate1")),"UnitGUID is readable, so the test above proves nothing")
end)
