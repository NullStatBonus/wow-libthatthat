local ct=...
ct.test("settings, profile persistence and diagnostics without a runtime test dependency",
    {checkThat="missing"},function(ctx)
    local ns=ctx.ns
    local command="/"..ns.addon:GetName():lower()
    ctx.slash(command)
    ctx.eq(ns.window.id,"home")
    local toggle=ns.settings.args.home.args.greet
    toggle.set(nil,false)
    ctx.eq(toggle.get(),false)
    ns.addon.db:SetProfile("Second")
    ctx.eq(toggle.get(),true)
    ns.addon.db:SetProfile("Default")
    ctx.eq(toggle.get(),false)
    assert(ns.window.Select("profiles"))
    ctx.ok(ns.window.profiles and not ns.window.pane)
    local p=ns.window.profiles
    p.input:SetText("Gathering")
    p.create.buttons[1]:Click()
    ctx.eq(ns.addon.db:GetCurrentProfile(),"Gathering")
    p.reset.buttons[1]:Click()
    ctx.ok(p.question.frame:IsShown())
    p.question.cancel:Click()
    ns.addon.db:SetProfile("Default")
    assert(ns.window.Select("about"))
    ctx.slash(command.." diagnostics")
    assert(table.concat(ctx.said(),"\n"):find("LibThatThat-1.0 embedded=",1,true))
    ns.addon.db.profile.future={value=123}
    ctx.reload()
    ctx.eq(ctx.ns.addon.db.profile.greet,false)
    ctx.eq(ctx.ns.addon.db.profile.future.value,123)
end)

ct.test("upgrade keeps an existing disabled preference and unknown fields",{
    checkThat="missing",
    savedVariables={__ADDON__DB={profiles={Default={greet=false,future={value=42}}}}},
},function(ctx)
    local profile=ctx.ns.addon.db.profile
    ctx.eq(profile.greet,false)
    ctx.eq(profile.future.value,42)
    ctx.slash("/"..ctx.ns.addon:GetName():lower())
    ctx.eq(ctx.ns.window.id,"home")
end)
