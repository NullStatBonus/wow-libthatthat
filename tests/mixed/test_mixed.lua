-- UI from an older copy stays live after a newer copy loads. Both must act as one library.
local ct=...

-- Copies before minor 19 keep this state to themselves, and always will. From 19
-- on there are no gaps.
local floor=19
local gaps={windows=true,focus=true,confirmation=true,style=true,escape=true,popupRgb=true,
    formLayout=true,launcher=true,profiles=true,live=true,shift=true}

local function upgrade(ctx)
    if not ctx.ns.newer then ctx.ns.loadNewer() end
    return ctx.ns.newer
end
local function shared(gap,ctx,check)
    if ctx.ns.oldMinor>=floor or not gaps[gap] then return check() end
    ctx.ok(not pcall(check),gap.." works across copies. Remove it from gaps")
end
local function render() return 100 end
local function window(lib,title)
    return assert(lib.NewWindow({title=title,width=500,height=300,render=render}))
end
local function button(lib,parent)
    return assert(lib.NewControl(parent or UIParent,{kind="button",title="Run",run=function() end}))
end
local function ringed(control)
    local ring=control.buttons[1].focusRing
    return ring and ring[1]:IsShown() and true or false
end
local function question(lib,parent,done)
    local dialog=assert(lib.NewConfirmation(parent))
    return dialog,{title="Sell",summary="Sell this item?",label="Warning",confirmTitle="Sell",
        reason="No refund.",confirm=done}
end
-- Run each check inside one copy first, so a gap can only mean a failed handoff.
local function both(ctx,gap,check)
    upgrade(ctx)
    check(ctx.ns.newer,ctx.ns.newer)
    shared(gap,ctx,function() check(ctx.ns.old,ctx.ns.newer) end)
end

ct.test("mixed/versions both copies are live",function(ctx)
    upgrade(ctx)
    local lib,minor=LibStub("LibThatThat-1.0")
    ctx.eq(minor,ctx.ns.newMinor)
    ctx.ok(ctx.ns.oldMinor<ctx.ns.newMinor)
    ctx.ok(ctx.ns.old.NewWindow~=lib.NewWindow)
end)

ct.test("mixed/controllers older UI keeps working",function(ctx)
    local old=window(ctx.ns.old,"Old")
    old.Open()
    upgrade(ctx)
    ctx.ok(old.frame:IsVisible())
    old.Close()
    ctx.ok(not old.frame:IsVisible())
    local runs=0
    local dialog,request=question(ctx.ns.old,UIParent,function() runs=runs+1 end)
    assert(dialog.Open(request))
    ctx.click(dialog.confirm)
    ctx.eq(runs,1)
end)

-- Loading a newer copy must not reset anything that older UI already uses.
ct.test("mixed/live an upgrade keeps open UI",function(ctx)
    local old=ctx.ns.old
    local a=window(old,"A")
    a.Open()
    local styled=CreateFrame("Frame",nil,UIParent)
    assert(old.SetButtonStyle(styled,"gold"))
    local held=button(old)
    assert(held.Focus())
    local dialog,ask=question(old,UIParent,function() end)
    local newer=upgrade(ctx)
    shared("live",ctx,function()
        assert(button(newer,styled).buttons[1].buttonStyle=="gold")
        local b=window(newer,"B")
        b.Open()
        assert(b.frame:GetFrameLevel()-a.frame:GetFrameLevel()>=32)
        assert(not ringed(held))
        b.Close()
        assert(dialog.Open(ask))
        local late,again=question(newer,UIParent,function() end)
        local ok,why=late.Open(again)
        late.Close()
        assert(not ok and why=="busy")
    end)
    dialog.Close()
    a.Close()
    ctx.ok(not a.frame:IsVisible() and not dialog.frame:IsVisible())
end)

ct.test("mixed/shift one redraw for each Shift press",function(ctx)
    TooltipDataProcessor=nil
    local tips=ctx.ns.old.ItemTooltips
    local redraws=0
    local tip={hooks={}}
    function tip:HasScript() return true end
    function tip:HookScript(key,fn) self.hooks[key]=fn end
    function tip:IsShown() return true end
    function tip:GetItem() return "Bar","item:12360" end
    function tip:AddLine() end
    local function redraw() redraws=redraws+1 end
    tips.Register("Mixed","shift",1,function() return {heading="A"} end)
    local first=assert(tips.AttachWithShift(tip,redraw))
    tip.hooks.OnTooltipSetItem()
    upgrade(ctx)
    ctx.eq(LibStub("LibThatThat-1.0").ItemTooltips,tips)
    local second=assert(tips.AttachWithShift(tip,redraw))
    local down=false
    IsShiftKeyDown=function() return down end
    local function press(state)
        down=state
        ctx.fire("MODIFIER_STATE_CHANGED","LSHIFT",state and 1 or 0)
        tip.hooks.OnTooltipCleared()
        tip.hooks.OnTooltipSetItem() -- the item data answers after the redraw request
    end
    shared("shift",ctx,function()
        press(true)
        assert(redraws==1,redraws)
        first()
        press(false)
        assert(redraws==2,redraws)
    end)
    first();second()
    redraws=0
    press(not down)
    ctx.eq(redraws,0)
end)

ct.test("mixed/shift a redraw that detaches itself does not skip the next one",function(ctx)
    TooltipDataProcessor=nil
    upgrade(ctx)
    local tips=LibStub("LibThatThat-1.0").ItemTooltips
    local tip={hooks={}}
    function tip:HasScript() return true end
    function tip:HookScript(key,fn) self.hooks[key]=fn end
    function tip:IsShown() return true end
    function tip:GetItem() return "Bar","item:12360" end
    function tip:AddLine() end
    tips.Register("Mixed","detach",1,function() return {heading="A"} end)
    local first,second
    local calls=0
    first=assert(tips.AttachWithShift(tip,function() first(); return false end))
    second=assert(tips.AttachWithShift(tip,function() calls=calls+1 end))
    tip.hooks.OnTooltipSetItem()
    ctx.modifier("shift",true)
    ctx.eq(calls,1)
    ctx.modifier("shift",false)
    second()
end)

ct.test("mixed/windows share one stacking order",function(ctx)
    both(ctx,"windows",function(first,second)
        local a,b=window(first,"A"),window(second,"B")
        a.Open(); b.Open()
        local below,above=a.frame:GetFrameLevel(),b.frame:GetFrameLevel()
        a.Close(); b.Close()
        assert(above-below>=32,below.." "..above)
    end)
end)

