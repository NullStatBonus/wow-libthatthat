local ct=...
ct.test("Ace settings survive minor 10 upgrade and a fresh login with the previous embed",{
    checkThat="missing",
    savedVariables={FixtureDB={profiles={Default={enabled=false,limit=0,future={unknown=42}}}}},
},function(ctx)
    local function connect()
        ctx.eq(ctx.ns.beforeLoad,nil)
        ctx.eq(ctx.ns.reason,"missing")
        local db=LibStub("AceDB-3.0"):New("FixtureDB",nil,true)
        local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
        ctx.eq(minor,ctx.ns.frozen)
        local provider,why=ctx.ns.LTTProvider(10,"NewControl")
        ctx.eq(provider,nil)
        ctx.eq(why,"older")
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
    ctx.ns.loadNewer()
    local active,minor=ctx.ns.LTTProvider(10,"NewControl")
    ctx.eq(active,lib)
    ctx.eq(minor,10)
    local unavailable,why=ctx.ns.LTTProvider(10,"MissingOptionalMethod")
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
