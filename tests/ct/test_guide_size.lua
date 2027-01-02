-- The size of what the guide draws on the maps: dots, marks, numbers, words and borders, but never the ground.
local ct=...
local H=require("guide_helpers")
local at=H.at
local function test(name,run) ct.test("guide/size "..name,H.fresh(run)) end
-- One number for everything that a layer draws: places, sizes, corners, colors and words.
local function sign(parent)
    local sum,n,words=0,0,{}
    for i,d in ipairs(H.drawn(parent)) do
        local v=d.x*3+d.y*7+d.size*11+#d.ink*13+d.see*17
        if not d.round then for k=1,4 do local a,b=d.t:GetVertexOffset(k); v=v+a*k*19+b*k*23 end end
        sum,n=(sum+v*(i%7+1))%1000003,n+1
    end
    for _,f in ipairs({parent:GetChildren()}) do
        for _,t in ipairs({f:GetRegions()}) do
            if f:IsVisible() and t.value and t:IsShown() then
                local point,_,_,x,y=t:GetPoint(1)
                words[#words+1]=("%s:%s:%.1f:%.1f:%.1f"):format(t.value,point,x,y,select(2,t:GetFont()))
            end
        end
    end
    return ("%d %.2f"):format(n,sum),table.concat(words,",")
end
-- A route with a flight and every kind of note, on both maps.
local function scene(ctx,me,settings,more)
    local map=H.map(1411)
    Minimap:SetSize(140,140)
    if C_Minimap then C_Minimap.GetViewRadius=nil end
    Minimap.GetZoom=function() return 0 end
    IsIndoors=function() return false end
    settings.provider,settings.spark="ltt",false
    local o=more or {}
    o.settings=settings
    local g=H.guide("A",o)
    local function note(n,w,kind,title,extra) local p=at(n,w,title,extra); p.kind=kind; return p end
    ctx.ok(g.Start({at(560,500),at(600,540,"Roost"),at(700,800,"Landing",{kind="flight"}),at(800,700,"Goal")}))
    ctx.ok(g.SetNotes({note(430,560,"label","Ford"),note(450,430,"number","First",{number=12}),note(400,500,"icon","Gem",{icon=134400}),
        note(300,300,"circle","Patrol",{radius=60,danger=true}),{kind="area",title="Dig",points={at(250,850),at(250,750),at(150,750),at(150,850)}},
        {kind="line",title="Road",points={at(420,420),at(460,380),at(400,300)}}}))
    ctx.advance(1)
    local w,words=sign(map.canvas)
    local m,small=sign(Minimap)
    return w,m,words.."; "..small,map,g
end
-- The place of a corner. A shape is one unit wide before its corners move.
local function corner(d,i) local x,y=d.t:GetVertexOffset(i); return d.x+x+(i<3 and -.5 or .5),d.y+y+((i==1 or i==3) and .5 or -.5) end
-- The shapes of one color and opacity as text, with every corner.
local function shapes(parent,ink,see)
    local out={}
    for _,d in ipairs(H.drawn(parent)) do
        if d.ink==ink and not d.round and (not see or math.abs(d.see-see)<.01) then
            local s={}
            for i=1,4 do s[i]=("%.2f,%.2f"):format(corner(d,i)) end
            out[#out+1]=table.concat(s," ")
        end
    end
    return out
end
local function dots(parent,ink) local out={}; for _,d in ipairs(H.drawn(parent)) do if d.round and d.ink==ink then out[#out+1]=d end end; return out end
local function largest(list) local m=0; for _,d in ipairs(list) do m=math.max(m,d.size) end; return m end
local function texts(parent)
    local out={}
    for _,f in ipairs({parent:GetChildren()}) do for _,t in ipairs({f:GetRegions()}) do
        if f:IsVisible() and t.value and t:IsShown() then out[t.value]=t end
    end end
    return out
end
local function near(ctx,a,b,by,what) ctx.ok(a and math.abs(a-b)<=by,("%s: %s, not %s"):format(what or "",tostring(a),tostring(b))) end
local function height(t) return select(2,t:GetFont()) end
local function note(n,w,kind,title,extra) local p=at(n,w,title,extra); p.kind=kind; return p end

test("keeps the usual drawing without a choice",function(ctx,me)
    local w,m,words=scene(ctx,me,{})
    ctx.eq(w,"215 994095.84");ctx.eq(m,"34 990562.48")
    ctx.eq(words,"12:CENTER:456.0:-330.0:10.0,1:CENTER:354.0:-228.0:10.0,2:CENTER:172.0:-167.0:10.0,3:CENTER:254.0:-129.0:10.0,Goal:CENTER:240.0:-96.0:10.0,"
        .."Roost:RIGHT:350.0:-258.0:10.0,Landing:RIGHT:140.0:-170.0:10.0,Ford:LEFT:396.0:-330.0:10.0,Patrol:CENTER:560.0:-373.0:10.0,Dig:CENTER:160.0:-480.0:10.0,"
        .."Road:CENTER:496.0:-304.0:10.0; 12:CENTER:21.0:-15.0:10.0,1:CENTER:-26.0:42.0:10.0")
end)
test("keeps the usual drawing at 100% and with bad saved values",function(ctx,me)
    local hidden={}
    local old=issecretvalue
    issecretvalue=function(v) return v==hidden or old and old(v) or false end
    local settings={worldScale=1,minimapScale=1}
    local w,m,words,map,g=scene(ctx,me,settings)
    ctx.eq(w,"215 994095.84");ctx.eq(m,"34 990562.48")
    for _,bad in ipairs({"2",0/0,1/0,true,{},hidden}) do
        settings.worldScale,settings.minimapScale=bad,bad
        ctx.ok(g.Refresh());ctx.advance(.3)
        ctx.eq(sign(map.canvas),w,tostring(bad));ctx.eq(sign(Minimap),m,tostring(bad))
    end
    issecretvalue=old
end)
for _,percent in ipairs({50,200}) do
    local k=percent/100
    test("draws glyphs at "..percent.."% and leaves the ground alone",function(ctx,me)
        local settings={}
        local _,_,_,map,g=scene(ctx,me,settings)
        me.n=400;ctx.advance(.3)
        local area,danger=table.concat(shapes(map.canvas,"area"),"|"),table.concat(shapes(map.canvas,"danger"),"|")
        ctx.ok(#area>0 and #danger>0)
        local goal,small=largest(dots(map.canvas,"active")),largest(dots(Minimap,"active"))
        local edge=shapes(map.canvas,"areaEdge",1)
        ctx.ok(goal>0 and small>0 and #edge>0)
        settings.worldScale=k;ctx.ok(g.Refresh());ctx.advance(.3)
        near(ctx,largest(dots(map.canvas,"active")),goal*k,.01);near(ctx,largest(dots(Minimap,"active")),small,.01)
        ctx.eq(table.concat(shapes(map.canvas,"area"),"|"),area);ctx.eq(table.concat(shapes(map.canvas,"danger"),"|"),danger)
        settings.worldScale,settings.minimapScale=nil,k;ctx.ok(g.Refresh());ctx.advance(.3)
        near(ctx,largest(dots(map.canvas,"active")),goal,.01);near(ctx,largest(dots(Minimap,"active")),small*k,.01)
    end)
end
test("makes borders and gaps follow the size",function(ctx,me)
    local map=H.map(1411)
    local settings={provider="ltt",spark=false,minimap=false}
    local g=H.guide("A",{settings=settings})
    ctx.ok(g.SetNotes({{kind="area",title="Dig",points={at(250,850),at(250,750),at(150,750),at(150,850)}}}))
    ctx.ok(g.Start({at(500,100,"Goal")}))
    local function look(k)
        settings.worldScale=k;g.Refresh();ctx.advance(.3)
        local wide
        for _,d in ipairs(H.drawn(map.canvas)) do
            if d.ink=="areaEdge" and not d.round and not wide then
                local x1,y1=corner(d,1);local x2,y2=corner(d,2);local x3,y3=corner(d,3);local x4,y4=corner(d,4)
                local a=math.sqrt((x1-x2)^2+(y1-y2)^2);local b=math.sqrt((x1-x3)^2+(y1-y3)^2);local c=math.sqrt((x1-x4)^2+(y1-y4)^2)
                wide=math.min(a,b,c)
            end
        end
        local xs,dot={},0
        for _,d in ipairs(H.drawn(map.canvas)) do if d.round and d.ink=="active" and d.x<719 then xs[#xs+1]=d.x;dot=math.max(dot,d.size) end end
        table.sort(xs)
        local gap=math.huge
        for i=2,#xs do gap=math.min(gap,xs[i]-xs[i-1]) end
        return wide,gap,dot,xs[1]-400,xs[#xs]
    end
    local w1,g1,d1=look(nil)
    for _,k in ipairs({.5,2}) do
        local w,gap,d,first,last=look(k)
        near(ctx,w,w1*k,.01,"border at "..k);near(ctx,gap,g1*k,.01);near(ctx,d,d1*k,.01)
        ctx.ok(gap>d,"dots stay apart");ctx.ok(first>=15*k-.01,"the player stays clear");ctx.ok(720-last>=14*k-.01,"the stop stays clear")
    end
end)
test("stops to shrink words at 9",function(ctx,me)
    local settings={}
    local _,_,_,map,g=scene(ctx,me,settings)
    for _,c in ipairs({{.5,9},{.85,9},{.95,9.5},{2,20},{9,20},{.1,9}}) do
        settings.worldScale,settings.minimapScale=c[1],c[1];ctx.ok(g.Refresh());ctx.advance(.3)
        for _,layer in ipairs({map.canvas,Minimap}) do
            local n=0
            for value,t in pairs(texts(layer)) do n=n+1;near(ctx,height(t),c[2],.01,value.." at "..c[1]) end
            -- At 200% no number has room on this small minimap.
            ctx.ok(n>0 or layer==Minimap and c[2]==20,"words at "..c[1])
        end
    end
    -- The plate of a number is as large as its digits need, also where the rest is at half its size.
    settings.worldScale=.5;g.Refresh();ctx.advance(.3)
    local t=texts(map.canvas)["12"]
    local _,_,_,x,y=t:GetPoint(1)
    local left,right=x,x
    for _,d in ipairs(H.drawn(map.canvas)) do
        if d.x==x and d.y==y and not d.round then for i=1,4 do local cx=corner(d,i);left,right=math.min(left,cx),math.max(right,cx) end end
    end
    ctx.ok(right-left>=t:GetStringWidth(),"the digits stay inside their plate")
end)
test("starts with the size of the addon, and the player wins",function(ctx,me)
    local map=H.map(1411)
    local lib=LibStub("LibThatThat-1.0")
    local hidden={}
    local old=issecretvalue
    issecretvalue=function(v) return v==hidden or old and old(v) or false end
    for _,bad in ipairs({0,.49,2.01,-1,0/0,1/0,"1",true,hidden,{world=3},{minimap="1"},{world=1,minimap=0}}) do
        local g,why=lib.NewGuide({id="bad",title="bad",settings={},mapScale=bad})
        ctx.eq(g,nil);ctx.eq(why,"mapScale")
    end
    issecretvalue=old
    local function size(scale,settings)
        settings.provider,settings.spark="ltt",false
        local g=H.guide("A",{settings=settings,mapScale=scale})
        ctx.ok(g.Start({at(530,500,"Goal")}));ctx.advance(.6)
        local a,b=largest(dots(map.canvas,"active"))/19.5,largest(dots(Minimap,"active"))/19.5
        g.Release();ctx.advance(.3)
        return ("%.2f %.2f"):format(a,b)
    end
    ctx.eq(size(nil,{}),"1.00 1.00");ctx.eq(size(1.5,{}),"1.50 1.50")
    ctx.eq(size({world=.5,minimap=2},{}),"0.50 2.00");ctx.eq(size({world=1.5},{}),"1.50 1.00");ctx.eq(size({minimap=1.5},{}),"1.00 1.50")
    ctx.eq(size({},{}),"1.00 1.00")
    ctx.eq(size(1.5,{worldScale=1,minimapScale=.75}),"1.00 0.75");ctx.eq(size(1.5,{worldScale="x"}),"1.50 1.50")
end)
test("draws the notes of each addon at its own size",function(ctx,me)
    local map=H.map(1411)
    local a=H.guide("A",{settings={provider="ltt",spark=false,worldScale=2}})
    local b=H.guide("B",{settings={worldScale=.5}})
    ctx.ok(a.SetNotes({note(300,300,"number","Two",{number=2})}));ctx.ok(b.SetNotes({note(300,700,"number","Seven",{number=7})}))
    ctx.ok(a.Start({at(800,500,"Goal")}));ctx.advance(.3)
    local t=texts(map.canvas)
    near(ctx,height(t["2"]),20,.01);near(ctx,height(t["7"]),9,.01);near(ctx,height(t.Goal),20,.01)
    near(ctx,largest(dots(map.canvas,"active")),39,.01)
    -- The trip of the other addon has the size of the other addon.
    a.Stop();ctx.ok(b.Start({at(800,500,"Goal")}));ctx.advance(.3)
    near(ctx,largest(dots(map.canvas,"active")),9.75,.01)
    t=texts(map.canvas);near(ctx,height(t["2"]),20,.01);near(ctx,height(t["7"]),9,.01)
end)
test("keeps large shapes inside a round and a square minimap",function(ctx,me)
    local shape="ROUND"
    GetMinimapShape=function() return shape end
    local settings={minimapScale=2}
    local _,_,_,_,g=scene(ctx,me,settings)
    for _,kind in ipairs({"ROUND","SQUARE"}) do
        shape=kind
        local seen=0
        for step=0,35 do
            me.facing=step/36*2*math.pi
            me.n,me.w=430+step*9,420+step*9
            ctx.advance(.6)
            for _,d in ipairs(H.drawn(Minimap)) do
                seen=seen+1
                local far=0
                if d.round then
                    far=(kind=="ROUND" and math.sqrt(d.x^2+d.y^2) or math.max(math.abs(d.x),math.abs(d.y)))+d.size/2
                else
                    for i=1,4 do
                        local x,y=corner(d,i)
                        far=math.max(far,kind=="ROUND" and math.sqrt(x^2+y^2) or math.max(math.abs(x),math.abs(y)))
                    end
                end
                if far>68.01 then error(("%s: %s is at %.1f in step %d"):format(kind,d.ink,far,step)) end
            end
        end
        ctx.ok(seen>200)
    end
end)
test("hides a large number that would cover something more important",function(ctx,me)
    local map=H.map(1411)
    local settings={provider="ltt",spark=false}
    local g=H.guide("A",{settings=settings})
    ctx.ok(g.Start({at(700,500,"One"),at(712,520,"Two"),at(724,500,"Three"),at(900,300,"Goal")}))
    ctx.ok(g.SetNotes({note(700,500,"number","Same place",{number=77}),note(500,500,"number","Under the player",{number=88})}))
    ctx.advance(.3)
    local t=texts(map.canvas)
    for _,n in ipairs({"1","2","3","4","77","88"}) do ctx.ok(t[n],n.." at 100%") end
    settings.worldScale=2;g.Refresh();ctx.advance(.3)
    t=texts(map.canvas)
    ctx.ok(t["1"],"the current stop keeps its number");ctx.ok(t["4"])
    for _,n in ipairs({"2","3","77","88"}) do ctx.eq(t[n],nil,n.." hides") end
    -- What is hidden does not answer the mouse.
    GetMouseFoci=function() return {map} end
    GetCursorPosition=function() local k=map.canvas:GetEffectiveScale();return (map.canvas:GetLeft()+400)*k,(map.canvas:GetTop()-180)*k end
    ctx.advance(.3);ctx.ok(GameTooltip:IsShown());ctx.eq(GameTooltipTextLeft1:GetText(),"One")
    -- The ring of the current stop lies on top of the others.
    local function top(x,y) local best=-99;for _,d in ipairs(H.drawn(map.canvas)) do if math.abs(d.x-x)<.01 and math.abs(d.y-y)<.01 and d.round then best=math.max(best,select(2,d.t:GetDrawLayer())) end end return best end
    ctx.ok(top(400,-180)>top(384,-172.8))
end)
test("answers the mouse in the drawn size",function(ctx,me)
    local map=H.map(1411)
    local settings={spark=false}
    local g=H.guide("A",{settings=settings})
    ctx.ok(g.SetNotes({note(300,300,"number","Well",{number=5})}));ctx.advance(.3)
    GetMouseFoci=function() return {map} end
    GetCursorPosition=function() local k=map.canvas:GetEffectiveScale();return (map.canvas:GetLeft()+560+18)*k,(map.canvas:GetTop()-420)*k end
    ctx.advance(.3);ctx.ok(not GameTooltip:IsShown())
    settings.worldScale=2;g.Refresh();ctx.advance(.3);ctx.ok(GameTooltip:IsShown())
    settings.worldScale=.5;g.Refresh();ctx.advance(.3);ctx.ok(not GameTooltip:IsShown())
end)
test("scales the spark with the route",function(ctx,me)
    local map=H.map(1411)
    local settings={provider="ltt"}
    local g=H.guide("A",{settings=settings})
    ctx.ok(g.Start({at(800,500,"Goal")}))
    local function spark() local m=0;for _,f in ipairs({map.canvas:GetChildren()}) do for _,t in ipairs({f:GetRegions()}) do
        if t.ink=="rim" and t:IsShown() and select(2,t:GetDrawLayer())==-2 then for i=1,4 do m=math.max(m,math.abs((t:GetVertexOffset(i)))) end end end end return m end
    ctx.advance(.3);local usual=spark();ctx.ok(usual>7)
    settings.worldScale=2;g.Refresh();ctx.advance(.3);near(ctx,spark()-.5,(usual-.5)*2,1.01)
end)
test("decides what hides without looking at the order of the addons",function(ctx,me)
    local map=H.map(1411)
    for _,ids in ipairs({{"A","B"},{"B","A"}}) do
        local a=H.guide(ids[1],{settings={minimap=false}})
        local b=H.guide(ids[2],{settings={worldScale=2,minimap=false}})
        ctx.ok(a.SetNotes({note(300,300,"number",nil,{number=3}),note(300,310,"number",nil,{number=4})}))
        ctx.ok(b.SetNotes({note(300,800,"number",nil,{number=7})}));ctx.advance(.3)
        local t=texts(map.canvas)
        ctx.ok(t["3"] and t["7"],ids[1]);ctx.eq(t["4"],nil,ids[1])
        a.Release();b.Release();ctx.advance(.3)
    end
end)
test("an addon that draws nothing here changes nothing",function(ctx,me)
    local map=H.map(1411)
    local a=H.guide("A",{settings={provider="ltt",world=false,minimap=false,worldScale=2,minimapScale=2}})
    local b=H.guide("B")
    ctx.ok(b.SetNotes({note(480,480,"number",nil,{number=3}),note(480,487,"number",nil,{number=4})}))
    ctx.ok(a.Start({at(800,500,"Goal")}));ctx.advance(.3)
    for _,layer in ipairs({map.canvas,Minimap}) do local t=texts(layer);ctx.ok(t["3"] and t["4"]) end
end)
test("small numbers beside a large addon keep clear of each other",function(ctx,me)
    local map=H.map(1411)
    local a=H.guide("A",{settings={worldScale=.5}})
    local b=H.guide("B",{settings={worldScale=2}})
    ctx.ok(a.SetNotes({note(300,300,"number",nil,{number=3}),note(300,317,"number",nil,{number=4})}))
    ctx.ok(b.SetNotes({note(300,800,"number",nil,{number=7})}));ctx.advance(.3)
    local t=texts(map.canvas);ctx.ok(t["3"] and t["7"]);ctx.eq(t["4"],nil)
end)
test("the number of a stop wins over a number of any addon",function(ctx,me)
    local map=H.map(1411)
    Minimap:SetSize(140,140)
    for _,ids in ipairs({{"A","B"},{"B","A"}}) do
        local a=H.guide(ids[1],{settings={provider="ltt",spark=false,worldScale=2}})
        local b=H.guide(ids[2])
        ctx.ok(a.Start({at(850,500,"One"),at(700,300,"Two"),at(300,300,"Goal")}))
        ctx.ok(b.SetNotes({note(670,240,"number","Note",{number=77})}));ctx.advance(.3)
        local t=texts(map.canvas)
        for _,n in ipairs({"1","2","3"}) do ctx.ok(t[n],n) end
        ctx.eq(t["77"],nil)
        -- Without the trip the note has its place.
        a.Stop();ctx.advance(.3);ctx.ok(texts(map.canvas)["77"])
        a.Release();b.Release();ctx.advance(.3)
    end
end)
