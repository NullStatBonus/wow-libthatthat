local ct=...
local function fixture(n)
    local p=CreateFrame("Frame",nil,UIParent)
    p:SetPoint("CENTER")
    p:SetSize(420,300)
    local rows={}
    for i=1,n do rows[i]={id=i,title="Entry "..i,price=i.."g",tip="Tip "..i} end
    return LibStub("LibThatThat-1.0"),p,rows
end

ct.test("visible row updates coalesce and die with the old binding",function(ctx)
    local lib,p,rows=fixture(120)
    local calls={}
    local t=assert(lib.NewDataTable(p,{columns={{id="price",title="Price"}},
        bind=function(_,row) calls[#calls+1]=row.id end}))
    assert(t.Render(rows,280,140))
    calls={}
    for i=5,104 do t.Invalidate(i) end
    ctx.advance(.1)
    ctx.eq(#calls,0)
    for i=1,20 do
        rows[2].price=i.."g"
        assert(t.Invalidate(2))
    end
    ctx.eq(#calls,0)
    ctx.advance(.1)
    ctx.eq(#calls,1)
    ctx.eq(calls[1],2)
    ctx.eq(t.buttons[2].cells[1]:GetText(),"20g")
    assert(t.Invalidate(2))
    assert(t.Render(rows,280,140,nil,56))
    calls={}
    ctx.advance(.1)
    ctx.eq(#calls,0)
    ctx.eq(t.buttons[2].tip,"Tip 4")
    assert(t.Invalidate(4))
    -- CheckThat 1.5 dispatches OnHide only on the frame explicitly hidden.
    t.frame:Hide()
    t.frame:Show()
    ctx.advance(.1)
    ctx.eq(#calls,0)
    assert(t.Invalidate(4))
    p:Hide()
    ctx.advance(.1)
    ctx.eq(#calls,0)
    p:Show()
    ctx.advance(.1)
    ctx.eq(#calls,0)
    ctx.eq(t.Invalidate(0/0),nil)
    p:Hide()
end)

ct.test("host sorts raw values and confirms header direction for mouse and keyboard",function(ctx)
    local lib,p,rows=fixture(2)
    local key,dir,calls,accept="price","desc",0,false
    local total={title="Total",price="3g"}
    local t
    t=assert(lib.NewDataTable(p,{columns={{id="title",title="Name"},
        {id="price",title="Price",numeric=true,sortable=true}},
        selected=function()return 1 end,
        sorted=function()return key,dir end,
        sort=function(id,direction)
            calls=calls+1
            ctx.eq(id,"price")
            ctx.eq(direction,"asc")
            if not accept then return false end
            key,dir=id,direction
            assert(t.Render(rows,340,180,total))
        end}))
    assert(t.Render({rows[2],rows[1]},340,180,total))
    ctx.eq(calls,0)
    ctx.eq(t.FocusHeader("title"),nil)
    local c=t.headerControls.price
    ctx.click(c.buttons[1])
    ctx.eq(calls,1)
    ctx.eq(dir,"desc")
    ctx.eq(t.buttons[1].cells[1]:GetText(),"Entry 2")
    accept=true
    assert(t.FocusHeader("price"))
    c.frame:GetScript("OnKeyDown")(c.frame,"ENTER")
    ctx.eq(calls,2)
    ctx.eq(dir,"asc")
    ctx.ok(t.buttons[1].mark:IsShown())
    ctx.eq(t.totals[2]:GetText(),"3g")
    dir="bad"
    ctx.eq(t.Render(rows,340,180),nil)
    p:Hide()
end)

ct.test("one thousand mixed rows reveal by key and keep an inset through reflow",function(ctx)
    local lib,p,rows=fixture(1000)
    local selected,calls,measured=nil,0,0
    local v=assert(lib.NewList(p,{
        measure=function(row,w)
            measured=measured+1
            return row.id%2==0 and 24 or w<300 and 60 or 36
        end,
        select=function(id) selected=id;calls=calls+1 end}))
    assert(v.Render(rows,240,144,7))
    ctx.eq(measured,1000)
    for _,id in ipairs({500,1000,1,500}) do assert(v.Reveal(id)) end
    ctx.eq(calls,0)
    ctx.eq(measured,1000)
    ctx.ok(#v.buttons<=6)
    ctx.click(v.buttons[1])
    local top,inset=v.Anchor()
    ctx.eq(top,selected)
    ctx.ok(inset>0)
    for _,w in ipairs({310,400,240}) do
        assert(v.Render(rows,w,144))
        local first,delta=v.Anchor()
        ctx.eq(first,top)
        ctx.eq(delta,inset)
        ctx.ok(#v.buttons<=6)
    end
    ctx.eq(calls,1)
    ctx.eq(v.Reveal("missing"),nil)
    ctx.eq(v.Render({rows[1],rows[1]},300,120),nil)
    ctx.eq(v.Anchor(),top)
    assert(v.Render({},300,120))
    ctx.eq(v.Anchor(),nil)
    ctx.eq(v.buttons[1]:IsShown(),false)
    ctx.eq(v.buttons[1].run,nil)
    p:Hide()
end)

ct.test("mixed list keeps keys across reorder, ignores stale work and rejects bad heights",function(ctx)
    local lib,p,rows=fixture(10)
    local selected,calls,fail
    local v=assert(lib.NewList(p,{
        measure=function(r)
            if fail then return 0/0 end
            return r.id==5 and 140 or 30
        end,
        bind=function() calls=calls+1 end,
        select=function(id) selected=id end}))
    calls=0
    assert(v.Render(rows,300,90,35))
    assert(v.Invalidate(5)) -- bottom five pixels visible
    ctx.eq(v.Invalidate(6),false)
    rows[5].title="A new title"
    calls=0
    ctx.advance(.1)
    ctx.eq(calls,1)
    ctx.eq(v.buttons[4].title:GetText(),"A new title")
    assert(v.Invalidate(2))
    rows[2],rows[3]=rows[3],rows[2]
    assert(v.Render(rows,300,90))
    ctx.eq(v.scroll:GetVerticalScroll(),65)
    calls=0
    ctx.advance(.1)
    ctx.eq(calls,0)
    ctx.click(v.buttons[1])
    ctx.eq(selected,2)
    fail=true
    ctx.eq(v.Render(rows,300,90),nil)
    ctx.eq(v.Anchor(),2)
    assert(v.Reveal(5))
    ctx.eq(v.scroll:GetVerticalScroll(),120)
    ctx.eq(selected,2)
    ctx.click(v.buttons[1])
    ctx.eq(selected,5)
    p:Hide()
end)

ct.test("row repaint never fires a custom hover script",function(ctx)
    local lib,p,rows=fixture(4)
    local events=0
    local v=assert(lib.NewDataTable(p,{columns={{id="title",title="Trade goods"}},
        bind=function(b) b:SetScript("OnEnter",function()events=events+1 end) end}))
    assert(v.Render(rows,240,160))
    GameTooltip:SetOwner(v.buttons[1],"ANCHOR_RIGHT")
    GameTooltip:Show()
    assert(v.Invalidate(1))
    ctx.advance(.1)
    ctx.eq(events,0)
    p:Hide()
end)

ct.test("Window review command wrapping and recycled row colors",function(ctx)
    local lib,p,rows=fixture(40)
    local commands=assert(lib.NewCommandList(p,{{"/ct <plan>","Start the selected plan."},{"/ct","Open Check That."}}))
    commands.frame:SetPoint("TOPLEFT")
    local wide=commands.Refresh(420)
    ctx.ok(commands.Refresh(240)>wide)
    ctx.eq(commands.Refresh(420),wide)
    local selected
    local t=assert(lib.NewDataTable(p,{alternating=true,columns={{id="title",title="Item"}},
        select=function(id) selected=id end}))
    t.frame:SetPoint("TOPLEFT",0,-90)
    for i=0,3 do
        assert(t.Render(rows,400,140,nil,i*28))
        local b=t.buttons[1]
        ctx.eq(b.odd,b.boundRow.id%2==1)
        ctx.click(b)
        ctx.eq(selected,b.boundRow.id)
    end
    if ctx.capture then ctx.capture("Command syntax and alternating rows") end
end)
