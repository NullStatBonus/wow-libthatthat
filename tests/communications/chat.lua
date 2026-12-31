-- Counts describe the pinned hosts. Keep proposed improvements separate:
-- e.g. a short generic help reply is still not a valid status report.
-- Short and long aliases, counts (help, status, typo, invalid argument),
-- then expected content (help, status, correction, debug).
local hosts = {
    ClosestVendor = {"cvn", "closestvendor", 32, 27, 30, 30, "Closest Vendor finds", "Bags:", "/cvn  show", "Debug log "},
    DontDoThat = {"ddt", "dontdothat", 5, 4, 2, 1, "warns before", "Nudge:", "/ddt", "debug "},
    KeepThat = {"kt", nil, 1, 14, 1, 1, "/kt help", "Shared settings", "/kt help", "Debug recording is "},
    SellThat = {"st", "sellthat", 3, 3, 3, 3, "/st opens", "/st opens", "/st opens"},
    CheckThat = {"ct", "checkthat", 17, 7, 1, 1, "/ct help", "No run", "/ct help", "Debug recording is "},
}

local function reply(ctx, alias, command)
    local n = #ctx.said()
    ctx.slash("/"..alias.." "..command)
    local lines = ctx.said()
    local result = {}
    for i=n+1,#lines do result[#result+1] = lines[i] end
    ctx.eq(#ctx.sent(), 0, "outgoing chat")
    return result
end

local function expect(lines, count, fragment)
    assert(#lines == count, fragment.." expected "..count.." messages, got "..#lines)
    assert(table.concat(lines,"\n"):find(fragment,1,true), "missing "..fragment.." in "..(lines[1] or "empty reply"))
end

local function recording(name, ns)
    if name == "ClosestVendor" then
        return ClosestVendorCharDB.log.enabled == true, ClosestVendorCharDB.log.entries
    elseif name == "DontDoThat" then
        return ns.Log.IsEnabled(), ns.Log.Entries()
    elseif name == "SellThat" then
        return true, ns.db.log
    elseif name == "KeepThat" then
        return ns.Log.Enabled(), ns.addon.db.global.log
    else
        return ns.Log.Enabled(), CheckThatDB.global.log.entries
    end
end

local function markers(entries, word)
    local n = 0
    for _,e in ipairs(entries) do
        if type(e)=="table" and e.msg=="debug log turned "..word then
            assert(type(e.t)=="number")
            n = n+1
        end
    end
    return n
end

local popups = {ClosestVendor="CLOSESTVENDOR_CLEAR_LOG", DontDoThat="DONTDOTHAT_LOG_CLEAR"}

local function commands(ctx, name)
    local ns, spec = LTTObserved[name], hosts[name]
    local alias, long = spec[1], spec[2]
    local enabled = recording(name, ns)
    local help = reply(ctx, alias, "help")
    expect(help, spec[3], spec[7])
    if long then ctx.same(reply(ctx,long,"help"),help,name.." alias") end
    local status = reply(ctx, alias, "status")
    expect(status, spec[4], spec[8])
    expect(reply(ctx,alias,"misspelt"), spec[5], spec[9])
    expect(reply(ctx,alias,"debug nonsense"), spec[6], (name=="DontDoThat" or name=="CheckThat") and "/"..alias.." debug" or spec[9])
    ctx.eq(recording(name,ns), enabled, "read-only commands and invalid arguments")
    if name=="SellThat" then
        ctx.same(status, help, "SellThat #107 baseline")
        ctx.eq(pcall(expect,status,3,"always recorded"),false,"reject help substituted for recording status")
    else
        local substitute = {}
        for i=1,#status do substitute[i] = help[1] end
        ctx.eq(pcall(expect,substitute,#status,spec[8]),false,"reject same-length help as status")
    end

    for _,word in ipairs({"on","on","off","off"}) do
        local before, entries = recording(name,ns)
        local n = markers(entries,word)
        local lines = reply(ctx,alias,"debug "..word)
        local after, updated = recording(name,ns)
        ctx.eq(after, word=="on" or name=="SellThat", name.." recording state")
        if name=="SellThat" then
            ctx.same(lines,help,"continuous recording still returns help")
        else
            local emits = word=="on" or before
            local count = name=="DontDoThat" and emits and 2 or 1
            expect(lines,count,spec[10]..word)
            if count==1 then
                ctx.eq(pcall(expect,{lines[1],lines[1]},1,spec[10]..word),false,"reject duplicate reply")
            end
            if name=="ClosestVendor" or name=="DontDoThat" then
                ctx.eq(markers(updated,word)-n, emits and 1 or 0, "exact toggle markers")
            elseif word=="on" then
                local size = #updated
                ns.Log.Record("probe","synthetic entry")
                ctx.eq(#updated,size+1)
                local entry = updated[#updated]
                if name=="CheckThat" then
                    ctx.eq(type(entry.t),"number")
                    entry = entry.msg
                end
                ctx.eq(entry,"[probe] synthetic entry")
            end
        end
    end
    if name=="SellThat" then ns.Log.Record("probe","synthetic entry") end
    local _, entries = recording(name,ns)
    local n, last = #entries, entries[#entries]
    if name=="SellThat" then ctx.eq(last,"[probe] synthetic entry") end
    assert(n>0,"empty cancellation fixture")
    local opened = reply(ctx,alias,"log")
    if name=="ClosestVendor" then expect(opened,1,"Showing the report") else ctx.eq(#opened,0) end
    ctx.eq(#reply(ctx,alias,"log clear"),0)
    if popups[name] then
        local dialog = assert(StaticPopup_FindVisible(popups[name]),name.." clear prompt")
        dialog:GetButton2():Click()
        ctx.eq(StaticPopup_FindVisible(popups[name]),nil)
    elseif name=="KeepThat" or name=="CheckThat" then
        local dialog = assert(name=="CheckThat" and ns.Review.confirm or ns.Adapter.clearDialog)
        assert(dialog.frame:IsShown())
        dialog.cancel:Click()
        ctx.eq(dialog.frame:IsShown(),false)
    else
        -- SellThat #108 currently opens the viewer without asking to clear.
        assert(ns.LogWindow.frame:IsShown())
    end
    local _, retained = recording(name,ns)
    ctx.eq(#retained,n,name.." log length after cancel")
    ctx.eq(retained[n],last,name.." retained log entry")
end

local function login(ctx,reloaded)
    local count = 0
    for _,line in ipairs(ctx.said()) do
        if not line:find("^Speech to text allows") then count=count+1 end
    end
    ctx.eq(count, (LTTObserved.DontDoThat and (reloaded and 1 or 4) or 0)
        + (LTTObserved.CheckThat and 1 or 0),"addon login messages")
    ctx.eq(#ctx.sent(),0)
end

return function(ctx)
    login(ctx,false)
    ctx.reload()
    login(ctx,true)
    for _,name in ipairs(ctx.ns.order) do commands(ctx,name) end
    ctx.eq(#ctx.sent(),0)
end
