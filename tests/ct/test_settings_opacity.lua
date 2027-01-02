-- #145: Settings and questions stay readable at a low text opacity.
local ct=...
local function themes(lib,look)
    return assert(lib.NewThemes({look=function() return look end,get=function() return "frostguard" end,set=function() end}))
end
-- The lowest opacity of any text with words that the frame shows.
local function faintest(frame)
    local low,count=1,0
    for _,r in ipairs({frame:GetRegions()}) do
        if r:GetObjectType()=="FontString" and r:IsVisible() and (r:GetText() or "")~="" then
            low,count=math.min(low,(select(4,r:GetTextColor())),r:GetAlpha()),count+1
        end
    end
    for _,child in ipairs({frame:GetChildren()}) do
        if child:IsVisible() then
            local a,n=faintest(child)
            low,count=math.min(low,a),count+n
        end
    end
    return low,count
end
local function readable(ctx,frame,least,note)
    local low,count=faintest(frame)
    ctx.ok(count>=least,(note or "").." only "..count.." texts")
    ctx.ok(low>=.69,(note or "").." text opacity "..low)
end

for _,saved in ipairs({0,.1,.2}) do
    ct.test("text opacity/Settings and questions are readable at "..saved,function(ctx)
        local lib=LibStub("LibThatThat-1.0")
        local look={textOpacity=saved}
        local t=themes(lib,look)
        local form
        local page=assert(lib.NewSettingsWindow({native=true,app="Low",title="Low",style=t.Style(),pages={
            {id="home",title="Home",render=function(body,w)
                form=form or assert(lib.NewForm(body,{{heading="Look"},
                    {kind="range",title="Text",help="Help",min=0,max=100,get=function() return 5 end,set=function() end}}))
                return form.Refresh(w)
            end},{id="more",title="More",render=function() return 10 end}}}))
        assert(page.Open())
        readable(ctx,page.frame,5,"Settings")
        local menu=assert(lib.NewActionMenu(page.frame))
        assert(menu.Open(page.frame,{{id="a",title="A"}},function() end))
        readable(ctx,menu.frame,1,"menu")
        menu.Close()
        -- Another window keeps the look of the player.
        local win=assert(lib.NewWindow({title="Other",style=t.Style(),status=function() return "Ready" end,render=function() return 10 end}))
        win.Open()
        ctx.ok(math.abs(select(4,win.status:GetTextColor())-saved)<.01,"another window changed")
        local request={title="Sell",summary="Sell it?",reason="No refund.",label="Warning",confirmTitle="Sell",confirm=function() end}
        local ask=assert(lib.NewConfirmation(win.frame))
        assert(ask.Open(request))
        readable(ctx,ask.frame,3,"question")
        ask.Close()
        ask=assert(lib.NewConfirmation(UIParent,{style=t.Style()}))
        assert(ask.Open(request))
        readable(ctx,ask.frame,3,"styled question")
        ask.Close()
        local decision=assert(lib.NewWindow({title="Sure?",decision=true,style=t.Style(),status=function() return "Ready" end,render=function() return 10 end}))
        assert(decision.Open())
        readable(ctx,decision.frame,2,"decision")
        decision.Close()
        ctx.eq(look.textOpacity,saved,"the saved value changed");ctx.eq(t.Look().textOpacity,saved)
        -- While Settings is open, the value goes up and down again.
        assert(t.SetLook({textOpacity=.9}));ctx.advance(1)
        ctx.ok(math.abs(faintest(page.frame)-.9)<.01,"a readable value changed "..faintest(page.frame))
        assert(t.SetLook({textOpacity=saved}));ctx.advance(1)
        readable(ctx,page.frame,5,"Settings again")
        page.Close();win.Close()
    end)
end
