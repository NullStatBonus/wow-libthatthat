-- Run in each pinned CheckThat checkout. The addon and its old compiled plan never change.
local path, mode, toc, save = arg[1], arg[2], tonumber(arg[3]), arg[4]
local ns, _, _, _, H = dofile("tests/harness.lua")()
H.stubClient({toc=toc})
H.plain(ns)
local function read(file)
    local f = assert(io.open(file, "rb"))
    local text = f:read("*a")
    f:close()
    return text
end
local plan = read(path.."/wayfarer-1.4.ct")
local digest = assert(plan:match("^!CT1!(%x+)!"))
assert(digest == "814f7379")
local app, db, host, time = ns.App, {}, {history={"confirm: declined old"}}, 1000
if mode=="resume" or mode=="ddt-resume" then
    local prior = assert(ns.Json.Decode(read(save)))
    db, host = prior.db, prior.host
end
local api = ns.Facts.API()
local env = {CheckThat=api, CheckThatDB={global=db}, WayfarerDB=host,
    time=function() return time end, UnitName=function() return "Tester" end,
    GetRealmName=function() return "Test" end, IsAddOnLoaded=function() return true end,
    GetBuildInfo=function() return "test", "1", "test", toc end}
app.Init(db, env)
local function persist()
    local f = assert(io.open(save, "wb"))
    f:write(assert(ns.Json.Encode({db=db,host=host})))
    f:close()
