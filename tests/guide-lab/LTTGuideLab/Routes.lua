-- The 15 scenarios. Each route starts where the player stands and looks: {yards ahead, yards to the right, title, kind}.
-- A point without a title is a bend.
local _,ns=...
ns.scenarios={
    {id="straight-100",name="Straight line 100 yards",
        look="Arrow points straight ahead with a forward spine; dotted walk line runs 100 yd.",
        points={{100,0,"Marker (100 yd ahead)"}}},
    {id="gentle-bends",name="Gentle bends",
        look="Arrow turns smoothly through soft curves without jumping; walk dots stay even.",
        points={{55,18},{115,-14},{175,12,"Bend finish"}}},
    {id="sharp-turn",name="Sharp turn",
        look="Arrow swings 90° right at the corner; route line bends crisply on minimap.",
        points={{65,0,"Sharp corner (turn right)"},{65,75,"Side street end"}}},
    {id="behind",name="Destination behind you",
        look="Hollow gold chevron with turn-around bar and \"Turn around\" text (no red error color).",
        points={{-85,0,"Rear post (behind you)"}}},
    {id="loop",name="Loop back to start",
        look="Closed path returns to your starting spot without overlapping stop labels.",
        points={{55,-25,"Loop stop 1"},{95,25,"Loop stop 2"},{40,55,"Loop stop 3"},{4,4,"Back at start"}}},
    {id="many-short",name="Many short stops",
        look="Numbered stop badges advance quickly every 20 yd and never crowd each other.",
        points={{20,4,"Stop 1 of 6"},{40,-5,"Stop 2 of 6"},{60,6,"Stop 3 of 6"},{80,-4,"Stop 4 of 6"},{100,5,"Stop 5 of 6"},{120,0,"Stop 6 of 6"}}},
    {id="long-1000",name="Long route over 1000 yards",
        look="A distance over 1000 yd stays easy to read; minimap shows edge pointer when far.",
        points={{500,60,"Midway ridge"},{1170,160,"Far overlook"}}},
    {id="walk-flight-walk",name="Walk then flight then walk",
        look="Walk legs use gold dots, flight leg uses blue dashes, and flight icons appear. You do not really fly: walk along the blue line.",
        points={{75,-15,"Practice Flight Master"},{170,-55,nil,"flight"},{255,-25,"Landing Roost","flight"},{330,35,"Final camp"}}},
    {id="very-close",name="Stop very close by",
        look="A stop 20 yd away stays readable. You arrive 15 yd before it.",
        points={{20,0,"Near post (20 yd)"}}},
    {id="arrive-now",name="Arrive now",
        look="Green check diamond and \"Arrived\" text appear; your own pin returns on WoW Forever.",
        points={{0,0,"Practice goal"}}},
    {id="other-zone",name="Destination in another zone",
        look="Arrow points toward the other zone; distance counts all yards across the border.",
        far="zone",title="Outpost (other zone)"},
    {id="other-continent",name="Destination on another continent",
        look="No direction or distance shown; your own pin stays untouched.",
        far="continent",title="Harbor (other continent)"},
    {id="dungeon",name="No position (enter any dungeon)",
        look="Position shows unavailable; arrow, world marker, and map lines hide cleanly.",
        anywhere=true,points={{90,20,"Dungeon objective"}}},
    {id="replace-walking",name="Replace the route while walking",
        look="New route replaces the old one cleanly with no leftover dots, stops, or spark. Press Swap route while you walk.",
        points={{60,45,"First route turn"},{130,80,"First route goal"}},
        other={{60,-55,"Swapped turn"},{130,-90,"Replacement goal"}}},
    {id="stop-resume",name="Stop and resume",
        look="Stopping clears arrow and lines and gives back your own pin; resuming goes on to the same stop.",
        points={{65,20,"Midpoint check"},{145,-15,"Resumed finish"}}},
}
-- Well-known places for the two scenarios far away. Their names never show, so the results cannot tell a place.
local places={{1413,.52,.3},{1411,.52,.43},{1429,.42,.65},{1426,.47,.52}}

local function number(v)
    if issecretvalue and issecretvalue(v) or canaccessvalue and not canaccessvalue(v) then return end
    return type(v)=="number" and v==v and v or nil
