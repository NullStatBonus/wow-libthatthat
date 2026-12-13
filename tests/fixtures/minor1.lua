local stub = _G.LibStub
if type(stub) ~= "table" or type(stub.minor) ~= "number" or not (stub.minor >= 2)
    or type(stub.GetLibrary) ~= "function" or type(stub.NewLibrary) ~= "function"
    or type(stub.libs) ~= "table" or type(stub.minors) ~= "table" then
    return nil, "LibStub 2 required"
end
local lib = stub:NewLibrary("LibThatThat-1.0", 1)
if not lib then return end

local roles = { "fill", "edge", "accent", "text", "icon" }
local function level(n)
    return type(n) == "number" and n >= 0 and n <= 1
end

local function paint(targets, background, text, icon)
    for i, role in ipairs(roles) do
        local target = targets[role]
        if target ~= nil and type(target) ~= "function" then
            if type(target) ~= "table" or type(target.SetAlpha) ~= "function"
                or (i <= 3 and (type(target.Hide) ~= "function" or type(target.Show) ~= "function")) then
                return nil, role
            end
        end
    end
    for i, role in ipairs(roles) do
        local target = targets[role]
        if target then
            local alpha = i <= 3 and background or i == 4 and text or icon
            if type(target) == "function" then
                if target(alpha, i <= 3 and alpha > 0) == false then return nil, role end
            elseif i > 3 then
                target:SetAlpha(alpha)
            elseif alpha == 0 then
                target:Hide()
            else
                target:SetAlpha(alpha)
                target:Show()
            end
        end
    end
    return true
end

function lib.ApplySurface(targets, background, text, icon)
    if type(targets) ~= "table" or not (level(background) and level(text) and level(icon)) then
        return nil, "surface"
    end
    local ok, result, reason = pcall(paint, targets, background, text, icon)
    if not ok then return nil, result end
    return result, reason
end

local function invoke(fn, ...)
    local ok, result = pcall(fn, ...)
    if not ok then return nil, result or "callback" end
    if result == false then return nil, "rejected" end
    return true, result
end

function lib.NewMove(host)
    for _, key in ipairs({"owner", "locked", "preview", "stop", "candidate", "commit", "apply", "finish"}) do
        if type(host) ~= "table" or type(host[key]) ~= "function" then return nil, key end
    end
    local active, owner, busy
    local move = {}

    local function eligible(expected)
        local token = host.owner()
        if token == nil or token == false or (expected ~= nil and not rawequal(expected, token)) then
            return nil, "owner"
        end
        if host.locked() ~= false then return nil, "locked" end
        return token
    end

    local function save()
        local point = host.candidate()
        if not point then return false end
        if not eligible(owner) then return false end
        return host.commit(point, owner)
    end

    -- Keep transitions closed through every callback, including Hide during finish.
    local function close(confirm, failure)
        local ok, reason = invoke(host.stop)
        if not ok then failure = failure or reason end
        if confirm and not failure then
            ok, reason = invoke(save)
            if not ok then failure = reason end
        end
        active, owner = nil, nil
        ok, reason = invoke(host.apply)
        if not ok then failure = failure or reason end
        ok, reason = invoke(host.finish, confirm and not failure)
        if not ok then failure = failure or reason end
        busy = false
        if failure then return nil, failure end
        return true
    end

    function move.Begin()
        if busy then return nil, "busy" end
        busy = true
        local ok, token, why = pcall(eligible, owner)
        if not ok or not token then
            local reason = why or token or "owner"
            if active then return close(false, reason) end
            busy = false
            return nil, reason
        end
        if not active then
            active, owner = {}, token
            local started, err = invoke(host.preview, active)
            if not started then return close(false, err) end
        end
        busy = false
        return active
    end

    local function complete(session, confirm)
        if busy or not active or not rawequal(session, active) then return nil, "inactive" end
        busy = true
        return close(confirm)
    end

    function move.Done(session) return complete(session, true) end
    function move.Cancel(session) return complete(session, false) end
    return move
end
