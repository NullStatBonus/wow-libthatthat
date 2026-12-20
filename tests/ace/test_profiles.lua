local ct=...
local function open(host)
    local lib=LibStub("LibThatThat-1.0")
    local page=assert(lib.NewProfilesPage(host))
    local v=assert(lib.NewSettingsWindow({app="ProfileTest",title="Sample",pages={
        {id="home",title="Home",render=function()return 32 end},page}}))
    assert(v.Open("profiles"))
    assert(not v.pane)
    return v
end

local function pick(control,name)
    control.buttons[1]:Click()
    for _,b in ipairs(control.menu.buttons) do
        if b:IsShown() and b.title:GetText():find(name,1,true) then b:Click();return end
    end
    error("Missing choice "..name)
end

ct.test("one shared decision per profile operation with real AceDB and no Ace popup",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local db=LibStub("AceDB-3.0"):New("FixtureDB",{profile={number=1}},true)
    db:SetProfile("Raid")
    db.profile.number=7
    db:SetProfile("Default")
    db.profile.number=3
    local registered=assert(lib.ProfileOptions(db))
    LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable("ProfileTest",
        {type="group",name="Fixture",args={profiles=registered}})
    local dialog=LibStub("AceConfigDialog-3.0")
    local opens,writes=0,0
    local original=dialog.Open
    dialog.Open=function(...) opens=opens+1;return original(...) end
    local v=open({
        read=function()return {owner=db,active=db:GetCurrentProfile(),character=db.keys.char,
            names=db:GetProfiles(),deletable={Raid=true}} end,
        apply=function(op,key)
            writes=writes+1
            if op=="reset" then db:ResetProfile()
            elseif op=="copy" then db:CopyProfile(key)
            elseif op=="delete" then db:DeleteProfile(key)
            else db:SetProfile(key) end
            return true
        end,
    })
    local p=v.profiles
    local q=p.question
    ctx.eq(opens,0)
    p.reset.buttons[1]:Click()
    ctx.ok(q.frame:IsShown())
    ctx.eq(writes,0)
    q.cancel:Click()
    ctx.eq(db.profile.number,3)
    pick(p.delete,"Raid")
    ctx.ok(q.frame:IsShown())
    q.frame:GetScript("OnKeyDown")(q.frame,"ESCAPE")
    ctx.eq(writes,0)
    pick(p.copy,"Raid")
    q.confirm:Click()
    ctx.eq(db.profile.number,7)
    ctx.eq(writes,1)
    p.reset.buttons[1]:Click()
    q.confirm:Click()
    q.confirm:Click()
    ctx.eq(writes,2)
    ctx.eq(db.profile.number,1)
    pick(p.delete,"Raid")
    q.confirm:Click()
    ctx.eq(writes,3)
    ctx.eq(db.sv.profiles.Raid,nil)
    ctx.eq(opens,0)
    ctx.ok(not dialog.popup or not dialog.popup:IsShown())
    ctx.eq(registered.args.delete.confirm,true)
    v.Close()
    dialog.Open=original
end)

