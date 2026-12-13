local _, ns = ...
local stub = _G.LibStub
if type(stub) ~= "table" or type(stub.GetLibrary) ~= "function" then return end
local lib, minor = stub:GetLibrary("LibThatThat-1.0", true)
if type(lib) ~= "table" or type(minor) ~= "number" or not (minor >= 1)
    or type(lib.ApplySurface) ~= "function" or type(lib.NewMove) ~= "function" then return end

-- Don't Do That 1.1.0 Style + Toast. Look already normalized.
function ns.paint(frame, look)
    local function labels(a)
        for _, label in ipairs(frame.ink) do label:SetAlpha(a) end
    end
    return lib.ApplySurface({fill = frame.bg, edge = frame.edge, text = labels, icon = frame.icon},
        look.bg, look.text, look.text)
end

-- Existing host builds the sample, controls, event handlers and profile defaults.
function ns.bind(frame)
    local move = assert(lib.NewMove({
        owner = function() return frame.generation end,
        locked = function() return frame.locked or frame.combat end,
        preview = function(id) frame.preview(id, "sample warning") end,
        stop = frame.stop, apply = frame.apply, finish = frame.finish,
        candidate = function() return frame.anchor(frame.scale / frame.parentScale) end,
        commit = function(point) frame.profile.toast.point = point end,
    }))
    frame.begin, frame.done, frame.cancel = move.Begin, move.Done, move.Cancel
    function frame.warn(message)
        local ok, err = true
        if frame.session then ok, err = frame.cancel(frame.session) end
        frame.message = message
        return ok, err
    end
end
