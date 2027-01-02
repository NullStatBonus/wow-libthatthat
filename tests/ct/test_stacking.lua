-- Other addons share the client's frame layers. LTT surfaces must stay whole
-- and must not drop below those addons when another LTT window opens.
local ct=...

local function foreign(level,strata)
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetFrameStrata(strata)
    f:SetFrameLevel(level)
    f:SetAllPoints(UIParent)
    return f
end

ct.test("stacking/ A panel on the screen stays in one piece and rises when shown or clicked",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local panel=assert(lib.NewPanel(UIParent))
    ctx.ok(panel:GetEffectivelyFlattensRenderLayers(),"panel paint can mix with another addon")
    ctx.ok(panel:IsToplevel(),"a click does not bring the panel forward")
    ctx.eq(panel:GetFrameStrata(),"MEDIUM","the default layer changed")
    local raised=0
    hooksecurefunc(panel,"Raise",function() raised=raised+1 end)
    panel:Hide(); panel:Show()
    ctx.eq(raised,1)
end)

ct.test("stacking/ A panel inside another frame keeps the stacking of its owner",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local panel=assert(lib.NewPanel(CreateFrame("Frame",nil,UIParent)))
    ctx.ok(not panel:IsToplevel() and not panel:GetFlattensRenderLayers())
end)

ct.test("stacking/ Opening a second window does not drop the first one below another addon",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function open(title)
        local w=assert(lib.NewWindow({title=title,width=500,height=300,render=function() return 40 end}))
        w.Open()
        return w
    end
    local a=open("A")
    local other=foreign(200,"DIALOG")
    a.frame:SetFrameLevel(300)
    local b=open("B")
    ctx.ok(a.frame:GetFrameLevel()>other:GetFrameLevel())
    ctx.ok(b.frame:GetFrameLevel()-a.frame:GetFrameLevel()>=32)
    local below
    for _=1,400 do
        a.frame:Hide(); a.frame:Show(); b.frame:Hide(); b.frame:Show()
        below=below or math.min(a.frame:GetFrameLevel(),b.frame:GetFrameLevel())<=other:GetFrameLevel()
    end
    ctx.ok(not below,"a window dropped below another addon")
    ctx.ok(b.frame:GetFrameLevel()<300,"levels grow when the player switches windows")
    other:SetFrameLevel(4500)
    a.frame:SetFrameLevel(4990)
    b.frame:Hide(); b.frame:Show()
    ctx.ok(math.min(a.frame:GetFrameLevel(),b.frame:GetFrameLevel())>4500,"a high addon covers the windows")
    -- An addon over a background window stays over it, with all of its parts under the raised one.
    local part=CreateFrame("Frame",nil,other)
    other:SetFrameLevel(6000)
    part:SetFrameLevel(6050)
    b.frame:Hide(); b.frame:Show()
    ctx.ok(a.frame:GetFrameLevel()<6000 and b.frame:GetFrameLevel()>6050,"the order against another addon changed")
    ctx.ok(b.frame:GetFrameLevel()<9000,"levels grow without a limit")
    ctx.ok(b.frame:GetFrameLevel()-a.frame:GetFrameLevel()>=32)
end)

ct.test("stacking/ A question or a nested frame from another addon does not lower LTT windows",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function open(o)
        o.width,o.height,o.render=500,300,function() return 40 end
        local w=assert(lib.NewWindow(o))
        w.Open()
        return w.frame
    end
    local a=open({title="A"})
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetFrameStrata("MEDIUM")
    local other=CreateFrame("Frame",nil,parent)
    other:SetFrameStrata("DIALOG")
    other:SetFrameLevel(200)
    a:SetFrameLevel(300)
    local b=open({title="B"})
    ctx.ok(a:GetFrameLevel()>200 and b:GetFrameLevel()>a:GetFrameLevel())
    local before=b:GetFrameLevel()
    local ask=open({title="Sure?",decision=true})
    ctx.eq(ask:GetFrameStrata(),"FULLSCREEN_DIALOG")
    ctx.eq(b:GetFrameLevel(),before,"a question moved another window")
end)