end
ns.Number=number
-- North and west in yards, the continent and where the player looks. Nothing where the game gives no position.
function ns.Where()
    local n,w,_,inst=UnitPosition("player")
    n,w,inst=number(n),number(w),number(inst)
    if IsInInstance() or not (n and w and inst) then return end
    return {n=n,w=w,inst=inst,facing=number(GetPlayerFacing()) or 0,map=number(C_Map.GetBestMapForUnit("player"))}
end
local function rect(map)
    local info=C_Map.GetMapInfo(map)
    if not info or info.mapType<2 then return end -- a map of the whole world has no yards
    local inst,first=C_Map.GetWorldPosFromMapPos(map,CreateVector2D(0,0))
    local _,last=C_Map.GetWorldPosFromMapPos(map,CreateVector2D(1,1))
    if inst and first and last and first.x>last.x and first.y>last.y then
        return {inst=inst,n=first.x,w=first.y,tall=first.x-last.x,wide=first.y-last.y}
    end
end
function ns.World(p)
    local r=rect(p.map)
    return r and {n=r.n-p.y*r.tall,w=r.w-p.x*r.wide,inst=r.inst}
end
-- The smallest map that holds the place. Near a border that can be the map of the continent.
local function place(here,ahead,right)
    local cos,sin=math.cos(here.facing),math.sin(here.facing)
    local n,w=here.n+cos*ahead+sin*right,here.w+sin*ahead-cos*right
    local map=here.map
    while map and map>0 do
        local r=rect(map)
        if r and r.inst==here.inst then
            local x,y=(r.w-w)/r.wide,(r.n-n)/r.tall
            if x>=0 and x<=1 and y>=0 and y<=1 then return {map=map,x=x,y=y} end
        end
        local info=C_Map.GetMapInfo(map)
        map=info and info.parentMapID
    end
end
local function far(s,here)
    for _,v in ipairs(places) do
        local r=rect(v[1])
        if r and v[1]~=here.map and (r.inst==here.inst)==(s.far=="zone") then
            return {{map=v[1],x=v[2],y=v[3],title=s.title}}
        end
    end
    return nil,"No test place for this scenario here. Try it on a main continent."
end
-- The points of a scenario for the guide, or nothing and what the player can do.
function ns.Build(s,swapped)
    local here=ns.Where()
    if here then ns.last=here
    elseif s.anywhere then here=ns.last or {n=0,w=0,inst=1,facing=0} end
    if not here then return nil,"The game gives no position here. Go outdoors, then start this scenario again." end
    if s.far then return far(s,here) end
    local points={}
    for i,v in ipairs(swapped and s.other or s.points) do
        local p=place(here,v[1],v[2])
        if not p and s.anywhere then p={map=places[1][1],x=places[1][2],y=places[1][3]} end
        if not p then return nil,"This route leaves the map. Move away from the edge, then start this scenario again." end
        p.title,p.kind=v[3],v[4]
        points[i]=p
    end
    return points
end
-- One note for each kind that the player can switch. The library itself has one switch for all notes.
function ns.Notes(on)
    local here=ns.last
    local notes={}
    if not here then return notes end
    local function put(kind,title,detail,spots,more)
        local note=more or {}
        note.kind,note.title,note.detail=kind,on.labels and title or nil,on.labels and detail or nil
        local points={}
        for i,v in ipairs(spots) do
            points[i]=place(here,v[1],v[2])
            if not points[i] then return end
        end
        if #points>1 then note.points=points else note.map,note.x,note.y=points[1].map,points[1].x,points[1].y end
        notes[#notes+1]=note
    end
    if on.area then put("area","Practice area","A shaded quest area.",{{280,-120},{440,-160},{500,60},{380,180},{240,60}}) end
    if on.numbers then
        for i=1,3 do put("number","Practice place "..i,"A number from the addon.",{{-40*i,70}},{number=i}) end
    end
    if on.icons then put("icon","Practice roost","A flight master.",{{-60,-70}},{icon="flight"}) end
    if on.labels then put("label","Practice note","One line of detail.",{{30,-90}}) end
    if on.danger then put("circle","Patrol hazard","Stay away from here.",{{-120,-220}},{radius=50,danger=true}) end
    if on.detour then put("line","Detour path","Another way around.",{{0,20},{60,160},{180,160},{260,20}}) end
    return notes
end
