local ct=...

-- Encoded imports and exports may contain no spaces or explicit line breaks.
local encoded=string.rep("Ab1c+/dE",480).."END"
local function checkWrap(ctx,field,scroll)
    ctx.ok(field.edit:IsMultiLine())
    ctx.eq(field.edit:GetText(),encoded)
    ctx.advance(.05)
    local limit=math.floor(scroll:GetVerticalScrollRange())
    ctx.ok(limit>0 and limit+scroll:GetHeight()>=field.edit:GetHeight()+4)
    local wheel=assert(scroll:GetScript("OnMouseWheel"))
    wheel(scroll,-1000)
    ctx.eq(scroll:GetVerticalScroll(),limit)
    wheel(scroll,1000)
    ctx.eq(scroll:GetVerticalScroll(),0)
    ctx.eq(field.edit:GetText(),encoded)
end

ct.test("layout/copy-fill native copy fills the viewport and keeps one scroller when text grows",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local window,field
    local create,build=lib.NewWindow,lib.NewMultiline
    lib.NewWindow=function(host)
        window=assert(create(host))
        return window
    end
    lib.NewMultiline=function(parent,options)
        field=assert(build(parent,options))
        return field
    end
    local copy=assert(lib.NewCopyWindow(nil,{native=true,selectTitle="Select all",compactActions=true}))
    local ok,why=copy.Show("export","Report","One line","Copy this report")
    lib.NewWindow,lib.NewMultiline=create,build
    assert(ok,why)
    local function filled()
        ctx.ok(window.buttons[1]:GetWidth()<160)
        ctx.eq(field.frame:GetHeight(),window.scroll:GetHeight())
        ctx.eq(field.edit:GetHeight(),window.scroll:GetHeight()-8)
        ctx.eq(window.body:GetHeight(),window.scroll:GetHeight())
        ctx.ok(not field.scroll)
    end
    filled()
    window.frame:SetHeight(550)
    window.Refresh()
    filled()
    ctx.eq(field.edit:GetText(),"One line")
    ctx.ok(field.edit:HasFocus())
    assert(copy.Show("diagnostics","Log",string.rep("Line\n",120),"Copy the visible events"))
    ctx.ok(window.body:GetHeight()>window.scroll:GetHeight())
    ctx.ok(not field.scroll)
    assert(copy.Show("export","Results",encoded,"Copy the results"))
    checkWrap(ctx,field,window.scroll)
    local wide=field.edit:GetHeight()
    window.frame:SetWidth(340)
    window.Refresh()
    checkWrap(ctx,field,window.scroll)
    ctx.ok(field.edit:GetHeight()>wide)
    window.scroll:SetVerticalScroll(32)
    assert(copy.Show("quick","Command","/help","Press Enter"))
    filled()
    ctx.eq(window.scroll:GetVerticalScroll(),0)
    field.edit:GetScript("OnEnterPressed")(field.edit)
    ctx.ok(not copy.IsOpen())
end)

ct.test("layout/history-fill multiline uses the available height without changing ordinary inline refresh",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetSize(500,400)
    parent:SetPoint("CENTER")
    local h=assert(lib.NewMultiline(parent,{mode="history",get=function()return "Short" end}))
    local natural=h.Refresh(300)
    ctx.eq(h.Refresh(300,nil,230),230)
    ctx.eq(h.Refresh(300),natural)
    local value=encoded
    local b=assert(lib.NewMultiline(parent,{mode="history",height=92,get=function()return value end}))
    b.frame:SetPoint("TOPLEFT") -- a scroll frame without a place has no range
    b.Refresh(340)
    checkWrap(ctx,b,b.scroll)
    b.scroll:SetVerticalScroll(32)
    value="Short"
    ctx.eq(b.Refresh(300,nil,200),200)
    ctx.eq(b.Refresh(300),92)
    ctx.eq(b.scroll:GetVerticalScroll(),0)
    for _,bad in ipairs({-1,"200",false,math.huge,0/0}) do
        local value,why=b.Refresh(300,nil,bad)
        ctx.eq(value,nil)
        ctx.eq(why,"height")
        ctx.eq(b.frame:GetHeight(),92)
    end
    parent:Hide()
end)

ct.test("layout/paste-fill paste fills remaining room after feedback and actions without losing the draft",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local commits=0
    local input
    local w=assert(lib.NewWindow({title="Import",width=520,height=430,status=function()return "Paste a string" end,
        render=function(body,width,_,available)
            if not input then
                input=assert(lib.NewMultiline(body,{mode="paste",submitTitle="Import",cancelTitle="Cancel",
                    maxBytes=4096,invalidReason="Invalid",limitReason="Too long",
                    validate=function(text)return true,"Ready" end,
                    commit=function()commits=commits+1 end}))
                input.frame:SetPoint("TOPLEFT",0,-40)
            end
            return 40+input.Refresh(width,nil,available-40)
        end}))
    w.Open()
    local function filled()
        ctx.eq(input.frame:GetHeight()+40,w.scroll:GetHeight())
        ctx.eq(w.body:GetHeight(),w.scroll:GetHeight())
    end
    filled()
    local before=input.scroll:GetHeight()
    ctx.ok(before>112)
    local draft=string.rep("Copper\n",90)
    assert(input.SetDraft(draft))
    filled()
    ctx.ok(input.edit:GetHeight()>input.scroll:GetHeight())
    w.frame:SetHeight(500)
    w.Refresh()
    filled()
    ctx.eq(input.scroll:GetHeight(),before+70)
    ctx.eq(input.Draft(),draft)
    ctx.eq(commits,0)
    assert(input.SetDraft(encoded))
    checkWrap(ctx,input,input.scroll)
    ctx.eq(input.Draft(),encoded)
    assert(input.SetDraft(draft))
    input.Refresh(340,nil,1)
    ctx.eq(input.scroll:GetHeight(),48)
    input.Refresh(340)
    ctx.eq(input.scroll:GetHeight(),112)
    ctx.eq(input.Draft(),draft)
    w.Close()
    ctx.eq(commits,0)
end)
