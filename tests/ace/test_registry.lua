local ct=...
local function controller()
    return assert(LibStub("LibThatThat-1.0").NewSettingsRegistry())
end
local function group(name)
    return {type="group",name=name,args={}}
end
local function fails(ctx,reason,value,why)
    ctx.eq(value,nil)
    ctx.eq(why,reason)
end

ct.test("DDT refreshes only the subscribed app once as the class changes",function(ctx)
    local registry=LibStub("AceConfigRegistry-3.0")
    local a,b=controller(),controller()
    local class="Mage"
    local function options(ui,who,app)
        assert(ui=="dialog" and who=="LibThatThat-1.0" and app=="DontDoThat_watch")
        return group("Watch "..class)
    end
    for _,app in ipairs({"DontDoThat","DontDoThat_parent","DontDoThat_watch","DontDoThat_progress",
        "DontDoThat_appearance","DontDoThat_advanced","DontDoThat_profiles","DontDoThat_about"}) do
        local source=app=="DontDoThat_watch" and options or group(app)
        assert(a.Register(app,source))
        local getter=registry:GetOptionsTable(app)
        assert(a.Register(app,source))
        ctx.eq(registry:GetOptionsTable(app),getter)
    end
    local app="DontDoThat_watch"
    local cv="ClosestVendor"
    local tree=group("Händler")
    assert(b.Register(cv,tree))
    ctx.eq(registry:GetOptionsTable(cv,"dialog","LibThatThat-1.0"),tree)
    local count,other,external=0,0,0
    local shown
    local function refresh(changed)
        count=count+1
        shown=registry:GetOptionsTable(changed,"dialog","LibThatThat-1.0").name
        a.Notify(changed)
    end
    local listener={}
    registry.RegisterCallback(listener,"ConfigTableChange",function(_,name)
        if name==app then external=external+1 end
    end)
    local unsubscribe=assert(a.Subscribe(app,refresh))
    ctx.eq(a.Subscribe(app,refresh),unsubscribe)
    assert(a.Subscribe("DontDoThat_profiles",function()other=other+1 end))
    assert(b.Subscribe(cv,function()other=other+1 end))
    assert(a.Notify(app))
    ctx.eq(count,1)
    ctx.eq(external,1)
    ctx.eq(other,0)
    ctx.eq(shown,"Watch Mage")
    class="Rogue"
    registry:NotifyChange(app)
    ctx.eq(count,2)
    ctx.eq(external,2)
    ctx.eq(shown,"Watch Rogue")
    unsubscribe()
    local again=assert(a.Subscribe(app,refresh))
    unsubscribe()
    assert(a.Notify(app))
    ctx.eq(count,3)
    again()
    registry:NotifyChange(app)
    ctx.eq(count,3)
    a.Release()
    a.Release()
    registry:NotifyChange("DontDoThat_profiles")
    ctx.eq(other,0)
    assert(b.Notify(cv))
    ctx.eq(other,1)
    registry.UnregisterCallback(listener,"ConfigTableChange")
    b.Release()
end)

ct.test("owners cannot replace or notify another registration, including a legacy app",function(ctx)
    local registry=LibStub("AceConfigRegistry-3.0")
    local a,b=controller(),controller()
    local tree,other=group("Materials"),group("Materials 2")
    local app="KT_Materials"
    fails(ctx,"app",a.Register(" ",tree))
    fails(ctx,"options",a.Register(app,{}))
    fails(ctx,"options",a.Register(app,3))
    fails(ctx,"unregistered",a.Subscribe(app,function()end))
    fails(ctx,"unregistered",a.Notify(app))
    assert(a.Register(app,tree))
    fails(ctx,"callback",a.Subscribe(app,{}))
    local getter=registry:GetOptionsTable(app)
    fails(ctx,"conflict",a.Register(app,other))
    fails(ctx,"conflict",b.Register(app,tree))
    fails(ctx,"unregistered",b.Notify(app))
    ctx.eq(registry:GetOptionsTable(app),getter)
    a.Release()
    fails(ctx,"released",a.Notify(app))
    fails(ctx,"released",a.Register(app,tree))
    fails(ctx,"released",a.Subscribe(app,function()end))
    fails(ctx,"conflict",b.Register(app,other))
    assert(b.Register(app,tree))
    ctx.eq(registry:GetOptionsTable(app),getter)
    local calls=0
    assert(b.Subscribe(app,function()calls=calls+1 end))
    registry:RegisterOptionsTable(app,other)
    fails(ctx,"conflict",b.Register(app,tree))
    fails(ctx,"conflict",b.Notify(app))
    registry:NotifyChange(app)
    ctx.eq(calls,0)
    b.Release()
    local foreign=controller()
    fails(ctx,"conflict",foreign.Register(app,other))
    ctx.eq(registry:GetOptionsTable(app,"dialog","LibThatThat-1.0"),other)
    foreign.Release()
end)

