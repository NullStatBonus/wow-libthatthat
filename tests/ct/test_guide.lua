-- Who shows the way, whose waypoint it is, and how a trip moves on.
local ct=...
local H=require("guide_helpers")
local at=H.at
local function test(name,run) ct.test("guide/"..name,H.fresh(run)) end
-- Only WoW Forever has a waypoint of the game.
local function slot(name,run)
    test(name,function(ctx,me,lib) if H.native then run(ctx,me,lib) else ctx.eq(C_Map.GetUserWaypoint,nil) end end)
end

test("one trip at a time and the host can take over",function(ctx,me,lib)
    local a,first=H.guide("A",{icon=134400})
    local b,second=H.guide("B")
    ctx.ok(a.Start({at(700,500,"Here")}))
    local ok,why,who=b.Start({at(300,500,"There")})
    ctx.eq(ok,nil);ctx.eq(why,"busy");ctx.eq(who.id,"A");ctx.eq(who.title,"A");ctx.eq(who.icon,134400)
    ctx.ok(a.Active() and not b.Active())
    ctx.ok(b.Start({at(300,500,"There")},{takeOver=true}))
    ctx.ok(b.Active() and not a.Active())
    ctx.eq(table.concat(first,","),"started,stopped replaced")
    ctx.ok(a.Stop()) -- it has nothing to stop, and must not stop the other addon
    ctx.ok(b.Active())
    ctx.ok(b.Stop())
    ctx.eq(table.concat(second,","),"started,stopped stopped")
    ctx.eq(select(2,lib.NewGuide({id="A",title="A",settings={}})),"registered")
end)
test("bad input gives a reason and changes nothing",function(ctx,me,lib)
    local new=lib.NewGuide
    for _,row in ipairs({{"options"},{"id",{}},{"title",{id="x"}},{"settings",{id="x",title="x"}},
            {"strings",{id="x",title="x",settings={},strings=1}},{"changed",{id="x",title="x",settings={},changed=1}},
            {"character",{id="x",title="x",settings={},character=1}},{"style",{id="x",title="x",settings={},style=1}},
            {"reducedMotion",{id="x",title="x",settings={},reducedMotion=true}},{"mapScale",{id="x",title="x",settings={},mapScale=3}}}) do
        ctx.eq(select(2,new(row[2])),row[1])
    end
    local g=H.guide("A")
    for _,points in ipairs({{},{{}},{{map=1411,x=2,y=0}},{{map=1411,x=.5,y=.5,title=3}},{{map=1411,x=0/0,y=.5}}}) do
        ctx.eq(select(2,g.Start(points)),"points")
    end
    ctx.eq(select(2,g.Start(nil)),"points")
    local _,why,index=g.Start({at(700,500),{map=99999,x=.5,y=.5}})
    ctx.eq(why,"map");ctx.eq(index,2)
    ctx.ok(not g.Active())
    g.Release()
    ctx.eq(select(2,g.Start({at(700,500)})),"released")
    ctx.ok(g.Release())
end)
test("the trip moves on at each point and ends at the goal",function(ctx,me)
    local g,log=H.guide("A",{settings={provider="ltt"}})
    local points={at(600,500),at(700,500,"Post"),at(700,900,"Landing",{kind="flight"}),at(800,900,"Goal")}
    ctx.ok(g.Start(points))
    points[1].x=0 -- the host can use its table again
    ctx.advance(.3)
    local s=g.Status()
    ctx.eq(s.state,"active");ctx.eq(s.point,1);ctx.eq(s.points,4);ctx.eq(s.title,"Post");ctx.eq(s.provider,"ltt")
    ctx.eq(math.floor(s.distance+.5),700)
    me.n=590;ctx.advance(.3)
    ctx.eq(g.Status().point,2)
    me.n=690;ctx.advance(.3)
    ctx.eq(g.Status().point,3);ctx.eq(g.Status().title,"Landing")
    me.n,me.w=700,870;ctx.advance(.3)
    ctx.eq(g.Status().point,4)
    me.n,me.w=795,900;ctx.advance(.3)
    ctx.eq(g.Status().state,"arrived")
    ctx.eq(table.concat(log,","),"started,point 2,point 3,point 4,arrived")
    ctx.advance(8)
    ctx.eq(g.Status().state,"off")
end)
test("a bend needs no visit when the player already walks the next part",function(ctx,me)
    local g=H.guide("A",{settings={provider="ltt"}})
    ctx.ok(g.Start({at(600,500),at(600,800),at(900,800,"Goal")}))
    me.n,me.w=592,560;ctx.advance(.3)
    ctx.eq(g.Status().point,2)
    local h=H.guide("B",{settings={provider="ltt"}})
    me.n,me.w=500,500
    ctx.ok(h.Start({at(600,500,"Stop"),at(600,800,"Goal")},{takeOver=true}))
    me.n,me.w=592,560;ctx.advance(.3)
    ctx.eq(h.Status().point,1) -- a stop does need a visit
end)
test("an instance hides the trip and another continent waits",function(ctx,me)
    local g=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Ship"),{map=1429,x=.5,y=.5,title="Far"}}))
    ctx.advance(.3)
    local held=H.pin()
    me.inside=true;me.n=nil;ctx.advance(1.5)
    ctx.eq(g.Status().state,"hidden");ctx.eq(H.pin(),held)
    me.inside=nil;me.n=690;ctx.advance(.3)
    ctx.eq(g.Status().state,"away");ctx.eq(g.Status().point,2);ctx.eq(g.Status().distance,nil)
    ctx.eq(H.pin(),nil)
    me.n,me.inst=100,0;ctx.advance(.3)
    ctx.eq(g.Status().state,"active")
    ctx.eq(H.pin(),H.native and "1429 0.500 0.500 tracked" or nil)
    g.Stop()
    -- The player can take another way to the far side.
    me.n,me.inst=500,1
    ctx.ok(g.Start({at(900,500,"Ship"),{map=1429,x=.5,y=.2},{map=1429,x=.5,y=.5,title="Far"}}))
    me.n,me.inst=100,0;ctx.advance(.3)
    ctx.eq(g.Status().point,2)
end)
test("automatic takes TomTom, then WaypointUI, then the game, then the arrow",function(ctx,me)
    local g,_,saved=H.guide("A")
    local function start() ctx.ok(g.Start({at(700,500,"Post"),at(900,500,"Goal")}));ctx.advance(.3);return g.Status().provider end
    ctx.eq(start(),H.native and "native" or "ltt")
    local wui=H.waypointui()
    ctx.eq(start(),"waypointui");ctx.eq(wui.now.name,"Post");ctx.eq(math.floor(wui.now.y+.5),30);ctx.eq(H.pin(),nil)
    local tt=H.tomtom()
    ctx.eq(start(),"tomtom");ctx.eq(wui.now,nil);ctx.eq(#tt.shown,1);ctx.eq(tt.shown[1].title,"Post")
    me.n=695;ctx.advance(.3)
    ctx.eq(#tt.shown,1);ctx.eq(tt.shown[1].title,"Goal")
    -- A choice of the player works at once. One that is not there falls back.
    saved.provider="ltt";g.Refresh();ctx.advance(.3)
    ctx.eq(g.Status().provider,"ltt");ctx.eq(#tt.shown,0)
    saved.provider="waypointui";ctx.advance(.3);ctx.eq(g.Status().provider,"waypointui")
    WaypointUIAPI=nil
    saved.provider="native";ctx.advance(.3);ctx.eq(g.Status().provider,H.native and "native" or "tomtom")
    TomTom.AddWaypoint=function() error("broken") end
    me.n=500;saved.provider="tomtom";ctx.advance(.3)
    ctx.eq(g.Status().provider,H.native and "native" or "ltt") -- a broken addon falls through
    g.Stop()
    ctx.eq(#tt.shown,0);ctx.eq(H.pin(),nil)
end)
test("a navigation of the player in WaypointUI stays and ends the trip",function(ctx,me)
    local wui=H.waypointui()
    local g,log=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Post")}));ctx.advance(.3)
    wui.now={name="Mine",flags="Other"};ctx.advance(1.5)
    ctx.eq(log[#log],"stopped player");ctx.eq(wui.now.name,"Mine")
end)
slot("the waypoint and the quest of the player come back",function(ctx,me)
    local g,_,saved=H.guide("A")
    H.setPin(1413,.25,.75,true)
    local before=H.pin()
    ctx.ok(g.Start({at(600,500),at(700,500,"Goal")}));ctx.advance(.3)
    ctx.eq(H.pin(),"1411 0.500 0.400 tracked")
    ctx.eq(saved.waypoint.before.map,1413) -- a reload needs this
    me.n=590;ctx.advance(.3)
    ctx.eq(H.pin(),"1411 0.500 0.300 tracked")
    me.n=690;ctx.advance(.3)
    ctx.eq(g.Status().state,"arrived")
    ctx.eq(H.pin(),before);ctx.eq(saved.waypoint,nil)
    H.setPin(1413,.25,.75,false)
    local quest=0
    C_SuperTrack.GetSuperTrackedQuestID=function() return quest end
    C_SuperTrack.SetSuperTrackedQuestID=function(id) quest=id end
    quest=77
    me.n=500
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(.3)
    quest=0 -- the game drops the quest when it tracks the waypoint
    g.Stop()
    ctx.eq(H.pin(),"1413 0.250 0.750");ctx.eq(quest,77)
    -- A quest that the player tracks during the trip stays tracked.
    ctx.ok(g.Start({at(600,500),at(700,500,"Goal")}));ctx.advance(.3)
    quest=88;C_SuperTrack.SetSuperTrackedUserWaypoint(false)
    me.n=590;ctx.advance(.3)
    ctx.eq(H.pin(),"1411 0.500 0.300")
    g.Stop()
    ctx.eq(quest,88)
end)
slot("a new waypoint of the player wins",function(ctx,me)
    local g,log,saved=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(.3)
    H.setPin(1413,.5,.5,true);ctx.advance(1.5)
    ctx.eq(log[#log],"stopped player");ctx.eq(H.pin(),"1413 0.500 0.500 tracked");ctx.eq(saved.waypoint,nil)
end)
slot("the arrow goes on when the player clears the waypoint",function(ctx,me)
    local g=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Post"),at(900,500,"Goal")}));ctx.advance(.3)
    C_Map.ClearUserWaypoint();ctx.advance(1.5)
    ctx.ok(g.Active());ctx.eq(g.Status().provider,"ltt")
    me.n=690;ctx.advance(.3)
    ctx.eq(g.Status().point,2);ctx.eq(H.pin(),nil) -- it does not take the slot again
end)
slot("the next point uses the slot again when the game cleared it at the last one",function(ctx,me)
    local g=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Post"),at(900,500,"Goal")}));ctx.advance(.3)
    me.n=670;ctx.advance(.3)
    C_Map.ClearUserWaypoint()
    me.n=690;ctx.advance(.3)
    ctx.eq(g.Status().provider,"native");ctx.eq(H.pin(),"1411 0.500 0.100 tracked")
end)
slot("a reload during a trip gives the waypoint back",function(ctx,me,lib)
    local saved={waypoint={kind="native",map=1411,x=.5,y=.3,before={map=1413,x=.25,y=.75,tracked=true}}}
    H.setPin(1411,.5,.3,true)
    H.guide("A",{settings=saved})
    ctx.eq(H.pin(),"1413 0.250 0.750 tracked");ctx.eq(saved.waypoint,nil)
    -- The game can load its waypoint a moment after the addon.
    saved={waypoint={kind="native",map=1411,x=.5,y=.3}}
    C_Map.ClearUserWaypoint()
    H.guide("B",{settings=function() return saved end})
    ctx.ok(saved.waypoint)
    H.setPin(1411,.5,.3,true)
    ctx.fire("PLAYER_ENTERING_WORLD",false,true)
    ctx.eq(H.pin(),nil);ctx.eq(saved.waypoint,nil)
    -- One that the player set after the reload stays.
    saved={waypoint={kind="native",map=1411,x=.5,y=.3,before={map=1411,x=.1,y=.1}}}
    H.setPin(1413,.5,.5,true)
    ctx.fire("PLAYER_ENTERING_WORLD",false,true)
    ctx.eq(H.pin(),"1413 0.500 0.500 tracked");ctx.eq(saved.waypoint,nil)
end)
