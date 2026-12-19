local ct=...
local function library() return LibStub("LibThatThat-1.0") end
local function key(view,name) view.frame:GetScript("OnKeyDown")(view.frame,name) end
local function ring(b) return b.focusRing and b.focusRing[1]:IsShown() or false end

ct.test("keyboard focus leaves selection intact and expires on disable or hide",function(ctx)
    local lib,calls=library(),0
    local c=assert(lib.NewControl(UIParent,{kind="tabs",width=300,
        choices={{id="1",title="One"},{id="2",title="Two"}},
        get=function()return "1" end,set=function() calls=calls+1 end}))
    assert(c.Focus(2))
    ctx.ok(ring(c.buttons[2]) and c.buttons[1].mark:IsShown())
    c.frame:Hide()
    ctx.eq(ring(c.buttons[2]),false)
    c.frame:Show()
    key(c,"ENTER")
    ctx.eq(calls,0)
end)

ct.test("blocked commands retain readable ink and their reason without dimming",function(ctx)
    local calls=0
    local c=assert(library().NewControl(UIParent,{kind="button",buttonStyle="gold",
        title="Copy",run=function()calls=calls+1 end}))
    local b=c.buttons[1]
    assert(c.Focus())
    c.SetDisabled("Nothing to copy")
    ctx.eq(b:GetAlpha(),1)
    ctx.eq(b.reason,"Nothing to copy")
    ctx.eq(ring(b),false)
    ctx.ok(select(1,b.title:GetTextColor())>.65)
    b:Click()
    ctx.eq(calls,0)
    c.SetDisabled(nil)
    ctx.ok(select(1,b.title:GetTextColor())<.25)
    b:Click()
    ctx.eq(calls,1)
end)

ct.test("status colors keep the localized word and separate information from warning",function(ctx)
    local status=library().NewStatus(UIParent)
    local bar=status.frame:GetRegions()
    local rgb
    bar.SetColorTexture=function(_,r,g,b) rgb={r,g,b} end
    for kind,expected in pairs({info={122,203,255},warning={255,152,62},error={255,120,137},success={130,229,172}}) do
        assert(status.Render(300,kind,"Hinweis","Text"))
        ctx.eq(status.message:GetText(),"Hinweis · Text")
        for i=1,3 do ctx.eq(math.floor(rgb[i]*255+.5),expected[i]) end
    end
end)

ct.test("only one explicit primary and only deliberate foreground activation",function(ctx)
    local lib,hits,blocked=library(),0,false
    local function run() hits=hits+1 end
    local o={title="Report",width=340,height=300,render=function()return 200 end,
        actions={{title="Reset",run=run},{title="Skip",disabled=function()return "No" end,run=run},
            {title="Review",primary=true,run=run,disabled=function()return blocked end}}}
    local v=assert(lib.NewWindow(o))
    v.Open()
    local b=v.buttons[3]
    ctx.eq(b.buttonStyle,"gold")
    ctx.eq(v.buttons[1].buttonStyle,"steel")
    key(v,"ENTER")
    ctx.eq(hits,0)
    ctx.eq(v.FocusAction(2),nil)
    assert(v.FocusAction(1))
    key(v,"RIGHT")
    ctx.ok(ring(b) and b.primary:IsShown())
    key(v,"SPACE")
    key(v,"ENTER")
    ctx.eq(hits,1)
    assert(v.FocusAction(3))
    blocked=true
    v.Refresh()
    ctx.eq(ring(b) or b.primary:IsShown(),false)
    key(v,"ENTER")
    blocked=false
    v.Refresh()
    assert(v.FocusAction(3))
    o.buttonStyle="gold"
    local other=assert(lib.NewWindow(o))
    other.Open()
    ctx.eq(v.FocusAction(3),nil)
    ctx.ok(other.buttons[3].primary:IsShown() and not other.buttons[1].primary)
    other.Close()
    key(v,"ENTER")
    ctx.eq(hits,1)
    assert(v.FocusAction(3))
    key(v,"ESCAPE")
    ctx.ok(v.frame:IsVisible() and not ring(b))
    key(v,"ESCAPE")
    ctx.eq(v.frame:IsShown(),false)
    for _,bad in ipairs({true,"yes",1}) do
        o.actions[1].primary=bad
        local invalid,reason=lib.NewWindow(o)
        ctx.eq(invalid,nil)
        ctx.eq(reason,"primary")
    end
end)