ct.test("KT groups inherit methods and maintain one provider revision and one write per edit",function(ctx)
    local bridge=controller()
    local app="KT registered locations"
    local marks={bags=true,bank=false}
    local root,field,shown,hidden
    local calls,reads,writes,refreshes=0,0,0,0
    local handler={}
    local function check(info)
        assert(info[0]==app and info.appName==app and info.options==root)
        assert(info.option==field and info.arg==marks and info.handler==handler)
        assert(info.uiType=="dialog" and info.uiName=="LibThatThat-1.0" and info.type=="multiselect")
        assert(table.concat(info,"/")=="home/locations")
    end
    function handler:Get(info,id)
        check(info)
        reads=reads+1
        return marks[id]
    end
    function handler:Set(info,id,value)
        check(info)
        marks[id]=value
        writes=writes+1
        LibStub("AceConfigRegistry-3.0"):NotifyChange(app)
    end
    function handler:Choices(info)
        check(info)
        return {bags="Bags",bank="Bank"}
    end
    function handler:Validate(info,key)
        check(info)
        if key=="bags" then return "Keep Bags enabled" end
        return true
    end
    local function build()
        calls=calls+1
        field={type="multiselect",name="Show marks in",desc=function(info)check(info);return "Bags and bank" end,
            values="Choices",arg=marks}
        root={type="group",name="Materials",handler={},get="Get",set="Set",validate="Validate",args={
            home={type="group",name="Home",handler=handler,inline=true,
                disabled=function()return not shown end,hidden=function()return hidden end,
                args={locations=field,help={type="description",name="Select a location."}}}}}
        return root
    end
    assert(bridge.Register(app,build))
    assert(bridge.Subscribe(app,function()refreshes=refreshes+1 end))
    local path={"home","locations"}
    local entry=assert(bridge.Resolve(app,path))
    path[2]="help"
    check(entry.info)
    ctx.eq(entry.option,field)
    ctx.eq(select(2,entry.Read("name")),"Show marks in")
    ctx.eq(select(2,entry.Read("desc")),"Bags and bank")
    ctx.eq(select(2,entry.Read("values")).bank,"Bank")
    ctx.eq(select(2,entry.Read("disabled")),true)
    local note=assert(bridge.Resolve(app,path))
    ctx.eq(select(2,note.Read("name")),"Select a location.")
    ctx.eq(calls,1)
    ctx.eq(select(2,entry.Read("get","bags")),true)
    ctx.eq(select(2,entry.Read("get","bank")),false)
    ctx.eq(reads,2)
    fails(ctx,"disabled",entry.Commit("set","bank",true))
    shown=true
    hidden=true
    fails(ctx,"hidden",entry.Commit("set","bank",true))
    hidden=false
    fails(ctx,"Keep Bags enabled",entry.Commit("set","bags",false))
    fails(ctx,"choice",entry.Commit("set","missing",true))
    fails(ctx,"member",entry.Read("set","bank",true))
    fails(ctx,"member",entry.Commit("func"))
    ctx.eq(writes,0)
    ctx.eq(refreshes,0)
    assert(entry.Commit("set","bank",true))
    ctx.eq(writes,1)
    ctx.eq(refreshes,1)
    ctx.eq(reads,2)
    fails(ctx,"stale",entry.Commit("set","bank",false))
    fails(ctx,"stale",note.Read("name"))
    local reopened=assert(bridge.Resolve(app,{"home","locations"}))
    ctx.eq(calls,2)
    ctx.eq(select(2,reopened.Read("get","bank")),true)
    ctx.eq(writes,1)
    bridge.Release()
    fails(ctx,"stale",reopened.Read("get","bags"))
end)

ct.test("registered non-profile actions preserve named callbacks, explicit validation and stale guards",function(ctx)
    local bridge=controller()
    local app="CT plans"
    local runs,asked,changes=0,0,0
    local permitted=false
    local handler={}
    local action={type="execute",name="Remove",arg="R-1",validate="Allowed"}
    local function check(info)
        assert(info.handler==handler and info.option==action and info.arg=="R-1")
    end
    function handler:Ask(info)
        check(info)
        asked=asked+1
        return "Remove "..info.arg.."?"
    end
    function handler:Allowed(info) check(info);return permitted end
    function handler:Run(info) check(info);runs=runs+1 end
    local root={type="group",name="Plans",handler=handler,func="Run",confirm="Ask",args={
        remove=action,clear={type="execute",name="Clear",confirm=true,confirmText="Clear history?",arg="K"}}}
    assert(bridge.Register(app,root))
    assert(bridge.Subscribe(app,function()changes=changes+1 end))
    local binding=assert(bridge.Resolve(app,{"remove"}))
    local clear=assert(bridge.Resolve(app,{"clear"}))
    ctx.eq(asked,0)
    ctx.eq(select(2,clear.Read("confirmText")),"Clear history?")
    ctx.eq(select(2,binding.Read("confirm")),"Remove R-1?")
    fails(ctx,"validate",binding.Commit("func"))
    permitted=true
    local run=handler.Run
    handler.Run=function()runs=99 end
    fails(ctx,"stale",binding.Commit("func"))
    handler.Run=run
    root.args.remove=root.args.clear
    fails(ctx,"stale",binding.Commit("func"))
    root.args.remove=action
    ctx.eq(runs,0)
    assert(binding.Commit("func"))
    fails(ctx,"stale",binding.Commit("func"))
    ctx.eq(runs,1)
    ctx.eq(asked,1)
    ctx.eq(changes,1)
    local nextBinding=assert(bridge.Resolve(app,{"remove"}))
    action.arg="R-2"
    fails(ctx,"stale",nextBinding.Commit("func"))
    ctx.eq(runs,1)
    bridge.Release()
end)

