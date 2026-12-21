local ct=...
local function key(v,name) v.frame:GetScript("OnKeyDown")(v.frame,name) end
local function control(o)return assert(LibStub("LibThatThat-1.0").NewControl(UIParent,o))end
local function same(ctx,a,b) ctx.ok(math.abs(a-b)<=1/255,tostring(a).." differs from "..b) end

ct.test("SellThat commands keep independent focus, selection, ink and edge across refresh",function(ctx)
    local calls=0
    local function run()calls=calls+1 end
    local a=control({kind="button",title="Review",icon=134400,selected=function()return true end,run=run})
    local b=control({kind="button",title="Normal",run=run})
    local row=a.buttons[1]
    assert(a.Focus())
    assert(a.SetOpacity(0,.75,.5,.4))
    assert(a.SetText("New selection"))
    assert(a.Resize(180,28))
    same(ctx,row:GetAlpha(),1)
    same(ctx,row.fill:GetAlpha(),0)
    same(ctx,row.edges[1]:GetAlpha(),.4)
    same(ctx,row.icon:GetAlpha(),.5)
    same(ctx,row.title:GetAlpha(),.75)
    ctx.ok(row.focusRing[1]:IsShown() and row.mark:IsShown())
    same(ctx,row.focusRing[1]:GetAlpha(),1)
    same(ctx,row.mark:GetAlpha(),1)
    same(ctx,b.buttons[1].fill:GetAlpha(),1)
    ctx.eq(a.SetOpacity(.6,.2,1,false),nil)
    same(ctx,row.fill:GetAlpha(),0)
    a.SetDisabled("Scan in progress")
    ctx.eq(row.reason,"Scan in progress")
    ctx.ok(not row.focusRing[1]:IsShown())
    a.SetDisabled(nil)
    assert(a.SetOpacity(0,0,0))
    ctx.ok(not row:IsVisible())
    ctx.ok(not a.Focus())
    row:Click()
    ctx.eq(calls,0)
    assert(a.SetOpacity())
    same(ctx,row.fill:GetAlpha(),1)
    ctx.click(row)
    ctx.eq(calls,1)
end)

ct.test("CheckThat secondary triggers keep the button area and isolate their popup",function(ctx)
    local writes=0
    local value="a"
    local options={kind="dropdown",emphasis="secondary",align="right",indicator=false,width=164,
        choices={{id="a",title="Alpha"},{id="b",title="Beta",section="Alternatives"}},
        get=function()return value end,set=function(id)writes=writes+1;value=id end,
        format=function(labels)return "Filter · "..labels[1] end}
    local c=control(options)
    local b=c.buttons[1]
    ctx.eq(b:GetWidth(),164)
    ctx.eq(b.title:GetJustifyH(),"RIGHT")
    ctx.ok(not c.arrow or not c.arrow:IsShown())
    ctx.eq(b.title:GetText(),"Filter · Alpha")
    ctx.eq(b.emphasis,"secondary")
    c.frame:Hide()
    c.frame:Show()
    ctx.ok(not c.arrow or not c.arrow:IsShown())
    assert(c.Focus())
    key(c,"ENTER")
    ctx.ok(c.menu.frame:IsShown())
    assert(c.SetOpacity(0,.6,.5))
    local item=c.menu.buttons[1]
    same(ctx,item.title:GetAlpha(),.6)
    same(ctx,item.fill:GetAlpha(),0)
    same(ctx,c.menu.buttons[2].heading:GetAlpha(),.6)
    ctx.ok(item.mark:IsShown() and item.focusRing[1]:IsShown())
    ctx.click(b)
    ctx.ok(not c.menu.frame:IsShown())
    ctx.click(b)
    key(c.menu,"ESCAPE")
    ctx.eq(writes,0)
    ctx.click(b)
    key(c.menu,"DOWN")
    key(c.menu,"ENTER")
    ctx.eq(value,"b")
    ctx.eq(writes,1)
    options.indicator=true
    c.Refresh(180)
    ctx.ok(c.arrow:IsShown())
    ctx.click(b)
    assert(c.SetOpacity(1,0,1))
    ctx.ok(not c.menu.frame:IsShown() and not b:IsVisible())
    ctx.ok(not c.Focus())
    assert(c.SetOpacity())
    ctx.click(b)
    same(ctx,c.menu.buttons[1].title:GetAlpha(),1)
    c.Clear()
    ctx.ok(not c.menu.frame:IsVisible())
end)

