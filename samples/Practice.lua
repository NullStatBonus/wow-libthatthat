-- UX-8. Every effect, including the incoming question, is simulated here.
local _,ns=...
local ux=ns.UX
local examples={
    {id="loot",title="Sample · KeepThat",text="Sample · Runecloth × 2",subtitle="Leveling · Tailoring",icon=132903},
    {id="ammo",title="Sample · Closest Vendor",text="Sample · Low ammo",subtitle="32 arrows left. Visit a vendor."},
    {id="guard",title="Sample · Don't Do That",text="Sample · Save your gold",subtitle="Frost Nova · Rank 3"},
}
function ux.Practice(parent,schedule)
    local p={owner={},sound="none",enabled=false,plays=0,answers=0,message="Choose an example and preview it."}
    local anchor=CreateFrame("Frame",nil,UIParent)
    anchor:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-16,-16)
    anchor:SetFrameStrata("FULLSCREEN_DIALOG")
    anchor:EnableMouse(false)
    anchor:Hide()
    local stack=ux.lib.NewToastStack(anchor,320,1)
    local question=ux.lib.NewConfirmation(parent)
    p.anchor,p.stack,p.question=anchor,stack,question
    p.style={background=.85,text=1,icon=.9,scale=1,color={.09,.14,.17},accent={.51,.89,.79}}
    local function stop(message)
        local prior=p.timer
        p.timer,p.session=nil,nil
        if prior then prior:Cancel() end
        anchor:Hide()
        stack.Render({},0,0,0)
        p.message=message
    end
    function p.dismiss()
        stop("Preview stopped. Replay when ready.")
        ux.Refresh()
    end
    function p.sample(item)
        if p.busy or not parent:IsVisible() then return false end
        stop("Sample only · Stops after six seconds.")
        local session={}
        p.session=session
        local a=p.style
        local width=math.min(320*a.scale,UIParent:GetWidth()-32)
        assert(stack.SetWidth(width))
        assert(stack.Render({item},a.background,a.text,a.icon,a))
        anchor:SetSize(width,stack.height)
        anchor:Show()
        p.timer=schedule(6,function()
            if p.session~=session then return end
            p.timer=nil
            p.dismiss()
        end)
        ux.Refresh()
        return true
    end
    function p.interrupt()
        if p.busy then return false end
        stop("Preview stopped. A purchase needs attention.")
        local token={}
        p.busy=token
        local function finish()
            if p.busy~=token then return end
            p.busy=false
            p.answers=p.answers+1
            p.dismiss()
        end
        ux.Refresh()
        local ok=question.Open({title="Buy 200 arrows for 5s?",summary="One bundle · 500 copper",
            label="Simulated purchase",reason=p.message.." No gold will be spent in this test.",
            cancelTitle="Cancel",confirmTitle="Buy once",cancel=finish,confirm=finish})
        if not ok and p.busy==token then p.busy=false;p.dismiss() end
        return ok
    end
    function p.leave()
        p.owner,p.busy={},false
        question.Close()
        stop("Preview stopped. Replay when ready.")
    end
    function p.widget(body,provider)
        -- No second window. The older path has one sample and the same cancellation.
        if not provider.NewNotificationPreview then
            local note=ux.lib.NewStatus(body)
            function note.Refresh(w)
                return note.Render(w,"info","Preview controls unavailable","Use the basic labeled example.",
                    "Preview loot",function()p.sample(examples[1])end)
            end
            return note
        end
        p.preview=assert(provider.NewNotificationPreview(body,{
            samples=examples,sounds={{id="none",title="None",silent=true},{id="raidwarning",title="Raid warning"}},
            channel="SFX",get=function(key)return p[key]end,set=function(key,value)p[key]=value end,
            play=function(id,channel)
                if id~="raidwarning" or p.busy then return false end
                p.plays=p.plays+1
                return PlaySound(8959,channel)
            end,
            scope=function()return p.owner end,appearance=function()return p.style end,preview=p.sample}))
        return p.preview
    end
    return p
end

ux.Page("Preview",function(window)
    local p=ux.Practice(window.frame,C_Timer.NewTimer)
    ux.practice=p
    return {
        ux.Status(function()return p.busy and "warning" or "info","Practice",p.message end),
        ux.Actions("Simulate purchase",p.interrupt,"Stop preview",function()if not p.busy then p.dismiss() end end,
            "Switch profile",function()p.leave();ux.Refresh()end),
        {create=function(body)return p.widget(body,ux.lib)end}
    },p.leave
end)
