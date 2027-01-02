-- #146: any window, panel, tracker or companion can have its own size and opacity, or follow the theme.
local ct=...
local function near(ctx,got,want,what) ctx.ok(type(got)=="number" and math.abs(got-want)<.02,what..": "..tostring(got).." is not "..want) end
local function library() UIParent:SetSize(1920,1080);return LibStub("LibThatThat-1.0") end
local function setup(lib,saved,look,more)
    local id="frostguard"
    local v={}
    v.themes=assert(lib.NewThemes({look=function() return look end,get=function() return id end,set=function(x) id=x end}))
    v.applied=0
    v.look=assert(lib.NewSurfaceLook({themes=(not more or more.themes~=false) and v.themes or nil,get=function(n) return saved[n] end,
        set=function(n,x) saved[n]=x end,applied=function(l) v.applied=v.applied+1;v.last=l end}))
    return v
end
local function texts(frame)
    local all={}
    local function find(f)
        for _,r in ipairs({f:GetRegions()}) do if r:GetObjectType()=="FontString" and r:IsVisible() and (r:GetText() or "")~="" then all[#all+1]=r end end
        for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then find(c) end end
    end
    find(frame)
    return all
end
local function named(frame,text) for _,r in ipairs(texts(frame)) do if r:GetText()==text then return r end end end
local function list(frame) local t={} for _,r in ipairs(texts(frame)) do t[#t+1]=r:GetText() end return table.concat(t,"\n") end

ct.test("surface look/bad input gives a reason",function(ctx)
    local lib=library()
    local function no(o,why) local v,reason=lib.NewSurfaceLook(o);ctx.eq(v,nil);ctx.eq(reason,why) end
    no(nil,"options");no({set=print},"get");no({get=print},"set");no({get=print,set=print,applied=1},"applied");no({get=print,set=print,themes={}},"themes")
    local v=assert(lib.NewSurfaceLook({get=print,set=print}))
    ctx.eq(select(2,v.Attach()),"frame");ctx.eq(select(2,v.Attach(UIParent)),"frame")
    ctx.eq(select(2,v.Attach(CreateFrame("Frame",nil,UIParent),1)),"surface");ctx.eq(select(2,v.NewSettings(UIParent,nil,1)),"options")
end)

ct.test("surface look/a panel with a tracker follows the theme or has its own values",function(ctx)
    local lib=library()
    local theme,saved={scale=1.5,opacity=.5,textOpacity=.6,iconOpacity=.7},{}
    local v=setup(lib,saved,theme)
    local panel,surface=assert(lib.NewPanel(UIParent))
    panel:SetSize(300,200);panel:SetPoint("CENTER")
    local t=assert(lib.NewTracker(panel,{rowHeight=20,search=false,expand=print,secondary=print,items=function()
        return {{id="a",title="A",trailing="1",expand={title="+",expanded=false},secondary={title="More",icon="more"}},
            {id="b",title="B",warning=true,secondary={title="Go"}}} end}))
    t.frame:SetPoint("TOPLEFT");assert(t.Refresh(300,200))
    local r1,r2=t.rows[1],t.rows[2]
    local function all(scale,bg,ink,icon,what)
        near(ctx,panel:GetScale(),scale,what.." scale");near(ctx,surface.fill:GetAlpha(),bg,what.." background")
        near(ctx,r1.fill:GetAlpha(),.32*bg,what.." row background")
        near(ctx,select(4,r1.title:GetTextColor()),ink,what.." title");near(ctx,select(4,r1.info:GetTextColor()),ink,what.." value")
        near(ctx,select(4,r2.title:GetTextColor()),ink,what.." warning");near(ctx,r2.secondary:GetAlpha(),ink,what.." text button")
        near(ctx,r1.expand:GetAlpha(),icon,what.." expand");near(ctx,r1.secondary:GetAlpha(),icon,what.." more")
        near(ctx,r2.sign.frame:GetAlpha(),icon,what.." sign")
    end
    all(1,1,1,1,"before")
    assert(v.look.Attach(panel,surface))
    all(1.5,.5,.6,.7,"theme");ctx.eq(v.look.Look().follow,true)
    near(ctx,(r1.title:GetTextColor()),v.themes.Style().text[1],"the theme color")
    theme.opacity,theme.scale=.25,1;v.themes.Refresh();ctx.advance(1)
    all(1,.25,.6,.7,"theme change")
    saved.follow,saved.scale,saved.opacity,saved.textOpacity,saved.iconOpacity=false,.5,0,.1,.3
    assert(v.look.Refresh());ctx.eq(v.applied,1);ctx.eq(v.last.scale,.5)
    all(.5,0,.2,.3,"own");ctx.eq(saved.textOpacity,.1,"the saved value changed")
    -- The theme still gives the colors.
    v.themes.Select("wildgrove");ctx.advance(1)
    all(.5,0,.2,.3,"other theme");near(ctx,(r1.title:GetTextColor()),v.themes.Style().text[1],"the new theme color")
    assert(t.Refresh(300,200));all(.5,0,.2,.3,"drawn again")
    for k in pairs(saved) do saved[k]=nil end
    theme.scale,theme.opacity,theme.textOpacity,theme.iconOpacity=nil,nil,nil,nil
    v.look.Refresh();all(1,1,1,1,"default again")
    panel:Hide()
end)

ct.test("surface look/windows, nested panels and frames without a theme",function(ctx)
    local lib=library()
    local saved={scale=.25,opacity=.4}
    local v=setup(lib,saved,{},{themes=false})
    local w=assert(lib.NewWindow({title="W",width=400,height=300,style={text={.1,.9,.1}},render=function() return 20 end}))
    w.Open();assert(v.look.Attach(w))
    near(ctx,w.frame:GetScale(),.25,"window");near(ctx,w.surface.fill:GetAlpha(),.4,"window background")
    near(ctx,(w.surface.text:GetTextColor()),.1,"the style of the window")
    local inner,surface=assert(lib.NewPanel(w.body))
    inner:SetSize(50,50);inner:SetPoint("TOPLEFT")
    saved.scale=2;v.look.Refresh();near(ctx,w.frame:GetScale(),2,"large window")
    local small=setup(lib,{scale=.5,opacity=.3},{},{themes=false})
    assert(small.look.Attach(inner,surface))
    near(ctx,inner:GetScale(),.5,"nested");near(ctx,surface.fill:GetAlpha(),.3,"nested background")
    local plain=CreateFrame("Frame",nil,UIParent);plain:SetSize(40,40);plain:SetPoint("CENTER")
    assert(small.look.Attach(plain));near(ctx,plain:GetScale(),.5,"plain frame")
    w.Close()
end)

ct.test("surface look/nothing changes without it",function(ctx)
    local lib=library()
    local v=setup(lib,{},{scale=1.5,opacity=.5,iconOpacity=.5})
    local panel,surface=assert(lib.NewPanel(UIParent,nil,v.themes.Style()))
    near(ctx,panel:GetScale(),1,"panel");near(ctx,surface.fill:GetAlpha(),1,"panel background")
    local host=CreateFrame("Frame",nil,UIParent);host:SetSize(300,500);host:SetPoint("LEFT",100,0)
    local c=assert(lib.NewCompanionWindow(host,{title="C",width=400,height=300,style=v.themes.Style()}))
    near(ctx,c.frame:GetScale(),1,"companion");near(ctx,c.surface.fill:GetAlpha(),.96,"companion background")
    ctx.eq(c.width,400);ctx.eq(c.height,300)
    local t=assert(lib.NewTracker(panel,{rowHeight=20,search=false,expand=print,items=function() return {{id="a",title="A",expand={title="+",expanded=false}}} end}))
    assert(t.Refresh(300,200));near(ctx,t.rows[1].expand:GetAlpha(),1,"icon");near(ctx,t.rows[1].fill:GetAlpha(),.32,"row")
    local s=assert(lib.NewLookSettings(UIParent,nil,{get=function() end,set=print}))
    s.frame:SetPoint("TOPLEFT");s.Refresh(600)
    ctx.ok(not list(s.frame):find("Follow the theme") and named(s.frame,"Background color"))
    host:Hide();s.frame:Hide()
end)

ct.test("surface look/a companion has a size and stays beside its host",function(ctx)
    local lib=library()
    local host=CreateFrame("Frame",nil,UIParent);host:SetSize(300,500);host:SetPoint("TOPLEFT",16,-100)
    local saved={}
    local v=setup(lib,saved,{},{themes=false})
    local c=assert(lib.NewCompanionWindow(host,{title="C",width=526,height=454,scroll=true}))
    assert(v.look.Attach(c))
    local function check(scale,what)
        ctx.ok(c.frame:IsVisible(),what.." is hidden")
        near(ctx,c.frame:GetScale(),scale,what)
        local s=c.frame:GetScale()
        ctx.ok(math.abs(c.frame:GetLeft()*s-host:GetRight()-6)<.1,what.." gap "..c.frame:GetLeft()*s-host:GetRight())
        ctx.ok(c.frame:GetRight()*s<=UIParent:GetRight()+.1 and c.frame:GetTop()*s<=UIParent:GetTop()+.1 and c.frame:GetBottom()*s>=-.1,what.." leaves the screen")
    end
    check(1,"default")
    for _,scale in ipairs({.25,.5,1,1.5,2}) do saved.scale=scale;v.look.Refresh();check(scale,"size "..scale) end
    ctx.eq(saved.scale,2)
    saved.scale=2.5;v.look.Refresh()
    -- Three quarters of the free space: 1920-316-6-16.
    check(math.min(2.5,.75*1582/526,1048/454),"the largest size");ctx.eq(saved.scale,2.5,"the saved size changed")
    ctx.ok(c.frame:GetWidth()==526 and c.frame:GetHeight()==454)
    -- Less room: the size drops to what fits, and the chosen size comes back with the room.
    saved.scale=1
    host:SetPoint("TOPLEFT",16,-100);host:SetWidth(1450);v.look.Refresh()
    check((1920-1466-6)/526,"narrow");ctx.eq(saved.scale,1)
    host:SetWidth(300);ctx.advance(.1);check(1,"room again")
    saved.scale=.5;host:SetWidth(1450);v.look.Refresh();check(.5,"a small size of the player")
    host:SetWidth(300)
    -- A low host: less height first, then a smaller scale.
    saved.scale=1;v.look.Refresh();host:SetHeight(300);c.Refresh()
    check(1,"low host");ctx.eq(c.frame:GetHeight(),300)
    host:SetHeight(500);c.Refresh();ctx.eq(c.frame:GetHeight(),454)
    host:Hide()
end)

ct.test("surface look/companions of different sizes share the space",function(ctx)
    local lib=library()
    local host=CreateFrame("Frame",nil,UIParent);host:SetSize(300,500);host:SetPoint("TOPLEFT",16,-100)
    local saved={scale=1.5}
    local v=setup(lib,saved,{},{themes=false})
    local a=assert(lib.NewCompanionWindow(host,{title="A",width=400,height=300}))
    local b=assert(lib.NewCompanionWindow(host,{title="B",width=400,height=300}))
    assert(v.look.Attach(a))
    local function left(x) return x.frame:GetLeft()*x.frame:GetScale() end
    local function right(x) return x.frame:GetRight()*x.frame:GetScale() end
    near(ctx,a.frame:GetScale(),1.5,"A");near(ctx,left(a),322,"A left");near(ctx,left(b),right(a)+6,"B beside A")
    near(ctx,b.frame:GetScale(),1,"B");ctx.ok(a.frame:IsVisible() and b.frame:IsVisible())
    saved.scale=2.5;v.look.Refresh()
    ctx.ok(a.frame:IsVisible() and b.frame:IsVisible(),"a large A hides B");ctx.ok(right(b)<=1920.1,"B leaves the screen")
    near(ctx,left(b),right(a)+6,"B beside a large A")
    a.Close();near(ctx,left(b),322,"B alone");a.Open()
    saved.scale=.25;v.look.Refresh();near(ctx,left(b),322+100+6,"B beside a small A")
    host:Hide()
end)

ct.test("surface look/the settings follow the theme until the player says no",function(ctx)
    local lib=library()
    local saved,theme={},{scale=1.5,opacity=.5}
    local v=setup(lib,saved,theme)
    local panel,surface=assert(lib.NewPanel(UIParent));panel:SetSize(200,100);panel:SetPoint("BOTTOMRIGHT")
    v.look.Attach(panel,surface)
    local s
    local function draw() s.Refresh(600) end
    s=assert(v.look.NewSettings(UIParent,draw,{fields={"scale","color","opacity","textOpacity","iconOpacity","locked"},move=print,resetPosition=print}))
    s.frame:SetPoint("TOPLEFT");s.frame:Show();draw()
    local function shows(text,want) ctx.eq(named(s.frame,text)~=nil,want,text) end
    shows("Follow the theme",true);shows("Use the size and opacity from the Theme tab.",true);shows("Lock position",true)
    shows("Size",false);shows("Text opacity",false);shows("Background color",false)
    local function check() 
        local function find(p) for _,c in ipairs({p:GetChildren()}) do if c:GetObjectType()=="CheckButton" and c:IsVisible() then return c end local x=find(c) if x then return x end end end
        return find(s.frame)
    end
    named(s.frame,"Default look"):GetParent():Click();ctx.eq(next(saved),nil)
    ctx.click(check());draw()
    ctx.eq(saved.follow,false);ctx.eq(saved.scale,1.5);ctx.eq(saved.opacity,.5);ctx.eq(saved.textOpacity,nil)
    for _,name in ipairs({"Size","Background opacity","Text opacity","Icon opacity","Lock position","Set how visible the text is."}) do shows(name,true) end
    saved.scale=.5;v.look.Refresh();near(ctx,panel:GetScale(),.5,"own")
    ctx.click(check());draw();ctx.eq(saved.follow,true);ctx.eq(saved.scale,.5,"the saved value waits");near(ctx,panel:GetScale(),1.5,"theme")
    shows("Size",false)
    theme.scale=2;ctx.click(check());draw();ctx.eq(saved.scale,.5,"the saved value comes back");near(ctx,panel:GetScale(),.5,"own again")
    ctx.click(named(s.frame,"Default look"):GetParent());draw()
    ctx.eq(saved.follow,true);ctx.eq(saved.scale,nil);ctx.eq(saved.opacity,nil);shows("Size",false);near(ctx,panel:GetScale(),2,"default")
    s.frame:Hide();panel:Hide()
    -- A player with values from before keeps them.
    local old=setup(lib,{scale=.8},theme);ctx.eq(old.look.Look().follow,false);ctx.eq(old.look.Look().scale,.8)
end)

ct.test("surface look/a companion without a background gets it back",function(ctx)
    local lib=library()
    local host=CreateFrame("Frame",nil,UIParent);host:SetSize(300,500);host:SetPoint("LEFT",100,0)
    for _,background in ipairs({0,.5}) do
        local saved={}
        local v=setup(lib,saved,{},{themes=false})
        local c=assert(lib.NewCompanionWindow(host,{title="C",width=400,height=300,background=background}))
        local fill,edge=c.surface.fill,c.surface.accent
        local function shows(want,what)
            for name,r in pairs({fill=fill,edge=edge}) do
                near(ctx,r:IsShown() and r:GetAlpha() or 0,want,what.." "..name.." of "..background)
            end
        end
        shows(background,"before");assert(v.look.Attach(c));shows(background,"attached")
        saved.opacity=.3;v.look.Refresh();shows(.3,"own")
        saved.opacity=0;v.look.Refresh();shows(0,"none")
        saved.opacity=.8;v.look.Refresh();shows(.8,"again")
        saved.opacity=nil;v.look.Refresh();shows(background,"default")
        c.Close()
    end
    host:Hide()
end)

-- The edge lines of a panel, without its fill.
local function lineAlpha(frame,fill)
    for _,r in ipairs({frame:GetRegions()}) do
        if r~=fill and r:GetObjectType()=="Texture" then return r:IsShown() and r:GetAlpha() or 0 end
    end
end
ct.test("surface look/a cleared opacity gives back what the addon set",function(ctx)
    local lib=library()
    for _,own in ipairs({{1,1},{.5,.4},{.7,0},{0,1}}) do
        local saved={}
        local v=setup(lib,saved,{},{themes=false})
        local panel,surface=assert(lib.NewPanel(UIParent))
        panel:SetSize(100,50);panel:SetPoint("CENTER")
        surface.fill:SetAlpha(own[1]);surface.fill:SetShown(own[1]>0);surface.edge(own[2],own[2]>0)
        local function shows(fill,edge,what)
            near(ctx,surface.fill:IsShown() and surface.fill:GetAlpha() or 0,fill,what.." fill")
            near(ctx,lineAlpha(panel,surface.fill),edge,what.." edge")
        end
        assert(v.look.Attach(panel,surface));shows(own[1],own[2],"attached")
        for _,n in ipairs({0,.8}) do
            saved.opacity=n;v.look.Refresh();shows(n,n,"own "..n)
            saved.opacity=nil;v.look.Refresh();shows(own[1],own[2],"cleared after "..n)
        end
        -- The addon changes its own look later.
        surface.fill:Show();surface.fill:SetAlpha(.3);surface.edge(.2,true)
        v.look.Refresh();shows(.3,.2,"a later change")
        saved.opacity=.9;v.look.Refresh();saved.opacity=nil;v.look.Refresh();shows(.3,.2,"cleared after a later change")
        panel:Hide()
    end
    local host=CreateFrame("Frame",nil,UIParent);host:SetSize(300,500);host:SetPoint("LEFT",100,0)
    local saved={}
    local v=setup(lib,saved,{},{themes=false})
    local c=assert(lib.NewCompanionWindow(host,{title="C",width=400,height=300}))
    assert(v.look.Attach(c));assert(c.SetBackground(.25))
    saved.opacity=.9;v.look.Refresh();saved.opacity=nil;v.look.Refresh()
    near(ctx,c.surface.fill:GetAlpha(),.25,"companion fill");near(ctx,c.surface.accent:GetAlpha(),.25,"companion edge")
    host:Hide()
end)

ct.test("surface look/a panel that is anchored to another frame keeps its anchors",function(ctx)
    local lib=library()
    local other=CreateFrame("Frame",nil,UIParent);other:SetSize(200,100);other:SetPoint("TOPLEFT",300,-200)
    local saved={}
    local v=setup(lib,saved,{},{themes=false})
    local function anchors(f)
        local t={}
        for i=1,f:GetNumPoints() do
            local p,to,q,x,y=f:GetPoint(i)
            t[i]=p..(to==other and "other" or "screen")..q..math.floor(x+.5).." "..math.floor(y+.5)
        end
        return table.concat(t,",")
    end
    local a,sa=assert(lib.NewPanel(UIParent));a:SetSize(100,50);a:SetPoint("TOPLEFT",other,"BOTTOMLEFT",0,-4)
    local b,sb=assert(lib.NewPanel(UIParent));b:SetPoint("TOPLEFT",100,-100);b:SetPoint("BOTTOMRIGHT",-100,100)
    for f,surface in pairs({[a]=sa,[b]=sb}) do
        local was=anchors(f)
        assert(v.look.Attach(f,surface));ctx.eq(anchors(f),was,"attached");ctx.eq(f:GetScale(),1)
        for _,n in ipairs({.5,1.25}) do
            saved.scale=n;v.look.Refresh();ctx.eq(anchors(f),was,"at "..n);near(ctx,f:GetScale(),n,"scale")
        end
        saved.scale=nil;v.look.Refresh();ctx.eq(anchors(f),was,"default");near(ctx,f:GetScale(),1,"default scale")
        f:Hide()
    end
    other:Hide()
end)

ct.test("surface look/a refused setting leaves the saved values as they were",function(ctx)
    local lib=library()
    for _,refused in ipairs({"textOpacity","follow"}) do
        local saved={scale=.5,follow=true}
        local s=assert(lib.NewLookSettings(UIParent,nil,{get=function(n) return saved[n] end,
            set=function(n,x) if n==refused and x~=nil then return false,"no" end;saved[n]=x end,
            theme=function() return {scale=1.5,opacity=.5,textOpacity=.6,iconOpacity=.7} end}))
        s.frame:SetPoint("TOPLEFT");s.Refresh(600)
        local function check(p) for _,c in ipairs({p:GetChildren()}) do
            if c:GetObjectType()=="CheckButton" and c:IsVisible() then return c end
            local x=check(c);if x then return x end end end
        ctx.click(check(s.frame))
        ctx.eq(saved.follow,true,refused);ctx.eq(saved.scale,.5,refused);ctx.eq(saved.opacity,nil,refused);ctx.eq(saved.iconOpacity,nil,refused)
        s.frame:Hide()
    end
end)

ct.test("surface look/the text opacity never goes below what shows",function(ctx)
    local lib=library()
    for _,minimum in ipairs({{opacity=.2},{textOpacity=.1},{textOpacity=.4}}) do
        local saved={textOpacity=0}
        local v=setup(lib,saved,{},{themes=false})
        local kept=minimum.textOpacity
        local seen
        local make=lib.NewLookSettings
        lib.NewLookSettings=function(p,r,o) seen=o;return make(p,r,o) end
        local s=assert(v.look.NewSettings(UIParent,nil,{minimum=minimum}))
        lib.NewLookSettings=make
        near(ctx,seen.minimum.textOpacity,math.max(.2,kept or 0),"minimum");ctx.eq(seen.minimum.opacity,minimum.opacity)
        ctx.eq(minimum.textOpacity,kept,"the table of the addon changed")
        s.frame:Hide()
    end
    local v=setup(lib,{},{},{themes=false})
    ctx.eq(select(2,v.look.NewSettings(UIParent,nil,{minimum=1})),"minimum")
    ctx.eq(select(2,v.look.NewSettings(UIParent,nil,{minimum={textOpacity="x"}})),"minimum")
end)

ct.test("surface look/one companion alone on a wide side gets its size back",function(ctx)
    local lib=library()
    for _,right in ipairs({true,false}) do
        local host=CreateFrame("Frame",nil,UIParent);host:SetSize(960,500)
        host:SetPoint("TOPLEFT",right and 360 or 600,-100)
        local saved={scale=1}
        local v=setup(lib,saved,{},{themes=false})
        local a=assert(lib.NewCompanionWindow(host,{title="A",width=450,height=300}))
        local b=assert(lib.NewCompanionWindow(host,{title="B",width=400,height=300}))
        assert(v.look.Attach(b))
        local c=assert(lib.NewCompanionWindow(host,{title="C",width=450,height=300}))
        b.Open()
        ctx.ok(b.frame:IsVisible() and not a.frame:IsVisible() and not c.frame:IsVisible(),"B is not alone")
        near(ctx,b.frame:GetScale(),1,"B on the "..(right and "right" or "left"))
        ctx.ok(b.frame:GetRight()<=1920.1 and b.frame:GetLeft()>=-.1,"B leaves the screen")
        ctx.ok(b.frame:GetLeft()>=host:GetRight() or b.frame:GetRight()<=host:GetLeft(),"B covers the host")
        saved.scale=.5;v.look.Refresh();near(ctx,b.frame:GetScale(),.5,"a small B")
        host:Hide()
    end
end)
