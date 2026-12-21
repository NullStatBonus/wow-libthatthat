local ct=...

-- The native canvas lifecycle is modeled here. All frames, buttons, launchers
-- and settings windows under that boundary are real LTT components.
local function canvas(test)
    local settings,panel=rawget(_G,"Settings"),rawget(_G,"SettingsPanel")
    local api={roots={}}
    local game=CreateFrame("Frame",nil,UIParent)
    game:SetSize(470,420)
    game:SetPoint("CENTER")
    game:Hide()
    function api.RegisterCanvasLayoutCategory(frame,title)
        return {frame=frame,title=title}
    end
    function api.RegisterCanvasLayoutSubcategory(root,frame,title)
        local child={frame=frame,title=title}
        root[#root+1]=child
        return child
    end
    function api.RegisterAddOnCategory(category)
        api.roots[#api.roots+1]=category
    end
    function game:Select(category)
        if self.current then self.current:Hide() end
        self.current=category.frame
        self.current:SetParent(self)
        self.current:SetAllPoints(self)
        self:Show()
        self.current:Show()
        local control=self.current:GetChildren()
        return control:GetChildren(),control
    end
    function game:Close(skip)
        assert(skip==true)
        if self.pending then return end
        self:Hide()
        if self.hook then self.hook() end
    end
    _G.Settings,_G.SettingsPanel=api,game
    local ok,err=pcall(test,LibStub("LibThatThat-1.0"),api,game)
    _G.Settings,_G.SettingsPanel=settings,panel
    game:Hide()
    assert(ok,err)
end

local function setup(lib,app,ids)
    local data={active="Default",owner=app,character="Aster",names={"Default","Travel"},deletable={}}
    local pages={}
    local opts={app=app,title=app,action="Einstellungen öffnen",categories={}}
    for i,id in ipairs(ids or {"home"}) do
        local key=id=="materials" and "Materials launch" or app.."_"..(id=="home" and "parent" or id)
        local page={id=id,title="Seite "..id,render=function()return 42 end}
        if id=="profiles" then
            page=assert(lib.NewProfilesPage({read=function()return data end,apply=function()error("unexpected write")end}))
        end
        pages[i]=page
        opts.categories[i]={id=id,key=key,title=page.title}
    end
    local win=assert(lib.NewSettingsWindow({native=true,app=app,title=app,pages=pages}))
    local host={opens=0,data=data}
    local open=win.Open
    win.Open=function(id)
        host.opens=host.opens+1
        return open(id)
    end
    return win,opts,host
end

ct.test("five launch patterns route only on activation and share the slash destination",function(ctx)
    canvas(function(lib,api,game)
        local trials={
            {"KeepThat","materials","integrations","appearance"},
            {"DontDoThat","watch","progress","appearance"},
            {"ClosestVendor","restock","navigation","appearance"},
            {"CheckThat","plans","appearance"},
            {"SellThat"},
        }
        local previous
        for i,case in ipairs(trials) do
            local ids={"home"}
            for n=2,#case do ids[n]=case[n] end
            for _,id in ipairs({"about","profiles","advanced"}) do ids[#ids+1]=id end
            local win,o,host=setup(lib,case[1],ids)
            if i==5 then o.categories=nil end
            local launch=assert(lib.NewSettingsLauncher(win,o))
            ctx.eq(lib.NewSettingsLauncher(win,o),launch)
            ctx.eq(#api.roots,i)
            local root=api.roots[i]
            ctx.eq(root.title,case[1])
            ctx.eq(#root,i==5 and 0 or #ids-1)
            if i<5 then
                ctx.eq(root[#root-2].title,"Seite advanced")
                ctx.eq(root[#root].title,"Seite about")
            end
            local button=game:Select(root)
            ctx.eq(host.opens,0)
            ctx.ok(not win.frame:IsShown())
            ctx.click(button)
            ctx.ok(not game:IsShown())
            ctx.eq(host.opens,1)
            ctx.eq(win.id,"home")
            ctx.eq(win.pane,nil)
            win.Close()
            host.data.active="Travel"
            assert(win.Open("home"))
            ctx.eq(host.opens,2)
            if i<5 then
                local target=game:Select(root[1])
                ctx.eq(root[1].title,"Seite "..case[2])
                ctx.eq(host.opens,2)
                ctx.click(target)
                ctx.eq(win.id,case[2])
                ctx.eq(host.opens,3)
                local profiles=game:Select(root[#root-1])
                ctx.click(profiles)
                ctx.eq(win.id,"profiles")
                ctx.ok(win.profiles)
                ctx.eq(host.opens,4)
            end
            if previous then
                ctx.eq(previous.id,"profiles")
                ctx.ok(previous.frame:IsShown())
                previous.Close()
            end
            previous=win
        end
        previous.Close()
    end)
end)

ct.test("keyboard launcher, custom route and native discard protect single dispatch",function(ctx)
    canvas(function(lib,api,game)
        local win,o,host=setup(lib,"Deep",{"home","materials"})
        local view
        o.categories[2].action="Materialien anzeigen"
        o.open=function(id)
            ctx.eq(id,"materials")
            ctx.eq(select(2,view.Activate("Materials launch")),"busy")
            return win.Open(id)
        end
        view=assert(lib.NewSettingsLauncher(win,o))
        local b,control=game:Select(api.roots[1][1])
        ctx.eq(b.title:GetText(),o.categories[2].action)
        ctx.ok(not control:IsKeyboardEnabled())
        assert(view.Focus("Materials launch"))
        control:GetScript("OnKeyDown")(control,"ESCAPE")
        ctx.eq(host.opens,0)
        game.pending=true
        ctx.click(b)
        ctx.eq(host.opens,0)
        ctx.ok(game:IsShown())
        game.pending=false
        ctx.combat(true)
        ctx.eq(select(2,view.Activate("Materials launch")),"combat")
        ctx.ok(not view.Focus("Materials launch"))
        ctx.ok(game:IsShown())
        ctx.combat(false)
        assert(view.Focus("Materials launch"))
        control:GetScript("OnKeyDown")(control,"ENTER")
        ctx.eq(host.opens,1)
        ctx.eq(win.id,"materials")
        ctx.ok(not control:IsKeyboardEnabled())
        ctx.ok(not view.Activate("Materials launch"))
        ctx.eq(host.opens,1)
        win.Close()
    end)
end)

ct.test("release relinquishes only this host and safely reuses existing categories",function(ctx)
    canvas(function(lib,api,game)
        local w,o,h=setup(lib,"Rebind")
        local w2,o2,h2=setup(lib,"Rebind")
        local a=assert(lib.NewSettingsLauncher(w,o))
        ctx.ok(not lib.NewSettingsLauncher(w2,o2))
        local b=game:Select(api.roots[1])
        game.hook=a.Release
        ctx.click(b)
        ctx.eq(h.opens,0)
        game.hook=nil
        local second=assert(lib.NewSettingsLauncher(w2,o2))
        ctx.ok(a~=second)
        ctx.eq(#api.roots,1)
        game:Select(api.roots[1])
        a.Release()
        ctx.ok(not a.Activate("Rebind_parent"))
        ctx.click(b)
        ctx.eq(h.opens,0)
        ctx.eq(h2.opens,1)
        w2.Close()
    end)
end)

ct.test("invalid categories and missing or failed APIs preserve standalone routing",function(ctx)
    canvas(function(lib,api)
        local win,o=setup(lib,"Fallback",{"home","watch"})
        local child=o.categories[2]
        child.key=o.categories[1].key
        ctx.ok(not lib.NewSettingsLauncher(win,o))
        child.key="watch"
        o.categories.extra=child
        ctx.ok(not lib.NewSettingsLauncher(win,o))
        o.categories.extra=nil
        ctx.combat(true)
        ctx.eq(select(2,lib.NewSettingsLauncher(win,o)),"combat")
        ctx.combat(false)
        child.id="gone"
        ctx.ok(not lib.NewSettingsLauncher(win,o))
        child.id="watch"
        _G.Settings=42
        ctx.eq(select(2,lib.NewSettingsLauncher(win,o)),"unavailable")
        _G.Settings=api
        local add=api.RegisterCanvasLayoutSubcategory
        api.RegisterCanvasLayoutSubcategory=nil
        ctx.ok(not lib.NewSettingsLauncher(win,o))
        ctx.eq(#api.roots,0)
        assert(win.Open("watch"))
        api.RegisterCanvasLayoutSubcategory=function()error("unsupported")end
        ctx.ok(not lib.NewSettingsLauncher(win,o))
        ctx.eq(#api.roots,0)
        api.RegisterCanvasLayoutSubcategory=add
        assert(lib.NewSettingsLauncher(win,o))
        ctx.eq(#api.roots,1)
        child.title="Changed"
        ctx.eq(select(2,lib.NewSettingsLauncher(win,o)),"conflict")
        local other,otherOptions=setup(lib,"Publish")
        local publish=api.RegisterAddOnCategory
        api.RegisterAddOnCategory=function(root)publish(root);error("late failure")end
        ctx.ok(not lib.NewSettingsLauncher(other,otherOptions))
        ctx.ok(not lib.NewSettingsLauncher(other,otherOptions))
        ctx.eq(#api.roots,2)
        ctx.ok(not api.roots[2].frame:GetChildren():IsShown())
        assert(other.Open("home"))
        ctx.eq(win.id,"watch")
        win.Close()
        other.Close()
    end)
end)
