local _, ns = ...
local stub = _G.LibStub
if type(stub) ~= "table" or type(stub.GetLibrary) ~= "function" then return end
local lib, minor = stub:GetLibrary("LibThatThat-1.0", true)
if type(lib) ~= "table" or type(minor) ~= "number" or not (minor >= 1)
    or type(lib.ApplySurface) ~= "function" or type(lib.NewMove) ~= "function" then return end

-- Closest Vendor 1.14.2 Toast + Tracker. Host supplies resolved percentages,
-- RGB and current ink list (including synthetic rows). Keep texture alpha single.
function ns.paint(view, bg, ink)
    local function fill(a, visible)
        if not visible then return view.bg:Hide() end
        view.bg:SetColorTexture(view.r, view.g, view.b, a)
        view.bg:Show()
    end
    local function labels(a)
        for _, region in ipairs(view.ink) do region:SetAlpha(a) end
    end
    return lib.ApplySurface({fill = fill, text = labels, icon = view.icon}, bg/100, ink/100, ink/100)
end

-- One controller per surface. Character storage is independent of account settings.
function ns.bind(view, key)
    local move = assert(lib.NewMove({
        owner = function() return view.generation end,
        locked = function() return view.locked or view.combat end,
        preview = function(id) view.preview(id, key == "hud" and {"sample row"} or "sample toast") end,
        stop = view.stop, apply = view.apply, finish = view.finish,
        candidate = function() return view.anchor(1) end,
        commit = function(point) view.character[key] = point end,
    }))
    function view.begin()
        if view.session then
            local ok, err = move.Cancel(view.session)
            if not ok then return nil, err end
        end
        return move.Begin()
    end
    view.done, view.cancel = move.Done, move.Cancel
end
