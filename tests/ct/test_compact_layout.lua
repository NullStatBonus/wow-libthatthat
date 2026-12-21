local ct=...

ct.test("layout/heading settings show one page title across both navigation breakpoints",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function render() return 80 end
    local win=assert(lib.NewSettingsWindow({app="Layout",title="Fixture",native=true,pages={
        {id="home",title="Home",render=render},
        {id="advanced",title="Advanced",help="Keep this help",render=render}}}))
    assert(win.Open("advanced"))
    for _,size in ipairs({{940,600},{579,410},{580,410},{580,409},{340,300},{940,600}}) do
        win.frame:SetSize(unpack(size))
        assert(win.Refresh())
        local titles=win.picker and win.picker.frame:IsShown() and 1 or 0
        local hints=0
        for _,region in ipairs({win.frame:GetRegions()}) do
            if region.GetText and region:IsShown() then
                if region:GetText()=="Advanced" then titles=titles+1 end
                if region:GetText()=="Keep this help" then hints=hints+1 end
            end
        end
        ctx.eq(titles,1)
        ctx.eq(hints,1)
        ctx.eq(win.id,"advanced")
        if win.picker and win.picker.frame:IsShown() then
            ctx.ok(win.picker.buttons[1]:GetWidth()<=228)
            local text=win.picker.buttons[1].title
            ctx.eq(text:GetText(),"Advanced")
            assert(win.Select("home"))
            ctx.eq(text:GetText(),"Home")
            assert(win.Select("advanced"))
            ctx.eq(text:GetText(),"Advanced")
        end
    end
    win.Close()
end)

ct.test("layout/fields compact fields align at the trailing edge and stack only on narrow rows",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local current="current"
    local function field(kind)
        return assert(lib.NewFieldRow(UIParent,{title="Amount",kind=kind,compact=true,arrows=kind=="money",
            choices={{id="current",title="Current auction price"},{id="median",title=string.rep("Recent median ",8)}},
            get=function()return kind=="choice" and current or 5 end,set=function()error("layout wrote a setting")end}))
    end
    local number,choice,money=field("number"),field("choice"),field("money")
    local indicator=choice.control.indicator
    for _,w in ipairs({690,340,399,400,940}) do
        number.Layout(w)
        choice.Layout(w)
        money.Layout(w)
        local function check(control,max,stacked)
            local _,box,_,x=control:GetPoint()
            local _,_,_,left,y=box:GetPoint()
            ctx.ok(control:GetWidth()<=max)
            ctx.eq(y < -5,stacked)
            if not stacked then ctx.eq(left+x+control:GetWidth(),w) end
        end
        check(number.inputs.value,80,w<400)
        check(choice.control,228,w<400)
        ctx.ok(indicator and indicator:IsShown() and choice.control.indicator==indicator)
        ctx.ok(choice.control.title:GetWidth()<=choice.control:GetWidth()-34)
        ctx.eq(choice.control.title:GetText(),"Current auction price")
        local _,group,_,offset=money.inputs.copper:GetPoint()
        local _,_,_,left,y=group:GetPoint()
        ctx.eq(y < -5,w<400)
        if w>=400 then ctx.eq(left+offset+money.inputs.copper:GetWidth()+28,w) end
    end
    local tooSmall,reason=money.Layout(160)
    ctx.eq(tooSmall,nil)
    ctx.eq(reason,"width")
    current="median"
    choice.Refresh()
    ctx.hover(choice.control)
    ctx.ok(GameTooltip:IsOwned(choice.control))
    ctx.click(choice.control)
    ctx.ok(choice.menu.frame:IsShown())
    ctx.click(choice.control)
    ctx.ok(not choice.menu.frame:IsShown())
    ctx.ok(not GameTooltip:IsOwned(choice.control))
    ctx.hover(choice.control)
    choice.frame:Hide()
    ctx.ok(not GameTooltip:IsOwned(choice.control))
end)

ct.test("layout/actions compact actions stay together at the right and wrap translated buttons",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local calls=0
    local function hit() calls=calls+1 end
    local view=assert(lib.NewWindow({title="Log",compactActions=true,width=940,height=480,
        actions={{title="Select all",run=hit},{title="Copy visible events",run=hit},
            {title="Clear",run=hit}},render=function()return 10 end}))
    view.Open()
    for _,w in ipairs({940,340,940}) do
        view.frame:SetWidth(w)
        view.Refresh()
        local previous,top
        for _,b in ipairs(view.buttons) do
            local _,_,_,x,y=b:GetPoint()
            ctx.ok(x>=12 and x+b:GetWidth()<=w-12)
            if w==940 then ctx.ok(b:GetWidth()<200) end
            if top==y then ctx.ok(x>=previous+6) end
            top,previous=y,x+b:GetWidth()
        end
        ctx.eq(previous,w-24)
    end
    ctx.eq(calls,0)
    view.buttons[1]:Click()
    ctx.eq(calls,1)
    view.Close()
end)
