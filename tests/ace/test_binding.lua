local ct=...
local function setup(app,options,items,settings)
    local lib=LibStub("LibThatThat-1.0")
    local bridge=assert(lib.NewSettingsRegistry())
    assert(bridge.Register(app,options))
    local page=assert(lib.NewFormPage({id="home",title="Home",registry=bridge,app=app,items=items,
        scope=settings.scope,strings=settings.strings}))
    local window=assert(lib.NewSettingsWindow({native=true,app=app,title=app,
        recovery={report=function(_,_,why)settings.error=why end,
            message=function(_,_,why)settings.message=why;return "Cannot load the selected field" end},
        pages={page,{id="about",title="About",render=function()return 0 end}}}))
    assert(window.Open())
    return window,bridge
end

ct.test("KT Home and inline provider use existing getters and a single shared refresh",function(ctx)
    local owner,enabled,missing="P",true,false
    local writes,reads,debug,estimate=0,0,false,true
    local marks={bags=true,bank=false,merchant=true}
    local function toggle(name,get,set,hidden)
        return {type="toggle",name=name,get=get,set=set,hidden=hidden}
    end
    local group={type="group",inline=true,name="Auctionator",args={
        cost=toggle("Estimate leveling cost",function()return estimate end,function(_,v)estimate=v end),
        help={type="description",name="Check prices",hidden=function()return missing end},
        why={type="description",name="Needs Auctionator",hidden=function()return not missing end}}}
    local root={type="group",name="KT",args={
        tint=toggle("Icon tint",function()return enabled end,function(_,value)enabled=value end),
        locations={type="multiselect",name="Show marks in",desc="Places",values={bags="Bags",bank="Bank",merchant="Merchant"},
            disabled=function()return not enabled end,
            get=function(info,key)assert(info[1]=="locations");reads=reads+1;return marks[key] end,
            set=function(info,key,v)assert(info.option.arg==marks);marks[key]=v;writes=writes+1 end,arg=marks},
        provider=group,debug=toggle("Debug",function()return debug end,function(_,v)debug=v end),
        draft={type="input",name="Label",get=function()return owner end,set=function()error("draft committed") end}}}
    local opts={scope=function()return owner end}
    local w,b=setup("HomeKT",root,{{bind={"tint"}},{bind={"locations"},order={"bags","bank","merchant"},reason="Turn on Icon tint"},
        {bind={"provider"}},{bind={"provider","cost"}},{bind={"provider","help"}},{bind={"provider","why"}},{bind={"debug"}},{bind={"draft"}}},opts)
    assert(w.form,opts.error)
    local r=w.form.rows
    ctx.eq(reads,3)
    ctx.ok(not w.pane and r[5].frame:IsVisible() and not r[6].frame:IsVisible())
    ctx.click(r[2].buttons[2])
    ctx.advance(.1)
    ctx.eq(writes,1)
    ctx.eq(reads,6)
    ctx.ok(marks.bank)
    ctx.click(r[1].control)
    ctx.advance(.1)
    ctx.ok(not enabled)
    ctx.eq(r[2].buttons[2].reason,"Turn on Icon tint")
    ctx.click(r[4].control)
    ctx.advance(.1)
    ctx.ok(not estimate)
    ctx.click(r[7].control)
    ctx.advance(.1)
    ctx.ok(debug)
    local edit=r[8].inputs.value
    edit:SetFocus()
    edit:SetText("unfinished")
    edit:GetScript("OnTextChanged")(edit,true)
    missing=true
    assert(b.Notify("HomeKT"))
    ctx.advance(.1)
    ctx.ok(r[6].frame:IsVisible() and not r[5].frame:IsVisible())
    ctx.eq(edit:GetText(),"unfinished")
    owner="Travel"
    assert(w.Refresh())
    ctx.eq(edit:GetText(),"Travel")
    ctx.eq(writes,1)
    w.Close()
    assert(b.Notify("HomeKT"))
    ctx.advance(.1)
    ctx.eq(w.form,nil)
    b.Release()
end)