ct.test("mixed/focus one control has keyboard focus",function(ctx)
    both(ctx,"focus",function(first,second)
        local a,b=button(first),button(second)
        assert(a.Focus()); assert(b.Focus())
        local stale,live=ringed(a),ringed(b)
        a.frame:Hide(); b.frame:Hide()
        assert(live and not stale)
    end)
end)

ct.test("mixed/confirmation one question at a time",function(ctx)
    both(ctx,"confirmation",function(first,second)
        local a,ask=question(first,UIParent,function() end)
        local b,again=question(second,UIParent,function() end)
        assert(a.Open(ask))
        local ok,why=b.Open(again)
        a.Close(); b.Close()
        assert(not ok and why=="busy")
    end)
end)

ct.test("mixed/style a parent keeps its button style",function(ctx)
    both(ctx,"style",function(first,second)
        local parent=CreateFrame("Frame",nil,UIParent)
        assert(first.SetButtonStyle(parent,"gold"))
        assert(button(second,parent).buttons[1].buttonStyle=="gold")
    end)
end)

ct.test("mixed/theme a parent keeps its style",function(ctx)
    upgrade(ctx)
    local function check(first,second)
        local parent=CreateFrame("Frame",nil,UIParent)
        assert(first.SetStyle(parent,{surface={.1,.2,.3}}))
        ctx.eq(second.styles[parent].surface[2],.2)
        -- A theme chosen through one copy also recolors what the other copy drew.
        local saved
        local themes=assert(first.NewThemes({get=function() return saved end,set=function(id) saved=id end}))
        local a=assert(first.NewWindow({title="A",style=themes.Style(),render=function() return 10 end}))
        local menu=assert(second.NewActionMenu(a.frame))
        local mark
        for region,m in pairs(second.styleMarks) do
            if region:GetParent()==menu.frame and m.role=="surface.panel.fill" then mark=m end
        end
        a.Open()
        themes.Select("frostguard")
        ctx.advance(1)
        ctx.ok(mark and math.abs(mark.now[1]-46/255)<.002,"menu from the other copy")
        a.Close()
    end
    check(ctx.ns.newer,ctx.ns.newer)
    -- SetStyle is new in minor 20.
    if ctx.ns.oldMinor>=20 then check(ctx.ns.old,ctx.ns.newer) end
end)

ct.test("mixed/escape a popup from the other copy closes first",function(ctx)
    both(ctx,"escape",function(first,second)
        local a=window(first,"A")
        local b,ask=question(second,a.frame,function() end)
        a.Open()
        assert(b.Open(ask))
        ctx.key(a.frame,"ESCAPE")
        local kept=a.frame:IsVisible() and b.frame:IsVisible()
        ctx.key(b.frame,"ESCAPE")
        local popped=a.frame:IsVisible() and not b.frame:IsVisible()
        ctx.key(a.frame,"ESCAPE")
        local closed=not a.frame:IsVisible()
        b.Close(); a.Close()
        assert(kept and popped and closed)
    end)
end)

ct.test("mixed/popupRgb a window tints popups from the other copy",function(ctx)
    both(ctx,"popupRgb",function(first,second)
        local a=assert(first.NewWindow({title="A",render=render,popupRgb={0,.5,0}}))
        local create,seen=CreateFrame,false
        CreateFrame=function(...)
            local f=create(...)
            local texture=f.CreateTexture
            f.CreateTexture=function(...)
                local t=texture(...)
                hooksecurefunc(t,"SetColorTexture",function(_,r,g,b)
                    seen=seen or r==0 and g==.5 and b==0
                end)
                return t
            end
            return f
        end
        local ok,err=pcall(second.NewActionMenu,a.frame)
        CreateFrame=create
        assert(ok,err)
        assert(seen)
    end)
end)

ct.test("mixed/formLayout a window keeps its form layout",function(ctx)
    both(ctx,"formLayout",function(first,second)
        local form
        local a=assert(first.NewSettingsWindow({native=true,app="Layout",title="Layout",formLayout={headings="rule"},
            pages={{id="home",title="Home",render=function(body,width)
                form=form or assert(second.NewForm(body,{{heading="Commands"}}))
                return form.Refresh(width)
            end}}}))
        assert(a.Open())
        local ruled=form.rows[1].rule
        a.Close()
        assert(ruled)
    end)
end)

ct.test("mixed/launcher one Game Settings entry for each app",function(ctx)
    local saved=rawget(_G,"Settings")
    local added=0
    _G.Settings={RegisterCanvasLayoutCategory=function(frame) return {frame=frame} end,
        RegisterAddOnCategory=function() added=added+1 end}
    local app=0
    local ok,err=pcall(both,ctx,"launcher",function(first,second)
        app,added=app+1,0
        local options={app="Launcher"..app,title="Launcher",action="Open"}
        local function settings(lib)
            return assert(lib.NewSettingsWindow({native=true,app=options.app,title="Launcher",
                pages={{id="home",title="Home",render=render}}}))
        end
        local a,b=settings(first),settings(second)
        local launch=assert(first.NewSettingsLauncher(a,options))
        local taken,why=second.NewSettingsLauncher(b,options)
        launch.Release()
        local again=second.NewSettingsLauncher(b,options)
        assert(not taken and why=="conflict" and again and added==1)
    end)
    _G.Settings=saved
    assert(ok,err)
end)

ct.test("mixed/profiles the other copy draws a shared Profiles page",function(ctx)
    both(ctx,"profiles",function(first,second)
        local data={active="Default",owner="Mixed",character="Aster",names={"Default"},deletable={}}
        local page=assert(first.NewProfilesPage({read=function() return data end,apply=function() end}))
        local a=assert(second.NewSettingsWindow({native=true,app="Mixed",title="Mixed",
            pages={{id="home",title="Home",render=render},page}}))
        assert(a.Open("profiles"))
        local drawn=a.profiles
        a.Close()
        assert(drawn)
    end)
end)

