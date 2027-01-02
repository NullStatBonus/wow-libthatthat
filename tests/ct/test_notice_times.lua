-- #142: a history shows the first and the last time, and every event belongs to one send.
local ct=...
local function setup(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local events={}
    local clock=1000
    time=function() return clock end
    local source=assert(lib.RegisterNotices("Times",{title="Times",saved={}}))
    local listener=assert(lib.ObserveNotices("History",function(event,r) events[#events+1]=r end))
    return source,events,function(seconds) clock=clock+seconds end,lib,listener
end
local function send(source,title,key,more)
    local notice={type="t",title=title,key=key,duration=5}
    for k,v in pairs(more or {}) do notice[k]=v end
    return source.Send(notice)
end

ct.test("notice times/a repeat keeps the first time and adds the last one",function(ctx)
    local source,events,pass=setup(ctx)
    local first=GetTime()
    send(source,"one","k");ctx.advance(.5)
    ctx.eq(events[1].result,"shown");ctx.eq(events[1].at,1000);ctx.eq(events[1].lastAt,1000);ctx.eq(events[1].gameTime,first)
    pass(7)
    local second=GetTime()
    ctx.ok(second>first)
    send(source,"two","k");ctx.advance(.5)
    ctx.eq(events[2].result,"updated");ctx.eq(events[2].at,1000);ctx.eq(events[2].lastAt,1007);ctx.eq(events[2].gameTime,second)
    -- The end belongs to the last send, not to the moment of the end.
    source.Cancel("k");ctx.advance(.5)
    ctx.eq(events[3].result,"cancelled");ctx.eq(events[3].lastAt,1007);ctx.eq(events[3].gameTime,second)
    ctx.eq(events[1].lastAt,1000,"an old event changed")
end)

ct.test("notice times/every event names one send",function(ctx)
    local source,events,_,lib=setup(ctx)
    local sends={}
    local function put(title,key,more)
        local ok,why,id,count=send(source,title,key,more)
        ctx.eq(ok,true)
        ctx.eq(type(id),"number");ctx.eq(type(count),"number")
        local name=id.." "..count
        ctx.eq(sends[name],nil,"two sends share "..name)
        sends[name]=title
        return why,id,count
    end
    local why,id,count=put("a","k")
    ctx.eq(why,nil);ctx.eq(count,1)
    local _,again,twice=put("b","k")
    ctx.eq(again,id);ctx.eq(twice,2)
    -- The old one ends and a new one with the same key starts before the next update.
    source.Cancel("k")
    local _,other=put("c","k")
    ctx.ok(other~=id)
    put("d","k");put("e")
    ctx.advance(30)
    local settings=assert(lib.NoticeSettings("Mute",{saved={}}))
    assert(settings.SetAddon("Times",{muted=true}))
    ctx.eq((put("f","k")),"muted")
    ctx.advance(1)
    local heard={}
    for _,r in ipairs(events) do
        local title=sends[r.id.." "..r.count]
        ctx.eq(title,r.title,r.result)
        heard[title]=(heard[title] or "")..r.result.." "
    end
    ctx.eq(heard.b,"updated cancelled ")
    ctx.ok(heard.c==nil or not heard.c:find("expired"),"c ended with d")
    ctx.ok(heard.d:find("expired"));ctx.eq(heard.f,"muted ")
end)

ct.test("notice times/the first two results stay as they were",function(ctx)
    local source=setup(ctx)
    local ok,why=send(source,"a","k");ctx.eq(ok,true);ctx.eq(why,nil)
    ok,why=send(source,"a","k",{type="u"});ctx.eq(ok,nil);ctx.eq(why,"type")
    ctx.eq(select("#",send(source,"a","k",{type="u"})),2)
    for i=1,19 do send(source,"n"..i) end
    ok,why=send(source,"more");ctx.eq(ok,false);ctx.eq(why,"full");ctx.eq(select(3,send(source,"more")),nil)
    source.SetEnabled(false)
    ok,why=send(source,"off");ctx.eq(ok,false);ctx.eq(why,"disabled")
end)
