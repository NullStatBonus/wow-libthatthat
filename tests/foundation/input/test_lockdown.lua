-- Candidate-only checks for first construction during lockdown, mouse use and rearming.
local ct=...
local function fixture()
    local p=CreateFrame("Frame",nil,UIParent)
    p:SetSize(380,320)
    p:SetPoint("CENTER")
    return LibStub("LibThatThat-1.0"),p
end

local function passive(ctx,f)
    ctx.ok(f:IsVisible())
    ctx.ok(not f:IsKeyboardEnabled(),"visible keyboard receiver during lockdown")
end

local function dismiss(ctx,f)
    ctx.ok(f:IsVisible() and f:IsKeyboardEnabled())
    ctx.ok(f:GetPropagateKeyboardInput())
    ctx.key(f,"W")
    ctx.ok(f:GetPropagateKeyboardInput())
    ctx.key(f,"ESCAPE")
    ctx.ok(not f:IsVisible())
    ctx.ok(not f:IsKeyboardEnabled())
end

ct.test("#87 an older shared copy widget cannot retain its combat handler",function(ctx)
    local lib,p=fixture()
    local gui=LibStub("AceGUI-3.0")
    gui:RegisterWidgetType("LTT14Copy",function()error("reused copy receiver from minor 16")end,1)
    local copy=assert(lib.NewCopyWindow(gui))
    ctx.combat(true)
    assert(copy.Show("quick","Example","abc","Ctrl+C"))
    ctx.combat(false)
    assert(copy.Close())
    ctx.ok(gui:GetWidgetVersion("LTT14Copy")>1)
    p:Hide()
end)

ct.test("#87 no restricted propagation calls on first mount during combat",function(ctx)
    local lib,p=fixture()
    local create=CreateFrame
    local calls=0
    CreateFrame=function(...)
        local f=create(...)
        local original=f.SetPropagateKeyboardInput
        f.SetPropagateKeyboardInput=function(self,on)
            if InCombatLockdown() then calls=calls+1 end
            return original(self,on)
        end
        return f
    end
    ctx.combat(true)
    local function probe()
        local function render()return 24 end
        local w=assert(lib.NewWindow({title="Report",render=render}))
        w.Open()
        w.Close()
        local settings=assert(lib.NewSettingsWindow({title="Options",app="FreshMount",
            pages={{id="home",title="Home",render=render}}}))
        assert(settings.Open())
        settings.Close()
        local prompt=assert(lib.NewConfirmation(p))
        assert(prompt.Open({title="Review",summary="Demo",label="One",reason="Test",
            confirmTitle="Accept",confirm=function()error("unexpected action")end}))
        ctx.click(prompt.cancel)
        local menu=assert(lib.NewActionMenu(p))
        assert(menu.Open(p,{{id="demo",title="Demo"}},function()end))
        menu.Close()
        local browser=assert(lib.NewCollectionBrowser(p,{
            groups=function()return {{id="ore",title="Ore",items={{id="tin",title="Tin"}}}} end,
            detail=function()return {description="Tin"}end}))
        browser.Layout(340,210)
        assert(browser.Select("ore","tin"))
        assert(browser.Inspect())
        browser.Close()
        local drawer=assert(lib.NewDrawer(p,{back="Back",render=render}))
        assert(drawer.Open("test","Test"))
        ctx.click(drawer.back)
        local gui=LibStub("AceGUI-3.0")
        local copy=assert(lib.NewCopyWindow(gui))
        assert(copy.Show("export","Copy","sample","Ctrl+C"))
        assert(copy.Close())
    end
    local ok,err=pcall(probe)
    CreateFrame=create
    ctx.combat(false)
    p:Hide()
    assert(ok,err)
    ctx.eq(calls,0,"SetPropagateKeyboardInput during lockdown")
end)

ct.test("#87 menu reopens mouse-only in combat and rearms without stale selection",function(ctx)
    local lib,p=fixture()
    local menu=assert(lib.NewActionMenu(p))
    local f=menu.frame
    local hits={}
    local function open()
        assert(menu.Open(p,{{id="a",title="First"},{id="b",title="Second"}},
            function(id) hits[#hits+1]=id end))
    end
    open()
    ctx.key(f,"DOWN")
    local key=f:GetScript("OnKeyDown")
    ctx.combat(true)
    ctx.ok(not f:IsVisible())
    open()
    passive(ctx,f)
    key(f,"ENTER")
    ctx.eq(#hits,0)
    ctx.click(menu.buttons[2])
    ctx.eq(hits[1],"b")
    open()
    passive(ctx,f)
    ctx.combat(false)
    ctx.key(f,"ENTER")
    ctx.eq(hits[2],"a")
    ctx.eq(#hits,2)
    open()
    dismiss(ctx,f)
    p:Hide()
end)

ct.test("#87 drawer rearms after mouse dismissal during lockdown",function(ctx)
    local lib,p=fixture()
    local d=assert(lib.NewDrawer(p,{back="Back",render=function()return 24 end}))
    assert(d.Open("id","Test"))
    dismiss(ctx,d.frame)
    ctx.combat(true)
    assert(d.Open("id","Test"))
    passive(ctx,d.frame)
    ctx.click(d.back)
    ctx.combat(false)
    assert(d.Open("id","Test"))
    dismiss(ctx,d.frame)
    p:Hide()
end)

ct.test("#87 prompt can reopen from cancellation and rearms after combat",function(ctx)
    local lib,p=fixture()
    local d=assert(lib.NewConfirmation(p))
    local cancels=0
    local r={title="Confirm",summary="One",label="Scope",reason="Testing",confirmTitle="Accept",
        confirm=function() error("stale commit") end}
    r.cancel=function()
        cancels=cancels+1
        if cancels==1 then assert(d.Open(r)) end
    end
    assert(d.Open(r))
    ctx.click(d.cancel)
    ctx.ok(d.frame:IsVisible() and d.frame:IsKeyboardEnabled())
    ctx.combat(true)
    passive(ctx,d.frame)
    ctx.combat(false)
    dismiss(ctx,d.frame)
    ctx.eq(cancels,2)
    p:Hide()
end)
