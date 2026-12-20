local ct=...
local function start(ctx)
    ctx.slash("/lttrecovery")
    return ctx.ns.recovery
end
local function choose(ctx,control,index)
    ctx.click(control.buttons[1])
    ctx.click(control.menu.buttons[index])
end
local function step(ctx,v)ctx.click(v.step.buttons[1])end

ct.test("UX31–35 each report has one local recovery path, with an explicit restore before retry",function(ctx)
    local v=start(ctx)
    local frame=v.window.frame
    for i,path in ipairs({"settings","copy","ddt","history","list","notice","preview"}) do
        choose(ctx,v.surface,i)
        ctx.eq(v.path,path)
        for j,fault in ipairs({"missing","failed","older"}) do
            choose(ctx,v.condition,j+1)
            ctx.eq(v.fault,fault)
            ctx.ok(v.status.frame:IsVisible() and not v.primary:IsVisible())
            local message=v.status.message:GetText()
            ctx.ok(message:find("action blocked",1,true))
            ctx.ok(not message:find("exception",1,true))
            ctx.eq(v.step.GetText(),fault=="older" and "Upgrade provider" or "Restore helper")
            step(ctx,v)
            ctx.eq(v.step.GetText(),"Retry")
            ctx.ok(not v.primary:IsVisible())
            step(ctx,v)
            ctx.eq(v.fault,"ready")
            ctx.eq(v.step.GetText(),"Simulate failure")
            ctx.ok(v.primary:IsVisible() and not v.status.frame:IsVisible())
            ctx.eq(v.window.frame,frame)
        end
    end
    v.window.Close()
end)

ct.test("UX33 an in-flight draft stays private and retry never commits a setting",function(ctx)
    local v=start(ctx)
    local draft=v.note.inputs.value
    assert(v.note.Focus())
    ctx.type(draft,"14g")
    step(ctx,v)
    ctx.eq(v.draft,"14g")
    ctx.ok(not draft:HasFocus())
    ctx.ok(not v.note.Focus())
    ctx.eq(v.text.edit:GetText(),"14g")
    ctx.type(v.text.edit,"overwrite")
    ctx.eq(v.text.edit:GetText(),"14g")
    v.window.frame:SetSize(340,270)
    v.window.Refresh()
    step(ctx,v)
    step(ctx,v)
    ctx.eq(draft:GetText(),"14g")
    assert(v.note.Focus())
    ctx.type(draft,"private draft")
    v.window.Close()
    ctx.ok(not draft:HasFocus())
    ctx.slash("/lttrecovery")
    ctx.eq(draft:GetText(),"private draft")
    choose(ctx,v.surface,4)
    ctx.ok(not v.text.edit:GetText():find("private draft",1,true))
    v.window.Close()
end)

ct.test("UX31–33 a failed copy or history view exposes only a selectable redacted snapshot",function(ctx)
    local v=start(ctx)
    for i=2,4 do
        choose(ctx,v.surface,i)
        for j=1,4 do
            choose(ctx,v.condition,j)
            ctx.click(v.select.buttons[1])
            local edit=assert(GetCurrentKeyBoardFocus())
            local value=edit:GetText()
            ctx.ok(value:find("character redacted",1,true))
            ctx.type(edit,"raw text")
            ctx.eq(edit:GetText(),value)
            edit:GetScript("OnEscapePressed")(edit)
            ctx.ok(not edit:HasFocus())
            if v.copy then ctx.ok(not v.copy.IsOpen()) end
        end
    end
    v.window.Close()
end)

ct.test("UX32,34,35 a failed tracker, notice or preview preserves the actionable facts once",function(ctx)
    local v=start(ctx)
    local facts={"Step 2 of 5","18s","Lakeshire"}
    for i=5,7 do
        choose(ctx,v.surface,i)
        step(ctx,v)
        ctx.ok(not v.primary:IsVisible() and not v.select.frame:IsVisible())
        ctx.ok(v.status.message:GetText():find(facts[i-4],1,true))
        step(ctx,v)
        choose(ctx,v.surface,1)
        ctx.ok(v.note.frame:IsVisible())
        ctx.eq(v.step.GetText(),"Simulate failure")
    end
    v.window.Close()
end)

ct.test("Missing multiline does not disable other surfaces or discard an already redacted report",function(ctx)
    -- This substitution only runs inside the disposable CT fixture.
    local lib=LibStub("LibThatThat-1.0")
    local build=lib.NewMultiline
    lib.NewMultiline=nil
    local ok,v=pcall(function()
        local current=start(ctx)
        choose(ctx,current.surface,4)
        ctx.eq(current.fault,"missing")
        ctx.ok(current.status.message:GetText():find("42s confirmed",1,true))
        ctx.ok(not current.select.frame:IsVisible())
        return current
    end)
    lib.NewMultiline=build
    assert(ok,v)
    step(ctx,v)
    step(ctx,v)
    ctx.eq(v.fault,"ready")
    ctx.ok(v.text.frame:IsVisible())
    v.window.Close()
end)

ct.test("A failed tracker factory never substitutes an old renderer or leaks its exception",function(ctx)
    local v=start(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local build=lib.NewTracker
    local attempts=0
    lib.NewTracker=function()attempts=attempts+1;error("private character name")end
    local ok,why=pcall(function()
        choose(ctx,v.surface,5)
        v.window.Refresh()
        v.window.frame:SetSize(350,320)
        v.window.Refresh()
    end)
    lib.NewTracker=build
    assert(ok,why)
    ctx.eq(attempts,1)
    ctx.eq(v.fault,"failed")
    ctx.ok(not v.status.message:GetText():find("private",1,true))
    ctx.eq(v.list,nil)
    step(ctx,v)
    step(ctx,v)
    ctx.ok(v.list.frame:IsVisible())
    v.window.Close()
end)

ct.test("UX33 losing the renderer while editing must release the hidden draft",function(ctx)
    local v=start(ctx)
    assert(v.note.Focus())
    local box=v.note.inputs.value
    ctx.type(box,"old amount")
    local draw=v.note.Refresh
    v.note.Refresh=function()error("settings draw failed")end
    v.window.Refresh()
    v.note.Refresh=draw
    ctx.ok(v.blocked and not box:IsVisible() and not box:HasFocus())
    assert(v.step.Focus(1))
    v.window.Close()
end)
