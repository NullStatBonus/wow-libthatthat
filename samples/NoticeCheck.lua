-- Five fictional owners. No sound, purchases, reset calls or saved state.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local messages={
    {"DDT · Optional · Frost Nova","Rank 1 already roots enemies for as long.",135848},
    {"KT · Keep · Arcanite Bar","20 in bags for Blacksmithing.",134412},
    {"CV · Low ammo","200 arrows left. Visit a vendor.",132382},
    {"ST · Excluded from sale","20 Arcanite Bars are protected.",134412},
    {"CT · Plan paused","Three checks remain.",134939},
}
local spells={
    {title="Frost Nova · Rank 2",icon=135848,reason="The root lasts just as long at Rank 1. Save 18s if you only need control."},
    {title="Ice Barrier · Rank 1",icon=135988,reason="A defensive shield. Learn it if you plan to fight alone."},
}
local function at(frame,x,y)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT",x,-y)
end
local function button(parent,title,run,primary,disabled,scope)
    return assert(lib.NewControl(parent,{kind="button",title=title,run=run,
        emphasis=not primary and "secondary" or nil,disabled=disabled,scope=scope}))
end

-- Each owner knows its own item through terminal events, including parent hide.
local function owner(parent,message,refresh)
    local anchor=CreateFrame("Frame",nil,parent)
    local s={anchor=anchor}
    local function notify(item,event)
        if event=="show" then s.item=item
        elseif s.item==item then
            s.item=nil
            if event=="expire" then refresh() end
        end
    end
    s.queue=assert(lib.NewToastQueue(anchor,240,1,{duration=5,notify=notify}))
    s.close=assert(lib.NewCloseButton(anchor,{onClose=function()s.queue.Cancel();refresh()end}))
    function s.deliver()
        if s.item then return false end
        return s.queue.Push({title=message[1],subtitle=message[2],icon=message[3]})
    end
    function s.draw(w,y,held)
        -- Keep the timer running while a question owns the screen.
        anchor:SetAlpha(held and 0 or 1)
        s.close:SetShown(s.item~=nil and not held)
        if not s.item or held then return y end
        at(anchor,0,y)
        local h=s.queue.Refresh(w-38)
        anchor:SetSize(w,h)
        return y+h+6
    end
    return s
end

-- Each detail has an independent lifetime and Escape handler.
local function detail(parent,caption,refresh,render)
    local mount=CreateFrame("Frame",nil,parent)
    mount:SetSize(240,140)
    local drawer=assert(lib.NewDrawer(mount,{back=caption,render=render,closed=refresh}))
    function drawer.place(w,y)
        if not drawer.frame:IsShown() then return y end
        at(mount,0,y)
        mount:SetWidth(w)
        drawer.Refresh()
        return y+mount:GetHeight()+6
    end
    return drawer
end