ct.test("CT and DDT decisions guard eligibility, owner, target, release and reentry",function(ctx)
    local owner,target,disabled,writes,asked="Default","Run 8",false,0,0
    local handler={}
    function handler:Ask(info)
        assert(info[2]=="delete")
        asked=asked+1
        return "Delete "..target.."?"
    end
    function handler:Apply(info)
        assert(info.handler==handler)
        writes=writes+1
    end
    local root={type="group",name="CT",handler=handler,args={home={type="group",name="Home",args={
        delete={type="execute",name="Delete run",confirm="Ask",disabled=function()return disabled end,func="Apply"},
        clear={type="execute",name="Clear tally",confirm=true,confirmText="Forget recorded purchases?",func="Apply"}}}}}
    local opts={scope=function()return owner end}
    local w,b=setup("PastRuns",root,{{bind={"home","delete"},target=function()return target end},
        {bind={"home","clear"},target=function()return owner end}},opts)
    assert(w.form,opts.error)
    local function ask(i)
        ctx.ok(w.form.rows[i or 1].buttons[1]:GetWidth()<=160,"registered command fits its caption")
        ctx.click(w.form.rows[i or 1].buttons[1])
        local p=assert(w.form.prompt)
        ctx.ok(p.frame:IsVisible())
        return p
    end
    local p=ask()
    ctx.click(p.cancel)
    ctx.eq(asked,1)
    ask()
    p.frame:GetScript("OnKeyDown")(p.frame,"ESCAPE")
    ctx.ok(not p.frame:IsVisible())
    ask()
    target="Run 9"
    ctx.click(p.confirm)
    p.Close()
    ask()
    owner="Other"
    ctx.click(p.confirm)
    p.Close()
    assert(w.Refresh())
    ask()
    disabled=true
    ctx.click(p.confirm)
    p.Close()
    disabled=false
    ask()
    assert(w.Open("about"))
    ctx.ok(not p.frame:IsVisible())
    p.confirm:Click()
    ctx.eq(writes,0)
    assert(w.Open("home"))
    ask()
    ctx.click(p.confirm)
    p.confirm:Click()
    ctx.eq(writes,1)
    ctx.advance(.1)
    ask(2)
    ctx.click(p.confirm)
    ctx.eq(writes,2)
    ctx.advance(.1)
    ask()
    assert(b.Notify("PastRuns"))
    p.confirm:Click()
    ctx.eq(writes,2)
    w.Close()
    b.Release()
end)

ct.test("Missing registered field reports its path and recovers on Retry without an Ace pane",function(ctx)
    local args={}
    local opts={}
    local root={type="group",name="ST",args={home={type="group",name="Home",args=args}}}
    local w,b=setup("HomeST",root,{{bind={"home","missing"}}},opts)
    ctx.ok(w.status and not w.form and not w.pane)
    ctx.ok(opts.message:find("home.missing",1,true))
    ctx.ok(opts.error:find("missing",1,true))
    args.missing={type="toggle",name="Restored",get=function()return true end,set=function()error("write") end}
    assert(b.Notify("HomeST"))
    assert(w.Retry())
    ctx.ok(w.form.rows[1].control:GetChecked())
    w.Close()
    b.Release()
end)

ct.test("approval cannot move to a new target or owner even during validation",function(ctx)
    local meta={__eq=function()return true end}
    local function token()return setmetatable({},meta)end
    local owner,target=token(),token()
    local writes,asks=0,0
    local function apply()writes=writes+1 end
    local root={type="group",name="Plan",args={
        remove={type="execute",name="Remove plan",confirm=function()asks=asks+1;return "Remove?" end,
            validate=function()target=token();return true end,func=apply},
        export={type="execute",name="Export",func=apply},
        suspend={type="toggle",name="Suspend",get=function()return false end,
            validate=function()owner=token();return true end,set=apply}}}
    local w,b=setup("ScopeChange",root,{{bind={"remove"},target=function()return target end},
        {bind={"export"}},{bind={"suspend"}}},{scope=function()return owner end})
    local r=w.form.rows
    ctx.click(r[1].buttons[1])
    local p=w.form.prompt
    ctx.click(r[1].buttons[1])
    ctx.click(r[2].buttons[1])
    ctx.eq(asks,1)
    ctx.click(p.confirm)
    ctx.eq(writes,0)
    ctx.click(r[1].buttons[1])
    local prior=owner
    owner=token();assert(w.Refresh())
    owner=prior;assert(w.Refresh())
    ctx.ok(not p.frame:IsVisible())
    p.confirm:Click()
    ctx.click(r[3].control)
    ctx.eq(writes,0)
    w.Close()
    b.Release()
end)

