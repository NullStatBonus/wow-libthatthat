local ct=...
local major="LibThatThat-1.0"
local function sharedPage(ctx,view)
    assert(view.Select("profiles"))
    local page=assert(view.profiles)
    ctx.ok(not view.pane or not view.pane.frame:IsShown())
    ctx.click(page.reset.buttons[1])
    ctx.ok(page.question.frame:IsShown())
    ctx.click(page.question.cancel)
    ctx.ok(not page.question.frame:IsShown())
    return page
end

local function hostStore(ctx,lib)
    local state={current="Default",allowed=false,unknown=42}
    local writes=0
    local function read()
        return {owner=state,active=state.current,character="Player",names={state.current},deletable={}}
    end
    local function apply(op,key)
        writes=writes+1
        if op=="create" then state.current=key end
        return true
    end
    local view=assert(lib.NewSettingsWindow({app="Store",title="Store",native=true,pages={
        {id="home",title="Home",render=function()return 32 end},
        assert(lib.NewProfilesPage({read=read,apply=apply}))}}))
    assert(view.Open())
    local page=sharedPage(ctx,view)
    ctx.eq(writes,0)
    page.input:SetText("Gathering")
    ctx.click(page.create.buttons[1])
    assert(view.Refresh())
    view.Close()
    ctx.eq(writes,1)
    ctx.eq(state.current,"Gathering")
    ctx.eq(state.allowed,false)
    ctx.eq(state.unknown,42)
end

local function transfer(ctx)
    ctx.slash("/lttcheck17")
    local v=ctx.ns.import
    ctx.click(v.recent.buttons[1])
    ctx.click(v.recent.menu.buttons[2])
    ctx.eq(v.paste.Draft(),"RIVER-24")
    v.paste.SetDraft("reject")
    ctx.ok(not v.paste.Submit())
    ctx.click(v.report.buttons[1])
    local box=GetCurrentKeyBoardFocus()
    ctx.eq(box:GetText(),"Practice report\nImported plans · 0")
    box:GetScript("OnEscapePressed")(box)
    ctx.ok(v.paste.edit:HasFocus())
    ctx.eq(v.paste.Draft(),"reject")
    v.paste.SetDraft("TRAIL-17")
    assert(v.paste.Submit())
    ctx.ok(not v.paste.Submit())
    ctx.eq(v.writes,1)
    v.window.Close()
end

local function form(ctx,lib,registered)
    local writes,enabled=0,true
    local function get()return enabled end
    local function set(value)enabled=value;writes=writes+1 end
    local options={type="group",name="Probe",args={home={type="group",name="Home",args={
        greet={type="toggle",name="Greeting",get=get,set=function(_,v)set(v) end}}}}}
    local bridge
    local field={kind="check",title="Greeting",get=get,set=set}
    if registered then
        bridge=assert(lib.NewSettingsRegistry())
        assert(bridge.Register("Probe",options))
        field={bind={"home","greet"}}
        ctx.eq(LibStub("AceConfigDialog-3.0",true),nil)
        ctx.eq(LibStub("AceGUI-3.0",true),nil)
    end
    local home=assert(lib.NewFormPage({app="Probe",id="home",title="Home",registry=bridge,items={field}}))
    local view=assert(lib.NewSettingsWindow({app="Probe",title="Probe",native=true,pages={home}}))
    assert(view.Open())
    ctx.eq(writes,0)
    ctx.click(view.form.rows[1].control)
    ctx.advance(.1)
    view.Close()
    assert(view.Open("home"))
    ctx.ok(not view.form.rows[1].control:GetChecked())
    ctx.eq(writes,1)
    view.Close()
    if bridge then bridge.Release() end
end

local function legacy(ctx,ns)
    local writes=0
    local greet=ns.settings.args.home.args.greet
    local set=greet.set
    greet.set=function(...) writes=writes+1;return set(...) end
    ctx.slash("/trailkit")
    ctx.eq(ns.window.id,"home")
    local box=ns.window.pane.children[1].children[1].frame
    box:GetScript("OnMouseUp")(box)
    ctx.eq(greet.get(),false)
    sharedPage(ctx,ns.window)
    ns.window.Close()
    ctx.eq(writes,1)
end