ct.test("recessed actions preserve labels, disabled feedback and press counts",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local calls=0
    local opts={kind="button",emphasis="secondary",align="left",title="Pin",run=function()calls=calls+1 end}
    local c=control(opts)
    local b=c.buttons[1]
    ctx.eq(b.title:GetJustifyH(),"LEFT")
    ctx.eq(b.emphasis,"secondary")
    assert(c.Focus())
    key(c,"SPACE")
    key(c,"SPACE")
    ctx.eq(calls,1)
    ctx.click(b)
    ctx.eq(calls,2)
    c.SetDisabled("No selection")
    ctx.eq(b.reason,"No selection")
    ctx.ok(not c.Focus())
    local face,paint=nil,b.fill.SetColorTexture
    b.fill.SetColorTexture=function(self,r,g,blue,...)
        face={r,g,blue}
        return paint(self,r,g,blue,...)
    end
    c.SetDisabled(nil)
    same(ctx,face[1],13/255)
    same(ctx,face[2],19/255)
    same(ctx,face[3],24/255)
    assert(c.Resize(130,26))
    ctx.eq(b.title:GetJustifyH(),"LEFT")
    ctx.eq(b:GetHeight(),26)
    for _,entry in ipairs({{"indicator","bad"},{"align","bad"},{"emphasis","unknown"}}) do
        opts[entry[1]]=entry[2]
        local v,why=lib.NewControl(UIParent,opts)
        ctx.eq(v,nil)
        ctx.eq(why,entry[1])
        opts[entry[1]]=nil
    end
end)

ct.test("segments, rows and icons rebind without leaking ink, clicks or selection",function(ctx)
    local id,writes="a",0
    local options={kind="segments",choices={{id="a",title="One"},{id="b",title="Two"}},
        get=function()return id end,set=function(key)id=key;writes=writes+1 end}
    local c=control(options)
    assert(c.SetOpacity(.5,.8,.3))
    local a,b=unpack(c.buttons)
    same(ctx,a.fill:GetAlpha(),.5)
    same(ctx,b.fill:GetAlpha(),.16)
    ctx.click(b)
    ctx.eq(writes,1)
    same(ctx,b.fill:GetAlpha(),.5)
    same(ctx,a.fill:GetAlpha(),.16)
    ctx.ok(b.mark:IsShown())
    options.choices={{id="c",title="Moved"}}
    c.Refresh(280)
    assert(c.SetOpacity())
    ctx.ok(not b:IsVisible())
    ctx.click(a)
    ctx.eq(id,"c")
    ctx.eq(writes,2)
    local icon=control({kind="icon",title="Add",icon=134400,run=function()writes=writes+1 end})
    assert(icon.SetOpacity(0,0,.8))
    ctx.click(icon.buttons[1])
    ctx.eq(writes,3)
    assert(icon.SetOpacity(1,1,0))
    ctx.ok(not icon.Focus())
    local r=control({kind="row",title="Current",selected=function()return true end,
        run=function()writes=writes+1 end})
    assert(r.SetOpacity(0,.7,0))
    same(ctx,r.buttons[1].fill:GetAlpha(),0)
    same(ctx,r.buttons[1].title:GetAlpha(),.7)
    ctx.ok(r.buttons[1].mark:IsShown())
    assert(r.Focus())
    ctx.ok(r.buttons[1].focusRing[1]:IsShown())
    assert(r.SetOpacity(0,0,0))
    ctx.ok(not r.frame:IsKeyboardEnabled())
    key(r,"ENTER")
    ctx.eq(writes,3)
end)

ct.test("secondary window footer coexists with primary action and preserves one dispatch",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local count=0
    local window=assert(lib.NewWindow({title="Notes",render=function()return 128 end,
        actions={{title="Cancel",emphasis="secondary",run=function()count=count+1 end},
                 {title="Save",primary=true,run=function()count=count+10 end}}}))
    window.Open()
    ctx.eq(window.buttons[1].emphasis,"secondary")
    ctx.eq(window.buttons[2].buttonStyle,"gold")
    assert(window.FocusAction(1))
    key(window,"ENTER")
    ctx.eq(count,1)
    window.Close()
end)

ct.test("secondary keyboard launch follows selection, explains blocks and restores only deliberate focus",function(ctx)
    local v=control({kind="dropdown",emphasis="secondary",get=function()return "b" end,set=function()end,
        choices={{id="a",title="A",disabledReason="Not available"},{id="b",title="B"}}})
    assert(v.Focus())
    key(v,"ENTER")
    ctx.ok(v.menu.buttons[2].focusRing[1]:IsShown())
    key(v.menu,"DOWN")
    ctx.ok(GameTooltip:IsOwned(v.menu.buttons[1]))
    key(v.menu,"ESCAPE")
    ctx.ok(not GameTooltip:IsOwned(v.menu.buttons[1]))
    ctx.ok(v.buttons[1].focusRing[1]:IsShown())
    key(v,"ESCAPE")
    ctx.click(v.buttons[1])
    key(v.menu,"ESCAPE")
    ctx.ok(not v.frame:IsKeyboardEnabled())
end)

