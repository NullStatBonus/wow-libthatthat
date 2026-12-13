-- Host doubles. Each placement is one observable assignment to a saved slot.
local function storage(key)
    local saved = {point="CENTER", relPoint="CENTER", x=2, y=4}
    local t = {writes=0}
    return setmetatable(t, {
        __index=function(_, k) if k == key then return saved end end,
        __newindex=function(_, k, v)
            assert(k == key and v.point and v.relPoint and v.x and v.y)
            saved, t.writes = v, t.writes + 1
        end,
    })
end

local function finite(n)
    return type(n) == "number" and n > -math.huge and n < math.huge
end

local function host(adapter, key)
    local f = {generation={}, locked=false, combat=false, scale=1.5, parentScale=.75,
        character=storage(key), profile={toast=storage("point")}, account={}, calls={}}
    function f.slot() return key and f.character or f.profile.toast end
    function f.saved() return f.slot()[key or "point"] end
    function f.preview(id, content)
        table.insert(f.calls, "preview")
        f.session, f.message, f.drag = id, content, true
        f.point, f.x, f.y = "TOP", 7, -8
    end
    function f.stop() table.insert(f.calls, "stop"); f.drag = false end
    function f.anchor(k)
        assert(not f.drag)
        table.insert(f.calls, "candidate")
        if f.point ~= "TOP" or not finite(k) or k <= 0 or not finite(f.x) or not finite(f.y) then return end
        local x, y = f.x*k, f.y*k
        if finite(x) and finite(y) then return {point=f.point, relPoint=f.point, x=x, y=y} end
    end
    function f.apply()
        table.insert(f.calls, "apply")
        local saved = f.saved()
        local k = key and 1 or f.scale/f.parentScale
        f.x, f.y = saved.x/k, saved.y/k
    end
    function f.finish(done)
        table.insert(f.calls, done and "done" or "cancel")
        f.session, f.message = nil, nil
    end
    function f.switch(profile)
        f.profile, f.generation = profile, {}
        if f.session then assert(f.cancel(f.session)) end
    end
    function f.check(expected, writes)
        assert(table.concat(f.calls, " ") == expected, table.concat(f.calls, " "))
        assert(f.slot().writes == writes)
        f.calls = {}
    end
    adapter.bind(f, key)
    return f
end

local function exercise(adapter, key)
    local f = host(adapter, key)
    f.locked = true
    assert(not f.begin() and not f.session)
    f.locked, f.combat = false, true
    assert(not f.begin())
    f.combat = false
    f.check("", 0)
    for _, event in ipairs({"escape", "hide", "lock", "cancel"}) do
        local id = assert(f.begin())
        assert(f.session == id)
        if event == "lock" then f.locked = true end
        -- All four host handlers forward the captured id.
        assert(f.cancel(id))
        f.locked = false
        assert(not f.done(id) and not f.cancel(id) and not f.drag and not f.session)
        assert(f.x == (key and 2 or 1))
        f.check("preview stop apply cancel", 0)
    end
    for _, attr in ipairs({"locked", "combat", "generation", "point", "x", "y"}) do
        local id = assert(f.begin())
        f[attr] = ({locked=true, combat=true, generation={}, point="BAD", x=0/0, y=math.huge})[attr]
        assert(not f.done(id))
        f.locked, f.combat = false, false
        f.check("preview stop candidate apply cancel", 0)
    end
    local id = assert(f.begin())
    assert(f.done(id))
    assert(not f.done(id) and not f.cancel(id))
    f.check("preview stop candidate apply done", 1)
    assert(f.saved().x == (key and 7 or 14) and f.saved().y == (key and -8 or -16))
    assert(not next(f.account))
    local nextID = assert(f.begin())
    assert(nextID ~= id and not f.cancel(id) and not f.done(id))
    assert(f.cancel(nextID))
    f.check("preview stop apply cancel", 1)
end