local function managed(ctx,ns,kind,old)
    ctx.ok(ns.enabled)
    ctx.eq(LibStub.minors["CallbackHandler-1.0"],8)
    ctx.eq(LibStub.minors["AceDB-3.0"],40)
    if kind=="A" then
        ctx.eq(LibStub.minors["AceAddon-3.0"],13)
        ctx.eq(LibStub.minors["AceEvent-3.0"],4)
    elseif kind=="F" then
        ctx.eq(Foundry_1_0.API_VERSION,7)
        ctx.eq(Foundry_1_0.Events.API_VERSION,2)
        ctx.eq(Foundry_1_0.Lifecycle.API_VERSION,4)
        ctx.eq(Foundry_1_0.DB,nil)
    else
        ctx.eq(LibStub.minors["AceAddon-3.0"],nil)
        ctx.eq(rawget(_G,"Foundry_1_0"),nil)
    end
    ctx.eq(LibStub.minors["AceGUI-3.0"],nil)
    ctx.eq(LibStub.minors["AceConfigRegistry-3.0"],nil)
    local db=ns.db
    ctx.slash("/trailkit")
    if old then
        ctx.eq(ns.window,nil)
        ctx.ok(table.concat(ctx.said()," "):find("older",1,true))
        ctx.eq(db.profile.greet,false)
        return
    end
    ctx.eq(ns.window.id,"home")
    ctx.eq(ns.window.pane,nil)
    ctx.click(ns.form.rows[1].labelButton)
    ctx.eq(db.profile.greet,true)
    local calls,method=0,db.SetProfile
    db.SetProfile=function(...)calls=calls+1;return method(...)end
    local page=sharedPage(ctx,ns.window)
    ctx.eq(calls,0)
    page.input:SetText("Gathering")
    ctx.click(page.create.buttons[1])
    ctx.eq(calls,1)
    ctx.eq(db:GetCurrentProfile(),"Gathering")
    ctx.eq(db.profile.greet,false)
    local function accept(control,name)
        ctx.click(control.buttons[1])
        for _,button in ipairs(control.menu.buttons) do
            if button:IsShown() and button.title:GetText():find(name,1,true) then
                ctx.click(button)
                ctx.ok(page.question.frame:IsShown())
                ctx.click(page.question.confirm)
                ctx.ok(not page.question.frame:IsShown())
                return
            end
        end
        error("Missing choice "..name)
    end
    accept(page.copy,"Default")
    ctx.eq(db.profile.greet,true)
    accept(page.existing,"Default")
    ctx.eq(calls,2)
    ctx.eq(db:GetCurrentProfile(),"Default")
    accept(page.delete,"Gathering")
    ctx.eq(db.sv.profiles.Gathering,nil)
    ns.window.Close()
    local settlements=0
    ns.pendingQuote=function()settlements=settlements+1 end
    ctx.fire("MERCHANT_CLOSED")
    ctx.fire("MERCHANT_CLOSED")
    ctx.eq(settlements,1)
end

ct.test("provider identity, one writer and safe missing support",{checkThat="missing"},function(ctx)
    local lib,minor=LibStub:GetLibrary(major)
    local kind,order,old=ctx.ns.kind,ctx.ns.order,ctx.ns.old
    local trace=assert(LTTProviderTrace)
    ctx.eq(#trace,#order)
    local ns
    for i,owner in ipairs(order) do
        ctx.eq(trace[i].name,owner)
        ctx.eq(trace[i].minor,(old or (i==1 and owner=="Earlier")) and 16 or 17)
        if owner=="TrailKit" then ns=trace[i].ns end
    end
    ctx.eq(minor,old and 16 or 17)
    local upgraded=order[1]=="Earlier" and not old
    ctx.eq(lib.NewSettingsWindow,trace[upgraded and 2 or 1].factory)
    if #order==2 then
        ctx.eq(trace[1].factory~=trace[2].factory,upgraded)
    end
    if kind=="H" then ctx.eq(next(LibStub.minors),major);ctx.eq(next(LibStub.minors,major),nil) end
    if kind=="D" then legacy(ctx,ns)
    elseif kind=="C" or kind=="H" then
        local active,why=ns.LTTProvider(17,"NewSettingsWindow","NewProfilesPage")
        if old then ctx.eq(active,nil);ctx.eq(why,"older")
        elseif kind=="C" then ctx.ok(active)
        else hostStore(ctx,assert(active)) end
    else managed(ctx,ns,kind,old) end
    if not old then
        form(ctx,lib,kind=="C")
        transfer(ctx)
    end
    ctx.same(ctx.sent(),{})
end)