-- Minor 18 already hands its claims to a newer copy, so this has no gap.
ct.test("mixed/claims one owner for each settings app",function(ctx)
    local ace,trees={},{}
    function ace:GetOptionsTable(app) return trees[app] end
    function ace:RegisterOptionsTable(app,source) trees[app]=function() return source end end
    local callbacks=0
    function ace.RegisterCallback() callbacks=callbacks+1 end
    function ace.UnregisterCallback() callbacks=callbacks-1 end
    function ace:NotifyChange() end
    LibStub.libs["AceConfigRegistry-3.0"],LibStub.minors["AceConfigRegistry-3.0"]=ace,1
    local app=0
    local ok,err=pcall(both,ctx,"claims",function(first,second)
        app=app+1
        local name,tree="Claim"..app,{type="group",name="Claim",args={}}
        local a,b=assert(first.NewSettingsRegistry()),assert(second.NewSettingsRegistry())
        assert(a.Register(name,tree))
        local taken,why=b.Register(name,tree)
        assert(not taken and why=="conflict")
        a.Release()
        assert(b.Register(name,tree))
        assert(callbacks==1 or ctx.ns.oldMinor<floor)
        b.Release()
        assert(callbacks==0 or ctx.ns.oldMinor<floor)
    end)
    LibStub.libs["AceConfigRegistry-3.0"],LibStub.minors["AceConfigRegistry-3.0"]=nil,nil
    assert(ok,err)
end)

ct.test("mixed/options unknown options never block a call",function(ctx)
    local lib=upgrade(ctx)
    local extra={lttUnknownOption=true}
    local function with(options)
        for k,v in pairs(extra) do options[k]=v end
        return options
    end
    assert(lib.NewWindow(with({title="A",render=render})))
    assert(lib.NewControl(UIParent,with({kind="button",title="A",run=render})))
    assert(lib.NewFieldRow(UIParent,with({title="A",get=function() return "" end,set=render})))
    assert(lib.NewForm(UIParent,{with({title="A",get=function() return "" end,set=render})},nil,with({})))
    assert(lib.NewDrawer(UIParent,with({back="Back",render=render})))
    assert(lib.NewSettingsWindow(with({native=true,app="Mixed",title="A",
        pages={with({id="home",title="Home",render=render})}})))
    local dialog,request=question(lib,UIParent,function() end)
    assert(dialog.Open(with(request)))
    dialog.Close()
end)

