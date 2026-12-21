local ct=...
local function library() return LibStub("LibThatThat-1.0") end

ct.test("SellThat and KeepThat copy snapshots use independent shared shells",function(ctx)
    local lib,gui=library(),LibStub("AceGUI-3.0")
    local create=gui.Create
    local shells={}
    gui.Create=function(self,kind,...)
        local widget=create(self,kind,...)
        if kind=="Frame" or kind=="LTT14Copy" or kind=="LTT14CopyBlizzard" then shells[#shells+1]=widget end
        return widget
    end
    local st=assert(lib.NewCopyWindow(gui))
    local kt=assert(lib.NewCopyWindow(gui,{buttonStyle="outline"}))
    local text=string.rep("20:01:08 [SellThat] [INFO] [core] login\n",40).."Étoffe × 14 中文"
    assert(st.Show("diagnostics","Visible events",text,"Ctrl+C"))
    local a=assert(shells[1])
    ctx.eq(a.type,"LTT14Copy","stock Ace frame leaked into diagnostics")
    ctx.eq(a.heading:GetText(),"Visible events")
    ctx.eq(a.hint:GetText(),"Ctrl+C")
    ctx.eq(a.selectAll.buttonStyle,"steel")
    local edit=a.children[1].editBox
    ctx.eq(edit:GetText(),text)
    ctx.type(edit,"typed")
    ctx.eq(edit:GetText(),text)
    a.frame:SetSize(340,285)
    ctx.ok(a.content:GetWidth()>200 and a.content:GetHeight()>50)
    ctx.ok(a.close:IsVisible() and a.selectAll:IsVisible())
    assert(kt.Show("export","KeepThat","Stock × 3","Copy"))
    local b=shells[2]
    ctx.ok(a~=b)
    ctx.eq(b.selectAll.buttonStyle,"outline")
    local stale=edit:GetScript("OnEscapePressed")
    stale(edit)
    ctx.eq(a.frame:IsShown(),false)
    ctx.eq(edit:GetText(),"")
    ctx.eq(b.children[1].editBox:GetText(),"Stock × 3")
    assert(st.Show("diagnostics","Support summary","safe","Copy"))
    stale(edit)
    local again=shells[3]
    ctx.eq(again.children[1].editBox:GetText(),"safe")
    b.close:Click()
    ctx.eq(b.hint:GetText() or "","")
    ctx.eq(b.heading:GetText() or "","")
    ctx.ok(again.frame:IsShown())
    assert(st.Close())
    assert(st.Show("quick","Item","Silk","Ctrl+C"))
    local quick=shells[4]
    ctx.eq(quick.selectAll.buttonStyle,"steel")
    local single=quick.children[1].editbox
    single:GetScript("OnEnterPressed")(single)
    ctx.eq(single:GetText(),"")
    ctx.eq(quick.frame:IsShown(),false)
    local native=assert(lib.NewCopyWindow(gui,{closeStyle="blizzard"}))
    assert(native.Show("quick","Item","Wool","Copy"))
    ctx.ok(shells[5].close:GetText()~="×")
    shells[5].close:Click()
    assert(st.Show("quick","Item","Silk","Copy"))
    ctx.eq(shells[6].close:GetText(),"×")
    shells[6].close:Click()
    gui.Create=create
end)

ct.test("command edges and styles remain local to the author",function(ctx)
    local lib=library()
    local hits=0
    local function window(style)
        return assert(lib.NewWindow({title="Log",width=340,height=320,buttonStyle=style,
            actions={{title="Refresh",run=function() hits=hits+1 end}},
            render=function() return 1 end}))
    end
    local a,b,c=window("outline"),window(),window("gold")
    for _,v in ipairs({a,b,c}) do v.Open() end
    ctx.eq(b.buttons[1].buttonStyle,"steel","idle command has no steel edge")
    ctx.eq(c.buttons[1].buttonStyle,"gold")
    ctx.eq(a.buttons[1].buttonStyle,"outline")
    a.buttons[1]:Click()
    ctx.eq(hits,0,"covered action dispatched")
    for i,v in ipairs({a,b,c}) do
        local button=v.buttons[1]
        v.frame:ClearAllPoints()
        v.frame:SetPoint("LEFT",UIParent,"LEFT",10,0)
        ctx.moveCursor(button)
        ctx.fire("GLOBAL_MOUSE_DOWN","LeftButton")
        ctx.eq(#button.edges,4)
        for _,edge in ipairs(button.edges) do ctx.ok(edge:IsShown()) end
        ctx.click(button)
        ctx.eq(hits,i,"exposed action did not dispatch once")
        local control=assert(lib.NewControl(v.body,{kind="button",width=100,title="Preview",run=function() end}))
        ctx.eq(control.buttons[1].buttonStyle,button.buttonStyle)
        control.SetDisabled("No report")
        ctx.eq(control.buttons[1]:IsEnabled(),false)
        control.SetDisabled(nil)
        ctx.eq(control.buttons[1]:IsEnabled(),true)
        v.Close()
    end
    ctx.eq(hits,3)
    ctx.eq(lib.SetButtonStyle(UIParent,"gold"),nil)
    ctx.eq(lib.SetButtonStyle(a.frame,"wrong"),nil)
    local parent=CreateFrame("Frame",nil,UIParent)
    assert(lib.SetButtonStyle(parent,"gold"))
    local control=assert(lib.NewControl(parent,{kind="button",width=100,title="New",run=function() end}))
    ctx.eq(control.buttons[1].buttonStyle,"gold")
end)

ct.test("SellThat log actions wrap on a short window without covering the report",function(ctx)
    local actions={}
    for i,title in ipairs({"Refresh","Select all","Clear","Support summary","Visible events"}) do
        actions[i]={title=title,run=function()end}
    end
    local v=assert(library().NewWindow({title="Log",width=340,height=270,actions=actions,
        status=function()return "Vendors only" end,render=function()return 900 end}))
    v.Open()
    ctx.ok(v.buttons[4]:GetTop()<v.buttons[1]:GetBottom())
    ctx.ok(v.buttons[4]:GetWidth()>130)
    ctx.ok(v.scroll:GetHeight()>20 and v.scroll:GetBottom()>=v.buttons[1]:GetTop())
    v.frame:SetWidth(760)
    v.Refresh()
    ctx.eq(v.buttons[1]:GetTop(),v.buttons[5]:GetTop())
    v.Close()
end)

ct.test("compact navigation and Ace commands use the host style without leaking to stock buttons",function(ctx)
    local lib,gui=library(),LibStub("AceGUI-3.0")
    local count=0
    local group={type="group",name="Home",args={
        act={type="execute",name="Refresh",func=function() count=count+1 end}}}
    LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable("SteelSettings",
        {type="group",name="Settings",args={home=group}})
    local view=assert(lib.NewSettingsWindow({app="SteelSettings",title="Settings",width=340,
        buttonStyle="gold",pages={{id="home",title="Home"},
        {id="about",title="About",render=function()return 70 end}}}))
    assert(view.Open("home"))
    ctx.eq(view.picker.buttons[1].buttonStyle,"gold")
    local command=view.pane.children[1].children[1]
    ctx.eq(command.type,"Button")
    local face=view.pane.buttons[command]
    ctx.eq(face.buttonStyle,"gold")
    local frame=command.frame
    local enable,disable,alpha=face.OnEnable,face.OnDisable,face.alpha
    command:SetDisabled(true)
    ctx.ok(face.blocked and not face.hover:IsShown())
    command:SetDisabled(false)
    ctx.ok(not face.blocked and face.hover:IsShown())
    command.frame:Click()
    ctx.eq(count,1)
    view.picker.buttons[1]:Click()
    view.picker.menu.buttons[2]:Click()
    ctx.eq(view.id,"about")
    ctx.eq(face.fill:IsShown(),false)
    ctx.eq(face.hover:IsShown(),false)
    ctx.eq(frame:GetScript("OnEnable"),enable)
    ctx.eq(frame:GetScript("OnDisable"),disable)
    if alpha then ctx.eq(frame:GetHighlightTexture():GetAlpha(),alpha) end
    view.Close()
    local stock=gui:Create("Button")
    ctx.eq(stock.frame.buttonStyle,nil)
    gui:Release(stock)
end)
