-- What the notice tests share. Several files, because CheckThat stops one after 300 seconds.
local state={}
local function setup()
    local lib=LibStub("LibThatThat-1.0")
    state.combat,state.sounds=false,{}
    InCombatLockdown=function() return state.combat end
    PlaySound=function(id,channel) state.sounds[#state.sounds+1]=id..":"..channel end
    PlaySoundFile=function(file,channel) state.sounds[#state.sounds+1]=file..":"..channel end
    local log={}
    local open={}
    local function source(id,options)
        options=options or {}
        options.title,options.saved=options.title or id,options.saved or {}
        local v=assert(lib.RegisterNotices(id,options))
        open[#open+1]=v
        return v
    end
    local listener=assert(lib.ObserveNotices("test",function(event,r) log[#log+1]=event.." "..r.title end))
    open[#open+1]=listener
    local function take()
        local text=table.concat(log,", ")
        for i=#log,1,-1 do log[i]=nil end
        return text
    end
    return lib,source,take,function() for _,v in ipairs(open) do v.Release() end end
end
local function send(source,title,urgency,more)
    local o=more or {}
    o.type,o.title,o.urgency="test",title,urgency
    return source.Send(o)
end
-- Wrap one test: a clean bus before it, and nothing left after it.
local function check(run)
    return function(ctx)
        local lib,source,take,done=setup()
        run(ctx,lib,source,take)
        done()
        ctx.advance(.1)
        for _,list in pairs(lib.notices.shown) do ctx.eq(#list,0) end
        ctx.eq(#lib.notices.waiting,0)
        ctx.eq(next(lib.notices.sources),nil)
        ctx.eq(lib.notices.frame:GetScript("OnUpdate"),nil)
    end
end
local function rows(lib,place)
    local out={}
    for _,row in ipairs(lib.notices.root.places[place or "shared"].rows) do
        if row:IsVisible() then out[#out+1]=row end
    end
    return out
end
local function titles(list)
    local out={}
    for i,row in ipairs(list) do out[i]=row.title:GetText() end
    return table.concat(out," ")
end
-- Shared settings as a player change would save them.
local function shared(changed,more)
    local s={changed=changed,revision=1,writer="W"}
    for k,v in pairs(more or {}) do s[k]=v end
    return {notices={version=1,shared=s}}
end
local function shows(lib,place)
    local titles={}
    for _,e in ipairs(lib.notices.shown[place] or {}) do titles[#titles+1]=e.title end
    return table.concat(titles,",")
end
-- Without saved settings from an earlier test.
local function fresh(run)
    return check(function(ctx,lib,...)
        lib.notices.settings=nil
        lib.notices.impl.Wake()
        run(ctx,lib,...)
        lib.notices.settings=nil
    end)
end
local function handle(ctx,lib,run)
    local calls,saved=0,{}
    local s=assert(lib.NoticeSettings("S",{saved=saved,changed=function() calls=calls+1 end}))
    run(s,saved,function() local n=calls; calls=0; return n end)
    s.Release()
    ctx.eq(next(lib.notices.handles),nil)
    ctx.eq(lib.notices.move,nil)
end
local function text(frame,want)
    for _,r in ipairs({frame:GetRegions()}) do
        if r:GetObjectType()=="FontString" and r:IsVisible() and (r:GetText() or ""):find(want,1,true) then return frame end
    end
    for _,child in ipairs({frame:GetChildren()}) do
        local found=child:IsVisible() and text(child,want)
        if found then return found end
    end
end
local function box(frame)
    if frame:GetObjectType()=="CheckButton" then return frame end
    for _,child in ipairs({frame:GetChildren()}) do
        local found=box(child)
        if found then return found end
    end
end
local function sampleFrame()
    for _,f in ipairs({UIParent:GetChildren()}) do if f.rows and f.buttons and f:IsShown() then return f end end
end
return {state=state,send=send,check=check,fresh=fresh,rows=rows,titles=titles,shared=shared,shows=shows,handle=handle,text=text,box=box,sampleFrame=sampleFrame}
