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
    -- 60 yards are 48 to the side and 36 up on this map. 24 corners fill a little less than that.
    local circle=shaded(list,"danger");ctx.ok(circle>.97*math.pi*48*36 and circle<math.pi*48*36,circle)
    local left,right,top,bottom=math.huge,-math.huge,-math.huge,math.huge
    for _,d in ipairs(list) do
        if d.ink=="danger" then
            for k=1,4 do
                local a,b=d.t:GetVertexOffset(k)
                a,b=d.x+a+(k<3 and -.5 or .5),d.y+b+((k==1 or k==3) and .5 or -.5)
                left,right,top,bottom=math.min(left,a),math.max(right,a),math.max(top,b),math.min(bottom,b)
            end
        end
    end
    ctx.eq(("%.1f %.1f"):format(right-left,top-bottom),"96.0 72.0")
    for _,d in ipairs(list) do
        if d.ink=="warning" and d.see==.28 then
            for k=1,4 do
                local a,b=d.t:GetVertexOffset(k)
                a,b=d.x+a+(k<3 and -.5 or .5)-560,d.y+b+((k==1 or k==3) and .5 or -.5)+420
                ctx.ok((a/48)^2+(b/36)^2<1.05,"the hatch stays inside")
            end
        end
    end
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
    ctx.ok(H.count(H.drawn(map.canvas),"areaEdge")>=4);ctx.eq(shaded(H.drawn(map.canvas),"area"),0)
    -- A star turns the same way at each corner and still crosses itself.
    local star={}
    for i=0,4 do local a=i*.8*math.pi;star[i+1]=at(500+100*math.cos(a),500+100*math.sin(a)) end
    ctx.ok(g.SetNotes({{kind="area",points=star}}));ctx.advance(.3)
    ctx.ok(H.count(H.drawn(map.canvas),"areaEdge")>=5);ctx.eq(shaded(H.drawn(map.canvas),"area"),0)
    -- This one crosses itself and can still be cut into triangles, which then lie on top of each other.
    ctx.ok(g.SetNotes({{kind="area",points={at(900,800),at(400,200),at(300,700),at(500,500),at(300,600)}}}));ctx.advance(.3)
    ctx.ok(H.count(H.drawn(map.canvas),"areaEdge")>=5);ctx.eq(shaded(H.drawn(map.canvas),"area"),0)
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
-- Every region of the layer, shown or not.
local function made(parent) local n=0;for _,f in ipairs({parent:GetChildren()}) do n=n+#{f:GetRegions()} end return n end
test("draw nothing for what lies outside the map, and all of what lies on its edge",function(ctx,me)
    local map=H.map(1411)
    local g=H.guide("A")
    ctx.ok(g.SetNotes({here(900,900,"label","Here")}));ctx.advance(.3)
    local few=made(map.canvas)
    local notes={here(900,900,"label","Here")}
    for i=1,20 do
        notes[#notes+1]=here(500,1500,"circle","Far",{radius=60,danger=i%2==0})
        notes[#notes+1]={kind="area",title="Far",points=square(500,1500,50)}
    end
    ctx.ok(g.SetNotes(notes));ctx.advance(.3)
    ctx.ok(made(map.canvas)<=few+8,made(map.canvas).." regions instead of "..few)
    -- The middle is outside, the edge is not.
    ctx.ok(g.SetNotes({here(500,1040,"circle","Edge",{radius=60}),{kind="area",title="Edge",points=square(200,1030,50)}}));ctx.advance(.3)
    local list=H.drawn(map.canvas)
    ctx.ok(H.count(list,"area",function(d) return d.y<-280 and d.y>-320 end)==12);ctx.ok(H.count(list,"areaEdge")==28)
end)
test("paint each addon with its own style",function(ctx,me)
    local map=H.map(1411)
    Minimap:SetSize(140,140)
    local red,green={1,0,0,.5},{0,1,0,.5}
    local a=H.guide("A",{settings={provider="ltt",spark=false},style={["guide.area.fill"]=red,["guide.area.edge"]=red,["guide.route.active"]=red,["text.primary"]=red}})
    local b=H.guide("B",{style={["guide.area.fill"]=green,["guide.area.edge"]=green,["guide.route.active"]=green,["text.primary"]=green}})
    local function colors(parent,name)
        local n,out=0,{}
        for _,d in ipairs(H.drawn(parent)) do
            if d.ink==name then
                local key=("%.0f%.0f%.0f"):format(d.t:GetVertexColor())
                if not out[key] then out[key]=true;out[#out+1]=key end
            end
        end
        table.sort(out)
        return table.concat(out," ")
    end
    local function text(value)
        for _,f in ipairs({map.canvas:GetChildren()}) do for _,t in ipairs({f:GetRegions()}) do
            if t.value==value and t:IsShown() then return ("%.0f%.0f%.0f"):format(t:GetTextColor()) end
        end end
    end
    local function dig(n,w) return {{kind="area",title="Dig "..n,points=square(n,w,50)},here(520,480,"number",nil,{number=3})} end
    ctx.ok(b.SetNotes(dig(200,800)));ctx.advance(.3);ctx.eq(colors(map.canvas,"area"),"010")
    ctx.ok(a.Start({at(900,500,"Goal")}));ctx.advance(.3)
    for _=1,2 do
        ctx.eq(colors(map.canvas,"area"),"010");ctx.eq(colors(map.canvas,"active"),"100");ctx.eq(colors(Minimap,"active"),"100");ctx.eq(colors(Minimap,"areaEdge"),"010")
        ctx.eq(text("Dig 200"),"010");ctx.eq(text("Goal"),"100")
        -- The trip changes its owner and the colors follow.
        ctx.ok(b.Start({at(900,500,"Goal")},{takeOver=true}));ctx.advance(.3)
        ctx.eq(colors(map.canvas,"area"),"010");ctx.eq(colors(map.canvas,"active"),"010");ctx.eq(colors(Minimap,"active"),"010")
        ctx.ok(a.Start({at(900,500,"Goal")},{takeOver=true}));ctx.advance(.3)
    end
    ctx.ok(a.SetNotes(dig(200,300)));a.Stop();ctx.advance(.3)
    ctx.eq(colors(map.canvas,"area"),"010 100");ctx.eq(text("Dig 200")~=nil,true)
end)
-- How often the layer on this frame draws again.
local function redraws(parent)
    local n={0}
    for _,f in ipairs({parent:GetChildren()}) do
        if not f:GetName() then
            local set=f.SetFrameLevel
            f.SetFrameLevel=function(...) n[1]=n[1]+1;return set(...) end
        end
    end
    return n
end
test("rest while the player walks on another continent than the map",function(ctx,me)
    local map=H.map(1429)
    local g=H.guide("A",{settings={minimap=false}})
    ctx.ok(g.SetNotes({{kind="label",title="Far",map=1429,x=.5,y=.5}}));ctx.advance(.3)
    ctx.ok(find(map.canvas,"Far"))
    local n=redraws(map.canvas)
    for i=1,20 do me.n=500+5*i;ctx.advance(.1) end
    ctx.eq(n[1],0)
    me.inst=0;ctx.advance(.3);ctx.ok(n[1]>=1,"the player arrives")
    local before=n[1];me.n=700;ctx.advance(.2);ctx.ok(n[1]>before)
end)
test("do no math for circles that the minimap cannot show",function(ctx,me)
    Minimap:SetSize(140,140)
    local g=H.guide("A")
    ctx.ok(g.SetNotes({here(510,510,"label","Here")}));ctx.advance(.3)
    local calls,cos=0,math.cos
    local function walk() calls=0;for i=1,10 do me.n=500+i%2;ctx.advance(.05) end return calls end
    math.cos=function(a) calls=calls+1;return cos(a) end
    local ok,why=pcall(function()
        local few=walk()
        local notes={here(510,510,"label","Here")}
        for i=1,20 do
            notes[#notes+1]=here(5,5+i,"circle","Far",{radius=60,danger=true})
            notes[#notes+1]=here(500,500+i,"circle","All around",{radius=3000})
        end
        ctx.ok(g.SetNotes(notes));ctx.advance(.3);ctx.eq(walk(),few)
        -- A ring that crosses the minimap still shows.
        ctx.ok(g.SetNotes({here(500,800,"circle","Near",{radius=290})}));ctx.advance(.3)
        ctx.ok(walk()>few);ctx.ok(H.count(H.drawn(Minimap),"areaEdge")>0)
    end)
    math.cos=cos
    if not ok then error(why,0) end
end)
test("never compare what the game hides under the cursor",function(ctx,me)
    local map=H.map(1411)
    -- Any look at the hidden frame is an error, as in the game.
    local trap={__eq=function() error("compared a hidden value") end}
    map.ScrollContainer=setmetatable({},trap)
    local hidden=setmetatable({},trap)
    issecretvalue=function(v) return rawequal(v,hidden) end
    local hit=map.ScrollContainer
    GetMouseFoci=function() return {hit} end
    local g=H.guide("A")
    ctx.ok(g.SetNotes({here(700,700,"label","Ford")}));ctx.advance(.3)
    local layer for _,f in ipairs({map.canvas:GetChildren()}) do layer=f end
    local x,y=(layer:GetLeft()+240)*layer:GetEffectiveScale(),(layer:GetTop()-180)*layer:GetEffectiveScale()
    GetCursorPosition=function() return x,y end
    ctx.advance(.3);ctx.ok(GameTooltip:IsOwned(layer) and GameTooltip:IsShown())
    hit=hidden;ctx.advance(.3);ctx.ok(not GameTooltip:IsShown())
    hit=map.ScrollContainer;ctx.advance(.3);ctx.ok(GameTooltip:IsShown())
    for _,name in ipairs({"GetLeft","GetTop","GetEffectiveScale"}) do
        local get=layer[name]
        layer[name]=function() return hidden end
        ctx.advance(.3);ctx.ok(not GameTooltip:IsShown(),name)
        layer[name]=get;ctx.advance(.3);ctx.ok(GameTooltip:IsShown(),name)
    end
    issecretvalue=nil
end)
