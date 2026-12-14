local ct=...
local function edit(box,text)
    box:SetText(text)
    box:GetScript("OnTextChanged")(box,true)
end
ct.test("three independent denominations commit once, reject overflow, discard on scope change",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local amount,writes,scope=12345,0,"a"
    local v=assert(lib.NewFieldRow(UIParent,{title="Profit",kind="money",get=function() return amount end,
        set=function(n) amount=n; writes=writes+1 end,scope=function() return scope end,
        reset=function() amount=0 end}))
    v.Layout(280)
    local boxes=v.inputs
    ctx.eq(boxes.gold:GetText(),"1")
    boxes.gold:GetScript("OnTabPressed")(boxes.gold)
    ctx.eq(boxes.silver:HasFocus(),true)
    ctx.eq(writes,0)
    edit(boxes.silver,"100")
    ctx.eq(not v.Commit(),true)
    ctx.eq(boxes.copper:GetText(),"45")
    edit(boxes.silver,"0")
    v.Commit()
    ctx.eq(amount,10045)
    edit(boxes.gold,"5")
    scope="b"
    v.Commit()
    ctx.eq(writes,1)
    v.reset:Click()
    ctx.eq(boxes.silver:GetText(),"0")
end)
ct.test("tracker selection, filtered action, shrink and standalone window",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local items,run={},nil
    for i=1,100 do items[i]={id="k"..i,title="vendor "..i,trailing="12",detail="Repair"} end
    local v=lib.NewTracker(UIParent,{items=function() return items end,run=function(id) run=id end})
    v.Refresh(300,210)
    v.rows[2]:Click()
    ctx.eq(run,nil)
    v.action:Click()
    ctx.eq(run,"k2")
    edit(v.search,"vendor 8")
    ctx.eq(v.current,nil)
    ctx.eq(#v.rows<10,true)
    items={}
    v.Refresh()
    ctx.eq(v.rows[1]:IsShown(),false)
    local w=lib.NewWindow({title="Checks",status=function() return "2/3" end,
        render=function() return 1000 end})
    w.Open()
    w.close:Click()
    ctx.eq(w.frame:IsShown(),false)
end)
ct.test("confirmation rechecks before dispatch and cancels once",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local v=lib.NewConfirmation(UIParent)
    local ok,yes,no=true,0,0
    local r={title="Buy?",label="Cost",reason="10g",summary="One item",confirmTitle="Buy",
        canConfirm=function() return ok,"Price" end,confirm=function() yes=yes+1 end,cancel=function() no=no+1 end}
    v.Open(r)
    ctx.eq(not v.Open(r),true)
    ok=false
    v.confirm:Click()
    ctx.eq(yes,0)
    v.cancel:Click()
    ctx.eq(no,1)
    ok=true
    v.Open(r)
    v.confirm:Click()
    v.confirm:Click()
    ctx.eq(yes,1)
    ctx.eq(no,1)
end)
ct.test("preview movement cancels on lock and sound plays only on request",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local values={color={0,0,0},background=80,text=90,icon=100,scale=100,locked=false,enabled=true,sound="a"}
    local function noop() end
    local done,plays=0,0
    local o={get=function(k) return values[k] end,set=function(k,v) values[k]=v end,
        pick=noop,preview=function() return 50 end,resetPosition=noop,
        move={owner=function() return "a" end,locked=function() return values.locked end,preview=noop,
            candidate=function() return {} end,commit=function() done=done+1 end,stop=noop,apply=noop,finish=noop}}
    local editor=assert(lib.NewAppearanceEditor(UIParent,o))
    editor.Refresh(300)
    editor.move:Click()
    editor.rows.locked.control:Click()
    ctx.eq(editor.done:IsShown(),false)
    ctx.eq(done,0)
    editor.rows.locked.control:Click()
    editor.move:Click()
    editor.done:Click()
    ctx.eq(done,1)
    o.sounds={{id="a",title="Bell"}}
    o.samples={{id="item",title="Sample",text="Toast"}}
    o.play=function() plays=plays+1 end
    local n=assert(lib.NewNotificationPreview(UIParent,o))
    n.Refresh(300)
    ctx.eq(plays,0)
    n.play:Click()
    n.rows.enabled.control:Click()
    n.play:Click()
    ctx.eq(plays,1)
end)
ct.test("item cue, context menu, disabled entries and provider links",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local result
    local cue=lib.NewItemCue(UIParent,{run=function(id,k) result=id..k end})
    local item={id="ore",title="Ore",badge="Needed",lines={{label="Count",value="20"}},
        actions={{id="a",title="Blocked",disabledReason="Offline"},{id="b",title="Mark"}}}
    cue.Bind(item,250)
    -- The simulator lacks Blizzard's stock tooltip teardown scripts.
    local tooltip,lines=GameTooltip,0
    local function noop() end
    GameTooltip={SetOwner=noop,SetText=noop,Show=noop,IsOwned=function() return true end,
        AddLine=noop,AddDoubleLine=function() lines=lines+1 end,Hide=noop}
    cue.frame:GetScript("OnEnter")(cue.frame)
    cue.frame:GetScript("OnClick")(cue.frame,"RightButton")
    GameTooltip=tooltip
    ctx.eq(lines,1)
    cue.menu.buttons[1]:Click()
    ctx.eq(result,nil)
    cue.menu.buttons[2]:Click()
    ctx.eq(result,"oreb")
    local pages=lib.IntegrationPages("Integrations",{{id="kt",title="KeepThat",description="Protect items"}})
    ctx.eq(pages[2].id,"integrations/kt")
    ctx.eq(pages[2].path[2],"kt")
    ctx.eq(#lib.IntegrationPages("Integrations",{}),0)
end)
ct.test("numeric validation, draft escape, status recovery and disabled fields",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local amount,locked=1,false
    local row=lib.NewFieldRow(UIParent,{kind="number",title="Limit",min=0,max=20,integer=true,
        unit="items",get=function() return amount end,set=function(n) amount=n end,
        disabled=function() return locked and "Read only" end})
    row.Layout(250)
    local box=row.inputs.value
    for _,text in ipairs({"21","4.5","-1",""}) do
        edit(box,text)
        row.Commit()
        ctx.eq(amount,1)
    end
    box:GetScript("OnEscapePressed")(box)
    ctx.eq(box:GetText(),"1")
    edit(box,"8")
    box:GetScript("OnEnterPressed")(box)
    ctx.eq(amount,8)
    edit(box,"10")
    locked=true
    row.Commit()
    ctx.eq(amount,8)
    local status=lib.NewStatus(UIParent)
    status.Render(250,"warning","Missing","Try again","Retry",function() amount=9 end)
    status.button:Click()
    ctx.eq(amount,9)
    status.Render(250,"success","Ready","Complete")
    ctx.eq(status.button:IsShown(),false)
end)
ct.test("custom rows align controls with optional slots and stack below 400",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local value,writes=false,0
    local row=lib.NewFieldRow(UIParent,{title="Tooltip line",kind="check",help="Details",
        get=function() return value end,set=function(v) value=v; writes=writes+1 end})
    local edit=lib.NewFieldRow(UIParent,{title="Count",kind="number",unit="items",
        get=function() return 1 end,set=function() end,reset=function() end})
    for _,w in ipairs({340,399,400,401,580,940}) do
        row.Layout(w)
        edit.Layout(w)
        local function right(control)
            local _,parent,_,x=control:GetPoint(1)
            local _,_,_,offset,y=parent:GetPoint(1)
            ctx.eq(y < -5,w<400)
            return offset+x+control:GetWidth()
        end
        if w>=400 then ctx.eq(right(row.control),right(edit.inputs.value))
        else right(row.control); right(edit.inputs.value) end
    end
    ctx.eq(writes,0)
    row.labelButton:Click()
    ctx.eq(value,true)
    row.control:Click()
    ctx.eq(value,false)
    ctx.eq(writes,2)
end)