ct.test("transparent gold, hidden ink and explicitly edged plain cards",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local calls=0
    local function hit()calls=calls+1 end
    local v=control({kind="button",buttonStyle="gold",title="Preview",run=hit})
    local b=v.buttons[1]
    local old=b.title:GetTextColor()
    v.SetOpacity(0,1,1)
    ctx.ok(b.title:GetTextColor()>.8)
    v.SetDisabled("Nothing to show")
    v.SetDisabled(nil)
    ctx.ok(b.title:GetTextColor()>.8)
    v.SetOpacity()
    same(ctx,b.title:GetTextColor(),old)
    local blank=control({kind="button",emphasis="secondary",run=hit})
    blank.SetOpacity(0,1,1)
    blank.buttons[1]:Click()
    local icon=control({kind="icon",title="Search",icon=134400,run=hit})
    ctx.eq(icon.frame:GetWidth(),32)
    icon.Refresh(940)
    ctx.eq(icon.buttons[1]:GetWidth(),32,"icon keeps a small click target")
    icon.SetOpacity(0,0,.0001)
    icon.buttons[1]:Click()
    ctx.eq(calls,0)
    local card=assert(lib.NewSummaryCard(UIParent,{title="Sales",id="sales",select=hit}))
    assert(card.Render(260,"5g","",{}))
    assert(card.SetOpacity(0,1,1,.5))
    same(ctx,card.frame.rim[1]:GetAlpha(),.5)
    assert(card.Render(260,"6g","",{}))
    same(ctx,card.frame.rim[1]:GetAlpha(),.5)
    card.SetOpacity()
    same(ctx,card.frame.rim[1]:GetAlpha(),0)
    same(ctx,card.frame.fill:GetAlpha(),.32)
end)

ct.test("icon commands stay bare across refresh, press, hover, focus and selection",function(ctx)
    local hits,blocked=0,nil
    local opts={kind="icon",title="Settings",icon=136243,width=32,
        disabled=function() return blocked end, selected=function()return true end,
        run=function() hits=hits+1 end}
    local icon=control(opts)
    local b=icon.buttons[1]
    ctx.ok(not b.edges and not b.fill:IsShown(),"no default command plate")
    ctx.eq(b.tip,"Settings")
    ctx.eq(b:GetWidth(),32)
    ctx.eq(b:GetHeight(),28)
    ctx.eq(b.icon:GetWidth(),20)
    local hover,press=b:GetHighlightTexture(),b:GetPushedTexture()
    ctx.eq(hover:GetWidth(),12)
    ctx.eq(press:GetWidth(),20)
    ctx.eq(hover:GetHeight(),2)
    ctx.eq(press:GetHeight(),2)
    ctx.ok(not b:GetNormalTexture() and not b:GetDisabledTexture())
    assert(icon.Focus())
    for _,region in ipairs({b:GetRegions()}) do
        if region:GetObjectType()=="Texture" and region:IsShown() and region~=b.icon and region~=b.mark then
            ctx.ok(region==hover or region==press or region==b.focusRing[1],"no extra face or highlight")
        end
    end
    assert(icon.SetOpacity(1,1,.7,1))
    icon.Refresh(24)
    ctx.ok(not b.rim and not b.fill:IsShown() and b.mark:IsShown())
    same(ctx,b.icon:GetAlpha(),.7)
    ctx.eq(#b.focusRing,1)
    ctx.ok(b.focusRing[1]:IsShown() and b.focusRing[1]:GetHeight()==2)
    key(icon,"SPACE")
    ctx.ok(not b.focusRing[1]:IsShown())
    ctx.click(b)
    ctx.eq(hits,2)
    assert(icon.Focus())
    blocked="Unavailable"
    icon.Refresh()
    ctx.ok(not b:IsEnabled() and not icon.Focus() and not icon.frame:IsKeyboardEnabled())
    b:Click()
    ctx.eq(hits,2)
end)

ct.test("icon commands can request a face without changing labeled buttons",function(ctx)
    local opts={kind="icon",icon=136243,title="Open",run=function()end,outline=true}
    local icon=control(opts)
    local b=icon.buttons[1]
    ctx.ok(b.fill:IsShown() and b.edges[1]:IsShown())
    assert(icon.Focus())
    ctx.eq(#b.focusRing,8)
    icon.Blur()
    opts.outline=false
    ctx.ok(not control(opts).buttons[1].fill:IsShown())
    opts.outline="yes"
    local bad,why=LibStub("LibThatThat-1.0").NewControl(UIParent,opts)
    ctx.eq(bad,nil)
    ctx.eq(why,"outline")
    local button=control({kind="button",icon=136243,title="Open",run=function()end})
    ctx.ok(button.buttons[1].fill:IsShown() and button.buttons[1].edges[1]:IsShown())
end)
