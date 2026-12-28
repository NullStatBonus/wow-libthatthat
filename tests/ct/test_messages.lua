-- The shared message bus between addons: events, shared values, questions, limits and handles.
local ct=...
local function test(name,run)
    ct.test("messages/"..name,function(ctx)
        local lib=LibStub("LibThatThat-1.0")
        local open={}
        local function peer(id)
            local v=assert(lib.RegisterMessages(id))
            open[#open+1]=v
            return v
        end
        local handler,errors=geterrorhandler,{}
        geterrorhandler=function() return function(why) errors[#errors+1]=tostring(why) end end
        run(ctx,lib,peer,errors)
        geterrorhandler=handler
        for _,v in ipairs(open) do v.Release() end
        ctx.eq(next(lib.messages.peers),nil);ctx.eq(next(lib.messages.listeners),nil);ctx.eq(next(lib.messages.queue),nil)
        ctx.eq(lib.messages.draining,nil);ctx.eq(lib.messages.asking,0)
    end)
end
local function fails(ctx,reason,ok,why) ctx.eq(ok,nil);ctx.eq(why,reason) end

test("an event reaches every listener once, in one order",function(ctx,lib,peer)
    local a,b,c=peer("A"),peer("B"),peer("C")
    local log={}
    local function hear(who,name) return assert(who.Listen("A","sold",function(v,info)
        log[#log+1]=name..tostring(v).." "..info.topic..info.from..info.kind
        if name=="b" and v==1 then assert(a.Send("sold",2)) end
    end)) end
    local first=hear(b,"b");hear(c,"c")
    ctx.eq(a.Send("sold",1),true)
    -- The answer to 1 waits until everyone heard 1. No time passes.
    ctx.eq(table.concat(log,","),"b1 soldAevent,c1 soldAevent,b2 soldAevent,c2 soldAevent")
    log={}
    first.Release();first.Release()
    assert(a.Send("sold"));assert(a.Send("other",3));assert(b.Send("sold",4))
    ctx.eq(table.concat(log,","),"cnil soldAevent")
end)

test("a listener can leave, join and release during a message",function(ctx,lib,peer)
    local a,b=peer("A"),peer("B")
    local log,second,late={}
    assert(b.Listen("A","t",function(v)
        log[#log+1]="first"..v
        second.Release()
        if not late then late=assert(b.Listen("A","t",function(x) log[#log+1]="late"..x end)) end
    end))
    second=assert(b.Listen("A","t",function(v) log[#log+1]="second"..v end))
    assert(a.Send("t",1));assert(a.Send("t",2))
    ctx.eq(table.concat(log,","),"first1,first2,late2")
end)

test("a shared value waits for a late addon and ends with its owner",function(ctx,lib,peer)
    local b=peer("B")
    fails(ctx,"none",b.Read("A","profile"))
    local a,seen=peer("A"),{}
    fails(ctx,"none",b.Read("A","profile"))
    assert(a.Share("profile",{name="x",on=false}))
    assert(b.Listen("A","profile",function(v,info) seen[#seen+1]=info.kind..tostring(v and v.name) end))
    ctx.eq(#seen,0,"a listener reads the current value itself")
    local got=b.Read("A","profile")
    ctx.eq(got.name,"x");ctx.eq(got.on,false)
    got.name="changed"
    ctx.eq(b.Read("A","profile").name,"x")
    assert(a.Share("ready",false));ctx.eq(b.Read("A","ready"),false)
    assert(a.Share("profile",{name="y"}));assert(a.Share("profile",nil))
    fails(ctx,"none",b.Read("A","profile"))
    assert(a.Share("profile",{name="z"}))
    a.Release()
    fails(ctx,"none",b.Read("A","profile"))
    ctx.eq(table.concat(seen,","),"statey,statenil,statez,statenil")
    fails(ctx,"released",a.Share("profile",1));fails(ctx,"released",a.Send("t"))
    ctx.eq(a.Release(),true)
    assert(peer("A").Send("t"))
end)

test("an addon that comes back keeps its new values",function(ctx,lib,peer)
    local a,b,log=peer("A"),peer("B"),{}
    local again
    for _,topic in ipairs({"x","y"}) do
        assert(a.Share(topic,1))
        assert(b.Listen("A",topic,function(v)
            log[#log+1]=topic..tostring(v)
            if not again then again=peer("A");assert(again.Share("x",2));assert(again.Share("y",2)) end
        end))
    end
    a.Release()
    ctx.eq(#log,4);ctx.eq(log[3]..log[4],"x2y2")
    ctx.eq(b.Read("A","x"),2);ctx.eq(b.Read("A","y"),2)
end)

test("a question gets its answer at once",function(ctx,lib,peer,errors)
    local sell,keep=peer("Sell"),peer("Keep")
    fails(ctx,"nobody",sell.Ask("Keep","kept",117));fails(ctx,"nobody",sell.Ask("Missing","kept",117))
    local answer=assert(keep.Answer("kept",function(id,info)
        ctx.eq(info.from..info.kind,"Sellquestion")
        if id==0 then return end
        if id=="bad" then error("broken") elseif id=="frame" then return UIParent end
        return id==117
    end))
    fails(ctx,"registered",keep.Answer("kept",function() end))
    local ok,kept=sell.Ask("Keep","kept",117);ctx.eq(ok,true);ctx.eq(kept,true)
    ok,kept=sell.Ask("Keep","kept",1);ctx.eq(ok,true);ctx.eq(kept,false)
    fails(ctx,"error",sell.Ask("Keep","kept","bad"));ctx.eq(#errors,1)
    fails(ctx,"value",sell.Ask("Keep","kept","frame"))
    fails(ctx,"none",sell.Ask("Keep","kept",0))
    answer.Release();fails(ctx,"nobody",sell.Ask("Keep","kept",117))
    -- An old handle cannot remove the answer that replaced it.
    assert(keep.Answer("kept",function() return "new" end));answer.Release()
    ctx.eq(select(2,sell.Ask("Keep","kept",1)),"new")
end)

test("one question reaches every other addon",function(ctx,lib,peer)
    local sell,keep,other,bad=peer("Sell"),peer("Keep"),peer("Other"),peer("Bad")
    ctx.eq(next((sell.AskAll("keep",1))),nil)
    for _,p in ipairs({sell,keep}) do assert(p.Answer("keep",function(id) return id==1 end)) end
    assert(other.Answer("keep",function() end));assert(bad.Answer("keep",function() error("x") end))
    local answers,failed=sell.AskAll("keep",1)
    ctx.eq(answers.Keep,true);ctx.eq(answers.Sell,nil);ctx.eq(answers.Bad,nil)
    ctx.eq(failed.Bad,"error");ctx.eq(failed.Other,"none");ctx.eq(failed.Keep,nil)
    fails(ctx,"topic",sell.AskAll("",1))
end)

test("an addon can listen to a topic of every other addon",function(ctx,lib,peer)
    local a,b,c=peer("A"),peer("B"),peer("C")
    local log={}
    assert(a.Listen("*","sold",function(v,info) log[#log+1]=info.from..v end))
    assert(a.Send("sold",1));assert(b.Send("sold",2));assert(c.Send("sold",3))
    ctx.eq(table.concat(log,","),"B2,C3")
    fails(ctx,"id",lib.RegisterMessages("*"));fails(ctx,"none",a.Read("*","sold"))
end)

test("only plain data passes, and everyone has a copy",function(ctx,lib,peer)
    local a,b,c=peer("A"),peer("B"),peer("C")
    local got={}
    for i,p in ipairs({b,c}) do assert(p.Listen("A","t",function(v) got[i]=v; v.list[1]="changed"..i end)) end
    local mine={list={"x"},[2]=true}
    assert(a.Send("t",mine))
    ctx.eq(mine.list[1],"x");ctx.eq(got[1].list[1],"changed1");ctx.eq(got[2].list[1],"changed2");ctx.eq(got[2][2],true)
    got={}
    local loop={};loop.me=loop
    local deep={};local at=deep;for _=1,9 do at.x={};at=at.x end
    local big={};for i=1,501 do big[i]=i end
    for _,bad in ipairs({function() end,UIParent,setmetatable({},{}),{f=function() end},{[{}]=1},loop,deep,{big,big}}) do
        fails(ctx,"value",a.Send("t",bad));fails(ctx,"value",a.Share("t",bad));fails(ctx,"value",b.Ask("A","t",bad))
        fails(ctx,"value",b.AskAll("t",bad))
    end
    ctx.eq(#got,0);fails(ctx,"none",b.Read("A","t"))
    assert(a.Send("other",big))
end)

test("a protected value goes nowhere",function(ctx,lib,peer)
    local a,b,heard=peer("A"),peer("B"),0
    assert(b.Listen("A","t",function() heard=heard+1 end));assert(a.Answer("q",function() return "hidden" end))
    local old=issecretvalue
    issecretvalue=function(v) return v=="hidden" end
    for _,bad in ipairs({"hidden",{"hidden"},{x={y="hidden"}},{hidden=1}}) do
        fails(ctx,"protected",a.Send("t",bad));fails(ctx,"protected",a.Share("t",bad));fails(ctx,"protected",b.Ask("A","q",bad))
    end
    fails(ctx,"protected",b.Ask("A","q"));fails(ctx,"protected",a.Send("hidden",1))
    fails(ctx,"protected",b.Read("hidden","t"));fails(ctx,"protected",b.Listen("A","hidden",function() end))
    fails(ctx,"protected",lib.RegisterMessages("hidden"))
    ctx.eq(select(2,b.AskAll("q")).A,"protected")
    issecretvalue=old
    ctx.eq(heard,0)
end)

test("bad names and callbacks are refused",function(ctx,lib,peer)
    local a=peer("A")
    fails(ctx,"registered",lib.RegisterMessages("A"));fails(ctx,"registered",lib.RegisterMessages("LibThatThat"))
    fails(ctx,"id",lib.RegisterMessages());fails(ctx,"id",lib.RegisterMessages(""))
    fails(ctx,"topic",a.Send());fails(ctx,"topic",a.Share("",1));fails(ctx,"from",a.Read(nil,"t"));fails(ctx,"from",a.Ask("","t"))
    fails(ctx,"callback",a.Listen("A","t"));fails(ctx,"callback",a.Answer("t",{}))
end)

test("a broken listener stops nobody",function(ctx,lib,peer,errors)
    local a,b,heard=peer("A"),peer("B"),0
    assert(b.Listen("A","t",function() error("x") end));assert(b.Listen("A","t",function() heard=heard+1 end))
    assert(a.Send("t"));assert(a.Send("t"))
    ctx.eq(heard,2);ctx.eq(#errors,2)
end)

test("addons that answer each other without end stop",function(ctx,lib,peer)
    local a,b,count,why=peer("A"),peer("B"),0
    assert(b.Listen("A","t",function() count=count+1; local _,w=b.Send("t"); why=why or w end))
    assert(a.Listen("B","t",function() count=count+1; local _,w=a.Send("t"); why=why or w end))
    assert(a.Send("t"));ctx.eq(count,16);ctx.eq(why,"depth")
    assert(a.Send("t"));ctx.eq(count,32,"the next message starts again")
    local asked=0
    assert(a.Answer("q",function() asked=asked+1; return select(2,a.Ask("A","q")) end))
    ctx.eq(select(2,b.Ask("A","q")),"depth");ctx.eq(asked,8)
end)

test("many messages arrive, and a flood from one listener is refused",function(ctx,lib,peer)
    local a,b,count,full=peer("A"),peer("B"),0,0
    assert(b.Listen("A","t",function() count=count+1 end))
    for i=1,3000 do assert(a.Send("t",i)) end
    ctx.eq(count,3000)
    assert(b.Listen("A","go",function() for _=1,1100 do
        local ok,why=a.Send("t")
        if ok==false and why=="full" then full=full+1 end
    end end))
    assert(a.Send("go"));ctx.eq(count,4000);ctx.eq(full,100)
end)

test("a stream of rows arrives whole and in order",function(ctx,lib,peer)
    local a,b,c=peer("A"),peer("B"),peer("C")
    local rows,last=0,0
    assert(b.Listen("A","rows",function(list) list[1].n=-1 end)) -- must not reach the next listener
    assert(c.Listen("A","rows",function(list) for _,row in ipairs(list) do ctx.eq(row.n,last+1); last=row.n; rows=rows+1 end end))
    local n=0
    for _=1,50 do
        local list={}
        for i=1,200 do n=n+1; list[i]={n=n,item=117} end
        assert(a.Send("rows",list));ctx.eq(list[1].n,n-199)
    end
    ctx.eq(rows,10000)
end)

test("messages do not wait for combat and show nothing",function(ctx,lib,peer)
    local a,b,heard=peer("A"),peer("B"),0
    local old=InCombatLockdown
    InCombatLockdown=function() return true end
    local events=#lib.notices.events
    assert(b.Listen("A","t",function() heard=heard+1 end));assert(a.Send("t"))
    InCombatLockdown=old
    ctx.eq(heard,1);ctx.eq(#lib.notices.events,events)
end)
