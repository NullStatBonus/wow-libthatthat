local ct=...
local function question(owner)
    local parent=CreateFrame("Frame",nil,UIParent)
    local view=assert(LibStub("LibThatThat-1.0").NewConfirmation(parent))
    local r={title=owner,summary="Clear log?",label="Warning",reason="Cannot be undone.",
        confirmTitle="Clear log",yes=0,no=0}
    function r.confirm()r.yes=r.yes+1 end
    function r.cancel()r.no=r.no+1 end
    return view,r,parent
end

ct.test("UX18 UX19 unrelated addons defer instead of covering a live question",function(ctx)
    local a,cv=question("Closest Vendor")
    local b,ddt,host=question("Don't Do That")
    assert(a.Open(cv))
    local ok,why=b.Open(ddt)
    ctx.eq(ok,nil);ctx.eq(why,"busy")
    host:Hide()
    ctx.eq(ddt.no,0)
    ctx.ok(a.frame:IsVisible() and not b.frame:IsVisible())
    ctx.key(a.frame,"ESCAPE")
    ctx.eq(cv.no,1)
    host:Show()
    assert(b.Open(ddt))
    ctx.click(b.confirm)
    ctx.eq(ddt.yes,1)
    ctx.eq(cv.yes,0)
end)

ct.test("UX19 stale handlers cannot answer another opening even with the same request object",function(ctx)
    local view,r=question("Log")
    assert(view.Open(r))
    local accept=view.confirm:GetScript("OnClick")
    local cancel=view.cancel:GetScript("OnClick")
    view.Close()
    assert(view.Open(r))
    accept(view.confirm)
    cancel(view.cancel)
    ctx.eq(r.yes,0);ctx.eq(r.no,1)
    ctx.ok(view.frame:IsVisible())
    ctx.click(view.confirm)
    accept(view.confirm)
    ctx.eq(r.yes,1)
end)

ct.test("UX18 approval cannot auto-promote another request into a repeated click",function(ctx)
    local view,r=question("Route")
    local _,nextRequest=question("New route")
    local opened,why
    r.confirm=function()opened,why=view.Open(nextRequest) end
    assert(view.Open(r))
    view.confirm:Click();view.confirm:Click()
    ctx.eq(nextRequest.yes,0)
    ctx.eq(opened,nil);ctx.eq(why,"busy")
    assert(view.Open(nextRequest))
    ctx.click(view.cancel)
    ctx.eq(nextRequest.no,1)
end)

ct.test("UX19 validation cannot authorize a replacement reusing the table",function(ctx)
    local view,r=question("Diagnostics")
    local replace
    r.canConfirm=function()
        if replace then
            replace=nil
            view.Close()
            assert(view.Open(r))
        end
        return true
    end
    assert(view.Open(r))
    replace=true
    ctx.click(view.confirm)
    ctx.eq(r.yes,0);ctx.eq(r.no,1)
    ctx.ok(view.frame:IsVisible())
    view.Close()
end)

ct.test("UX19 broken readiness fails closed and releases the seat for the next addon",function(ctx)
    local view,r=question("Diagnostics")
    local other,cv=question("Waypoint")
    r.canConfirm=function()error("unavailable")end
    local ok,why=view.Open(r)
    ctx.eq(ok,nil);ctx.eq(why,"failed")
    ctx.eq(r.no,0)
    ctx.ok(not view.frame:IsVisible())
    ctx.eq(r.yes,0)
    assert(other.Open(cv));other.Close()
    local broken
    r.canConfirm=function()if broken then error("lost host") end;return true end
    assert(view.Open(r))
    broken=true
    ctx.click(view.confirm)
    ctx.eq(r.yes,0)
    ctx.ok(not view.frame:IsVisible())
    assert(other.Open(cv));other.Close()
    r.canConfirm="broken"
    ctx.eq(select(2,view.Open(r)),"request")
    r.canConfirm=nil
    r.confirm=function()error("host rejected")end
    assert(view.Open(r))
    ctx.eq(pcall(view.confirm:GetScript("OnClick"),view.confirm),false)
    assert(other.Open(cv));other.Close()
end)

