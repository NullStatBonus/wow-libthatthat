local ct=...
local function isolated()
    local lib=LibStub("LibThatThat-1.0")
    local calls,get=0,LibStub.GetLibrary
    LibStub.GetLibrary=function(self,name,...)
        if name:match("^Ace") then calls=calls+1 end
        return get(self,name,...)
    end
    return lib,function()
        LibStub.GetLibrary=get
        assert(calls==0,"unexpected Ace lookup")
    end
end

ct.test("native pages open without registration and dispose only their own callbacks",function(ctx)
    local lib,done=isolated()
    local edits,leaves=0,0
    local read=0
    local function home(body,width,v)
        read=read+1
        v.OnLeave(function()leaves=leaves+1 end,"home")
        return 64
    end
    local profiles=assert(lib.NewProfilesPage({
        read=function()return {active="Default",owner="test",character="Aster",names={"Default","Travel"},deletable={Travel=true}}end,
        apply=function()edits=edits+1 end}))
    local function app()
        return assert(lib.NewSettingsWindow({app="Supplies",title="Supplies",native=true,
            pages={{id="home",title="Home",render=home},profiles,{id="about",title="About",render=function()return 12 end}}}))
    end
    local a,b=app(),app()
    assert(a.Open())
    assert(a.Refresh())
    assert(b.Open())
    ctx.eq(a.pane,nil)
    ctx.eq(leaves,0)
    a.frame:SetSize(340,320)
    assert(a.Open("profiles"))
    ctx.ok(a.profiles~=nil)
    ctx.eq(leaves,1)
    a.Close()
    ctx.ok(b.frame:IsShown())
    assert(b.Refresh())
    b.Close()
    ctx.eq(leaves,2)
    ctx.ok(read>=4)
    ctx.eq(edits,0)
    done()
end)

ct.test("native route refuses legacy and unbound pages before mounting",function(ctx)
    local lib,done=isolated()
    local h={app="Tracker",title="Tracker",native=true,pages={{id="home",title="Home"}}}
    local v,reason,page=lib.NewSettingsWindow(h)
    ctx.eq(v,nil)
    ctx.eq(reason,"renderer")
    ctx.eq(page,"home")
    h.pages[1].legacy=true
    ctx.eq(select(2,lib.NewSettingsWindow(h)),"renderer")
    h.native="yes"
    ctx.eq(select(2,lib.NewSettingsWindow(h)),"native")
    done()
end)

ct.test("native screen recovers without a second options window",function(ctx)
    local lib,done=isolated()
    local fail,calls=true,0
    local w=assert(lib.NewSettingsWindow({app="Retry",title="Retry",native=true,
        fallback=function()calls=calls+1 end,pages={{id="home",title="Home",render=function()
            if fail then error("bad data") end
            return 64
        end}}}))
    assert(w.Open())
    ctx.ok(w.status.frame:IsVisible())
    fail=false
    local failed=w.status
    ctx.click(failed.button)
    ctx.eq(w.status,nil)
    ctx.ok(not failed.frame:IsVisible())
    ctx.eq(calls,0)
    w.Close()
    done()
end)

ct.test("native report controller isolates owners and releases snapshot, focus and close",function(ctx)
    local lib,done=isolated()
    local closed=0
    local a=assert(lib.NewCopyWindow(nil,{native=true,closed=function()closed=closed+1 end}))
    local b=assert(lib.NewCopyWindow(nil,{native=true}))
    ctx.eq(a.Show("quick","Report","one\ntwo","Copy"),nil)
    ctx.ok(not a.IsOpen())
    assert(a.Show("export","Log","Safe snapshot","Copy"))
    local edit=GetCurrentKeyBoardFocus()
    ctx.eq(edit:GetText(),"Safe snapshot")
    ctx.type(edit,"accidental input")
    ctx.eq(edit:GetText(),"Safe snapshot")
    assert(b.Show("diagnostics","Second","Other content","Hint"))
    local other=GetCurrentKeyBoardFocus()
    ctx.ok(other~=edit)
    assert(a.Close())
    ctx.eq(closed,1)
    ctx.eq(edit:GetText(),"")
    ctx.eq(other:GetText(),"Other content")
    ctx.ok(b.IsOpen())
    assert(a.Close())
    ctx.eq(closed,1)
    b.Close()
    assert(a.Show("quick","Another","Hello","Hint"))
    ctx.eq(GetCurrentKeyBoardFocus(),edit)
    edit:GetScript("OnEscapePressed")(edit)
    ctx.eq(closed,2)
    ctx.ok(not a.IsOpen() and not edit:HasFocus())
    ctx.eq(edit:GetText(),"")
    ctx.same(ctx.sent(),{})
    done()
end)