end
-- DDT's original trainer category is Forever-only. Only simulated evidence enters the real runner.
if mode:match("^ddt") then
    local provider, starts = nil, 0
    local ddt = {Adapter={checkThat=function()return provider end}}
    assert(loadfile(arg[5]))("DontDoThat",ddt)
    local bridge = ddt.CheckThat
    bridge.Start({runStarted=function()starts=starts+1 end})
    assert(not bridge.RunOpen() and not bridge.RegisterCommands() and not bridge.RegisterRunHook())
    provider=api
    assert(bridge.RegisterCommands() and bridge.RegisterRunHook())
    local old = {Adapter={checkThat=function()return {API_VERSION=1} end}}
    assert(loadfile(arg[5]))("DontDoThat",old)
    assert(not old.CheckThat.RegisterRunHook() and not old.CheckThat.RegisterCommands())
    if mode~="ddt-resume" then host.history={{t=999,msg="confirm: declined earlier"}} end
    local log=host.history
    env.DontDoThatDB={global={log={entries=log}}}
    if mode~="ddt-resume" then
        assert(app.ImportPlan(read(path.."/purchases-1.4.ct")))
        assert(app.Start("DontDoThat",{"p3"}))
        app.Begin()
    end
    local run, ctx, step=app.Current()
    assert(bridge.RunOpen() and starts==1 and run.planDigest=="90204492")
    assert(step.id=="ddt.p.8")
    local snap=ns.Evidence.Snapshot(ctx.plan,env,step)
    local function verdict(n)
        return ns.Evidence.CheckLog(step.assertions[n],snap,ctx.plan,env)
    end
    assert(verdict(1)=="unverified" and not app.AutoSettle())
    if mode=="ddt-save" then return persist() end
    -- Execute the host's actual sample popup with both responses under the
    -- matching trainer plan. Observe effects independently of marker wording.
    local timers,purchases,shown={},0,0
    ddt.L=setmetatable({},{__index=function(_,k)return k end})
    ddt.UIHelpers={BannerText=function(_,name)return name end}
    local function bought()purchases=purchases+1 end
    local game=setmetatable({DontDoThatDB=env.DontDoThatDB,StaticPopupDialogs={},
        BuyMerchantItem=bought,BuyTrainerService=bought,
        C_Timer={After=function(_,f)timers[#timers+1]=f end}}, {__index=_G})
    game._G=game
    game.StaticPopup_Show=function(id,text,_,data)
        assert(id=="DONTDOTHAT_SAMPLE" and data.sample and text:find("Sample: Frost Nova",1,true))
        shown=shown+1
        return {}
    end
    setfenv(assert(loadfile(arg[6])),game)("DontDoThat",ddt)
    local before=#log
    for _,response in ipairs({"OnAccept","OnCancel"}) do
        assert(ddt.Demo.Preview("prompt"))
        game.StaticPopupDialogs.DONTDOTHAT_SAMPLE[response]()
        assert(#log==before and purchases==0 and verdict(1)=="unverified" and not app.AutoSettle())
    end
    ddt.Demo.Interrupt()
    for _,fire in ipairs(timers) do fire() end
    assert(shown==2 and not ddt.Demo.Active() and #log==before and purchases==0)
    log[2]={t=1001,msg="sample confirm: declined Frost Nova"}
    assert(verdict(1)=="unverified")
    if mode~="ddt-missing" then
        log[3]={t=1002,msg="confirm: declined Frost Nova"}
        assert(verdict(1)=="pass" and verdict(2)=="pass")
    end
    if mode=="ddt-contradicted" then
        log[4]={t=1003,msg="confirm: bought Frost Nova anyway"}
        assert(verdict(2)=="fail")
    end
    time=1181
    local result, settled=app.AutoSettle()
    local expected=({["ddt-contradicted"]="fail",["ddt-missing"]="unverified"})[mode] or "pass"
    assert(result and settled.id==step.id and result.verdict==expected, tostring(result and result.verdict))
    local record=assert(ns.Codec.Decode(assert(app.Export())))
    assert(record.steps[step.id].attempts[1].verdict==expected)
    io.write("DDT ",mode," ",expected,"\n")
    return
end
-- Revised host and revised plan, independently of the frozen integration above.
if mode=="revised" then
    assert(app.ImportPlan(read(path.."/wayfarer-facts-1.5.ct")))
    local run=assert(app.Start("Wayfarer"))
    assert(run.planDigest=="362f0933")
    app.Begin()
    local purchases=0
    local function answer(provider,decline,practice)
        if practice then return end
        if not decline then purchases=purchases+1 end
        if not provider or type(provider.Report)~="function" then
            return nil,"This test needs CheckThat Report."
        end
        return provider.Report("Wayfarer","training_declined",decline)
    end
    local function unavailable(provider)
        local ok,reason=answer(provider,true,false)
        assert(not ok and reason:find("CheckThat Report",1,true) and not app.AutoSettle())
        assert(purchases==0 and #host.history==1)
    end
    unavailable(nil)
    unavailable({API_VERSION=1})
    answer(api,true,true)
    assert(not app.AutoSettle())
    assert(answer(api,true,false)) -- late registration permits the first observed fact
    local verdict=app.AutoSettle()
    assert(verdict and verdict.verdict=="pass" and purchases==0 and #host.history==1)
    -- A missing harness never owns the simulated purchase endpoint.
    answer(nil,false,false)
    assert(purchases==1)
    io.write("Wayfarer ",toc," revised fact passed\n")
    return
end
local started = 0
assert(api.Commands("Wayfarer", {"/wf"}))
assert(api.OnRun("Wayfarer", function(event) if event=="start" then started=started+1 end end))
local run
if mode == "resume" then
    run = assert(app.OpenRecord())
    assert(run.steps.cancel.attempts[1].verdict == "pass" and host.history[3]=="confirm: declined training")
else
    assert(app.ImportPlan(plan))
    run = assert(app.Start("Wayfarer"))
    app.Begin()
    assert(not app.AutoSettle(), "prior evidence passed a new attempt")
    host.history[2] = "sample confirm: declined training"
    assert(not app.AutoSettle(), "unanchored evidence counted")
    host.history[3] = "confirm: declined training"
    local result, step = app.AutoSettle()
    assert(result and result.verdict=="pass" and step.id=="cancel")
    app.Begin()
end
assert(started==1 and api.ActiveRun("Wayfarer")==run.planTitle and run.planDigest==digest)
assert(not app.AutoSettle(), "missing amount accepted")
if mode == "save" then return persist() end
if mode == "missing" then
    time=1031
    assert(app.AutoSettle().verdict=="unverified")
    return
end
assert(api.Report("Wayfarer","spent",1))
assert(not app.AutoSettle(), "wrong amount accepted")
assert(api.Report("Wayfarer","spent",0))
local result, step = app.AutoSettle()
assert(result and result.verdict=="pass" and step.id=="spent")
local out = assert(ns.Codec.Decode(assert(app.Export())))
assert(out.steps.cancel.attempts[1].verdict=="pass" and out.steps.spent.attempts[1].verdict=="pass")
io.write("Wayfarer ", toc, " ", mode, " ", run.planDigest, " 2 passed\n")
