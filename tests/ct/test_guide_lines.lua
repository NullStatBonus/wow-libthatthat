-- The route on the world map and on the minimap.
local ct=...
local H=require("guide_helpers")
local at=H.at
local function test(name,run) ct.test("guide/lines "..name,H.fresh(run)) end
local function near(ctx,got,want,what) ctx.ok(math.abs(got-want)<.6,(what or "").." "..got.." is not "..want) end
local function calm(more) local s={provider="ltt",spark=false}; for k,v in pairs(more or {}) do s[k]=v end; return s end

test("go along the route on the world map",function(ctx,me)
    local map=H.map(1411)
    local g=H.guide("A",{settings=calm({minimap=false,notes=false})})
    -- 500 yards north on a map of 600 units for 1000 yards, then a flight to the west and a walk.
    ctx.ok(g.Start({at(800,500),at(800,700,"Roost"),at(200,700,"Landing",{kind="flight"}),at(200,500,"Goal")}))
    ctx.advance(.3)
    local list=H.drawn(map.canvas)
    local walk,low,high=0,0,-999
    for _,d in ipairs(list) do
        if d.ink=="active" and d.size<7 and d.size>6.5 then
            walk=walk+1
            if math.abs(d.x-400)<.1 then low,high=math.min(low,d.y),math.max(high,d.y) end
        end
    end
    -- The leg is 180 up and 160 to the left. Dots are 12 apart, with room for the player and the stop.
    ctx.ok(walk>=25 and walk<=27,walk)
    ctx.ok(low>-300+15 and low<-300+28,low);ctx.ok(high<=-120 and high>-133,high)
    ctx.ok(H.count(list,"flight",function(d) return not d.round and d.see==.45 end)>=2*20,"the later flight is a row of dashes")
    ctx.ok(H.count(list,"later")>=9,"the last walk is quiet")
    -- The stops: two rings of the flight and the goal.
    for _,want in ipairs({{"flight",240,-120},{"flight",240,-480},{"active",400,-480}}) do
        local found
        for _,d in ipairs(list) do if d.round and d.ink==want[1] and d.size>14 and math.abs(d.x-want[2])<.6 and math.abs(d.y-want[3])<.6 then found=true end end
        ctx.ok(found,want[1].." stop at "..want[2])
    end
    -- Nothing lies on the player or on a stop.
    for _,d in ipairs(list) do
        if d.ink=="active" and d.size<7 and d.size>6.5 then ctx.ok((d.x-400)^2+(d.y+300)^2>=15^2);ctx.ok((d.x-240)^2+(d.y+120)^2>=14^2) end
    end
    g.Stop();ctx.advance(.3)
    ctx.eq(#H.drawn(map.canvas),0)
end)
test("follow the map that is open, its zoom and the player",function(ctx,me)
    local map=H.map(1411)
    local g=H.guide("A",{settings=calm({minimap=false})})
    ctx.ok(g.Start({at(500,900,"Post"),at(500,1400,"Goal")}));ctx.advance(.3)
    local function first() for _,d in ipairs(H.drawn(map.canvas)) do if d.ink=="active" and d.size<7 then return d end end end
    near(ctx,first().y,-300)
    map.scale=2;ctx.advance(.3)
    near(ctx,first().y,-600,"the zoom keeps the size of a dot");near(ctx,first().size,6.8)
    map.scale=1;map.id=1413;ctx.advance(.3)
    local list=H.drawn(map.canvas)
    ctx.ok(H.count(list,"later")>5 and H.count(list,"active",function(d) return d.size<7 and d.size>6.5 end)==0,"the leg on the next map is a later one")
    map.id=1429;ctx.advance(.3);ctx.eq(#H.drawn(map.canvas),0)
    map.id=99999;ctx.advance(.3);ctx.eq(#H.drawn(map.canvas),0)
    map.id=1411;ctx.advance(.3);ctx.ok(#H.drawn(map.canvas)>0)
    me.n=300;ctx.advance(.3)
    local p=first();ctx.ok(p.y<-400,p.y)
    me.n=nil;ctx.advance(.3);ctx.eq(#H.drawn(map.canvas),0)
    me.n=500;map:Hide();ctx.advance(.3);map:Show();ctx.advance(.3);ctx.ok(#H.drawn(map.canvas)>0)
end)
test("wait for a world map that loads late",function(ctx,me)
    WorldMapFrame=nil
    local g=H.guide("A",{settings=calm()})
    ctx.ok(g.Start({at(900,500,"Goal")}));ctx.advance(.3)
    local map=H.map(1411);ctx.advance(.3)
    ctx.ok(#H.drawn(map.canvas)>0)
end)
test("stay inside a round and a square minimap",function(ctx,me)
    Minimap:SetSize(140,140)
    if C_Minimap then C_Minimap.GetViewRadius=nil end
    Minimap.GetZoom=function() return 5 end
    IsIndoors=function() return false end
    local cvars={minimapZoom="5",minimapInsideZoom="0",rotateMinimap="0"}
    local old=GetCVar
    GetCVar=function(name) return cvars[name] or old(name) end
    local shape
    GetMinimapShape=function() return shape end
    shape="ROUND"
    local g=H.guide("A",{settings=calm()})
    ctx.ok(g.Start({at(900,100,"Goal")})) -- north east, far out of view
    ctx.advance(1)
    local list=H.drawn(Minimap)
    local function far() local m,n=0,0 for _,d in ipairs(list) do if d.ink=="active" and d.round then m,n=math.max(m,math.sqrt(d.x^2+d.y^2)),n+1 end end return m,n end
    local reach,count=far()
    ctx.ok(reach<=64 and reach>50,reach);ctx.ok(count>=3,count)
    -- Out of view: the arrow at the edge points to the north east.
    local tip for _,d in ipairs(list) do if d.ink=="active" and not d.round then tip=d end end
    near(ctx,math.sqrt(tip.x^2+tip.y^2),58);near(ctx,tip.x,tip.y)
    shape="SQUARE";ctx.advance(1);list=H.drawn(Minimap)
    reach=far();ctx.ok(reach>70 and reach<=64*math.sqrt(2),reach)
    shape="CORNER-TOPLEFT";ctx.advance(1);list=H.drawn(Minimap);ctx.ok(far()>70)
    shape="CORNER-TOPRIGHT";ctx.advance(1);list=H.drawn(Minimap);ctx.ok(far()<=64)
    shape="SIDE-LEFT";ctx.advance(1);list=H.drawn(Minimap);ctx.ok(far()>70)
    shape="TRICORNER-BOTTOMLEFT";ctx.advance(1);list=H.drawn(Minimap);ctx.ok(far()>70)
    shape="TRICORNER-TOPLEFT";ctx.advance(1);list=H.drawn(Minimap);ctx.ok(far()<=64)
    shape="ROUND"
    -- A minimap that turns with the player.
    cvars.rotateMinimap="1";me.facing=math.rad(-45);ctx.advance(1)
    list=H.drawn(Minimap)
    for _,d in ipairs(list) do if d.ink=="active" and not d.round then tip=d end end
    near(ctx,tip.x,0);near(ctx,tip.y,58)
end)
test("use the right distance for each zoom, indoors too",function(ctx,me)
    Minimap:SetSize(140,140)
    if C_Minimap then C_Minimap.GetViewRadius=nil end
    local zoom,indoor=5,false
    Minimap.GetZoom=function() return zoom end
    IsIndoors=function() return indoor end
    local cvars={minimapZoom="5",minimapInsideZoom="0",rotateMinimap="0"}
    local old=GetCVar
    GetCVar=function(name) return cvars[name] or old(name) end
    local g=H.guide("A",{settings=calm()})
    ctx.ok(g.Start({at(540,500,"Goal")}))
    local function goal() local y for _,d in ipairs(H.drawn(Minimap)) do if d.size>19 then y=d.y end end return y end
    ctx.advance(1);near(ctx,goal(),40*140/133.33)
    zoom=0;cvars.minimapZoom="0";cvars.minimapInsideZoom="0";ctx.advance(1);near(ctx,goal(),40*140/466.67)
    indoor=true;ctx.advance(1);near(ctx,goal(),40*140/300)
    cvars.minimapZoom="3";ctx.advance(1);near(ctx,goal(),40*140/300) -- each zoom has its own number
    zoom=3;indoor=false;ctx.advance(1);near(ctx,goal(),40*140/266.67)
    C_Minimap=C_Minimap or {}
    C_Minimap.GetViewRadius=function() return 100 end
    ctx.advance(1);near(ctx,goal(),40*140/200)
end)
test("make no new textures while the player walks",function(ctx,me)
    local map=H.map(1411)
    local g=H.guide("A",{settings=calm()})
    ctx.ok(g.Start({at(900,500,"Goal")}))
    for i=1,20 do me.n=500+i;ctx.advance(.05) end
    local function count(parent) local n=0 for _,f in ipairs({parent:GetChildren()}) do n=n+select("#",f:GetRegions()) end return n end
    local before=count(map.canvas)+count(Minimap)
    for i=1,60 do me.n=520+i;ctx.advance(.05) end
    ctx.ok(count(map.canvas)+count(Minimap)<=before+2,"the pools grew")
end)
test("run a spark along the current leg unless motion is reduced",function(ctx,me)
    local map=H.map(1411)
    local calmly=false
    local g,_,saved=H.guide("A",{settings={provider="ltt",minimap=false},reducedMotion=function() return calmly end})
    ctx.ok(g.Start({at(900,500,"Goal")}));ctx.advance(.3)
    local function where() for _,d in ipairs(H.drawn(map.canvas)) do if d.ink=="line" then return d.y end end end
    local a=where();ctx.ok(a)
    ctx.advance(.5);near(ctx,where()-a,34) -- 68 units each second
    ctx.advance(10);ctx.ok(where()<=-60 and where()>=-300)
    calmly=true;g.Refresh();ctx.advance(.3);ctx.eq(where(),nil)
    calmly=false;g.Refresh();ctx.advance(.3);ctx.ok(where())
    saved.spark=false;g.Refresh();ctx.advance(.3);ctx.eq(where(),nil)
    saved.world=false;g.Refresh();ctx.advance(.3);ctx.eq(#H.drawn(map.canvas),0)
end)
test("never write to the maps of the game",function(ctx,me)
    local map=H.map(1411)
    for _,name in ipairs({"AddDataProvider","AcquirePin","SetMapID"}) do map[name]=function() error(name) end end
    local size=Minimap:GetWidth()
    local g=H.guide("A",{settings=calm()})
    ctx.ok(g.Start({at(900,500,"Goal")}));ctx.advance(.3)
    local seen=0
    for _,parent in ipairs({map.canvas,Minimap}) do
        for _,f in ipairs({parent:GetChildren()}) do
            local first=f:GetRegions()
            if first and first.ink then
                seen=seen+1
                for _,script in ipairs({"OnHide","OnShow","OnMouseDown","OnMouseUp","OnEnter"}) do ctx.eq(f:GetScript(script),nil) end
                ctx.ok(not f:IsMouseEnabled())
            end
        end
    end
    ctx.eq(seen,2)
    ctx.eq(Minimap:GetWidth(),size);ctx.eq(map.canvas:GetWidth(),800);ctx.eq(map:GetScript("OnHide"),nil)
end)
test("show the spark only where it is, from the first frame",function(ctx,me,lib)
    local map=H.map(1411)
    local function spark(parent) for _,d in ipairs(H.drawn(parent)) do if d.ink=="line" then return d end end end
    local g=H.guide("A",{settings={provider="ltt",minimap=false}})
    local function first(points)
        ctx.ok(g.Start(points));lib.guides.impl.Tick(.2)
        for _,f in ipairs({map.canvas:GetChildren()}) do for _,t in ipairs({f:GetRegions()}) do
            if t.ink=="line" and t:IsShown() then ctx.ok(t:GetPoint(1),"the spark has a place") end
        end end
        return spark(map.canvas)
    end
    local d=first({at(900,500,"Goal")});ctx.ok(d);near(ctx,d.x,400)
    ctx.advance(1);g.Stop();ctx.advance(.3);me.n,me.w=200,200
    d=first({at(200,900,"Goal")});near(ctx,d.y,-480)
    -- Most of a long leg is outside the minimap. The spark goes with it.
    g.Stop();me.n,me.w=500,500
    Minimap:SetSize(140,140)
    local h=H.guide("B",{settings={provider="ltt",world=false}})
    ctx.ok(h.Start({at(510,1900,"Goal")}))
    local spots,last,same={},nil,0
    for i=1,120 do
        me.n=500+i%2;ctx.advance(.05)
        local s=spark(Minimap)
        local where=s and ("%.1f %.1f"):format(s.x,s.y)
        same=where and where==last and same+1 or 0
        last=where
        ctx.ok(same<3,"the spark stands still at "..tostring(where))
        spots[where or "none"]=true
    end
    ctx.ok(spots.none,"it leaves the minimap")
end)
