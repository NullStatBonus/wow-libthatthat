local ct=...
ct.test("CheckThat reads old entries and new timestamped bodies without mixing clocks",function(ctx)
    local evidence=ctx.ns.Evidence
    for _,shape in ipairs({"strings","entries"}) do
        local timed=shape=="entries"
        local old="prior evidence"
        local list={timed and {t=0,msg=old} or old}
        local src={global="FixtureDB",path="log",format=shape}
        local env={FixtureDB={log=list}}
        local plan={logs={host=src}}
        local a={kind="log",source="host",contains="debug log turned on"}
        local snapshot=evidence.Snapshot(plan,env,{assertions={a}})
        local log=assert(LibStub("LibThatThat-1.0").NewLogger({
            addon="Example",entries=list,clock=timed and function() return 1.5 end or nil}))
        assert(log.SetDebug(true))
        local lines,times=evidence.ReadLog(src,env)
        ctx.eq(lines[1],old)
        assert(lines[2]:find("[Example] [DEBUG] [Log] debug log turned on",1,true))
        if timed then ctx.same(times,{0,1.5}) else ctx.eq(times,nil) end
        ctx.eq(evidence.CheckLog(a,snapshot,plan,env),"pass")
        local fresh=evidence.Snapshot(plan,env,{assertions={a}})
        ctx.eq(evidence.CheckLog(a,fresh,plan,env),"unverified")
    end
end)
