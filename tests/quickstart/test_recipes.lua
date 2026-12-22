local ct = ...
local function content()
    local p = CreateFrame("Frame", nil, UIParent)
    p:SetSize(360, 280)
    p:SetPoint("CENTER")
    return p
end

ct.test("settings recipe reads the store and opens once", function(ctx)
    local store = {greet=true, minCopper=12345, sort="count"}
    local window = assert(ctx.ns.RecipeSettings(store))
    ctx.eq(ctx.ns.RecipeSettings(store), window)
    window.Open("home")
    ctx.ok(window.frame:IsShown())
    ctx.same(store, {greet=true, minCopper=12345, sort="count"})
    window.Close()
    ctx.ok(not window.frame:IsShown())
end)

ct.test("confirmation recipe pays only on confirm", function(ctx)
    local paid = 0
    local function accept() paid = paid + 1 end
    local dialog = assert(ctx.ns.RecipeConfirm(12345, accept))
    local again, why = ctx.ns.RecipeConfirm(1, accept)
    ctx.eq(again, nil)
    ctx.eq(why, "busy")
    dialog.cancel:Click()
    ctx.eq(paid, 0)
    assert(ctx.ns.RecipeConfirm(12345, accept))
    dialog.confirm:Click()
    ctx.eq(paid, 1)
    ctx.eq(ctx.ns.RecipeConfirm(-1, accept), nil)
end)

ct.test("custom form recipe lays out its own widget", function(ctx)
    local form = assert(ctx.ns.RecipeCustomForm(content()))
    local height = assert(form.Refresh(320))
    ctx.ok(height > 18)
    ctx.eq(form.Refresh(320), height)
end)

ct.test("tracker recipe reports the clicked row", function(ctx)
    local calls = {}
    local tracker = assert(ctx.ns.RecipeTracker(content(), function(id) table.insert(calls, id) end))
    tracker.rows[2]:Click()
    ctx.same(calls, {"wool"})
    ctx.ok(not tracker.frame:IsKeyboardEnabled())
end)

ct.test("themed panel recipe keeps the host look and a working button", function(ctx)
    local theme = {panel={.05,.13,.09}, accent={.45,.95,.7}, font="Fonts\\MORPHEUS.TTF"}
    local panel, control = ctx.ns.RecipeThemedPanel(content(), theme)
    ctx.ok(panel and panel:IsShown())
    control.buttons[1]:Click()
    ctx.eq(ctx.ns.RecipeThemedPanel(content(), {}), nil)
end)

local theme = {panel={.05,.13,.09}, accent={.45,.95,.7}, font="Fonts\\MORPHEUS.TTF"}

ct.test("themed confirmation accepts once and never swaps an open question", function(ctx)
    local first, second = 0, 0
    local function one() first = first + 1 end
    local function two() second = second + 1 end
    local window = assert(ctx.ns.RecipeThemedConfirm(theme, "Clear it?", one))
    local again, why = ctx.ns.RecipeThemedConfirm(theme, "Other?", two)
    ctx.eq(again, nil)
    ctx.eq(why, "busy")
    ctx.click(window.buttons[2])
    ctx.eq(first, 1)
    ctx.eq(second, 0)
    ctx.ok(not window.frame:IsShown())
    assert(ctx.ns.RecipeThemedConfirm(theme, "Again?", two))
    ctx.click(window.buttons[1])
    ctx.eq(second, 0)
    ctx.ok(not window.frame:IsShown())
    -- Another addon's open question must block this one.
    local other = assert(ctx.ns.RecipeConfirm(12345, one))
    again, why = ctx.ns.RecipeThemedConfirm(theme, "Blocked?", two)
    ctx.eq(again, nil)
    ctx.eq(why, "busy")
    other.Close()
    ctx.eq(ctx.ns.RecipeThemedConfirm(theme, nil, two), nil)
    ctx.eq(ctx.ns.RecipeThemedConfirm({}, "Theme?", two), nil)
end)

ct.test("themed copy window shows the latest text", function(ctx)
    local window = assert(ctx.ns.RecipeThemedCopy(theme, "first"))
    ctx.eq(ctx.ns.recipeCopyHistory.edit:GetText(), "first")
    ctx.eq(ctx.ns.RecipeThemedCopy(theme, "second"), window)
    ctx.eq(ctx.ns.recipeCopyHistory.edit:GetText(), "second")
    ctx.click(window.buttons[2])
    ctx.ok(not window.frame:IsShown())
    ctx.eq(ctx.ns.RecipeThemedCopy(theme, nil), nil)
end)
