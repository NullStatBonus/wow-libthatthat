local ct=...
local widths={940,340,580,399,400,940}
local choices={{id="bell",title="Bell"},{id="mute",title="Silent",silent=true}}

ct.test("layout/command-fit forms wrap measured actions and preserve one enabled dispatch",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local n,block=0,false
    local function hit() n=n+1 end
    local function locked() return block and "Unavailable" end
    local form=assert(lib.NewForm(UIParent,{
        {actions={{title="Open",run=hit,disabled=locked}}},
        {actions={{title="Create a new profile",run=hit},{title=string.rep("Translated ",6),run=hit},{title="Close",run=hit}}},
        {kind="choice",title="Cue",choices=choices,get=function()return "bell" end,set=error},
    }))
    for _,w in ipairs(widths) do
        form.Refresh(w)
        local first=form.rows[1].buttons[1]
        ctx.ok(first:GetWidth()<=112,"short action")
        local _,_,_,x=first:GetPoint()
        ctx.eq(x+first:GetWidth(),w)
        local r=form.rows[2]
        local right,bottom,top=0,0
        for _,b in ipairs(r.buttons) do
            local _,_,_,bx,by=b:GetPoint()
            ctx.ok(bx>=0 and bx+b:GetWidth()<=w and b:GetWidth()<=228)
            ctx.ok(-by>=bottom or (by==top and bx>=right+6),"action overlap")
            bottom,top,right=-by+b:GetHeight(),by,bx+b:GetWidth()
            ctx.ok(bottom<=r.frame:GetHeight())
            ctx.ok(b.title:GetStringHeight()+8<=b:GetHeight(),"translation fits")
        end
        ctx.eq(right,w)
        local c=form.rows[3].control
        ctx.ok(c.indicator and c:GetWidth()<=228)
    end
    ctx.eq(n,0)
    local b=form.rows[1].buttons[1]
    ctx.click(b)
    block=true
    form.Refresh()
    b:Click()
    ctx.eq(n,1)
end)

