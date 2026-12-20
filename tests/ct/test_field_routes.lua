local ct=...

local function typeDraft(box,text)
    box:SetText(text)
    box:GetScript("OnTextChanged")(box,true)
end

ct.test("Find supplies commits one current draft from Enter or the button",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local form,queries=nil,{}
    local find={fieldKey="supplies",kind="text",title="Item name or link",
        get=function()return "" end,set=function(query)
            queries[#queries+1]=query
            ctx.ok(not form.Field("supplies").Commit())
        end}
    local button={title="Find",run=function()
        local field=form.Field("supplies")
        if field.Commit() then field.Blur() end
    end}
    form=assert(lib.NewForm(UIParent,{{heading="Home"},find,{actions={button}}}))
    form.Refresh(420)
    ctx.ok(not form.Field("missing"))
    local field=assert(form.Field("supplies"))
    local box=field.inputs.value
    ctx.ok(not box:HasFocus())
    assert(field.Focus())
    typeDraft(box,"arrows")
    box:GetScript("OnEnterPressed")(box)
    ctx.ok(not box:HasFocus())
    ctx.click(form.rows[3].buttons[1])
    ctx.eq(#queries,1)
    ctx.eq(queries[1],"arrows")
    assert(field.Focus())
    typeDraft(box,"food")
    form.Refresh(360)
    ctx.click(form.rows[3].buttons[1])
    ctx.eq(#queries,2)
    ctx.eq(queries[2],"food")
    ctx.ok(not box:HasFocus())
    assert(field.Focus())
    typeDraft(box,"repairs")
    form.Release()
    form.Refresh(360)
    ctx.ok(not box:HasFocus())
    ctx.eq(box:GetText(),"")
    ctx.ok(not field.Commit())
    ctx.eq(#queries,2)
    form.frame:Hide()
    ctx.ok(not form.Field("supplies"))
    local _,why=lib.NewForm(UIParent,{find,find})
    ctx.eq(why,"fieldKey")
    local _,reason=lib.NewFormPage({id="home",title="Home",items={{fieldKey=" "}}})
    ctx.eq(reason,"fieldKey")
end)

ct.test("Shift-click edits a focused draft only, with host parsing and explicit Save",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local owner,locked,saved,writes={},false,"",0
    local link="|cff1eff00|Hitem:12360|h[Arcanite Bar]|h|r"
    local page=assert(lib.NewFormPage({id="home",title="Home",scope=function()return owner end,items={{
        fieldKey="item",title="Item",get=function()return saved end,
        disabled=function()return locked and "Disabled" end,
        validate=function(v)return v==link,"Choose a valid item." end,
        set=function(v)saved=v;writes=writes+1 end}}}))
    local w=assert(lib.NewSettingsWindow({native=true,app="Trainer",title="Trainer",pages={page}}))
    assert(w.Open())
    local function shiftClick(value)
        local field=w.form and w.form.Field("item")
        return field and type(value)=="string" and value:find("|Hitem:",1,true) and field.InsertLink(value)
    end
    local field=assert(w.form.Field("item"))
    local box=field.inputs.value
    ctx.ok(not shiftClick(link))
    assert(field.Focus())
    typeDraft(box,"draft")
    ctx.ok(not shiftClick("|Hspell:123|h[Test]|h"))
    for _,bad in ipairs({false,{}," ","bad\nline","a\0b"}) do ctx.ok(not field.InsertLink(bad)) end
    ctx.eq(box:GetText(),"draft")
    box:GetScript("OnEnterPressed")(box)
    ctx.eq(field.error:GetText(),"Choose a valid item.")
    ctx.eq(box:GetText(),"draft")
    ctx.ok(box:HasFocus())
    assert(shiftClick(link))
    ctx.eq(box:GetText(),link)
    ctx.eq(writes,0)
    locked=true
    ctx.ok(not shiftClick(link))
    ctx.ok(not field.Commit())
    locked=false
    assert(w.Refresh())
    assert(field.Focus())
    assert(shiftClick(link))
    owner={}
    ctx.ok(not shiftClick(link))
    ctx.ok(not field.Commit())
    ctx.eq(writes,0)
    ctx.ok(not box:HasFocus())
    ctx.eq(box:GetText(),"")
    assert(field.Focus())
    assert(shiftClick(link))
    assert(field.Commit())
    ctx.eq(saved,link)
    ctx.eq(writes,1)
    ctx.ok(not field.Commit())
    assert(shiftClick(link))
    assert(field.Commit())
    ctx.eq(writes,1)
    local expired=w.Guard(shiftClick)
    w.Close()
    ctx.ok(not box:HasFocus())
    ctx.ok(not field.InsertLink(link))
    assert(w.Open())
    ctx.ok(not shiftClick(link))
    assert(w.form.Field("item").Focus())
    ctx.ok(not expired(link))
    assert(shiftClick(link))
    w.Close()
end)

ct.test("A validator or getter cannot route an old draft to the next owner",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local field,owner,stage=nil,"before","validate"
    field=assert(lib.NewFieldRow(UIParent,{title="Note",get=function()
            if stage=="get" then owner="third" end
            return owner
        end,
        scope=function()return owner end,validate=function()
            if stage=="validate" then owner="after"; field.Refresh() end
            return true
        end,set=function()error("stale write")end}))
    field.Layout(420)
    local box=field.inputs.value
    assert(field.Focus())
    typeDraft(box,"old draft")
    ctx.ok(not field.Commit())
    ctx.ok(not box:HasFocus())
    ctx.eq(box:GetText(),"after")
    assert(field.Focus())
    typeDraft(box,"other old draft")
    stage="get"
    ctx.ok(not field.Commit())
    ctx.ok(not box:HasFocus())
    ctx.eq(box:GetText(),"third")
    field.frame:Hide()
end)

ct.test("Compact note Escape and Tab, search blur and background focus",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local saved,step,escapes="",0,0
    local note=assert(lib.NewControl(UIParent,{kind="text",get=function()return saved end,
        escape=function()escapes=escapes+1 end,set=function(v)saved=v end,nextField=function(n)step=n end}))
    local search=assert(lib.NewControl(UIParent,{kind="search",live=false,
        get=function()return "" end,set=function()error("unexpected commit")end}))
    local box=note.inputs.value
    assert(note.Focus())
    typeDraft(box,"draft")
    search.Blur()
    ctx.ok(box:HasFocus())
    box:GetScript("OnEscapePressed")(box)
    ctx.eq(escapes,1)
    ctx.eq(saved,"")
    ctx.eq(box:GetText(),"")
    ctx.ok(not box:HasFocus())
    assert(note.Focus())
    typeDraft(box,"done")
    box:GetScript("OnTabPressed")(box)
    ctx.eq(step,1)
    ctx.eq(saved,"done")
    ctx.ok(not box:HasFocus())
    assert(search.Focus())
    typeDraft(search.inputs.value,"query")
    search.Blur()
    ctx.ok(not search.inputs.value:HasFocus())
    ctx.eq(search.inputs.value:GetText(),"query")
    note.frame:Hide()
    search.frame:Hide()
end)

ct.test("Visibility checks cannot transfer a draft before or after validation",function(ctx)
    local f,owner,stage,writes=nil,"A",nil,0
    f=assert(LibStub("LibThatThat-1.0").NewFieldRow(UIParent,{title="Item",scope=function()return owner end,
        get=function()return "" end,set=function()writes=writes+1 end,
        visible=function()
            if stage=="start" then stage=nil;owner="B";f.Refresh()
            elseif stage=="end" then stage=nil;owner="C" end
            return true
        end,
        validate=function()
            if stage=="late" then stage="end" end
            ctx.ok(not f.Commit())
            return true
        end}))
    f.Layout(300)
    for _,phase in ipairs({"start","late","stable"}) do
        assert(f.Focus())
        assert(f.InsertLink("practice"))
        stage=phase
        ctx.eq(f.Commit(),phase=="stable")
    end
    ctx.eq(writes,1)
    f.frame:Hide()
end)
