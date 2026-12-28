local ct=...
ct.test("Home wraps independent marks, explains disabled choices and preserves selection on resize",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local values={bags=true,merchant=true}
    local reads,writes,locked={},0,false
    local function locations()
        return {kind="multi",title="Show marks in",help="Choose a location",
            choices={{id="bags",title="Bags"},{id="bank",title="Bank and shared account storage"},
                {id="merchant",title="Merchant",disabledReason="Away from merchant"}},
            disabled=function()return locked and "Turn on Icon tint" end,
            get=function(key)reads[key]=(reads[key] or 0)+1;return values[key] end,
            set=function(key,on)writes=writes+1;values[key]=on end}
    end
    local hidden=locations()
    hidden.layout="expand"
    hidden.choose="Choose locations"
    local page=assert(lib.NewFormPage({id="home",title="Home",items={locations(),hidden}}))
    local w=assert(lib.NewSettingsWindow({native=true,app="Materials",title="Materials",pages={page}}))
    assert(w.Open())
    ctx.ok(not w.status)
    local a,b=unpack(w.form.rows)
    ctx.eq(reads.bags,2)
    ctx.ok(a.buttons[2]:IsVisible())
    local function accented(button)
        local _,g,blue=button.title:GetTextColor()
        return g>blue
    end
    ctx.ok(accented(a.buttons[1]) and not accented(a.buttons[2]))
    ctx.ok(not b.buttons[2]:IsVisible())
    ctx.eq(b.summary:GetText(),"Bags · Merchant")
    ctx.click(b.toggle)
    ctx.ok(b.buttons[2]:IsVisible())
    ctx.click(a.buttons[2])
    ctx.eq(writes,1)
    ctx.ok(values.bank)
    ctx.ok(accented(a.buttons[2]))
    a.buttons[3]:Click()
    ctx.eq(writes,1)
    ctx.eq(a.buttons[3].reason,"Away from merchant")
    local wide=w.form.Refresh(660)
    ctx.ok(w.form.Refresh(185)>wide)
    ctx.ok(a.buttons[2].title:GetStringHeight()<=a.buttons[2]:GetHeight())
    locked=true
    assert(w.Refresh())
    ctx.eq(a.buttons[1].reason,"Turn on Icon tint")
    ctx.ok(not a.Focus())
    a.buttons[1]:Click()
    ctx.ok(values.bags and values.bank and values.merchant)
    ctx.eq(writes,1)
    w.Close()
    ctx.eq(w.form,nil)
end)

ct.test("author layouts reject invalid options and allow explicit keyboard traversal",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function page(item) return lib.NewFormPage({id="home",title="Home",items={item}}) end
    local writes=0
    local field={kind="multi",title="Locations",layout="drawer",choices={{id="x",title="X"},{id="y",title="Y"}},
        get=function()return false end,set=function()writes=writes+1 end}
    ctx.eq(page(field),nil)
    field.layout="wrap"
    local w=assert(lib.NewSettingsWindow({native=true,app="Keys",title="Keys",pages={assert(page(field))}}))
    assert(w.Open())
    local row=w.form.rows[1]
    assert(row.Focus())
    local function press(i,k)
        local frame=row.buttons[i]:GetParent()
        frame:GetScript("OnKeyDown")(frame,k)
    end
    press(1,"TAB")
    press(2,"SPACE")
    ctx.eq(writes,1)
    assert(row.Focus())
    press(1,"ESCAPE")
    ctx.eq(writes,1)
    w.Close()
end)

ct.test("a bad form row names its number and title",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function row(o)
        o.get=o.get or function() return "" end
        o.set=function() end
        return o
    end
    local function why(bad)
        local ok,err=pcall(lib.NewForm,UIParent,{row({title="Good"}),row(bad)})
        ctx.ok(not ok)
        return err
    end
    ctx.eq(why({title="Limit",kind="nubmer"}),"NewForm row 2 (Limit): kind")
    ctx.ok(why({fieldKey="custom",create=function() error("oops",0) end}):find("NewForm row 2 (custom): oops",1,true)==1)
    ctx.ok(why({title="Tint",kind="color",pick=true,get=function() end}):find("NewForm row 2 (Tint): ",1,true)==1)
end)

ct.test("form page/the help line of the page shows",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local page=assert(lib.NewFormPage({id="home",title="Home",help="Choose what shows.",items={{heading="One"}}}))
    ctx.eq(page.help,"Choose what shows.")
    ctx.eq(assert(lib.NewFormPage({id="home",title="Home",items={{heading="One"}}})).help,nil)
end)
