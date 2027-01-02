-- The settings of the guide: names, order, limits and what each one does.
local ct=...
local H=require("guide_helpers")
local at=H.at
local function test(name,run) ct.test("guide/settings "..name,H.fresh(run)) end
local function rows(frame)
    local all={}
    local function find(f)
        for _,r in ipairs({f:GetRegions()}) do
            if r:GetObjectType()=="FontString" and r:IsVisible() and r:GetTop() and (r:GetText() or "")~="" then all[#all+1]={t=r:GetText(),y=r:GetTop(),x=r:GetLeft(),r=r} end
        end
        for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then find(c) end end
    end
    find(frame)
    table.sort(all,function(a,b) if math.abs(a.y-b.y)>2 then return a.y>b.y end return a.x<b.x end)
    return all
end
local function named(frame,text) for _,e in ipairs(rows(frame)) do if e.t==text then return e.r:GetParent(),e.r end end end
-- Click a button, or the check box of a row.
local function press(ctx,frame,name)
    local b=named(frame,name)
    ctx.ok(b,name)
    if not b:IsObjectType("Button") then
        -- The label of a row is a button too.
        for _,c in ipairs({b:GetChildren()}) do if c:IsObjectType("Button") then b=c; break end end
    end
    if b:IsEnabled() then ctx.click(b) end
    ctx.advance(.3)
end
local function open(g,width)
    local v=assert(g.NewSettings(UIParent))
    v.frame:SetPoint("TOPLEFT");v.frame:Show();v.Refresh(width or 600)
    return v
end

test("show every choice once, in the order of the standard",function(ctx,me)
    local g=H.guide("A")
    for _,width in ipairs({600,360}) do
        local v=open(g,width)
        local all,at1=rows(v.frame),0
        for _,name in ipairs({"Show sample","Wayfinding","Who shows the way","When the game marker shows","Show arrow","Lines on world map",
                "Lines on minimap","Map notes","Spark","Take me back","Arrow look","Size","Opacity","Lock position","Move","Reset position","Default look",
                "Map look","World map size","Minimap size","Default sizes"}) do
            local found
            for i,e in ipairs(all) do if e.t==name and i>at1 then found=i; break end end
            ctx.ok(found,name.." at "..width);at1=found or at1
        end
        for _,e in ipairs(all) do ctx.ok(e.r:GetRight()<=v.frame:GetLeft()+width+1,e.t.." is cut") end
        v.frame:Hide()
    end
end)
test("change what the player sees",function(ctx,me,lib)
    local map=H.map(1411)
    local g,_,saved=H.guide("A",{settings={provider="ltt"}})
    ctx.ok(g.Start({at(900,500,"Goal")}));ctx.advance(.3)
    local v=open(g)
    local function click(name) press(ctx,v.frame,name) end
    click("Show arrow");ctx.eq(saved.arrow,false);ctx.ok(not lib.guides.arrow:IsVisible())
    click("Show arrow");ctx.eq(saved.arrow,nil);ctx.ok(lib.guides.arrow:IsVisible())
    click("Lines on world map");ctx.eq(saved.world,false);ctx.eq(#H.drawn(map.canvas),0)
    click("Lines on world map");ctx.ok(#H.drawn(map.canvas)>0)
    click("Lines on minimap");ctx.eq(saved.minimap,false);ctx.eq(#H.drawn(Minimap),0)
    click("Map notes");ctx.eq(saved.notes,false)
    click("Spark");ctx.eq(saved.spark,false)
    click("Take me back");ctx.eq(saved.back,true);click("Take me back");ctx.eq(saved.back,nil)
    -- The look is the size and the opacity. Who shows the way and what shows stay as the player chose.
    saved.scale,saved.opacity,saved.marker,saved.arrow,saved.world,saved.position=2,.5,"both",false,false,{point="CENTER",x=1,y=2}
    ctx.ok(g.Lock(false))
    click("Default look")
    ctx.eq(saved.scale,nil);ctx.eq(saved.opacity,nil);ctx.eq(g.Status().moving,false)
    ctx.eq(saved.provider,"ltt");ctx.eq(saved.marker,"both");ctx.eq(saved.position.x,1)
    for _,key in ipairs({"arrow","world","minimap","notes","spark"}) do ctx.eq(saved[key],false,key) end
    v.frame:Hide()
end)
-- The slider in the row with this title.
local function slider(frame,title)
    local best,near
    local _,label=named(frame,title)
    local function find(f)
        if f:GetObjectType()=="Slider" and f:IsVisible() then
            local d=math.abs(f:GetTop()-label:GetTop())
            if not near or d<near then best,near=f,d end
        end
        for _,c in ipairs({f:GetChildren()}) do find(c) end
    end
    find(frame)
    return best
end
test("size the maps, also over the size of the addon",function(ctx,me)
    local map=H.map(1411)
    local g,_,saved=H.guide("A",{settings={provider="ltt",spark=false,scale=2},mapScale=1.5})
    ctx.ok(g.Start({at(900,500,"Goal")}));ctx.advance(.3)
    local function size(parent) local m=0;for _,d in ipairs(H.drawn(parent)) do if d.round then m=math.max(m,d.size) end end return m end
    local usual=size(map.canvas)/1.5
    local v=open(g)
    ctx.advance(.1)
    local world,small=slider(v.frame,"World map size"),slider(v.frame,"Minimap size")
    ctx.ok(world and small and world~=small)
    ctx.eq(world:GetValue(),150);ctx.eq(small:GetValue(),150)
    local low,high=world:GetMinMaxValues()
    ctx.eq(low,50);ctx.eq(high,200);ctx.eq(world:GetValueStep(),5)
    -- The map is open and nothing moves.
    world:SetValue(100);ctx.advance(.3)
    ctx.eq(saved.worldScale,1,"100% is a choice of its own");ctx.eq(saved.minimapScale,nil)
    ctx.ok(math.abs(size(map.canvas)-usual)<.01)
    world:SetValue(200);ctx.advance(.3);ctx.eq(saved.worldScale,2);ctx.ok(math.abs(size(map.canvas)-2*usual)<.01)
    world:SetValue(150);ctx.advance(.3);ctx.eq(saved.worldScale,nil,"the size of the addon needs no saved choice")
    world:SetValue(50);small:SetValue(75);ctx.advance(.3)
    ctx.eq(saved.worldScale,.5);ctx.eq(saved.minimapScale,.75)
    press(ctx,v.frame,"Default look");ctx.eq(saved.scale,nil);ctx.eq(saved.worldScale,.5);ctx.eq(saved.minimapScale,.75)
    saved.scale=2
    press(ctx,v.frame,"Default sizes")
    ctx.eq(saved.worldScale,nil);ctx.eq(saved.minimapScale,nil);ctx.eq(saved.scale,2)
    ctx.eq(world:GetValue(),150);ctx.eq(small:GetValue(),150);ctx.ok(math.abs(size(map.canvas)-1.5*usual)<.01)
    v.frame:Hide()
end)
test("move, lock and sample from the buttons",function(ctx,me,lib)
    local g,_,saved=H.guide("A",{settings={position={point="CENTER",x=10,y=20}}})
    local v=open(g)
    ctx.advance(.1)
    local function click(name) press(ctx,v.frame,name) end
    click("Show sample");ctx.ok(lib.guides.arrow:IsVisible());ctx.ok(named(v.frame,"Hide sample"))
    click("Hide sample");ctx.ok(not lib.guides.arrow:IsVisible())
    click("Move");ctx.ok(lib.guides.arrow.mover:IsVisible());ctx.ok(named(v.frame,"Done moving"))
    -- Enter on the arrow changes the settings too.
    lib.guides.arrow.mover:GetScript("OnKeyDown")(lib.guides.arrow.mover,"ENTER");ctx.advance(.3)
    ctx.ok(named(v.frame,"Move"));ctx.ok(not lib.guides.arrow.mover:IsVisible())
    click("Lock position");ctx.ok(lib.guides.arrow.mover:IsVisible());click("Lock position");ctx.ok(not lib.guides.arrow.mover:IsVisible())
    click("Reset position");ctx.eq(saved.position,nil)
    click("Show sample");v.frame:Hide();ctx.advance(.3);ctx.ok(not lib.guides.arrow:IsVisible(),"the sample ends with its page")
end)
test("tell what Classic Era does not have",function(ctx,me)
    local g,_,saved=H.guide("A",{settings={provider="native"}})
    local v=open(g)
    local era=not H.native
    ctx.eq(named(v.frame,"Automatic")~=nil,era);ctx.eq(named(v.frame,"Game waypoint")~=nil,not era)
    -- Open the menu of each choice and pick.
    local function pick(now,entry)
        press(ctx,v.frame,now)
        local found=named(UIParent,entry)~=nil
        if found then press(ctx,UIParent,entry) end
        return found
    end
    pick("Hide the LTT arrow","Show both")
    ctx.eq(saved.marker,not era and "both" or nil)
    ctx.ok(pick(era and "Automatic" or "Game waypoint","LTT arrow"));ctx.eq(saved.provider,"ltt")
    if era then ctx.ok(pick("LTT arrow","Game waypoint (not on Classic Era)"));ctx.eq(saved.provider,"ltt")
    else ctx.ok(pick("LTT arrow","Automatic"));ctx.eq(saved.provider,nil) end
    v.frame:Hide()
end)
test("come as a tab and in another language",function(ctx,me,lib)
    local g=H.guide("A",{strings={Wayfinding="Wegfindung"}})
    local tab=assert(g.SettingsTab())
    ctx.eq(tab.id,"guide");ctx.eq(tab.title,"Guide")
    local page=assert(lib.NewTabbedPage({id="home",title="All",tabs={tab,{id="x",title="X",render=function() return 1 end}}}))
    local window=assert(lib.NewSettingsWindow({native=true,app="GuideTest",title="Guide test",pages={page}}))
    window.Open();ctx.advance(.3)
    ctx.ok(named(window.frame,"Wegfindung"));ctx.ok(named(window.frame,"Show sample"))
    window.Close()
    ctx.eq(select(2,g.NewSettings()),"parent");ctx.eq(select(2,g.NewSettings(UIParent,1)),"reflow")
    ctx.eq(select(2,g.NewSettings(UIParent,nil,1)),"options");ctx.eq(select(2,g.SettingsTab(1)),"options")
    g.Release()
    ctx.eq(select(2,g.NewSettings(UIParent)),"released");ctx.eq(select(2,g.SettingsTab()),"released")
end)
test("a released guide saves nothing more",function(ctx,me,lib)
    local g,_,saved=H.guide("A",{settings={provider="ltt",scale=2,opacity=.5,worldScale=2,minimapScale=.5,position={point="CENTER",x=1,y=2}}})
    local v=open(g)
    ctx.advance(.1)
    local world=slider(v.frame,"World map size")
    local buttons={}
    for _,name in ipairs({"Default sizes","Default look","Reset position","Show arrow","Show sample","Move"}) do
        local b=named(v.frame,name)
        if not b:IsObjectType("Button") then for _,c in ipairs({b:GetChildren()}) do if c:IsObjectType("Button") then b=c;break end end end
        buttons[name]=b
    end
    local before={};for k,x in pairs(saved) do before[k]=x end
    g.Release();ctx.advance(.3)
    ctx.ok(not v.frame:IsVisible(),"the form goes away");ctx.eq(lib.guides.views[v.frame],nil)
    -- A host that shows it again changes nothing either.
    v.frame:Show();v.Refresh(600)
    for _,b in pairs(buttons) do b:GetScript("OnClick")(b,"LeftButton") end
    world:SetValue(75);ctx.advance(.3)
    for k,x in pairs(before) do ctx.eq(saved[k],x,k) end
    for k in pairs(saved) do ctx.ok(before[k]~=nil,k) end
    ctx.ok(not (lib.guides.arrow and lib.guides.arrow:IsVisible()))
    v.frame:Hide()
end)
test("keep the language of the addon beside other options",function(ctx,me,lib)
    local g=H.guide("A",{strings={Wayfinding="Wegfindung",Guide="Wegweiser"}})
    local function form(o)
        local v=assert(g.NewSettings(UIParent,nil,o))
        v.frame:SetPoint("TOPLEFT");v.frame:Show();v.Refresh(600)
        local own,other=named(v.frame,"Wegfindung"),named(v.frame,"Autre")
        v.frame:Hide()
        return own~=nil,other~=nil
    end
    ctx.eq(select(1,form({})),true);ctx.eq(select(2,form({strings={Wayfinding="Autre"}})),true)
    local function page(o)
        local tab=assert(g.SettingsTab(o))
        local all=assert(lib.NewTabbedPage({id="home",title="All",tabs={tab,{id="x",title="X",render=function() return 1 end}}}))
        local window=assert(lib.NewSettingsWindow({native=true,app="GuideTest",title="Guide test",pages={all}}))
        window.Open();ctx.advance(.3)
        local own,other=named(window.frame,"Wegfindung"),named(window.frame,"Autre")
        window.Close()
        return tab.title,own~=nil and own~=false,other~=nil and other~=false
    end
    for _,o in ipairs({{},{after={}},{before={}}}) do
        local title,own=page(o);ctx.eq(title,"Wegweiser");ctx.ok(own)
        ctx.eq(o.strings,nil,"the table of the addon stays as it is")
    end
    local title,own,other=page({strings={Wayfinding="Autre"}});ctx.eq(title,"Guide");ctx.ok(other and not own)
    ctx.eq(select(2,g.NewSettings(UIParent,nil,{strings=1})),"strings");ctx.eq(select(2,g.SettingsTab({strings=1})),"strings")
end)
