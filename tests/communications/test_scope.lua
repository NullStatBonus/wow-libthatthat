-- CheckThat creates a disposable install and fresh Lua environment per case.
local ct=...
local function cv(ctx,n)
    local key="appearance.notification-style"
    local tree=assert(n.Options.tree).args
    assert(tree.home and not tree.profiles)
    local option=tree.appearance.args.notices.args[key]
    local entry=n.Presentation.KEYS[key]
    local refresh,updates=entry.refresh,0
    entry.refresh=function(fn)updates=updates+1;return refresh(fn) end
    option.set(nil,"warning");ctx.eq(option.get(),"warning");ctx.eq(updates,1)
    ctx.slash("/cvn set "..key.." toast")
    ctx.eq(option.get(),"toast");ctx.eq(updates,2)
    ctx.slash("/cvn set "..key.." invalid");ctx.eq(updates,2)
    local dialog=LibStub("AceConfigDialog-3.0")
    ctx.eq(option.get(),"toast")
    local previous=dialog.SelectGroup
    local selected={}
    dialog.SelectGroup=function(_,app,...) if app==n.Options.APP then selected[#selected+1]=table.concat({...},"/") end end
    ctx.slash("/cvn")
    ctx.slash("/closestvendor settings notifications")
    dialog.SelectGroup=previous
    entry.refresh=refresh
    ctx.eq(table.concat(selected,","),"home,appearance/notices")
end
local function kt(ctx,n)
    local tree=n.Options.Tree().args
    local search=tree.materials.args.search
    local option=tree.appearance.args.textOpacity
    local home=tree.home.args
    search.set(nil,"RuneCloth")
    local key="appearance.toast.text-opacity"
    local entry=n.Presentation.keys[key]
    local refresh,calls=entry.refresh,0
    entry.refresh=function()calls=calls+1;refresh()end
    local disabled=option.disabled()
    if disabled then home.toast.set(nil,true) end
    for _,endgame in ipairs({true,false}) do
        for _,leveling in ipairs({true,false}) do
            home.endgame.set(nil,endgame)
            home.leveling.set(nil,leveling)
            local before=calls
            option.set(nil,0);ctx.eq(option.get(),0)
            ctx.slash("/kt set "..key.." 80");ctx.eq(option.get(),80)
            ctx.slash("/kt set "..key.." 101");ctx.eq(option.get(),80)
            ctx.eq(calls,before+2);ctx.eq(search.get(),"RuneCloth")
            ctx.eq(home.endgame.get(),endgame);ctx.eq(home.leveling.get(),leveling)
        end
    end
    entry.refresh=refresh
    if disabled then home.toast.set(nil,false) end
    ctx.slash("/kt settings appearance")
    ctx.eq(n.Options.window.id,"appearance")
end
local function ddt(ctx,n)
    local db=n.db
    local p=db:GetCurrentProfile()
    local function manage()return n.Options.Profiles().args.manage end
    local before=manage()
    local progress=db.char.ledger
    progress.sample={total=320,marks=3}
    local old=db.profile.alert.chat
    local function check()
        ctx.eq(db:GetCurrentProfile(),p)
        ctx.eq(db.profile.alert.chat,old)
        assert(rawequal(progress,db.char.ledger))
        ctx.same(progress.sample,{total=320,marks=3})
    end
    ctx.eq(before.handler:GetCurrentProfile({}),p)
    db:SetProfile("Alt Case")
    db.profile.alert.chat=not old
    db:SetProfile(p);check()
    ctx.slash("/ddt testsettings on");assert(manage().disabled())
    db.profile.alert.chat=not old
    ctx.slash("/ddt testsettings off");assert(not manage().disabled());check()
end
local function st(ctx,n)
    local core,s=n.Core,n.Settings
    local report,previous=0,n.View.Toggle
    n.View.Toggle=function(show)assert(show);report=report+1 end
    ctx.slash("/st");ctx.eq(report,1)
    ctx.slash("/st settings");ctx.eq(s.page,"home");ctx.eq(report,1)
    n.View.Toggle=previous
    ctx.slash("/sellthat settings profiles");ctx.eq(s.page,"profiles")
    assert(s.SetText("minProfit","2g"));ctx.eq(n.db.settings.minProfit,20000)
    ctx.slash("/st set minprofit 3g");ctx.eq(n.db.settings.minProfit,30000)
    ctx.slash("/st set minprofit invalid");ctx.eq(n.db.settings.minProfit,30000)
    local name=core.ActiveProfile()
    local points=n.db.settings.minPoints
    local ledger=n.db.ledger
    ledger.sample={purchased=2,spent=572}
    assert(s.SelectPreset("strict") and s.CanUndo())
    assert(s.Undo() and not s.CanUndo());ctx.eq(n.db.settings.minPoints,points)
    assert(core.SaveAsProfile("Alt Case"));ctx.eq(core.ActiveProfile(),"Alt Case")
    assert(core.CopyProfile(name) and core.ResetProfile())
    assert(core.SwitchProfile(name));assert(core.DeleteProfile("Alt Case"))
    ctx.eq(n.db.settings.minPoints,points)
    assert(rawequal(ledger,n.db.ledger))
    ctx.same(ledger.sample,{purchased=2,spent=572})
end
ct.test("UX-6 host controls and commands preserve scope",function(ctx)
    local checks={ClosestVendor=cv,DontDoThat=ddt,KeepThat=kt,SellThat=st}
    local name=ctx.ns.order[1]
    checks[name](ctx,LTTObserved[name])
end)
