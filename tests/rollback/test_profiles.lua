local ct=...
ct.test("Ace settings survive an upgrade and a fresh login with the previous embed",{
    checkThat="missing",
    savedVariables={FixtureDB={profiles={Default={enabled=false,limit=0,future={unknown=42}}}}},
},function(ctx)
    local function connect()
        ctx.eq(ctx.ns.beforeLoad,nil)
        ctx.eq(ctx.ns.reason,"missing")
        local db=LibStub("AceDB-3.0"):New("FixtureDB",nil,true)
        local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
        ctx.eq(minor,ctx.ns.frozen)
        local provider,why=ctx.ns.LTTProvider(ctx.ns.minor,"SetButtonStyle","NewProgress","NewProfilesPage")
        ctx.eq(provider,nil)
        ctx.eq(why,"older")
        if minor<13 then ctx.eq(lib.SetButtonStyle,nil) end
        local name="RollbackSettings"
        LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable(name,
            {type="group",name="Rollback",args={profiles=assert(lib.ProfileOptions(db))}})
        local view=assert(lib.NewSettingsWindow({app=name,title="Rollback",
            scope=function()return db:GetCurrentProfile()end,pages={
                {id="home",title="Home",render=function()return 48 end},
                {id="profiles",title="Profiles"}}}))
        assert(view.Open("profiles"))
        return db,view,lib
    end
    local db,view,lib=connect()
    ctx.eq(db:GetCurrentProfile(),"Default")
    ctx.eq(db.profile.enabled,false)
    local frame=assert(view.frame)
    local gui=LibStub("AceGUI-3.0")
    if ctx.ns.frozen>=13 then
        local copy=assert(lib.NewCopyWindow(gui))
        assert(copy.Show("quick","Old","old","Copy"))
        assert(copy.Close())
        ctx.ok(gui:GetWidgetVersion("LTT"..(ctx.ns.frozen>=19 and 19 or math.min(14,ctx.ns.frozen)).."Copy"))
    end
    local stale,provider
    if ctx.ns.frozen>=16 then
        provider={read=function()
            return {owner=db,active="Default",character="Tester",names={"Default"}}
        end,apply=function()error("Unexpected write")end}
        stale=assert(lib.NewProfilesPage(provider))
    end
    ctx.ns.loadNewer()
    local active,minor=ctx.ns.LTTProvider(ctx.ns.minor,"SetButtonStyle","NewProgress","NewProfilesPage")
    ctx.eq(active,lib)
    ctx.eq(minor,ctx.ns.minor)
    if stale then
        local function mount(page)
            local shell=assert(active.NewSettingsWindow({native=true,app="Upgrade",title="Upgrade",
                pages={{id="home",title="Home",render=function()return 36 end},page}}))
            assert(shell.Open("profiles"))
            local mounted=shell.profiles~=nil
            shell.Close()
            return mounted
        end
        -- Copies share Profiles pages from minor 19. An earlier page does not mount.
        ctx.eq(mount(stale),ctx.ns.frozen>=19)
        ctx.ok(mount(assert(active.NewProfilesPage(provider))))
    end
    if ctx.ns.frozen>=13 then
        local copy=assert(active.NewCopyWindow(gui))
        assert(copy.Show("quick","New","new","Copy"))
        ctx.ok(gui:GetWidgetVersion("LTT19Copy"))
        assert(copy.Close())
    end
    ctx.eq(active.FormatChatLine("Pilot","OK"),"|cff8ee6c2[Pilot]|r OK")
    local history={}
    local logger=assert(active.NewLogger({addon="Pilot",entries=history}))
    assert(logger.Info("Settings","opened"))
    ctx.eq(#history,1)
    local unavailable,why=ctx.ns.LTTProvider(12,"MissingOptionalMethod")
    ctx.eq(unavailable,nil)
    ctx.eq(why,"MissingOptionalMethod")
    assert(view.Open("home"))
    assert(view.Open("profiles"))
    ctx.eq(view.frame,frame)
    db:SetProfile("Second")
    db.profile.enabled=true
    db.profile.limit=123
    assert(view.Refresh())
    view.Close()

    -- The late, optional embed is absent on the next login.
    ctx.reload()
    db,view=connect()
    ctx.eq(db:GetCurrentProfile(),"Second")
    ctx.eq(db.profile.enabled,true)
    ctx.eq(db.profile.limit,123)
    db:SetProfile("Default")
    assert(view.Refresh())
    ctx.eq(db.profile.enabled,false)
    ctx.eq(db.profile.limit,0)
    ctx.eq(db.profile.future.unknown,42)
    view.Close()
end)

ct.test("active minor 10 tooltip registry survives an upgrade",function(ctx)
    if ctx.ns.frozen<10 then return end
    local lib=LibStub("LibThatThat-1.0")
    local tips=lib.ItemTooltips
    local tip={hooks={},calls=0}
    function tip:HasScript()return true end
    function tip:HookScript(k,fn)assert(not self.hooks[k]);self.hooks[k]=fn end
    function tip:IsShown()return true end
    function tip:GetItem()return "Bar","item:12360" end
    function tip:AddLine()self.calls=self.calls+1 end
    function tip:RefreshData()
        self.hooks.OnTooltipCleared()
        self.hooks.OnTooltipSetItem()
    end
    TooltipDataProcessor=nil
    tips.Register("A","old",1,function()return {heading="A"} end)
    local old=assert(tips.Attach(tip))
    tip.hooks.OnTooltipSetItem()
    ctx.eq(tip.calls,1)
    ctx.ns.loadNewer()
    ctx.eq(lib.ItemTooltips,tips)
    local detach=assert(tips.AttachWithShift(tip))
    ctx.modifier("shift",true)
    ctx.eq(tip.calls,2)
    detach()
    ctx.modifier("shift",false)
    ctx.eq(tip.calls,2)
    tip:RefreshData()
    ctx.eq(tip.calls,3)
    old()
end)

ct.test("an upgraded registry takes over an app its owner released",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    if not lib.NewSettingsRegistry then return end
    local app,tree="UpgradeOwner",{type="group",name="Owner",args={}}
    local old=assert(lib.NewSettingsRegistry())
    assert(old.Register(app,tree))
    ctx.ns.loadNewer()
    local first,second=assert(lib.NewSettingsRegistry()),assert(lib.NewSettingsRegistry())
    local ok,why=first.Register(app,tree)
    ctx.eq(ok,nil)
    ctx.eq(why,"conflict","the old owner is still active")
    old.Release()
    ok,why=first.Register(app,{type="group",name="Other",args={}})
    ctx.eq(ok,nil)
    ctx.eq(why,"conflict","another tree cannot take the app")
    assert(first.Register(app,tree))
    ctx.eq(second.Register(app,tree),nil)
    local changes=0
    assert(first.Subscribe(app,function()changes=changes+1 end))
    assert(first.Notify(app))
    ctx.eq(changes,1)
    first.Release()
    assert(second.Register(app,tree))
    second.Release()
    LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable("UpgradeForeign",tree)
    ctx.eq(assert(lib.NewSettingsRegistry()).Register("UpgradeForeign",tree),nil)
end)
