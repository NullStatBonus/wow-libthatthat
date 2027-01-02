-- "Take me back": the path of this session, and the way back along it.
local ct=...
local H=require("guide_helpers")
local at=H.at
local function test(name,run)
    ct.test("guide/back "..name,H.fresh(function(ctx,me,lib)
        C_Map.GetBestMapForUnit=function() return me.inst==0 and 1429 or me.w and me.w>1000 and 1413 or 1411 end
        UnitOnTaxi=function() return me.taxi==true end
        run(ctx,me,lib)
    end))
end
-- Walk in a straight line at about 50 yards each second.
local function walk(ctx,me,n,w)
    local steps=math.ceil(math.max(math.abs(n-me.n),math.abs(w-me.w))/10)
    local dn,dw=(n-me.n)/steps,(w-me.w)/steps
    for _=1,steps do me.n,me.w=me.n+dn,me.w+dw;ctx.advance(.2) end
end
local function trail(lib,id) return lib.guides.members[id].trail end

test("records nothing until the player turns it on",function(ctx,me,lib)
    local g,_,saved=H.guide("A",{settings={provider="ltt"}})
    walk(ctx,me,600,500)
    ctx.eq(trail(lib,"A"),nil);ctx.eq(select(2,g.StartBack()),"disabled");ctx.eq(g.Status().trail,0)
    saved.back=true;g.Refresh()
    ctx.advance(.3);ctx.eq(select(2,g.StartBack()),"empty")
    walk(ctx,me,700,500);ctx.ok(#trail(lib,"A")>=4);ctx.eq(g.Status().trail,#trail(lib,"A"))
    saved.back=false;g.Refresh();ctx.advance(.3);ctx.eq(trail(lib,"A"),nil)
    for key in pairs(saved) do ctx.ok(key=="provider" or key=="back",key) end -- the path is never saved
end)
test("leads back around the same corner",function(ctx,me,lib)
    local g,log=H.guide("A",{settings={provider="ltt",back=true}})
    ctx.advance(.3)
    walk(ctx,me,800,500);walk(ctx,me,800,800)
    ctx.ok(g.StartBack());ctx.advance(.3)
    local s=g.Status()
    ctx.eq(s.back,true);ctx.eq(s.title,"Start of your path")
    ctx.ok(s.points>=2 and s.points<=4,s.points)
    ctx.ok(s.distance>560 and s.distance<620,s.distance)
    ctx.ok(lib.guides.arrow.meta:GetText():find("Return",1,true))
    walk(ctx,me,800,500);walk(ctx,me,510,500)
    ctx.eq(log[#log],"arrived")
    ctx.ok(#trail(lib,"A")<=2,"the way back shortens the path")
end)
test("cuts loops and starts again after a jump, a flight or another continent",function(ctx,me,lib)
    local g=H.guide("A",{settings={provider="ltt",back=true}})
    ctx.advance(.3)
    walk(ctx,me,600,500);local before=#trail(lib,"A")
    walk(ctx,me,600,600);walk(ctx,me,700,600);walk(ctx,me,700,500);walk(ctx,me,600,500)
    ctx.ok(#trail(lib,"A")<=before+1,#trail(lib,"A").." points after a loop")
    me.n=900;ctx.advance(.3);ctx.eq(#trail(lib,"A"),1)
    walk(ctx,me,960,500);ctx.ok(#trail(lib,"A")>1)
    me.taxi=true;ctx.advance(.3);ctx.eq(trail(lib,"A"),nil)
    me.taxi=nil;me.n=300;ctx.advance(.3);ctx.eq(#trail(lib,"A"),1)
    walk(ctx,me,400,500);me.inst=0;ctx.advance(.3);ctx.eq(#trail(lib,"A"),1)
    -- A dungeon gives no position. The path goes on outside.
    walk(ctx,me,500,500);local n=#trail(lib,"A")
    me.n=nil;ctx.advance(2);me.n=505;ctx.advance(.3);ctx.eq(#trail(lib,"A"),n)
end)
test("keeps a long path small",function(ctx,me,lib)
    local g=H.guide("A",{settings={provider="ltt",back=true}})
    me.n,me.w=10,10
    -- Rows 40 yards apart, so no row cuts another one.
    for row=0,24 do
        walk(ctx,me,row*40+10,row%2==0 and 990 or 10)
        if row<24 then walk(ctx,me,row*40+50,me.w) end
    end
    ctx.ok(#trail(lib,"A")<=600 and #trail(lib,"A")>300,#trail(lib,"A"))
end)
test("shows the path on the world map",function(ctx,me)
    local map=H.map(1411)
    local g,_,saved=H.guide("A",{settings={provider="ltt",back=true}})
    walk(ctx,me,700,500);ctx.advance(.3)
    ctx.ok(H.count(H.drawn(map.canvas),"arrived")>=5)
    -- The path is a line on the world map too. It goes on unseen.
    saved.world=false;g.Refresh();ctx.advance(.3);ctx.eq(#H.drawn(map.canvas),0)
    walk(ctx,me,800,500);ctx.ok(g.Status().trail>=8)
    saved.world=nil;g.Refresh();ctx.advance(.3);ctx.ok(H.count(H.drawn(map.canvas),"arrived")>=7)
end)
test("shows the path of the addon whose lines are on, whatever its name",function(ctx,me)
    local map=H.map(1411)
    for _,ids in ipairs({{"A","B"},{"B","A"}}) do
        me.n=500
        local a=H.guide(ids[1],{settings={back=true,world=false}})
        local b=H.guide(ids[2],{settings={back=true}})
        walk(ctx,me,700,500);ctx.advance(.3)
        ctx.ok(H.count(H.drawn(map.canvas),"arrived")>=5,ids[1])
        a.Release();b.Release();ctx.advance(.3)
    end
end)
test("needs no textures for a path outside the map",function(ctx,me)
    local map=H.map(1413)
    local g=H.guide("A",{settings={back=true}})
    walk(ctx,me,800,500);ctx.ok(g.Status().trail>=8)
    local n=0 for _,f in ipairs({map.canvas:GetChildren()}) do n=n+#{f:GetRegions()} end
    ctx.eq(n,0)
    map.id=1411;ctx.advance(.3);ctx.ok(H.count(H.drawn(map.canvas),"arrived")>=7)
end)