local function faults(lib)
    assert(not lib.NewMove({}))
    for _, fault in ipairs({"owner", "locked", "preview", "stop", "candidate", "commit", "after", "apply", "finish", "none"}) do
        local h, move, id, calls, writes = {}, nil, nil, {}, 0
        local function hit(name)
            calls[name] = (calls[name] or 0) + 1
            assert(not move.Begin() and not move.Done(id) and not move.Cancel(id))
            if fault == name then error(name) end
        end
        function h.owner() hit("owner"); return 1 end
        function h.locked() hit("locked"); return false end
        function h.preview(s) id=s; hit("preview") end
        function h.stop() hit("stop") end
        function h.candidate() hit("candidate"); return {} end
        function h.commit() hit("commit"); writes=writes+1; hit("after") end
        function h.apply() hit("apply") end
        function h.finish() hit("finish") end
        move = assert(lib.NewMove(h))
        local ok, err = move.Begin()
        if ok then ok, err = move.Done(id) end
        if fault == "none" then assert(ok) else assert(not ok and err:find(fault)) end
        assert(not move.Done(id) and not move.Cancel(id))
        if fault == "locked" or fault == "owner" then
            assert(not calls.preview and not calls.stop)
        else
            assert(calls.preview == 1 and calls.stop == 1 and calls.apply == 1 and calls.finish == 1)
        end
        assert(writes == ((fault == "after" or fault == "apply" or fault == "finish" or fault == "none") and 1 or 0))
        fault = ""
        assert(move.Cancel(assert(move.Begin())))
    end
end

return function(lib, vendor, warning)
    exercise(vendor, "toast")
    exercise(vendor, "hud")
    exercise(warning)
    local toast, hud, alert = host(vendor, "toast"), host(vendor, "hud"), host(warning)
    local old, tracker, sample = toast.begin(), hud.begin(), alert.begin()
    assert(hud.message[1] == "sample row" and toast.message == "sample toast")
    local newer = toast.begin()
    assert(newer ~= old and not toast.done(old) and not toast.cancel(old))
    toast.check("preview stop apply cancel preview", 0)
    assert(alert.warn("danger") and alert.message == "danger" and not alert.done(sample))
    alert.check("preview stop apply cancel", 0)
    local a, b = alert.profile, {toast=storage("point")}
    local id = alert.begin()
    alert.switch(b)
    assert(not alert.done(id) and a.toast.writes == 0)
    alert.check("preview stop apply cancel", 0)
    assert(hud.session == tracker and toast.session == newer)
    hud.check("preview", 0)
    toast.check("", 0)
    assert(toast.done(newer) and hud.cancel(tracker))
    toast.check("stop candidate apply done", 1)
    hud.check("stop apply cancel", 0)

    -- KeepThat 0.8.0 Toast semantics with the same profile adapter.
    local keep = host(warning)
    local accepted = assert(keep.begin())
    assert(keep.begin() == accepted and keep.done(accepted))
    keep.check("preview stop candidate apply done", 1)
    keep.switch({toast=storage("point")})
    local first = assert(keep.begin())
    assert(keep.begin() == first)
    keep.check("preview", 0)
    local original = keep.profile
    -- Even missed cancellation signals cannot authorize an A -> B -> A write.
    keep.profile, keep.generation = b, {}
    keep.profile, keep.generation = original, {}
    assert(not keep.done(first) and b.toast.writes == 0)
    keep.check("stop candidate apply cancel", 0)
    local nextID = keep.begin()
    keep.locked = true
    assert(not keep.done(nextID))
    keep.check("preview stop candidate apply cancel", 0)

    for _, field in ipairs({"generation", "locked"}) do
        local f = host(warning)
        local anchor = f.anchor
        function f.anchor(k)
            local pos = anchor(k)
            f[field] = field == "locked" or {}
            return pos
        end
        assert(not f.done(assert(f.begin())))
        f.check("preview stop candidate apply cancel", 0)
    end
    -- A retained controller must release both the generation and the session.
    local token = {}
    local weak = setmetatable({token}, {__mode="v"})
    local function noop() end
    local controller = assert(lib.NewMove({
        owner=function() return token end, locked=function() return false end,
        stop=noop, preview=noop, candidate=noop, commit=noop, apply=noop, finish=noop,
    }))
    weak[2] = assert(controller.Begin())
    assert(controller.Cancel(weak[2]))
    token = nil
    collectgarbage("collect")
    assert(not weak[1] and not weak[2] and not controller.Begin())
    faults(lib)
end
