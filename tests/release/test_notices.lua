local ct=...
local function open(ctx,id)
    ctx.slash("/lttux")
    local ux=ctx.ns.UX
    ux.Select(id)
    return ux,ux.pages[id].form.rows
end

ct.test("silent upgrades, explicit false, missing keys and repeated migration",function(ctx)
    local ux=open(ctx,"Alerts")
    local values={false,true,"missing"}
    local function key(v) if v~="missing" then return v end end
    for _,a in ipairs(values) do
        for _,b in ipairs(values) do
            for _,c in ipairs(values) do
                local old={alertsEnabled=key(a),alertBanner=key(b),alertChat=key(c),alertSound="none"}
                local prefs=ux.Channels("DDT",old,true)
                ctx.eq(prefs.audio,a~=false)
                ctx.eq(prefs.visual,a~=false and b~=false)
                ctx.eq(prefs.recap,c~=false)
                ctx.eq(prefs.sound,"none")
                prefs.audio=false
                ctx.eq(ux.Channels("DDT",{channels=prefs},true).audio,false)
            end
        end
        for _,existing in ipairs({true,false}) do
            local d=ux.Channels("DDT",{},existing)
            ctx.eq(d.style,existing and "warning" or "toast")
            ctx.eq(d.channel,"Master");ctx.eq(d.sound,"raidwarning")
            local c=ux.Channels("CV",{autoNotice=key(a),chat=key(a)},existing)
            ctx.eq(c.recap,a~=false)
            local style=existing and "toast" or "warning"
            ctx.eq(ux.Channels("CV",{notificationStyle=style},existing).style,style)
            ctx.eq(ux.Channels("DDT",{alertStyle=style},existing).style,style)
            ctx.eq(c.channel,nil)
            ctx.eq(c.style,existing and "warning" or "toast")
            ctx.eq(c.audio,a~=false);ctx.eq(c.visual,a~=false)
            c.style="toast"
            ctx.same(ux.Channels("CV",{channels=c},true),c)
            for _,host in ipairs({"CV","KT","DDT"}) do
                local saved=ux.Channels(host,{alertSound="none",toastSound="none",remindSound="none"},existing)
                saved.audio=false
                for _=1,2 do
                    saved=ux.Channels(host,{channels=saved},true)
                    ctx.eq(saved.audio,false);ctx.eq(saved.sound,"none")
                end
            end
        end
        local k=ux.Channels("KT",{toast=key(a),toastSound="missing",toastSoundChannel="SFX"})
        ctx.eq(k.audio,a==true);ctx.eq(k.visual,a==true)
        ctx.eq(k.sound,"missing");ctx.eq(k.channel,"SFX")
        ctx.eq(k.recap,false)
    end
end)

