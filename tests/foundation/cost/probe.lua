local ct=...
local clock,gc=os.clock,collectgarbage
local start=clock()
local out=assert(io.open('__DIR__/bench-'..ct.client..'.txt','a'))
ct.test("footprint and interaction latency",function(ctx)
    local calling=clock()-start
    local home=ctx.ns.tracker==nil
    local name='__KIND__'
    local function open()
        if home then ctx.slash('/trailkit');ctx.ok(ctx.ns.window.id=='home')
        else ctx.ns.Start();ctx.ok(ctx.ns.tracker.frame:IsShown()) end
    end
    local function refresh()
        if home then assert(ctx.ns.window.Refresh()) else assert(ctx.ns.tracker.Refresh(260,120)) end
    end
    local function close()
        if home then ctx.ns.window.Close() else ctx.ns.tracker.frame:Hide() end
    end
    if not home then close() end
    local cold=clock();open();cold=clock()-cold
    if not home then ctx.ok(ctx.ns.tracker.Anchor("linen"),"blank tracker") end
    local function memory()
        gc('collect')
        gc('collect')
        return gc('count')
    end
    for i=1,12 do refresh();close();open() end
    local idle=clock()
    ctx.advance(10)
    idle=clock()-idle
    local b=memory()
    local function ms(x) return math.floor(x*1e6+.5) end
    for k=1,5 do
        local r,o={},{}
        for i=1,100 do
            local t=clock(); refresh();r[i]=ms(clock()-t)
        end
        for i=1,100 do
            local t=clock();close();open();o[i]=ms(clock()-t)
        end
        if not home then ctx.ok(ctx.ns.tracker.Anchor("linen"),"blank after reopen") end
        table.sort(r);table.sort(o)
        local a=memory()
        out:write(table.concat({name,k,ms(calling),ms(cold),ms(idle),math.floor(b+.5),math.floor(a+.5),r[50],r[95],o[50],o[95]},','),'\n')
        out:flush()
    end
    close()
    out:close()
end)
