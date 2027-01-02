-- #140: a mark stays while it is right, and comes back with a bag.
local ct=...
local function library() return LibStub("LibThatThat-1.0") end
local function slot(parent)
    local button=CreateFrame("Button",nil,parent or UIParent)
    button:SetSize(36,36);button:SetPoint("CENTER")
    local icon=button:CreateTexture(nil,"BORDER")
    icon:SetTexture(134459);icon:SetAllPoints()
    return button,icon
end
-- The tint color that the button shows now, or nil.
local function tint(button,icon)
    for _,r in ipairs({button:GetRegions()}) do
        if r~=icon and r:GetObjectType()=="Texture" and r:IsShown() then return ("%.1f"):format((r:GetVertexColor())) end
    end
end
local function shown(button,icon) return tint(button,icon)~=nil end
local function mark(r,more)
    local o={color={r or 1,0,0},opacity=1}
    for k,v in pairs(more or {}) do o[k]=v end
    return o
end

ct.test("item marks/a refused update keeps the mark that is still right",function(ctx)
    local lib=library()
    local button,icon=slot()
    button.IsProtected=function() return true end
    local v=assert(lib.NewIconOverlay(icon,{parent=button}))
    assert(v.Update(mark(1,{badge="A"})))
    ctx.combat(true)
    local ok,why=v.Update(mark(1,{badge="A"}))
    ctx.eq(ok,nil);ctx.eq(why,"combat")
    ctx.ok(shown(button,icon),"the mark disappeared")
    ctx.eq(v.description,"A");ctx.eq(v.drawn,true)
    -- The button now has an item with another mark. The old one would be wrong.
    ctx.eq(select(2,v.Update(mark(1,{badge="B"}))),"combat")
    ctx.ok(not shown(button,icon),"a reused button shows the old mark")
    ctx.eq(v.description,nil);ctx.eq(v.drawn,false)
    ctx.combat(false)
    assert(v.Update(mark()))
    ctx.combat(true)
    icon:SetTexture(nil)
    ctx.eq(select(2,v.Update(mark())),"combat")
    ctx.ok(not shown(button,icon),"an empty slot shows the old mark")
    ctx.combat(false)
end)

ct.test("item marks/a reopened bag draws the current marks again",function(ctx)
    local lib=library()
    local bag=CreateFrame("Frame",nil,UIParent)
    local items,buttons={},{}
    for i=1,3 do
        local button,icon=slot(bag)
        local v=assert(lib.NewIconOverlay(icon,{parent=button,redraw=function(target)
            ctx.eq(target,icon)
            return items[i]
        end}))
        items[i]=mark(1)
        assert(v.Update(items[i]))
        buttons[i]={button,icon,v}
    end
    bag:Hide()
    for _,b in ipairs(buttons) do ctx.ok(not shown(b[1],b[2])) end
    items[2],items[3]=mark(.5),nil -- the slots changed while the bag was closed
    bag:Show()
    ctx.ok(shown(buttons[1][1],buttons[1][2]),"the mark did not come back")
    ctx.eq(buttons[1][3].drawn,true)
    ctx.ok(shown(buttons[2][1],buttons[2][2]))
    ctx.ok(not shown(buttons[3][1],buttons[3][2]),"a reused button shows the old mark")
    -- A released mark never comes back.
    buttons[1][3].Release()
    bag:Hide();bag:Show()
    ctx.ok(not shown(buttons[1][1],buttons[1][2]))
end)

ct.test("item marks/a bag that opens in combat gets its marks after combat",function(ctx)
    local lib=library()
    local button,icon=slot()
    button.IsProtected=function() return true end
    local item=mark(1)
    local v=assert(lib.NewIconOverlay(icon,{parent=button,redraw=function() return item end}))
    assert(v.Update(item))
    button:Hide()
    ctx.combat(true)
    button:Show()
    ctx.ok(not shown(button,icon))
    ctx.combat(false)
    ctx.ok(shown(button,icon),"the mark did not come back after combat")
    -- What the slot holds after combat counts, not what it held before.
    ctx.combat(true)
    v.Update(mark(.5))
    item=nil
    ctx.combat(false)
    ctx.ok(not shown(button,icon),"an old mark came back")
end)

ct.test("item marks/a late picture is reported and the return value stays",function(ctx)
    local lib=library()
    local button,icon=slot()
    icon:SetTexture(nil)
    local v=assert(lib.NewIconOverlay(icon,{parent=button}))
    ctx.eq(v.drawn,false)
    ctx.eq(select("#",v.Update(mark())),1)
    ctx.eq(v.drawn,false)
    icon:SetTexture(134459)
    ctx.eq(v.Update(mark()),true);ctx.eq(v.drawn,true)
    ctx.eq(v.Update(mark(1,{opacity=0})),true);ctx.eq(v.drawn,false)
    v.Update(mark());v.Clear();ctx.eq(v.drawn,false)
end)

ct.test("item marks/a failing redraw leaves no mark and does not stop the others",function(ctx)
    local lib=library()
    local button,icon=slot()
    local broken=false
    local a=assert(lib.NewIconOverlay(icon,{parent=button,redraw=function()
        if broken then error("host failed",0) end
        return mark()
    end}))
    local b=assert(lib.NewIconOverlay(icon,{parent=button,redraw=function() return mark(.5) end}))
    assert(a.Update(mark()));assert(b.Update(mark(.5)))
    button:Hide()
    broken=true
    pcall(button.Show,button)
    ctx.eq(a.drawn,false);ctx.eq(b.drawn,true)
end)

ct.test("item marks/without redraw a mark still waits for the addon",function(ctx)
    local lib=library()
    local button,icon=slot()
    local v=assert(lib.NewIconOverlay(icon,{parent=button}))
    assert(v.Update(mark()))
    button:Hide();button:Show()
    ctx.ok(not shown(button,icon))
end)

ct.test("item marks/a refused update with the defaults written out keeps the mark",function(ctx)
    local lib=library()
    local button,icon=slot()
    button.IsProtected=function() return true end
    local v=assert(lib.NewIconOverlay(icon,{parent=button}))
    local full={tint=true,blend="BLEND",border=false,corner=false,badge=false}
    for _,pair in ipairs({{{},full},{full,{}},{{badge="A"},{badge="A",description="A"}},{{border=true},{border=1}}}) do
        assert(v.Update(mark(1,pair[1])))
        ctx.combat(true)
        ctx.eq(select(2,v.Update(mark(1,pair[2]))),"combat")
        ctx.ok(shown(button,icon),"the same mark disappeared");ctx.eq(v.drawn,true)
        ctx.combat(false)
    end
    for _,other in ipairs({{blend="ADD"},{tint=false},{corner=true},{badge="B"}}) do
        assert(v.Update(mark()));ctx.combat(true);v.Update(mark(1,other))
        ctx.ok(not shown(button,icon),"a wrong mark stays");ctx.combat(false)
    end
end)

ct.test("item marks/drawn says whether anything shows",function(ctx)
    local button,icon=slot()
    local v=assert(library().NewIconOverlay(icon,{parent=button}))
    ctx.eq(v.Update(mark(1,{tint=false})),true);ctx.eq(v.drawn,false,"nothing shows")
    for _,name in ipairs({"border","corner","badge"}) do
        v.Update(mark(1,{tint=false,[name]=name=="badge" and "1" or true}));ctx.eq(v.drawn,true,name)
    end
end)
