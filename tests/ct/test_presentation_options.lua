local ct=...
local function library() return LibStub("LibThatThat-1.0") end

ct.test("tab switches retire callbacks, keep the active visit and reject profile routes",function(ctx)
    local lib=library()
    local leaves,writes=0,0
    local function render(body,width,view)
        view.OnLeave(function() leaves=leaves+1 end,"cleanup")
        view.form=view.Guard(function() writes=writes+1 end)
        return 72
    end
    local o={id="home",title="Home",tabs={{id="one",title="One",render=render},
        {id="two",title="Two",render=render}}}
    o.tabs[1].path={false}
    ctx.eq(lib.NewTabbedPage(o),nil)
    o.tabs[1].path={"Profiles"}
    ctx.eq(lib.NewTabbedPage(o),nil)
    o.tabs[1].path=nil
    local page=assert(lib.NewTabbedPage(o))
    local w=assert(lib.NewSettingsWindow({native=true,app="Tabs",title="Tabs",pages={page}}))
    assert(w.Open())
    local first=w.form
    w.Refresh()
    first()
    ctx.eq(leaves,0)
    ctx.click(w.tabs.buttons[2])
    ctx.eq(leaves,1)
    ctx.click(w.tabs.buttons[1])
    first()
    ctx.eq(writes,1)
    local last=w.form
    last()
    w.Close()
    last()
    ctx.eq(writes,2)
    ctx.eq(leaves,3)
    ctx.eq(w.tabs,nil)
end)

ct.test("a card press cannot cross a rebind or a decision and compact footers fit",function(ctx)
    local lib=library()
    local entries={{id="near",title="Near",description="Zone A"},{id="here",title="Here",description="Zone B"}}
    local picked={}
    local deck=assert(lib.NewChoiceCards(UIParent,entries,function(id) return id=="near" end,
        function(id) picked[#picked+1]=id end,false,{action=true}))
    deck.Refresh(400)
    local button=deck.buttons[1]
    button:GetScript("OnMouseDown")(button)
    entries[1],entries[2]=entries[2],entries[1]
    deck.Refresh(400)
    button:Click()
    ctx.eq(#picked,0)
    ctx.eq(button.help:GetText(),"Zone B")
    local actions={}
    for i=1,5 do actions[i]={title="Select destination "..i,run=function() end} end
    local popup=assert(lib.NewWindow({title="Question",decision=true,minHeight=120,height=120,
        width=340,actions=actions,status=function() return "Current route" end,render=function() return 30 end}))
    button:GetScript("OnMouseDown")(button)
    popup.Open()
    ctx.ok(popup.scroll:GetHeight()>=32)
    button:Click()
    ctx.eq(#picked,0)
    popup.Close()
    ctx.click(button)
    ctx.eq(picked[1],"here")
    ctx.click(deck.buttons[2])
    ctx.eq(picked[2],"near")
end)

ct.test("child gutters and separators reset on reuse and inline buttons expire on hide",function(ctx)
    local lib=library()
    local item={id="step",title="Step",indent=28,separator=true}
    local list=assert(lib.NewTracker(UIParent,{items=function()return {item} end,rowHeight=20,search=false}))
    assert(list.Refresh(300,130))
    local row=list.rows[1]
    ctx.eq(row:GetWidth()+28,list.scroll:GetWidth())
    ctx.ok(row.separator:IsShown())
    item.indent,item.separator=nil,nil
    assert(list.Refresh())
    ctx.eq(row:GetWidth(),list.scroll:GetWidth())
    ctx.ok(not row.separator:IsShown())
    item.indent=-1
    ctx.eq(list.Refresh(),nil)
    local t=assert(lib.NewDataTable(UIParent,{columns={{id="name",title="Name"}},rowSeparator=true}))
    assert(t.Render({{id="check",name="One"}},280,140))
    ctx.ok(t.buttons[1].separator:IsShown())
    local saves,cancels=0,0
    local a=assert(lib.NewInlineActions(UIParent,{saveTitle="Save",cancelTitle="Cancel",
        save=function() saves=saves+1 end,cancel=function() cancels=cancels+1 end}))
    local old=a.save:GetScript("OnClick")
    -- The 1.5 simulator does not propagate parent visibility to child scripts.
    -- Probe a separate child so a broken Save binding still fails this test.
    local probe=CreateFrame("Frame",nil,a.frame)
    local shown=false
    probe:SetScript("OnShow",function() shown=true end)
    a.frame:Hide()
    a.frame:Show()
    if not shown then
        a.save:Hide()
        a.save:Show()
    end
    old(a.save)
    ctx.eq(saves,0)
    ctx.click(a.save)
    ctx.click(a.cancel)
    ctx.eq(saves,1)
    ctx.eq(cancels,1)
end)
