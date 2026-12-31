-- Simulated receiver state only. ctx.key dispatches directly to a named frame.
local ct=...
local function fixture()
    local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
    assert(minor>=16)
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetSize(360,220)
    parent:SetPoint("CENTER")
    return lib,parent
end

local function captures(f)
    return f:IsVisible() and f:IsKeyboardEnabled() and f:GetPropagateKeyboardInput()==false
end

local clear="W=false Space=false binding=false"
local function movement(ctx,f)
    ctx.ok(f:IsVisible())
    if not f:IsKeyboardEnabled() then return clear end
    ctx.key(f,"W")
    local w=captures(f)
    ctx.key(f,"SPACE")
    local space=captures(f)
    ctx.key(f,"1")
    local binding=captures(f)
    return ("W=%s Space=%s binding=%s"):format(tostring(w),tostring(space),tostring(binding))
end

local function escapeSearch(ctx,search)
    search:GetScript("OnEscapePressed")(search)
    -- In CT 1.5.0 SetText updates the value but omits the edit notification.
    ctx.eq(search:GetText(),"")
    search:GetScript("OnTextChanged")(search,false)
    ctx.ok(not search:HasFocus())
end

ct.test("UX05 negative control catches a visible consumed key",function(ctx)
    local _,f=fixture()
    f:EnableKeyboard(true)
    f:SetScript("OnKeyDown",function(self) self:SetPropagateKeyboardInput(false) end)
    ctx.eq(movement(ctx,f),"W=true Space=true binding=true")
    f:Hide()
    ctx.ok(not captures(f))
end)

ct.test("UX05 registration side effect, idle HUD, deliberate focus, chat and secondary",function(ctx)
    local lib,p=fixture()
    local dispatched,alternative=0,0
    local create=CreateFrame
    local registrations=0
    -- Model the stronger registration behavior explicitly, then restore the factory.
    CreateFrame=function(...)
        local f=create(...)
        if f:GetParent()==p then
            local set=f.SetScript
            f.SetScript=function(self,event,fn)
                if event=="OnKeyDown" and fn then
                    self:EnableKeyboard(true)
                    registrations=registrations+1
                end
                return set(self,event,fn)
            end
        end
        return f
    end
    local ok,t=pcall(lib.NewTracker,p,{search=false,rowHeight=18,
        items=function() return {{id="inn",title="Inn",secondary={title="+"}}} end,
        select=function() dispatched=dispatched+1 end,
        secondary=function(id) assert(id=="inn");alternative=alternative+1 end})
    CreateFrame=create
    assert(ok and t)
    local f=t.frame
    local function passive()
        ctx.ok(not f:IsKeyboardEnabled())
        ctx.eq(f:GetScript("OnKeyDown"),nil)
    end
    passive()
    ctx.eq(registrations,0)
    assert(t.Refresh(180,110))
    ctx.click(t.rows[1].secondary)
    ctx.eq(alternative,1)
    passive()
    assert(t.Focus(1,true))
    ctx.eq(registrations,1)
    ctx.key(f,"W")
    ctx.ok(not captures(f))
    ctx.key(f,"ESCAPE")
    passive()
    assert(t.Focus(1,true))
    ctx.key(f,"ENTER")
    ctx.eq(alternative,2)
    passive()
    assert(t.Focus(1))
    f:Hide()
    f:Show()
    passive()
    local chat=CreateFrame("EditBox",nil,p)
    chat:SetAutoFocus(false)
    chat:SetFontObject("ChatFontNormal")
    ctx.type(chat,"typing")
    assert(t.Refresh(180,110))
    ctx.ok(not t.Focus(1))
    ctx.ok(chat:HasFocus())
    ctx.eq(chat:GetText(),"typing")
    ctx.eq(dispatched,0)
    passive()
    chat:ClearFocus()
    p:Hide()
end)

