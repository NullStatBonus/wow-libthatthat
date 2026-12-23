local ct=...
local function fixture()
    local p=CreateFrame("Frame",nil,UIParent)
    p:SetSize(540,390)
    p:SetPoint("CENTER")
    return LibStub("LibThatThat-1.0"),p
end
local function fire(frame,event,...)
    frame:GetScript(event)(frame,...)
end

ct.test("grouped checks and radio sort keep one menu open and reread state",function(ctx)
    local lib,p=fixture()
    local m=lib.NewActionMenu(p)
    local values,calls={},0
    local function read(id) return values[id] end
    local rows={{id="ore",title="Ore",section="Show",mark="check",checked=read},
        {id="gem",title="Gems",mark="check",checked=read},
        {id="price",title="Price",section="Order",mark="radio",checked=read},
        {id="old",title="Old",disabledReason=function() return values.price and "Unavailable" end}}
    local function change(id) values[id]=not values[id];calls=calls+1 end
    assert(m.Open(p,rows,change,190,true))
    ctx.click(m.buttons[1])
    ctx.eq(m.frame:IsShown(),true)
    ctx.eq(m.buttons[1].title:GetText(),"[x] Ore")
    fire(m.frame,"OnKeyDown","DOWN")
    fire(m.frame,"OnKeyDown","ENTER")
    fire(m.frame,"OnKeyDown","DOWN")
    fire(m.frame,"OnKeyDown","SPACE")
    ctx.eq(calls,3)
    ctx.eq(m.buttons[4].reason,"Unavailable")
    m.buttons[4]:Click()
    ctx.eq(calls,3)
    fire(m.frame,"OnKeyDown","ESCAPE")
    ctx.eq(m.frame:IsShown(),false)
    local multi=assert(lib.NewControl(p,{kind="multi",keepOpen=true,choices=rows,get=read,set=change}))
    ctx.click(multi.buttons[1])
    ctx.click(multi.menu.buttons[1])
    ctx.eq(multi.menu.frame:IsShown(),true)
    ctx.click(multi.buttons[1])
    ctx.eq(multi.menu.frame:IsShown(),false)
    m.Open(p,{{id="plain",title="Plain"}},change)
    ctx.click(m.buttons[1])
    ctx.eq(m.frame:IsShown(),false)
    for i=5,30 do rows[i]={id="k"..i,title="Row "..i} end
    m.Open(p,rows,change,190,true)
    fire(m.frame,"OnKeyDown","UP")
    local offset=m.scroll:GetVerticalScroll()
    ctx.ok(offset>0)
    fire(m.frame,"OnKeyDown","ENTER")
    ctx.eq(m.scroll:GetVerticalScroll(),offset)
    ctx.eq(values.k30,true)
    p:Hide()
end)

ct.test("eligible items dispatch once and stale drops leave host text alone",function(ctx)
    local lib,p=fixture()
    local calls,kind,locked,text,target=0,"item",false,"paste"
    local drop={cursor=function()return kind,17,"link" end,
        eligible=function(id,link)return id==17 and link=="link" end,
        accept=function(_,_,key)calls=calls+1;target=key end}
    local s=assert(lib.NewControl(p,{kind="search",get=function()return text end,
        set=function(v)text=v end,itemDrop=drop,disabled=function()return locked and "Busy" end}))
    local box=s.inputs.value
    fire(box,"OnReceiveDrag")
    ctx.eq(calls,1)
    kind="spell"
    fire(box,"OnReceiveDrag")
    kind=nil
    ctx.eq(s.AcceptDrop(),false)
    kind,locked="item",true
    ctx.eq(s.AcceptDrop(),false)
    ctx.eq(text,"paste")
    locked=false
    box:SetText("paste more")
    fire(box,"OnTextChanged",true)
    ctx.eq(text,"paste more")
    local cue=assert(lib.NewItemCue(p,{itemDrop=drop}))
    cue.Bind({id="one",badge="Gem",title="Opal",icon=123},200)
    ctx.hover(cue.frame)
    ctx.eq(cue.frame.focusRing[1]:IsShown(),true)
    ctx.click(cue.frame)
    ctx.eq(target,"one")
    cue.Bind({id="two",badge="Gem",title="Ruby",icon=124},200)
    ctx.eq(cue.frame.focusRing[1]:IsShown(),false)
    fire(cue.frame,"OnReceiveDrag")
    ctx.eq(target,"two")
    ctx.eq(calls,3)
    p:Hide()
    ctx.eq(cue.AcceptDrop(),false)
end)