-- Same calls, same default look. Compare what each copy paints and measures.
ct.test("mixed/look defaults match the older copy",function(ctx)
    local log
    local function watch(object,methods)
        local index=getmetatable(object).__index
        for _,method in ipairs(methods) do
            hooksecurefunc(index,method,function(_,...)
                if not log then return end
                local line={method}
                for i=1,select("#",...) do
                    local v=select(i,...)
                    if type(v)=="number" then v=("%.3f"):format(v) end
                    if type(v)=="string" or type(v)=="boolean" then line[#line+1]=tostring(v) end
                end
                log[#log+1]=table.concat(line," ")
            end)
        end
    end
    local probe=CreateFrame("Frame",nil,UIParent)
    watch(probe,{"SetSize","SetHeight"})
    watch(probe:CreateTexture(),{"SetColorTexture","SetHeight","SetSize"})
    watch(probe:CreateFontString(),{"SetTextColor","SetFontObject"})
    local function paint(lib)
        log={}
        window(lib,"A").Open()
        button(lib)
        assert(lib.NewPanel(UIParent))
        assert(lib.NewControl(UIParent,{kind="check",title="A",get=render,set=render}))
        assert(lib.NewFieldRow(UIParent,{kind="money",title="A",get=function() return 1 end,set=render})).Layout(400)
        local dialog,request=question(lib,UIParent,function() end)
        assert(dialog.Open(request))
        dialog.Close()
        local result=log
        log=nil
        table.sort(result)
        return result
    end
    local before,after=paint(ctx.ns.old),paint(upgrade(ctx))
    ctx.ok(#before>50,"too few paint calls: "..#before)
    ctx.eq(table.concat(after,"\n"),table.concat(before,"\n"))
end)

-- Addons with different copies share one notice bus.
ct.test("mixed/notices share one stack and one history",function(ctx)
    local old=ctx.ns.old
    if not old.RegisterNotices then
        upgrade(ctx)
        ctx.ok(ctx.ns.newer.RegisterNotices)
        return
    end
    local log={}
    local sounds=0
    PlaySound=function() sounds=sounds+1 end
    local function send(source,title,urgency)
        return source.Send({type="t",title=title,urgency=urgency,duration=2,sound={id=1}})
    end
    old.notices.settings=nil
    local split={notices={version=1,shared={changed=1,revision=1,writer="A",displays={mid={}},categories={combat={display="mid"}}}}}
    local a=assert(old.RegisterNotices("A",{title="A",saved=split}))
    local listener=assert(old.ObserveNotices("L",function(event,r) log[#log+1]=event.." "..r.title end))
    local function take() local text=table.concat(log,", "); log={}; return text end
    for i=1,4 do send(a,"a"..i,"low") end
    ctx.advance(1)
    ctx.eq(take(),"shown a1, shown a2, shown a3, waited a4")
    local impl,root=old.notices.impl,old.notices.root
    local stored,calls={},0
    local settings=assert(old.NoticeSettings("S",{saved=stored,changed=function() calls=calls+1 end}))
    assert(settings.SetAddon("Quiet",{muted=true})==nil) -- not here yet
    local hushed={}
    local quiet=assert(old.RegisterNotices("Quiet",{title="Quiet",saved=hushed}))
    assert(settings.SetAddon("Quiet",{muted=true}))
    ctx.advance(.01)
    calls=0
    assert(settings.Move())
    assert(a.OpenSettings())
    local panel=old.notices.panel
    local drawn,widget=0,nil
    if a.NewSettings then
        widget=assert(a.NewSettings(UIParent,function() drawn=drawn+1 end))
        widget.frame:SetPoint("TOPLEFT")
        assert(widget.Refresh(400)>0)
    end
    local newer=upgrade(ctx)
    if widget then -- the older copy's settings follow a change that the newer copy makes
        ctx.advance(.01)
        drawn=0
        assert(settings.SetLook({scale=1.1}))
        ctx.advance(.01)
        ctx.ok(drawn>0)
        assert(settings.SetLook({scale=false}))
        ctx.advance(.01)
        widget.frame:Hide()
        calls=0
    end
    ctx.ok(not panel.frame:IsShown() and old.notices.panel==nil)
    assert(a.OpenSettings()) -- the older handle opens the newer window
    ctx.ok(old.notices.panel~=panel and old.notices.panel.frame:IsShown())
    old.notices.panel.Close()
    ctx.eq(newer.notices.move,nil) -- the older copy's samples are gone
    ctx.eq(select(2,newer.NoticeSettings("S",{saved={}})),"registered")
    ctx.ok(newer.notices==old.notices and newer.notices.impl~=impl)
    ctx.advance(.1)
    ctx.eq(take(),"") -- no replay
    ctx.eq(sounds,1)
    -- A mute from the older copy counts in the newer one, also for a notice that another addon sends for it.
    ctx.eq(hushed.notices.shared.addons.Quiet.muted,true)
    ctx.eq(select(2,send(quiet,"q")),"muted")
    ctx.eq(select(2,a.Send({type="t",title="q",origin={id="Quiet",title="Quiet"}})),"muted")
    quiet.Release()
    ctx.advance(.01);take()
    -- The newer copy draws the same notices once.
    ctx.ok(old.notices.root~=root and not root:IsVisible() and old.notices.root:IsVisible())
    for i,row in ipairs(old.notices.root.places.shared.rows) do ctx.eq(row.title:GetText(),"a"..i) end
    ctx.eq(select(2,newer.RegisterNotices("A",{title="A",saved={}})),"registered")
    local b=assert(newer.RegisterNotices("B",{title="B",saved={}}))
    send(b,"b1","low")
    send(a,"fire","emergency")
    ctx.advance(.1)
    ctx.eq(take(),"shown fire, waited a1, waited b1")
    ctx.advance(1.6) -- a2 and a3 keep the second they had used
    ctx.eq(take(),"expired a2, expired a3, shown b1")
    ctx.advance(.1)
    a.Release();b.Release()
    ctx.advance(.1)
    ctx.eq(take(),"cancelled fire, cancelled a1, cancelled a4, cancelled b1")
    -- Both copies follow the display that the player chose.
    local late={}
    local c=assert(old.RegisterNotices("C",{title="C",saved=late,category="combat"}))
    ctx.eq(late.notices.shared.categories.combat.display,"mid")
    send(c,"c1","normal")
    ctx.advance(.1)
    ctx.eq(old.notices.shown["display:mid"][1].title,"c1")
    c.Release()
    -- The older settings handle changes what the newer copy draws.
    ctx.advance(.1);calls=0 -- the addons that came and went
    assert(settings.Reset())
    ctx.eq(newer.notices.settings.displays,nil)
    ctx.eq(late.notices.shared.displays.mid~=nil,true) -- a released addon gets no more changes
    ctx.eq(stored.notices.shared.writer,"S")
    ctx.advance(.1)
    ctx.eq(calls,1)
    settings.Release()
    listener.Release()
    old.notices.settings=nil
    ctx.eq(next(old.notices.sources),nil)
end)
-- Addons with different copies share one theme.
ct.test("mixed/a shared theme reaches both copies",function(ctx)
    local old=ctx.ns.old
    local bus=old.sharedTheme
    if not bus then
        upgrade(ctx)
        ctx.ok(ctx.ns.newer.sharedTheme)
        return
    end
    bus.settings=nil
    local function addon(lib,id)
        local db={profile={look={shared=true}},global={}}
        local themes=assert(lib.NewThemes({id=id,saved=db.global,look=function() return db.profile.look end,
            get=function() return db.profile.theme end,set=function(v) db.profile.theme=v end}))
        return themes,db
    end
    local a,first=addon(old,"SharedA")
    assert(a.SelectShared("frostguard"))
    local newer=upgrade(ctx)
    ctx.ok(newer.sharedTheme==bus)
    local b,second=addon(newer,"SharedB")
    ctx.eq(b.Selected(),"frostguard");ctx.eq(second.global.sharedTheme.theme,"frostguard")
    assert(b.SelectShared("wildgrove"));assert(b.SetLook({scale=1.2},true))
    ctx.eq(a.Selected(),"wildgrove");ctx.eq(a.Look().scale,1.2);ctx.eq(first.global.sharedTheme.scale,1.2)
    assert(a.SelectShared("classic"))
    ctx.eq(b.Selected(),"classic")
    bus.settings=nil
    bus.members.SharedA,bus.members.SharedB=nil,nil
end)

-- Addons with different copies share one message bus, also when the newer copy loads during a message.
ct.test("mixed/messages pass between copies",function(ctx)
    local old=ctx.ns.old
    if not old.RegisterMessages then
        ctx.ok(upgrade(ctx).RegisterMessages)
        return
    end
    local log,newer,c={}
    local a,b=assert(old.RegisterMessages("A")),assert(old.RegisterMessages("B"))
    assert(b.Listen("A","t",function(v)
        log[#log+1]="b"..v
        if v==1 then
            newer=upgrade(ctx)
            c=assert(newer.RegisterMessages("C"))
            assert(c.Listen("A","t",function(x) log[#log+1]="c"..x end))
            assert(a.Send("t",2));assert(c.Send("t",3))
        end
    end))
    assert(b.Listen("C","t",function(v) log[#log+1]="from c"..v end))
    assert(a.Send("t",1))
    ctx.eq(table.concat(log,","),"b1,b2,c2,from c3")
    ctx.ok(old.messages==newer.messages and next(old.messages.queue)==nil and not old.messages.draining)
    assert(c.Answer("q",function(v) return v+1 end))
    ctx.eq(select(2,a.Ask("C","q",1)),2)
    a.Release();b.Release();c.Release()
end)

-- Addons with different copies share one active guide and one clock.
ct.test("mixed/guide one trip for both copies",function(ctx)
    local old=ctx.ns.old
    if not old.NewGuide then
        ctx.ok(upgrade(ctx).NewGuide)
        return
    end
    local log={}
    local function guide(lib,id)
        return assert(lib.NewGuide({id=id,title=id,settings={provider="ltt"},changed=function(what,why)
            log[#log+1]=id.." "..what..(why and " "..why or "") end}))
    end
    local way={{map=1411,x=.01,y=.01,title="Far"}}
    local a=guide(old,"A")
    assert(a.SetNotes({{kind="label",map=1411,x=.5,y=.5,title="Ford"}}))
    assert(a.Start(way))
    local bus,trip=old.guides,old.guides.active
    local member=bus.members.A
    member.settings.back=true
    member.trail={{map=1411,x=.2,y=.2,n=10,w=10,inst=1},{map=1411,x=.3,y=.3,n=90,w=90,inst=1}}
    local view=assert(a.NewSettings(UIParent))
    local newer=upgrade(ctx)
    ctx.eq(member.notes[1].title,"Ford");ctx.eq(#member.trail,2);ctx.ok(bus.views[view.frame])
    ctx.ok(newer.guides==bus and bus.active==trip and a.Active())
    ctx.eq(select(2,newer.NewGuide({id="A",title="A",settings={}})),"registered")
    local b=guide(newer,"B")
    ctx.eq(select(2,b.Start(way)),"busy")
    assert(b.Start(way,{takeOver=true}))
    ctx.ok(b.Active() and not a.Active());ctx.eq(a.Status().state,"off")
    ctx.eq(table.concat(log,","),"A started,A stopped replaced,B started")
    ctx.eq(select(2,a.Start(way)),"busy")
    -- The older handle reaches the notes, the path and the settings of the newer copy.
    ctx.ok(a.StartBack({takeOver=true}) and a.Status().back);ctx.ok(a.SetNotes(nil));ctx.eq(member.notes,nil)
    ctx.ok(a.SettingsTab())
    ctx.ok(b.Start(way,{takeOver=true}))
    ctx.advance(.3) -- one clock draws for both
    a.Release();b.Release()
    ctx.advance(.3)
    ctx.eq(next(bus.members),nil);ctx.eq(bus.frame:GetScript("OnUpdate"),nil)
end)
-- What LTT owes the player outlives the copy and the addon that took it.
ct.test("mixed/guide gives back what the older copy took",function(ctx)
    local old=ctx.ns.old
    if not old.NewGuide or not C_Map.SetUserWaypoint then
        ctx.ok(upgrade(ctx).NewGuide)
        return
    end
    C_Map.CanSetUserWaypointOnMap=function() return true end
    local function place() local p=C_Map.GetUserWaypoint();return p and ("%d %.2f"):format(p.uiMapID,p.position.x) end
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(1413,.25,.75))
    local saved={provider="native"}
    local a=assert(old.NewGuide({id="A",title="A",settings=saved}))
    UnitPosition=function() return 10,10,0,1 end
    C_Map.GetWorldPosFromMapPos=function(_,at) return 1,CreateVector2D(1000-at.y*1000,1000-at.x*1000) end
    IsInInstance=function() return false,"none" end
    assert(a.Start({{map=1411,x=.5,y=.5,title="Far"}}));ctx.advance(.5)
    ctx.eq(place(),"1411 0.50")
    local get=C_Map.GetUserWaypoint
    C_Map.GetUserWaypoint=function() error("not now") end
    a.Release()
    local debt=next(old.guides.debts)
    ctx.ok(debt and debt==saved.waypoint)
    local newer=upgrade(ctx)
    ctx.ok(newer.guides.debts==old.guides.debts and newer.guides.debts[debt]==saved)
    C_Map.GetUserWaypoint=get
    ctx.advance(6)
    ctx.eq(place(),"1413 0.25");ctx.eq(saved.waypoint,nil);ctx.eq(next(old.guides.debts),nil)
end)

-- A bag button can hold marks from both copies in one pool of regions.
ct.test("mixed/marks a newer mark comes back in the pool of the older copy",function(ctx)
    local function check(first,second)
        local button=CreateFrame("Button",nil,UIParent)
        button:SetSize(36,36);button:SetPoint("CENTER")
        local icon=button:CreateTexture(nil,"BORDER")
        icon:SetTexture(134459)
        local function shown()
            local n=0
            for _,r in ipairs({button:GetRegions()}) do if r~=icon and r:IsShown() then n=n+1 end end
            return n
        end
        local mark={color={1,0,0},opacity=1}
        local a=assert(first.NewIconOverlay(icon,{parent=button}))
        local b=assert(second.NewIconOverlay(icon,{parent=button,redraw=function() return mark end}))
        assert(a.Update(mark));assert(b.Update(mark))
        ctx.eq(shown(),2)
        button:Hide();button:Show()
        ctx.eq(shown(),1,"only the newer mark draws itself again")
        -- The older copy takes the released regions. The newer copy must not draw on them.
        b.Release()
        local c=assert(first.NewIconOverlay(icon,{parent=button}))
        assert(c.Update(mark))
        button:Hide();button:Show()
        ctx.eq(shown(),0)
        a.Release();c.Release();button:Hide()
    end
    upgrade(ctx)
    check(ctx.ns.newer,ctx.ns.newer)
    check(ctx.ns.old,ctx.ns.newer)
end)

ct.test("mixed/size a newer copy reads and restores the size of an older window",function(ctx)
    upgrade(ctx)
    UIParent:SetSize(1366,768)
    local newer=ctx.ns.newer
    local function check(first)
        local a=window(first,"A")
        a.Open()
        a.frame:SetSize(800,620)
        if first.SetStyle then assert(first.SetStyle(a.frame,{look={scale=2.5}})) end
        local function size(w,h)
            local nowW,nowH=newer.WindowSize(a.frame)
            ctx.ok(math.abs(nowW-w)<1.01 and math.abs(nowH-h)<1.01,nowW.." x "..nowH)
        end
        -- Minor 20 does not know the size from a style. Then the frame keeps its own.
        size(800,620)
        assert(newer.FitWindow(a.frame,{width=900,height=640}))
        size(900,640)
        a.Close();a.Open()
        size(900,640)
        if first.SetStyle then assert(first.SetStyle(a.frame,{look={scale=1}})) end
        size(900,640)
        a.Close()
    end
    check(newer)
    check(ctx.ns.old)
end)

ct.test("mixed/size a theme of the older copy does not undo the given scale",function(ctx)
    upgrade(ctx)
    UIParent:SetSize(1366,768)
    local newer=ctx.ns.newer
    local function check(first)
        local look={scale=1.5}
        local themes=assert(first.NewThemes({look=function() return look end,get=function() end,set=function() end}))
        local a=assert(first.NewWindow({title="A",width=600,height=400,style=themes.Style(),render=render}))
        a.Open()
        assert(newer.FitWindow(a.frame,{scale=.8}))
        local function size(want,what) ctx.ok(math.abs(a.frame:GetScale()-want)<.01,what.." "..a.frame:GetScale()) end
        size(1.5,"the theme")
        look.scale=nil;themes.Refresh();ctx.advance(1);size(.8,"without a theme size")
        a.Close();a.Open();size(.8,"open again")
        look.scale=1.2;themes.Refresh();ctx.advance(1);size(1.2,"a new theme size")
        -- The player still holds the slider. The older copy waits for the button too.
        local down=IsMouseButtonDown
        IsMouseButtonDown=function() return true end
        look.scale=nil;themes.Refresh();ctx.advance(1);size(1.2,"while the button is down")
        IsMouseButtonDown=down
        ctx.advance(1);size(.8,"after the button")
        -- A screen that is too small for the whole window.
        a.frame:SetResizable(false);look.scale=1
        a.frame:SetSize(1600,900);themes.Refresh();ctx.advance(1)
        assert(newer.FitWindow(a.frame))
        size(752/900,"a small screen")
        look.scale=.99;themes.Refresh();ctx.advance(1);size(752/900,"a theme change on a small screen")
        a.Close();a.Open();size(752/900,"open on a small screen")
        a.Close()
        -- The theme gets larger, and the saved size does not fit at the new one.
        UIParent:SetSize(1920,1080)
        look.scale=.5
        local b=assert(first.NewWindow({title="B",width=600,height=400,style=themes.Style(),render=render}))
        b.Open();assert(newer.FitWindow(b.frame,{width=1800,height=1100,scale=1.8}))
        look.scale=1;themes.Refresh();ctx.advance(1)
        ctx.ok(b.frame:GetHeight()*b.frame:GetScale()<=1064.5,"a large window "..b.frame:GetHeight())
        local w,h=newer.WindowSize(b.frame);ctx.ok(math.abs(w-1800)<1.1 and math.abs(h-1100)<1.1,w.." x "..h)
        look.scale=nil;themes.Refresh();ctx.advance(1)
        ctx.ok(math.abs(b.frame:GetScale()-1.8)<.01,"the given scale "..b.frame:GetScale())
        b.Close();UIParent:SetSize(1366,768)
    end
    check(newer)
    if ctx.ns.oldMinor>=21 then check(ctx.ns.old) end
end)

ct.test("mixed/opacity Settings stays readable with a theme from the older copy",function(ctx)
    upgrade(ctx)
    local function check(first,second)
        local look,picked={textOpacity=0},nil
        local themes=assert(first.NewThemes({look=function() return look end,get=function() return picked end,set=function() end}))
        local row
        local page=assert(second.NewSettingsWindow({native=true,app="Faint",title="Faint",style=themes.Style(),
            pages={{id="home",title="Home",render=function(body,width)
                row=row or assert(second.NewFieldRow(body,{title="Name",help="Help",get=function() return "" end,set=render}))
                row.Layout(width)
                return 100
            end}}}))
        assert(page.Open())
        local function readable(frame,least,what)
            local seen=0
            local function find(f)
                for _,r in ipairs({f:GetRegions()}) do
                    if r:GetObjectType()=="FontString" and r:IsVisible() and (r:GetText() or "")~="" then
                        seen=seen+1
                        local alpha=math.min(r:GetAlpha(),(select(4,r:GetTextColor())))
                        ctx.ok(alpha>=.69,what.." "..r:GetText().." "..alpha)
                    end
                end
                for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then find(c) end end
            end
            find(frame)
            ctx.ok(seen>=least,what.." texts "..seen)
        end
        readable(page.frame,4,"Settings")
        -- The look changes while Settings and a question in a window of the first copy are open.
        local under=assert(first.NewWindow({title="Under",style=themes.Style(),render=render}))
        under.Open()
        local ask,request=question(second,under.frame,function() end)
        assert(ask.Open(request))
        readable(ask.frame,3,"the question")
        -- A decision window and a question that take the style themselves.
        local function change(frames)
            for _,id in ipairs({"frostguard","classic"}) do
                for _,low in ipairs({.9,0,.3,0}) do
                    picked=id;look.textOpacity=low
                    themes.Refresh();ctx.advance(1)
                    for name,pair in pairs(frames) do readable(pair[1],pair[2],id.." "..name.." at "..low) end
                    ctx.eq(look.textOpacity,low)
                end
            end
        end
        change({Settings={page.frame,4},question={ask.frame,3}})
        ask.Close()
        local sure=assert(second.NewWindow({title="Sure?",decision=true,style=themes.Style(),status=function() return "Ready" end,render=render}))
        assert(sure.Open())
        change({decision={sure.frame,2}})
        sure.Close()
        local free=CreateFrame("Frame",nil,UIParent)
        local own=assert(second.NewConfirmation(free,{style=themes.Style()}))
        assert(own.Open(select(2,question(second,free,function() end))))
        change({["styled question"]={own.frame,3}})
        own.Close();under.Close();free:Hide()
        local function plain(lib)
            local a=assert(lib.NewWindow({title="A",style=themes.Style(),status=function() return "Ready" end,render=render}))
            a.Open()
            local alpha=select(4,a.status:GetTextColor())
            a.Close()
            return alpha
        end
        ctx.eq(plain(second),0);ctx.eq(plain(first),0)
        page.Close()
    end
    check(ctx.ns.newer,ctx.ns.newer)
    if ctx.ns.oldMinor>=21 then check(ctx.ns.old,ctx.ns.newer) end
end)

ct.test("mixed/readable an older copy keeps the theme and a newer copy lifts its text",function(ctx)
    upgrade(ctx)
    local function check(first,second)
        local style=second.NewThemes({readable=true,get=function() return "frostguard" end,set=function() end}).Style()
        local a=assert(first.NewWindow({title="A",style=style,render=render}))
        local function field(lib)
            local row=assert(lib.NewFieldRow(a.body,{title="Name",get=function() return "" end,set=render}))
            return (row.error:GetTextColor())
        end
        ctx.ok(field(second)>style.error[1]+.02,"the newer copy did not lift the text")
        if first~=second and ctx.ns.oldMinor<22 then
            ctx.ok(math.abs(field(first)-style.error[1])<.004,"the older copy changed its text")
        end
    end
    check(ctx.ns.newer,ctx.ns.newer)
    if ctx.ns.oldMinor>=20 then check(ctx.ns.old,ctx.ns.newer) end
end)

ct.test("mixed/piece a root frame keeps panels from both copies together",function(ctx)
    local newer=upgrade(ctx)
    local root=CreateFrame("Frame",nil,UIParent)
    local a,b=assert(ctx.ns.old.NewPanel(root)),assert(newer.NewPanel(root))
    assert(newer.SetOnePiece(root))
    ctx.ok(a:GetEffectivelyFlattensRenderLayers() and b:GetEffectivelyFlattensRenderLayers())
    root:Hide()
end)

ct.test("mixed/tour a newer tip stays over an older window and under its question",function(ctx)
    local newer=upgrade(ctx)
    local a=window(ctx.ns.old,"A")
    a.Open()
    local ended=0
    local tour=assert(newer.NewTutorial(a.frame,300,{{id="a",target=a.frame,title="A",text="A"}},
        {back="Back",skip="Skip",next="Next",finish="Done"},nil,function() ended=ended+1 end,{endOnHide=true}))
    tour.Start()
    ctx.eq(tour.frame:GetFrameStrata(),"FULLSCREEN")
    local ask,request=question(ctx.ns.old,a.frame,function() end)
    assert(ask.Open(request))
    ctx.eq(ask.frame:GetFrameStrata(),"FULLSCREEN_DIALOG")
    ask.Close()
    a.Close()
    ctx.eq(ended,1)
end)

ct.test("mixed/fill a role color and a panel fill follow the style of either copy",function(ctx)
    local newer=upgrade(ctx)
    if not ctx.ns.old.SetStyle then return end
    local root=CreateFrame("Frame",nil,UIParent)
    assert(ctx.ns.old.SetStyle(root,{surface={.2,.1,.1}}))
    local function red(r) return math.floor(r*100+.5) end
    ctx.eq(red((newer.RoleColor("surface.panel.fill",root))),20)
    local _,surface=assert(newer.NewPanel(root))
    local last
    surface.fill.SetColorTexture=function(_,r) last=r end
    assert(surface.SetFill(.5,.5,.5));ctx.eq(red(last),50)
    assert(ctx.ns.old.SetStyle(root,{surface={.4,.1,.1}}))
    assert(surface.SetFill());ctx.eq(red(last),40)
end)

ct.test("mixed/companion a neutral side window docks beside one from an older copy",function(ctx)
    local newer=upgrade(ctx)
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(300,400);host:SetPoint("LEFT");host:Show()
    local a=assert(ctx.ns.old.NewCompanionWindow(host,{title="A",width=320,height=240}))
    local b=assert(newer.NewCompanionWindow(host,{title="B",width=320,height=240,neutral=true}))
    a.Open();b.Open()
    assert(b.surface.SetFill(.4,.1,.1))
    a.Refresh()
    ctx.ok(b.frame:IsVisible());assert(b.surface.SetFill())
    -- An older copy ignores the option.
    ctx.ok(ctx.ns.old.NewCompanionWindow(host,{title="C",width=320,height=240,neutral=true}))
end)

ct.test("mixed/close reason comes from the copy that made the window",function(ctx)
    local newer=upgrade(ctx)
    for _,lib in ipairs({ctx.ns.old,newer}) do
        local told=lib==newer or ctx.ns.oldMinor>=22
        local why={}
        local w=assert(lib.NewWindow({title="A",width=500,height=300,render=function() return 40 end,
            closed=function(_,reason) why[#why+1]=tostring(reason) end}))
        w.Open();ctx.key(w.frame,"ESCAPE");w.Open();w.Close()
        ctx.eq(table.concat(why," "),told and "escape addon" or "nil nil")
        -- An older copy does not know closed in a request. It calls cancel.
        local root,no,ended=CreateFrame("Frame",nil,UIParent),0,nil
        local ask,request=question(lib,root,function() end)
        request.cancel=function() no=no+1 end
        request.closed=function(reason) ended=reason end
        assert(ask.Open(request));root:Hide()
        ctx.eq(no,told and 0 or 1);ctx.eq(ended,told and "hidden" or nil)
    end
end)

ct.test("mixed/notice times and IDs pass between the copies",function(ctx)
    local old=ctx.ns.old
    if not old.RegisterNotices then return end
    local heard={}
    local function hear(name) return function(_,r) heard[name]=r end end
    local a=assert(old.RegisterNotices("TimesA",{title="A",saved={}}))
    assert(old.ObserveNotices("TimesOld",hear("old")))
    -- The older copy sends. One notice has a repeat, the other has none.
    local one={type="t",title="one",key="one",duration=9}
    local two={type="t",title="two",key="two",duration=9}
    a.Send(one);a.Send(two);a.Send(two)
    local newer=upgrade(ctx)
    local told=ctx.ns.oldMinor>=22
    assert(newer.ObserveNotices("TimesNew",hear("new")))
    ctx.advance(.1)
    a.Cancel("one");ctx.advance(.1)
    ctx.eq(heard.new.title,"one");ctx.eq(heard.new.lastAt,heard.new.at);ctx.eq(heard.old.lastAt,heard.old.at)
    if not told then ctx.eq(heard.new.gameTime,nil) end
    -- The older handle repeats a notice from before the upgrade. Both histories can match it.
    local now=GetTime()
    local ok,why,id,count=a.Send(two)
    ctx.ok(ok==true and why==nil and count==3,"the older handle got no ID")
    ctx.advance(.1)
    for _,name in ipairs({"old","new"}) do
        local r=heard[name]
        ctx.eq(r.id,id,name);ctx.eq(r.count,3);ctx.eq(r.gameTime,now);ctx.ok(r.lastAt>=r.at)
    end
    -- And an older source hears about a notice that ends before any repeat has a time.
    local b=assert(newer.RegisterNotices("TimesB",{title="B",saved={}}))
    local _,_,other=b.Send({type="t",title="three",key="two"})
    ctx.ok(other~=id);ctx.advance(.1)
    ctx.eq(heard.old.id,other)
    a.Release();b.Release()
end)

ct.test("mixed/plain text goes through a notice source of the older copy",function(ctx)
    local old=ctx.ns.old
    local source=old.RegisterNotices and assert(old.RegisterNotices("Plain",{title="Plain",saved={}}))
    local newer=upgrade(ctx)
    local text=newer.PlainText("a|b")
    ctx.eq(text,"a||b")
    if not source then return end
    local heard
    assert(old.ObserveNotices("Plain",function(_,r) heard=r.title end))
    assert(source.Send({type="t",title=text}));ctx.advance(.1)
    ctx.eq(heard,"a||b")
    source.Release()
end)

ct.test("mixed/rows an older tracker ignores the new row fields",function(ctx)
    local newer=upgrade(ctx)
    local clicked={}
    for _,lib in ipairs({ctx.ns.old,newer}) do
        local v=assert(lib.NewTracker(UIParent,{rowHeight=20,search=false,select=function(id) clicked[#clicked+1]=id end,
            items=function() return {{id="h",title="Head",interactive=false},{id="w",title="Far",warning=true}} end}))
        v.frame:SetPoint("CENTER")
        ctx.ok(v.Refresh(300,200));v.rows[1]:Click();v.rows[2]:Click()
        ctx.eq(table.concat(clicked," "),(lib==newer or ctx.ns.oldMinor>=22) and "w" or "h w")
        clicked={};v.frame:Hide()
    end
end)

ct.test("mixed/surface a sized companion keeps its place in a group of the older copy",function(ctx)
    UIParent:SetSize(1920,1080)
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(300,500);host:SetPoint("TOPLEFT",16,-100);host:Show()
    local a=assert(ctx.ns.old.NewCompanionWindow(host,{title="A",width=400,height=300}))
    local newer=upgrade(ctx)
    local b=assert(newer.NewCompanionWindow(host,{title="B",width=400,height=300}))
    local saved={scale=.5}
    local look=assert(newer.NewSurfaceLook({get=function(n) return saved[n] end,set=function(n,v) saved[n]=v end}))
    assert(look.Attach(b))
    local function check(scale,at,what)
        ctx.ok(a.frame:IsVisible() and b.frame:IsVisible(),what)
        ctx.ok(math.abs(b.frame:GetScale()-scale)<.01,what.." scale "..b.frame:GetScale())
        ctx.ok(math.abs(b.frame:GetLeft()*b.frame:GetScale()-at)<.1,what.." left "..b.frame:GetLeft()*b.frame:GetScale())
    end
    check(.5,728,"attached")
    for _,scale in ipairs({.5,1.5}) do
        saved.scale=scale;look.Refresh()
        a.Refresh();ctx.advance(.1);check(scale,728,"the older copy docked")
        a.Close();ctx.advance(.1);ctx.ok(math.abs(b.frame:GetLeft()*b.frame:GetScale()-322)<.1,"alone")
        a.Open();ctx.advance(.1);check(scale,728,"again")
        host:SetHeight(499);ctx.advance(.1);host:SetHeight(500);ctx.advance(.1);check(scale,728,"host size")
    end
    host:Hide()
end)

ct.test("mixed/surface a theme of the older copy colors a surface of the newer one",function(ctx)
    if not (ctx.ns.old.NewThemes and ctx.ns.oldMinor>=21) then return end
    local id,theme="frostguard",{scale=1.5,opacity=.5}
    local themes=assert(ctx.ns.old.NewThemes({look=function() return theme end,get=function() return id end,set=function(v) id=v end}))
    local newer=upgrade(ctx)
    local saved={}
    local look=assert(newer.NewSurfaceLook({themes=themes,get=function(n) return saved[n] end,set=function(n,v) saved[n]=v end}))
    local panel,surface=assert(newer.NewPanel(UIParent))
    panel:SetSize(100,50);panel:SetPoint("CENTER")
    assert(look.Attach(panel,surface))
    local function check(scale,alpha,what)
        ctx.ok(math.abs(panel:GetScale()-scale)<.01,what.." scale "..panel:GetScale())
        ctx.ok(math.abs(surface.fill:GetAlpha()-alpha)<.01,what.." background "..surface.fill:GetAlpha())
    end
    check(1.5,.5,"theme")
    theme.scale=2;themes.Refresh();ctx.advance(1);check(2,.5,"theme change")
    -- A companion takes the new size also when the player still holds the slider.
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(300,500);host:SetPoint("TOPLEFT",16,-100)
    local side=assert(newer.NewCompanionWindow(host,{title="S",width=400,height=300}))
    assert(look.Attach(side))
    local down=IsMouseButtonDown
    IsMouseButtonDown=function() return true end
    theme.scale=.5;themes.Refresh();ctx.advance(1)
    IsMouseButtonDown=down;ctx.advance(1)
    ctx.ok(math.abs(side.frame:GetScale()-.5)<.01,"companion "..side.frame:GetScale());check(.5,.5,"slider")
    host:Hide()
    saved.follow,saved.scale,saved.opacity=false,.5,.25;look.Refresh();check(.5,.25,"own")
    themes.Select("wildgrove");ctx.advance(1);check(.5,.25,"another theme")
    panel:Hide()
end)

ct.test("mixed/surface borders come back after the older copy clears the opacity",function(ctx)
    if not (ctx.ns.old.NewThemes and ctx.ns.oldMinor>=21) then return end
    UIParent:SetSize(1920,1080)
    local theme={opacity=0}
    local themes=assert(ctx.ns.old.NewThemes({look=function() return theme end,get=function() return "frostguard" end,set=render}))
    local newer=upgrade(ctx)
    local look=assert(newer.NewSurfaceLook({themes=themes,get=function() end,set=render}))
    local panel,surface=assert(newer.NewPanel(UIParent))
    panel:SetSize(100,50);panel:SetPoint("CENTER")
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(300,500);host:SetPoint("TOPLEFT",16,-100)
    local side=assert(newer.NewCompanionWindow(host,{title="S",width=400,height=300}))
    assert(look.Attach(panel,surface));assert(look.Attach(side))
    local line
    for _,r in ipairs({panel:GetRegions()}) do if r~=surface.fill then line=line or r end end
    local function check(panelAlpha,sideAlpha,what)
        for name,pair in pairs({fill={surface.fill,panelAlpha},line={line,panelAlpha},
                ["side fill"]={side.surface.fill,sideAlpha},["side line"]={side.surface.accent,sideAlpha}}) do
            local now=pair[1]:IsShown() and pair[1]:GetAlpha() or 0
            ctx.ok(math.abs(now-pair[2])<.01,what.." "..name.." "..now)
        end
    end
    check(0,0,"none")
    for _,n in ipairs({.5,0}) do
        theme.opacity=nil;themes.Refresh();ctx.advance(1);check(1,.96,"cleared")
        theme.opacity=n;themes.Refresh();ctx.advance(1);check(n,n,"opacity "..n)
    end
    theme.opacity=nil;themes.Refresh();ctx.advance(1);check(1,.96,"cleared again")
    panel:Hide();host:Hide()
end)