ct.test("UX05 alternate picker filter, scroll, combat and reuse",function(ctx)
    local lib,p=fixture()
    local items={}
    for i=1,18 do items[i]={id=tostring(i),title="Vendor "..i} end
    local selected
    local t=assert(lib.NewTracker(p,{rowHeight=20,items=function()return items end,
        select=function(id) selected=id end}))
    t.frame:SetPoint("TOPLEFT") -- a scroll frame without a place has no range
    assert(t.Refresh(195,150))
    ctx.scroll(t.scroll,-1)
    ctx.ok(t.scroll:GetVerticalScroll()>0)
    ctx.type(t.search,"18")
    ctx.eq(#t.filtered,1)
    ctx.eq(t.scroll:GetVerticalScroll(),0)
    ctx.click(t.rows[1])
    ctx.eq(selected,"18")
    escapeSearch(ctx,t.search)
    ctx.eq(#t.filtered,18)
    assert(t.Focus(1))
    ctx.combat(true)
    ctx.ok(not t.frame:IsKeyboardEnabled())
    ctx.eq(t.frame:GetScript("OnKeyDown"),nil)
    t.frame:Hide()
    t.frame:Show()
    assert(t.Refresh(195,150))
    ctx.ok(not t.Focus(1))
    ctx.ok(not t.frame:IsKeyboardEnabled())
    ctx.combat(false)
    assert(t.Focus(1))
    ctx.key(t.frame,"ESCAPE")
    ctx.ok(not t.frame:IsKeyboardEnabled())
    p:Hide()
end)

ct.test("UX06 filter, expand, jump, escape, hide and reuse",function(ctx)
    local lib,p=fixture()
    local expanded,jumped=false,nil
    local t=assert(lib.NewTracker(p,{rowHeight=20,items=function()
        local rows={{id="travel",title="Travel"},{id="sales",title="Sales",secondary={title="+"}}}
        if expanded then rows[3]={id="review",title="Sales review"} end
        return rows
    end,secondary=function(id) expanded=id=="sales" end,select=function(id) jumped=id end}))
    assert(t.Refresh(200,130))
    ctx.type(t.search,"sal")
    ctx.eq(#t.filtered,1)
    ctx.ok(not t.Focus(1))
    ctx.click(t.rows[1].secondary)
    assert(t.Refresh(200,130))
    ctx.eq(#t.filtered,2)
    ctx.click(t.rows[2])
    ctx.eq(jumped,"review")
    escapeSearch(ctx,t.search)
    ctx.eq(t.query,"")
    ctx.eq(#t.filtered,3)
    assert(t.Focus(3))
    ctx.key(t.frame,"ESCAPE")
    ctx.ok(not t.frame:IsKeyboardEnabled())
    t.frame:Hide()
    t.frame:Show()
    ctx.ok(not t.frame:IsKeyboardEnabled())
    ctx.eq(t.selected,"review")
    p:Hide()
end)

ct.test("#87 collection inspector Escape then combat reopen",function(ctx)
    local lib,p=fixture()
    local browser=assert(lib.NewCollectionBrowser(p,{
        groups=function() return {{id="ore",title="Ore",items={{id="tin",title="Tin"}}}} end,
        detail=function() return {description="Tin"} end}))
    browser.Layout(340,210)
    assert(browser.Select("ore","tin"))
    assert(browser.Inspect())
    local f=browser.inspector.frame
    ctx.key(f,"ESCAPE")
    ctx.ok(not f:IsShown())
    ctx.combat(true)
    assert(browser.Inspect())
    local keys=movement(ctx,f)
    browser.Close()
    ctx.combat(false)
    p:Hide()
    ctx.eq(keys,clear,"inspector capture")
end)

for _,name in ipairs({"standalone","settings"}) do
    ct.test("#87 "..name.." window Escape then combat reopen",function(ctx)
        local lib,p=fixture()
        local function render()return 20 end
        local w
        if name=="settings" then
            w=assert(lib.NewSettingsWindow({app="InputBaseline",title="Settings",
                pages={{id="home",title="Home",render=render}}}))
        else
            w=assert(lib.NewWindow({title="Report",render=render}))
        end
        w.Open()
        ctx.key(w.frame,"ESCAPE")
        ctx.ok(not w.frame:IsVisible())
        ctx.combat(true)
        w.Open()
        local keys=movement(ctx,w.frame)
        w.Close()
        ctx.combat(false)
        p:Hide()
        ctx.eq(keys,clear,"window capture")
    end)
end

local choices={{id="one",title="One"},{id="two",title="Two"}}
for _,name in ipairs({"escape before combat","combat while open"}) do
    ct.test("#87 menu "..name.." then mouse reopen",function(ctx)
        local lib,p=fixture()
        local menu=lib.NewActionMenu(p)
        local f=menu.frame
        local hits=0
        local function open() return menu.Open(p,choices,function() hits=hits+1 end) end
        assert(open())
        ctx.key(f,name=="escape before combat" and "ESCAPE" or "DOWN")
        ctx.eq(f:GetPropagateKeyboardInput(),false)
        ctx.combat(true)
        ctx.ok(not f:IsVisible())
        local reopened=open()
        local keys=clear
        if reopened and f:IsVisible() and f:IsKeyboardEnabled() then keys=movement(ctx,f) end
        menu.Close()
        ctx.combat(false)
        assert(open())
        ctx.key(f,"W")
        ctx.ok(not captures(f))
        ctx.key(f,"ESCAPE")
        ctx.eq(hits,0)
        p:Hide()
        ctx.eq(keys,clear,"combat menu capture")
    end)
end

for _,kind in ipairs({"segments","tabs","radio"}) do
    ct.test("#87 "..kind.." RIGHT then combat",function(ctx)
        local lib,p=fixture()
        local hits=0
        local v=assert(lib.NewControl(p,{kind=kind,choices=choices,get=function()return "one" end,
            set=function()hits=hits+1 end}))
        assert(v.Focus(1))
        ctx.key(v.frame,"RIGHT")
        ctx.eq(v.frame:GetPropagateKeyboardInput(),false)
        ctx.combat(true)
        local keys=clear
        if v.frame:IsKeyboardEnabled() then keys=movement(ctx,v.frame) end
        ctx.combat(false)
        v.Blur()
        p:Hide()
        ctx.eq(hits,0)
        ctx.eq(keys,clear,"grouped control capture")
    end)
end

ct.test("#87 confirmation Escape, reopen while locked, dismiss once",function(ctx)
    local lib,p=fixture()
    local prompt=lib.NewConfirmation(p)
    local submits,cancels=0,0
    local request={title="Reset",summary="Only this example",label="Scope",reason="Test",
        confirmTitle="Reset",confirm=function() submits=submits+1 end,
        cancel=function() cancels=cancels+1 end}
    assert(prompt.Open(request))
    ctx.key(prompt.frame,"ESCAPE")
    ctx.eq(cancels,1)
    ctx.combat(true)
    assert(prompt.Open(request))
    local keys=movement(ctx,prompt.frame)
    ctx.click(prompt.cancel)
    ctx.combat(false)
    ctx.eq(cancels,2)
    ctx.eq(submits,0)
    p:Hide()
    ctx.eq(keys,clear,"confirmation capture")
end)

ct.test("#87 focused window action releases on combat",function(ctx)
    local lib,p=fixture()
    local calls=0
    local function hit()calls=calls+1 end
    local w=assert(lib.NewWindow({title="Actions",render=function()return 20 end,
        actions={{title="First",run=hit},{title="Second",run=hit}}}))
    w.Open()
    assert(w.FocusAction(1))
    ctx.key(w.frame,"RIGHT")
    ctx.eq(w.frame:GetPropagateKeyboardInput(),false)
    ctx.combat(true)
    local keys=movement(ctx,w.frame)
    ctx.combat(false)
    w.Close()
    p:Hide()
    ctx.eq(calls,0)
    ctx.eq(keys,clear,"window capture")
end)