ct.test("item rejection preserves a draft and successful Enter replaces it once",function(ctx)
    local lib,p=fixture()
    local value,calls,allow="",0,false
    local s=assert(lib.NewControl(p,{kind="search",searchDelay=.1,get=function()return value end,
        set=function(v)value=v end,itemDrop={cursor=function()return "item",7 end,
        eligible=function()return true end,accept=function()
            if not allow then return false end
            value="gem";calls=calls+1
        end}}))
    local box=s.inputs.value
    box:SetText("draft")
    fire(box,"OnTextChanged",true)
    fire(box,"OnReceiveDrag")
    ctx.eq(box:GetText(),"draft")
    allow=true
    fire(box,"OnEnterPressed")
    ctx.advance(.2)
    ctx.eq(calls,1)
    ctx.eq(value,"gem")
    ctx.eq(box:GetText(),"gem")
    p:Hide()
end)

ct.test("live edits debounce per view and cancel on escape, scope change and hide",function(ctx)
    local lib,p=fixture()
    local value,calls,scope="",0,"a"
    local o={kind="search",searchDelay=.2,get=function()return value end,
        set=function(v)calls=calls+1;value=v end,scope=function()return scope end}
    local s=assert(lib.NewControl(p,o))
    local box=s.inputs.value
    local function edit(v)box:SetText(v);fire(box,"OnTextChanged",true)end
    for i=1,20 do edit("ore"..i) end
    ctx.eq(calls,0)
    ctx.advance(.3)
    ctx.eq(calls,1)
    ctx.eq(value,"ore20")
    edit("fast")
    fire(box,"OnEnterPressed")
    ctx.eq(value,"fast")
    edit("cancel")
    fire(box,"OnEscapePressed")
    ctx.advance(.3)
    ctx.eq(calls,2)
    edit("old")
    scope="b"
    s.Refresh()
    ctx.advance(.3)
    ctx.eq(calls,2)
    edit("hidden")
    s.Clear()
    ctx.advance(.3)
    ctx.eq(calls,2)
    p:Hide()
end)

ct.test("tracker and collection searches flush independently and dispose on close",function(ctx)
    local lib,p=fixture()
    local scans,owner=0,"first"
    local function scope() return owner end
    local v=assert(lib.NewCollectionBrowser(p,{searchDelay=.15,scope=scope,groups=function()
        scans=scans+1;return {} end,detail=function()return {} end}))
    v.Layout(420,290)
    local t=assert(lib.NewTracker(p,{searchDelay=.15,scope=scope,items=function()return {{id="x",title="ore"}} end}))
    t.Refresh(180,150)
    local function edit(box,str) box:SetFocus();box:HighlightText();ctx.type(box,str) end
    for i=1,20 do edit(t.search,"t"..i);edit(v.search,"c"..i) end
    ctx.eq(scans,1)
    ctx.eq(t.query,"")
    fire(v.search,"OnEnterPressed")
    ctx.eq(v.query,"c20")
    ctx.eq(t.query,"")
    ctx.advance(.3)
    ctx.eq(t.query,"t20")
    ctx.eq(scans,2)
    edit(v.search,"old")
    edit(t.search,"old")
    owner="second"
    ctx.advance(.3)
    ctx.eq(t.query,"t20")
    ctx.eq(v.search:GetText(),"c20")
    edit(v.search,"stale")
    edit(t.search,"other")
    v.Close()
    t.frame:Hide()
    ctx.advance(.3)
    ctx.eq(scans,2)
    ctx.eq(t.query,"t20")
    p:Hide()
end)