ct.test("UX36 UX37 fixed amount stays by the controls at narrow widths",function(ctx)
    UIParent:SetSize(340,270)
    local d,r=question("Trainer")
    r.total="1g 24s 0c · Saved even if purchase fails"
    r.reason=string.rep("Long translated consequence\n",30)
    r.confirmTitle="Buy once and remember this item"
    assert(d.Open(r))
    ctx.ok(d.total:IsVisible())
    ctx.eq(d.total:GetText(),r.total)
    ctx.ok(d.frame:GetWidth()<=340 and d.frame:GetHeight()<=270)
    local _,_,_,_,top=d.total:GetPoint(1)
    local _,_,_,_,buttons=d.confirm:GetPoint(1)
    ctx.ok(-top>=16+d.scroll:GetHeight())
    ctx.ok(-buttons>=-top+d.total:GetStringHeight())
    ctx.ok(-buttons+d.confirm:GetHeight()<d.frame:GetHeight())
    ctx.ok(d.confirm:GetHeight()>=d.confirm.title:GetStringHeight())
    d.scroll:SetVerticalScroll(50)
    ctx.click(d.cancel)
    r.total=nil
    assert(d.Open(r))
    ctx.ok(not d.total:IsShown())
    d.Close()
end)

ct.test("UX18 an old action cannot replace the next waypoint after reopening",function(ctx)
    local calls=0
    local w=assert(LibStub("LibThatThat-1.0").NewWindow({title="Route",render=function()return 80 end,
        actions={{title="Go to Northshire",run=function()calls=calls+1 end}}}))
    w.Open()
    local b=w.buttons[1]
    local old=b:GetScript("OnClick")
    w.Close()
    old(b)
    w.Open()
    old(b)
    ctx.eq(calls,0)
    local view,r=question("Log")
    assert(view.Open(r))
    ctx.click(b)
    ctx.eq(calls,0)
    view.Close()
    ctx.click(b)
    ctx.eq(calls,1)
    w.Close()
end)

ct.test("UX37 new price requires another review even if rewritten by validation",function(ctx)
    local d,r=question("Order")
    local change
    r.total="5s"
    r.canConfirm=function()if change then r.total="15s" end;return true end
    assert(d.Open(r))
    r.total="10s"
    ctx.click(d.confirm)
    ctx.eq(r.yes,0)
    change=true
    ctx.click(d.confirm)
    ctx.eq(r.yes,0)
    ctx.eq(d.total:GetText(),"15s")
    change=false
    d.confirm:GetScript("OnMouseDown")(d.confirm,"LeftButton")
    r.total="99s"
    assert(d.Refresh())
    d.confirm:Click()
    ctx.eq(r.yes,0)
    ctx.click(d.confirm)
    ctx.eq(r.yes,1)
end)

ct.test("UX19 press before dismissal cannot answer a replacement on release",function(ctx)
    local d,r=question("Log")
    assert(d.Open(r))
    local pressed=d.confirm:GetScript("OnMouseDown")
    if pressed then pressed(d.confirm,"LeftButton") end
    d.Close()
    assert(d.Open(r))
    d.confirm:Click()
    ctx.eq(r.yes,0)
    ctx.click(d.confirm)
    ctx.eq(r.yes,1)
end)

ct.test("UX18 unavailable decision windows release ownership even if setup throws",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local broken=true
    local w=assert(lib.NewWindow({title="Destinations",decision=true,render=function()
        if broken then error("host unavailable") end
        return 35
    end}))
    local d,r=question("Log")
    ctx.eq(select(2,w.Open()),"failed")
    assert(d.Open(r))
    broken=false
    ctx.eq(select(2,w.Open()),"busy")
    d.Close()
    assert(w.Open())
    ctx.eq(select(2,d.Open(r)),"busy")
    broken=true
    ctx.eq(select(2,w.Refresh()),"failed")
    ctx.ok(not w.frame:IsVisible())
    assert(d.Open(r))
    r.summary=""
    ctx.eq(select(2,d.Refresh()),"summary")
    d.confirm:Click()
    ctx.eq(r.yes,0)
end)

