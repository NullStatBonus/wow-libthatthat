-- #139: the size that the player chose survives every scale.
local ct=...
local function near(ctx,got,want,note) ctx.ok(math.abs(got-want)<1.01,(note or "").." "..tostring(got).." is not "..want) end
local function same(ctx,lib,frame,w,h,note)
    local nowW,nowH=lib.WindowSize(frame)
    near(ctx,nowW,w,(note or "").." width");near(ctx,nowH,h,(note or "").." height")
end
local function addon(lib,more)
    UIParent:SetSize(1366,768)
    local look={}
    local themes=assert(lib.NewThemes({look=function() return look end,get=function() end,set=function() end}))
    local host={title="Size",width=800,height=620,style=themes.Style(),render=function() return 10 end}
    for k,v in pairs(more or {}) do host[k]=v end
    local win=assert(lib.NewWindow(host))
    win.Open()
    return win,function(scale) assert(themes.SetLook({scale=scale}));win.Refresh() end,themes,host
end

ct.test("window size/the chosen size is readable at every scale",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local win,scale=addon(lib)
    for _,n in ipairs({.25,.8,1,1.3,2,2.5}) do
        scale(n);ctx.advance(.2)
        same(ctx,lib,win.frame,800,620,"at "..n)
    end
    ctx.ok(win.frame:GetWidth()<700,"the frame did not get smaller")
    -- The player pulls the corner at a large size.
    win.frame:SetSize(500,290)
    same(ctx,lib,win.frame,500,290)
    scale(1);ctx.advance(.2)
    same(ctx,lib,win.frame,500,290);near(ctx,win.frame:GetWidth(),500)
    win.Close()
    ctx.eq(select(2,lib.WindowSize({})),"frame")
    local plain=CreateFrame("Frame",nil,UIParent);plain:SetSize(70,30)
    same(ctx,lib,plain,70,30)
end)

ct.test("window size/a page that needs more room does not become the chosen size",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local actions={}
    for i=1,8 do actions[i]={title="Extraordinarilylongactionname"..i,run=print} end
    local win,scale=addon(lib,{width=360,minHeight=120,actions=actions,status=function() return "Ready" end})
    scale(2.5);ctx.advance(.2)
    win.frame:Hide();win.Open()
    ctx.ok(win.frame:GetHeight()*2.5>768-16,"the page did not ask for more room "..win.frame:GetHeight())
    same(ctx,lib,win.frame,360,620)
    scale(1);ctx.advance(.2)
    same(ctx,lib,win.frame,360,620)
    win.Close()
end)

ct.test("window size/a saved size comes back at every scale",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    for _,n in ipairs({.5,1,2.5}) do
        local win,scale,themes=addon(lib)
        scale(n);ctx.advance(.2)
        local late=assert(lib.NewWindow({title="Late",style=themes.Style(),render=function() return 10 end}))
        local w,h=n==.5 and 1800 or 900,n==.5 and 1100 or 640
        assert(lib.FitWindow(late.frame,{width=w,height=h}))
        same(ctx,lib,late.frame,w,h,"at "..n)
        ctx.ok(late.frame:GetWidth()*n<=UIParent:GetWidth() and late.frame:GetHeight()*n<=UIParent:GetHeight(),"off the screen at "..n)
        late.Open()
        same(ctx,lib,late.frame,w,h,"open at "..n)
        scale(1);ctx.advance(.2)
        same(ctx,lib,late.frame,w,h,"again at 1")
        ctx.ok(late.frame:GetWidth()<=UIParent:GetWidth() and late.frame:GetHeight()<=UIParent:GetHeight(),"off the screen")
        win.Close();late.Close()
    end
end)

ct.test("window size/an addon fits its own frame",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    UIParent:SetSize(1366,768)
    local own=CreateFrame("Frame",nil,UIParent)
    own:SetPoint("CENTER");own:SetSize(800,620);own:SetResizable(true);own:SetResizeBounds(420,300)
    -- A window of LTT that keeps its own scale, as in SellThat.
    local look={scale=1.4}
    local themes=assert(lib.NewThemes({look=function() return look end,get=function() end,set=function() end}))
    local win=assert(lib.NewWindow({title="Own",width=800,height=620,style=themes.Style({look=false}),render=function() return 10 end}))
    for _,f in ipairs({own,win.frame}) do
        assert(lib.FitWindow(f,{scale=2.5}))
        ctx.ok(f:GetScale()>1 and f:GetWidth()*f:GetScale()<=1366 and f:GetHeight()*f:GetScale()<=768)
        ctx.ok(f:GetWidth()<800)
        same(ctx,lib,f,800,620)
        f:Hide();f:Show()
        ctx.ok(f:GetScale()>1);same(ctx,lib,f,800,620)
        assert(lib.FitWindow(f,{scale=1}))
        ctx.eq(f:GetScale(),1);near(ctx,f:GetWidth(),800);near(ctx,f:GetHeight(),620)
    end
    win.Close();own:Hide()
    for _,bad in ipairs({{"scale",3},{"scale","1"},{"width",0},{"height",-1}}) do
        ctx.eq(select(2,lib.FitWindow(own,{[bad[1]]=bad[2]})),bad[1])
    end
    ctx.eq(select(2,lib.FitWindow(nil)),"frame");ctx.eq(select(2,lib.FitWindow(own,1)),"options")
    ctx.eq(select(2,lib.FitWindow(CreateFrame("Frame",nil,own))),"parent")
    own.IsProtected=function() return true end
    ctx.combat(true)
    ctx.eq(select(2,lib.FitWindow(own)),"combat")
    ctx.combat(false)
end)

