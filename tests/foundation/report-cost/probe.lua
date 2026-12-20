local ct=...
local clock=os.clock
local samples=100

ct.test("report refresh and unpaged list CPU time",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    assert(not LibStub("AceGUI-3.0",true))
    local out=assert(io.open('__DIR__/'..ct.client..'.txt',"w"))
    local function measure(name,run,list)
        for i=1,4 do run() end
        collectgarbage("collect")
        local medians,tails={},{}
        for round=1,5 do
            local times={}
            for i=1,samples do
                local start=clock()
                run()
                times[i]=(clock()-start)*1e6
            end
            table.sort(times)
            medians[round]=(times[50]+times[51])/2
            tails[round]=times[95]
        end
        table.sort(medians)
        table.sort(tails)
        out:write(("| %s | %s | %.1f | %.1f | %d |\n"):format(
            ct.client,name,medians[3],tails[3],#list.buttons))
        out:flush()
    end
    local host=CreateFrame("Frame",nil,UIParent)
    host:SetSize(900,500)
    local report=ctx.ns.ReportCheck(host)
    for _,n in ipairs({0,1,1000}) do
        report.Load(n)
        ctx.eq(#report.data,n)
        local function wide()assert(report.Refresh(900,500))end
        measure("Report "..n.." refresh",wide,report.list)
    end
    measure("Report 1000 reload + refresh",function()report.Load(1000)end,report.list)
    measure("Report 1000 narrow",function()assert(report.Refresh(264,340))end,report.list)
    ctx.eq(report.picks,0)
    report.frame:Hide()
    ctx.slash("/lttreport")
    local window=ctx.ns.report.window
    measure("Window refresh",window.Refresh,ctx.ns.report.list)
    measure("Window reopen",function()
        window.Close()
        SlashCmdList.LTTREPORT("")
        assert(ctx.ns.report.detailFrame.frame:IsVisible())
    end,ctx.ns.report.list)
    window.Close()
    local function noAction()error("Unexpected selection")end
    local finance=ctx.ns.FinanceCheck(host,noAction)
    measure("Finance 7 days",function()assert(finance.Refresh(900))end,finance.daily)
    finance.frame:Hide()

    -- Compare identical text, font, width, padding and row heights. No icons or numeric columns.
    local rows={}
    for i=1,1000 do
        rows[i]={id=i,title="Cloth "..i,detail=i%5==0 and string.rep("Rare ",15) or nil}
    end
    local probe=host:CreateFontString(nil,"ARTWORK","GameFontHighlight")
    probe:Hide()
    local function text(row)
        return row.detail and row.title.."\n"..row.detail or row.title
    end
    local function height(row,w)
        probe:SetWidth(w-16)
        probe:SetText(text(row))
        return math.max(30,probe:GetStringHeight()+12)
    end
    local function bind(b,row)b.title:SetText(text(row))end
    for _,legacy in ipairs({false,true}) do
        local options={select=noAction}
        if legacy then options.measure,options.bind=height,bind end
        local list=assert(lib.NewList(host,options))
        local kind=legacy and "Host" or "Managed"
        for _,w in ipairs({760,264}) do
            local prefix=kind.." 1000 × "..w
            measure(prefix.." render",function()assert(list.Render(rows,w,400,0))end,list)
            ctx.eq(list.Anchor(),1)
            local id=1
            measure(prefix.." reveal",function()
                id=(id+46)%1000+1
                assert(list.Reveal(id))
            end,list)
            ctx.ok(list.Anchor()>1 and #list.buttons<=math.ceil(400/30)+1)
        end
        list.frame:Hide()
    end
    host:Hide()
    out:close()
end)
