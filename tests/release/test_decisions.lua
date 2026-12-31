local ct=...
local settings={checkThat="missing",failOnError=true}
local function open(ctx,id)
    ctx.slash("/lttux")
    local ux=ctx.ns.UX
    assert(ux.window.frame:IsVisible())
    ux.Select(id)
    return ux,ux.pages[id].form.rows
end

ct.test("merchant accounts for 3 bundles, busy, decline, Escape and one observed delivery",settings,function(ctx)
    local ux,rows=open(ctx,"Merchant")
    local m,d=ux.merchant,ux.dialog
    rows[3].buttons[1]:Click()
    ctx.eq(#m.orders,3)
    ctx.eq(m.orders[1].state,"waiting")
    ctx.eq(m.orders[2].state,"deferred")
    ctx.eq(m.orders[3].state,"deferred")
    d.confirm:Click();d.confirm:Click()
    ctx.eq(m.submitted,1);ctx.eq(m.spent,0)
    m.receive(1,true);m.receive(1,true)
    ctx.eq(m.spent,500)
    m.next();d.cancel:Click()
    m.next();d.frame:GetScript("OnKeyDown")(d.frame,"ESCAPE")
    m.next();m.request()
    ctx.eq(m.orders[2].state,"declined");ctx.eq(m.orders[3].state,"declined")
    ctx.eq(m.exceptions,0);ctx.eq(m.submitted,1)
    assert(not d.frame:IsShown())
    ux.window.Close();ctx.slash("/lttux")
    ctx.eq(ux.merchant,m);ctx.eq(m.spent,500)
    ctx.eq(#ctx.sent(),0)
end)

ct.test("busy and failed requests settle without dismissing another owner",settings,function(ctx)
    local ux=open(ctx,"Merchant")
    local d=ux.dialog
    local a,b=ux.Merchant(d),ux.Merchant(d)
    assert(a.request())
    assert(b.request())
    ctx.eq(b.orders[1].state,"deferred")
    b.invalidate()
    ctx.eq(b.orders[1].state,"expired")
    ctx.ok(d.frame:IsVisible(),"deferred owner dismissed another request")
    ctx.click(d.confirm)
    d.confirm:Click()
    ctx.eq(a.submitted,1)
    ctx.eq(a.spent,0)
    a.receive(1,true)
    ctx.eq(a.spent,500)
    local rejected
    local broken=ux.Merchant({Open=function(q) rejected=q;error("dialog unavailable") end})
    assert(broken.request())
    rejected.confirm()
    ctx.eq(broken.submitted,0)
    for _,order in ipairs(broken.orders) do ctx.eq(order.state,"expired") end
end)

ct.test("native ammo and reagent questions stay inert with or without a guard",settings,function(ctx)
    local ux=open(ctx,"Merchant")
    for _,guard in ipairs({false,true}) do
        for _,item in ipairs({2515,17020}) do
            -- Simulate only the native decision handoff. Never invoke a purchase.
            local live
            local owner={three=guard,Open=function(q)
                if live then return nil,"busy" end
                live=q
                return true
            end,Close=function()
                if live then live.cancel();live=nil end
            end}
            local m=ux.Merchant(owner)
            m.item=item
            assert(m.request())
            ctx.eq(live.always~=nil,guard)
            local stale=live
            owner.Close()
            assert(m.next())
            stale.confirm()
            ctx.eq(m.orders[1].state,"declined")
            ctx.eq(m.orders[2].state,"waiting")
            m.invalidate()
            stale.confirm()
            ctx.eq(m.orders[2].state,"expired")
            ctx.eq(m.submitted,0)
            ctx.eq(m.exceptions,0)
        end
    end
    ctx.eq(#ctx.sent(),0)
end)

ct.test("log, navigation and trainer approvals retain one target and one effect",settings,function(ctx)
    local ux=open(ctx,"Merchant")
    local d=ux.dialog
    local entries={"example"}
    local log=assert(ux.lib.NewLogger({addon="Example",entries=entries}))
    local ui={confirmClear=function(yes,no)
        return d.Open({title="Clear history?",summary="Only this log",label="Example",
            reason="One entry",confirmTitle="Clear",confirm=yes,cancel=no})
    end}
    assert(log.HandleCommand("log clear",ui))
    ctx.key(d.frame,"ESCAPE")
    ctx.eq(#entries,1)
    assert(log.HandleCommand("log clear",ui))
    ctx.click(d.confirm)
    ctx.eq(#entries,0)
    for _,subject in ipairs({"Navigation to Ironforge","Frost Nova training"}) do
        local current,calls,cancels=subject,0,0
        local q={title=subject,summary="Simulation",label="Example",reason="Review",
            confirmTitle="Continue",canConfirm=function()return current==subject,"Changed" end,
            confirm=function() calls=calls+1 end,cancel=function() cancels=cancels+1 end}
        assert(d.Open(q))
        current=nil
        d.confirm:Click()
        ctx.eq(calls,0)
        ctx.click(d.cancel)
        ctx.eq(cancels,1)
        current=subject
        assert(d.Open(q))
        ctx.click(d.confirm)
        d.confirm:Click()
        ctx.eq(calls,1)
    end
end)

ct.test("revalidate before each purchase or lasting exception, even after A to B to A",settings,function(ctx)
    local ux=open(ctx,"Merchant")
    for _,action in ipairs({"confirm","always"}) do
        for _,change in ipairs({"bundle","item","price","merchant","stock","unknown","permission","scope","close","escape","allow"}) do
            local active
            local dialog={three=true,Open=function(q)
                if active then return nil,"busy" end
                active=q;return true
            end,Close=function()
                if active then active.cancel();active=nil end
            end}
            local m=ux.Merchant(dialog)
            m.units=5;m.request()
            local late=active[action]
            if change=="bundle" then m.units=1
            elseif change=="item" then m.item=1
            elseif change=="price" then m.price=501
            elseif change=="merchant" then m.merchant="New vendor"
            elseif change=="stock" then m.stock=0
            elseif change=="unknown" then m.allowed=nil
            elseif change=="permission" then m.allowed=false
            elseif change=="scope" then m.scope="B";m.invalidate();m.scope="A"
            elseif change=="close" then m.open=false;m.invalidate();m.open=true
            elseif change=="escape" then dialog.Close();m.next()
            end
            late();late()
            ctx.eq(m.submitted,change=="allow" and 1 or 0,change)
            ctx.eq(m.exceptions,change=="allow" and action=="always" and 1 or 0,change)
        end
    end
    local m=ux.merchant
    m.request();m.units=1
    ux.dialog.confirm:Click()
    ctx.eq(m.submitted,0)
    assert(ux.dialog.frame:IsShown())
    ux.window.Close()
    -- The game hides the question before the window, so the question answers first, with its cancel.
    ctx.eq(m.orders[1].state,"declined")
end)

ct.test("busy fallback, stale callbacks, refused order and independent sale settlement",settings,function(ctx)
    local ux=open(ctx,"Merchant")
    local dismissed={}
    local interrupted=ux.Merchant({three=true,Close=function()end,Open=function(q)
        dismissed[#dismissed+1]=q
        q.cancel()
        return true
    end})
    interrupted.request()
    for i,q in ipairs(dismissed) do
        q.confirm();q.always()
        ctx.eq(interrupted.orders[i].state,"declined")
    end
    ctx.eq(interrupted.submitted,0);ctx.eq(interrupted.exceptions,0)
    local shown,requests=nil,{}
    local function close()
        if shown then shown.cancel();shown=nil end
    end
    local m=ux.Merchant({three=true,Close=close,Open=function(q)
        requests[#requests+1]=q
        if shown then return nil,"busy" end
        shown=q
        return true
    end})
    m.price=nil
    ctx.eq(select(2,m.request()),"unavailable")
    m.price=500
    assert(m.request())
    ctx.eq(select(2,m.request()),"already requested")
    ctx.eq(select(2,m.sale()),"busy")
    assert(m.saleDeferred)
    close()
    assert(m.next())
    local rejected=requests[2]
    rejected.always();rejected.cancel();rejected.confirm()
    ctx.eq(m.submitted,0);ctx.eq(m.exceptions,0)
    ctx.eq(m.orders[2].state,"waiting")
    assert(shown.alwaysTitle:find("until revoked",1,true))
    shown.confirm();close()
    m.receive(2,false);m.receive(2,true)
    ctx.eq(m.orders[2].state,"refused");ctx.eq(m.spent,0)
    assert(m.sale())
    local cancelled=shown
    close()
    assert(m.sale())
    cancelled.confirm();requests[4].confirm();cancelled.cancel()
    ctx.eq(m.pending,nil)
    m.stackPrice=1100
    shown.confirm();close()
    ctx.eq(m.pending,nil)
    assert(m.sale());shown.confirm();close()
    local first=assert(m.pending)
    m.invalidate()
    m.observe(first,"money",1100);m.observe(first,"bags",1)
    assert(m.sale())
    assert(shown.title:find("2 stacks of Runecloth for 22s",1,true))
    shown.confirm()
    m.observe(first,"money",1100);m.observe(first,"bags",1)
    ctx.eq(m.receipts,1)
    ctx.eq(m.pending.count,2)
end)

ct.test("protected stack, stale selection, duplicate observations and one partial receipt",settings,function(ctx)
    local ux,rows=open(ctx,"Merchant")
    for _,first in ipairs({"money","bags"}) do
        rows[7].buttons[1]:Click()
        local m,d=ux.merchant,ux.dialog
        local mark=false
        local function read()return mark end
        assert(m.stage(read))
        mark=true;assert(not m.stage(read))
        mark=nil;assert(not m.stage(read));ctx.eq(m.auction,1)
        m.sale();m.selected={};d.confirm:Click()
        ctx.eq(m.pending,nil);d.cancel:Click()
        m.sale();m.protected=true;d.confirm:Click()
        ctx.eq(m.pending,nil);d.cancel:Click()
        m.protected=false;m.sale();d.confirm:Click()
        local pending=assert(m.pending)
        m.observe(pending,"money",1)
        m.observe(pending,first,first=="money" and 1400 or 1)
        ctx.eq(m.receipts,0)
        for i=1,2 do
            m.observe(pending,"bags",1);m.observe(pending,"money",1400)
        end
        ctx.eq(m.receipts,1);ctx.eq(m.sold,1);ctx.eq(m.proceeds,1400)
        assert(rows[5].message:GetText():find("Review the remaining 2",1,true))
        assert(m.sale())
        ctx.eq(d.confirm.title:GetText(),"Sell 2 stacks")
        d.cancel:Click()
    end
end)

ct.test("unknown, measured zero, signs, units and recovery update across four surfaces",settings,function(ctx)
    local ux,rows=open(ctx,"Amounts")
    for _,test in ipairs({{0,"0c"},{1,"+1c"},{-1,"−1c"},{99,"+99c"},{100,"+1s"},{10203,"+1g 2s 3c"}}) do
        ctx.eq(ux.copper(test[1],true),test[2])
    end
    ctx.eq(ux.copper(nil),"Unknown")
    local seen={}
    for i=1,14 do
        for _,row in ipairs({4,6,8,10}) do
            local msg=rows[row].message:GetText()
            ctx.eq(msg,rows[4].message:GetText())
            seen[msg]=true
            local recovery=msg:find("Bank unknown",1,true) or msg:find("No materials match",1,true)
            ctx.eq(rows[row].button:IsShown(),not not recovery)
        end
        rows[2].buttons[2]:Click()
    end
    for _,v in pairs(ux.states) do assert(seen[v[2].." · "..v[3]],v[2]) end
    assert(seen["Confirmed · Received 2s. Profit +1s 20c."])
    assert(seen["Confirmed · Received 2s. Cost unknown. Profit unknown."])
    assert(seen["Estimate · Estimated profit +1s 20c. Cost 80c. Proceeds 2s."])
    assert(seen["Incomplete · 8 in bags. Bank unknown. Open your bank to refresh."])
    rows[4].button:Click()
    assert(rows[6].message:GetText():find("0 in bank",1,true))
    ctx.eq(rows[4].button:IsShown(),false)
    ctx.eq(ux.merchant.submitted,0);ctx.eq(ux.merchant.auction,0)
end)
