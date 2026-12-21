local ct=...
local function shared() return LibStub("LibThatThat-1.0") end

ct.test("layout/section-actions sections keep visible, scoped actions together",function(ctx)
    local lib=shared()
    local calls,scope,hide=0,"first",false
    local function action(name)
        return {actions={{title=name,run=function() calls=calls+1 end}},scope=function()return scope end}
    end
    local middle=action("View results")
    middle.visible=function()return not hide end
    local form=assert(lib.NewForm(UIParent,{
        {heading="Current run"},action("Open checklist"),middle,action("Export results"),
        {heading="Start a run"},action("Import a plan")},nil,{headings="rule",actions="flow"}))
    for _,w in ipairs({600,340,320,180,600}) do
        assert(form.Refresh(w))
        local rows=form.rows
        ctx.ok(rows[1].rule:IsShown())
        local _,_,_,x,y=rows[2].frame:GetPoint()
        local _,_,_,last,top=rows[4].frame:GetPoint()
        ctx.eq(x,0)
        if w>=320 then
            ctx.eq(top,y)
            ctx.ok(last>rows[2].frame:GetWidth() and last+rows[4].frame:GetWidth()<=w)
        else ctx.ok(top<y,"wrapping") end
        local _,_,_,_,nextY=rows[5].frame:GetPoint()
        ctx.ok(top-nextY>=rows[4].frame:GetHeight()+24,"section spacing")
    end
    ctx.click(form.rows[3].buttons[1])
    ctx.eq(calls,1)
    hide=true
    form.Refresh()
    ctx.ok(not form.rows[3].frame:IsShown())
    local b=form.rows[4].buttons[1]
    b:GetScript("OnMouseDown")(b)
    scope="second"
    form.Refresh()
    b:Click()
    ctx.eq(calls,1,"old press rejected")
    ctx.click(b)
    ctx.eq(calls,2)
end)

ct.test("layout/quiet-tabs bare Menu and measured tabs preserve focus and direct activation",function(ctx)
    local lib=shared()
    local calls,id=0,1
    local menu=assert(lib.NewControl(UIParent,{kind="button",title="Menu",emphasis="quiet",
        align="left",indicator=true,run=function()calls=calls+1 end}))
    menu.Resize(68,22)
    local b=menu.buttons[1]
    ctx.ok(not b.edges and not b.fill:IsShown() and menu.arrow:IsShown())
    ctx.ok(not b:GetPushedTexture():IsShown() and not b:GetHighlightTexture():IsShown())
    ctx.eq(b.title:GetJustifyH(),"LEFT")
    b:GetScript("OnEnter")(b)
    ctx.ok(b:GetHighlightTexture():IsShown())
    menu.SetDisabled("Busy")
    ctx.ok(not b:GetHighlightTexture():IsShown())
    menu.SetDisabled(nil)
    ctx.ok(b:GetHighlightTexture():IsShown())
    b:Hide()
    ctx.ok(not b:GetHighlightTexture():IsShown())
    menu.Refresh()
    ctx.click(b)
    ctx.eq(calls,1)
    local choices={}
    for i,label in ipairs({"Tuning","Classes (9)","Debug","Long translated label","Warnings","Other"}) do
        choices[i]={id=tostring(i),title=label}
    end
    local view=assert(lib.NewControl(UIParent,{kind="tabs",tabStyle="underline",choices=choices,
        get=function()return tostring(id) end,set=function(key)id=tonumber(key);calls=calls+1 end}))
    local small=view.Refresh(280)
    ctx.ok(small>view.Refresh(600),"long tab set wraps")
    for _,w in ipairs({340,280,600}) do
        view.Refresh(w)
        for i,t in ipairs(view.buttons) do
            local _,_,_,x=t:GetPoint()
            ctx.ok(x>=0 and x+t:GetWidth()<=w)
            ctx.eq(t.mark:IsShown(),i==id)
            ctx.ok(not t.fill:IsShown() and not t:GetHighlightTexture():IsShown())
        end
    end
    ctx.click(view.buttons[3])
    ctx.eq(id,3)
    ctx.ok(view.buttons[3].mark:IsShown() and not view.buttons[1].mark:IsShown())
    ctx.eq(calls,2)
    ctx.ok(not view.frame:IsKeyboardEnabled())
end)

