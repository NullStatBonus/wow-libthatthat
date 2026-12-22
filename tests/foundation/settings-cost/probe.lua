local ct=...
local kind="__KIND__"
local clock,gc=os.clock,collectgarbage
local n=150
local function memory()
    gc("collect")
    gc("collect")
    return gc("count")
end

ct.test("settings cost "..kind,function(ctx)
    local file=assert(io.open('__DIR__/'..ct.client..'.txt',"w"))
    local lib=LibStub("LibThatThat-1.0")
    local reg=LibStub("AceConfigRegistry-3.0",true)
    local gui=LibStub("AceGUI-3.0",true)
    local dialog=LibStub("AceConfigDialog-3.0",true)
    local ns,app=ctx.ns,"TrailKit"
    local db=ns.db or assert(ns.OpenDatabase({profile={greet=false}}))
    ns.db=db
    local active=db:GetCurrentProfile()
    ctx.eq(db.profile.greet,false)
    db.sv.profiles.Second={greet=true}
    db.sv.profileKeys["Other - Realm"]="Second"
    ctx.eq(#db:GetProfiles(),2)
    local view,bridge,reads=nil,nil,0
    if reg then
        local tree={type="group",name=app,args={
            home={type="group",name="Home",args={
                greet={type="toggle",name="Show greeting",
                    get=function() reads=reads+1;return db.profile.greet end,
                    set=function() error("a render must never write") end}}}}}
        local home={id="home",title="Home"}
        local profiles={id="profiles",title="Profiles"}
        if kind=="C" then
            bridge=assert(lib.NewSettingsRegistry())
            assert(bridge.Register(app,tree))
            home=assert(lib.NewFormPage({id="home",title="Home",registry=bridge,app=app,
                items={{bind={"home","greet"}}}}))
        else
            -- Historical CheckThat shape. A bare AceDBOptions root would skip
            -- inline-group layout and undercount the original pooled widgets.
            local manage=LibStub("AceDBOptions-3.0"):GetOptionsTable(db)
            manage.inline,manage.order,manage.name=true,100,"Manage profiles"
            manage.childGroups,manage.desc=nil,nil
            tree.args.profiles={type="group",name="Profiles",args={
                title={type="header",order=1,name="Profiles"},
                intro={type="description",order=2,name="Choose which characters share settings.",
                    width="full",fontSize="medium"},
                gap={type="description",order=3,name=" ",width="full",fontSize="small"},
                current={type="description",order=4,name=function() return db:GetCurrentProfile() end,
                    width="full",fontSize="medium"},
                manage=manage}}
            reg:RegisterOptionsTable(app,tree)
        end
        if kind~="14" and kind~="stock" then
            profiles=assert(lib.NewProfilesPage(ns.ProfileActions(db)))
        end
        if kind~="stock" then
            view=assert(lib.NewSettingsWindow({app=app,title=app,native=kind=="C",
                scope=function()return db:GetCurrentProfile() end,pages={home,profiles}}))
        end
    else
        assert(not gui and not dialog)
        ctx.slash("/trailkit")
        view=assert(ns.window)
    end

    local function drain()
        if dialog then
            local on=dialog.frame:GetScript("OnUpdate")
            if on then on(dialog.frame,0) end
        end
        ctx.advance(0)
    end
    local function notify()
        if bridge then assert(bridge.Notify(app)) else reg:NotifyChange(app) end
    end
    local function counter(target,key)
        local calls,original=0,assert(target[key])
        target[key]=function(...)
            calls=calls+1
            return original(...)
        end
        return function()
            target[key]=original
            return calls
        end
    end
    local function run(page,action)
        local function update()
            if action then action() end
            drain()
        end
        reads=0
        for _=1,12 do update() end
        local counts={}
        if gui then
            for _,widget in ipairs({"ScrollFrame","SimpleGroup","InlineGroup","Label","Heading",
                "CheckBox","Button","Dropdown","Dropdown-Pullout","EditBox"}) do
                counts[widget]=gui:GetWidgetCount(widget)
            end
        end
        local retained=memory()
        local t=clock()
        for _=1,n do update() end
        local cpu=(clock()-t)*1000/n
        -- Bound peak RAM even when the two simulator passes allocate GiB.
        local alloc,before=0,memory()
        gc("stop")
        for i=1,n do
            update()
            local used=gc("count")-before
            if i==n or used>128*1024 then
                alloc=alloc+used
                before=memory()
                gc("stop")
            end
        end
        gc("restart")
        local delta=memory()-retained
        if bridge then ctx.eq(reads,page=="home" and (12+2*n) or 0) end
        local frames=counter(_G,"CreateFrame")
        local widgets=gui and counter(gui,"Create")
        local renders=dialog and counter(dialog,"Open")
        local refresh=view and counter(view,"Refresh")
        local pane=view and view.pane
        local layout=gui and gui:GetLayout("LibThatThatRowsV5")
        local rowCalls,rowMs,rowKiB=0,0,0
        if layout then
            gui:RegisterLayout("LibThatThatRowsV5",function(...)
                local t,b=clock(),gc("count")
                layout(...)
                rowCalls=rowCalls+1
                rowMs=rowMs+clock()-t
                rowKiB=rowKiB+gc("count")-b
            end)
        end
        memory()
        gc("stop")
        local dispatch,drained=0,0
        reads=0
        for _=1,3 do
            if bridge and page=="home" then db.profile.greet=not db.profile.greet end
            local t=clock()
            if action then action() end
            local d=clock()
            drain()
            dispatch=dispatch+d-t
            drained=drained+clock()-d
            if bridge and page=="home" then
                local checkbox=view.form.rows[1].control
                ctx.ok(checkbox:IsVisible())
                ctx.eq(not not checkbox:GetChecked(),db.profile.greet)
            end
        end
        gc("restart")
        if layout then gui:RegisterLayout("LibThatThatRowsV5",layout) end
        local f,w=frames(),widgets and widgets() or 0
        local opened,refreshed=renders and renders() or 0,refresh and refresh() or 0
        file:write(("%s %s %-9s %.3f ms %5.0f KiB retained %+.1f KiB | dispatch %.3f drain %.3f | rows %d %.3f ms %.0f KiB | frames %d widgets %d dialog %d refresh %d\n"):format(
            ct.client,kind,page,cpu,alloc/n,delta,dispatch*1000/3,drained*1000/3,
            rowCalls,rowMs*1000/3,rowKiB/3,f,w,opened,refreshed))
        file:flush()
        for widget,count in pairs(counts) do ctx.eq(gui:GetWidgetCount(widget),count) end
        if page=="idle" or page=="registry" or page=="timer" then
            ctx.eq(opened+refreshed,0)
        else
            ctx.eq(f,0)
            if kind=="stock" or pane then
                ctx.eq(opened,3)
                ctx.ok(w>0)
                if pane then ctx.eq(rowCalls,3) end
            else ctx.eq(opened+w,0) end
            if view then ctx.eq(refreshed,3) end
            if bridge and page=="home" then
                ctx.eq(reads,3)
                db.profile.greet=false
            end
        end
    end
    if view then view.Close() end
    run("idle")
    local function noop() end
    run("timer",function() C_Timer.After(0,noop) end)
    if reg then run("registry",notify) end
    for _,page in ipairs({"home","profiles"}) do
        if view then
            assert(view.Open(page))
            ctx.eq(view.id,page)
            if page=="profiles" and kind~="14" then ctx.ok(view.profiles and not view.pane) end
        else dialog:Open(app,page) end
        if kind=="legacy" then
            local function refresh()assert(view.Refresh())end
            run("direct-"..page,refresh)
            run("scheduled-"..page,function()C_Timer.After(0,refresh)end)
        end
        if reg and not (bridge and page=="profiles") then
            run(page,notify)
        else
            run(page,function()assert(view.Refresh())end)
        end
        ctx.eq(db:GetCurrentProfile(),active)
        ctx.eq(db.profile.greet,false)
        if view then view.Close() else dialog:Close(app) end
        drain()
        if bridge then
            local old=reads
            notify()
            drain()
            ctx.eq(reads,old)
        end
    end
    file:close()
end)
