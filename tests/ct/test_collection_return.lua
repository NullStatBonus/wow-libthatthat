local ct=...
local function materials()
    local lib=LibStub("LibThatThat-1.0")
    local bar={id="i12360",title="Arcanite Bar"}
    local s={owner={},calls=0,items={}}
    for i=1,42 do s.items[i]={id="other"..i,title="Arcanite Bar "..i} end
    s.items[43]=bar
    local page=lib.NewCollectionPage({
        scope=function() return s.owner end,
        groups=function()
            if s.rebind then s.owner={};s.rebind=nil end
            return {
            {id="smith",title="Blacksmithing",items=s.items},
            {id="engi",title="Engineering",items={bar}},
        } end,
        detail=function(g,i)
            if s.rebindDetail then s.owner={};s.rebindDetail=nil end
            s.detail=g.id.."/"..i.id
            return {description=i.title,actions={{id="export",label="Export"}}}
        end,
        run=function() s.calls=s.calls+1 end,
    })
    local function render(body,w,v,h)
        -- Supply the scroll child's implicit native anchor for CT pointer geometry.
        if not body:GetPoint() then body:SetPoint("TOPLEFT") end
        s.drawer=s.drawer or assert(lib.NewDrawer(body,{back="Back",render=function() return 80 end}))
        v.OnLeave(s.drawer.Close,"shopping")
        return page(body,w,v,h)
    end
    local window=assert(lib.NewSettingsWindow({app="KT",title="KeepThat",native=true,
        width=940,height=690,pages={{id="home",title="Home",render=function() return 60 end},
            {id="materials",title="Materials",render=render}}}))
    assert(window.Open("materials"))
    local v=window.collection
    v.SetQuery("Arcanite Bar")
    v.SetMode("gallery")
    v.search:SetFocus()
    assert(v.Select("smith","i12360"))
    return window,v,s
end

local function escape(frame)
    frame:GetScript("OnKeyDown")(frame,"ESCAPE")
end

ct.test("Materials inspector takes pointer hits over search and view buttons, including after resize",function(ctx)
    local window,v=materials()
    local f=v.inspector.frame
    ctx.ok(f:GetEffectivelyFlattensRenderLayers() and f:IsMouseEnabled() and f:IsMouseWheelEnabled())
    for _,w in ipairs({940,520}) do
        window.frame:SetSize(w,690)
        assert(window.Refresh())
        for _,control in ipairs({v.search,v.modes.tree,v.modes.ledger,v.modes.gallery}) do
            f:ClearAllPoints()
            f:SetPoint("CENTER",control,"CENTER")
            ctx.moveCursor(control)
            local target=GetMouseFoci()[1]
            while target and target~=f do target=target:GetParent() end
            ctx.eq(target,f)
            ctx.ok(f:GetFrameLevel()>control:GetFrameLevel())
        end
    end
    escape(f)
    ctx.ok(window.frame:IsShown() and not f:IsShown() and v.search:HasFocus())
    window.Close()
end)

ct.test("Shopping lists Back returns to the same inspected path, then Escape restores filtered search",function(ctx)
    local window,v,s=materials()
    local inspector,offset=v.inspector.frame,v.scroll:GetVerticalScroll()
    ctx.ok(offset>0)
    local resume=v.Suspend()
    ctx.ok(not inspector:IsShown() and not v.search:HasFocus())
    assert(s.drawer.Open("lists","Shopping lists",window.Guard(resume)))
    escape(window.frame)
    ctx.ok(window.frame:IsShown() and s.drawer.frame:IsVisible())
    s.detail=nil
    ctx.click(s.drawer.back)
    ctx.ok(inspector:IsVisible() and not v.search:HasFocus())
    ctx.eq(s.detail,"smith/i12360")
    escape(inspector)
    resume()
    ctx.ok(not inspector:IsShown() and v.search:HasFocus())
    ctx.eq(v.query,"Arcanite Bar")
    ctx.eq(v.mode,"gallery")
    ctx.eq(v.selected[1],"smith")
    ctx.eq(v.selected[2],"i12360")
    ctx.eq(v.scroll:GetVerticalScroll(),offset)
    ctx.eq(s.calls,0)
    window.Close()
end)

ct.test("Shopping lists reflow keeps inspection, but typing in chat supersedes search focus",function(ctx)
    local window,v,s=materials()
    local resume=v.Suspend()
    assert(s.drawer.Open("lists","Shopping lists",window.Guard(function()
        assert(window.Refresh())
        resume()
    end)))
    window.frame:SetSize(460,460)
    ctx.ok(not v.Inspect())
    local chat=CreateFrame("EditBox",nil,UIParent)
    chat:SetFocus()
    escape(s.drawer.frame)
    ctx.ok(v.inspector.frame:IsVisible() and chat:HasFocus())
    escape(v.inspector.frame)
    ctx.ok(chat:HasFocus() and not v.search:HasFocus())
    ctx.eq(s.calls,0)
    chat:Hide()
    window.Close()
end)

ct.test("Drawer Escape does not substitute a different profession or steal typing",function(ctx)
    local window,v,s=materials()
    assert(s.drawer.Open("lists","Shopping lists",v.Suspend()))
    s.items[43]=nil
    escape(s.drawer.frame)
    ctx.ok(not v.inspector.frame:IsShown() and v.search:HasFocus())
    ctx.eq(v.selected,nil)
    ctx.eq(v.query,"Arcanite Bar")
    local resume=v.Suspend()
    ctx.ok(not v.search:HasFocus())
    local chat=CreateFrame("EditBox",nil,UIParent)
    chat:SetFocus()
    resume()
    ctx.ok(chat:HasFocus() and not v.search:HasFocus())
    chat:Hide()
    ctx.eq(s.calls,0)
    window.Close()
end)

ct.test("Owner change and hidden page invalidate pending collection return",function(ctx)
    local window,v,s=materials()
    local resume=v.Suspend()
    s.owner={}
    resume()
    ctx.ok(not v.inspector.frame:IsShown() and not v.search:HasFocus())
    assert(v.Inspect())
    resume=v.Suspend()
    assert(s.drawer.Open("lists","Shopping lists",window.Guard(resume)))
    assert(window.Open("home"))
    assert(window.Open("materials"))
    resume()
    ctx.ok(not s.drawer.frame:IsShown() and not v.inspector.frame:IsShown())
    ctx.eq(s.calls,0)
    window.Close()
end)

ct.test("Owner change during return and typing during compact Back invalidate refocus",function(ctx)
    local window,v,s=materials()
    assert(s.drawer.Open("lists","Shopping lists",window.Guard(v.Suspend())))
    s.rebindDetail=true
    escape(s.drawer.frame)
    ctx.ok(not v.inspector.frame:IsVisible() and not v.search:HasFocus())
    assert(v.Inspect())
    assert(s.drawer.Open("lists","Shopping lists",window.Guard(v.Suspend())))
    s.rebind=true
    escape(s.drawer.frame)
    ctx.ok(not v.inspector.frame:IsVisible() and not v.search:HasFocus())
    v.SetMode("tree")
    v.Layout(360,400)
    v.search:SetFocus()
    assert(v.Select("smith","i12360"))
    ctx.ok(not v.search:HasFocus())
    assert(s.drawer.Open("lists","Shopping lists",window.Guard(v.Suspend())))
    local chat=CreateFrame("EditBox",nil,UIParent)
    chat:SetFocus()
    escape(s.drawer.frame)
    v.Back()
    ctx.ok(chat:HasFocus() and not v.search:HasFocus())
    chat:Hide()
    window.Close()
end)
