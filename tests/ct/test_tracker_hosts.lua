local ct=...

ct.test("UX17 HUD settings and Shift title drag at both review scales",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    for _,scale in ipairs({.75,1.25}) do
        local hud=lib.NewPanel(UIParent)
        hud:SetSize(300,94);hud:SetScale(scale);hud:SetMovable(true)
        local title=lib.NewPanel(hud)
        title:SetPoint("TOPLEFT");title:SetSize(254,40)
        title:EnableMouse(true);title:RegisterForDrag("LeftButton")
        local heading=lib.NewStatus(title)
        heading.frame:SetPoint("TOPLEFT")
        heading.Render(250,"info","Closest Vendor","Trade District")
        local routes=0
        local list=assert(lib.NewTracker(hud,{search=false,fit=true,rowHeight=20,
            items=function()return {{id="a",title="Arrows"},{id="b",title="Repairs"}} end,
            select=function()routes=routes+1 end}))
        list.frame:SetPoint("TOPLEFT",6,-46)
        assert(list.Refresh(288,44))
        local locked,saved,session,saves=true,{point="CENTER",x=0,y=0},nil,0
        local function place(point)
            local p=assert(lib.FitPosition(hud,UIParent,point))
            hud:ClearAllPoints()
            hud:SetPoint(p.point,UIParent,p.point,p.x,p.y)
        end
        local function apply()place(saved)end
        apply()
        local move=assert(lib.NewMove({owner=function()return hud end,
            locked=function()return locked or not not InCombatLockdown()end,
            preview=function(id)session=id;hud:StartMoving()end,
            stop=function()hud:StopMovingOrSizing()end,
            candidate=function()return lib.CapturePosition(hud,UIParent)end,
            commit=function(p)saved=p;saves=saves+1;return true end,
            apply=apply,finish=function()session=nil end}))
        local function cancel()if session then move.Cancel(session) end end
        title:SetScript("OnDragStart",function()if IsShiftKeyDown() then move.Begin() end end)
        title:SetScript("OnDragStop",function()if session then hud:StopMovingOrSizing() end end)
        hud:RegisterEvent("PLAYER_REGEN_DISABLED")
        hud:SetScript("OnEvent",cancel)
        local lock
        local settings=assert(lib.NewDrawer(hud,{back="Back",render=function(body,w)
            lock=lock or assert(lib.NewFieldRow(body,{kind="check",title="Lock position",
                get=function()return locked end,set=function(on)locked=on;if on then cancel() end end}))
            lock.frame:SetPoint("TOPLEFT")
            return lock.Layout(w)
        end}))
        local gear=assert(lib.NewControl(hud,{kind="icon",icon=136243,title="HUD settings",width=32,
            run=function()settings.Open("settings","HUD settings")end}))
        gear.frame:SetScale(math.max(1,1/scale))
        gear.frame:SetPoint("TOPRIGHT")
        local button=gear.buttons[1]
        ctx.eq(button.tip,"HUD settings")
        local k=button:GetEffectiveScale()/UIParent:GetEffectiveScale()
        ctx.ok(button:GetWidth()*k>=24 and button:GetHeight()*k>=24)
        local function drag(shift)
            ctx.modifier("shift",shift)
            title:GetScript("OnDragStart")(title)
            title:GetScript("OnDragStop")(title)
            ctx.modifier("shift",false)
        end
        drag(true);ctx.ok(not session)
        assert(gear.Focus())
        ctx.key(gear.frame,"ENTER")
        ctx.ok(settings.frame:IsVisible())
        ctx.click(lock.control);ctx.click(settings.back)
        drag(false);ctx.ok(not session)
        drag(true);ctx.ok(session)
        place({point="CENTER",x=18,y=11})
        cancel()
        ctx.ok(math.abs(lib.CapturePosition(hud,UIParent).x)<.01)
        drag(true)
        local stale=assert(session)
        ctx.combat(true)
        drag(true)
        ctx.ok(not session)
        ctx.combat(false)
        ctx.ok(not move.Done(stale))
        drag(true)
        place({point="CENTER",x=27,y=4})
        assert(move.Done(session))
        ctx.ok(math.abs(saved.x-27)<.01)
        ctx.eq(saves,1);ctx.eq(routes,0)
        ctx.ok(not list.frame:IsKeyboardEnabled())
        hud:Hide()
    end
end)

