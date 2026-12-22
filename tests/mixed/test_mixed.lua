-- UI from an older copy stays live after a newer copy loads. Both must act as one library.
local ct=...

-- Copies before minor 19 keep this state to themselves, and always will. From 19
-- on there are no gaps, so minor 19 cannot ship until it shares all of these.
local floor=19
local gaps={windows=true,focus=true,confirmation=true,style=true}

local function shared(gap,ctx,check)
    if ctx.ns.oldMinor>=floor or not gaps[gap] then return check() end
    ctx.ok(not pcall(check),gap.." works across copies. Remove it from gaps")
end
local function render() return 100 end
local function window(lib,title)
    return assert(lib.NewWindow({title=title,width=500,height=300,render=render}))
end
local function button(lib,parent)
    return assert(lib.NewControl(parent or UIParent,{kind="button",title="Run",run=function() end}))
end
local function ringed(control)
    local ring=control.buttons[1].focusRing
    return ring and ring[1]:IsShown() and true or false
end
local function question(lib,parent,done)
    local dialog=assert(lib.NewConfirmation(parent))
    return dialog,{title="Sell",summary="Sell this item?",label="Warning",confirmTitle="Sell",
        reason="No refund.",confirm=done}
end
-- Run each check inside one copy first, so a gap can only mean a failed handoff.
local function both(ctx,gap,check)
    check(ctx.ns.newer,ctx.ns.newer)
    shared(gap,ctx,function() check(ctx.ns.old,ctx.ns.newer) end)
end

ct.test("mixed/versions both copies are live",function(ctx)
    local lib,minor=LibStub("LibThatThat-1.0")
    ctx.eq(minor,ctx.ns.newMinor)
    ctx.ok(ctx.ns.oldMinor<ctx.ns.newMinor)
    ctx.ok(ctx.ns.old.NewWindow~=lib.NewWindow)
end)

ct.test("mixed/controllers older UI keeps working",function(ctx)
    local old=window(ctx.ns.old,"Old")
    old.Open()
    ctx.ok(old.frame:IsVisible())
    old.Close()
    ctx.ok(not old.frame:IsVisible())
    local runs=0
    local dialog,request=question(ctx.ns.old,UIParent,function() runs=runs+1 end)
    assert(dialog.Open(request))
    ctx.click(dialog.confirm)
    ctx.eq(runs,1)
end)

ct.test("mixed/windows share one stacking order",function(ctx)
    both(ctx,"windows",function(first,second)
        local a,b=window(first,"A"),window(second,"B")
        a.Open(); b.Open()
        local below,above=a.frame:GetFrameLevel(),b.frame:GetFrameLevel()
        a.Close(); b.Close()
        assert(above-below>=32,below.." "..above)
    end)
end)

ct.test("mixed/focus one control has keyboard focus",function(ctx)
    both(ctx,"focus",function(first,second)
        local a,b=button(first),button(second)
        assert(a.Focus()); assert(b.Focus())
        local stale,live=ringed(a),ringed(b)
        a.frame:Hide(); b.frame:Hide()
        assert(live and not stale)
    end)
end)

ct.test("mixed/confirmation one question at a time",function(ctx)
    both(ctx,"confirmation",function(first,second)
        local a,ask=question(first,UIParent,function() end)
        local b,again=question(second,UIParent,function() end)
        assert(a.Open(ask))
        local ok,why=b.Open(again)
        a.Close(); b.Close()
        assert(not ok and why=="busy")
    end)
end)

ct.test("mixed/style a parent keeps its button style",function(ctx)
    both(ctx,"style",function(first,second)
        local parent=CreateFrame("Frame",nil,UIParent)
        assert(first.SetButtonStyle(parent,"gold"))
        assert(button(second,parent).buttons[1].buttonStyle=="gold")
    end)
end)

ct.test("mixed/options unknown options never block a call",function(ctx)
    local lib=ctx.ns.newer
    local extra={lttUnknownOption=true}
    local function with(options)
        for k,v in pairs(extra) do options[k]=v end
        return options
    end
    assert(lib.NewWindow(with({title="A",render=render})))
    assert(lib.NewControl(UIParent,with({kind="button",title="A",run=render})))
    assert(lib.NewFieldRow(UIParent,with({title="A",get=function() return "" end,set=render})))
    assert(lib.NewForm(UIParent,{with({title="A",get=function() return "" end,set=render})},nil,with({})))
    assert(lib.NewDrawer(UIParent,with({back="Back",render=render})))
    assert(lib.NewSettingsWindow(with({native=true,app="Mixed",title="A",
        pages={with({id="home",title="Home",render=render})}})))
    local dialog,request=question(lib,UIParent,function() end)
    assert(dialog.Open(with(request)))
    dialog.Close()
end)

-- Same calls, same default look. Compare what each copy paints and measures.
ct.test("mixed/look defaults match the older copy",function(ctx)
    local log
    local function watch(object,methods)
        local index=getmetatable(object).__index
        for _,method in ipairs(methods) do
            hooksecurefunc(index,method,function(_,...)
                if not log then return end
                local line={method}
                for i=1,select("#",...) do
                    local v=select(i,...)
                    if type(v)=="number" then v=("%.3f"):format(v) end
                    if type(v)=="string" or type(v)=="boolean" then line[#line+1]=tostring(v) end
                end
                log[#log+1]=table.concat(line," ")
            end)
        end
    end
    local probe=CreateFrame("Frame",nil,UIParent)
    watch(probe,{"SetSize","SetHeight"})
    watch(probe:CreateTexture(),{"SetColorTexture","SetHeight","SetSize"})
    watch(probe:CreateFontString(),{"SetTextColor","SetFontObject"})
    local function paint(lib)
        log={}
        window(lib,"A").Open()
        button(lib)
        assert(lib.NewPanel(UIParent))
        assert(lib.NewControl(UIParent,{kind="check",title="A",get=render,set=render}))
        assert(lib.NewFieldRow(UIParent,{kind="money",title="A",get=function() return 1 end,set=render})).Layout(400)
        local dialog,request=question(lib,UIParent,function() end)
        assert(dialog.Open(request))
        dialog.Close()
        local result=log
        log=nil
        table.sort(result)
        return result
    end
    local before,after=paint(ctx.ns.old),paint(ctx.ns.newer)
    ctx.ok(#before>50,"too few paint calls: "..#before)
    ctx.eq(table.concat(after,"\n"),table.concat(before,"\n"))
end)