ct.test("About looks up each serving Foundry module without treating a host version as a pin",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local pins={{major="Foundry-1.0",minor=7},{major="Foundry-1.0.Events",minor=2},{major="Foundry-1.0.Lifecycle",minor=4}}
    local old=_G.Foundry_1_0
    _G.Foundry_1_0={VERSION="MyAddon 99",API_VERSION=7,Events={API_VERSION=3}}
    local rows=assert(lib.LibraryVersions(pins))
    ctx.eq(rows[1].status,"matching")
    ctx.eq(rows[2].status,"newer")
    ctx.eq(rows[3].status,"missing")
    _G.Foundry_1_0.Lifecycle={API_VERSION=3}
    ctx.eq(lib.LibraryVersions(pins)[3].status,"older")
    _G.Foundry_1_0=old
end)

ct.test("native copy restores original editor, retries failed construction and ignores stale escape",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local from=CreateFrame("EditBox",nil,UIParent)
    from:SetFontObject("ChatFontNormal")
    from:SetAutoFocus(false)
    from:SetFocus()
    local closed=0
    local report=assert(lib.NewCopyWindow(nil,{native=true,selectTitle="Select all",closed=function()closed=closed+1 end}))
    local create=lib.NewMultiline
    lib.NewMultiline=function()return nil,"fixture failure" end
    ctx.eq(report.Show("export","Title","data","Help"),nil)
    lib.NewMultiline=create
    ctx.eq(report.IsOpen(),false)
    ctx.eq(closed,0)
    assert(report.Show("quick","Title","old","Ctrl+C"))
    local edit=GetCurrentKeyBoardFocus()
    local escape=edit:GetScript("OnEscapePressed")
    edit:GetScript("OnEnterPressed")(edit)
    ctx.eq(closed,1)
    ctx.ok(from:HasFocus())
    assert(report.Show("export","Other","fresh","Help"))
    escape(edit)
    ctx.ok(report.IsOpen())
    ctx.eq(edit:GetText(),"fresh")
    assert(report.SelectAll())
    report.Close()
    ctx.eq(closed,2)
    ctx.ok(from:HasFocus())
    from:ClearFocus()
    from:Hide()
end)

ct.test("closing a report respects newer focus, replacement windows and failed callbacks",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function editor()
        local box=CreateFrame("EditBox",nil,UIParent)
        box:SetFontObject("ChatFontNormal")
        box:SetAutoFocus(false)
        return box
    end
    local first,chat=editor(),editor()
    local other=assert(lib.NewCopyWindow(nil,{native=true}))
    local mode
    local report=assert(lib.NewCopyWindow(nil,{native=true,closed=function()
        if mode=="replace" then other.Show("quick","Second","replacement","Help") end
        if mode=="error" then error("bad notify") end
    end}))
    first:SetFocus()
    assert(report.Show("export","First","data","Help"))
    chat:SetFocus()
    report.Close()
    ctx.ok(chat:HasFocus())
    mode="replace"
    first:SetFocus()
    assert(report.Show("export","First","data","Help"))
    report.Close()
    ctx.eq(GetCurrentKeyBoardFocus():GetText(),"replacement")
    other.Close()
    mode="error"
    first:SetFocus()
    assert(report.Show("export","First","data","Help"))
    local ok,why=report.Close()
    ctx.eq(ok,nil)
    ctx.eq(why,"closed")
    ctx.ok(first:HasFocus() and not report.IsOpen())
    assert(report.Close())
    first:ClearFocus()
    first:Hide()
    chat:Hide()
end)