ct.test("layout/outcomes verdict marks and mixed progress remain legible without the panel",function(ctx)
    local lib=shared()
    local hit=0
    local button=assert(lib.NewControl(UIParent,{kind="button",title="Fail",accent={1,.3,.3},
        run=function()hit=hit+1 end}))
    button.Resize(68,26)
    button.SetOpacity(0,.7,1,0)
    local mark=button.buttons[1].accent
    ctx.ok(mark and mark:IsVisible())
    ctx.eq(mark:GetHeight(),2)
    ctx.ok(math.abs(mark:GetAlpha()-.7)<.01)
    ctx.click(button.buttons[1])
    ctx.eq(hit,1)
    local progress=assert(lib.NewProgress(UIParent))
    local first={base={.2,.2,.2},parts={{fraction=.5,color={0,1,0}},{fraction=.5,color={1,0,0}}}}
    local second={base={.2,.2,.2},parts={}}
    local h=assert(progress.RenderSegments(300,"1 failed · 2 of 4 checked",{first,second},200))
    local a,b=progress.frame:GetChildren()
    ctx.eq(a:GetHeight(),3)
    ctx.eq(a:GetWidth(),149)
    ctx.eq(a.parts[1]:GetWidth(),74.5)
    ctx.eq(a.parts[2]:GetWidth(),74.5)
    ctx.ok(not progress.fill:IsShown() and b:IsShown() and h>=22)
    ctx.eq(progress.RenderSegments(300,"bad",{{base={1,0,0},parts={{fraction=2,color={0,0,0}}}}}),nil)
    ctx.eq(progress.label:GetText(),"1 failed · 2 of 4 checked")
    assert(progress.RenderSegments(280,"done",{second}))
    ctx.ok(not b:IsShown() and not a.parts[1]:IsShown())
    assert(progress.Render(280,"Scan",1,2))
    ctx.ok(not a:IsShown() and progress.fill:IsShown())
    ctx.eq(progress.fill:GetWidth(),140)
end)