ct.test("malformed paths, hidden Profiles and unsupported members cannot invoke a writer",function(ctx)
    local bridge=controller()
    local app="Ordinary actions"
    local calls=0
    local function run()calls=calls+1 end
    local tree={type="group",name="Options",args={
        profiles={type="group",name="Profile settings",args={reset={type="execute",name="Reset",func=run}}},
        legacy={type="group",name="Profiles",args={reset={type="execute",name="Reset",func=run}}},
        key={type="keybinding",name="Key"},
        noWriter={type="toggle",name="Missing",get=function() return false end},
        unsafe={type="toggle",name="Other",confirm=true,get=function() return true end,set=run},
        bad={type="execute",name="Bad",func="missing"},
        fail={type="execute",name="Fail",func=function()return false end},
        flag={type="toggle",name="Flag",get=function()error("broken")end,set=run}}}
    assert(bridge.Register(app,tree))
    for _,path in ipairs({{},{" "},{false},{[2]="flag"},{field="flag"},"flag"}) do
        fails(ctx,"path",bridge.Resolve(app,path))
    end
    fails(ctx,"profiles",bridge.Resolve(app,{"profiles","reset"}))
    fails(ctx,"profiles",bridge.Resolve(app,{"legacy","reset"}))
    fails(ctx,"missing",bridge.Resolve(app,{"absent"}))
    fails(ctx,"unsupported",bridge.Resolve(app,{"key"}))
    fails(ctx,"set",bridge.Resolve(app,{"noWriter"}))
    fails(ctx,"confirm",bridge.Resolve(app,{"unsafe"}))
    fails(ctx,"handler",bridge.Resolve(app,{"bad"}))
    fails(ctx,"rejected",assert(bridge.Resolve(app,{"fail"})).Commit("func"))
    ctx.eq(assert(bridge.Resolve(app,{"flag"})).Read("get"),nil)
    ctx.eq(calls,0)
    bridge.Release()
end)

ct.test("callbacks keep original arity, argument identity and one notification after validation",function(ctx)
    local bridge=controller()
    local app="Edit"
    local changed,writes,called=0,0,0
    local edit
    local tree=group(app)
    tree.validate=function(_,value)
        if value=="AA" then return nil end
        if value=="BB" then bridge.Notify(app) end
        return true
    end
    tree.args.edit={type="input",name="Name",pattern="^%u%u$",
        get=function()return "AB" end,
        set=function(info,...)
            assert(select("#",...)==1 and info[1]=="edit")
            writes=writes+1
            local ok,why=edit.Commit("set","AB")
            assert(not ok and why=="busy")
        end}
    tree.args.cancel={type="execute",name="Cancel",func=function(_,...)
        assert(select("#",...)==0)
        called=called+1
    end}
    tree.args.color={type="color",name="Tint",hasAlpha=true,
        get=function()return 0,.25,.5,.75 end,
        set=function(_,...) assert(select("#",...)==4);writes=writes+1 end}
    assert(bridge.Register(app,tree))
    assert(bridge.Subscribe(app,function()changed=changed+1 end))
    edit=assert(bridge.Resolve(app,{"edit"}))
    fails(ctx,"validate",edit.Commit("set","A"))
    fails(ctx,"validate",edit.Commit("set","AA"))
    fails(ctx,"stale",edit.Commit("set","BB"))
    ctx.eq(writes,0)
    ctx.eq(changed,1)
    edit=assert(bridge.Resolve(app,{"edit"}))
    edit.info[1]="cancel"
    assert(edit.Commit("set","AB"))
    ctx.eq(writes,1)
    ctx.eq(changed,2)
    local action=assert(bridge.Resolve(app,{"cancel"}))
    ctx.eq(select(2,action.Read("confirm")),nil)
    assert(action.Commit("func"))
    ctx.eq(called,1)
    ctx.eq(changed,3)
    local color=assert(bridge.Resolve(app,{"color"}))
    local ok,r,g,b,a=color.Read("get")
    ctx.ok(ok and r==0 and g==.25 and b==.5 and a==.75)
    fails(ctx,"value",color.Commit("set",2,0,0,.8))
    fails(ctx,"value",color.Commit("set",0,.3,.7,0/0))
    assert(color.Commit("set",0,.3,.7,.5))
    ctx.eq(writes,2)
    ctx.eq(changed,4)
    bridge.Release()
end)
