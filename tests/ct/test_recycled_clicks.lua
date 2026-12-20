local ct=...
local function press(b)
    local down=b:GetScript("OnMouseDown")
    if down then down(b,"LeftButton") end
end
local function items()
    return {{id="a",title="Alpha",expand={title="Expand A",expanded=false},secondary={title="More A"}},
            {id="b",title="Beta",expand={title="Expand B",expanded=false},secondary={title="More B"}}}
end
for _,part in ipairs({"primary","secondary","expand"}) do
    ct.test("held tracker "..part.." cannot run for a different item after reordering",function(ctx)
        local rows=items()
        local called
        local function act(id)called=id end
        local t=assert(LibStub("LibThatThat-1.0").NewTracker(UIParent,{search=false,rowHeight=20,
            items=function()return rows end,select=act,secondary=act,expand=act}))
        assert(t.Refresh(380,280))
        local b=assert(t.Anchor("a",part))
        press(b)
        rows[1],rows[2]=rows[2],rows[1]
        assert(t.Refresh())
        ctx.eq(t.Anchor("b",part),b)
        b:Click()
        ctx.eq(called,nil)
    end)
end
ct.test("held menu action cannot run a different operation on replacement",function(ctx)
    local rows=items()
    local called
    local function act(id)called=id end
    local m=assert(LibStub("LibThatThat-1.0").NewActionMenu(UIParent))
    assert(m.Open(UIParent,rows,act))
    local b=m.buttons[1]
    press(b)
    m.Close()
    rows[1],rows[2]=rows[2],rows[1]
    assert(m.Open(UIParent,rows,act))
    b:Click()
    ctx.eq(called,nil)
end)
ct.test("held list row cannot run for a different item on reordering",function(ctx)
    local rows=items()
    local called
    local function act(id)called=id end
    local m=assert(LibStub("LibThatThat-1.0").NewList(UIParent,{select=act}))
    assert(m.Render(rows,380,280))
    local b=m.buttons[1]
    press(b)
    rows[1],rows[2]=rows[2],rows[1]
    assert(m.Render(rows,380,280))
    b:Click()
    ctx.eq(called,nil)
end)
