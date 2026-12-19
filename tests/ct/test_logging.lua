local ct = ...
local function stamp() return "19:32:25" end
local function logger(host)
    host.timestamp = host.timestamp or stamp
    return assert(LibStub("LibThatThat-1.0").NewLogger(host))
end

ct.test("standard log levels, lazy filters, exact lines and independent clients",function(ctx)
    local entries, stamps, changes, before = {},0,0,#ctx.said()
    local log = logger({addon="SellThat",entries=entries,limit=200,
        timestamp=function() stamps=stamps+1; return stamp() end,
        onChange=function(action) if action=="append" then changes=changes+1 end end})
    local other = logger({addon="Other",entries={}})
    ctx.eq(log.GetLevel(),"INFO")
    ctx.eq(log.IsEnabled("debug"),false)
    ctx.eq(log.Debug("Auction","no"),false)
    ctx.eq(log.Trace("Auction","no"),false)
    ctx.eq(stamps,0)
    ctx.eq(log.SetLevel("trace"),"TRACE")
    for i, name in ipairs({"Trace","Debug","Info","Warn","Error","Fatal"}) do
        assert(log[name]("Auction","Stack %d",i))
        assert(log.Log(name,"Auction","Stack %d",i))
        local expected="19:32:25 [SellThat] ["..name:upper().."] [Auction] Stack "..i
        ctx.eq(entries[2*i-1],expected)
        ctx.eq(entries[2*i],expected)
    end
    ctx.eq(stamps,12)
    ctx.eq(changes,12)
    ctx.eq(log.Count(),12)
    ctx.eq(log.Entries(),entries)
    ctx.eq(other.Count(),0)
    ctx.eq(other.GetLevel(),"INFO")
    ctx.eq(log.SetLevel("WARN"),"WARN")
    ctx.eq(log.Record("Bags","ignored"),false)
    assert(log.Failure("Bags","failed"))
    ctx.eq(log.SetLevel("OFF"),"OFF")
    ctx.eq(log.Fatal("Bags","ignored"),false)
    ctx.eq(log.Log("off","Bags","ignored"),nil)
    ctx.eq(log.SetLevel("all"),nil)
    ctx.eq(log.GetLevel(),"OFF")
    ctx.eq(stamps,13)
    ctx.eq(#ctx.said(),before)
    ctx.eq(#ctx.sent(),0)
end)

ct.test("Closest Vendor and DDT preserve both clocks, repeated markers and existing history",function(ctx)
    for _,input in ipairs({{"Closest Vendor",1000,0},{"Don't Do That",500,1797600000}}) do
        local name,limit,now=unpack(input)
        local first={t=now,msg="earlier evidence"}
        local store={enabled=false,entries={first},max=limit}
        local clocks,reads,before=0,0,#ctx.said()
        local log=logger({addon=name,entries=function() reads=reads+1;return store.entries end,
            debug=function() return store.enabled end,setDebug=function(on) store.enabled=on end,
            limit=function() return store.max end,clock=function() clocks=clocks+1;return now end})
        ctx.eq(log.GetLimit(),limit)
        ctx.eq(log.Add("ignored"),false)
        ctx.eq(reads,0)
        ctx.eq(clocks,0)
        ctx.eq(log.SetLevel("trace"),"INFO","host gate has priority")
        for _,on in ipairs({true,true,false,false}) do
            local ok,state=log.HandleCommand(on and "DEBUG on" or "debug off")
            ctx.eq(ok,true)
            ctx.eq(state,on)
            ctx.eq(log.IsEnabled(),on)
        end
        local base="19:32:25 ["..name.."] [DEBUG] [Log] debug log turned "
        ctx.same(log.Lines(),{"earlier evidence",base.."on",base.."on",base.."off"})
        ctx.eq(store.entries[1],first)
        ctx.eq(store.entries[4].t,now)
        ctx.eq(clocks,3)
        assert(log.SetDebug(true))
        for i=1,limit+5 do assert(log.Add("sale %d",i)) end
        ctx.eq(log.Count(),limit)
        ctx.eq(store.entries[1].msg,"19:32:25 ["..name.."] [DEBUG] [Log] sale 6")
        store.max=2
        assert(log.Trim())
        ctx.eq(log.Count(),2)
        assert(log.Add("raw %s",{}))
        ctx.eq(log.Lines(1)[1],"19:32:25 ["..name.."] [DEBUG] [Log] raw %s")
        ctx.eq(#ctx.said(),before)
        ctx.eq(#ctx.sent(),0)
    end
end)

ct.test("KeepThat and CheckThat retain session failures when recording is off",function(ctx)
    for _,name in ipairs({"KeepThat","CheckThat"}) do
        local enabled,errors,lines=false,{},{}
        local function gate() return enabled end
        local log=logger({addon=name,entries=lines,recording=gate,debug=gate,
            clock=name=="CheckThat" and function() return 18.5 end or nil,
            onError=function(area,text,level) errors[area]=level.." "..text end})
        ctx.eq(log.GetLimit(),300)
        ctx.eq(log.IsEnabled("info"),false)
        ctx.eq(log.Failure("Bags","disabled"),false)
        ctx.eq(errors.Bags,"ERROR disabled")
        ctx.eq(#lines,0)
        enabled=true
        assert(log.Debug("Bags","Scan complete"))
        local text="19:32:25 ["..name.."] [DEBUG] [Bags] Scan complete"
        if name=="CheckThat" then ctx.same(lines[1],{t=18.5,msg=text}) else ctx.eq(lines[1],text) end
        assert(log.Clear())
        ctx.eq(#lines,0)
        ctx.eq(errors.Bags,"ERROR disabled")
    end
end)

ct.test("log command confirms once, rejects a stale profile and leaves unrelated data alone",function(ctx)
    local first,second={"prior"},{"keep"}
    local entries,accept,cancel,shown=first
    local log=logger({addon="KeepThat",entries=function() return entries end})
    local ui={show=function(history) shown=history.Lines() end,
        confirmClear=function(yes,no) accept,cancel=yes,no end}
    assert(log.HandleCommand(" log ",ui))
    ctx.same(shown,first)
    shown[1]="only a snapshot"
    ctx.eq(first[1],"prior")
    for _,bad in ipairs({"log purge","log clear now","debug","debug off now","debug true","log\nclear"}) do
        ctx.eq(log.HandleCommand(bad,ui),nil)
        ctx.eq(accept,nil)
    end
    assert(log.HandleCommand("log clear",ui))
    cancel()
    ctx.eq(accept(),nil)
    assert(log.HandleCommand("log clear",ui))
    entries=second
    ctx.eq(accept(),nil)
    ctx.same(first,{"prior"})
    ctx.same(second,{"keep"})
    assert(log.HandleCommand("log clear",ui))
    local earlier=accept
    assert(log.HandleCommand("log clear",ui))
    ctx.eq(earlier(),nil)
    ctx.eq(#second,1)
    assert(accept())
    assert(log.Info("UI","new"))
    ctx.eq(accept(),nil)
    ctx.eq(#second,1)
    ctx.eq(log.Entries(),second)
    ctx.eq(log.HandleCommand("log clear",{}),nil)
    ctx.eq(log.HandleCommand("log clear",{confirmClear=function(yes) accept=yes;return false end}),nil)
    ctx.eq(accept(),nil)
    ctx.eq(#second,1)
end)

ct.test("storage, format and observer failures cannot erase or repeat records",function(ctx)
    local new=LibStub("LibThatThat-1.0").NewLogger
    for _,opts in ipairs({{}, {addon="[Host]",entries={}}, {addon="Host",entries={},level="ANY"},
        {addon="Host",entries={},limit=0},{addon="Host",entries={},limit=math.huge},
        {addon="Host",entries={},clock=3},{addon="Host",entries={},debug=1}}) do
        ctx.eq(new(opts),nil)
    end
    local lines={"kept"}
    local function fail() error("host callback") end
    local function invalid() return 0/0 end
    for _,broken in ipairs({{entries=fail},{clock=invalid},{clock=fail},{limit=invalid},
        {timestamp=fail},{timestamp=function()return "24:00:00" end},{limit=fail}}) do
        broken.addon="Host"
        broken.entries=broken.entries or lines
        ctx.eq(logger(broken).Info("Test","event"),nil)
        ctx.same(lines,{"kept"})
    end
    local log,nested
    log=logger({addon="Host",entries=lines,onError=fail,
        onChange=function() nested=log.Info("Test","again");fail() end})
    ctx.eq(log.Log("OTHER","Test","message"),nil)
    ctx.eq(log.Info("","message"),nil)
    ctx.eq(log.Info("[Test]","message"),nil)
    ctx.eq(log.Info("Test"," \n"),nil)
    ctx.eq(log.Warn("Test","new %s","line\nbreak"),nil)
    ctx.eq(log.Info("Test","  "),nil)
    ctx.eq(log.Info("Test",{}),nil)
    ctx.eq(#lines,1)
    assert(log.Error("Area","message"))
    ctx.eq(nested,nil)
    ctx.eq(#lines,2)
    ctx.eq(log.SetLimit(-1),nil)
    assert(log.SetLimit(1))
    ctx.same(log.Lines(),{"19:32:25 [Host] [ERROR] [Area] message"})
    ctx.same(log.Lines(0),{})
    ctx.eq(log.Lines(-1),nil)
    ctx.eq(log.SetDebug(true),true)
    ctx.eq(log.SetDebug(false),false)
end)

ct.test("failed debug state changes never report a successful stop",function(ctx)
    local enabled, entries=true,{}
    local log=logger({addon="Host",entries=entries,debug=function() return enabled end,
        setDebug=function() error("write failed") end})
    local ok,why=log.HandleCommand("debug off")
    ctx.eq(ok,nil)
    ctx.eq(why,"setDebug")
    ctx.eq(#entries,0)
    ctx.eq(log.IsEnabled("DEBUG"),true)
end)