ct.test("layout/plain-tracker selection leaves clear gutters and dragging suppresses routing",function(ctx)
    local lib=shared()
    local drag,click=0,0
    local data={{id="one",title="Selected",expand={title="Expand",expanded=false}}}
    local t=assert(lib.NewTracker(UIParent,{rowHeight=20,search=false,fit=true,expandIcon="plain",
        items=function()return data end,selected=function()return "one" end,expand=function()end,
        select=function()click=click+1 end,onDragStart=function()drag=drag+1;return true end,
        onDragStop=function()drag=drag+1 end}))
    assert(t.Refresh(300,120))
    local row=t.rows[1]
    local _,_,_,x=row.title:GetPoint()
    ctx.ok(x>=8)
    ctx.eq(#row.expand.swatches,2)
    ctx.ok(not row.expand.fill:IsShown() and not row.expand.hover:IsShown())
    local side=row.expand
    side:GetScript("OnEnter")(side)
    ctx.ok(side.hover:IsShown())
    data[1].expand.disabledReason="Busy"
    t.Refresh(300,120)
    ctx.ok(not side.hover:IsShown())
    data[1].expand.disabledReason=nil
    t.Refresh(300,120)
    ctx.ok(side.hover:IsShown())
    side:GetScript("OnLeave")(side)
    ctx.ok(not side.hover:IsShown())
    row:GetScript("OnMouseDown")(row)
    row:GetScript("OnDragStart")(row)
    row:GetScript("OnDragStop")(row)
    row:Click()
    ctx.eq(drag,2)
    ctx.eq(click,0)
    row:GetScript("OnMouseDown")(row)
    ctx.click(row)
    ctx.eq(click,1)
    local v=assert(lib.NewScrollArea(UIParent))
    for _,extent in ipairs({110,48.25,48}) do
        v.Refresh(300,48,extent)
        ctx.eq(v.frame.ScrollBar:IsShown(),extent>49)
    end
end)

ct.test("layout/profile-display personal names share a display without switching stored keys",function(ctx)
    local lib=shared()
    local old={GetRealmName,UnitName,UnitNameUnmodified,RegionalUniqueNamesEnabled}
    GetRealmName=function()return "" end
    UnitNameUnmodified=function() return "First","Last" end
    RegionalUniqueNamesEnabled=function()return true end
    local name="First Last"
    local raw=name.." - PvE"
    ctx.eq(lib.ProfileDisplayName(raw,raw),name)
    ctx.eq(lib.ProfileDisplayName("First-Last","First-Last"),name)
    ctx.eq(lib.ProfileDisplayName("Raid - PvE",raw),"Raid - PvE")
    ctx.eq(lib.ProfileDisplayName(raw,raw,{[name]=true}),raw)
    ctx.eq(lib.ProfileDisplayName("Raid|A",raw),"Raid||A")
    GetRealmName=function()return "Realm" end
    UnitName=function()return "First" end
    ctx.eq(lib.ProfileDisplayName("First-Realm","First-Realm"),"First - Realm")
    GetRealmName,UnitName,UnitNameUnmodified,RegionalUniqueNamesEnabled=unpack(old,1,4)
end)

ct.test("layout/question-order reason first with zero, one or two summary lines",function(ctx)
    local dialog=assert(shared().NewConfirmation(UIParent))
    local count=0
    local request={reasonFirst=true,title="Frost Nova",label="Wait",reason="Low value",
        confirmTitle="Buy anyway",confirm=function()count=count+1 end}
    local previous=0
    for _,summary in ipairs({false,"Earn back","Earn back\nMount fund"}) do
        request.summary=summary or nil
        assert(dialog.Open(request))
        ctx.ok(dialog.frame:GetHeight()>previous)
        previous=dialog.frame:GetHeight()
        ctx.ok(dialog.cancel:GetWidth()+dialog.confirm:GetWidth()<dialog.frame:GetWidth()-60)
        ctx.click(dialog.cancel)
    end
    ctx.eq(count,0)
    request.reasonFirst=nil
    request.summary=nil
    ctx.eq(dialog.Open(request),nil)
end)

ct.test("layout/layout-scope author order and form choices are local to the window",function(ctx)
    local lib=shared()
    local function page(key)
        local function cmd()
            return {actions={{title="Open",run=function()end}}}
        end
        return assert(lib.NewFormPage({id=key,title=key,items={{heading="Commands"},cmd(),cmd()}}))
    end
    local items={page("about"),page("quests")}
    local spec={native=true,app="Example",title="Example",pages=items,pageOrder="given",
        formLayout={headings="rule",actions="flow",maxWidth=290}}
    local a=assert(lib.NewSettingsWindow(spec))
    local b=assert(lib.NewSettingsWindow({native=true,app="Other",title="Other",pages={page("home")}}))
    assert(a.Open())
    ctx.eq(a.id,"about")
    ctx.ok(a.form.rows[1].rule:IsVisible())
    ctx.eq(a.form.frame:GetWidth(),290)
    local _,_,_,ax,ay=a.form.rows[2].frame:GetPoint()
    local _,_,_,bx,by=a.form.rows[3].frame:GetPoint()
    ctx.ok(ax<bx and ay==by)
    assert(b.Open())
    ctx.ok(b.form.frame:GetWidth()>290)
    local _,_,_,_,y=b.form.rows[2].frame:GetPoint()
    local _,_,_,_,z=b.form.rows[3].frame:GetPoint()
    ctx.ok(z<y)
    assert(a.Select("quests"))
    ctx.eq(a.form.frame:GetWidth(),290)
    ctx.eq(items[1].id,"about")
    a.Close()
    b.Close()
    spec.formLayout.maxWidth=10
    local result,why=lib.NewSettingsWindow(spec)
    ctx.eq(result,nil)
    ctx.eq(why,"formLayout")
end)
