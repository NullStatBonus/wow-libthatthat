-- What an addon adds to the maps: labels, numbers, icons, circles, areas and lines.
local ct=...
local H=require("guide_helpers")
local at=H.at
local function test(name,run) ct.test("guide/notes "..name,H.fresh(run)) end
local function here(n,w,kind,title,more) local p=at(n,w,title,more); p.kind=kind; return p end
local function words(parent)
    local out={}
    for _,f in ipairs({parent:GetChildren()}) do
        for _,t in ipairs({f:GetRegions()}) do
            if f:IsVisible() and t:IsShown() and t.GetText and t.value then
                local point,_,_,x,y=t:GetPoint(1)
                out[#out+1]={text=t:GetText(),x=x,y=y,point=point,wide=t:GetStringWidth()}
            end
        end
    end
    return out
end
local function find(parent,text) for _,t in ipairs(words(parent)) do if t.text==text then return t end end end
local function square(n,w,r) return {at(n+r,w+r),at(n+r,w-r),at(n-r,w-r),at(n-r,w+r)} end
-- The size of all shaded triangles of one color.
local function shaded(list,name)
    local sum=0
    for _,d in ipairs(list) do
        if d.ink==name and not d.round then
            local x,y={},{}
            for i,k in ipairs({1,2,4,3}) do
                local a,b=d.t:GetVertexOffset(k)
                x[i],y[i]=a+(k<3 and -.5 or .5),b+((k==1 or k==3) and .5 or -.5)
            end
            local s=0
            for i=1,4 do local j=i%4+1; s=s+x[i]*y[j]-x[j]*y[i] end
            sum=sum+math.abs(s)/2
        end
    end
    return sum
end

test("show on the world map without a trip, and marks and lines on the minimap",function(ctx,me)
    local map=H.map(1411)
    Minimap:SetSize(140,140)
    local g,_,saved=H.guide("A",{settings={}})
    ctx.ok(g.SetNotes({here(700,700,"label","Low ford"),here(520,480,"number","First",{number=3}),here(480,520,"icon","Roost",{icon="flight"}),
        here(450,450,"icon","Gem",{icon=134400}),here(300,300,"circle","Patrol",{radius=60,danger=true}),
        {kind="area",title="Dig",points=square(200,800,50)},{kind="line",title="Road",points={at(500,400),at(540,400),at(540,300)}}}))
    ctx.advance(.5)
    local list=H.drawn(map.canvas)
    ctx.ok(find(map.canvas,"Low ford") and find(map.canvas,"3") and find(map.canvas,"Dig") and find(map.canvas,"Patrol"))
    -- 100 by 100 yards are 80 by 60 on this map.
    ctx.ok(math.abs(shaded(list,"area")-4800)<1,shaded(list,"area"))
    -- 24 corners fill a little less than the whole circle of 36.
    local circle=shaded(list,"danger");ctx.ok(circle>.97*math.pi*36^2 and circle<math.pi*36^2,circle)
    ctx.ok(H.count(list,"warning",function(d) return d.see==.28 end)>=5,"a danger circle has a hatch")
    ctx.ok(H.count(list,"areaEdge",function(d) return d.y<-250 and d.y>-310 and d.x>480 end)>=4,"the road has dots")
    ctx.ok(not (GameTooltip:IsShown()))
    local small=H.drawn(Minimap)
    ctx.ok(H.count(small,"flight")>=5);ctx.ok(H.count(small,"areaEdge")>0);ctx.eq(shaded(small,"area"),0)
    ctx.ok(find(Minimap,"3"));ctx.eq(find(Minimap,"Dig"),nil);ctx.eq(find(Minimap,"Low ford"),nil)
    saved.notes=false;g.Refresh();ctx.advance(.3)
    ctx.eq(#H.drawn(map.canvas),0);ctx.eq(#H.drawn(Minimap),0);ctx.eq(#words(map.canvas),0)
    saved.notes=nil;g.Refresh();ctx.advance(.3);ctx.ok(#H.drawn(map.canvas)>0)
    ctx.ok(g.SetNotes(nil));ctx.advance(.3);ctx.eq(#H.drawn(map.canvas),0)
end)
test("shade areas with a notch and still outline a crossed one",function(ctx,me)
    local map=H.map(1411)
    local g=H.guide("A")
    -- An L of 100 by 100 yards without one quarter.
    local shape={at(500,500),at(600,500),at(600,450),at(550,450),at(550,400),at(500,400)}
    ctx.ok(g.SetNotes({{kind="area",points=shape}}));ctx.advance(.3)
    ctx.ok(math.abs(shaded(H.drawn(map.canvas),"area")-3600)<1,shaded(H.drawn(map.canvas),"area"))
    local back={} for i=#shape,1,-1 do back[#back+1]=shape[i] end
    ctx.ok(g.SetNotes({{kind="area",points=back}}));ctx.advance(.3)
    ctx.ok(math.abs(shaded(H.drawn(map.canvas),"area")-3600)<1)
    ctx.ok(g.SetNotes({{kind="area",points={at(500,500),at(600,400),at(600,500),at(500,400)}}}));ctx.advance(.3)
    ctx.ok(H.count(H.drawn(map.canvas),"areaEdge")>=4)
end)
test("number the stops and keep labels off the route",function(ctx,me)
    local map=H.map(1411)
    local g=H.guide("A",{settings={provider="ltt",spark=false}})
    ctx.ok(g.Start({at(500,700,"Roost",{detail="Talk to the flight master"}),at(200,700,"Landing",{kind="flight"}),at(200,300,"Goal")}))
    ctx.ok(g.SetNotes({here(500,600,"label","On the line"),here(495,605,"label","Close to it")}));ctx.advance(.3)
    for _,text in ipairs({"1","2","3","Roost","Landing","Goal"}) do ctx.ok(find(map.canvas,text),text) end
    local list,all=H.drawn(map.canvas),words(map.canvas)
    for i,t in ipairs(all) do
        if not tonumber(t.text) then
            local left=t.point=="LEFT" and t.x or t.point=="RIGHT" and t.x-t.wide or t.x-t.wide/2
            for _,d in ipairs(list) do
                if d.ink=="active" and d.size<7 and d.size>6.5 then
                    ctx.ok(d.x<left-2 or d.x>left+t.wide+2 or math.abs(d.y-t.y)>8,t.text.." covers the route")
                end
            end
            for k,o in ipairs(all) do
                if k~=i and not tonumber(o.text) then
                    local l=o.point=="LEFT" and o.x or o.point=="RIGHT" and o.x-o.wide or o.x-o.wide/2
                    ctx.ok(l+o.wide<=left or l>=left+t.wide or math.abs(o.y-t.y)>=14,t.text.." covers "..o.text)
                end
            end
        end
    end
    -- The next trip point: the numbers go on.
    me.n,me.w=500,695;ctx.advance(.3)
    ctx.eq(find(map.canvas,"1"),nil);ctx.ok(find(map.canvas,"2"))
end)
test("hide a label without room and tell its text in the tooltip",function(ctx,me)
    local map=H.map(1411)
    map.ScrollContainer=CreateFrame("Frame",nil,map)
    local g=H.guide("A")
    local notes={}
    for i=1,30 do notes[i]=here(700+i%6*4,700+math.floor(i/6)*4,"label","A long name for this place "..i,{detail="Detail "..i}) end
    ctx.ok(g.SetNotes(notes));ctx.advance(.3)
    local shown=#words(map.canvas)
    ctx.ok(shown>=1 and shown<30,shown)
    local layer for _,f in ipairs({map.canvas:GetChildren()}) do layer=f end
    local k=layer:GetEffectiveScale()
    local focus=map.ScrollContainer
    GetMouseFoci=function() return {focus} end
    local x,y=(layer:GetLeft()+240)*k,(layer:GetTop()-180)*k
    GetCursorPosition=function() return x,y end
    ctx.advance(.3)
    ctx.ok(GameTooltip:IsOwned(layer) and GameTooltip:IsShown())
    ctx.ok(GameTooltipTextLeft1:GetText():find("A long name",1,true));ctx.ok(GameTooltipTextLeft2:GetText():find("Detail",1,true))
    focus=CreateFrame("Frame",nil,map);ctx.advance(.3) -- a pin of the game has the mouse
    ctx.ok(not GameTooltip:IsOwned(layer) or not GameTooltip:IsShown())
    focus=map.ScrollContainer;ctx.advance(.3);ctx.ok(GameTooltip:IsShown())
    map:Hide();ctx.advance(.3);ctx.ok(not GameTooltip:IsShown())
end)
test("check what the addon passes and copy it",function(ctx,me)
    local map=H.map(1411)
    local g=H.guide("A")
    ctx.eq(select(2,g.SetNotes(5)),"notes")
    for i,bad in ipairs({{kind="word"},here(1,1,"label"),here(1,1,"number","x"),here(1,1,"icon","x"),here(1,1,"circle","x",{radius=0}),
            {kind="area",points={at(1,1),at(2,2)}},{kind="line",points={at(1,1)}},{kind="line",points={at(1,1),{map=1429,x=0,y=0}}},
            here(1,1,"label",7),here(1,1,"circle","x",{radius=1/0})}) do
        local _,why,index=g.SetNotes({here(1,1,"label","Good"),bad})
        ctx.eq(why,"notes",i);ctx.eq(index,2)
    end
    local _,why,index=g.SetNotes({{kind="label",title="x",map=99999,x=0,y=0}})
    ctx.eq(why,"map");ctx.eq(index,1)
    ctx.advance(.3);ctx.eq(#H.drawn(map.canvas),0)
    local note=here(700,700,"label","Ford")
    ctx.ok(g.SetNotes({note}));note.title="Changed"
    ctx.advance(.3);ctx.ok(find(map.canvas,"Ford"))
    -- Notes of two addons show together. Each addon removes its own.
    local b=H.guide("B")
    ctx.ok(b.SetNotes({here(300,300,"label","Other")}));ctx.advance(.3)
    ctx.ok(find(map.canvas,"Ford") and find(map.canvas,"Other"))
    b.Release();ctx.advance(.3);ctx.ok(find(map.canvas,"Ford") and not find(map.canvas,"Other"))
end)
test("make no new textures while the player walks with the map open",function(ctx,me)
    local map=H.map(1411)
    local g=H.guide("A",{settings={provider="ltt"}})
    ctx.ok(g.SetNotes({here(700,700,"label","Ford"),{kind="area",title="Dig",points=square(200,800,50)},here(300,300,"circle","Patrol",{radius=60,danger=true})}))
    ctx.ok(g.Start({at(900,500,"Goal")}))
    local function count() local n=0 for _,p in ipairs({map.canvas,Minimap}) do for _,f in ipairs({p:GetChildren()}) do n=n+select("#",f:GetRegions()) end end return n end
    for i=1,20 do me.n=500+i;ctx.advance(.05) end
    local before=count()
    for i=1,60 do me.n=520+i;ctx.advance(.05) end
    ctx.ok(count()<=before+3,"the pools grew")
end)
