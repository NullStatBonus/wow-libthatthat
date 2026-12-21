local ct=...
ct.test("existing Foundry.DB host retains its only writer",{
    savedVariables={HistoricalDB={profiles={Default={future={zero=0},enabled=true}},custom=19}},
},function(ctx)
    local function original()
        ctx.ok(not LibStub("AceDB-3.0",true))
        return Foundry_1_0:RequireModule("DB",2):New({
            name="Historical",sv="HistoricalDB",defaultProfile=true,
            defaults={profile={enabled=true}}})
    end
    local db=original()
    local lib=LibStub("LibThatThat-1.0")
    local form,writes=nil,0
    local w=assert(lib.NewSettingsWindow({app="Historical",title="Historical",native=true,pages={
        {id="home",title="Home",render=function(body,width)
            form=form or assert(lib.NewForm(body,{{title="Enabled",kind="check",
                get=function()return db.profile.enabled end,
                set=function(v) writes=writes+1;db.profile.enabled=v end}}))
            return form.Refresh(width)
        end},
        {id="profiles",title="Profiles"},
    }}))
    assert(w.Open("profiles"))
    ctx.ok(not w.profiles)
    ctx.ok(not w.pane)
    local explained=false
    for _,region in ipairs({w.frame:GetRegions()}) do
        if region.GetText and region:GetText()=="Profile management is unavailable." then
            explained=region:IsShown()
        end
    end
    ctx.ok(explained)
    assert(w.Select("home"))
    ctx.click(form.rows[1].labelButton)
    ctx.eq(writes,1)
    ctx.eq(db.profile.enabled,false)
    w.Close()
    ctx.reload()
    local restored=original()
    ctx.eq(restored.profile.enabled,false)
    ctx.eq(restored.profile.future.zero,0)
    ctx.eq(HistoricalDB.custom,19)
end)
