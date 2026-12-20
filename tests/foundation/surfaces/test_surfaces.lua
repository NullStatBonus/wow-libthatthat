-- Historical evidence for v16 only. Inspect widget identities here, never in a host.
local ct=...
local function library() return LibStub("LibThatThat-1.0") end
local function options(app,groups,pages)
    LibStub("AceConfigRegistry-3.0"):RegisterOptionsTable(app,{type="group",name=app,args=groups})
    return assert(library().NewSettingsWindow({app=app,title=app,pages=pages}))
end
local function group(name,args) return {type="group",name=name,args=args} end
local function find(w,key)
    local path=w:GetUserData("path")
    if path and path[#path]==key then return w end
    for _,child in ipairs(w.children or {}) do
        local match=find(child,key)
        if match then return match end
    end
end
local function toggle(w) w.frame:GetScript("OnMouseUp")(w.frame,"LeftButton") end

ct.test("UX01 shared import retains invalid text, cancels and returns focus",function(ctx)
    local lib=library()
    local recent,paste,choice,writes=nil,nil,"today",0
    local launcher=CreateFrame("EditBox",nil,UIParent)
    launcher:SetAutoFocus(false)
    launcher:SetFontObject("ChatFontNormal")
    local win=assert(lib.NewWindow({title="Import",width=480,height=420,render=function(body,width)
        recent=recent or assert(lib.NewControl(body,{kind="dropdown",
            choices={{id="today",title="Today"},{id="bank",title="Bank"}},
            get=function()return choice end,set=function(id)choice=id end}))
        recent.frame:SetPoint("TOPLEFT")
        recent.Refresh(width)
        paste=paste or assert(lib.NewMultiline(body,{mode="paste",maxBytes=10,
            limitReason="Too large",invalidReason="Unknown plan",submitTitle="Import",cancelTitle="Cancel",
            validate=function(s)return s=="valid",s=="valid" and "One step" or "Unknown plan" end,
            commit=function()writes=writes+1 end}))
        paste.frame:SetPoint("TOPLEFT",0,-34)
        return 34+paste.Refresh(width)
    end}))
    win.Open(launcher)
    ctx.click(recent.buttons[1])
    ctx.click(recent.menu.buttons[2])
    ctx.eq(choice,"bank")
    assert(paste.Focus())
    ctx.type(paste.edit,"broken")
    ctx.ok(not paste.Submit())
    win.Refresh()
    ctx.eq(paste.Draft(),"broken")
    ctx.eq(paste.preview:GetText(),"Unknown plan")
    ctx.click(paste.cancel)
    ctx.eq(paste.Draft(),"")
    paste.SetDraft(string.rep("x",11))
    ctx.eq(paste.preview:GetText(),"Too large")
    ctx.eq(writes,0)
    paste.SetDraft("valid")
    ctx.click(paste.submit)
    ctx.ok(not paste.Submit())
    ctx.eq(writes,1)
    win.Close()
    ctx.ok(launcher:HasFocus())
    launcher:ClearFocus()
    launcher:Hide()
end)

ct.test("UX02 registered run and plan confirmations are Ace dialogs",function(ctx)
    local writes=0
    local function ask(name) return {type="execute",name=name,confirm=function()return name.."?" end,
        func=function()writes=writes+1 end} end
    local w=options("RunOptions",{home=group("Home",{open=ask("Open run"),delete=ask("Delete run")}),
        plans=group("Plans",{remove=ask("Remove plan")})},
        {{id="home",title="Home"},{id="plans",title="Plans"}})
    local dialog=LibStub("AceConfigDialog-3.0")
    for _,case in ipairs({{"home","open","Open run?"},{"home","delete","Delete run?"},
        {"plans","remove","Remove plan?"}}) do
        assert(w.Open(case[1]))
        local execute=assert(find(w.pane,case[2]))
        ctx.eq(execute.type,"Button")
        ctx.click(execute.frame)
        ctx.ok(dialog.popup:IsShown())
        ctx.eq(dialog.popup.text:GetText(),case[3])
        ctx.click(dialog.popup.cancel)
        ctx.ok(not dialog.popup:IsShown())
        ctx.eq(writes,0)
    end
    w.Close()
end)

ct.test("UX03 registered multiselect uses Ace checks and preserves hidden values",function(ctx)
    local storage={bags=false,bank=true}
    local writes,includeBank=0,true
    local location={type="multiselect",name="Show marks in",
        values=function()return {bags="Bags",bank=includeBank and "Bank" or nil} end,
        get=function(_,id)return storage[id] end,
        set=function(_,id,value)storage[id]=value;writes=writes+1 end}
    local mode={type="toggle",name="Mark items",order=1,get=function()return true end,set=error}
    local w=options("TintOptions",{home=group("Home",{locations=location,mode=mode})},
        {{id="home",title="Home",cards={{id="mode",title="Mark items",description="Tint protected items"}}}})
    assert(w.Open())
    ctx.ok(w.pane.cards[find(w.pane,"mode")])
    local locations=assert(find(w.pane,"locations"))
    ctx.eq(locations.type,"InlineGroup")
    local check=locations.children[1]
    ctx.eq(check.type,"CheckBox")
    ctx.eq(check:GetUserData("value"),"bags")
    toggle(check)
    ctx.eq(storage.bags,true)
    ctx.eq(writes,1)
    includeBank=false
    assert(w.Refresh())
    ctx.eq(#find(w.pane,"locations").children,1)
    ctx.ok(w.pane.cards[find(w.pane,"mode")])
    ctx.eq(storage.bank,true)
    includeBank=true
    assert(w.Refresh())
    local bank=find(w.pane,"locations").children[2]
    ctx.eq(bank:GetUserData("value"),"bank")
    ctx.eq(bank:GetValue(),true)
    toggle(bank)
    ctx.eq(storage.bags,true)
    ctx.eq(storage.bank,false)
    ctx.eq(writes,2)
    w.Close()
end)

ct.test("UX04 provider and diagnostics contrast real Ace, LTT form and host field",function(ctx)
    local debug,writes=false,0
    local function get()return debug end
    local function set(value)debug=value;writes=writes+1 end
    local function registered(_,value)set(value)end
    local status="Auctionator unavailable"
    local pages={{id="home",title="Home",render=function()return 1 end}}
    local links=library().IntegrationPages("Integrations",{{id="auctionator",title="Auctionator",
        description="Price source",status=function()return status end}})
    for _,page in ipairs(links) do pages[#pages+1]=page end
    pages[#pages+1]={id="advanced",title="Advanced"}
    local w=options("ProviderOptions",{integrations=group("Integrations",{
        auctionator=group("Auctionator",{status={type="description",name=function()return status end}})}),
        advanced=group("Advanced",{debug={type="toggle",name="Record debug",get=get,set=registered}})},pages)
    assert(w.Open("integrations"))
    ctx.ok(not w.pane)
    assert(w.Open("integrations/auctionator"))
    local label=assert(find(w.pane,"status"))
    ctx.eq(label.type,"Label")
    ctx.eq(label.label:GetText(),status)
    if ct.client=="forever" then
        status="Auctionator active"
        assert(w.Refresh())
        ctx.eq(find(w.pane,"status").label:GetText(),status)
    end
    assert(w.Open("advanced"))
    local check=assert(find(w.pane,"debug"))
    ctx.eq(check.type,"CheckBox")
    toggle(check)
    ctx.ok(debug)
    ctx.eq(writes,1)
    w.Close()
    local form=assert(library().NewForm(UIParent,{{kind="check",title="Record debug",get=get,set=set}}))
    for _,width in ipairs({340,580,940}) do ctx.ok(form.Refresh(width)>0) end
    ctx.eq(writes,1)
    ctx.click(form.rows[1].labelButton)
    ctx.eq(writes,2)
    ctx.eq(debug,false)
    form.frame:Hide()
    local raw=CreateFrame("Button",nil,UIParent)
    raw:SetScript("OnClick",function()set(not get())end)
    ctx.click(raw)
    ctx.eq(writes,3)
    ctx.ok(debug)
    raw:Hide()
end)

ct.test("UX07 report reflows and returns to host selection on reopen",function(ctx)
    local lib=library()
    local selected="today"
    local cards,narrow={},nil
    local choices={{id="today",title="Today"},{id="sell",title="Sell"},{id="buy",title="Buy to resell"}}
    local function get()return selected end
    local function pick(id)if id then selected=id end end
    local win=assert(lib.NewWindow({title="Report",width=940,height=360,render=function(body,width)
        for i,choice in ipairs(choices) do
            cards[i]=cards[i] or assert(lib.NewSummaryCard(body,{id=choice.id,title=choice.title,
                selected=get,select=pick}))
            local card=cards[i]
            card.frame:SetShown(width>=500)
            if width>=500 then
                card.frame:SetPoint("TOPLEFT",(i-1)*width/3,0)
                assert(card.Render(width/3-6,"2g","Estimated"))
            end
        end
        narrow=narrow or assert(lib.NewControl(body,{kind="dropdown",choices=choices,get=get,set=pick}))
        narrow.frame:SetShown(width<500)
        narrow.Refresh(width)
        narrow.frame:SetPoint("TOPLEFT")
        return 820
    end}))
    win.Open()
    ctx.click(cards[2].frame)
    ctx.eq(selected,"sell")
    win.scroll:SetVerticalScroll(32)
    win.frame:SetWidth(340)
    win.Refresh()
    ctx.ok(narrow.frame:IsShown() and not cards[2].frame:IsShown())
    ctx.click(narrow.buttons[1])
    ctx.click(narrow.menu.buttons[3])
    ctx.eq(selected,"buy")
    win.Close()
    win.Open()
    ctx.eq(win.scroll:GetVerticalScroll(),32)
    ctx.eq(selected,"buy")
    win.frame:SetWidth(940)
    win.Refresh()
    ctx.ok(cards[3].frame:IsShown() and not narrow.frame:IsShown())
    ctx.eq(cards[3].frame.title:GetText(),"[x] Buy to resell")
    win.Close()
end)

ct.test("UX08 search, sort, scroll and rescan by stable item ID",function(ctx)
    local lib=library()
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetSize(580,300)
    local query,selected,direction,rare="",nil,"asc",false
    local input=assert(lib.NewControl(parent,{kind="search",get=function()return query end,
        set=function(v)query=v end}))
    local quality=assert(lib.NewControl(parent,{kind="toggle",title="Rare only",
        get=function()return rare end,set=function(v)rare=v end}))
    local rows={}
    for i=1,20 do rows[i]={id=i,title="Ore "..i,profit=i} end
    rows[21]={id=21,title="Cloth",profit=22}
    local grid=assert(lib.NewDataTable(parent,{columns={{id="title",title="Item"},
        {id="profit",title="Profit",numeric=true,sortable=true}},
        sorted=function()return "profit",direction end,sort=function(_,dir)direction=dir end,
        select=function(id)selected=id end,selected=function()return selected end}))
    local function repaint()
        local shown={}
        for _,row in ipairs(rows) do
            if row.title:find(query,1,true) and (not rare or row.id%2==0) then shown[#shown+1]=row end
        end
        table.sort(shown,function(a,b)
            if direction=="desc" then return a.profit>b.profit end
            return a.profit<b.profit
        end)
        assert(grid.Render(shown,340,168))
        return #shown
    end
    ctx.eq(repaint(),21)
    ctx.type(input.inputs.value,"Ore")
    ctx.eq(repaint(),20)
    ctx.click(grid.headerControls.profit.buttons[1])
    ctx.eq(direction,"desc")
    ctx.click(quality.buttons[1])
    ctx.eq(repaint(),10)
    grid.scroll:GetScript("OnMouseWheel")(grid.scroll,-2)
    ctx.eq(grid.scroll:GetVerticalScroll(),64)
    -- CheckThat 1.5 does not deliver OnVerticalScroll from SetVerticalScroll.
    repaint()
    ctx.click(grid.buttons[1])
    ctx.eq(selected,16)
    rows[16]={id=16,title="Ore renewed",profit=16}
    repaint()
    ctx.eq(grid.buttons[1].cells[1]:GetText(),"Ore renewed")
    ctx.ok(grid.buttons[1].mark:IsShown())
    query="Missing"
    ctx.eq(repaint(),0)
    ctx.ok(not grid.buttons[1]:IsShown())
    ctx.eq(selected,16)
    parent:Hide()
end)
