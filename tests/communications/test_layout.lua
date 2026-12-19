-- Real pinned host previews. Coordinates in UIParent units from the upper left.
local ct=...
local function box(frame)
    local scale=frame:GetEffectiveScale()/UIParent:GetEffectiveScale()
    return {x=frame:GetLeft()*scale,y=UIParent:GetHeight()-frame:GetTop()*scale,
        w=frame:GetWidth()*scale,h=frame:GetHeight()*scale}
end
local function overlap(a,b)
    return a.x<b.x+b.w and b.x<a.x+a.w and a.y<b.y+b.h and b.y<a.y+a.h
end
ct.test("UX-5 actual preview bounds and guard priority",function(ctx)
    local name={ClosestVendorSampleToast="cv",DontDoThatToast="ddt"}
    local function preview()
        for _,cmd in ipairs({"/cvn preview notice","/ddt preview toast","/kt preview toast"}) do ctx.slash(cmd) end
    end
    local function measure()
        local frames={}
        for _,f in ipairs({UIParent:GetChildren()}) do
            if f:IsVisible() and f:GetNumPoints()>0 then
                local point,_,_,_,y=f:GetPoint()
                local key=name[f:GetName()]
                if not key and point=="TOP" and y==-140 and f:GetWidth()==280 then key="kt" end
                if key then frames[key]=f end
            end
        end
        return box(assert(frames.kt,"KT")),box(assert(frames.ddt,"DDT")),box(assert(frames.cv,"CV"))
    end
    local ddt=LTTObserved.DontDoThat
    preview()
    ctx.advance(.25)
    local kt,d,cv=measure()
    for _,pair in ipairs({{kt,140,280,52},{d,160,320,75},{cv,200,280,71}}) do
        local b=pair[1]
        assert(math.abs(b.y-pair[2])<.1 and b.w==pair[3] and math.ceil(b.h)==pair[4],
            ("unexpected bounds %.2f %.2f %.2f %.2f"):format(b.x,b.y,b.w,b.h))
    end
    assert(overlap(kt,d) and overlap(cv,d) and not overlap(kt,cv),"lost original pair of overlaps")
    local config=ddt.Style.Profile().toast
    ctx.eq(config.point,nil)
    config.point={point="TOP",relPoint="TOP",x=0,y=-288}
    ddt.Toast.Refresh()
    local function trial()
        local a,b,c=measure()
        assert(math.abs(b.y-288)<.1 and not overlap(a,b) and not overlap(c,b) and not overlap(a,c))
    end
    trial()
    preview();ctx.advance(.1);trial()
    ctx.advance(.15);trial()
    -- A deliberate custom overlap survives refresh. Never move the other two.
    config.point={point="TOP",relPoint="TOP",x=0,y=-140}
    ddt.Toast.Refresh()
    local a,b,c=measure()
    assert(overlap(a,b) and config.point.y==-140)
    ctx.eq(a.y,kt.y);ctx.eq(c.y,cv.y)
    ctx.reload()
    ddt=LTTObserved.DontDoThat
    config=ddt.Style.Profile().toast
    ctx.eq(config.point.y,-140)
    preview();ctx.advance(.25)
    a,b,c=measure()
    assert(overlap(a,b) and config.point.y==-140)
    ddt.Toast.ResetPosition()
    ctx.eq(config.point,nil)
    ddt.Toast.Refresh()
    a,b,c=measure()
    ctx.eq(a.y,kt.y);ctx.eq(b.y,d.y);ctx.eq(c.y,cv.y)
    assert(ddt.Toast.HideSample())
    assert(not DontDoThatToast:IsVisible())
    assert(ddt.Toast.ShowSample({tier="defer"},"Sample"))
    assert(ddt.Toast.Show({tier="defer"},"Actual warning"))
    assert(not ddt.Toast.HideSample() and DontDoThatToast:IsShown())
    -- Pin a host gap. A second sample can replace a live warning on this revision.
    assert(ddt.Toast.ShowSample({tier="defer"},"Later sample") and ddt.Toast.HideSample(),
        "DDT now protects live notices from later samples. Update the adoption report.")

    local cvStyle=LTTObserved.ClosestVendor.Presentation
    for _,existing in ipairs({true,false}) do
        local cfg={autoNotice=false,remindSound="none"}
        cvStyle.Migrate(cfg,existing)
        ctx.eq(cfg.notificationStyle,existing and "warning" or "toast")
        cvStyle.Migrate(cfg,true)
        ctx.eq(cfg.notificationStyle,existing and "warning" or "toast")
        ctx.eq(cfg.autoNotice,false);ctx.eq(cfg.remindSound,"none")
        cfg.notificationStyle=existing and "toast" or "warning"
        cvStyle.Migrate(cfg,existing)
        ctx.eq(cfg.notificationStyle,existing and "toast" or "warning")
    end
    local alert,chat,audio,display=ddt.Alert,0,0,0
    local routes={}
    PlaySound=function(_,channel)routes[#routes+1]=channel or "default";return true end
    LTTObserved.ClosestVendor.Adapter.playSound(8959)
    alert.Resolve=function()return "soundkit",8959 end
    alert.PlaySound("raidwarning",{})
    alert.PlaySound("raidwarning",{alertChannel="SFX"})
    ctx.eq(table.concat(routes,","),"default,Master,SFX")
    alert.Resolve=function(key)if key=="raidwarning" then return "soundkit",8959 end end
    for _,key in ipairs({"none","missing"}) do
        assert(alert.PlaySound(key,{alertChannel="SFX"}))
    end
    ctx.eq(table.concat(routes,","),"default,Master,SFX,SFX,SFX")
    alert.ChatLine=function()chat=chat+1 end
    alert.PlaySound=function()audio=audio+1 end
    alert.ShowVisual=function()display=display+1 end
    alert.Trigger({tier="defer"},"test",{alertsEnabled=false,alertChat=true},100)
    ctx.eq(chat,1);ctx.eq(audio,0);ctx.eq(display,0)
    alert.Trigger({tier="defer"},"second",{alertsEnabled=true,alertChat=false,alertBanner=false},110)
    ctx.eq(chat,1);ctx.eq(audio,1);ctx.eq(display,0)
end)