ct.test("UX22 category checks follow IDs through scroll, resize, paging and reorder",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local rows,selected,ids,page={},{},{},1
    for i=1,24 do ids[i]="category"..i end
    local function render(body,width)
        for _,row in pairs(rows) do row.frame:Hide() end
        local y=0
        for i=1,12 do
            local id=ids[(page-1)*12+i]
            local row=rows[id] or assert(lib.NewFieldRow(body,{kind="check",title=id,
                get=function()return selected[id] or false end,set=function(value)selected[id]=value end}))
            rows[id]=row
            row.frame:SetPoint("TOPLEFT",0,-y)
            row.frame:Show()
            y=y+row.Layout(width)
        end
        return y
    end
    local function flip(window)
        page=3-page
        window.Refresh()
    end
    local shell=assert(lib.NewWindow({title="Categories",render=function()return 28 end}))
    local picker=assert(lib.NewWindow({title="Choose categories",width=460,height=310,render=render,
        actions={{title="Change page",run=flip}}}))
    shell.Open();picker.Open()
    ctx.click(rows.category1.control)
    ctx.scroll(picker.scroll,-1)
    ctx.ok(picker.scroll:GetVerticalScroll()>0)
    ctx.scroll(picker.scroll,1)
    ctx.click(picker.buttons[1])
    ctx.click(rows.category13.control)
    ids[1],ids[14]=ids[14],ids[1]
    picker.frame:SetSize(340,350)
    picker.Refresh()
    ctx.ok(rows.category1.control:IsVisible() and rows.category1.control:GetChecked())
    ctx.ok(rows.category13.control:GetChecked())
    ctx.click(picker.buttons[1])
    ctx.ok(not rows.category14.control:GetChecked() and not rows.category1.control:IsVisible())
    ctx.ok(selected.category1 and selected.category13)
    ctx.key(picker.frame,"ESCAPE")
    ctx.ok(not picker.frame:IsVisible() and shell.frame:IsVisible())
    ctx.click(shell.close)
end)

ct.test("UX08 sale detail survives sorting, a filtered rescan and recycled rows",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local f=lib.NewPanel(UIParent)
    f:SetPoint("CENTER");f:SetSize(380,280)
    local query,quality,dir,scan,picks="","all","asc",0,0
    local selected,results
    local detail=lib.NewStatus(f)
    detail.frame:SetPoint("TOPLEFT",0,-202)
    local function refresh()
        local rows,record={},nil
        for i=1,24 do
            local row={id=i,title="Ore "..i,profit=(i+scan*5)%25,quality=i%2==0 and "rare" or "common"}
            if selected==i then record=row end
            if row.title:find(query,1,true) and (quality=="all" or quality==row.quality) then rows[#rows+1]=row end
        end
        table.sort(rows,function(a,b)
            if dir=="asc" then return a.profit<b.profit end
            return a.profit>b.profit
        end)
        assert(results.Render(rows,380,160))
        if record then detail.Render(380,"info",record.title,record.profit.."g") end
    end
    results=assert(lib.NewDataTable(f,{columns={{id="title",title="Item"},
        {id="profit",title="Profit",numeric=true,sortable=true}},
        sorted=function()return "profit",dir end,sort=function(_,order)dir=order;refresh()end,
        selected=function()return selected end,select=function(id)selected=id;picks=picks+1;refresh()end}))
    results.frame:SetPoint("TOPLEFT",0,-36)
    local search=assert(lib.NewControl(f,{kind="search",get=function()return query end,
        set=function(value)query=value;refresh()end}))
    search.frame:SetPoint("TOPLEFT")
    local filter=assert(lib.NewControl(f,{kind="dropdown",choices={{id="all",title="All"},{id="rare",title="Rare"}},
        get=function()return quality end,set=function(value)quality=value;refresh()end}))
    filter.frame:SetPoint("TOPRIGHT")
    refresh()
    ctx.type(search.inputs.value,"Ore 1")
    ctx.eq(query,"Ore 1")
    ctx.click(results.buttons[1])
    ctx.eq(selected,1)
    ctx.click(results.headerControls.profit.buttons[1])
    ctx.eq(dir,"desc")
    ctx.eq(results.buttons[1].cells[1]:GetText(),"Ore 19")
    ctx.ok(not results.buttons[1]:IsMouseWheelEnabled())
    ctx.scroll(results.scroll,-1)
    ctx.ok(results.scroll:GetVerticalScroll()>0)
    ctx.click(filter.buttons[1]);ctx.click(filter.menu.buttons[2])
    ctx.eq(quality,"rare")
    scan=1;refresh()
    ctx.eq(detail.message:GetText(),"Ore 1 · 6g")
    ctx.click(filter.buttons[1]);ctx.click(filter.menu.buttons[1])
    ctx.eq(selected,1);ctx.eq(picks,1)
    ctx.eq(detail.message:GetText(),"Ore 1 · 6g")
    f:Hide()
end)
