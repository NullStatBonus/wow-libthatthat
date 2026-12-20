local ct=...
local command="/"..("__ADDON__"):lower()

ct.test("translated home with missing profile support",function(ctx)
    ctx.mock("GetLocale",{returns={"deDE"}})
    ctx.reload()
    local ns=ctx.ns
    ctx.eq(ns.L.Home,"Start")
    local provider=ns.LTTProvider
    ns.LTTProvider=function(min,...)
        if min==16 then return nil,"NewProfilesPage" end
        return provider(min,...)
    end
    ctx.slash(command)
    ctx.eq(ns.window.id,"home")
    ctx.ok(not ns.window.profiles)
    ctx.ok(table.concat(ctx.said(),"\n"):find("NewProfilesPage",1,true))
    ctx.slash(command.." settings profiles")
    ctx.eq(ns.window.id,"profiles")
    ctx.ok(ns.window.frame:IsVisible() and not ns.window.profiles)
    assert(ns.window.Select("about"))
end)

ct.test("settings, profiles and diagnostics with no GUI framework",{checkThat="missing"},function(ctx)
    local ns=ctx.ns
    ctx.ok(ns.enabled)
    ctx.ok(not table.concat(ctx.said()," "):find(ns.L["Hello!"],1,true))
    ctx.slash(command.." settings about")
    ctx.eq(ns.window.id,"about")
    ctx.slash(command.." settings profiles")
    ctx.eq(ns.window.id,"profiles")
    local shell=ns.window
    ctx.slash(command.." profiles")
    ctx.eq(ns.window,shell)
    ctx.eq(ns.window.id,"profiles")
    ctx.slash(command)
    ctx.eq(ns.window.id,"home")
    ctx.ok(not ns.window.pane)
    local db=ns.db
    ctx.click(ns.form.rows[1].labelButton)
    ctx.eq(db.profile.greet,true)
    local refresh,calls=ns.window.Refresh,0
    ns.window.Refresh=function() calls=calls+1;return refresh() end
    db:SetProfile("Second")
    ctx.eq(calls,1)
    ctx.eq(db.profile.greet,false)
    db:SetProfile("Default")
    ctx.eq(db.profile.greet,true)
    assert(ns.window.Select("profiles"))
    local p=ns.window.profiles
    p.input:SetText("bad|name")
    ctx.click(p.create.buttons[1])
    ctx.eq(db:GetCurrentProfile(),"Default")
    ctx.eq(p.input:GetText(),"bad|name")
    p.input:SetText("Gathering")
    calls=0
    ctx.click(p.create.buttons[1])
    ctx.eq(calls,1)
    ctx.eq(db:GetCurrentProfile(),"Gathering")
    ctx.click(p.reset.buttons[1])
    ctx.ok(p.question.frame:IsShown())
    ctx.click(p.question.cancel)
    ctx.ok(not p.question.frame:IsShown())
    db:SetProfile("Default")
    assert(ns.window.Select("about"))
    ctx.slash(command.." diagnostics")
    ctx.ok(table.concat(ctx.said(),"\n"):find("LibThatThat-1.0 embedded=",1,true))
    db.profile.future={value=0}
    ctx.reload()
    ctx.eq(ctx.ns.db.profile.greet,true)
    ctx.eq(ctx.ns.db.profile.future.value,0)
end)

ct.test("stale requests, rejected writes and profile teardown",{
    checkThat="missing",
    savedVariables={__ADDON__DB={profiles={Default={greet=false,future={value=42}}}}},
},function(ctx)
    local ns=ctx.ns
    local db=ns.db
    ctx.eq(db.profile.greet,false)
    ctx.eq(db.profile.future.value,42)
    ctx.slash(command)
    assert(ns.window.Select("profiles"))
    local p=ns.window.profiles
    ctx.click(p.reset.buttons[1])
    db:SetProfile("Bank")
    ctx.ok(not p.question.frame:IsShown())
    p.question.confirm:Click()
    db:SetProfile("Default")
    ctx.eq(db.profile.greet,false)
    local actions=ns.ProfileActions(db)
    ctx.ok(not actions.apply("reset",nil,"Bank"))
    ctx.ok(not actions.apply("delete","Default","Default"))
    ctx.ok(not actions.apply("switch","Missing","Default"))
    ctx.ok(not actions.apply("copy","Missing","Default"))
    ctx.ok(not actions.apply("create","Bank","Default"))
    ctx.ok(not actions.apply("create","bad|name","Default"))
    ctx.eq(db:GetCurrentProfile(),"Default")
    ns.db={}
    ctx.ok(not actions.apply("reset","Default","Default"))
    ns.db=db
    local reset=db.ResetProfile
    db.ResetProfile=function()return false,"read-only" end
    ctx.eq(actions.apply("reset","Default","Default"),false)
    db.ResetProfile=function()error("read-only")end
    ctx.click(p.reset.buttons[1])
    ctx.click(p.question.confirm)
    ctx.eq(db.profile.greet,false)
    local resets=0
    db.ResetProfile=function(self,noChildren,...)
        if noChildren then error("profile name used as noChildren") end
        resets=resets+1
        return reset(self,noChildren,...)
    end
    ctx.click(p.reset.buttons[1])
    ctx.click(p.question.confirm)
    ctx.eq(resets,1)
    ctx.eq(db.profile.greet,false)
    db.ResetProfile=reset
    ns.Disable()
    ctx.ok(not ns.enabled)
    ns.Enable()
    ns.Enable()
    local calls=0
    ns.window.Refresh=function()calls=calls+1 end
    db:SetProfile("Bank")
    ctx.eq(calls,1)
end)

ct.test("unrecognized storage is never overwritten",{savedVariables={__ADDON__DB=false}},function(ctx)
    ctx.eq(_G["__ADDON__DB"],false)
    ctx.ok(not ctx.ns.db)
end)

ct.test("home refuses edits when the storage owner changes",function(ctx)
    local ns=ctx.ns
    ctx.slash(command)
    local saved=_G["__ADDON__DB"]
    local before=ns.db.profile.greet
    _G["__ADDON__DB"]={}
    ctx.click(ns.form.rows[1].labelButton)
    ctx.eq(ns.db.profile.greet,before)
    _G["__ADDON__DB"]=saved
end)

ct.test("a held greeting edit stays with its original profile",function(ctx)
    ctx.slash(command)
    local ns=ctx.ns
    local b=ns.form.rows[1].labelButton
    b:GetScript("OnMouseDown")(b,"LeftButton")
    ns.db:SetProfile("New")
    b:Click()
    ctx.eq(ns.db.profile.greet,false)
    ctx.click(b)
    ctx.eq(ns.db.profile.greet,true)
end)
