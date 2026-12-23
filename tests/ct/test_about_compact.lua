local ct=...
local pins={{major="LibThatThat-1.0",minor=20},{major="LibStub",minor=2}}
local function labels()
    return {libraries="Library versions",embedded="Embedded",active="Active",missing="Missing",
        older="Older",newer="Newer",matching="Matching"}
end
local function parent()
    local f=CreateFrame("Frame",nil,UIParent)
    f:SetSize(720,520)
    f:SetPoint("CENTER")
    return f
end
local function origin(f)
    local _,_,_,x,y=f:GetPoint()
    return x,-y
end

ct.test("layout/about-options About needs a localized copy title and callback together",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local p,s=parent(),labels()
    local plain=assert(lib.NewAbout(p,580,pins,s))
    for _,w in ipairs({340,580,940}) do
        assert(plain.Refresh(w))
        ctx.ok(plain.toggle:GetWidth()<=228)
        ctx.eq(plain.title:GetWidth(),w)
    end
    ctx.eq(plain.copyControl,nil)
    ctx.ok(not lib.NewFeaturePage({}))
    s.copyTitle="Copy snapshot"
    ctx.ok(not lib.NewAbout(p,580,pins,s))
    ctx.ok(not lib.NewFeaturePage({},pins,s))
    s.copyTitle=nil
    s.onCopy=function()end
    ctx.ok(not lib.NewAbout(p,580,pins,s))
    s.copyTitle=" "
    ctx.ok(not lib.NewAbout(p,580,pins,s))
    s.copyTitle="Copy snapshot"
    ctx.ok(not lib.NewFeaturePage({},nil,s))
    p:Hide()
end)

ct.test("layout/about-layout About keeps summary and details separate from compact copy through resize",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local p,s,calls=parent(),labels(),0
    s.copyTitle="Copy snapshot"
    s.onCopy=function()calls=calls+1 end
    local a=assert(lib.NewAbout(p,580,pins,s))
    local c=assert(a.copyControl)
    ctx.ok(c.frame:GetWidth()<200)
    local x,y=origin(c.frame)
    ctx.eq(x+c.frame:GetWidth(),580)
    ctx.ok(a.toggle:GetWidth()<=x and y<a.toggle:GetHeight()+a.title:GetStringHeight())
    ctx.ok(a.title:GetText():find("LibThatThat",1,true))
    local collapsed=a.height
    ctx.click(c.buttons[1])
    ctx.eq(calls,1)
    ctx.ok(not a.detail:IsShown())
    ctx.click(a.toggle)
    ctx.ok(a.detail:IsShown() and a.height>collapsed)
    ctx.ok(a.detail:GetText():find("LibStub",1,true))
    s.libraries=string.rep("Bibliotheksversionen ",3)
    s.copyTitle=string.rep("Versionsinformationen kopieren ",3)
    assert(a.Refresh(220))
    x,y=origin(c.frame)
    local _,summary=origin(a.title)
    local _,details=origin(a.detail)
    ctx.ok(y>=summary+a.title:GetStringHeight())
    ctx.ok(c.frame:GetWidth()<220 and c.frame:GetHeight()>28)
    ctx.ok(details>=y+c.frame:GetHeight())
    ctx.ok(a.height>=details+a.detail:GetStringHeight())
    ctx.eq(calls,1)
    ctx.click(a.toggle)
    ctx.ok(not a.detail:IsShown())
    ctx.eq(a.height,y+c.frame:GetHeight())
    ctx.click(c.buttons[1])
    ctx.eq(calls,2)
    p:Hide()
end)

ct.test("layout/about-refresh feature renderer allows standalone inventory and reflows after each disclosure",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local p,s,calls=parent(),labels(),0
    s.copyTitle="Copy snapshot"
    s.onCopy=function()calls=calls+1 end
    local about,make=nil,lib.NewAbout
    lib.NewAbout=function(...)
        about=assert(make(...))
        return about
    end
    local render=assert(lib.NewFeaturePage({},pins,s))
    local width,h,copy,count=580,nil,nil,0
    local view={}
    function view.Refresh()
        count=count+1
        h,copy=render(p,width,view)
    end
    view.Refresh()
    lib.NewAbout=make
    local collapsed=h
    ctx.eq(copy,about.copyControl)
    ctx.click(about.toggle)
    ctx.eq(count,2)
    ctx.ok(h>collapsed)
    width=260
    view.Refresh()
    local _,y=origin(copy.frame)
    ctx.ok(y>=about.toggle:GetHeight()+about.title:GetStringHeight())
    ctx.eq(calls,0)
    ctx.click(copy.buttons[1])
    ctx.eq(calls,1)
    width=580
    view.Refresh()
    ctx.click(about.toggle)
    ctx.eq(h,collapsed)
    ctx.eq(count,5)
    p:Hide()
end)

ct.test("layout/about-summary library status reflows and retains report access",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local p,s,calls=parent(),labels(),0
    s.heading="Example · Version 1"
    ctx.ok(not lib.NewAbout(p,580,pins,s))
    s.purpose,s.gettingStarted,s.guide="Purpose","Getting started","Choose settings."
    s.libraryHelp,s.library,s.status="Compare versions.","Library","Status"
    s.copyTitle,s.onCopy="Copy report",function()calls=calls+1 end
    local a=assert(lib.NewAbout(p,580,pins,s))
    local h=a.height
    ctx.eq(a.cells[0][1]:GetText(),s.library)
    ctx.eq(a.cells[1][4]:GetText(),s.matching)
    ctx.ok(a.Refresh(180))
    ctx.ok(not a.cells[0][1]:IsShown())
    ctx.eq(a.cells[1][4]:GetText(),"Status  Matching")
    ctx.ok(a.height>h)
    ctx.click(a.copyControl.buttons[1])
    ctx.eq(calls,1)
    ctx.ok(a.Refresh(580))
    ctx.eq(a.height,h)
    p:Hide()
end)