ct.test("UX18 malformed requests return the field name before validation callbacks",function(ctx)
    local a,r=question("Clear")
    local checks=0
    r.canConfirm=function()checks=checks+1;return true end
    for _,field in ipairs({"title","summary","label","reason","confirmTitle","total","cancelTitle"}) do
        local old=r[field]
        r[field]=""
        local ok,why=a.Open(r)
        ctx.eq(ok,nil);ctx.eq(why,field);ctx.eq(checks,0)
        r[field]=old
    end
    ctx.eq(r.no,0)
end)

ct.test("UX36 a held Cancel cannot decline a replacement question",function(ctx)
    local a,r=question("First")
    local _,s=question("Next")
    assert(a.Open(r))
    local down=a.cancel:GetScript("OnMouseDown")
    if down then down(a.cancel,"LeftButton") end
    a.Close()
    assert(a.Open(s))
    a.cancel:Click()
    ctx.eq(s.no,0);ctx.eq(r.no,1)
    a.Close()
end)

ct.test("UX18 another decision releases LTT input and blocks edits without taking chat",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local writes=0
    local profile=assert(lib.NewProfilesPage({read=function()
        return {owner="owner",character="Character",names={"Default"},active="Default"}
    end,apply=function()writes=writes+1;return true end}))
    local page=assert(lib.NewFormPage({id="home",title="Home",items={{kind="check",title="Check",
        get=function()return false end,set=function()writes=writes+1 end}}}))
    local w=assert(lib.NewSettingsWindow({native=true,app="Example",title="Example",pages={page,profile}}))
    assert(w.Open("profiles"))
    local box=w.profiles.input
    box:SetFocus()
    box:SetText("NewProfile")
    local d,r=question("Other")
    assert(d.Open(r))
    ctx.ok(not box:HasFocus())
    box:GetScript("OnEnterPressed")(box)
    ctx.eq(writes,0)
    ctx.eq(box:GetText(),"NewProfile")
    local c=assert(lib.NewCopyWindow(nil,{native=true}))
    ctx.eq(select(2,c.Show("quick","Title","data","Ctrl+C")),"busy")
    d.Close()
    ctx.eq(box:GetText(),"NewProfile")
    assert(w.Select("home"))
    local chat=CreateFrame("EditBox",nil,UIParent)
    chat:SetFocus()
    assert(d.Open(r))
    ctx.ok(chat:HasFocus())
    w.form.rows[1].control:Click()
    ctx.eq(writes,0)
    d.Close()
    chat:ClearFocus()
    w.Close()
end)

ct.test("UX18 blur closing the parent cannot reserve an invisible decision",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local other,r=question("Next")
    for _,custom in ipairs({false,true}) do
        local host=assert(lib.NewWindow({title="Context",render=function()return 10 end}))
        host.Open()
        local input=CreateFrame("EditBox",nil,host.frame)
        input:SetAutoFocus(false)
        input:SetFontObject("ChatFontNormal")
        input:SetScript("OnEditFocusLost",host.Close)
        input:SetFocus()
        local d=custom and assert(lib.NewWindow({title="Incoming",decision=true,parent=host.frame,
            render=function()return 10 end})) or assert(lib.NewConfirmation(host.frame))
        local arg
        if not custom then arg=r end
        local ok,why=d.Open(arg)
        ctx.eq(ok,nil);ctx.eq(why,"hidden")
        ctx.ok(not host.frame:IsVisible() and not d.frame:IsVisible())
        assert(other.Open(r))
        other.Close()
    end
    ctx.eq(r.no,2)
end)