ct.test("provider availability, validation errors and changed bounds survive recovery",function(ctx)
    local missing=true
    local args={scale={type="range",name="Scale",min=100,max=20,step=2,get=function()return 70 end,
        set=function()error("render cannot write")end},
        locked={type="toggle",name="Lock",get=function()return true end,
            validate=function()return "Read only" end,set=function()error("rejected")end},
        group={type="group",inline=true,name="Provider",hidden=function(info)
            return missing and #info==1 end,args={select={type="select",name="Vendor",hidden=false,
            values=function()assert(not missing);return {[8]="Tools"} end,get=function()return 8 end,set=function()end}}}}
    local settings={}
    local w,b=setup("Recovery",{type="group",name="Home",args=args},
        {{bind={"scale"}},{bind={"locked"}},{bind={"group","select"}}},settings)
    ctx.ok(w.status and settings.error:find("scale",1,true))
    args.scale.min,args.scale.max=50,100
    assert(b.Notify("Recovery"))
    assert(w.Retry())
    local r=w.form.rows
    ctx.ok(not r[3].frame:IsVisible())
    ctx.click(r[2].control)
    ctx.eq(r[2].error:GetText(),"Read only")
    missing=false
    args.scale.step=5
    assert(b.Notify("Recovery"))
    ctx.advance(.1)
    ctx.eq(r[1].slider:GetValueStep(),5)
    ctx.eq(r[3].control.title:GetText(),"Tools")
    ctx.ok(r[3].control.indicator and r[3].control:GetWidth()<=228)
    ctx.ok(r[3].frame:IsVisible())
    w.Close()
    b.Release()
end)

ct.test("recycled locations and changed profile keys release keyboard ownership",function(ctx)
    local writes,owner=0,"One"
    local values={bags="Bags",bank="Bank"}
    local w,b=setup("MultiFocus",{type="group",name="Bags",args={places={
        type="multiselect",name="Places",values=function()return values end,
        get=function()return true end,set=function()writes=writes+1 end}}},
        {{bind={"places"}}},{scope=function()return owner end})
    local row=w.form.rows[1]
    local frame=row.buttons[1]:GetParent()
    assert(row.Focus())
    values.bags=nil
    assert(b.Notify("MultiFocus"))
    ctx.advance(.1)
    frame:GetScript("OnKeyDown")(frame,"SPACE")
    assert(row.Focus())
    owner="Two"
    assert(w.Refresh())
    frame:GetScript("OnKeyDown")(frame,"SPACE")
    ctx.eq(writes,0)
    w.Close()
    b.Release()
end)

local function press(b)
    local down=b:GetScript("OnMouseDown")
    if down then down(b,"LeftButton") end
end

ct.test("releasing a registered action cannot write a replacement key or owner",function(ctx)
    local writes,owner=0,"One"
    local values={bags="A",bank="B"}
    local function write()writes=writes+1 end
    local w,b=setup("HeldActions",{type="group",name="Bags",args={
        places={type="multiselect",name="Places",values=function()return values end,
            get=function()return true end,set=write},
        mark={type="toggle",name="Mark",get=function()return true end,set=write},
        act={type="execute",name="Apply",func=write}}},
        {{bind={"places"}},{bind={"mark"}},{bind={"act"}}},{scope=function()return owner end})
    local rows=w.form.rows
    local recycled=rows[1].buttons[1]
    ctx.eq(recycled.title:GetText(),"A")
    press(recycled)
    values.bags=nil
    assert(b.Notify("HeldActions"))
    ctx.advance(.1)
    ctx.eq(recycled.title:GetText(),"B")
    recycled:Click()
    ctx.eq(writes,0)
    for _,button in ipairs({recycled,rows[2].control,rows[2].labelButton,rows[3].buttons[1]}) do
        press(button)
        owner=owner.."!"
        assert(w.Refresh())
        button:Click()
        ctx.eq(writes,0)
        ctx.ok(rows[2].control:GetChecked())
    end
    local question=assert(LibStub("LibThatThat-1.0").NewConfirmation(UIParent))
    assert(question.Open({title="Clear",summary="Clear log?",confirmTitle="Clear",
        label="Warning",reason="Cannot undo",confirm=function()error("not accepted")end}))
    rows[3].buttons[1]:Click()
    ctx.eq(writes,0)
    question.Close()
    press(recycled)
    assert(w.Refresh())
    recycled:Click()
    ctx.eq(writes,1)
    w.Close()
    b.Release()
end)
ct.test("held registered execute cannot change record within a profile",function(ctx)
    local writes,owner,target=0,"One","RecordA"
    local w,b=setup("ActionPressTarget",{type="group",name="Bags",args={act={
        type="execute",name=function()return "Apply "..target end,func=function()writes=writes+1 end}}},
        {{bind={"act"},target=function()return target end}},{scope=function()return owner end})
    local button=w.form.rows[1].buttons[1]
    ctx.eq(button.title:GetText(),"Apply RecordA")
    press(button)
    target="RecordB"
    assert(w.Refresh())
    ctx.eq(button.title:GetText(),"Apply RecordB")
    button:Click()
    ctx.eq(writes,0)
end)
ct.test("held registered toggle cannot run a replacement handler",function(ctx)
    local writes,owner=0,"One"
    local opt={type="toggle",name="Mark",get=function()return true end,set=function()writes=writes+1 end}
    local w,b=setup("TogglePressHandler",{type="group",name="Bags",args={mark=opt}},
        {{bind={"mark"}}},{scope=function()return owner end})
    local button=w.form.rows[1].control
    press(button)
    opt.name="Other"
    opt.set=function()writes=writes+99 end
    assert(b.Notify("TogglePressHandler"))
    ctx.advance(.1)
    button:Click()
    ctx.eq(writes,0)
end)
ct.test("direct settings actions reject owner changes before a delayed refresh",function(ctx)
    local writes,owner=0,"One"
    local lib=LibStub("LibThatThat-1.0")
    local page=assert(lib.NewFormPage({id="home",title="Home",scope=function()return owner end,
        items={{actions={{title="Apply",run=function()writes=writes+1 end}}}}}))
    local w=assert(lib.NewSettingsWindow({native=true,app="Direct",title="Direct",pages={page}}))
    assert(w.Open())
    local button=w.form.rows[1].buttons[1]
    press(button)
    owner="Two"
    button:Click()
    ctx.eq(writes,0)
end)

