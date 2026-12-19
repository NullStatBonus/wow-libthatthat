local ct=...

ct.test("Settings, Log and pooled previews own the whole overlap",function(ctx)
    local lib,gui=LibStub("LibThatThat-1.0"),LibStub("AceGUI-3.0")
    local settings=assert(lib.NewSettingsWindow({app="StackTest",title="Settings",
        pages={{id="home",title="Home",render=function() return 800 end}}}))
    assert(settings.Open())
    local hits=0
    local log=assert(lib.NewWindow({title="Log",width=600,height=400,
        actions={{title="Clear",run=function() hits=hits+1 end}},
        render=function() return 900 end}))
    log.Open()
    log.frame:ClearAllPoints()
    log.frame:SetPoint("CENTER",UIParent,"CENTER",-120,-90)
    local search=CreateFrame("EditBox",nil,log.body)
    search:SetAutoFocus(false)
    search:SetText("login")
    log.scroll:SetVerticalScroll(47)
    local create=gui.Create
    local shells={}
    gui.Create=function(self,kind,...)
        local widget=create(self,kind,...)
        if kind=="LTT13Copy" then shells[#shells+1]=widget end
        return widget
    end
    local st=assert(lib.NewCopyWindow(gui))
    local kt=assert(lib.NewCopyWindow(gui))
    local text=string.rep("sample\n",80)
    assert(st.Show("diagnostics","Support summary",text,"Ctrl+C"))
    local a=assert(shells[1])
    local function owns(root,under)
        ctx.moveCursor(under)
        local target=GetMouseFoci()[1]
        local current=target
        while current and current~=root do current=current:GetParent() end
        ctx.eq(current,root,"background control targeted through the foreground window")
        return target
    end
    local function above(root,child)
        ctx.eq(root:GetFrameStrata(),"DIALOG")
        ctx.ok(root:GetFrameLevel()>child:GetFrameLevel(),"covered child reaches foreground level")
        ctx.ok(root:GetEffectivelyFlattensRenderLayers())
        ctx.ok(root:IsMouseEnabled() and root:IsMouseWheelEnabled())
    end
    local target=owns(a.frame,log.close)
    ctx.click(target)
    ctx.ok(log.frame:IsVisible() and a.frame:IsVisible())
    above(log.frame,settings.close)
    above(a.frame,search)
    settings.Refresh()
    above(a.frame,settings.close)
    local edit=a.children[1].editBox
    ctx.eq(edit:GetFrameStrata(),a.frame:GetFrameStrata())
    ctx.ok(edit:GetFrameLevel()>a.frame:GetFrameLevel())
    -- CheckThat does not lay out the native multiline text.
    edit:SetHeight(1600)
    ctx.scroll(a.frame,-1)
    ctx.ok(a.children[1].scrollFrame:GetVerticalScroll()>0)
    ctx.eq(log.scroll:GetVerticalScroll(),47)
    edit:HighlightText(2,5)
    ctx.eq(edit:GetText(),text)
    edit:GetScript("OnEscapePressed")(edit)
    ctx.ok(log.frame:IsShown() and settings.frame:IsShown())
    assert(st.Show("diagnostics","Visible events","login","Copy"))
    a=shells[2]
    above(a.frame,log.close)
    assert(kt.Show("export","Stock","Étoffe × 3","Copy"))
    local b=shells[3]
    above(b.frame,a.selectAll)
    ctx.ok(b.children[1].editBox:HasFocus())
    ctx.eq(owns(b.frame,a.selectAll),b.selectAll)
    ctx.eq(owns(log.frame,log.buttons[1]),log.buttons[1])
    ctx.click(log.buttons[1])
    ctx.eq(hits,1)
    above(log.frame,b.selectAll)
    ctx.ok(not b.children[1].editBox:HasFocus(),"background editor retained Escape")
    ctx.drag(a.frame,-170,0)
    above(a.frame,b.selectAll)
    above(a.frame,search)
    ctx.eq(a.children[1].editBox:GetText(),"login")
    ctx.eq(b.children[1].editBox:GetText(),"Étoffe × 3")
    local confirm=assert(lib.NewConfirmation(a.frame))
    assert(confirm.Open({title="Clear",summary="Clear history?",label="History",
        reason="Local only",confirmTitle="Clear",confirm=function() hits=hits+1 end}))
    ctx.eq(confirm.frame:GetFrameStrata(),"FULLSCREEN_DIALOG")
    owns(confirm.frame,confirm.frame)
    confirm.Close()
    assert(st.Close())
    ctx.ok(b.frame:IsShown())
    assert(kt.Close())
    assert(st.Show("diagnostics","Support summary","New","Copy"))
    assert(kt.Show("quick","Item","123","Copy"))
    above(shells[5].frame,shells[4].selectAll)
    assert(kt.Close())
    ctx.eq(shells[4].children[1].editBox:GetText(),"New")
    assert(st.Close())
    ctx.eq(hits,1)
    ctx.eq(search:GetText(),"login")
    ctx.eq(log.scroll:GetVerticalScroll(),47)
    log.Close()
    settings.Close()
    gui.Create=create
end)

ct.test("scaled windows refocus without stealing an unrelated editor or inflating levels",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local input=CreateFrame("EditBox",nil,UIParent)
    input:SetAutoFocus(false)
    input:SetFocus()
    local function report()
        local view=assert(lib.NewWindow({title="Log",render=function() return 100 end}))
        view.frame:SetScale(.75)
        return view
    end
    local a,b=report(),report()
    a.Open(input)
    b.Open()
    ctx.ok(input:HasFocus())
    input:ClearFocus()
    for i=1,12 do
        a.Open()
        ctx.ok(a.frame:GetFrameLevel()>b.close:GetFrameLevel())
        b.Open()
        ctx.ok(b.frame:GetFrameLevel()>a.close:GetFrameLevel())
    end
    ctx.ok(b.frame:GetFrameLevel()<100)
    a.Close()
    ctx.ok(not input:HasFocus(),"closing a covered report stole keyboard focus")
    b.Close()
    a.Open(input)
    a.Close()
    ctx.ok(input:HasFocus())
    input:ClearFocus()
    input:Hide()
end)