ct.test("one sound per active condition, no replay after scope change or resolution",function(ctx)
    local calls={}
    PlaySound=function(id,route)calls[#calls+1]=id.."/"..route;return true end
    local ux,rows=open(ctx,"Alerts")
    local a=ux.alert
    local function click(row,col)rows[row].buttons[col]:Click() end
    click(8,1);click(8,1)
    ctx.eq(a.count.sound,0);ctx.eq(a.count.visual,0);ctx.eq(a.count.chat,1)
    click(8,3)
    ux.window.Close()
    ctx.eq(a.count.question,1)
    ctx.slash("/lttux")
    click(7,1);a.picker.play:Click()
    ctx.eq(a.count.sound,0)
    click(7,1);click(7,2);a.picker.play:Click()
    ctx.eq(a.count.sound,0);ctx.eq(a.state.sound,"raidwarning")
    click(7,2)
    a.picker.play:Click()
    ctx.eq(a.count.sound,1);ctx.eq(a.count.route,"SFX")
    ctx.eq(a.state.audio,false)
    rows[2].control:Click()
    click(8,1);assert(a.warning())
    rows[2].control:Click();assert(not a.warning())
    click(8,2)
    rows[2].control:Click();rows[3].control:Click()
    rows[5].control:Click();rows[5].menu.buttons[1]:Click();ctx.eq(a.state.style,"toast")
    click(8,1);click(8,1)
    ctx.eq(a.count.visual,2);ctx.eq(a.count.sound,2)
    rows[2].control:Click();assert(not a.queue.clock:GetScript("OnUpdate"))
    rows[2].control:Click()
    click(8,2);click(8,1)
    ctx.eq(a.count.visual,3);ctx.eq(a.count.sound,3)
    ctx.eq(table.concat(calls,","),"8959/SFX,8959/SFX,8959/SFX")
    rows[5].control:Click();rows[5].menu.buttons[2]:Click()
    assert(not a.queue.clock:GetScript("OnUpdate"))
    for _,id in ipairs({"none","missing"}) do
        a.state.sound=id;click(8,2);click(8,1);a.picker.play:Click()
        ctx.eq(#calls,3)
    end
    local failures=0
    PlaySound=function()failures=failures+1;return false end
    a.state.sound="raidwarning";click(8,2);a.picker.play:Click();ctx.eq(failures,1)
    assert(a.picker.reason and a.picker.reason:find("Sound unavailable",1,true))
    local events={}
    local observe,resume=ux.Conditions(function(id)events[#events+1]=id end)
    observe("ammo","A",true);observe(nil);resume("ammo","A")
    observe("ammo","A",true);resume("ammo","B")
    observe("ammo","A");observe("ammo","A")
    observe("new","B",true);resume("new","B");resume("new","B")
    observe("one","B");observe("one","B");observe("two","B")
    ctx.eq(table.concat(events,","),"ammo,new,one,two")
end)

local function bounds(f)
    local s=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
    return {left=f:GetLeft()*s,right=f:GetRight()*s,top=f:GetTop()*s,bottom=f:GetBottom()*s}
end
local function clear(a,b)
    return a.right<=b.left or b.right<=a.left or a.top<=b.bottom or b.top<=a.bottom
end
-- Level 9: with this test at level 11, the file ran longer than the 300 second limit on both clients. It steps through 72 layouts.
-- The test measures LTT's own frames and uses none of Blizzard's code. The other tests here stay at level 11.
ct.test("two and three rendered queues during entry, translation, burst and release",{level=9},function(ctx)
    local ux=open(ctx,"Corners")
    local screenFrame=CreateFrame("Frame",nil,UIParent)
    screenFrame:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",0,0)
    local trial=ux.NoticeTrial(screenFrame)
    for _,screen in ipairs({{1280,900},{940,540},{580,420}}) do
        screenFrame:SetSize(unpack(screen))
        for _,scale in ipairs({.5,1,2}) do
            for _,skip in ipairs({0,1,2,3}) do
                for _,burst in ipairs({false,true}) do
                    local long=burst and "Unzureichende Munition. Besuche einen Händler, um deine Vorräte aufzufüllen."
                    trial.show(scale,long,burst,skip,160)
                    if screen[1]==580 and scale>=1 and skip~=1 then assert(trial.deferred[1]) end
                    for _,seconds in ipairs({0,.1,.15,3.8,4.1}) do
                        if seconds>0 then ctx.advance(seconds) end
                        local w,h=unpack(screen)
                        local boxes={{left=w/2-160,right=w/2+160,top=h/2+80,bottom=h/2-80}}
                        for i,row in ipairs(trial.rows) do
                            local expected=i~=skip and not trial.deferred[i]
                            ctx.eq(row.anchor:IsVisible(),expected)
                            if i~=skip and (i==3 or (scale==1 and w>=940)) then assert(expected) end
                            if expected then
                                local visible=0
                                for _,f in ipairs(row.queue.stack.rows) do
                                    if f:IsVisible() then
                                        visible=visible+1
                                        local b=bounds(f)
                                        assert(b.left>=0 and b.right<=w and b.bottom>=0 and b.top<=h,
                                            ("%dx%d scale %s row %d at %.1f %.1f %.1f %.1f"):format(
                                                w,h,scale,i,b.left,b.right,b.bottom,b.top))
                                        assert(not f:IsMouseEnabled())
                                        for _,other in ipairs(boxes) do assert(clear(b,other),"overlap") end
                                        boxes[#boxes+1]=b
                                    end
                                end
                                if seconds==4.1 or (seconds==3.8 and (not burst or i~=1)) then
                                    ctx.eq(visible,0);assert(not row.queue.clock:GetScript("OnUpdate"))
                                else
                                    ctx.eq(visible,burst and i==1 and seconds~=3.8 and 2 or 1)
                                end
                            end
                        end
                    end
                    trial.cancel()
                    for _,row in ipairs(trial.rows) do
                        assert(not row.anchor:IsVisible() and not row.queue.clock:GetScript("OnUpdate"))
                    end
                end
            end
        end
    end
    screenFrame:SetSize(580,330)
    trial.show(2,"Mehrere\nZeilen\nWarnung",true,nil,160)
    assert(trial.deferred[1] and trial.deferred[2] and not trial.deferred[3])
    ctx.eq(trial.rows[3].queue.stack.rows[1].message:GetText(),"Sample · Save your gold")
    screenFrame:SetSize(580,200)
    trial.show(2,nil,true,nil,160)
    for i,row in ipairs(trial.rows) do
        assert(trial.deferred[i] and not row.anchor:IsVisible() and not row.queue.clock:GetScript("OnUpdate"))
    end
end)
ct.test("prompt stays reachable and cancellation drains the burst queue",function(ctx)
    local ux,rows=open(ctx,"Corners")
    rows[3].buttons[3]:Click()
    local question=ux.noticeQuestion
    rows[4].buttons[2]:Click()
    ctx.advance(.25)
    for _,button in ipairs({question.confirm,question.cancel}) do
        assert(button:IsVisible() and button:IsEnabled())
        for _,row in ipairs(ux.trial.rows) do
            for _,f in ipairs(row.queue.stack.rows) do
                if f:IsVisible() then assert(clear(bounds(button),bounds(f))) end
            end
        end
    end
    question.cancel:Click()
    ctx.advance(6)
    for _,row in ipairs(ux.trial.rows) do
        for _,f in ipairs(row.queue.stack.rows) do assert(not f:IsVisible()) end
    end
end)