ct.test("typing, a menu, combat and a prompt cannot approve a footer command",function(ctx)
    local lib,hits=library(),0
    local function run() hits=hits+1 end
    local v=assert(lib.NewWindow({title="Items",render=function()return 50 end,
        actions={{title="Review",run=run,primary=true}}}))
    local b=v.buttons[1]
    v.Open()
    local input=CreateFrame("EditBox",nil,v.body)
    input:SetAutoFocus(false)
    assert(v.FocusAction(1))
    input:SetFocus()
    key(v,"ENTER")
    ctx.eq(v.FocusAction(1),nil)
    input:ClearFocus()
    ctx.eq(ring(b),false)
    ctx.combat(true)
    ctx.eq(v.FocusAction(1),nil)
    key(v,"ENTER")
    ctx.combat(false)
    assert(v.FocusAction(1))
    local menu=lib.NewActionMenu(v.body)
    assert(menu.Open(b,{{id="copy",title="Copy"}},run))
    ctx.ok(ring(menu.buttons[1]) and not ring(b))
    key(v,"ENTER")
    key(menu,"ESCAPE")
    ctx.eq(ring(menu.buttons[1]),false)
    assert(v.FocusAction(1))
    local d=lib.NewConfirmation(v.frame)
    assert(d.Open({title="Clear?",label="Warning",reason="All items",summary="Inventory",confirmTitle="Clear",confirm=run}))
    ctx.ok(ring(d.cancel) and not ring(d.confirm) and not ring(b))
    ctx.eq(v.FocusAction(1),nil)
    key(d,"ENTER")
    key(v,"ENTER")
    key(d,"ESCAPE")
    key(v,"ENTER")
    ctx.eq(hits,0)
    assert(v.FocusAction(1))
    b:Hide()
    b:Show()
    key(v,"SPACE")
    ctx.eq(hits,0)
    v.Close()
end)

ct.test("long labels reserve a wider column in a short translated footer",function(ctx)
    local actions={}
    for i,title in ipairs({"Zurück","Aktualisieren","Wiederherstellen"}) do
        actions[i]={title=title,run=function() end}
    end
    local v=assert(library().NewWindow({title="Protokoll",width=340,height=270,actions=actions,
        render=function() return 800 end}))
    v.Open()
    ctx.ok(v.buttons[3]:GetWidth()>130 and v.scroll:GetHeight()>20)
    ctx.ok(v.buttons[1]:GetTop()<=v.scroll:GetBottom())
    v.Close()
end)

ct.test("drawer and prompt receive input ahead of a menu or footer",function(ctx)
    local lib,hits=library(),0
    local function run() hits=hits+1 end
    local v=assert(lib.NewWindow({title="Report",render=function()return 80 end,
        actions={{title="Review",run=run}}}))
    v.Open()
    assert(v.FocusAction(1))
    local drawer=assert(lib.NewDrawer(v.frame,{back="Back",render=function()return 80 end}))
    assert(drawer.Open(1,"Details"))
    ctx.eq(v.FocusAction(1),nil)
    key(v,"ENTER")
    key(drawer,"ESCAPE")
    key(v,"ENTER")
    ctx.eq(hits,0)
    local menu=lib.NewActionMenu(v.body)
    assert(menu.Open(v.buttons[1],{{id="copy",title="Copy"}},run))
    local confirm=lib.NewConfirmation(v.frame)
    assert(confirm.Open({title="Clear?",label="Warning",reason="All",summary="Items",confirmTitle="Clear",confirm=run}))
    key(menu,"ENTER")
    ctx.eq(hits,0)
    key(confirm,"ESCAPE")
    menu.Close()
    v.Close()
end)

ct.test("combat releases deliberate navigation and stale activation",function(ctx)
    local hits,propagate=0,true
    local function run() hits=hits+1 end
    local v=assert(library().NewWindow({title="Report",render=function()return 80 end,
        actions={{title="Review",run=run},{title="Refresh",run=run}}}))
    local original=v.frame.SetPropagateKeyboardInput
    v.frame.SetPropagateKeyboardInput=function(self,on) propagate=on;original(self,on) end
    v.Open()
    assert(v.FocusAction(1))
    key(v,"RIGHT")
    ctx.eq(propagate,false)
    ctx.combat(true)
    key(v,"ENTER")
    ctx.eq(propagate,true)
    ctx.eq(ring(v.buttons[2]),false)
    ctx.combat(false)
    key(v,"ENTER")
    ctx.eq(hits,0)
    v.Close()
end)

ct.test("one long label leaves room for the filtered log and status",function(ctx)
    local actions={}
    for i,title in ipairs({"Refresh","Select all","Clear","Support summary","Diagnoseinformationenexport"}) do
        actions[i]={title=title,run=function()end}
    end
    local v=assert(library().NewWindow({title="Log",width=340,height=270,actions=actions,
        status=function()return "Vendors only" end,render=function()return 900 end}))
    v.Open()
    ctx.ok(v.scroll:GetHeight()>25 and v.scroll:GetBottom()>=v.buttons[1]:GetTop())
    local b=v.buttons[5]
    ctx.ok(b:GetWidth()>=b.title:GetStringWidth()+22)
    v.Close()
end)

ct.test("five long commands retain a scrollable body on the shortest report",function(ctx)
    local actions={}
    for i=1,5 do actions[i]={title="Diagnoseinformationenexport "..i,run=function()end} end
    local v=assert(library().NewWindow({title="Log",width=340,height=270,actions=actions,
        status=function()return "Status" end,render=function()return 900 end}))
    v.Open()
    ctx.ok(v.scroll:GetHeight()>25 and v.scroll:GetBottom()>=v.buttons[1]:GetTop())
    for _,b in ipairs(v.buttons) do ctx.ok(b:GetHeight()>=24 and b.title:GetStringHeight()<=b:GetHeight()) end
    v.Close()
end)
