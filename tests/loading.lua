local major = "LibThatThat-1.0"
local function fresh()
    local env = setmetatable({LibStub=false}, {__index=_G})
    env._G = env
    return env
end

local function load(env, path, ...)
    return setfenv(assert(loadfile(path)), env)(...)
end

local file = assert(io.open(major..".lua"))
local source = file:read("*a")
file:close()
local _, newPool = dofile("tests/copy.lua")
local function copy(env, minor, name)
    load(env, "vendor/LibStub.lua")
    if minor <= 21 and not name then
        load(env, "tests/fixtures/minor"..minor..".lua")
        return env.LibStub:GetLibrary(major)
    end
    local code, n = source:gsub('NewLibrary%("LibThatThat%-1%.0", 22%)',
        'NewLibrary("'..(name or major)..'", '..minor..')')
    assert(n == 1)
    setfenv(assert(loadstring(code)), env)()
    return env.LibStub:GetLibrary(name or major)
end

local function unavailable(env)
    for _, host in ipairs({"Vendor", "Warning"}) do
        local ns = {}
        load(env, "samples/"..host..".lua", host, ns)
        assert(not next(ns))
    end
end

local env = fresh()
unavailable(env)
for _, dep in ipairs({false, "wrong", {}, {minor=1}, {minor=2, libs={}, minors={},
        NewLibrary=function() error("registered") end}}) do
    env.LibStub = dep
    local ok, reason = load(env, major..".lua")
    assert(not ok and reason == "LibStub 2 required")
end
env = fresh()
load(env, "vendor/LibStub.lua")
unavailable(env)
local incomplete = env.LibStub:NewLibrary(major, 0)
incomplete.ApplySurface, incomplete.NewMove = error, error
unavailable(env)
env.LibStub:NewLibrary(major, 1)
incomplete.NewMove = nil
unavailable(env)

for _, order in ipairs({{1,2}, {2,1}, {1,1}, {2,2}, {2,3}, {3,2}, {1,3}, {3,1}, {3,3}, {3,4}, {4,3}, {4,4}, {4,5}, {5,4}, {5,5}, {5,6}, {6,5}, {6,6}, {6,7}, {7,6}, {7,7}, {7,8}, {8,7}, {8,8}, {6,8}, {8,6}, {8,9}, {9,8}, {9,9}, {9,6}, {6,9}, {7,9}, {9,7}, {10,9}, {9,10}, {10,10}, {8,10}, {10,8}, {11,10}, {10,11}, {11,11}, {11,9}, {9,11}, {12,11}, {11,12}, {12,12}, {12,13}, {13,12}, {13,13}, {13,14}, {14,13}, {14,14}, {14,15}, {15,14}, {15,15}, {15,16}, {16,15}, {13,15}, {15,13}, {12,14}, {14,12}, {16,16}, {16,17}, {17,16}, {14,16}, {16,14}, {17,17}, {17,18}, {18,17}, {15,17}, {17,15}, {18,18}, {18,19}, {19,18}, {16,18}, {18,16}, {19,19}, {19,20}, {20,19}, {17,19}, {19,17}, {20,20}, {20,21}, {21,20}, {18,20}, {20,18}, {21,21}, {21,22}, {22,21}, {19,21}, {21,19}, {22,22}}) do
    env = fresh()
    local lib = copy(env, order[1])
    local gui, controller = newPool()
    if order[1] >= 2 then
        controller = lib.NewCopyWindow(gui)
        assert(controller.Show("export", "Run", "ct: 1", "Copy"))
    else
        assert(not lib.NewCopyWindow)
    end
    local oldPaint, oldNew = lib.ApplySurface, lib.NewMove
    local writes, finishes = 0, 0
    local function noop() end
    local h = {owner=function() return 1 end, locked=function() return false end,
        preview=noop, stop=noop, candidate=function() return {} end,
        commit=function() writes=writes+1 end, apply=noop, finish=function() finishes=finishes+1 end}
    local a, b = lib.NewMove(h), lib.NewMove(h)
    local first, second = assert(a.Begin()), assert(b.Begin())
    local ns = {}
    load(env, "samples/Warning.lua", "Warning", ns)
    local winner, revision = copy(env, order[2])
    assert(lib == winner and revision == math.max(unpack(order)))
    for _,key in ipairs({"CapturePosition","FitPosition","NewProgress","NewMultiline","NewList"}) do
        assert((type(winner[key])=="function") == (revision>=15),key)
    end
    assert((type(winner.NewProfilesPage)=="function") == (revision>=16))
    assert((type(winner.SetButtonStyle) == "function") == (revision >= 13))
    assert((type(winner.FormatChatLine) == "function") == (revision >= 12))
    assert((type(winner.NewLogger) == "function") == (revision >= 12))
    assert((type(winner.NewCopyWindow) == "function") == (revision >= 2))
    assert((type(winner.NewSettings) == "function") == (revision >= 3))
    assert((type(winner.NewTutorial) == "function") == (revision >= 4))
    assert((type(winner.NewCollectionBrowser) == "function") == (revision >= 6))
    assert((type(winner.NewControl) == "function") == (revision >= 7))
    assert((type(winner.NewChart) == "function") == (revision >= 7))
    assert((type(winner.NewFieldRow) == "function") == (revision >= 6))
    assert((type(winner.NewCollectionPage) == "function") == (revision >= 6))
    assert((type(winner.NewSettingsWindow) == "function") == (revision >= 5))
    assert((type(winner.NewCompanionWindow) == "function") == (revision >= 4))
    if controller then
        gui.box:SetText("changed")
        assert(gui.box.text == "ct: 1")
        gui.raw.scripts.OnEscapePressed()
        gui:clean()
    end
    local upgrade = order[2] > order[1]
    assert((lib.ApplySurface ~= oldPaint) == upgrade and (lib.NewMove ~= oldNew) == upgrade)
    -- Observe late lookup from a host that bound before the second embed.
    local currentPaint = lib.ApplySurface
    lib.ApplySurface = function() return "current" end
    assert(ns.paint({ink={}}, {bg=1, text=1}) == "current")
    lib.ApplySurface = currentPaint
    local other = copy(env, 11, "LibThatThat-2.0")
    assert(other ~= lib and env.LibStub(major) == lib)
    assert(not b.Done(first) and b.Cancel(second) and a.Done(first) and not a.Done(first))
    local c = lib.NewMove(h)
    assert(c.Done(assert(c.Begin())) and writes == 2 and finishes == 3)
    assert(lib.ApplySurface({}, 0, 1, 1))
end
print("dependencies, versions and live upgrades passed")
