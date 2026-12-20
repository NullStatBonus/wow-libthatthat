local ct=...

ct.test("UX14 vendor disclosure survives provider navigation and appearance reuses an inert row",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local fold,card,preview,live
    local expanded,writes=false,0
    local function row(body,sample)
        return assert(lib.NewControl(body,{kind="row",title="Sell copper",width=300,
            disabled=function() if sample then return "Sample only" end end,
            run=function()writes=writes+1 end}))
    end
    local providers=assert(lib.NewFeaturePage({{id="provider",title="Price data",description="Configure source"}}))
    local win=assert(lib.NewSettingsWindow({native=true,app="VendorFixture",title="Vendor",pages={
        {id="home",title="Home",render=function(body)
            live=live or row(body,false)
            return live.Refresh()
        end},
        {id="vendors",title="Vendors",render=function(body,width)
            fold=fold or assert(lib.NewControl(body,{kind="disclosure",title="Junk protection",
                get=function()return expanded end,set=function(state)expanded=state end}))
            return fold.Refresh(width)
        end},
        {id="integrations",title="Integrations",render=function(body,width,view)
            local height=providers(body,width,view)
            card=body:GetChildren()
            return height
        end},
        {id="provider",title="Price data",render=function()return 30 end},
        {id="appearance",title="Appearance",render=function(body)
            preview=preview or row(body,true)
            return preview.Refresh()
        end},
    }}))
    assert(win.Open("vendors"))
    fold.buttons[1]:Click()
    ctx.ok(expanded)
    fold.buttons[1]:Click()
    ctx.ok(not expanded)
    assert(win.Select("integrations"))
    card:Click()
    ctx.eq(win.id,"provider")
    assert(win.Select("vendors"))
    ctx.eq(fold.buttons[1].title:GetText(),"+ Junk protection")
    assert(win.Select("home"))
    live.buttons[1]:Click()
    ctx.eq(writes,1)
    assert(win.Select("appearance"))
    ctx.eq(preview.buttons[1].title:GetText(),live.buttons[1].title:GetText())
    ctx.eq(preview.frame:GetWidth(),live.frame:GetWidth())
    ctx.eq(preview.buttons[1].reason,"Sample only")
    preview.buttons[1]:Click()
    ctx.eq(writes,1)
    win.Close()
end)