ct.test("stacking/ A window opens when the client protects what another addon's frame answers",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local hidden={}
    local function open(title)
        local w=assert(lib.NewWindow({title=title,width=500,height=300,render=function() return 40 end}))
        w.Open()
        return w.frame
    end
    local a=open("A")
    local other=foreign(200,"DIALOG")
    local saved=issecretvalue
    issecretvalue=function(v) return v==hidden or v==777 end
    for _,name in ipairs({"IsVisible","IsForbidden","GetFrameStrata","GetFrameLevel"}) do
        local f=foreign(300,"DIALOG")
        if name~="GetFrameLevel" then CreateFrame("Frame",nil,f) end -- the simulator adds its parent's level
        local inner=CreateFrame("Frame",nil,other)
        -- The simulator does arithmetic with levels, so the protected level is a number.
        f[name]=function() return name=="GetFrameLevel" and 777 or hidden end
        inner[name]=f[name]
    end
    local ok,b=pcall(open,"B")
    local foci=GetMouseFoci
    local part={IsForbidden=function() return false end,GetParent=function() return hidden end}
    local clicked=true
    for _,hit in ipairs({hidden,part}) do
        GetMouseFoci=function() return {hit} end
        clicked=pcall(ctx.fire,"GLOBAL_MOUSE_DOWN","LeftButton") and clicked
    end
    GetMouseFoci=foci
    issecretvalue=saved
    ctx.ok(ok,tostring(b))
    ctx.ok(clicked,"a click on a protected frame failed")
    ctx.ok(b:GetFrameLevel()>a:GetFrameLevel() and b:GetFrameLevel()>300,"the new window is not on top")
    ctx.ok(b:GetFrameLevel()<777,"a protected level moved the window")
end)

ct.test("stacking/ A root frame of an addon can stay in one piece",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function addon()
        local root=CreateFrame("Frame",nil,UIParent)
        root:SetSize(200,100);root:SetPoint("CENTER");root:EnableMouse(true)
        local panel=assert(lib.NewPanel(root))
        panel:SetAllPoints()
        return root,panel
    end
    local a,inA=addon()
    local b,inB=addon()
    ctx.ok(not a:IsToplevel() and not inA:GetEffectivelyFlattensRenderLayers(),"the default changed")
    assert(lib.SetOnePiece(a));assert(lib.SetOnePiece(b))
    ctx.ok(a:IsToplevel() and b:IsToplevel(),"a click does not bring it forward")
    ctx.ok(inA:GetEffectivelyFlattensRenderLayers() and inB:GetEffectivelyFlattensRenderLayers(),"the two can mix")
    for _,front in ipairs({a,b,a}) do
        front:Hide();front:Show()
        ctx.moveCursor();ctx.moveCursor(front)
        ctx.ok(GetMouseFoci()[1]==front,"the shown frame is not in front")
    end
    -- A second call changes nothing.
    assert(lib.SetOnePiece(a))
    local raised=0
    hooksecurefunc(a,"Raise",function() raised=raised+1 end)
    a:Hide();a:Show()
    ctx.eq(raised,1)
    for _,bad in ipairs({false,UIParent,{}}) do ctx.eq(select(2,lib.SetOnePiece(bad)),"frame") end
    a.IsProtected=function() return true end
    ctx.combat(true)
    ctx.eq(select(2,lib.SetOnePiece(a)),"combat")
    a:Hide();a:Show()
    ctx.eq(raised,1,"a protected frame moved in combat")
    ctx.combat(false)
end)

local layers={BACKGROUND=1,LOW=2,MEDIUM=3,HIGH=4,DIALOG=5,FULLSCREEN=6,FULLSCREEN_DIALOG=7,TOOLTIP=8}
local function over(a,b)
    local x,y=layers[a:GetFrameStrata()],layers[b:GetFrameStrata()]
    return x>y or x==y and a:GetFrameLevel()>b:GetFrameLevel()
end
local words={back="Back",skip="Skip",next="Next",finish="Done"}
ct.test("stacking/ A tour tip stays in front of its window and behind a question",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    for _,decision in ipairs({false,true}) do
        local deep
        local win=assert(lib.NewWindow({title="Tour",decision=decision,width=500,height=300,render=function(body)
            if not deep then
                deep=CreateFrame("Frame",nil,body)
                deep:SetSize(50,50);deep:SetPoint("TOPLEFT")
                deep:SetFrameLevel(body:GetFrameLevel()+60)
            end
            return 60
        end}))
        win.Open()
        local tour=assert(lib.NewTutorial(win.frame,300,{{id="a",target=win.frame,title="A",text="A"},
            {id="b",target=deep,title="B",text="B"},{id="c",target=win.surface.text or win.status,title="C",text="C"}},words))
        tour.Start()
        for i=1,3 do
            ctx.ok(over(tour.frame,win.frame) and over(tour.frame,deep),"step "..i.." is behind its window")
            win.frame:Hide();win.Open() -- it comes forward again
            ctx.ok(over(tour.frame,deep),"step "..i.." is behind after the window rose")
            if i<3 then tour.Next() end
        end
        if not decision then
            local ask=assert(lib.NewConfirmation(win.frame))
            assert(ask.Open({title="Sell",summary="Sell it?",reason="No refund.",label="Warning",confirmTitle="Sell",confirm=function() end}))
            ctx.ok(over(ask.frame,tour.frame),"the tip covers a question")
            tour.Back()
            ctx.ok(over(ask.frame,tour.frame),"the next step covers a question")
            ask.Close()
        end
        tour.Skip();win.Close()
    end
end)

