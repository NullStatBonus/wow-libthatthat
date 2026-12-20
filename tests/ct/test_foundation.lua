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
