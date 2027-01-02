-- What must survive when a newer copy of the library loads under live UI. The offline
-- tests and the in-game plan both run this list. Add a case for every upgrade bug, and
-- plant that bug in faults.json to prove that the case finds it.
--
-- case(id, from, run): from is the first minor that promises this. run gets the older copy,
-- upgrade() and wait(). Build UI first. upgrade() then loads the newer copy and returns it.
-- wait() continues a moment later. Raise an error on failure.
-- At login all cases wait for the same upgrade, and the last one continues first. Keep the
-- cases that hold the one open question or the keyboard focus at the end.
local _,ns=...
ns.cases={}
local function case(id,from,run) ns.cases[#ns.cases+1]={id=id,from=from,run=run} end

local function render() return 100 end
local function window(lib,options)
    options=options or {}
    options.title,options.render=options.title or "LTT test",options.render or render
    options.width,options.height=500,300
    return ns.track(assert(lib.NewWindow(options)))
end
local function button(lib,parent)
    local v=assert(lib.NewControl(parent or UIParent,{kind="button",title="Run",run=render}))
    if not parent then v.frame:SetPoint("CENTER") end
    return ns.track({Close=function() v.frame:Hide() end}) and v
end
local function question(lib,parent,done)
    return ns.track(assert(lib.NewConfirmation(parent or UIParent))),{title="Sell",summary="Sell this item?",
        label="Warning",confirmTitle="Sell",reason="No refund.",confirm=done or render}
end
local function settings(lib,app,pages,more)
    local options={native=true,app=app,title=app,pages=pages or {{id="home",title="Home",render=render}}}
    for k,v in pairs(more or {}) do options[k]=v end
    return ns.track(assert(lib.NewSettingsWindow(options)))
end
local function ringed(control)
    local ring=control.buttons[1].focusRing
    return ring and ring[1]:IsShown() or false
end
local function above(top,below,what)
    local gap=top.frame:GetFrameLevel()-below.frame:GetFrameLevel()
    assert(gap>=32,what.." is only "..gap.." levels above")
end
local apps=0
local function app() apps=apps+1; return "LTTTest"..apps end
local fields={
    {title="Name",get=function() return "A" end,set=render},
    {title="Price",kind="money",get=function() return 10203 end,set=render},
    {title="Alert",kind="check",get=function() return true end,set=render},
}
-- A window with one form. Used here and by the side by side card.
function ns.formWindow(lib,title,width)
    local form
    return assert(lib.NewWindow({title=title,width=width,height=300,actions={{title="Done",run=render}},
        render=function(body,w)
            if not form then
                form=assert(lib.NewForm(body,fields))
                form.frame:SetPoint("TOPLEFT")
            end
            return form.Refresh(w)
        end}))
end

-- Everything a frame draws, one line for each piece, without stacking levels.
local function look(frame,out)
    local function add(object,...)
        local line={object:GetObjectType(),tostring(object:IsShown())}
        local w,h=object:GetSize()
        local point,_,to,x,y=object:GetPoint(1)
        for _,v in ipairs({w,h,object:GetAlpha(),point or "none",to or "none",x or 0,y or 0,...}) do
            line[#line+1]=type(v)=="number" and ("%.2f"):format(v) or tostring(v)
        end
        out[#out+1]=table.concat(line," ")
    end
    add(frame)
    for _,region in ipairs({frame:GetRegions()}) do
        if region:GetObjectType()=="FontString" then
            local font,size=region:GetFont()
            local r,g,b=region:GetTextColor()
            add(region,region:GetText() or "",r or 0,g or 0,b or 0,font or "",size or 0)
        elseif region.GetTexture then
            local r,g,b=region:GetVertexColor()
            add(region,r or 0,g or 0,b or 0,region:GetTexture() or "")
        end
    end
    for _,child in ipairs({frame:GetChildren()}) do look(child,out) end
    return out
end

case("lifecycle",18,function(old,upgrade)
    local a=window(old)
    a.Open()
    local b=window(upgrade())
    assert(a.frame:IsShown(),"the older window closed")
    for _=1,2 do
        a.Open();b.Open()
        assert(a.frame:IsVisible() and b.frame:IsVisible(),"a window did not open")
        a.Close();b.Close()
        assert(not a.frame:IsVisible() and not b.frame:IsVisible(),"a window did not close")
    end
end)

-- The same calls must draw the same default window.
case("look",18,function(old,upgrade,wait)
    local function open(lib)
        local v=ns.track(ns.formWindow(lib,"Look",500))
        v.Open()
        return v
    end
    local function read(v)
        v.Open()
        local lines=look(v.frame,{})
        v.Close()
        return lines
    end
    -- Build the older window first. After the upgrade its constructors would use newer parts.
    local a=open(old)
    local b=open(upgrade())
    -- Let the game draw both, as a player sees them. It fills a text field after the frame that sets the text.
    -- Then measure both now. The client can apply its interface scale between loading and login.
    wait()
    local before,after=read(a),read(b)
    assert(#before>30,"only "..#before.." pieces")
    for i=1,math.max(#before,#after) do
        local a,b=before[i] or "nothing",after[i] or "nothing"
        if a~=b then
            local at=1
            while a:byte(at)==b:byte(at) do at=at+1 end
            at=a:sub(1,at-1):find("%S*$") -- start at the value that differs
            error(("piece %d: %s became %s"):format(i,a:sub(at,at+30),b:sub(at,at+30)),0)
        end
    end
end)

case("options",18,function(_,upgrade)
    local lib=upgrade()
    window(lib,{lttUnknownOption=true})
    assert(lib.NewControl(UIParent,{kind="button",title="A",run=render,lttUnknownOption=true})).frame:Hide()
end)

case("draft",18,function(old,upgrade)
    local saved
    local v=window(old,{render=function() return 100 end})
    v.Open()
    local row=assert(old.NewFieldRow(v.body,{title="Name",get=function() return "A" end,set=function(x) saved=x end}))
    row.frame:SetPoint("TOPLEFT")
    row.Layout(400)
    local _,box=next(row.inputs)
    ns.draft=box
    box:SetText("Draft")
    box:GetScript("OnTextChanged")(box,true) -- an addon cannot type, so report it as typed
    upgrade()
    assert(box:GetText()=="Draft","the draft was lost")
    local ok,why=row.Commit()
    assert(ok and saved=="Draft","the draft was not saved: "..tostring(why or row.frame:IsVisible()))
end)

case("windows",19,function(old,upgrade)
    local a=window(old)
    a.Open()
    local b=window(upgrade())
    b.Open()
    above(b,a,"the newer window")
    a.Close();a.Open()
    above(a,b,"the older window")
end)

case("style",19,function(old,upgrade)
    local parent=CreateFrame("Frame",nil,UIParent)
    assert(old.SetButtonStyle(parent,"gold"))
    assert(button(upgrade(),parent).buttons[1].buttonStyle=="gold","the button style was lost")
end)

case("theme",20,function(old,upgrade)
    local parent=CreateFrame("Frame",nil,UIParent)
    assert(old.SetStyle(parent,{focus={1,0,0}}))
    local newer=upgrade()
    assert(newer.styles[parent] and newer.styles[parent].focus[1]==1,"the style was lost")
end)

-- The older handle gets the ID of a send, and an event tells which send it belongs to. The notices
-- case counts IDs and places, so send only after the upgrade and keep this one before it.
case("sends",21,function(old,upgrade,wait)
    local id=app()
    local source=assert(old.RegisterNotices(id,{title="LTT test",temporary=true,saved={}}))
    ns.track({Close=source.Release})
    local last
    ns.track({Close=assert(old.ObserveNotices(id,function(_,r) if r.source==id then last=r end end)).Release})
    local notice={type="t",title="LTT test",key="k",duration=9}
    local bus=upgrade().notices
    source.Send(notice)
    wait()
    local now=GetTime()
    local ok,why,number,count=source.Send(notice)
    assert(ok==true and why==nil,"the results of Send changed")
    assert(number and count==2,"Send did not name the notice")
    bus.impl.Tick(0)
    assert(last and last.id==number and last.count==count,"the event belongs to another send")
    assert(last.gameTime==now and last.lastAt>=last.at,"the last time is missing")
end)

-- Real time passes before the upgrade at login, so give each notice more than it needs.
case("notices",21,function(old,upgrade)
    local id,bus=app(),old.notices
    local events,sequences={},{}
    local source=assert(old.RegisterNotices(id,{title="LTT test",temporary=true,saved={},valid=function(r) return r.title~="stale" end}))
    ns.track({Close=source.Release})
    -- An error in a callback does not fail this case. Only record here.
    ns.track({Close=assert(old.ObserveNotices(id,function(event,r)
        if r.source~=id and r.source~=id.."other" then return end
        sequences[#sequences+1]=r.sequence
        events[#events+1]=event.." "..r.title
    end)).Release})
    local other=assert(old.RegisterNotices(id.."other",{title="LTT test",temporary=true,saved={}}))
    ns.track({Close=other.Release})
    local chooser=assert(old.NoticeSettings(id,{saved={}}))
    ns.track({Close=chooser.Release})
    -- The player's own settings must not change this test. Put them back at every exit.
    local mine,plain=bus.settings,{rows=3}
    bus.settings=plain
    ns.track({Close=function() if bus.settings==plain then bus.settings=mine end end})
    local function send(title,urgency,from)
        assert((from or source).Send({type="t",title=title,key=title,urgency=urgency}))
        for _,e in ipairs(bus.waiting) do if e.title==title then e.left=1000 end end
    end
    local function step(title)
        if title then source.Cancel(title) end
        events={}
        bus.impl.Tick(0)
        return table.concat(events,", ")
    end
    local function expect(got,want,why) assert(got==want,why..": "..got) end
    send("one","high");send("two","high");send("back","low")
    step()
    send("next","low",other);send("fire","emergency");send("stale","low")
    for _,e in ipairs(bus.waiting) do if e.title=="stale" then e.held=true end end -- as in combat
    local entry
    for _,e in ipairs(bus.shown.shared) do if e.title=="back" then entry=e end end
    expect(step(),"cancelled stale, shown fire, waited back, waited next","the older copy")
    send("stale","low")
    for _,e in ipairs(bus.waiting) do if e.title=="stale" then e.held=true end end
    -- This event has not gone out yet.
    source.Cancel("two")
    events={}
    local left,newest=entry.left,bus.nextNotice
    -- Put the player's own settings back before anything else can read these.
    local settings,mark=bus.settings,{displays={}}
    bus.settings=mark
    local newer=upgrade()
    local kept=bus.settings==mark
    bus.settings=settings
    assert(kept,"the notice settings were lost")
    assert(newer.notices==bus,"the notice bus was replaced")
    assert(select(2,newer.NoticeSettings(id,{saved={}}))=="registered","an open settings handle was lost")
    local function late()
        local count=0
        local listener=assert(newer.ObserveNotices(id.."late",function(_,r)
            if r.source==id or r.source==id.."other" then count=count+1 end
        end))
        bus.impl.Tick(0) -- it hears the stored events on the next update
        listener.Release()
        assert(count==#sequences,"a late listener heard "..count.." of "..#sequences.." events")
    end
    late()
    bus.impl.Tick(0) -- the game can update the bus before this, so keep what arrived since the upgrade
    expect(table.concat(events,", "),"cancelled two, cancelled stale","what waited did not carry over")
    assert(entry.left<=left and entry.left>900,"a notice changed its remaining time")
    expect(step("fire"),"cancelled fire, shown next","a replaced notice lost its turn")
    local real,reached=bus.impl.Send,false
    bus.impl.Send=function(...) reached=true; return real(...) end
    send("after")
    bus.impl.Send=real
    assert(reached,"the older handle runs old code")
    assert(bus.waiting[#bus.waiting].id>newest,"two notices share an ID")
    expect(step("back"),"cancelled back, shown after","the older handle lost its notice")
    source.Cancel()
    bus.impl.Tick(0)
    for i=2,#sequences do assert(sequences[i]>sequences[i-1],"an event was heard again") end
    late()
end)

case("messages",21,function(old,upgrade)
    local id,bus,heard=app(),old.messages,0
    local function peer(lib,name)
        local v=assert(lib.RegisterMessages(name))
        ns.track({Close=v.Release})
        return v
    end
    local a,b=peer(old,id),peer(old,id.."b")
    assert(b.Listen(id,"sold",function() heard=heard+1 end))
    assert(a.Answer("kept",function(item) return item==1 end))
    assert(a.Share("profile",{name="x"}));assert(a.Send("sold"))
    local newer=upgrade()
    assert(newer.messages==bus,"the message bus was replaced")
    assert(select(2,newer.RegisterMessages(id))=="registered","an addon lost its place on the message bus")
    local c=peer(newer,id.."c")
    local state=c.Read(id,"profile")
    assert(state and state.name=="x","a shared value was lost")
    local ok,kept=c.Ask(id,"kept",1)
    assert(ok and kept,"the older addon does not answer")
    local real,reached=bus.impl.Send,false
    bus.impl.Send=function(...) reached=true; return real(...) end
    a.Send("sold")
    bus.impl.Send=real
    assert(heard==2,"the older listener heard "..heard.." of 2 messages")
    assert(reached,"the older handle runs old code")
    local got
    assert(b.Listen(id.."c","sold",function(v) got=v end));assert(c.Send("sold",3))
    assert(got==3,"the older addon does not hear the newer one")
end)

case("guide",22,function(old,upgrade)
    local id,bus=app(),old.guides
    local function guide(lib,name)
        local v=assert(lib.NewGuide({id=name,title="LTT test",settings={provider="ltt"}}))
        ns.track({Close=v.Release})
        return v
    end
    local way={{map=1411,x=.01,y=.01,title="LTT test"}}
    local a=guide(old,id)
    assert(a.Start(way,{takeOver=true}))
    local newer=upgrade()
    assert(newer.guides==bus,"the guide state was replaced")
    assert(a.Active(),"the active trip was lost")
    assert(select(2,newer.NewGuide({id=id,title="LTT test",settings={}}))=="registered","an addon lost its guide")
    local b=guide(newer,id.."b")
    local ok,why=b.Start(way)
    assert(not ok and why=="busy","two trips are active")
    local real,reached=bus.impl.Start,false
    bus.impl.Start=function(...) reached=true; return real(...) end
    a.Start(way)
    bus.impl.Start=real
    assert(reached,"the older handle runs old code")
    assert(b.Start(way,{takeOver=true}))
    assert(b.Active() and not a.Active(),"the newer addon could not take over")
    b.Stop()
end)

-- One bag button holds the marks of both copies.
case("marks",18,function(old,upgrade)
    local button=CreateFrame("Button",nil,UIParent)
    button:SetSize(36,36);button:SetPoint("CENTER")
    ns.track({Close=function() button:Hide() end})
    local icon=button:CreateTexture(nil,"BORDER")
    icon:SetTexture(134459)
    local function shown()
        local n=0
        for _,r in ipairs({button:GetRegions()}) do if r~=icon and r:IsShown() then n=n+1 end end
        return n
    end
    local mark={color={1,0,0},opacity=1}
    local a=assert(old.NewIconOverlay(icon,{parent=button}))
    assert(a.Update(mark))
    local b=assert(upgrade().NewIconOverlay(icon,{parent=button,redraw=function() return mark end}))
    assert(b.Update(mark))
    assert(shown()==2,"the marks of two addons share regions")
    button:Hide();button:Show()
    assert(shown()==1,"the reopened bag shows "..shown().." of 1 marks")
    a.Release();b.Release()
end)

-- Minor 21 keeps the size that the player chose in the shared state.
case("size",21,function(old,upgrade,wait)
    local a=window(old)
    a.frame:SetSize(900,640)
    assert(old.SetStyle(a.frame,{look={scale=2.5}}))
    a.Open()
    assert(a.frame:GetWidth()<899,"the older copy did not make the frame smaller")
    local newer=upgrade()
    local w,h=newer.WindowSize(a.frame)
    assert(math.abs(w-900)<2 and math.abs(h-640)<2,("the chosen size became %d x %d"):format(w,h))
    assert(newer.FitWindow(a.frame,{width=880,height=630}))
    a.Close();a.Open()
    w,h=newer.WindowSize(a.frame)
    assert(math.abs(w-880)<2 and math.abs(h-630)<2,("the restored size became %d x %d"):format(w,h))
    -- The theme of the older copy has a size and loses it. The size from FitWindow shows again.
    local look={scale=1.3,opacity=0}
    local themes=assert(old.NewThemes({look=function() return look end,get=render,set=render}))
    assert(old.SetStyle(a.frame,themes.Style()))
    assert(newer.FitWindow(a.frame,{width=500,height=300,scale=.8}))
    local panel,surface=newer.NewPanel(UIParent)
    panel:SetSize(60,30);panel:SetPoint("LEFT")
    ns.track({Close=function() panel:Hide() end})
    local own=assert(newer.NewSurfaceLook({themes=themes,get=function() end,set=render}))
    assert(own.Attach(panel,surface))
    look.scale,look.opacity=nil,nil
    assert(themes.Refresh())
    wait()
    assert(math.abs(a.frame:GetScale()-.8)<.01,("the given scale became %.2f"):format(a.frame:GetScale()))
    for _,r in ipairs({panel:GetRegions()}) do assert(r:IsShown() and r:GetAlpha()>.99,"the border did not come back") end
end)

-- The theme of an older copy can hold a text opacity that nobody can read.
case("legible",21,function(old,upgrade,wait)
    local look={textOpacity=0}
    local themes=assert(old.NewThemes({look=function() return look end,get=render,set=render}))
    local v=settings(upgrade(),app(),nil,{style=themes.Style()})
    v.Open()
    local function check()
        local low=1
        for _,r in ipairs({v.frame:GetRegions()}) do
            if r:GetObjectType()=="FontString" and (r:GetText() or "")~="" then low=math.min(low,(select(4,r:GetTextColor()))) end
        end
        assert(low>.68,"the Settings text is too faint")
    end
    check()
    -- The older copy paints the open window again.
    look.textOpacity=.1
    assert(themes.Refresh())
    wait()
    check()
    look.textOpacity=0
    assert(themes.Refresh())
    wait()
    check()
    assert(look.textOpacity==0,"the saved text opacity changed")
end)

-- A window of an older copy keeps the option, so text from a newer copy is readable in it.
case("readable",20,function(old,upgrade)
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetSize(400,100);parent:SetPoint("CENTER")
    ns.track({Close=function() parent:Hide() end})
    local newer=upgrade()
    local style=newer.NewThemes({readable=true,get=function() return "frostguard" end,set=render}).Style()
    assert(old.SetStyle(parent,style))
    local row=assert(newer.NewFieldRow(parent,{title="Name",get=function() return "" end,set=render}))
    assert(row.error:GetTextColor()>style.error[1]+.02,"the text is not readable")
end)

-- A window of an older copy is the theme root. The addon's own fill stays, and the theme color can return.
case("fill",21,function(old,upgrade,wait)
    local id="classic"
    local themes=assert(old.NewThemes({get=function() return id end,set=function(v) id=v end}))
    local w=window(old,{style=themes.Style()})
    w.Open()
    -- The older copy also places both side windows below. It does not know the size of the newer one.
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(100,300);host:SetPoint("LEFT",20,0)
    ns.track({Close=function() host:Hide() end})
    local options={title="LTT test",width=320,height=200}
    local a=assert(old.NewCompanionWindow(host,options))
    local newer=upgrade()
    local _,surface=assert(newer.NewPanel(w.frame))
    local last
    local paint=surface.fill.SetColorTexture
    surface.fill.SetColorTexture=function(self,...) last={...}; return paint(self,...) end
    assert(surface.SetFill(.2,.3,.4))
    themes.Select("frostguard")
    wait()
    assert(math.abs(last[1]-.2)<.005,"the theme replaced the addon's fill")
    assert(surface.SetFill())
    assert(math.abs(last[1]-themes.Style().surface[1])<.005,"the theme color did not return")
    local b=assert(newer.NewCompanionWindow(host,options))
    local look=assert(newer.NewSurfaceLook({get=function(name) return name=="scale" and .5 or nil end,set=render}))
    assert(look.Attach(b))
    a.Refresh()
    wait()
    assert(a.frame:IsVisible() and b.frame:IsVisible(),"a side window is gone")
    local gap=b.frame:GetLeft()*b.frame:GetEffectiveScale()/host:GetEffectiveScale()-a.frame:GetRight()
    assert(math.abs(gap-6)<1,"the side windows are "..math.floor(gap+.5).." apart")
end)

-- The window under the question comes from an older copy. It goes away, as with Alt-Z.
case("unanswered",18,function(old,upgrade)
    local w=window(old)
    w.Open()
    local ask,request=question(upgrade(),w.frame)
    local no,why=0,nil
    request.cancel=function() no=no+1 end
    request.closed=function(reason) why=reason end
    assert(ask.Open(request))
    w.Close()
    assert(no==0,"the hidden question was answered")
    assert(why=="hidden","the reason is "..tostring(why))
end)

case("formLayout",19,function(old,upgrade)
    local newer,form
    local v=settings(old,app(),{{id="home",title="Home",render=function(body,width)
        if not newer then return 40 end
        form=form or assert(newer.NewForm(body,{{heading="Commands"}}))
        return form.Refresh(width)
    end}},{formLayout={headings="rule"}})
    v.Open()
    newer=upgrade()
    v.Refresh()
    assert(form.rows[1].rule,"the form layout was lost")
end)

case("launcher",19,function(old,upgrade)
    local name=app()
    local options={app=name,title=name,action="Open"}
    local launch=assert(old.NewSettingsLauncher(settings(old,name),options))
    local lib=upgrade()
    local v=settings(lib,name)
    local taken,why=lib.NewSettingsLauncher(v,options)
    launch.Release()
    if taken then taken.Release() end
    assert(not taken and why=="conflict","one addon got two Game Settings entries")
    assert(lib.NewSettingsLauncher(v,options),"the released entry stayed taken").Release()
end)

case("profiles",19,function(old,upgrade)
    local data={active="Default",owner="LTT",character="Aster",names={"Default"},deletable={}}
    local page=assert(old.NewProfilesPage({read=function() return data end,apply=render}))
    local v=settings(upgrade(),app(),{{id="home",title="Home",render=render},page})
    assert(v.Open("profiles"))
    assert(v.profiles,"the Profiles page did not draw")
end)

-- An older addon can load after a newer one. Its copy must change nothing that is in use.
case("stale",19,function(old,upgrade)
    local a=window(old)
    a.Open()
    upgrade()
    local lib,minor=LibStub("LibThatThat-1.0")
    local before={}
    for k,v in pairs(lib) do before[k]=v end
    for _,load in ipairs({ns.loadOlder,function() ns.load(minor) end}) do
        local open=#lib.windows
        load()
        local same,now=LibStub("LibThatThat-1.0")
        assert(same==lib and now==minor,"an older copy took over")
        assert(#lib.windows==open,"the open windows were forgotten")
        for k,v in pairs(lib) do assert(before[k]==v,k.." was replaced") end
        for k in pairs(before) do assert(lib[k]~=nil,k.." was removed") end
        local b=window(lib)
        b.Open()
        above(b,a,"the newer window")
    end
end)

-- Hide events from building a frame can arrive after it opens. They must not close it.
case("lateHide",19,function(old,upgrade,wait)
    local name,lib=app()
    local tool,page,dialog,runs=nil,nil,nil,0
    local first=window(old,{closed=function()
        tool=window(lib);tool.Open()
        page=settings(lib,name);page.Open()
        local ask
        dialog,ask=question(lib,page.frame,function() runs=runs+1 end)
        assert(dialog.Open(ask))
    end})
    first.Open()
    lib=upgrade()
    first.Close()
    wait()
    assert(tool.frame:IsVisible(),"the tool window closed by itself")
    assert(page.frame:IsVisible() and page.id=="home","the settings window closed by itself")
    assert(dialog.frame:IsVisible(),"the question closed by itself")
    dialog.confirm:Click()
    assert(runs==1,"confirm ran "..runs.." times")
end)

case("lateMenu",19,function(old,upgrade,wait)
    local lib,tool,menu,chosen
    local first=window(old,{closed=function()
        tool=window(lib);tool.Open()
        menu=ns.track(assert(lib.NewActionMenu(tool.frame)))
        assert(menu.Open(tool.frame,{{id="a",title="A"}},function(id) chosen=id end,nil,true))
    end})
    first.Open()
    lib=upgrade()
    first.Close()
    wait()
    assert(menu.frame:IsVisible(),"the menu closed by itself")
    menu.buttons[1]:Click()
    assert(chosen=="a","the menu entry did nothing")
    tool.Close()
    assert(not menu.frame:IsVisible(),"the menu stayed open without its window")
end)

case("focus",19,function(old,upgrade)
    local a=button(old)
    assert(a.Focus())
    assert(ringed(a),"the older control has no focus")
    local b=button(upgrade())
    assert(b.Focus())
    assert(ringed(b) and not ringed(a),"two controls look focused")
    assert(a.Focus())
    assert(ringed(a) and not ringed(b),"two controls look focused")
end)

-- A click that starts on one question must never approve the next one.
case("press",18,function(old,upgrade)
    local runs=0
    local dialog,ask=question(old,nil,function() runs=runs+1 end)
    assert(dialog.Open(ask))
    dialog.confirm:GetScript("OnMouseDown")(dialog.confirm,"LeftButton")
    dialog.Close()
    upgrade()
    assert(dialog.Open(ask))
    dialog.confirm:Click()
    assert(runs==0,"a held click approved the next question")
    dialog.confirm:Click()
    assert(runs==1,"confirm ran "..runs.." times")
end)

case("question",19,function(old,upgrade)
    local runs=0
    local a,ask=question(old,nil,function() runs=runs+1 end)
    assert(a.Open(ask))
    local lib=upgrade()
    local b,again=question(lib)
    local decision=window(lib,{decision=true})
    local ok,why=b.Open(again)
    assert(not ok and why=="busy","two questions opened")
    ok,why=decision.Open()
    assert(not ok and why=="busy","a decision opened over a question")
    a.confirm:Click()
    assert(runs==1,"confirm ran "..runs.." times")
    assert(decision.Open(),"the closed question still blocks")
    ok,why=a.Open(ask)
    assert(not ok and why=="busy","a question opened over a decision")
end)
