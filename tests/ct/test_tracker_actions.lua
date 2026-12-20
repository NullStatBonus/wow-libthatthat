local ct=...
local function tracker(o)
    return LibStub("LibThatThat-1.0").NewTracker(UIParent,o)
end

local function categories(n)
    local rows={}
    for i=1,n do
        rows[i]={id="c"..i,title="Bag "..i,trailing="2 / 4",
            expand={title="Expand Bag "..i,expanded=false},secondary={title="...",tip="More for Bag "..i}}
    end
    return rows
end

ct.test("UX06 split actions keep current step, labels and independent eligibility in all three styles",function(ctx)
    for _,icon in ipairs({false,"box","chevron","folder"}) do
        local rows,log=categories(14),{}
        local function record(action)
            return function(id) log[#log+1]=action..id end
        end
        rows[2].disabledReason="Jump locked"
        rows[3].expand.disabledReason="No steps"
        rows[4].secondary.disabledReason="No actions"
        local v=assert(tracker({rowHeight=20,search=false,items=function()return rows end,
            expandIcon=icon or nil,expand=record("+"),select=record(">"),secondary=record("?")}))
        assert(v.Refresh(380,280))
        local first=v.rows[1]
        local side=assert(v.Anchor("c1","expand"))
        ctx.eq(side.emphasis,"secondary")
        ctx.eq(first.secondary.emphasis,"secondary")
        ctx.eq(side:GetWidth(),26)
        ctx.eq(side:GetHeight(),20)
        ctx.eq(first:GetWidth()+54,v.scroll:GetWidth())
        ctx.eq(first.secondary:GetWidth(),26)
        ctx.eq(side.tip,"Expand Bag 1")
        ctx.eq(first.secondary.tip,"More for Bag 1")
        first:Click()
        v.rows[2]:Click()
        v.rows[2].expand:Click()
        v.rows[3].expand:Click()
        v.rows[4].secondary:Click()
        local blocked,why,name=v.Focus(3,"expand")
        ctx.eq(blocked,nil);ctx.eq(why,"No steps");ctx.eq(name,"Expand Bag 3")
        blocked,why,name=v.Focus(4,"secondary")
        ctx.eq(blocked,nil);ctx.eq(why,"No actions");ctx.eq(name,"More for Bag 4")
        ctx.eq(v.frame:GetScript("OnKeyDown"),nil)
        ctx.eq(v.Focus(1,"missing"),nil)
        local ok,label=v.Focus(1,"expand")
        ctx.ok(ok);ctx.eq(label,"Expand Bag 1")
        v.frame:GetScript("OnKeyDown")(v.frame,"SPACE")
        assert(v.Focus(14,true))
        v.frame:GetScript("OnKeyDown")(v.frame,"ENTER")
        ctx.eq(v.frame:GetScript("OnKeyDown"),nil)
        ctx.eq(table.concat(log),">c1+c2+c1?c14")
        ctx.eq(v.selected,"c1")
        rows[1].expand={title="Collapse Bag 1",expanded=true}
        rows[6].title=string.rep("Very long equipment comparison ",5)
        assert(v.Refresh())
        ctx.eq(side.tip,"Collapse Bag 1")
        ctx.ok(v.rows[6]:GetHeight()>20)
        ctx.eq(v.rows[6].tip,rows[6].title)
        ctx.eq(v.Anchor("c14","secondary"),nil)
        ctx.eq(v.Focus(14,true),nil)
        rows={{id="other",title="New plan"}}
        assert(v.Refresh())
        ctx.eq(v.Anchor("c1","expand"),nil)
        ctx.ok(not side:IsShown())
        side:Click()
        ctx.eq(#log,4)
        v.frame:Hide()
    end
end)

ct.test("tracker validates optional actions before installing them",function(ctx)
    local o={items=function()return {} end,expandIcon="star"}
    ctx.eq(tracker(o),nil)
    o.expandIcon=nil
    o.expand=true
    ctx.eq(tracker(o),nil)
    o.expand=function()end
    local rows=categories(1)
    o.items=function()return rows end
    local v=assert(tracker(o))
    rows[1].expand.title=""
    ctx.eq(v.Refresh(300,150),nil)
    rows[1].expand.title="Open"
    rows[1].expand.expanded="yes"
    ctx.eq(v.Refresh(300,150),nil)
    v.frame:Hide()
end)

ct.test("UX05 HUD fits at full width, caps overflow and invalidates anchors before reuse",function(ctx)
    local items=categories(2)
    local menu=LibStub("LibThatThat-1.0").NewActionMenu(UIParent)
    local picked=0
    local v
    v=assert(tracker({rowHeight=20,fit=true,search=false,items=function()return items end,
        secondary=function(id)
            local anchor=assert(v.Anchor(id,"secondary",menu.Close))
            assert(menu.Open(anchor,{{id="go",title="Choose"}},function()picked=picked+1 end))
        end}))
    local ok,h=v.Refresh(200,90)
    ctx.ok(ok);ctx.eq(h,40)
    ctx.eq(v.frame:GetHeight(),40)
    ctx.eq(v.scroll:GetWidth(),200)
    ctx.eq(v.scroll:GetVerticalScrollRange(),0)
    local bar=v.scroll.ScrollBar
    bar:Hide()
    bar:Show() -- delayed template range update
    ctx.ok(not bar:IsShown())
    ctx.ok(not v.scroll:IsMouseWheelEnabled())
    ctx.eq(v.frame:GetScript("OnKeyDown"),nil)
    v.rows[1].secondary:Click()
    ctx.ok(menu.frame:IsShown())
    items=categories(19)
    assert(v.Refresh())
    ctx.ok(not menu.frame:IsShown())
    menu.buttons[1]:Click()
    ctx.eq(picked,0)
    ctx.eq(v.frame:GetHeight(),90)
    ctx.eq(v.scroll:GetWidth(),172)
    ctx.ok(bar:IsShown() and v.scroll:IsMouseWheelEnabled())
    items=categories(1)
    items[1].title=string.rep("Other vendor ",3)
    ok,h=v.Refresh()
    ctx.ok(ok and h>20 and h<=90)
    ctx.eq(v.scroll:GetWidth(),200)
    bar:Show()
    ctx.ok(not bar:IsShown() and not v.scroll:IsMouseWheelEnabled())
    v.frame:Hide()
end)

ct.test("UX05 a fitted pager keeps its explicit wheel action without a scrollbar",function(ctx)
    local direction
    local v=assert(tracker({fit=true,search=false,items=function()return categories(1) end,
        page=function(d)direction=d;return true end}))
    assert(v.Refresh(260,120))
    ctx.ok(v.scroll:IsMouseWheelEnabled())
    v.scroll:GetScript("OnMouseWheel")(v.scroll,-1)
    ctx.eq(direction,1)
    v.scroll.ScrollBar:Show()
    ctx.ok(not v.scroll.ScrollBar:IsShown())
    v.frame:Hide()
end)

ct.test("UX05 picker resets pending filters and selection without taking chat focus",function(ctx)
    local rows,events=categories(18),{}
    local v=assert(tracker({rowHeight=20,searchDelay=.1,items=function()return rows end,
        onQuery=function(q,id) events[#events+1]=q..(id or "-") end}))
    assert(v.Refresh(280,120))
    v.rows[1]:Click()
    assert(v.FocusSearch())
    v.search:SetText("Bag 1")
    v.search:GetScript("OnTextChanged")(v.search,true)
    v.search:SetText("Bag 2")
    v.search:GetScript("OnTextChanged")(v.search,true)
    ctx.advance(.2)
    ctx.eq(events[1],"Bag 2-")
    ctx.eq(v.selected,"c1")
    ctx.ok(v.search:HasFocus())
    v.search:SetText("stale")
    v.search:GetScript("OnTextChanged")(v.search,true)
    v.Reset()
    ctx.eq(v.search:GetText(),"")
    ctx.eq(v.selected,nil)
    ctx.eq(v.current,nil)
    ctx.ok(not v.search:HasFocus())
    ctx.eq(#v.filtered,18)
    local edit=CreateFrame("EditBox",nil,UIParent)
    edit:SetAutoFocus(false);edit:SetFontObject("ChatFontNormal");edit:SetFocus()
    ctx.ok(not v.FocusSearch())
    assert(v.Refresh())
    ctx.advance(.2)
    ctx.eq(#events,1)
    ctx.ok(edit:HasFocus())
    ctx.eq(v.frame:GetScript("OnKeyDown"),nil)
    edit:ClearFocus();edit:Hide();v.frame:Hide()
end)

ct.test("UX06 page at the edge, recycle the row and let a declined wheel reach an outer list",function(ctx)
    local rows=categories(30)
    local pages=0
    local outer=assert(tracker({items=function()return rows end,search=false,rowHeight=20}))
    assert(outer.Refresh(380,250))
    local v=assert(LibStub("LibThatThat-1.0").NewTracker(outer.scroll:GetScrollChild(),{
        items=function()return rows end,search=false,rowHeight=20,
        page=function(delta) pages=pages+delta;return pages==1 end,
        expand=function(id)ctx.eq(id,"c2")end}))
    assert(v.Refresh(250,80))
    local s=v.scroll
    local wheel=s:GetScript("OnMouseWheel")
    ctx.eq(v.rows[1].expand:GetScript("OnMouseWheel"),nil)
    wheel(s,-1)
    ctx.eq(pages,0)
    assert(v.Anchor("c2","expand")):Click()
    s:SetVerticalScroll(s:GetVerticalScrollRange())
    wheel(s,-1)
    ctx.eq(pages,1)
    ctx.eq(outer.scroll:GetVerticalScroll(),0)
    wheel(s,-1)
    ctx.eq(outer.scroll:GetVerticalScroll(),32)
    assert(v.Refresh(nil,nil,true))
    ctx.eq(s:GetVerticalScroll(),0)
    wheel(s,1)
    ctx.eq(pages,1)
    outer.frame:Hide()
end)

ct.test("a rejected rebind retires pending search, keyboard, menu and mouse actions",function(ctx)
    local menu=LibStub("LibThatThat-1.0").NewActionMenu(UIParent)
    local rows=categories(3)
    local function stale() error("old request") end
    local v=assert(tracker({items=function()return rows end,expand=stale,secondary=stale,
        select=stale,onQuery=stale,searchDelay=.1}))
    assert(v.Refresh(380,220))
    local side=assert(v.Anchor("c1","expand"))
    assert(v.Focus(1,"expand"))
    local key=v.frame:GetScript("OnKeyDown")
    rows[1].expand.expanded="no"
    ctx.ok(not v.Refresh())
    key(v.frame,"ENTER")
    side:Click()
    ctx.ok(not side:IsVisible() and not v.frame:IsKeyboardEnabled())
    rows=categories(2)
    assert(v.Refresh())
    v.search:SetText("Bag")
    v.search:GetScript("OnTextChanged")(v.search,true)
    assert(menu.Open(v.Anchor("c2","secondary",menu.Close),{{id="a",title="More"}},stale))
    ctx.ok(not v.Refresh(100,100))
    ctx.advance(.2)
    ctx.ok(not menu.frame:IsVisible())
    ctx.eq(v.Anchor("c1"),nil)
    v.frame:Hide()
end)
