-- #147: closed() gets the reason, and a hidden interface never answers a question.
local ct=...
local function library() return LibStub("LibThatThat-1.0") end
local function render() return 40 end
local function altZ()
    -- See test_foundation.lua: two empty functions of Blizzard's backpack button.
    local pack=MainMenuBarBackpackButton
    if pack and pack.BagSlotOnHide then pack.BagSlotOnHide=function() end; pack.BagSlotOnShow=function() end end
    UIParent:Hide();UIParent:Show()
end

ct.test("close reason/each way to close a window",function(ctx)
    local lib=library()
    for name,more in pairs({plain={},glyph={closeStyle="glyph"},controls={controls={lock={get=function() end,set=function() end}}},decision={decision=true},
        both={decision=true,controls={settings=function() end}}}) do
        local got,w,count,bad={},nil,0,false
        local host={title="Window",width=500,height=300,render=function() if bad then error("bad") end return 40 end,
            actions={{title="Cancel",run=function(v) v.Close() end}},
            closed=function(view,why) count=count+1;got.view,got.why=view,why end}
        for k,v in pairs(more) do host[k]=v end
        w=assert(lib.NewWindow(host))
        local function after(run,why)
            count,got={},{};count=0
            w.Open();run()
            ctx.eq(count,1,name.." "..why.." closed once");ctx.eq(got.view,w);ctx.eq(got.why,why,name)
        end
        after(function() ctx.click(w.close) end,"button")
        after(function() ctx.key(w.frame,"ESCAPE") end,"escape")
        after(function() w.Close() end,"addon")
        after(function() w.frame:Hide() end,"addon")
        after(function() ctx.click(w.buttons[1]) end,"addon")
        after(altZ,"hidden")
        ctx.ok(not w.frame:IsShown(),"the window came back")
        after(function() w.Close() end,"addon")
        if host.decision then
            after(function() bad=true;ctx.eq(select(2,w.Refresh()),"failed");bad=false end,"failed")
            after(function() ctx.click(w.close) end,"button")
        end
    end
end)

ct.test("close reason/a closed function can open the window again",function(ctx)
    local w
    local list={}
    w=assert(library().NewWindow({title="Again",render=render,closed=function(v,why)
        list[#list+1]=why
        if #list==1 then v.Open();v.Close() end
    end}))
    w.Open();ctx.click(w.close)
    ctx.eq(table.concat(list," "),"button addon")
    -- A function without the new value works as before.
    local old=0
    w=assert(library().NewWindow({title="Old",render=render,closed=function() old=old+1 end}))
    w.Open();w.Close();ctx.eq(old,1)
end)

ct.test("close reason/a question ends without an answer",function(ctx)
    local lib=library()
    local root=CreateFrame("Frame",nil,UIParent)
    local view=assert(lib.NewConfirmation(root))
    local no,yes,why,bad
    local function request(closed)
        return {title="Sell",summary="Sell this item?",label="Warning",reason="No refund.",confirmTitle="Sell",
            canConfirm=function() if bad then error("bad") end return true end,
            confirm=function() yes=yes+1 end,cancel=function(...) no=no+1;ctx.eq(select("#",...),0) end,
            closed=closed and function(reason) why[#why+1]=reason end or nil}
    end
    local function after(run,closed,answers,reason)
        no,yes,why,bad=0,0,{},false
        root:Show()
        assert(view.Open(request(closed)));run()
        ctx.eq(no,answers,tostring(reason).." answers");ctx.eq(table.concat(why," "),reason or "");ctx.eq(yes,0)
        root:Show();ctx.ok(not view.frame:IsShown(),"the question came back")
    end
    local function button() ctx.click(view.cancel) end
    local function escape() ctx.key(view.frame,"ESCAPE") end
    local function parent() root:Hide() end
    local function failed() bad=true;ctx.eq(select(2,view.Refresh()),"failed") end
    after(button,true,1);after(escape,true,1)
    after(altZ,true,0,"hidden");after(parent,true,0,"hidden")
    after(view.Close,true,0,"addon");after(failed,true,0,"failed")
    after(escape,true,1);after(view.Close,true,0,"addon")
    -- A request without closed gets cancel each time, as before.
    for _,run in ipairs({button,escape,altZ,parent,view.Close,failed}) do after(run,false,1) end
    -- Yes is an answer.
    no,yes,why,bad=0,0,{},false
    assert(view.Open(request(true)));ctx.click(view.confirm)
    ctx.eq(yes,1);ctx.eq(no,0);ctx.eq(#why,0)
    -- The place for a question is free again after each close.
    assert(view.Open(request(true)));view.Close()
end)

ct.test("close reason/a copy window",function(ctx)
    local why
    local copy=assert(library().NewCopyWindow(nil,{native=true,closed=function(...) why={...} end}))
    local function after(run,reason)
        why=nil
        assert(copy.Show("quick","Report","safe","Copy"))
        run(GetCurrentKeyBoardFocus())
        ctx.eq(why and why[1],reason);ctx.eq(copy.IsOpen(),false)
    end
    after(function(edit) edit:GetScript("OnEscapePressed")(edit) end,"escape")
    after(function(edit) edit:GetScript("OnEnterPressed")(edit) end,"button")
    after(function() copy.Close() end,"addon")
    after(altZ,"hidden")
end)
