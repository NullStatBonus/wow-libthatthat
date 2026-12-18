local ct=...
local function library() return LibStub("LibThatThat-1.0") end

ct.test("picker answers belong to the visible edit session",function(ctx)
    local calls,value,scope,locked={}, {0,0,0},"A",false
    local writes=0
    local v=library().NewControl(UIParent,{kind="color",scope=function()return scope end,
        get=function()return value end, set=function(rgb) writes=writes+1;value=rgb end,
        disabled=function()return locked end,
        pick=function(_,accept) calls[#calls+1]=accept end})
    local red,blue={1,0,0},{0,0,1}
    local function open() v.control:Click();return calls[#calls] end
    local old=open()
    v.Clear();v.frame:Show();v.Refresh()
    old(blue)
    local replaced=open()
    local current=open()
    current(red);current(blue);replaced(blue)
    ctx.eq(writes,1)
    ctx.eq(value[1],1)
    local stale=open()
    scope="B";v.Refresh();scope="A";v.Refresh();stale(blue)
    local disabled=open()
    locked=true;disabled(blue);locked=false;disabled(blue)
    ctx.eq(writes,1)
    local live=library().NewFieldRow(UIParent,{title="Color",kind="color",
        get=function()return value end,set=function(rgb) writes=writes+1;value=rgb end,
        pick=function(rgb,accept)
            calls.live=accept
            accept(rgb) -- SetupColorPickerAndShow calls swatchFunc before returning.
            return true
        end})
    live.control:Click()
    calls.live(blue);calls.live(red);calls.live({1,0,0})
    ctx.eq(writes,3)
    live.frame:Hide();live.frame:Show();calls.live(blue)
    ctx.eq(writes,3)
end)

ct.test("range rollback preserves the rejection until a valid edit",function(ctx)
    local l=library()
    for _,new in ipairs({l.NewFieldRow,l.NewControl}) do
        local value,calls=100,0
        local v=new(UIParent,{kind="range",title="Scale",min=50,max=200,
            get=function()return value end,validate=function(n)return n~=160,"Invalid" end,
            set=function(n) calls=calls+1;if n==175 then return false,"Locked" end;value=n end})
        v.Layout(320)
        for _,n in ipairs({160,175}) do
            v.slider:SetValue(n);v.Layout(240);v.Refresh()
            ctx.eq(v.slider:GetValue(),100)
            ctx.eq(v.amount:GetText(),"100")
            ctx.eq(v.error:GetText(),n==160 and "Invalid" or "Locked")
        end
        v.slider:SetValue(130)
        ctx.eq(value,130);ctx.eq(calls,2);ctx.eq(v.error:GetText() or "","")
    end
end)

ct.test("short confirmation remeasures and dispatches once",function(ctx)
    UIParent:SetSize(940,410)
    local parent=CreateFrame("Frame",nil,UIParent)
    local d=library().NewConfirmation(parent)
    local ready,yes,no=false,0,0
    local r={title="Purchase",label="Warning",confirmTitle="Accept",summary=string.rep("Item and price\n",12),
        reason="Short",canConfirm=function()return ready,string.rep("Quote changed\n",18) end,
        confirm=function()yes=yes+1 end,cancel=function()no=no+1 end}
    assert(d.Open(r))
    assert(d.frame:GetHeight()<=410)
    assert(d.scroll:GetScrollChild():GetHeight()>d.scroll:GetHeight())
    d.confirm:Click();ctx.eq(yes,0)
    ready=true;r.summary="Item";d.Refresh()
    ctx.eq(d.scroll:GetVerticalScroll(),0)
    d.confirm:Click();d.confirm:Click();ctx.eq(yes,1)
    assert(d.Open(r));parent:Hide();ctx.eq(no,1)
    parent:Show();assert(d.Open(r));d.frame:GetScript("OnKeyDown")(d.frame,"ESCAPE")
    ctx.eq(no,2)
end)

ct.test("viewport overflow follows content and failed drawer opens release ownership",function(ctx)
    local l=library()
    local tableView=l.NewDataTable(UIParent,{columns={{id="a",title="A"}}})
    for _,n in ipairs({3,30,5,3}) do
        local rows={}
        for i=1,n do rows[i]={id=i,a=tostring(i)} end
        tableView.Render(rows,300,196,{a="Total"},9999)
        local s=tableView.scroll
        ctx.eq(s.ScrollBar:IsShown(),n>5)
        ctx.eq(s:GetVerticalScroll(),math.max(0,n*28-140))
    end
    local scroll=tableView.scroll
    local saved=scroll.ScrollBar
    scroll.ScrollBar=nil
    assert(tableView.Render({},300,196))
    scroll.ScrollBar=saved
    local height,focus=nil,0
    local d=l.NewDrawer(UIParent,{back="Back",render=function()
        if not height then error("fixture") end
        return height
    end})
    ctx.eq(pcall(d.Open,"bad","Details",function()focus=99 end),false)
    d.Close()
    height=-1;ctx.eq(d.Open("invalid","Details"),nil)
    height=10;assert(d.Open("ok","Details",function()focus=focus+1 end))
    ctx.eq(d.Open("again","Details"),nil)
    ctx.eq(d.scroll.ScrollBar:IsShown(),false)
    height=1500;d.Refresh();ctx.eq(d.scroll.ScrollBar:IsShown(),true)
    height=10;d.Refresh();ctx.eq(d.scroll.ScrollBar:IsShown(),false)
    d.Close();ctx.eq(focus,1)
end)

ct.test("dropdown has a separate indicator and clean text",function(ctx)
    local title="A translated choice that might wrap"
    local v=library().NewControl(UIParent,{kind="dropdown",choices={{id="a",title=title}},
        get=function()return "a" end,set=function()end})
    local b=v.buttons[1]
    for _,w in ipairs({300,100,250}) do
        assert(v.Refresh(w));ctx.eq(b.title:GetText(),title);ctx.eq(b.tip,title)
        assert(b.indicator and b.indicator:IsShown())
    end
end)

ct.test("KT appearance bindings and CV text floor without private row replacements",function(ctx)
    local l=library()
    local values={background=80,text=90,icon=100,scale=100}
    local visible,blocked,writes=false,true,0
    local options={
        fields={color=false,scale={min=50,max=200,step=5,exact=true},text={min=20,disabled=function()
            if blocked then return "Turn on the HUD" end end},icon=false,
            background={min=.25,max=100,step=.5,unit="pt",visible=function()return visible end}},
        move=false,resetPosition=false,
        get=function(k)assert(k~="icon" and (k~="background" or visible));return assert(values[k]) end,
        set=function(k,v)writes=writes+1;values[k]=v end}
    local editor=assert(l.NewAppearanceEditor(UIParent,options))
    local short=editor.Refresh(320)
    local input=editor.rows.scale.inputs.value
    input:SetText("126")
    input:GetScript("OnTextChanged")(input,true)
    input:GetScript("OnEnterPressed")(input)
    assert(editor.frame:GetHeight()>short)
    input:GetScript("OnEscapePressed")(input)
    ctx.eq(editor.frame:GetHeight(),short)
    ctx.eq(editor.rows.icon,nil)
    ctx.eq(editor.rows.text.slider:IsEnabled(),false)
    editor.rows.text.slider:SetValue(10)
    ctx.eq(writes,0)
    blocked=false;visible=true
    assert(editor.Refresh(320)>short)
    editor.rows.background.slider:SetValue(1.4)
    ctx.eq(values.background,1.25)
    ctx.eq(editor.rows.background.amount:GetText(),"1.25pt")
    editor.rows.scale.slider:SetValue(198)
    ctx.eq(values.scale,200)
    editor.rows.scale.slider:SetValue(50)
    ctx.eq(values.scale,50)
    editor.rows.text.slider:SetValue(20)
    ctx.eq(values.text,20)
    visible=false;editor.Refresh()
    ctx.eq(editor.rows.background.frame:IsShown(),false)
    options.fields.scale.step=0
    ctx.eq(l.NewAppearanceEditor(UIParent,options),nil)
    options.fields.scale={min=100,max=90}
    ctx.eq(l.NewAppearanceEditor(UIParent,options),nil)
end)

ct.test("sample uses resolved appearance at every scale without side effects",function(ctx)
    local l=library()
    local style={color={.2,.3,.4},background=0,text=.5,icon=1,scale=.5}
    local calls=0
    local function effect()calls=calls+1 end
    local n=assert(l.NewNotificationPreview(UIParent,{
        samples={{id="a",title="Item",text=string.rep("Arcanite ",18),icon=12360,accent={1,.5,0}},
            {id="b",title="Notice",text="Notice"}},
        sounds={{id="s",title="Bell"}},get=function(k)return k=="enabled" or "s" end,
        set=effect,play=effect,preview=effect,appearance=function()return style end}))
    local first=n.Refresh(320)
    local row=n.stack.rows[1]
    ctx.eq(row.fill:IsShown(),false)
    assert(math.abs(row.message:GetAlpha()-.5)<1/255)
    ctx.eq(row.icon:GetAlpha(),1)
    ctx.eq(row:GetScale(),.5)
    style={color={.4,.2,.1},background=.5,text=1,icon=0,scale=2}
    assert(n.Refresh(320)>first)
    ctx.eq(row:GetScale(),2)
    ctx.eq(row:GetWidth(),160)
    assert(math.abs(row.fill:GetAlpha()-.5)<1/255)
    assert(math.abs(row.accent:GetAlpha()-.5)<1/255)
    ctx.eq(row.icon:GetAlpha(),0)
    style={scale=1,background=1,text=0,icon=.5}
    n.Refresh()
    ctx.eq(row.message:GetAlpha(),0)
    n.rows.sample.control:Click();n.rows.sample.menu.buttons[2]:Click()
    ctx.eq(row.icon:IsShown(),false)
    ctx.eq(row.accent:IsShown(),false)
    ctx.eq(calls,0)
end)
