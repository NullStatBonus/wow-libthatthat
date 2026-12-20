-- Synthetic host for UX-1 and UX-2. All effects are counters in this sample.
local _,ns=...
local UX=ns.UX
local function copper(n,signed)
    if n==nil then return "Unknown" end
    local left,parts=math.abs(n),{}
    for _,unit in ipairs({{10000,"g"},{100,"s"},{1,"c"}}) do
        local count=math.floor(left/unit[1])
        if count>0 or n==0 and unit[1]==1 then parts[#parts+1]=count..unit[2] end
        left=left%unit[1]
    end
    return (n<0 and "−" or signed and n>0 and "+" or "")..table.concat(parts," ")
end
UX.copper=copper

-- The guard owns a single live question. A busy request remains explicitly deferred.
function UX.Merchant(dialog)
    local m={orders={},units=200,item=2515,price=500,merchant="vendor",stock=3,scope="A",generation=1,open=true,
        allowed=true,submitted=0,exceptions=0,spent=0,receipts=0,auction=0,sold=0,proceeds=0,
        stackPrice=1400,selected={},protected=false}
    local live,opening
    -- Ownership starts only after Open succeeds. Rejected, replaced and consumed
    -- closures can never gain authority when the same order is presented again.
    local function present(q)
        if opening then return nil,"busy" end
        local generation=m.generation
        local interrupted=false
        local function once(fn)
            return function()
                if opening==q then interrupted=true;return false end
                if live~=q then return false end
                live=nil
                return fn()
            end
        end
        q.confirm=once(q.confirm)
        if q.always then q.always=once(q.always) end
        local cancel=q.cancel or function()end
        q.cancel=once(cancel)
        opening=q
        local opened,ok,why=pcall(dialog.Open,q)
        opening=nil
        if not opened then return nil,"failed" end
        if interrupted or m.generation~=generation then
            cancel()
            return nil,"cancelled"
        end
        if ok then live=q end
        return ok,why
    end
    function m.invalidate()
        m.generation=m.generation+1
        local owned=live
        live=nil
        m.saleDeferred=nil
        for _,o in ipairs(m.orders) do
            if o.state=="waiting" or o.state=="deferred" then o.state="expired" end
        end
        if owned then dialog.Close() end
        UX.Refresh()
    end
    function m.ask(index)
        local o=m.orders[index]
        if not o or o.state~="deferred" then return end
        local function ready()
            if m.open and m.generation==o.generation and m.scope==o.scope and m.item==o.item
                and m.merchant==o.merchant and m.stock==o.stock
                and m.units==o.units and m.price==o.price and o.state=="waiting"
                and m.allowed==true then return true end
            return false,"Offer changed or unavailable. Cancel and review again."
        end
        local function approve(remember)
            if not ready() then
                if o.state=="waiting" then o.state="expired" end
                return false
            end
            o.state="submitted"
            m.submitted=m.submitted+1
            if remember then m.exceptions=m.exceptions+1 end
            UX.Refresh()
            return true
        end
        o.state="waiting"
        local question={title=("Buy %d arrows for %s?"):format(o.units,copper(o.price)),
            summary=("Bundle %d of %d · %d copper. This approval covers one bundle."):format(index,#m.orders,o.price),
            label="Save your gold",reason="This spends money set aside for your mount.",
            confirmTitle="Buy once",cancelTitle="Cancel",canConfirm=ready,
            confirm=function()return approve(false)end,
            cancel=function()
                if o.state=="waiting" then o.state="declined" end
                UX.Refresh()
            end}
        -- A native host can supply its own three-action dialog. Never map a lasting grant to Buy once.
        if dialog.three then
            question.alwaysTitle="Buy now and always allow these arrows on this character until revoked"
            question.always=function()return approve(true)end
        end
        local ok,why=present(question)
        if not ok and o.state=="waiting" then o.state=why=="busy" and "deferred" or "expired" end
        return ok,why
    end
    function m.request()
        if #m.orders>0 then return nil,"already requested" end
        if not m.open or not m.item or not m.units or not m.price or not m.merchant
            or not m.stock or m.stock<1 then return nil,"unavailable" end
        for i=1,3 do
            m.orders[i]={state="deferred",item=m.item,units=m.units,price=m.price,
                merchant=m.merchant,stock=m.stock,scope=m.scope,generation=m.generation}
        end
        for i=1,3 do m.ask(i) end
        UX.Refresh()
        return true
    end
    function m.next()
        for i,o in ipairs(m.orders) do if o.state=="deferred" then return m.ask(i) end end
    end
    function m.receive(i,success)
        local order=m.orders[i]
        if not order or order.state~="submitted" then return end
        order.state=success and "confirmed" or "refused"
        if success then m.spent=m.spent+order.price end
        UX.Refresh()
    end
    -- Protection can change after the sweep. Re-read it before the simulated staging endpoint.
    function m.stage(protected)
        if not m.open or not protected or protected()~=false then return false end
        m.auction=m.auction+1
        return true
    end
    function m.sale()
        local selected,owner,scope,merchant=m.selected,m.generation,m.scope,m.merchant
        local count,price=3-m.sold,m.stackPrice
        if count==0 or m.pending or not price or not m.open or not merchant then return nil,"unavailable" end
        local function ready()
            return m.open and selected and selected==m.selected and not m.pending and 3-m.sold==count
                and owner==m.generation and m.protected==false and m.scope==scope and m.stackPrice==price
                and merchant==m.merchant,
                "Selection, price or protection changed. Review again."
        end
        local title=count==1 and "Sell 1 stack of Runecloth for %s?" or "Sell %d stacks of Runecloth for %s?"
        local ok,why=present({
            title=count==1 and title:format(copper(price)) or title:format(count,copper(count*price)),
            summary=("Expected proceeds · %d copper."):format(count*price),
            label="SellThat",reason="One other stack stays protected. The vendor must confirm the sale.",
            confirmTitle=count==1 and "Sell 1 stack" or ("Sell %d stacks"):format(count),
            cancelTitle="Cancel",canConfirm=ready,confirm=function()
                if ready() then m.pending={selection=selected,price=price,count=count};UX.Refresh() end
            end})
        m.saleDeferred=why=="busy"
        UX.Refresh()
        return ok,why
    end
    function m.observe(pending,kind,value)
        if not pending or pending~=m.pending then return end
        if kind=="bags" and value==1 then pending.bag=true end
        if kind=="money" and value==pending.price then pending.money=true end
        if pending.bag and pending.money then
            m.pending=nil
            m.receipts=m.receipts+1
            m.sold,m.proceeds=m.sold+1,m.proceeds+pending.price
            m.selected={}
            UX.Refresh()
        end
    end
    return m
end

UX.Page("Merchant",function(window)
    local dialog=UX.lib.NewConfirmation(window.frame)
    local m
    local function reset()
        if m then
            if m.pending then return end
            for _,o in ipairs(m.orders) do if o.state=="submitted" then return end end
            m.invalidate()
        end
        m=UX.Merchant(dialog)
        UX.merchant,UX.dialog=m,dialog
        if UX.pages.Merchant.form then UX.Refresh() end
    end
    reset()
    return {
        {heading="Closest Vendor · 600 arrows · 3 × 200 · 15s total"},
        UX.Status(function()
            local lines={}
            for i,o in ipairs(m.orders) do lines[i]=("Bundle %d · %s"):format(i,o.state) end
            return "info","Orders",#lines==0 and "Request three bundles. Answer one at a time." or
                table.concat(lines,"\n").."\nConfirmed spend · "..copper(m.spent)
        end),
        UX.Actions("Request three",function()m.request()end,"Review next",function()m.next()end,
            "Confirm delivery",function()
                for i,o in ipairs(m.orders) do if o.state=="submitted" then m.receive(i,true);return end end
            end),
        {heading="SellThat · Partial sale"},
        UX.Status(function()
            if m.pending then return "warning","Pending","Simulate both the bag change and payment." end
            if m.saleDeferred then return "warning","Deferred","Finish the current question, then review the sale." end
            if m.sold>0 then
                local receipt=("Sold %d of 3 stacks for %s."):format(m.sold,copper(m.proceeds))
                if m.sold<3 then receipt=receipt..(" Review the remaining %d."):format(3-m.sold) end
                return "success","Receipt",receipt
            end
            return "info","Review","Three eligible stacks. One protected stack stays in your bags."
        end),
        UX.Actions("Review sale",function()m.sale()end,"Bag update",function()m.observe(m.pending,"bags",1)end,
            "Payment",function()m.observe(m.pending,"money",1400)end),
        UX.Actions("Reset sample",reset)
    },function()m.invalidate()end
end)

local function stock(bags,bank)
    if bank==nil then
        return {"warning","Incomplete",("%d in bags. Bank unknown. Open your bank to refresh."):format(bags),
            "Open sample bank","zero"}
    end
    return {"success","Measured",("%d in bags. %d in bank, checked now."):format(bags,bank)}
end
local function sale(proceeds,cost,settled)
    if cost==nil then
        return {"info","Confirmed",("Received %s. Cost unknown. Profit unknown."):format(copper(proceeds))}
    end
    local profit=copper(proceeds-cost,true)
    if settled then return {"success","Confirmed",("Received %s. Profit %s."):format(copper(proceeds),profit)} end
    return {"info","Estimate",("Estimated profit %s. Cost %s. Proceeds %s."):format(profit,copper(cost),copper(proceeds))}
end
local states={
    off={"info","Disabled","Auction House is off. Open Settings."},
    unsupported={"info","Unsupported","Unavailable on this client."},
    missing={"warning","Missing provider","Auctionator is unavailable."},
    loading={"info","Loading","Checking stock…"},
    incomplete=stock(8,nil),
    zero=stock(8,0),
    stale={"warning","Stale","Last price 2 h ago. Refresh before buying."},
    empty={"info","No matches","No materials match the filter.","Clear search","incomplete"},
    failed={"error","Unavailable","Couldn’t read stock. Reopen the bank."},
    estimate=sale(200,80,false),
    current=sale(200,80,true),
    unknown=sale(200,nil,true),
    enabled={"success","Enabled","Auction House is available."},
    distance={"info","Nearby","Vendor 35 yards away."},
}
UX.states=states
UX.Page("Amounts",function()
    local list={"incomplete","zero","empty","loading","failed","off","unsupported","missing","enabled",
        "stale","current","estimate","unknown","distance"}
    local index=1
    local function choose(key)
        for i,id in ipairs(list) do if id==key then index=i end end
        UX.Refresh()
    end
    local function output()
        local key=list[index]
        local s=states[key]
        return s[1],s[2],s[3],s[4],s[5] and function()if list[index]==key then choose(s[5]) end end
    end
    return {
        {heading="KeepThat and SellThat · Compare the same input"},
        UX.Actions("Previous",function()choose(list[(index-2)%#list+1])end,
            "Next state",function()choose(list[index%#list+1])end),
        {heading="Settings"},UX.Status(output),{heading="Review row"},UX.Status(output),
        {heading="Receipt"},UX.Status(output),{heading="Tooltip text"},UX.Status(output)
    }
end)