ct.test("custom store rechecks owner, locks, used profiles and stale targets before a write",function(ctx)
    local active,owner,locked,revoked="Default",1,false,false
    local names={"Raid","Used","Default","Branna","Other|cffff0000"}
    local calls={}
    local v=open({
        read=function()
            if locked then return nil,"Test settings" end
            return {owner=owner,active=active,character="Branna",names=names,
                deletable={Default=true,Branna=true,Raid=not revoked}}
        end,
        apply=function(op,key,from)
            ctx.eq(from,active)
            table.insert(calls,op..":"..key)
            if op=="switch" then active=key end
            if op=="create" then
                if key=="Reserved" then return nil,"Reserved name" end
                table.insert(names,key)
                active=key
            end
            return true
        end,
    })
    local p=v.profiles
    local q=p.question
    pick(p.delete,"Raid")
    revoked=true
    q.confirm:Click()
    ctx.eq(#calls,0)
    q.cancel:Click()
    revoked=false
    pick(p.existing,"Raid")
    owner=2
    q.confirm:Click()
    ctx.eq(#calls,0)
    v.Refresh()
    ctx.ok(not q.frame:IsShown())
    p.reset.buttons[1]:Click()
    active="Used"
    q.confirm:Click()
    ctx.eq(#calls,0)
    v.Refresh()
    pick(p.copy,"Raid")
    table.remove(names,1)
    q.confirm:Click()
    ctx.eq(#calls,0)
    q.cancel:Click()
    v.Refresh()
    ctx.ok(not p.delete.buttons[1]:IsEnabled())
    p.switch.buttons[1]:Click()
    locked=true
    q.confirm:Click()
    v.Refresh()
    ctx.ok(not q.frame:IsShown())
    ctx.ok(not p.reset.frame:IsVisible())
    locked=false
    v.Refresh()
    p.input:SetFocus()
    p.input:SetText("Discard me")
    v.Refresh()
    ctx.eq(p.input:GetText(),"Discard me")
    p.reset.buttons[1]:Click()
    ctx.ok(not p.input:HasFocus())
    assert(v.Select("home"))
    ctx.ok(not q.frame:IsShown())
    q.confirm:Click()
    ctx.eq(#calls,0)
    assert(v.Select("profiles"))
    ctx.eq(v.profiles,p)
    ctx.eq(p.input:GetText(),"")
    for _,name in ipairs({" "," default ","Branna","|Ttest|t",string.rep("a",51)}) do
        p.input:SetText(name)
        p.create.buttons[1]:Click()
        ctx.eq(#calls,0)
    end
    p.input:SetText("Reserved")
    p.create.buttons[1]:Click()
    ctx.eq(p.input:GetText(),"Reserved")
    ctx.eq(active,"Used")
    p.input:SetText("  Gather  ")
    p.input:GetScript("OnEnterPressed")(p.input)
    ctx.eq(active,"Gather")
    ctx.eq(p.input:GetText(),"")
    p.switch.buttons[1]:Click()
    q.confirm:Click()
    ctx.eq(active,"Branna")
    p.switch.buttons[1]:Click()
    q.confirm:Click()
    ctx.eq(active,"Default")
    pick(p.existing,"Used")
    q.confirm:Click()
    ctx.same(calls,{"create:Reserved","create:Gather","switch:Branna","switch:Default","switch:Used"})
    p.reset.buttons[1]:Click()
    v.Close()
    q.confirm:Click()
    ctx.eq(#calls,5)
end)

ct.test("same six rows and independent dialogs across hosts, widths and locale lengths",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    ctx.eq(lib.NewProfilesPage({}),nil)
    local calls=0
    local function host()
        return {read=function()return {owner=1,active=string.rep("é",50),character="Branna",
            names={"A","B"}} end,apply=function()calls=calls+1;return true end}
    end
    local a=open(host())
    local b=open(host())
    for _,width in ipairs({940,580,340}) do
        for _,v in ipairs({a,b}) do
            v.frame:SetSize(width,450)
            assert(v.Refresh())
            local p=v.profiles
            ctx.eq(#p.rows,6)
            ctx.eq(#p.groups,3)
            ctx.ok(p.input:GetWidth()>0)
            for _,row in ipairs(p.rows) do
                ctx.ok(row.control.frame:GetWidth()>0)
                ctx.ok(row.control.frame:GetWidth()<=width)
            end
        end
        for i,r in ipairs(a.profiles.rows) do
            local other=b.profiles.rows[i]
            ctx.eq(r.title:GetText(),other.title:GetText())
            ctx.eq(r.control.frame:GetWidth(),other.control.frame:GetWidth())
        end
    end
    b.profiles.reset.buttons[1]:Click()
    ctx.ok(b.profiles.question.frame:IsShown())
    ctx.ok(not a.profiles.question.frame:IsShown())
    b.Close()
    a.Close()
    ctx.eq(calls,0)
end)

ct.test("reserved Profiles paths cannot open Ace, custom renderers or a legacy fallback",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local dialog=LibStub("AceConfigDialog-3.0")
    local original=dialog.Open
    local bypass=0
    local function forbidden()bypass=bypass+1 end
    dialog.Open=forbidden
    local home={id="home",title="Home",render=function()return 44 end}
    LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable("OldProfiles",
        {type="group",name="Fixture",args={profiles={type="group",name="Old",args={}}}})
    for _,page in ipairs({
        {id="profiles",title="Profiles"},
        {id="other",title="Old",path={"options","Profiles","manage"}},
        {id="profiles",title="Profiles",legacy=true},
        {id="profiles",title="Profiles",render=forbidden},
    }) do
        local v=assert(lib.NewSettingsWindow({app="OldProfiles",title="Old",
            pages={home,page},fallback=forbidden}))
        assert(v.Open(page.id))
        ctx.eq(bypass,0)
        ctx.ok(not v.pane and not v.profiles)
        assert(v.Select("home"))
        v.frame:SetSize(340,340)
        assert(v.Select(page.id))
        assert(v.Refresh())
        ctx.eq(bypass,0)
        v.Close()
    end
    local v=assert(lib.NewSettingsWindow({app="OldProfiles",title="Old",
        pages={home},fallback=forbidden}))
    assert(v.Open("home"))
    ctx.eq(v.Open("profiles"),nil)
    ctx.eq(bypass,0)
    ctx.ok(v.frame:IsShown())
    ctx.eq(v.id,"home")
    v.Close()
    dialog.Open=original
end)