ct.test("settings release rejects reentrant navigation and leaves a usable next open",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local reason,rendered,left=0,0,0
    local w=assert(lib.NewSettingsWindow({native=true,app="Leave",title="Leave",pages={
        {id="home",title="Home",render=function(body,width,view)
            rendered=rendered+1
            view.OnLeave(function()
                left=left+1
                if left==1 then local _,why=view.Open();reason=why end
            end)
            return 52
        end}}}))
    assert(w.Open())
    w.Close()
    ctx.eq(reason,"busy")
    ctx.eq(left,1)
    ctx.ok(not w.frame:IsShown())
    assert(w.Open())
    ctx.eq(rendered,2)
    w.Close()
    ctx.eq(left,2)
end)

ct.test("inherited hide cannot bring back an empty report or an empty settings shell",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local settings=assert(lib.NewSettingsWindow({native=true,app="UI",title="UI",pages={
        {id="home",title="Home",render=function()return 40 end}}}))
    assert(settings.Open())
    local closed=0
    local copy=assert(lib.NewCopyWindow(nil,{native=true,closed=function()closed=closed+1 end}))
    assert(copy.Show("quick","Report","safe","Copy"))
    local frame=GetCurrentKeyBoardFocus()
    while frame:GetParent()~=UIParent do frame=frame:GetParent() end
    -- On Forever, Blizzard's backpack button also hides. Its two functions are empty in the game,
    -- but CheckThat 1.9.0 counts them as unanswered.
    local pack=MainMenuBarBackpackButton
    if pack and pack.BagSlotOnHide then pack.BagSlotOnHide=function() end; pack.BagSlotOnShow=function() end end
    UIParent:Hide()
    UIParent:Show()
    ctx.ok(not frame:IsVisible() and not settings.frame:IsVisible())
    ctx.eq(closed,1)
    ctx.ok(not copy.IsOpen())
    assert(settings.Open())
    assert(copy.Show("quick","Next","fresh","Copy"))
    copy.Close()
    settings.Close()
end)

ct.test("header recovery renders without repeating the broken scope or actions",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local calls,bad=0,true
    local function checked()
        calls=calls+1
        if bad then error("bad host state") end
        return "Home"
    end
    for _,key in ipairs({"scope","guide"}) do
        calls,bad=0,true
        local w=assert(lib.NewSettingsWindow({native=true,app="Header",title="Example",
            pages={{id="home",title="Home",render=function() return 40 end}},
            scope=key=="scope" and checked or nil,
            guide={title="Guide",run=function()end,enabled=key=="guide" and checked or nil}}))
        assert(w.Open())
        ctx.eq(calls,1)
        ctx.ok(w.status.frame:IsVisible())
        bad=false
        ctx.click(w.status.button)
        ctx.eq(w.status,nil)
        w.Close()
    end
end)

ct.test("windows first opened from a closing window stay open",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function render() return 60 end
    local settings,question
    local first=assert(lib.NewWindow({title="First",render=render,closed=function()
        settings=assert(lib.NewSettingsWindow({native=true,app="Next",title="Next",
            pages={{id="home",title="Home",render=render}}}))
        assert(settings.Open())
        question=assert(lib.NewConfirmation(settings.frame))
        assert(question.Open({title="Sell",summary="Sell it?",label="Warning",confirmTitle="Sell",
            reason="No refund.",confirm=function() end}))
    end}))
    first.Open()
    first.Close()
    ctx.advance(.1)
    ctx.ok(settings.frame:IsVisible() and settings.id=="home")
    ctx.ok(question.frame:IsVisible())
    question.Close()
    settings.Close()
    ctx.ok(not settings.frame:IsVisible() and not question.frame:IsVisible())
end)
