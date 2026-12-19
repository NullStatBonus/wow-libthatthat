local ct=...
local function library()return LibStub("LibThatThat-1.0")end

ct.test("exact percentages commit once and share range validation",function(ctx)
    local n,calls=100,0
    local row=library().NewFieldRow(UIParent,{title="Scale",kind="range",unit="%",exact=true,
        min=50,max=200,step=5,get=function()return n end,
        set=function(value)calls=calls+1;if value==175 then return false,"Locked" end;n=value end})
    row.Layout(340)
    local function edit(text,script)
        assert(row.Focus())
        local box=row.inputs.value
        box:SetText(text)
        box:GetScript("OnTextChanged")(box,true)
        box:GetScript(script or "OnEnterPressed")(box)
    end
    edit("125")
    ctx.eq(calls,1);ctx.eq(n,125);ctx.eq(row.slider:GetValue(),125)
    edit("180","OnEscapePressed")
    for _,bad in ipairs({"126","201","-1","xx"}) do
        edit(bad)
        ctx.eq(row.inputs.value:GetText(),"125")
        ctx.eq(calls,1)
    end
    edit("175");ctx.eq(row.error:GetText(),"Locked");ctx.eq(row.inputs.value:GetText(),"125")
    ctx.eq(calls,2)
    row.slider:SetValue(150)
    ctx.eq(row.inputs.value:GetText(),"150")
    row.frame:Hide()
    ctx.eq(row.inputs.value:HasFocus(),false)
end)

ct.test("public button and currency focus operations",function(ctx)
    local l=library()
    local value,calls=120400,0
    local money=l.NewControl(UIParent,{kind="money",get=function()return value end,set=function()end})
    for _,unit in ipairs({"gold","silver","copper"}) do
        assert(money.Focus(unit));ctx.eq(money.inputs[unit]:HasFocus(),true)
    end
    ctx.eq(money.Focus("bad"),nil)
    money.Clear();ctx.eq(money.Focus("gold"),nil)
    local b=l.NewControl(UIParent,{kind="button",title="Apply",run=function()calls=calls+1 end})
    assert(b.SetText("Save"));assert(b.Resize(180,24));assert(b.Focus())
    ctx.eq(b.GetText(),"Save");ctx.eq(b.frame:GetHeight(),24)
    b.frame:GetScript("OnKeyDown")(b.frame,"ENTER");ctx.eq(calls,1)
    b.SetDisabled("Locked");ctx.eq(b.Focus(),nil);b.buttons[1]:Click();ctx.eq(calls,1)
    b.SetDisabled(nil);b.buttons[1]:Click();ctx.eq(calls,2)
end)

ct.test("compact trackers isolate secondary actions across reuse",function(ctx)
    local selected,second
    local data={{id="a",title="Sell junk",secondary={title="+",tip="Other vendors"}},
        {id="b",title=string.rep("Rune of Teleportation ",4),secondary={title="+",disabledReason="One vendor"}}}
    local v=library().NewTracker(UIParent,{search=false,rowHeight=16,items=function()return data end,
        select=function(id)selected=id end,secondary=function(id)second=id end})
    assert(v.Refresh(130,90))
    assert(v.rows[2]:GetHeight()>16)
    v.rows[1].secondary:Click();ctx.eq(second,"a");ctx.eq(selected,nil)
    v.rows[2].secondary:Click();ctx.eq(second,"a")
    v.rows[1]:Click();ctx.eq(selected,"a")
    data={}
    for i=1,14 do data[i]={id="cat"..i,title="Step "..i,secondary={title="+"}} end
    assert(v.Refresh(380,280));assert(v.Focus(1,true))
    v.frame:GetScript("OnKeyDown")(v.frame,"ENTER")
    ctx.eq(second,"cat1");ctx.eq(selected,"a")
    v.rows[14].secondary:Click();ctx.eq(second,"cat14")
    data={};v.Refresh(380,280)
    ctx.eq(v.rows[1]:IsShown(),false)
end)

