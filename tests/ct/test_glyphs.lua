local ct=...
local function frame(width,height)
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetSize(width,height);f:SetPoint("CENTER")
    return f
end
local NAMES={"settings","close","more","search","lock","unlock","plus","minus","folder","folder-open",
    "chevron-left","chevron-right","chevron-up","chevron-down","help"}
local function near(ctx,a,b,why) ctx.ok(math.abs(a-b)<.01,(why or "").." "..tostring(a).." is not "..tostring(b)) end
-- Distance from the right and top edge of a frame.
local function edge(f,b) return f:GetRight()-b:GetRight(),f:GetTop()-b:GetTop() end

-- Record what each region was last painted with.
local function recorder()
    local seen,create=setmetatable({},{__mode="k"}),CreateFrame
    local function watch(region)
        local set=region.SetColorTexture
        region.SetColorTexture=function(self,...) seen[self]={...}; return set(self,...) end
        return region
    end
    CreateFrame=function(...)
        local f=create(...)
        local texture,line=f.CreateTexture,f.CreateLine
        f.CreateTexture=function(self,...) return watch(texture(self,...)) end
        f.CreateLine=function(self,...) return watch(line(self,...)) end
        return f
    end
    return seen,function() CreateFrame=create end
end

ct.test("glyphs/every name draws inside its frame at each size",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local f=frame(300,300)
    ctx.eq(select(2,lib.NewGlyph(nil,"close")),"parent");ctx.eq(select(2,lib.NewGlyph(f,"cog")),"glyph")
    ctx.eq(select(2,lib.NewGlyph(f,"close",4)),"size");ctx.eq(select(2,lib.NewGlyph(f,"close",0/0)),"size")
    for _,name in ipairs(NAMES) do
        for _,size in ipairs({16,32}) do
            local g=assert(lib.NewGlyph(f,name,size))
            ctx.eq(g.name,name);ctx.eq(g.frame:GetWidth(),size)
            local drawn=0
            for _,r in ipairs({g.frame:GetRegions()}) do
                if r:IsShown() then
                    drawn=drawn+1
                    if r:GetObjectType()=="Line" then
                        for _,get in ipairs({"GetStartPoint","GetEndPoint"}) do
                            local _,_,x,y=r[get](r)
                            ctx.ok(x>=0 and x<=size and y<=0 and y>=-size,name.." leaves its frame")
                        end
                    end
                end
            end
            ctx.ok(drawn>0,name.." draws nothing")
        end
    end
end)
ct.test("glyphs/a glyph changes its picture and follows the theme",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local f=frame(300,300)
    local db={}
    local themes=assert(lib.NewThemes({get=function() return db.theme end,set=function(id) db.theme=id end,themes={
        {id="a",title="A",style={surface={.05,.05,.05},icon={.2,.4,.6}}},{id="b",title="B",style={surface={.05,.05,.05},icon={.7,.4,.6}}},
        {id="c",title="C",style={surface={.05,.05,.05},icon={.3,.4,.6}}}}}))
    db.theme="a";themes.Refresh()
    assert(lib.SetStyle(f,themes.Style()))
    local function pick(id) assert(themes.Select(id)~=false);ctx.advance(1) end
    local seen,stop=recorder()
    local g=assert(lib.NewGlyph(f,"search"))
    local function shown(red,why)
        local n=0
        for _,r in ipairs({g.frame:GetRegions()}) do if r:IsShown() then
            n=n+1
            near(ctx,assert(seen[r],"a line without paint")[1],red,why)
        end end
        return n
    end
    ctx.ok(shown(.2,"first color")>10)
    ctx.eq(select(2,g.Set("cog")),"glyph");ctx.eq(g.name,"search")
    assert(g.Set("minus"));ctx.eq(shown(.2,"other glyph"),1)
    pick("b");shown(.7,"other theme")
    ctx.eq(select(2,g.SetColor({2,0,0})),"color")
    assert(g.SetColor({.9,0,0}));shown(.9,"own color")
    pick("c");shown(.9,"own color in another theme")
    assert(g.Set("lock"));shown(.9,"own color in another glyph")
    assert(g.SetColor(nil));shown(.3,"theme again")
    -- On a gold button the glyph is dark, like the label.
    local host=frame(120,30)
    assert(lib.SetButtonStyle(host,"gold"))
    local b=assert(lib.NewControl(host,{kind="button",title="Go",run=function() end})).frame
    while b and not b.buttonStyle do b=b:GetChildren() end
    g=assert(lib.NewGlyph(b,"plus",12))
    ctx.ok(shown(.16,"on gold")==2)
    stop()
end)
ct.test("glyphs/the gear is a picture that follows the theme and stays a picture",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local f=frame(300,300)
    local db={theme="a"}
    local themes=assert(lib.NewThemes({get=function() return db.theme end,set=function(id) db.theme=id end,themes={
        {id="a",title="A",style={surface={.05,.05,.05},icon={.2,.8,.8}}},
        {id="b",title="B",style={surface={.05,.05,.05},icon={.7,.8,.1},look={iconOpacity=.5}}}}}))
    themes.Refresh()
    assert(lib.SetStyle(f,themes.Style()))
    local g=assert(lib.NewGlyph(f,"settings"))
    local function gear(parts,red,alpha,why)
        local n=0
        for _,r in ipairs({g.frame:GetRegions()}) do if r:IsShown() then
            n=n+1
            ctx.eq(r:GetObjectType(),"Texture",why)
            ctx.ok(tostring(r:GetTexture()):upper():find("GEAR_64GREY",1,true) or tostring(r:GetTexture())=="311226",why.." lost its picture")
            local R,_,_,A=r:GetVertexColor()
            near(ctx,R,red,why);near(ctx,A,alpha*(n==3 and .5 or 1),why)
            ctx.eq(r:GetBlendMode(),n==1 and "BLEND" or "ADD",why)
        end end
        ctx.eq(n,parts,why)
    end
    gear(3,.2,1,"first theme")
    assert(themes.Select("b")~=false);ctx.advance(1)
    gear(3,.7,.5,"second theme")
    assert(g.SetColor({.9,0,0}));gear(3,.9,1,"own color")
    assert(g.Set("close"))
    local lines=0
    for _,r in ipairs({g.frame:GetRegions()}) do if r:IsShown() then lines=lines+1;ctx.eq(r:GetObjectType(),"Line") end end
    ctx.eq(lines,2)
    assert(g.Set("settings"));gear(3,.9,1,"gear again")
end)
ct.test("glyphs/title controls keep their places and only show what the addon asks for",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local f=frame(400,200)
    ctx.eq(select(2,lib.NewTitleControls(f,{})),"controls");ctx.eq(select(2,lib.NewTitleControls(f,{settings=1})),"settings")
    ctx.eq(select(2,lib.NewTitleControls(f,{lock={}})),"lock");ctx.eq(f:GetNumChildren(),0)
    local locked,calls=false,{}
    local function call(name) return function() calls[name]=(calls[name] or 0)+1 end end
    local v=assert(lib.NewTitleControls(f,{more=call("more"),settings=call("settings"),close=call("close"),
        lock={get=function() return locked end,set=function(on) locked=on end}}))
    ctx.eq(v.width,112)
    for i,name in ipairs({"close","settings","lock","more"}) do
        local b=v.buttons[name]
        local x,y=edge(f,b)
        near(ctx,x,4+(i-1)*28,name);near(ctx,y,4,name);ctx.eq(b:GetWidth(),24);ctx.eq(b:GetHeight(),24)
        ctx.click(b)
        if name~="lock" then ctx.eq(calls[name],1,name) end
    end
    ctx.eq(locked,true);ctx.eq(v.buttons.lock.glyph.name,"lock")
    locked=false;v.Refresh();ctx.eq(v.buttons.lock.glyph.name,"unlock")
    -- Without a lock the next one moves up. A quiet bar has no boxes.
    local g=frame(300,100)
    local q=assert(lib.NewTitleControls(g,{settings=call("settings"),quiet=true}))
    near(ctx,(edge(g,q.buttons.settings)),4);ctx.eq(q.buttons.close,nil);ctx.eq(q.width,28)
end)
ct.test("glyphs/windows place the controls and keep the old look without them",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    UIParent:SetSize(1920,1080)
    local function render() return 20 end
    ctx.eq(select(2,lib.NewWindow({title="A",render=render,controls={}})),"controls")
    ctx.eq(select(2,lib.NewWindow({title="A",render=render,controls={close=render}})),"controls")
    local old=assert(lib.NewWindow({title="Old",render=render}))
    ctx.eq(old.controls,nil);ctx.eq(old.close:GetText(),"×")
    local opened=0
    local w=assert(lib.NewWindow({title="New",render=render,controls={settings=function() opened=opened+1 end}}))
    w.Open();ctx.advance(.1)
    local x,y=edge(w.frame,w.controls.buttons.settings)
    near(ctx,x,32);near(ctx,y,4);near(ctx,w.controls.buttons.settings:GetRight()+4,w.close:GetLeft())
    ctx.click(w.controls.buttons.settings);ctx.eq(opened,1)
    ctx.click(w.close);ctx.ok(not w.frame:IsShown())
    local host=frame(400,400)
    ctx.eq(select(2,lib.NewCompanionWindow(host,{title="S",width=340,height=200,controls={settings=1}})),"controls")
    local closed=0
    local s=assert(lib.NewCompanionWindow(host,{title="Side",width=340,height=200,onClose=function() closed=closed+1 end,
        controls={settings=function() opened=opened+1 end}}))
    s.Open()
    near(ctx,(edge(s.frame,s.settings)),32);ctx.click(s.settings);ctx.eq(opened,2)
    ctx.click(s.close);ctx.eq(closed,1)
    -- The page arrows and the clear button of a search follow the window. Without it they stay as they were.
    for _,shared in ipairs({false,true}) do
        local p=assert(lib.NewCompanionWindow(frame(500,500),{title="Pages",width=340,height=300,onPage=function() end,
            closeStyle=shared and "glyph" or nil}))
        ctx.eq(p.next:GetText() or "",shared and "" or ">");ctx.eq(p.next.glyph and p.next.glyph.name,shared and "chevron-right" or nil)
        local s=assert(lib.NewControl(p.content,{kind="search",title="Search",get=function() return "" end,set=function() end}))
        ctx.eq(s.plus.glyph and s.plus.glyph.name,shared and "close" or nil)
    end
    local quick=assert(lib.NewCloseButton(host,{onClose=function() end,closeStyle="glyph"}))
    ctx.eq(quick.glyph.name,"close");near(ctx,(edge(host,quick)),4)
end)
ct.test("glyphs/a window decides for itself and keeps its older options",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    UIParent:SetSize(1920,1080)
    local function none() end
    local w=assert(lib.NewWindow({title="Main",width=500,height=500,render=function() return 20 end,controls={settings=none}}))
    w.Open()
    -- A side window without the option keeps every old symbol, also next to a window with glyphs.
    local plain=assert(lib.NewCompanionWindow(w.frame,{title="Side",width=340,height=300,onPage=none}))
    ctx.eq(plain.next:GetText(),">");ctx.eq(plain.next.glyph,nil);ctx.eq(plain.close:GetText(),"×")
    -- The older settings option stays when the addon asks for another control.
    local ran=0
    local side=assert(lib.NewCompanionWindow(w.frame,{title="Side",width=340,height=300,
        settings={title="Options",run=function() ran=ran+1 end},controls={more=none}}))
    side.Open();ctx.click(side.settings);ctx.eq(ran,1)
    near(ctx,(edge(side.frame,side.controls.buttons.more)),60)
    local s=assert(lib.NewSettingsWindow({native=true,app="Glyphs",title="Settings",closeStyle="glyph",
        pages={{id="home",title="A",render=function() return 20 end}}}))
    s.Open("home");ctx.advance(.1)
    local x,y=edge(s.frame,s.close)
    near(ctx,x,4);near(ctx,y,4)
    -- Addons share the copy windows of AceGUI by type, so each close button needs its own type.
    local types={}
    local gui={GetWidgetVersion=none,RegisterWidgetType=function(_,kind) types[#types+1]=kind end,Create=function() error("made") end,Release=none}
    for _,style in ipairs({"glyph","slate"}) do pcall(assert(lib.NewCopyWindow(gui,{closeStyle=style})).Show,"export","Title","data","Help") end
    ctx.same(types,{"LTT21CopyGlyph","LTT19Copy"})
end)
ct.test("glyphs/the tooltip of the lock changes with the click",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local f=frame(400,200)
    local on=false
    local v=assert(lib.NewTitleControls(f,{titles={lock="Hold",unlock="Free"},lock={get=function() return on end,set=function(x) on=x end}}))
    local b=v.buttons.lock
    b:GetScript("OnEnter")(b);ctx.eq(GameTooltipTextLeft1:GetText(),"Hold")
    ctx.click(b);ctx.eq(GameTooltipTextLeft1:GetText(),"Free")
end)