ct.test("window size/the call is right while an addon keeps its own workaround",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    -- MissedThat reads the frame only up to 100%, or after the player pulled the corner.
    local win,scale,themes,host=addon(lib)
    local sizing
    hooksecurefunc(win.frame,"StartSizing",function() sizing=true end)
    hooksecurefunc(win.frame,"StopMovingOrSizing",function(f)
        if sizing then sizing=nil;host.width,host.height=f:GetSize() end
    end)
    win.frame:HookScript("OnHide",function(f)
        if f:GetScale()<=1 then host.width,host.height=f:GetSize() end
    end)
    -- Attune Endgame gives the frame the whole size, sets the style again and then limits the corner.
    local function settle()
        win.frame:SetSize(host.width,host.height)
        assert(lib.SetStyle(win.frame,themes.Style()))
        local by=win.frame:GetScale()
        win.frame:SetResizeBounds(math.min(340,1366/by-32),math.min(270,768/by-32),1366/by-32,768/by-32)
    end
    for _,n in ipairs({2.5,1,1.3,2}) do
        scale(n);ctx.advance(.2);settle()
        same(ctx,lib,win.frame,800,620,"at "..n)
        win.Close();win.Open()
        same(ctx,lib,win.frame,host.width,host.height,"reopened at "..n)
    end
    win.frame:StartSizing("BOTTOMRIGHT");win.frame:SetSize(480,300);win.frame:StopMovingOrSizing()
    same(ctx,lib,win.frame,480,300);near(ctx,host.width,480)
    settle()
    same(ctx,lib,win.frame,480,300)
    win.Close()
end)

ct.test("window size/a protected frame waits for the end of combat",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    UIParent:SetSize(1366,768)
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetPoint("CENTER");f:SetSize(200,100)
    f.IsProtected=function() return true end
    local moved=0
    for _,name in ipairs({"SetScale","SetSize","ClearAllPoints","SetPoint"}) do
        hooksecurefunc(f,name,function() if InCombatLockdown() then moved=moved+1 end end)
    end
    local down=IsMouseButtonDown
    IsMouseButtonDown=function() return true end
    assert(lib.FitWindow(f,{scale=1.5}))
    ctx.combat(true)
    IsMouseButtonDown=down
    ctx.advance(1)
    ctx.eq(moved,0,"a protected frame changed in combat");ctx.eq(f:GetScale(),1)
    ctx.combat(false);ctx.advance(.1)
    near(ctx,f:GetScale()*100,150,"after combat")
    f:Hide()
end)

ct.test("window size/a fitted frame always stays on the screen",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    UIParent:SetSize(1366,768)
    local function inside(f,what)
        local s=f:GetScale()
        local sides={f:GetLeft()*s-UIParent:GetLeft(),UIParent:GetRight()-f:GetRight()*s,
            f:GetBottom()*s-UIParent:GetBottom(),UIParent:GetTop()-f:GetTop()*s}
        for _,room in ipairs(sides) do ctx.ok(room>=-.5,what.." is off the screen "..table.concat(sides," ")) end
    end
    local big=CreateFrame("Frame",nil,UIParent)
    big:SetPoint("CENTER");big:SetSize(1600,900)
    assert(lib.FitWindow(big,{scale=1}))
    near(ctx,big:GetScale()*1000,752/900*1000);same(ctx,lib,big,1600,900);inside(big,"the big frame")
    UIParent:SetSize(2560,1440);assert(lib.FitWindow(big))
    near(ctx,big:GetScale()*1000,1000,"the size did not come back");near(ctx,big:GetWidth(),1600)
    -- The screen gets smaller, and the frame still fits but is outside.
    local small=CreateFrame("Frame",nil,UIParent)
    small:SetSize(300,200);small:SetPoint("TOPLEFT",2000,-1100)
    assert(lib.FitWindow(small))
    local _,_,_,x,y=small:GetPoint();ctx.eq(x,2000);ctx.eq(y,-1100)
    UIParent:SetSize(1366,768);assert(lib.FitWindow(small))
    inside(small,"the small frame");near(ctx,small:GetWidth(),300);ctx.eq(small:GetScale(),1)
    -- A window that only follows its theme keeps its size, as before.
    local look={scale=1}
    local themes=assert(lib.NewThemes({look=function() return look end,get=function() end,set=function() end}))
    local win=assert(lib.NewWindow({title="Own",width=800,height=620,style=themes.Style(),render=function() return 10 end}))
    win.Open();win.frame:SetResizable(false);win.frame:SetSize(1600,900)
    look.scale=.99;themes.Refresh();ctx.advance(1)
    near(ctx,win.frame:GetScale()*100,99,"another window changed")
    win.Close();big:Hide();small:Hide()
end)

ct.test("window size/a themed window waits in combat only when it is protected",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    for _,protected in ipairs({true,false}) do
        local win,_,themes=addon(lib)
        local f=win.frame
        f.IsProtected=function() return protected end
        local moved=0
        for _,name in ipairs({"SetScale","SetSize","ClearAllPoints","SetPoint"}) do
            hooksecurefunc(f,name,function() if InCombatLockdown() then moved=moved+1 end end)
        end
        ctx.combat(true)
        assert(themes.SetLook({scale=1.5}));ctx.advance(1)
        if protected then
            ctx.eq(moved,0,"a theme change moved a protected window");ctx.eq(f:GetScale(),1)
            for _,script in ipairs({"OnHide","OnShow"}) do if f:GetScript(script) then f:GetScript(script)(f) end end
            ctx.advance(.1);ctx.eq(moved,0,"OnShow moved a protected window")
        else near(ctx,f:GetScale()*100,UIParent:GetHeight()>0 and 150,"an open window in combat") end
        ctx.combat(false);ctx.advance(.1)
        near(ctx,f:GetScale()*100,150,"after combat")
        win.Close()
    end
end)