ct.test("features and provenance follow active LibStub without trusting the embedded SHA",function(ctx)
    local lib=library()
    local pin={major="TestProvider-1.0",minor=4,revision=string.rep("a",40),
        features={{id="scroll",method="Scroll",title="Scroll"},{id="paint",method="Paint",title="Paint"}}}
    local pins={pin}
    local strings={libraries="Libraries",embedded="Embedded",active="Active",matching="Matching",
        missing="Missing",newer="Newer",older="Older",available="Available",unavailable="Unavailable"}
    local about=lib.NewAbout(UIParent,340,pins,strings)
    ctx.eq(lib.LibraryVersions(pins)[1].status,"missing")
    local p=LibStub:NewLibrary(pin.major,3)
    ctx.eq(lib.LibraryVersions(pins)[1].status,"older")
    LibStub:NewLibrary(pin.major,4)
    p.Paint=function()end
    about.Refresh()
    assert(about.detail:GetText():find("Scroll · Unavailable",1,true))
    local report=lib.VersionReport(pins)
    assert(report:find("scroll=false",1,true) and report:find("paint=true",1,true))
    assert(report:find("activeSource=unknown",1,true))
    LibStub:NewLibrary(pin.major,5)
    p.Scroll=function()end
    about.Refresh()
    assert(about.detail:GetText():find("Scroll · Available",1,true))
    ctx.eq(lib.LibraryVersions(pins)[1].status,"newer")
    assert(lib.VersionReport(pins):find("scroll=true",1,true))
    local get=LibStub.GetLibrary
    LibStub.GetLibrary=function()error("failed lookup")end
    ctx.eq(lib.LibraryVersions(pins)[1].status,"missing")
    ctx.eq(ctx.ns.LTTProvider(9,"NewTracker"),nil)
    LibStub.GetLibrary=get
    assert(ctx.ns.LTTProvider(9,"NewTracker"))
    ctx.eq(ctx.ns.LTTProvider(9,"NotProvided"),nil)
    local _, minor=LibStub:GetLibrary("LibThatThat-1.0")
    ctx.eq(ctx.ns.LTTProvider(minor+1,"NewTracker"),nil)
end)

ct.test("currency steppers respect drafts, limits, scope and disabled state",function(ctx)
    local value,calls,locked,scope=9999,0,false,1
    local money=assert(library().NewControl(UIParent,{kind="money",arrows=true,
        get=function()return value end,scope=function()return scope end,
        disabled=function()if locked then return "Locked" end end,
        set=function(n)calls=calls+1;value=n end}))
    local a=money.arrows
    ctx.eq(money.inputs.gold:GetWidth(),money.inputs.copper:GetWidth())
    a.gold.down:Click()
    a.silver.up:Click()
    a.copper.up:Click()
    ctx.eq(calls,0)
    a.gold.up:Click()
    ctx.eq(value,19999)
    a.silver.down:Click()
    ctx.eq(value,19899)
    a.copper.down:Click()
    ctx.eq(value,19898)
    local gold=money.inputs.gold
    gold:SetText("32")
    gold:GetScript("OnTextChanged")(gold,true)
    gold:GetScript("OnArrowPressed")(gold,"UP")
    ctx.eq(value,339898)
    ctx.eq(calls,4)
    locked=true
    a.gold.up:Click()
    locked=false
    scope=2
    a.silver.down:Click()
    ctx.eq(calls,4)
    money.Refresh()
    gold:SetText("bad")
    gold:GetScript("OnTextChanged")(gold,true)
    a.copper.down:Click()
    ctx.eq(calls,4)
    money.Discard()
    ctx.eq(gold:GetText(),"33")
    money.Clear()
end)

ct.test("coin icons stay paired with translated labels on rows and controls",function(ctx)
    local lib=library()
    for _,build in ipairs({lib.NewFieldRow,lib.NewControl}) do
        local money=assert(build(UIParent,{kind="money",title="Price",get=function()return 0 end,
            set=function()end,strings={gold="Or",silver="Argent",copper="Cuivre"}}))
        money.Layout(396)
        local labels={}
        for _,region in ipairs({money.inputs.gold:GetParent():GetRegions()}) do
            if region.GetText then labels[region:GetText() or ""]=true end
        end
        for coin,name in pairs({Gold="Or",Silver="Argent",Copper="Cuivre"}) do
            ctx.ok(labels["|TInterface\\MoneyFrame\\UI-"..coin.."Icon:12:12|t "..name])
        end
        money.frame:Hide()
    end
end)