ct.test("stacking/ A tour with the option ends once when its window or target closes",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local win=assert(lib.NewWindow({title="Tour",width=500,height=300,render=function() return 40 end}))
    local target=CreateFrame("Frame",nil,UIParent)
    target:SetSize(50,50);target:SetPoint("CENTER")
    local region=target:CreateFontString(nil,"OVERLAY","GameFontNormal")
    local ended={}
    local function tour(options)
        return assert(lib.NewTutorial(win.frame,300,{{id="a",target=win.frame,title="A",text="A"},
            {id="b",target=region,title="B",text="B"}},words,nil,function(done,id) ended[#ended+1]=tostring(done)..id end,options))
    end
    win.Open()
    local plain=tour()
    plain.Start();win.Close()
    ctx.eq(#ended,0,"the default changed")
    win.Open();ctx.ok(plain.frame:IsVisible());plain.Skip();ended={}
    local v=tour({endOnHide=true})
    v.Start();v.Next();v.Back();ctx.advance(.1)
    ctx.eq(#ended,0,"a step ended the tour")
    win.Close();ctx.advance(.1)
    ctx.eq(table.concat(ended,","),"falsea")
    win.Open();ctx.advance(.1)
    ctx.ok(not v.frame:IsShown(),"the tour came back")
    v.Start();v.Next();target:Hide();ctx.advance(.1)
    ctx.eq(table.concat(ended,","),"falsea,falseb")
    target:Show();v.Start();v.Next();v.Next();ctx.advance(.1)
    ctx.eq(table.concat(ended,","),"falsea,falseb,trueb")
    win.Close()
end)

ct.test("stacking/ A tour runs when the client protects what its target answers",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local hidden={}
    local saved=issecretvalue
    issecretvalue=function(v) return v==hidden end
    local function try(name,change,options)
        local parent=CreateFrame("Frame",nil,UIParent)
        parent:SetSize(200,200);parent:SetPoint("CENTER")
        local target=CreateFrame("Frame",nil,parent)
        target:SetSize(50,50);target:SetPoint("CENTER")
        local ended=0
        local tour=assert(lib.NewTutorial(UIParent,300,{{id="a",target=target,title="A",text="A"}},words,nil,function() ended=ended+1 end,options))
        change(target,parent)
        local ok,why=pcall(tour.Start)
        ctx.ok(ok,name..": "..tostring(why));ctx.ok(tour.frame:IsVisible(),name)
        ctx.advance(.1)
        ctx.eq(ended,0,name.." ended the tour")
        ctx.ok(layers[tour.frame:GetFrameStrata()]>=layers.FULLSCREEN,name.." "..tour.frame:GetFrameStrata())
        tour.Skip();parent.IsForbidden=nil;parent:Hide()
    end
    local ok,why=pcall(function()
        try("strata",function(f) f.GetFrameStrata=function() return hidden end end)
        try("unknown strata",function(f) f.GetFrameStrata=function() return "NEW" end end)
        try("world",function(f) f.GetFrameStrata=function() return "WORLD" end end)
        try("level",function(f) f.GetFrameStrata=function() return "FULLSCREEN" end;f.GetFrameLevel=function() return hidden end end)
        try("parent",function(f) f.GetFrameStrata=function() return "FULLSCREEN" end;f.GetParent=function() return hidden end end)
        try("forbidden parent",function(f,parent)
            f.GetFrameStrata=function() return "FULLSCREEN" end
            parent.IsForbidden=function() return true end
            parent.GetParent=function() error("forbidden") end
            parent.GetChildren=parent.GetParent
        end)
        try("visibility",function(f) f.IsVisible=function() return hidden end end,{endOnHide=true})
    end)
    issecretvalue=saved
    if not ok then error(why,0) end
end)

ct.test("stacking/ A tour tip on a layer of the addon does not stop the tour",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local target=CreateFrame("Frame",nil,UIParent)
    target:SetSize(50,50);target:SetPoint("CENTER")
    for _,layer in ipairs({"WORLD","MEDIUM"}) do
        target.GetFrameStrata=function() return layer end
        local tour=assert(lib.NewTutorial(UIParent,300,{{id="a",target=target,title="A",text="A"}},words))
        tour.frame.GetFrameStrata=function() return "WORLD" end
        local ok,why=pcall(tour.Start)
        ctx.ok(ok,layer..": "..tostring(why));ctx.ok(tour.frame:IsVisible())
        tour.Skip()
    end
    target:Hide()
end)
