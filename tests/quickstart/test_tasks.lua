local ct = ...
local function content()
    local p = CreateFrame("Frame", nil, UIParent)
    p:SetSize(360, 280)
    p:SetPoint("CENTER")
    return p
end

ct.test("supplies select once and release keyboard", function(ctx)
    local calls = {}
    local list = assert(ctx.ns.Supplies(content(), function(id) table.insert(calls, id) end))
    list.rows[1]:Click()
    ctx.same(calls, {"linen"})
    assert(list.Refresh())
    ctx.ok(not list.frame:IsKeyboardEnabled())
end)

ct.test("day and value use the same detail ID", function(ctx)
    local calls = {}
    local chart, grid = ctx.ns.Days(content(), function(id) table.insert(calls, id) end)
    chart.hits[2]:Click()
    grid.buttons[2]:Click()
    ctx.same(calls, {"tue", "tue"})
end)

ct.test("copy stays local and live history updates separately", function(ctx)
    assert(ctx.ns.CopyReport())
    assert(ctx.ns.CopyReport())
    ctx.same(ctx.sent(), {})
    local lib = assert(ctx.ns.LTTProvider(15, "NewMultiline"))
    local text = "first"
    local history = assert(lib.NewMultiline(content(), {mode="history", get=function() return text end}))
    assert(history.Refresh(300))
    text = text .. "\nsecond"
    assert(history.Refresh(300))
    ctx.eq(history.edit:GetText(), text)
end)

ct.test("scan goes from unknown to measured and clears", function(ctx)
    local meter = assert(ctx.ns.Scan(content()))
    ctx.ok(not meter.track:IsShown())
    assert(meter.Update("Checked 17 of 50", 17, 50))
    ctx.ok(meter.track:IsShown())
    ctx.ok(math.abs(meter.fill:GetWidth() - 81.6) < 0.01)
    meter.Clear()
    ctx.ok(not meter.frame:IsShown())
end)

ct.test("old and partial providers degrade to status", function(ctx)
    local ns, parent = ctx.ns, content()
    local original = LibStub.GetLibrary
    local lib = LibStub("LibThatThat-1.0")
    local partial = {NewStatus=lib.NewStatus}
    for _, minor in ipairs({14, 15}) do
        LibStub.GetLibrary = function(self, key, ...)
            if key == "LibThatThat-1.0" then return partial, minor end
            return original(self, key, ...)
        end
        local meter, why = ns.Scan(parent)
        ctx.eq(meter, nil)
        ctx.eq(why, minor == 14 and "older" or "NewProgress")
        local status = assert(ns.LTTProvider(6, "NewStatus")).NewStatus(parent)
        assert(status.Render(240, "info", "Scan", "Finding items"))
        ctx.ok(status.frame:IsShown())
        ctx.eq(ns.Supplies(parent), nil)
        ctx.eq(ns.Days(parent), nil)
        ctx.eq(ns.CopyReport(), nil)
        LibStub.GetLibrary = original
    end
end)
