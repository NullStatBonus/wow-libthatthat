-- Fictional review exercise. No native endpoint, waypoint, log or profile is bound.
local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local choices={
    {id="item",title="Item exception"},{id="route",title="Two destinations"},
    {id="single",title="One destination"},{id="quote",title="Merchant quote"},
    {id="log",title="/ddt log clear"},{id="settings",title="DDT Settings"},
    {id="cvlog",title="/cvn log clear"},
}
local items={{title="Arcanite Bar",icon=134412},{title="Peacebloom",icon=133939}}
local function practice()
    local v={logs={log=18,cvlog=7},settled=0,calls=0,receipts=0,serial=0,
        price=12400,bundle=500,item=1,profile="Leveling",stock=true,merchant=true,kind="item"}
    local function report(message)
        v.message=message
        if v.window.frame:IsVisible() then v.window.Refresh() end
    end
    local function closeView()
        local w=v.view
        v.view=nil
        if w then w.Close() end
    end
    local function current(q)
        if q.profile~=v.profile or q.expired then return false end
        if q.kind=="item" then return v.merchant and v.stock and q.item==v.item and q.price==v.price end
        if q.kind=="quote" then return v.merchant and v.stock and q.price==v.bundle end
        if q.log then return v.logs[q.log]==q.count and q.count>0 end
        return true
    end
    local function finish(q,answer)
        if not q or v.active~=q then return end
        v.active=nil
        v.settled=v.settled+1
        closeView()
        if answer and v.race and q.price then
            if q.kind=="item" then v.price=v.price+100 else v.bundle=v.bundle+100 end
        end
        v.race=nil
        if not current(q) then return report("Request expired. No action taken.") end
        if not answer then return report("Cancelled. No action taken.") end
        v.calls=v.calls+1
        if q.log then
            v.logs[q.log]=0
            report(q.count.." sample records cleared. Other logs preserved.")
        elseif q.price then
            v.submitted=q
            if answer=="remember" then v.exception=q.item end
            report("Submitted. No purchase confirmed until the host observes a result.")
        else
            v.route=answer
            report("Sample directions to "..answer..". No waypoint changed.")
        end
    end
    function v.Receive(confirmed,order)
        if not order or v.submitted~=order then return end
        v.submitted=nil
        if confirmed then v.receipts=v.receipts+1 end
        report(confirmed and "One delivery observed." or "Refused. No delivery.")
    end

    -- Separate host windows keep the review branch distinct from either route.
    local function branch(key)
        local route,review=key=="route",key=="review"
        local w,cue,note
        local function choose(answer)
            return function()
                if v.view~=w then return end
                if answer=="review" or answer=="back" then
                    closeView()
                    v.view=review and v.itemView or v.review
                    if not v.view.Open() then
                        finish(v.active)
                        report("Review unavailable. Nothing authorized.")
                    end
                else
                    finish(v.active,answer)
                end
            end
        end
        local function render(body,width)
            if not cue then
                cue=assert(lib.NewItemCue(body,{}))
                cue.frame:SetPoint("TOPLEFT")
                note=lib.NewStatus(body)
            end
            local q=v.active
            if not q then return 1 end
            local item=items[q.item]
            local title=route and "Replace the Lakeshire waypoint?" or item.title
            local y=cue.Bind({id=key,title=title,icon=route and 134269 or item.icon,
                badge=route and "Northshire · Current map · 320 yd" or "1 item · "..q.profile.." · Over your 1g limit"},width)+8
            note.frame:ClearAllPoints()
            note.frame:SetPoint("TOPLEFT",0,-y)
            local reason=route and "Goldshire is nearest at 210 yd. Either route replaces the sample waypoint."
                or "This character skips future warnings for this item even if the purchase fails. Large price increases can still trigger a warning."
            return y+note.Render(width,route and "info" or "warning",route and "Directions only" or
                (review and "Buy and remember" or "Always allow"),reason)
        end
        w=assert(lib.NewWindow({title=route and "Closest Vendor · Practice" or "Don’t Do That · Practice",
            width=470,height=342,decision=true,render=render,
            status=function()
                if route then return "Directions only. No fare or purchase." end
                return (review and "Saved even on failure" or "Total cost").." · "..ns.ReportMoney(v.active.price,true)
            end,
            actions={
                {title="Cancel",run=choose(nil)},
                {title=route and "Go to Goldshire" or review and "Back" or "Review exception",
                    emphasis="secondary",run=choose(route and "Goldshire" or review and "back" or "review")},
                {title=route and "Go to Northshire" or review and "Always allow" or "Buy once",
                    primary=true,run=choose(route and "Northshire" or review and "remember" or "once")},
            },
            closed=function()if v.view==w then finish(v.active) end end}))
        return w
    end

    local function show(q)
        v.active=q
        local ok,why
        if q.kind=="item" or q.kind=="route" then
            v.view=q.kind=="item" and v.itemView or v.routeView
            ok,why=v.view.Open()
        else
            local quote=q.kind=="quote"
            local owner=q.log=="log" and "Don’t Do That" or "Closest Vendor"
            v.view=v.dialog
            ok,why=v.dialog.Open({
                title=owner.." · Practice",
                summary=q.log and "Clear "..q.count.." diagnostic records?" or quote and
                    "Buy 200 Sharp Arrows? One bundle of three requested from Kaja." or "Replace the Lakeshire waypoint?",
                total=quote and "Total cost · "..ns.ReportMoney(q.price,true) or nil,
                label=q.log and "Cannot be undone" or quote and "This bundle only" or "Directions only",
                reason=q.log and "Only this addon’s sample log will be cleared." or quote and
                    "The merchant must have stock. Review the two remaining bundles separately." or
                    "Northshire · Current map · 320 yd. No fare or purchase.",
                confirmTitle=q.log and "Clear log" or quote and "Buy one bundle" or "Go to Northshire",
                canConfirm=function()return v.active==q and current(q),"Subject changed. Cancel and try again." end,
                confirm=function()finish(q,quote and "once" or "Northshire")end,
                cancel=function()finish(q)end,
            })
        end
        if not ok then
            if v.active==q then
                v.active,v.view=nil,nil
                if why=="busy" then v.waiting=q else v.settled=v.settled+1 end
            end
            report(why=="busy" and "Another question is open. Review next when ready." or "Review unavailable.")
            return nil,why
        end
        report("Review request #"..q.id..". The host owns the result.")
        return true
    end
    function v.Ask(kind)
        local log=kind=="settings" and "log" or v.logs[kind] and kind
        if v.waiting or (kind=="item" or kind=="quote") and v.submitted then
            report("Busy. Finish the current review first.")
            return nil,"busy"
        end
        local q={kind=kind,profile=v.profile,item=v.item,log=log,count=v.logs[log],
            price=kind=="item" and v.price or kind=="quote" and v.bundle or nil,
            units=kind=="quote" and 200 or 1}
        if not current(q) then
            report(log and "No diagnostic records to clear." or "Merchant or stock unavailable.")
            return nil,"unavailable"
        end
        v.serial=v.serial+1
        q.id=v.serial
        if v.active then
            v.waiting=q
            report("Request #"..q.id.." deferred. Finish the current question first.")
            return nil,"deferred"
        end
        return show(q)
    end
    function v.Change(change)
        local q=v.active
        if change=="profile" then v.profile=v.profile=="Leveling" and "Endgame" or "Leveling"
        elseif change=="item" then v.item=3-v.item
        elseif change=="price" then
            if (q and q.kind or v.kind)=="item" then v.price=v.price+100 else v.bundle=v.bundle+100 end
        elseif change=="merchant" then v.merchant=not v.merchant
        elseif change=="stock" then v.stock=not v.stock
        elseif change=="expire" and q then q.expired=true end
        if v.waiting and not current(v.waiting) then v.waiting=nil;v.settled=v.settled+1 end
        if q and not current(q) then finish(q) else report("Sample updated.") end
    end
    local buttons={}
    local status
    local function bind(body)
        status=lib.NewStatus(body)
        status.frame:SetPoint("TOPLEFT")
        local function add(title,run,enabled,scope)
            local b=assert(lib.NewControl(body,{kind="button",title=title,run=run,emphasis="secondary",scope=scope,
                disabled=function()if enabled and not enabled() then return "Unavailable for this request." end end}))
            buttons[#buttons+1]=b
            return b
        end
        v.source=assert(lib.NewControl(body,{kind="dropdown",choices=choices,
            get=function()return v.kind end,set=function(k)v.kind=k;v.window.Refresh()end}))
        add("Ask",function()v.Ask(v.kind)end)
        add("Queue another addon",function()v.Ask(v.active and v.active.log=="log" and "cvlog" or "log")end)
        local function canReview()
            return v.waiting and not v.active and not (v.waiting.price and v.submitted)
        end
        v.next=add("Review next",function()
            local q=v.waiting
            if canReview() then
                v.waiting=nil
                if current(q) then show(q) else v.settled=v.settled+1;report("Expired.") end
            end
        end,canReview,function()return v.waiting end)
        add("Expire request",function()v.Change("expire")end,function()return v.active end)
        add("Switch profile",function()v.Change("profile")end)
        add("Change item",function()v.Change("item")end)
        add("Change price",function()v.Change("price")end)
        add("Price changes on accept",function()v.race=true;report("Next approval will see a new price.")end,
            function()return v.active and v.active.price end)
        v.stockButton=add("Out of stock",function()v.Change("stock")end)
        v.shopButton=add("Close merchant",function()v.Change("merchant")end)
        local function submitted()return v.submitted end
        v.receive=add("Observe delivery",function()v.Receive(true,v.submitted)end,submitted,submitted)
        v.refuse=add("Simulate refusal",function()v.Receive(false,v.submitted)end,submitted,submitted)
    end
    local function render(body,w)
        if not status then bind(body) end
        local extra=v.exception and " Remembered for this character · "..items[v.exception].title.."." or ""
        local y=status.Render(w,"info","No live actions",(v.message or "Choose a sample.")..extra)+8
        v.source.frame:ClearAllPoints()
        v.source.frame:SetPoint("TOPLEFT",0,-y)
        y=y+v.source.Refresh(w)+6
        v.stockButton.SetText(v.stock and "Out of stock" or "Restock")
        v.shopButton.SetText(v.merchant and "Close merchant" or "Open merchant")
        local cell=(w-6)/2
        for i,b in ipairs(buttons) do
            b.frame:ClearAllPoints()
            b.frame:SetPoint("TOPLEFT",(i-1)%2*(cell+6),-y)
            local h=b.Refresh(cell)
            if i%2==0 then y=y+h+6 end
        end
        return y
    end
    v.window=assert(lib.NewWindow({title="Practice · Decisions",width=432,height=470,
        render=render,status=function()
            return ("Settled %d · Calls %d · Deliveries %d"):format(v.settled,v.calls,v.receipts)
        end,closed=function()
            if v.waiting then v.waiting=nil;v.settled=v.settled+1 end
            if v.active then finish(v.active) end
        end}))
    local f=v.window.frame
    f:ClearAllPoints()
    f:SetPoint("LEFT",UIParent,"LEFT",12,0)
    v.dialog=lib.NewConfirmation(UIParent)
    v.itemView,v.review,v.routeView=branch("item"),branch("review"),branch("route")
    return v
end

SLASH_LTTDECISION1="/lttdecision"
SlashCmdList.LTTDECISION=function(arg)
    ns.decision=ns.decision or practice()
    local v=ns.decision
    v.window.Open()
    for _,choice in ipairs(choices) do
        if arg==choice.id then v.kind=arg;v.Ask(arg);return end
    end
end
