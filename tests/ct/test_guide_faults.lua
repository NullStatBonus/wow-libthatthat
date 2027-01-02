-- What goes wrong around a trip: a game that refuses, addons that vanish, lists with holes, and work that nobody sees.
local ct=...
local H=require("guide_helpers")
local at=H.at
local function test(name,run) ct.test("guide/faults "..name,H.fresh(run)) end
-- Only WoW Forever has a waypoint of the game.
local function slot(name,run)
    test(name,function(ctx,me,lib) if H.native then run(ctx,me,lib) else ctx.eq(C_Map.GetUserWaypoint,nil) end end)
end
local function words(lib) return lib.guides.arrow.title:GetText() end
local function shown(lib) return lib.guides.arrow~=nil and lib.guides.arrow:IsVisible() end
local function quests(id)
    local q={id=id}
    C_SuperTrack.GetSuperTrackedQuestID=function() return q.id end
    C_SuperTrack.SetSuperTrackedQuestID=function(now) q.id=now end
    return q
end

slot("keep the waypoint of the player while the game cannot be read",function(ctx,me)
    local g,_,saved=H.guide("A")
    H.setPin(1413,.25,.75,true)
    local before=H.pin()
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(.3)
    local read=C_Map.GetUserWaypoint
    C_Map.GetUserWaypoint=function() error("not now") end
    g.Stop()
    ctx.ok(saved.waypoint,"the saved record must stay")
    C_Map.GetUserWaypoint=read
    ctx.advance(6)
    ctx.eq(H.pin(),before);ctx.eq(saved.waypoint,nil)
end)
slot("keep the waypoint of the player while its map refuses it, also through the trip of another addon",function(ctx,me)
    local a,_,first=H.guide("A")
    local b,_,second=H.guide("B")
    H.setPin(1413,.25,.75,true)
    local before,quest=H.pin(),quests(0)
    ctx.ok(a.Start({at(700,500,"Goal")}));ctx.advance(.3)
    local can=C_Map.CanSetUserWaypointOnMap
    C_Map.CanSetUserWaypointOnMap=function(map) return map==1411 end
    a.Stop();ctx.eq(H.pin(),nil);ctx.ok(first.waypoint)
    ctx.ok(b.Start({at(300,500,"Goal")}));ctx.advance(.3);ctx.eq(H.pin(),"1411 0.500 0.700 tracked")
    C_Map.CanSetUserWaypointOnMap=can
    b.Stop()
    ctx.eq(H.pin(),before);ctx.eq(first.waypoint,nil);ctx.eq(second.waypoint,nil);ctx.eq(quest.id,0)
    -- A newer waypoint of the player ends the debt.
    ctx.ok(a.Start({at(700,500,"Goal")}));ctx.advance(.3)
    C_Map.CanSetUserWaypointOnMap=function(map) return map==1411 end
    a.Stop();ctx.ok(first.waypoint)
    C_Map.CanSetUserWaypointOnMap=can
    H.setPin(1411,.1,.1,false);ctx.advance(6)
    ctx.eq(H.pin(),"1411 0.100 0.100");ctx.eq(first.waypoint,nil)
end)
slot("give the quest back after WaypointUI used the waypoint of the game",function(ctx,me)
    local wui=H.waypointui()
    local nav=WaypointUIAPI.Navigation
    local quest=quests(77)
    H.setPin(1413,.25,.75,false)
    nav.NewUserNavigation=function(o) wui.now=o;H.setPin(o.mapID,o.x/100,o.y/100,true);quest.id=0 end
    nav.ClearUserNavigation=function() wui.now=nil;C_Map.ClearUserWaypoint() end
    local g=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(.3)
    ctx.eq(g.Status().provider,"waypointui");ctx.eq(quest.id,0)
    g.Stop()
    ctx.eq(H.pin(),"1413 0.250 0.750");ctx.eq(quest.id,77)
end)
slot("undo a waypoint that was only half set",function(ctx,me)
    local g,_,saved=H.guide("A")
    H.setPin(1413,.25,.75,false)
    local track=C_SuperTrack.SetSuperTrackedUserWaypoint
    C_SuperTrack.SetSuperTrackedUserWaypoint=function(on) if on then error("broken") end return track(on) end
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(.3)
    ctx.eq(g.Status().provider,"ltt");ctx.eq(H.pin(),"1413 0.250 0.750");ctx.eq(saved.waypoint,nil)
    g.Stop();ctx.eq(H.pin(),"1413 0.250 0.750")
end)
test("visit the other continent on a round trip",function(ctx,me)
    local g=H.guide("A",{settings={provider="ltt"}})
    ctx.ok(g.Start({at(600,500,"Ship"),{map=1429,x=.5,y=.5,title="Isle"},at(900,500,"Home")}))
    me.n=595;ctx.advance(.5)
    ctx.eq(g.Status().point,2);ctx.eq(g.Status().state,"away")
    me.n,me.inst=100,0;ctx.advance(.5);ctx.eq(g.Status().point,2);ctx.eq(g.Status().state,"active")
    me.n=495;ctx.advance(.5);ctx.eq(g.Status().point,3);ctx.eq(g.Status().title,"Home")
    me.n,me.inst=700,1;ctx.advance(.5);ctx.eq(g.Status().state,"active")
    ctx.ok(g.Start({{map=1429,x=.5,y=.5,title="Isle"},at(900,500,"Home")}));ctx.advance(.5)
    ctx.eq(g.Status().point,1)
end)
test("take no new trip during the release",function(ctx,me,lib)
    local g,ok,why
    g=H.guide("A",{settings={provider="ltt"},changed=function(what) if what=="stopped" then ok,why=g.Start({at(900,500,"Again")}) end end})
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(.3)
    g.Release()
    ctx.eq(ok,nil);ctx.eq(why,"released");ctx.eq(lib.guides.active,nil)
end)
test("go on when WaypointUI disappears",function(ctx,me)
    H.waypointui()
    local g=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Post"),at(900,500,"Goal")}));ctx.advance(.3)
    ctx.eq(g.Status().provider,"waypointui")
    WaypointUIAPI=nil;ctx.advance(2)
    ctx.eq(g.Status().provider,H.native and "native" or "ltt")
    me.n=690;ctx.advance(.3);ctx.eq(g.Status().point,2)
end)
slot("let a waypoint of the player win after ours was cleared",function(ctx,me)
    local g,log=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(.3)
    C_Map.ClearUserWaypoint();ctx.advance(1.5);ctx.ok(g.Active())
    H.setPin(1413,.5,.5,true);ctx.advance(1.5)
    ctx.eq(log[#log],"stopped player");ctx.eq(H.pin(),"1413 0.500 0.500 tracked")
end)
test("show the arrow when the player clears WaypointUI",function(ctx,me,lib)
    local wui=H.waypointui()
    local g=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Post"),at(900,500,"Goal")}));ctx.advance(.3)
    wui.now=nil;ctx.advance(2)
    ctx.ok(g.Active());ctx.eq(g.Status().provider,"ltt");ctx.ok(shown(lib))
    me.n=690;ctx.advance(.3);ctx.eq(g.Status().point,2)
    ctx.eq(wui.now,nil,"the player does not want it back");ctx.eq(H.pin(),nil)
end)
test("show a sample and no invented distance while the arrow moves without a position",function(ctx,me,lib)
    local g=H.guide("A",{settings={provider="ltt"}})
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.ok(g.Lock(false));ctx.advance(.3)
    ctx.eq(words(lib),"Goal");ctx.eq(g.Status().arrow,true)
    me.n=nil;ctx.advance(.5)
    ctx.ok(shown(lib));ctx.eq(words(lib),"Sample stop");ctx.eq(g.Status().arrow,false)
    ctx.ok(g.Lock(true));ctx.advance(.3);ctx.ok(not shown(lib))
end)
slot("show the arrow when the game hides what it tracks",function(ctx,me,lib)
    SuperTrackedFrame=CreateFrame("Frame",nil,UIParent)
    local g=H.guide("A")
    ctx.ok(g.Start({at(700,500,"Goal")}));ctx.advance(1);ctx.ok(not shown(lib))
    C_SuperTrack.IsSuperTrackingUserWaypoint=function() return true end
    issecretvalue=function(v) return v==true end
    ctx.advance(1);local seen=shown(lib)
    issecretvalue=nil
    ctx.ok(seen)
end)
-- All corners of everything on the minimap, from its middle.
local function corners(list,run)
    for _,d in ipairs(list) do
        if d.round then run(d,d.x,d.y,d.size/2)
        else
            for k=1,4 do
                local a,b=d.t:GetVertexOffset(k)
                run(d,d.x+a+(k<3 and -.5 or .5),d.y+b+((k==1 or k==3) and .5 or -.5),0)
            end
        end
    end
end
test("keep every shape inside a round and a square minimap",function(ctx,me)
    Minimap:SetSize(140,140)
    if C_Minimap then C_Minimap.GetViewRadius=function() return 70 end end
    Minimap.GetZoom=function() return 5 end
    IsIndoors=function() return false end
    local shape="ROUND"
    GetMinimapShape=function() return shape end
    local g=H.guide("A",{settings={provider="ltt",spark=false}})
    local function note(n,w,kind,more) local p=at(n,w,"x",more); p.kind=kind; return p end
    for _,name in ipairs({"ROUND","SQUARE"}) do
        shape=name
        local flights,shapes,stops=0,0,0
        for step=0,24 do
            me.n,me.w=500,500
            -- A flight stop, a numbered stop and notes near the edge, each time a little farther out and around.
            local turn,r=step*.37,54+step%9*2
            local n,w=500+math.cos(turn)*r,500+math.sin(turn)*r
            ctx.ok(g.Start({at(n,w,"Roost"),at(1000-n,1000-w,"Landing",{kind="flight"}),at(900,900,"Goal")}))
            ctx.ok(g.SetNotes({note(500+math.cos(turn+1)*r,500+math.sin(turn+1)*r,"icon",{icon="flight"}),note(500+math.cos(turn+2)*r,500+math.sin(turn+2)*r,"number",{number=3}),
                note(500+math.cos(turn+3.5)*r,500+math.sin(turn+3.5)*r,"label"),note(500+math.cos(turn+4.5)*r,500+math.sin(turn+4.5)*r,"circle",{radius=12,danger=true})}))
            ctx.advance(1)
            corners(H.drawn(Minimap),function(d,x,y,size)
                shapes=shapes+1
                if d.ink=="flight" then flights=flights+1 end
                local out=name=="ROUND" and math.sqrt(x*x+y*y)+size or math.max(math.abs(x),math.abs(y))+size
                ctx.ok(out<=68.05,("%s %s reaches %.1f at step %d"):format(name,d.ink,out,step))
            end)
            -- A stop shows itself or the arrow at the edge, never neither.
            for _,d in ipairs(H.drawn(Minimap)) do if d.ink=="active" or d.ink=="flight" then stops=stops+1; break end end
        end
        ctx.ok(flights>100 and shapes>1000);ctx.eq(stops,25)
    end
end)
test("remove the path from an open world map when recording stops",function(ctx,me)
    C_Map.GetBestMapForUnit=function() return 1411 end
    UnitOnTaxi=function() return false end
    local map=H.map(1411)
    local g,_,saved=H.guide("A",{settings={provider="ltt",back=true}})
    for i=1,20 do me.n=500+i*10;ctx.advance(.2) end
    ctx.ok(H.count(H.drawn(map.canvas),"arrived")>=5)
    saved.back=nil;g.Refresh();ctx.advance(1)
    ctx.eq(#H.drawn(map.canvas),0)
end)
test("keep the corners of the way back without a position",function(ctx,me)
    C_Map.GetBestMapForUnit=function() return 1411 end
    UnitOnTaxi=function() return false end
    local g=H.guide("A",{settings={provider="ltt",back=true}})
    ctx.advance(.3)
    for i=1,30 do me.n=500+i*10;ctx.advance(.2) end
    for i=1,30 do me.w=500+i*10;ctx.advance(.2) end
    me.n=nil;ctx.advance(.3)
    ctx.ok(g.StartBack())
    me.n=800;ctx.advance(.3)
    local s=g.Status()
    ctx.ok(s.distance>560 and s.distance<620,s.distance) -- a straight line would be 424
end)
test("move the arrow of one addon during the trip of another",function(ctx,me,lib)
    local a,_,first=H.guide("A",{settings={provider="ltt",position={point="CENTER",x=100,y=100}}})
    local b,_,second=H.guide("B",{settings={provider="ltt",position={point="CENTER",x=-200,y=-50}}})
    ctx.ok(a.Start({at(700,500,"Goal")}));ctx.advance(.3)
    local f=lib.guides.arrow
    local function place() local p=lib.CapturePosition(f,UIParent); return math.floor(f:GetCenter()-UIParent:GetCenter()+.5) end
    ctx.eq(place(),100)
    ctx.ok(b.Lock(false));ctx.advance(.3)
    ctx.eq(words(lib),"Sample stop");ctx.eq(place(),-200);ctx.eq(a.Status().arrow,false)
    f.mover:GetScript("OnKeyDown")(f.mover,"RIGHT");ctx.advance(.3)
    ctx.eq(place(),-198);ctx.ok(second.position.x~=-200);ctx.eq(first.position.x,100)
    f.mover:GetScript("OnKeyDown")(f.mover,"ENTER");ctx.advance(.3)
    ctx.eq(words(lib),"Goal");ctx.eq(place(),100);ctx.ok(a.Active())
end)
test("give a reason for a list with a hole",function(ctx,me)
    local g=H.guide("A",{settings={provider="ltt"}})
    local p=at(700,500,"Goal")
    for i,points in ipairs({{nil,p},{p,nil,p},{[2]=p},{p,[4]=p}}) do
        local ok,why=g.Start(points)
        ctx.eq(ok,nil,i);ctx.eq(why,"points",i)
        ok,why=g.SetNotes(points);ctx.eq(ok,nil,i);ctx.eq(why,"notes",i)
        ok,why=g.SetNotes({{kind="area",points={nil,p,p,p}}});ctx.eq(ok,nil);ctx.eq(why,"notes")
        ok,why=g.SetNotes({{kind="line",points={p,nil,p}}});ctx.eq(ok,nil);ctx.eq(why,"notes")
    end
    ctx.ok(not g.Active())
end)
test("rest while nothing of the trip can be seen",function(ctx,me)
    C_Map.GetBestMapForUnit=function() return 1411 end
    UnitOnTaxi=function() return false end
    local g,_,saved=H.guide("A",{settings={provider="ltt",arrow=false,world=false,minimap=false}})
    local calls,old=0,UnitPosition
    UnitPosition=function(...) calls=calls+1; return old(...) end
    local function moving()
        ctx.advance(.5);calls=0
        for i=1,40 do me.n=me.n+.5;ctx.advance(.025) end
        return calls
    end
    ctx.ok(g.Start({at(900,500,"Goal")}))
    local n=moving();ctx.ok(n>=5 and n<=12,"trip "..n)
    g.Stop();saved.back=true;g.Refresh()
    n=moving();ctx.ok(n>=5 and n<=12,"recording "..n)
    saved.back,saved.arrow=nil,nil
    ctx.ok(g.Start({at(900,500,"Goal")}));n=moving();ctx.ok(n>=30,"arrow "..n)
end)
test("ask for the mouse a few times each second",function(ctx,me)
    local map=H.map(1411)
    map.ScrollContainer=CreateFrame("Frame",nil,map)
    local g=H.guide("A",{settings={provider="ltt"}})
    local note=at(700,700,"Ford");note.kind="label"
    ctx.ok(g.SetNotes({note}));ctx.ok(g.Start({at(900,500,"Goal")}));ctx.advance(.3)
    local layer for _,f in ipairs({map.canvas:GetChildren()}) do layer=f end
    local k=layer:GetEffectiveScale()
    local calls=0
    GetMouseFoci=function() calls=calls+1; return {map.ScrollContainer} end
    GetCursorPosition=function() return (layer:GetLeft()+240)*k,(layer:GetTop()-180)*k end
    for i=1,40 do me.n=me.n+.5;ctx.advance(.025) end
    ctx.ok(GameTooltip:IsOwned(layer));ctx.ok(calls>=3 and calls<=12,calls)
end)
test("forget the last trip and rest after the last release",function(ctx,me,lib)
    local map=H.map(1411)
    map.ScrollContainer=CreateFrame("Frame",nil,map)
    local gone=setmetatable({},{__mode="k"})
    do
        local g=H.guide("A",{settings={provider="ltt"}})
        local note=at(700,700,"Ford");note.kind="label"
        ctx.ok(g.SetNotes({note}));ctx.ok(g.Start({at(800,500,"Post"),at(900,500,"Goal")}));ctx.advance(.3)
        local layer for _,f in ipairs({map.canvas:GetChildren()}) do layer=f end
        GetMouseFoci=function() return {map.ScrollContainer} end
        GetCursorPosition=function() local k=layer:GetEffectiveScale();return (layer:GetLeft()+240)*k,(layer:GetTop()-180)*k end
        ctx.advance(.3);ctx.ok(GameTooltip:IsOwned(layer))
        gone[lib.guides.active],gone[lib.guides.active.points[1]],gone[lib.guides.members.A],gone[lib.guides.members.A.notes[1]]=1,2,3,4
        g.Release()
    end
    ctx.advance(.3)
    collectgarbage();collectgarbage()
    local left={} for _,what in pairs(gone) do left[#left+1]=({"trip","point","guide","note"})[what] end
    table.sort(left);ctx.eq(table.concat(left,","),"")
    for _,event in ipairs({"PLAYER_ENTERING_WORLD","UI_SCALE_CHANGED","MINIMAP_UPDATE_ZOOM"}) do ctx.eq(lib.guides.frame:IsEventRegistered(event)==true,false,event) end
    local g=H.guide("A",{settings={provider="ltt"}})
    ctx.ok(lib.guides.frame:IsEventRegistered("PLAYER_ENTERING_WORLD"));ctx.ok(g.Start({at(900,500,"Goal")}));ctx.advance(.3);ctx.ok(shown(lib))
end)
