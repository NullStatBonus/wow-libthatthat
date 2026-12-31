local ct = ...
local function control(view,key)
    for _,w in ipairs(view.pane.children[1].children) do
        local path = w:GetUserData("path")
        if path and path[#path]==key then return w end
    end
    error("missing "..key)
end

ct.test("real AceConfig callbacks, focus, independent hosts, release and fallback",function(ctx)
    local lib = LibStub("LibThatThat-1.0")
    local registry = LibStub("AceConfigRegistry-3.0")
    local values = {a=false,b=true,count=0,extra={future="saved"},search="initial"}
    local calls, fallback = 0,0
    local locked,hidden = false,false
    local handler = {}
    function handler:Get(info) return values[info[#info]] end
    function handler:Set(info,value)
        calls = calls+1
        values[info[2]] = value
        values.path = table.concat(info,"/")
    end
    local group = {type="group",name="Options",args={
        a={type="toggle",name="A",order=1},
        b={type="toggle",name="B",order=2,disabled=function() return locked end,
           hidden=function() return hidden end},
        search={type="input",name="Search",order=3},
        count={type="range",name="Quantity",min=0,max=99,order=4},
        choice={type="select",name="Mode",values=function() return {one="One"} end,order=5},
    }}
    local pages = {{id="home",title="Home",group="Setup",cards={
        {id="a",title="First",description="First independent toggle"},
        {id="b",title="Second",description="Second independent toggle"}}},
        {id="broken",title="Broken",render=function() error("expected failure") end},
        {id="original",title="Original",legacy=true}}
    local function create(app)
        registry:RegisterOptionsTable(app,{type="group",name=app,handler=handler,
            get="Get",set="Set",args={home=group}})
        return assert(lib.NewSettingsWindow({app=app,title=app,pages=pages,
            fallback=function() fallback=fallback+1 end}))
    end
    local a,b = create("First"),create("Second")
    assert(a.Open())
    assert(b.Open())
    local pane = a.pane
    assert(pane~=b.pane)
    local edit = control(a,"search")
    edit:SetText("unfinished")
    edit:SetFocus()
    assert(a.Refresh())
    ctx.eq(control(a,"search"):GetText(),"unfinished")
    ctx.eq(values.search,"initial")
    ctx.eq(calls,0)
    local function click(index)
        a.pane.cards[control(a,"a")].buttons[index]:Click()
    end
    click(1)
    ctx.eq(values.path,"home/a")
    ctx.eq(values.a,true)
    click(2)
    ctx.eq(values.b,false)
    click(1)
    ctx.eq(values.a,false)
    click(2)
    ctx.eq(values.b,true)
    ctx.eq(calls,4)
    locked = true
    assert(a.Refresh())
    local deck = a.pane.cards[control(a,"b")]
    deck.buttons[2]:Click()
    ctx.eq(calls,4)
    hidden = true
    assert(a.Refresh())
    assert(not next(a.pane.cards))
    assert(control(a,"a").frame:IsShown())
    hidden,locked = false,false
    a.frame:SetSize(420,330)
    registry:NotifyChange("First")
    assert(a.close,"missing native close handle")
    a.close:Click()
    assert(not a.frame:IsShown())
    assert(b.frame:IsShown() and not a.pane)
    assert(a.Open())
    assert(a.pane==pane)
    a.frame:GetScript("OnKeyDown")(a.frame,"ESCAPE")
    assert(not a.frame:IsShown() and not a.pane)
    assert(a.Open())
    assert(not a.Select("broken"))
    assert(not a.frame:IsShown())
    assert(not a.Open("original"))
    ctx.eq(fallback,2)
    b.Close()
    ctx.eq(calls,4)
    ctx.eq(values.count,0)
    ctx.eq(values.extra.future,"saved")
end)

ct.test("LTT profile round trip and rollback with AceDB storage",function(ctx)
    local lib = LibStub("LibThatThat-1.0")
    local db = LibStub("AceDB-3.0"):New("FixtureDB",nil,true)
    local initial = db:GetCurrentProfile()
    db.profile.enabled=false
    db.profile.limit=0
    db.profile.future={key="untouched"}
    local function verify()
        ctx.eq(db:GetCurrentProfile(),initial)
        ctx.eq(db.profile.enabled,false)
        ctx.eq(db.profile.limit,0)
        ctx.eq(db.profile.future.key,"untouched")
    end
    local profiles=assert(lib.NewProfilesPage({
        read=function()return {owner=db,active=db:GetCurrentProfile(),names=db:GetProfiles(),
            character="Custom",default=initial} end,
        apply=function(_,key) db:SetProfile(key);return true end,
    }))
    local view = assert(lib.NewSettingsWindow({app="ProfilesFixture",title="Fixture",
        scope=function() return db:GetCurrentProfile() end,pages={
            {id="home",title="Home",render=function() return 50 end},
            profiles}}))
    assert(view.Open("profiles"))
    assert(view.Refresh())
    verify()
    local p=view.profiles
    p.switch.buttons[1]:Click()
    p.question.confirm:Click()
    ctx.eq(db:GetCurrentProfile(),"Custom")
    db.profile.enabled=true
    p.switch.buttons[1]:Click()
    p.question.confirm:Click()
    verify()
    view.Close()
    ctx.reload()
    db = LibStub("AceDB-3.0"):New("FixtureDB",nil,true)
    verify()
    db:SetProfile("Custom")
    ctx.eq(db.profile.enabled,true)
    db:SetProfile(initial)
    verify()
end)

ct.test("settings navigation respects reserved IDs and localized labels",function(ctx)
    local lib = LibStub("LibThatThat-1.0")
    local function page(id,title,group)
        return {id=id,title=title,group=group,render=function() return 80 end}
    end
    local pages={page("profiles","Profile","Erweiterung"),page("materials","Material"),
        page("about","Info"),page("home","Start","Setup"),page("appearance","Anzeige"),
        page("advanced","Erweitert")}
    local function verify(expected)
        local v=assert(lib.NewSettingsWindow({app="Order",title="Order",pages=pages}))
        assert(v.Open())
        local old=IsAltKeyDown
        IsAltKeyDown=function() return true end
        for _,width in ipairs({940,340}) do
            v.frame:SetSize(width,width==940 and 620 or 320)
            v.frame:GetScript("OnSizeChanged")(v.frame)
            for _,id in ipairs(expected) do
                ctx.eq(v.id,id)
                v.frame:GetScript("OnKeyDown")(v.frame,"DOWN")
            end
            ctx.eq(v.id,"home")
        end
        IsAltKeyDown=old
        assert(v.Select("about"))
        ctx.eq(v.id,"about")
        v.Close()
    end
    verify({"home","materials","appearance","advanced","profiles","about"})
    ctx.eq(pages[1].id,"profiles")
    ctx.eq(pages[1].group,"Erweiterung")
    ctx.eq(pages[6].group,nil)
    table.remove(pages)
    verify({"home","materials","appearance","profiles","about"})
    table.remove(pages,1)
    verify({"home","materials","appearance","about"})
end)

ct.test("ordinary Ace rows align without changing the global checkbox",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local registry=LibStub("AceConfigRegistry-3.0")
    local calls,locked,value=0,false,true
    local args={
        tooltip={type="toggle",name="Tooltip line",desc="Show information",order=1,
            get=function() return value end,disabled=function() return locked end,
            set=function(info,v) assert(info[2]=="tooltip"); value=v; calls=calls+1 end},
        order={type="select",name="Recipe order",values={a="A"},get=function() return "a" end,order=2},
        tint={type="color",name="Tint",get=function() return 1,1,1 end,order=3},
        scale={type="range",name="Scale",min=0,max=100,get=function() return 10 end,order=4},
        query={type="input",name="Filter",get=function() return "" end,order=5}}
    registry:RegisterOptionsTable("MixedRows",{type="group",name="Mixed",args={
        home={type="group",name="Home",args=args}}})
    local v=assert(lib.NewSettingsWindow({app="MixedRows",title="Mixed",pages={{id="home",title="Home"}}}))
    assert(v.Open())
    local function click()
        local f=control(v,"tooltip").frame
        f:GetScript("OnMouseUp")(f,"LeftButton")
    end
    local line=v.pane.lines[1]
    ctx.eq(line.text:GetText(),"Tooltip line")
    ctx.eq(line.help:GetText(),"Show information")
    local check=control(v,"tooltip")
    local scroll=v.pane.children[1]
    for _,width in ipairs({340,399,400,401,580,940}) do
        -- Give AceGUI the width, or it restores the old one when its scroll bar changes. The first
        -- layout decides if the bar shows. The second one leaves room for it.
        for _=1,2 do
            scroll:OnWidthSet(width+24+(scroll.scrollBarShown and 20 or 0))
            scroll:DoLayout()
        end
        ctx.eq(scroll.content.width,width+24)
        local expected=width<400 and "BOTTOMLEFT" or "RIGHT"
        ctx.eq(check.checkbg:GetPoint(1),expected)
        ctx.eq(control(v,"tint").colorSwatch:GetPoint(1),expected)
        local dropdown=control(v,"order").frame
        local _,_,_,x=dropdown:GetPoint(1)
        if width>=400 then ctx.eq(x+dropdown:GetWidth(),8+check.frame:GetWidth()) end
    end
    for _,w in ipairs({340,580,940}) do
        v.frame:SetWidth(w)
        assert(v.Refresh())
        ctx.eq(calls,0)
    end
    click()
    ctx.eq(calls,1)
    ctx.eq(value,false)
    locked=true
    assert(v.Refresh())
    click()
    ctx.eq(calls,1)
    check=control(v,"tooltip")
    v.Close()
    ctx.eq(check.checkbg:GetPoint(1),"TOPLEFT")
    ctx.eq(check.text:GetAlpha(),1)
end)

ct.test("opt-in recovery contains Ace and custom page failures in one shell",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local registry=LibStub("AceConfigRegistry-3.0")
    local dialog=LibStub("AceConfigDialog-3.0")
    local stale
    local fail,attempts,cleaned,fallback=true,0,0,0
    local reports={}
    local opts={retry="Again",report=function(id,phase,err)
        reports[#reports+1]={id,phase,err}
    end}
    local err={}
    registry:RegisterOptionsTable("Recovery",{type="group",name="Recovery",args={
        ace={type="group",name="Embedded",args={enabled={type="toggle",name="Enabled",get=function()return false end}}}}})
    local view=assert(lib.NewSettingsWindow({app="Recovery",title="KeepThat",recovery=opts,
        scope=function()return "Default" end,fallback=function()fallback=fallback+1 end,
        pages={{id="home",title="Home",render=function()return 40 end},
            {id="appearance",title="Appearance",render=function(_,_,v)
                attempts=attempts+1
                if fail then stale=v.Guard(function()error("stale")end); v.OnLeave(function()cleaned=cleaned+1 end); error(err) end
                return 55
            end},{id="ace",title="Embedded"}}}))
    local f=view.frame
    assert(view.Open("appearance"))
    ctx.eq(reports[1][2],"open")
    ctx.eq(reports[1][3],err)
    ctx.eq(cleaned,1)
    stale()
    ctx.eq(view.status.button.title:GetText(),"Again")
    assert(view.Refresh())
    f:SetWidth(490)
    ctx.eq(attempts,1)
    view.status.button:Click()
    ctx.eq(attempts,2)
    ctx.eq(reports[2][2],"retry")
    fail=false
    local notice=view.status
    view.status.button:Click()
    ctx.eq(notice.frame:IsShown(),false)
    ctx.eq(view.status,nil)
    fail=true
    view.Refresh()
    ctx.eq(reports[3][2],"refresh")
    view.Select("home")
    view.Select("appearance")
    ctx.eq(reports[4][2],"select")
    fail=false
    view.Retry()
    fail=true
    f:GetScript("OnSizeChanged")(f)
    ctx.eq(reports[5][2],"resize")
    local open=dialog.Open
    dialog.Open=function(...) open(...);error(err) end
    view.Select("ace")
    ctx.eq(view.pane,nil)
    ctx.eq(reports[6][1],"ace")
    dialog.Open=open
    assert(view.Retry())
    assert(view.pane)
    opts.message=function()error("localization")end
    ctx.eq(view.Select("appearance"),nil)
    ctx.eq(reports[#reports][2],"recovery")
    assert(view.Select("home"))
    ctx.eq(f,view.frame)
    ctx.eq(fallback,0)
    view.Close()
    ctx.eq(f:IsShown(),false)
end)

ct.test("recovery sample replaces the review window and restores it on close",function(ctx)
    ctx.slash("/lttcheck")
    local ns=ctx.ns
    local lib=LibStub("LibThatThat-1.0")
    local original=lib.NewSettingsWindow
    local shell
    lib.NewSettingsWindow=function(host)
        shell=assert(original(host))
        return shell
    end
    for _,button in ipairs(ns.sharedPage.rows[3].buttons) do
        button:Click()
        ctx.eq(ns.shared.frame:IsVisible(),false)
        ctx.eq(shell.frame:IsVisible(),true)
        shell.Retry()
        ctx.eq(ns.shared.frame:IsVisible(),false)
        shell.Close()
        ctx.eq(ns.shared.frame:IsVisible(),true)
    end
end)

ct.test("UX-6 nested links, keyboard and single legacy fallback",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function content()return 50 end
    local pages={{id="home",title="Home",render=content},{id="appearance",title="Appearance",render=content}}
    local missing="Provider unavailable. Use original settings."
    local providers=lib.IntegrationPages("Integrations",{
        {id="bags",title="Bags",description="Item marks",render=content},
        {id="legacy",title="Original",description="Older provider",disabled=function()return missing end,legacy=true}})
    for _,page in ipairs(providers) do pages[#pages+1]=page end
    pages[#pages+1]={id="about",title="About",render=content}
    local v,legacy,opens=nil,CreateFrame("Frame",nil,UIParent),0
    legacy:Hide()
    v=assert(lib.NewSettingsWindow({app="Routing",title="Settings",pages=pages,
        fallback=function(id,why)
            ctx.eq(id,"integrations/legacy");ctx.eq(why,"legacy page")
            assert(not v.frame:IsShown())
            legacy.message=missing
            legacy:Show();opens=opens+1
        end}))
    local old=IsAltKeyDown
    IsAltKeyDown=function()return true end
    for i,w in ipairs({940,340}) do
        legacy:Hide()
        v.frame:SetSize(w,420)
        assert(v.Open("home"))
        for _,id in ipairs({"appearance","integrations","integrations/bags"}) do
            v.frame:GetScript("OnKeyDown")(v.frame,"DOWN")
            ctx.eq(v.id,id)
        end
        assert(v.Select("about"));assert(v.Select("integrations/bags"))
        v.frame:GetScript("OnKeyDown")(v.frame,"DOWN")
        assert(legacy:IsVisible() and not v.frame:IsVisible())
        ctx.eq(legacy.message,missing);ctx.eq(opens,i)
    end
    IsAltKeyDown=old
    legacy:Hide()
end)