local function practice()
    local t={index=1,open=true}
    local v={page="notices",trainer=t,slots={},cues=0,calls=0}
    local function refresh()
        if v.window.frame:IsVisible() then v.window.Refresh() end
    end
    local function held()return v.question or v.pending end
    local function available()
        return t.open and not t.filtered and not t.disabled and not (t.warning and t.warning.frame:IsShown())
    end
    local function restorePin()
        local id=v.resumePin
        v.resumePin=nil
        if id==t.index and t.open and not t.filtered and v.window.frame:IsVisible() then v.explanation.Open(id,"Pinned") end
    end
    local function expire()
        v.resumePin=nil
        if v.question then v.dialog.Close() end
        v.preview.Close()
        v.explanation.Close()
        t.warning.Close()
        v.result=nil
    end
    local function clear()
        expire()
        for _,slot in ipairs(v.slots) do slot.queue.Cancel() end
    end
    local function ask()
        if held() or not available() then return end
        v.preview.Close()
        local id=t.index
        local spell=spells[id]
        local q={subject=spell.title,title="Learn "..spell.title.."?",summary="One rank · Mage trainer",total="Total cost · 18s",
            label="Optional upgrade",reason=spell.reason,confirmTitle="Learn once",cancelTitle="Cancel"}
        function q.canConfirm()
            return v.question==q and available() and id==t.index,"Trainer selection changed."
        end
        function q.confirm()
            if not q.canConfirm() then return end
            v.question,v.pending=nil,q
            v.calls=v.calls+1
            refresh()
        end
        function q.cancel()
            if v.question==q then v.question=nil;restorePin();refresh() end
        end
        v.question=q
        local shown,why=v.dialog.Open(q)
        if not shown then
            v.question=nil
            v.result=why=="busy" and "Answer the other question, then review training again."
                or "Review unavailable. Try again."
        else
            v.result=nil
            if v.explanation.frame:IsShown() then v.resumePin=id;v.explanation.Close() end
        end
        refresh()
    end
    local function settle(success)
        if not v.pending then return end
        v.result=v.pending.subject..(success and " learned in the sample." or " declined in the sample.")
        v.pending=nil
        restorePin()
        refresh()
    end
    local function pin()
        if v.explanation.frame:IsShown() then v.explanation.Close();return end
        if held() or t.filtered or not t.open then return end
        local id=v.page=="trainer" and t.index or 1
        v.explanation.Open(id,"Pinned")
        refresh()
    end
    local function preview()
        if v.preview.frame:IsShown() then v.preview.Close();return end
        if held() then return end
        for _,slot in ipairs(v.slots) do if slot.item then return end end
        v.preview.Open(v.page,"Sample")
        refresh()
    end
    local function deliver(count,again)
        v.preview.Close()
        if again then v.slots[1].queue.Cancel() end
        for i=1,count do
            if v.slots[i].deliver() and not v.muted and not held() then v.cues=v.cues+1 end
        end
        refresh()
    end
    local function build(parent)
        v.nav=assert(lib.NewControl(parent,{kind="tabs",minWidth=130,
            choices={{id="notices",title="Notices"},{id="trainer",title="Trainer"}},
            get=function()return v.page end,set=function(page)
                if page==v.page then return end
                clear()
                v.page=page
                t.open,t.index,t.filtered,t.disabled=true,1,nil,nil
                refresh()
            end}))
        v.dialog=assert(lib.NewConfirmation(v.window.frame))
        v.state=lib.NewStatus(parent)
        v.ask=button(parent,"Ask to train",ask,true,function()
            if held() then return "Finish this attempt first." end
            if not available() then return "No available spell." end
        end)
        v.sample=button(parent,"Start sample",preview)
        local function pending()return v.pending end
        v.observe=button(parent,"Observe success",function()settle(true)end,true,nil,pending)
        v.refuse=button(parent,"Simulate refusal",function()settle(false)end,false,nil,pending)
        v.explanation=detail(parent,"Close",refresh,function(body,w,id)
            local note=v.reason or lib.NewStatus(body)
            v.reason=note
            at(note.frame,0,0)
            return note.Render(w,"warning",spells[id].title,spells[id].reason)
        end)
        v.preview=detail(parent,"Close",refresh,function(body,w,page)
            local sample=page=="trainer" and {title="Optional",subtitle="Keep your gold for the next rank.",icon=135848}
                or {title="KeepThat",subtitle="Arcanite Bar added to your bags.",icon=134412}
            v.stack=v.stack or lib.NewToastStack(body,w,1)
            v.stack.SetWidth(w)
            v.stack.Render({sample},1,1,1)
            return v.stack.height
        end)
        v.live=button(parent,"Deliver warning",function()deliver(1)end)
        v.again=button(parent,"New attempt",function()deliver(1,true)end)
        v.five=button(parent,"Five owners",function()deliver(5)end)
        v.tick=button(parent,"Advance 5s",function()
            v.preview.Close()
            for _,slot in ipairs(v.slots) do slot.queue.Cancel() end
            refresh()
        end)
        v.mute=button(parent,"Mute",function()v.muted=not v.muted;refresh()end)
        v.pin=button(parent,"Pin",pin)
        for i,message in ipairs(messages) do v.slots[i]=owner(parent,message,refresh) end

        t.row=assert(lib.NewItemCue(parent,{select=pin}))
        t.mark=assert(lib.NewIconOverlay(t.row.frame))
        t.explain=button(parent,"Explain",pin)
        local function change(key)
            expire()
            if key=="index" then t.index=3-t.index else t[key]=not t[key] end
            refresh()
        end
        t.filter=button(parent,"Hide optional",function()change("filtered")end)
        t.disable=button(parent,"Disable row",function()change("disabled")end)
        t.close=button(parent,"Close trainer",function()change("open")end)
        t.reuse=button(parent,"Reuse row",function()change("index")end)
        t.warning=detail(parent,"Dismiss",refresh,function(body,w)
            if not t.note then
                t.note=lib.NewStatus(body)
                t.native=button(body,"Reset in game only",function()end,false,
                    function()return "The game controls this action." end)
            end
            at(t.note.frame,0,0)
            local h=t.note.Render(w,"warning","Reset all mage talents?","1g · Only the game can approve this reset.")
            at(t.native.frame,0,h)
            return h+t.native.Refresh(w)
        end)
        t.reset=button(parent,"Reset warning",function()
            expire()
            t.warning.Open("talent","Talent reset")
            refresh()
        end)
    end

    local function render(body,w)
        if not v.nav then build(body) end
        local trainer=v.page=="trainer"
        local reset=t.warning.frame:IsShown()
        local visible=trainer and t.open and not reset
        local row=visible and not t.filtered
        local pinned=v.explanation.frame:IsShown()
        local sample=v.preview.frame:IsShown()
        local y=0
        local function line(...)
            local width=(w+6)/select("#",...)-6
            local height=0
            for i,widget in ipairs({...}) do
                at(widget.frame,(i-1)*(width+6),y)
                height=math.max(height,widget.Refresh(width))
            end
            y=y+height+6
        end
        local function show(flag,...)
            for _,widget in ipairs({...}) do widget.frame:SetShown(flag) end
        end
        line(v.nav)
        show(trainer,t.close)
        show(visible,t.filter,t.disable,t.reuse,t.reset)
        show(row,t.row,t.explain)
        show(not trainer,v.live,v.again,v.five,v.tick,v.mute)
        show(not reset and (not trainer or t.open),v.ask,v.sample)
        show(v.pending~=nil,v.observe,v.refuse)
        local text=v.result or "Practice only · no game action."
        if trainer then
            t.close.SetText(t.open and "Close trainer" or "Open trainer")
            if not t.open then text="Trainer closed. Explanations and row bindings released."
            elseif reset then text="Read only · Blizzard handles this decision."
            else
                t.filter.SetText(t.filtered and "Clear filter" or "Hide optional")
                t.disable.SetText(t.disabled and "Enable row" or "Disable row")
                line(t.filter,t.disable)
                line(t.reuse,t.reset)
                if t.filtered then text="No spells match. Optional spells are hidden." end
            end
        else
            local count=0
            for _,s in ipairs(v.slots) do if s.item then count=count+1 end end
            if count>0 and not v.result then text="Live notices · "..count.." active · sample paused." end
            v.mute.SetText(v.muted and "Unmute" or "Mute")
            line(v.live,v.again)
            line(v.five,v.tick)
            line(v.mute)
        end
        if v.pending then text=v.pending.subject.." · waiting for the practice result." end
        local prefix=trainer and "Mage trainer" or (v.muted and "Muted" or "Cues enabled")
        at(v.state.frame,0,y)
        y=y+v.state.Render(w,"info",prefix,text)+6
        if row then
            local spell=spells[t.index]
            local key=t.index.."/"..w..tostring(t.disabled)
            if key~=t.bound then
                assert(t.row.Bind({id=tostring(t.index),title=spell.title,icon=spell.icon,
                    badge=t.disabled and "Disabled · rank unavailable" or "Optional · 18s",hint=spell.reason},w-96))
                t.mark.Update({color={1,.74,.2},opacity=1,corner=true,tint=false,description="Optional"})
                t.bound=key
            end
            at(t.row.frame,0,y)
            at(t.explain.frame,w-90,y)
            t.explain.SetText(pinned and "Unpin" or "Explain")
            y=y+math.max(t.explain.Refresh(90),t.row.frame:GetHeight())+6
        else
            t.mark.Clear()
            t.bound=nil
        end
        y=t.warning.place(w,y)
        if not trainer or visible then
            v.ask.SetText(trainer and "Review training" or "Ask to train")
            v.sample.SetText(sample and "End sample" or trainer and "Preview warning" or "Start sample")
            line(v.sample,v.ask)
        end
        if v.pending then line(v.refuse,v.observe) end
        y=v.preview.place(w,y)
        local blocking=held()~=nil
        local pinButton=not trainer and not blocking and v.slots[1].item~=nil
        show(pinButton,v.pin)
        for i,slot in ipairs(v.slots) do
            y=slot.draw(w,y,blocking)
            if i==1 then
                if pinButton then v.pin.SetText(pinned and "Unpin" or "Pin explanation");line(v.pin) end
                y=v.explanation.place(w,y)
            end
        end
        if trainer then line(t.close) end
        return y
    end
    v.window=assert(lib.NewWindow({title="Practice · notifications",width=560,height=610,
        render=render,closed=clear,
        status=function()return ("Silent demo · %d cues · %d sample calls"):format(v.cues,v.calls) end}))
    return v
end

SLASH_LTTNOTICES1="/lttnotices"
SlashCmdList.LTTNOTICES=function()
    ns.noticeCheck=ns.noticeCheck or practice()
    ns.noticeCheck.window.Open()
end
