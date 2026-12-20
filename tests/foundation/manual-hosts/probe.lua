-- Operator-only CheckThat probe. Addon code and manifests stay byte-identical.
local ct=...
local dbg,open=debug,io.open
local codec={}
assert(loadfile("../../Json.lua"))("QP",codec)
local function save(name,value)
    local encoded=assert(codec.Json.Encode(value))
    local f=assert(open("../../"..name..".json","w"))
    assert(f:write(encoded))
    assert(f:close())
end
local file=assert(open("../../input.json","r"))
local plan=assert(codec.Json.Decode(file:read("*a")))
file:close()

-- Preserve sparse numeric keys and mixed tables with a data-only round trip.
local function convert(value,decode)
    if type(value)~="table" then return value end
    local out={}
    for k,v in pairs(value) do
        if decode then out[v[1]]=convert(v[2],true)
        else out[#out+1]={k,convert(v)} end
    end
    return out
end
-- Observe the dependency list and host-private window references without writes.
local function up(f,n)
    for i=1,100 do
        local k,v=dbg.getupvalue(f,i)
        if not k then error("No upvalue "..n) end
        if k==n then return v end
    end
end
local function settings(host,ns)
    if host=="SellThat" then
        ns.Settings.Open("home")
        return ns.Settings.shared
    end
    if host=="ClosestVendor" then ns.Options.Open(nil,"home") else ns.Options.Open("home") end
    if host=="CheckThat" then return up(ns.Options.IsOpen,"window") end
    if host=="DontDoThat" then return ns.Options.Window() end
    return ns.Options.window
end
local function copy(host,ns)
    if host=="SellThat" then
        ns.LogWindow.Copy(false)
        return ns.LogWindow.copy
    elseif host=="ClosestVendor" then
        ns.Report.Show("Synthetic report")
        return up(up(ns.Report.Show,"sharedReport"),"window")
    elseif host=="DontDoThat" then
        ns.Export.Show()
        return up(up(ns.Export.Show,"openWindow"),"copy")
    elseif host=="CheckThat" then
        ns.Export.Show("Practice","Synthetic report")
        return up(up(ns.Export.Show,"aceShow"),"copy")
    end
    ns.Export.Show("Practice","Synthetic report")
    return up(ns.Export.Show,"copy")
end
local function exercise(ctx,host,ns,create)
    local w=assert(settings(host,ns),"window")
    assert(w.frame:IsVisible(),"settings visible")
    assert(w.id=="home",w.id or "no id")
    assert(w.Select("profiles"))
    local page=assert(w.profiles)
    if create then
        page.input:SetText("QP "..host)
        ctx.click(page.create.buttons[1])
        ctx.advance(.1)
        page=assert(w.profiles,"profiles did not reopen")
    end
    local current=page.rows[1].title:GetText()
    assert(current=="QP "..host,"current "..tostring(current))
    ctx.click(page.reset.buttons[1])
    assert(page.question.frame:IsVisible(),"prompt")
    ctx.click(page.question.cancel)
    assert(not page.question.frame:IsShown(),"prompt closed")
    assert(current==page.rows[1].title:GetText())
    w.Close()
    local c=assert(copy(host,ns),"copy")
    local a=assert(up(c.Close,"active"),"active")
    assert(a.edit:IsVisible() and #a.edit:GetText()>0,"edit")
    c.Close()
    assert(not up(c.Close,"active"))
end
local options={checkThat="missing",failOnError=true}
if plan.rollback then options.savedVariables=convert(plan.rollback,true) end
ct.test("settings, profiles, cancel reset, copy and reload",options,function(ctx)
    local deps=up(up(up(ctx.reload,"reloadNow"),"load"),"deps")
    for pass=1,2 do
        if pass==2 then ctx.reload() end
        local order,spaces={},{}
        for _,d in ipairs(deps) do
            assert(d.done and not d.loadError,"load failed "..d.name)
            order[#order+1]=d.name
            spaces[d.name]=assert(d.namespace)
        end
        if #deps==0 then
            order[1]=plan.order[1]
            spaces[order[1]]=ctx.ns
        end
        local lib,minor=LibStub:GetLibrary("LibThatThat-1.0")
        local source=dbg.getinfo(lib.NewConfirmation,"S").source
        save("loaded"..pass,{order=order,minor=minor,source=source})
        assert(table.concat(order,",")==table.concat(plan.order,","),"unexpected host order")
        assert(minor==plan.minor,"wrong minor")
        assert(source=="@"..plan.source,"wrong provider source")
        for _,host in ipairs(plan.hosts) do
            exercise(ctx,host,assert(spaces[host]),pass==1 and not plan.rollback)
        end
    end
    ctx.fire("PLAYER_LEAVING_WORLD")
    ctx.fire("ADDONS_UNLOADING",false)
    ctx.fire("PLAYER_LOGOUT")
    local state={}
    for _,host in ipairs(plan.hosts) do
        local key=host.."DB"
        state[key]=assert(rawget(_G,key),key)
        if host=="ClosestVendor" then state.ClosestVendorCharDB=rawget(_G,"ClosestVendorCharDB") end
    end
    save("saved",convert(state))
end)