ct.test("layout/sound-fit channel labels, compact sample and silent route stay synchronized",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local state={sound="bell",channel="effects",enabled=true}
    local plays,writes=0,0
    local fail=false
    local cfg={samples={{id="only",title="Frost Nova",text="Trainer"}},
        sounds=choices,channels={{id="effects",title="Effects"},{id="master",title="Master"}},
        get=function(k)return state[k] end,set=function(k,v) state[k]=v;writes=writes+1 end,
        strings={channel="Volume channel",sound="Reminder cue"},
        play=function(id,ch)
            ctx.eq(id,"bell");ctx.eq(ch,"effects");plays=plays+1
            if fail then return false,string.rep("Unavailable ",9) end
        end,
        preview=function(sample)ctx.eq(sample.id,"only")end}
    local example=assert(lib.NewNotificationPreview(UIParent,cfg))
    local v=example.audio
    for _,w in ipairs(widths) do
        example.Refresh(w)
        ctx.ok(not example.rows.sample or not example.rows.sample.frame:IsShown(),"hide single sample")
        ctx.ok(example.preview:GetWidth()<=228)
        local labels={}
        for _,r in ipairs({v.frame:GetRegions()}) do
            if r.GetText and r:IsShown() then labels[r:GetText() or ""]=true end
        end
        ctx.ok(labels["Volume channel"] and labels["Reminder cue"],"both fields have names")
        local _,_,_,sx,sy=v.sound.frame:GetPoint()
        local _,_,_,px,py=v.button.frame:GetPoint()
        local _,_,_,cx,cy=v.channel.frame:GetPoint()
        ctx.ok(sx>=0 and cx>=0 and px>=0)
        ctx.ok(v.sound.control:GetWidth()<=228 and v.channel.control:GetWidth()<=228)
        ctx.ok(v.play:GetWidth()<=110 and px+v.play:GetWidth()<=w)
        ctx.ok(px>=sx+v.sound.control:GetWidth()+6 or -py>=-sy+v.sound.frame:GetHeight())
        ctx.ok(-cy>=-py+v.button.frame:GetHeight())
        ctx.ok(-cy+v.channel.frame:GetHeight()<=v.frame:GetHeight())
        if w>=580 then
            ctx.eq(sx+v.sound.control:GetWidth(),cx+v.channel.control:GetWidth())
        end
    end
    ctx.eq(writes,0)
    ctx.click(v.play)
    ctx.click(v.sound.control)
    ctx.click(v.sound.menu.buttons[2])
    ctx.eq(writes,1)
    ctx.ok(not v.play:IsEnabled() and not v.channel.control:IsEnabled())
    v.play:Click()
    ctx.eq(plays,1)
    ctx.eq(state.channel,"effects")
    ctx.click(v.sound.control)
    ctx.click(v.sound.menu.buttons[1])
    ctx.ok(v.channel.control:IsEnabled())
    ctx.click(example.preview)
    local reflows=0
    fail=true
    cfg.reflow=function() reflows=reflows+1;example.Refresh() end
    local before=example.Refresh(340)
    ctx.click(v.play)
    ctx.eq(reflows,1)
    ctx.ok(v.reason and example.frame:GetHeight()>before)
    local _,_,_,_,ay=v.frame:GetPoint()
    local _,_,_,_,py=example.preview:GetPoint()
    ctx.ok(-py>=-ay+v.frame:GetHeight())
    fail=false
    ctx.click(v.play)
    ctx.eq(v.reason,nil)
    ctx.eq(example.frame:GetHeight(),before)
    cfg.strings.play=string.rep("Audition ",4)
    cfg.strings.channel=string.rep("Output channel ",8)
    local translated=assert(lib.NewSoundPicker(UIParent,cfg))
    for _,w in ipairs({340,180,580,940}) do
        translated.Refresh(w)
        local _,_,_,px,py=translated.button.frame:GetPoint()
        local _,_,_,_,cy=translated.channel.frame:GetPoint()
        ctx.ok(px>=0 and px+translated.play:GetWidth()<=w)
        ctx.ok(-py+translated.play:GetHeight()<=-cy)
        ctx.ok(translated.play:GetWidth()<=228)
    end
end)

ct.test("layout/trigger-fit a large parent does not stretch ordinary controls or their menus",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local count=0
    local function run() count=count+1 end
    local b=assert(lib.NewControl(UIParent,{kind="button",title="Run",run=run}))
    local d=assert(lib.NewControl(UIParent,{kind="dropdown",choices=choices,
        get=function()return "bell" end,set=run}))
    for _,w in ipairs({228,229,340,580,940}) do
        b.Refresh(w)
        d.Refresh(w)
        ctx.ok(b.buttons[1]:GetWidth()<=112 and d.buttons[1]:GetWidth()<=228)
        ctx.click(d.buttons[1])
        ctx.ok(d.menu.frame:GetWidth()<=228)
        ctx.click(d.buttons[1])
        ctx.ok(not d.menu.frame:IsVisible())
    end
    ctx.eq(count,0)
    assert(b.Focus())
    ctx.key(b.frame,"ENTER")
    ctx.eq(count,1)
    local status=lib.NewStatus(UIParent)
    status.Render(940,"warning","Preview","Busy","Retry",run)
    ctx.ok(status.button:GetWidth()<=110)
    local actions=lib.NewActions(UIParent,940,{{id="go",title="Go",run=run}})
    ctx.ok(actions.buttons.go:GetWidth()<=110)
    local win=assert(lib.NewWindow({width=940,height=400,title="Report",render=function()return 20 end,
        actions={{title="Copy",run=run}}}))
    win.Open()
    ctx.ok(win.buttons[1]:GetWidth()<=120)
    win.Close()
end)
