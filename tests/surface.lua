return function(lib, vendor, warning)
    local log = {}
    local function region(name)
        local r = {shown = false}
        function r:SetAlpha(a) self.alpha = a; table.insert(log, name .. a) end
        function r:Show() self.shown = true; table.insert(log, name .. "+") end
        function r:Hide() self.shown = false; table.insert(log, name .. "-") end
        function r:SetColorTexture(_, _, _, a) self.tint = a; table.insert(log, name .. a) end
        return r
    end
    local function check(expected)
        assert(table.concat(log, " ") == expected, table.concat(log, " "))
        log = {}
    end
    local function frame()
        return {bg=region("b"), edge=region("e"), ink={region("t"), region("d")},
            icon=region("i"), alpha=.6, scale=1.5, shown=false, r=0, g=0, b=0}
    end
    local toast, hud, alert = frame(), frame(), frame()
    assert(vendor.paint(toast, 1, 50))
    check("b0.01 b+ t0.5 d0.5 i0.5")
    assert(toast.bg.tint == .01 and not toast.bg.alpha)
    assert(vendor.paint(hud, 0, 100))
    check("b- t1 d1 i1")
    assert(toast.bg.shown and not hud.bg.shown)
    assert(warning.paint(alert, {bg=1, text=.5}))
    check("b1 b+ e1 e+ t0.5 d0.5 i0.5")
    assert(warning.paint(alert, {bg=0, text=.5}))
    check("b- e- t0.5 d0.5 i0.5")
    assert(warning.paint(alert, {bg=.01, text=1}))
    check("b0.01 b+ e0.01 e+ t1 d1 i1")
    assert(not alert.shown and alert.alpha == .6 and alert.scale == 1.5 and not alert.icon.shown)

    local paint = lib.ApplySurface
    local targets = {fill=toast.bg, edge=toast.edge, accent=region("a"), text=toast.ink[1], icon=toast.icon}
    for _, n in ipairs({1, 0, .01, .5, .5, 1}) do
        assert(paint(targets, n, 0, 1))
        check(n == 0 and "b- e- a- t0 i1" or "b"..n.." b+ e"..n.." e+ a"..n.." a+ t0 i1")
    end
    assert(paint(targets, 0, .5, 1, .25))
    check("b- e0.25 e+ a- t0.5 i1")
    assert(paint(targets, 1, 1, .25, 0))
    check("b1 b+ e- a1 a+ t1 i0.25")
    for _, bad in ipairs({false, "1", -1, 1.1, math.huge, -math.huge, 0/0, {}}) do
        assert(not paint(targets, 0, 1, 1, bad))
        assert(not paint(targets, bad, 1, 1))
        assert(not paint(targets, 1, bad, 1))
        assert(not paint(targets, 1, 1, bad))
    end
    assert(not paint(targets, 1, 1))
    assert(not paint(nil, 1, 1, 1))
    assert(not paint({fill=toast.bg, edge={SetAlpha=function() end}}, 1, 1, 1))
    assert(not paint({fill=toast.bg, icon={}}, 1, 1, 1))
    check("")
    local ok, err = paint({fill=toast.bg, icon=function() error("lost") end}, 0, 1, 1)
    assert(not ok and err:find("lost"))
    check("b-")
    assert(paint({fill=toast.bg}, .5, 1, 1))
    check("b0.5 b+")

    -- KeepThat 0.8.0 Toast. Texture has a fixed .45 factor, parent owns fade.
    local p, accent = {toastOpacity=.5, toastTextOpacity=1}, region("a")
    accent.tint = .45
    assert(paint({accent=accent, text=toast.ink[1]}, p.toastBackgroundOpacity or p.toastOpacity,
        p.toastTextOpacity or p.toastOpacity, p.toastOpacity))
    check("a0.5 a+ t1")
    assert(accent.tint * accent.alpha == .225 and toast.alpha == .6)

    -- SellThat 0.23.0 Widgets. Host keeps weak membership and cached levels.
    local rows, chart = setmetatable({}, {__mode="k"}), region("chart")
    local ta, ia = .5, .01
    local function attach(row)
        rows[row] = true
        return paint({text=row.text, icon=not row.chart and row.icon or nil}, 0, ta, ia)
    end
    local late = {text=region("late"), icon=region("new")}
    assert(attach({text=region("first"), icon=chart, chart=true}))
    assert(attach(late) and rows[late] and not chart.alpha)
    check("first0.5 late0.5 new0.01")

    -- CheckThat 1.4.0 Card. Backdrop must exist before either tint.
    local original, current = {}, nil
    local function backdrop(a, visible)
        current = visible and original or nil
        table.insert(log, current and "install" or "remove")
        if current then table.insert(log, "fill"..a.." border"..a) end
    end
    for _, n in ipairs({1, 0, .5}) do assert(paint({fill=backdrop}, n, 1, 1)) end
    check("install fill1 border1 remove install fill0.5 border0.5")
    assert(current == original)
end