ct.test("#78 a registered action explains a block only while it is blocked",function(ctx)
    local cases={
        {app="AskDefault",stale="Unavailable · Selection changed. Try again.",
            off="Unavailable · This action is no longer available."},
        {app="AskTranslated",strings={unavailable="Nicht verfügbar",stale="Auswahl geändert.",disabled="Gesperrt."},
            stale="Nicht verfügbar · Auswahl geändert.",off="Nicht verfügbar · Gesperrt."},
        {app="AskReason",reason="Wait for the scan.",stale="Unavailable · Selection changed. Try again.",
            off="Unavailable · Wait for the scan."},
    }
    for _,case in ipairs(cases) do
        local target,owner,disabled,writes="Bank alt","One",false,0
        local opts={scope=function()return owner end,strings=case.strings}
        local w,b=setup(case.app,{type="group",name="Plans",args={remove={type="execute",name="Remove plan",
            confirm=true,confirmText="Delete the plan?",disabled=function()return disabled end,
            func=function()writes=writes+1 end}}},
            {{bind={"remove"},target=function()return target end,reason=case.reason}},opts)
        assert(w.form,opts.error)
        local function ask()
            ctx.click(w.form.rows[1].buttons[1])
            local p=assert(w.form.prompt)
            ctx.ok(p.frame:IsVisible() and p.confirm:IsEnabled())
            ctx.eq(p.status.frame:IsShown(),false,"no failure text while valid")
            return p
        end
        local function blocked(p,text)
            p.Refresh()
            ctx.ok(p.status.frame:IsVisible() and not p.confirm:IsEnabled())
            local found
            for _,region in ipairs({p.status.frame:GetRegions()}) do
                if region.GetText and region:GetText()==text then found=true end
            end
            ctx.ok(found,text)
            p.confirm:Click()
        end
        local p=ask()
        -- A scrolling ancestor would clip the title and consequence.
        local parent=p.frame:GetParent()
        while parent do
            ctx.ok(parent:GetObjectType()~="ScrollFrame","outside the scroll area")
            parent=parent:GetParent()
        end
        target="Other"; blocked(p,case.stale); target="Bank alt"
        owner="Two"; blocked(p,case.stale); owner="One"
        disabled=true; blocked(p,case.off); disabled=false
        p.Refresh()
        ctx.eq(p.status.frame:IsShown(),false,"text clears when valid again")
        ctx.click(p.cancel)
        ctx.eq(writes,0)
        p=ask()
        ctx.click(p.confirm)
        p.confirm:Click()
        ctx.eq(writes,1)
        w.Close()
        b.Release()
    end
end)
