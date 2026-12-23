local ct = ...
local major = "LibThatThat-1.0"

ct.test("standalone host embeds the pinned library without CheckThat", {checkThat="missing"}, function(ctx)
    local lib, minor = LibStub:GetLibrary(major)
    ctx.eq(minor, 20, "minor")
    ctx.ok(ctx.ns.bind and ctx.ns.paint, "consumer loaded")
    ctx.ok(type(lib.NewCopyWindow)=="function", "copy capability")
    ctx.ok(not lib.NewCopyWindow(nil), "missing GUI stays a host decision")
    -- CheckThat 1.5 prints this client header even for an empty manifest.
    local chat=ctx.said()
    if chat[1]==SPEECH_TO_TEXT_HEADER then table.remove(chat,1) end
    ctx.same(chat, {}, "no unsolicited chat")
    ctx.same(ctx.addonSent(), {}, "no outgoing messages")
    ctx.reload()
    ctx.ok(ctx.ns.paint and ctx.ns.bind, "host survives reload")
end)

local function fixture(ctx)
    local f=CreateFrame("Frame", nil, UIParent)
    f:SetSize(280,40)
    f:SetPoint("CENTER")
    f.bg=f:CreateTexture(nil,"BACKGROUND")
    f.edge=f:CreateTexture(nil,"BORDER")
    f.icon=f:CreateTexture(nil,"ARTWORK")
    f.ink={f:CreateFontString(nil,"OVERLAY","GameFontHighlight")}
    f.r,f.g,f.b=0,0,0
    f.locked,f.combat=false,false
    f.parentScale,f.scale=1,1.5
    f.generation,f.character,f.profile={},{},{toast={}}
    f.preview=function(id) f.session=id; f:Show() end
    f.stop=function() end
    f.anchor=function(k) return {point="CENTER",relPoint="CENTER",x=8*k,y=-4*k} end
    f.apply=function() end
    f.finish=function() f.session=nil; f:Hide() end
    ctx.ns.bind(f,"hud")
    return f
end

ct.test("real host painter respects hidden parent and late font strings", function(ctx)
    local f=fixture(ctx)
    f:SetAlpha(.375); f:Hide()
    local fade=f:GetAlpha()
    local function paint(bg)
        if f.warn then ctx.ok(ctx.ns.paint(f,{bg=bg,text=.25}),"normalized paint")
        else ctx.ok(ctx.ns.paint(f,bg*100,25),"percent paint") end
    end
    paint(0)
    ctx.eq(f.bg:IsShown(),false,"zero fill")
    if f.warn then ctx.eq(f.edge:IsShown(),false,"zero edge") end
    paint(.75)
    f.ink[2]=f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    paint(.75)
    ctx.eq(f.bg:IsShown(),true,"fill restored")
    ctx.eq(f:IsShown(),false,"parent stays hidden")
    ctx.eq(f:GetAlpha(),fade,"fade")
    ctx.eq(f.ink[2]:GetAlpha(),64/255,"late text")
    ctx.eq(f.icon:GetAlpha(),64/255,"icon")
end)

ct.test("click confirmation after combat, cancellation and stale callbacks", function(ctx)
    local f=fixture(ctx)
    local button=CreateFrame("Button",nil,UIParent)
    button:SetSize(96,24); button:SetPoint("CENTER")
    local function saved() return f.character.hud or f.profile.toast.point end
    local id=assert(f.begin())
    ctx.combat(true)
    f.combat=InCombatLockdown()
    ctx.ok(not f.done(id) and not saved(),"combat blocks completion")
    ctx.combat(false)
    f.combat=InCombatLockdown()
    local old=assert(f.begin())
    if f.warn then assert(f.warn("warning")) else assert(f.cancel(old)) end
    local live=assert(f.begin())
    button:SetScript("OnClick",function() f.done(old) end)
    ctx.click(button)
    ctx.ok(not saved() and f.session==live,"stale click ignored")
    button:SetScript("OnClick",function() f.done(live) end)
    ctx.click(button)
    local first=saved()
    ctx.eq(first.x,f.warn and 12 or 8,"host coordinates")
    ctx.click(button)
    ctx.eq(saved(),first,"no duplicate assignment")
    ctx.eq(f:IsShown(),false,"preview closed")
end)

-- Thin widget facade around the fake client's native edit box. Real AceGUI is
-- exercised separately by tests/acegui.lua without vendoring an extra Ace stack.
ct.test("copy snapshot resists edits and releases on Escape", function(ctx)
    local gui={}
    local function noop() end
    function gui:Create(kind)
        if kind=="Frame" then
            return {children={},SetTitle=noop,SetStatusText=noop,SetLayout=noop,
                SetWidth=noop,SetHeight=noop,SetCallback=function(w,k,fn) w[k]=fn end,
                AddChild=function(w,b) w.children[1]=b end}
        end
        local edit=CreateFrame("EditBox",nil,UIParent)
        edit:SetSize(320,100);edit:SetPoint("CENTER")
        edit:SetMultiLine(true);edit:SetFontObject(ChatFontNormal)
        self.edit=edit
        local box={editBox=edit,SetLabel=noop,DisableButton=noop}
        for _,k in ipairs({"SetMaxLetters","SetText","GetText","SetFocus","HighlightText"}) do
            box[k]=function(_,...) return edit[k](edit,...) end
        end
        return box
    end
    function gui:Release(w)
        if w.OnClose then w:OnClose() end
        self.edit:Hide()
    end
    local copy=assert(LibStub(major).NewCopyWindow(gui))
    local value="ct: 1\nkind: results"
    assert(copy.Show("export","Results",value,"Copy"))
    local edit=gui.edit
    ctx.type(edit,"attempt")
    ctx.eq(edit:GetText(),value,"retained export")
    -- ctx.key only dispatches OnKeyDown/Up. Invoke the edit event directly.
    assert(edit:GetScript("OnEscapePressed"))(edit)
    ctx.eq(edit:IsShown(),false,"Escape closes")
    ctx.eq(edit:GetText(),"","payload removed")
    ctx.same(ctx.sent(),{},"no external chat")
end)

ct.test("tutorial waits for host confirmation and releases its anchor", function(ctx)
    local root = CreateFrame("Frame", nil, UIParent)
    root:SetSize(420, 300)
    root:SetPoint("CENTER")
    local button = CreateFrame("Button", nil, root)
    button:SetSize(100, 28)
    button:SetPoint("CENTER")
    local done
    local tour = LibStub(major).NewTutorial(root, 310, {
        {id="review", target=button, title="Review", text="Click Review", action=true},
        {id="profit", target=root, side="TOP", title="Projected", text="Estimate only"},
    }, {skip="Skip", back="Back", next="Next", finish="Finish"}, nil, function(ok) done=ok end)
    button:SetScript("OnClick", function() tour.Advance("review") end)
    tour.Start()
    ctx.ok(tour.frame:IsShown() and not tour.Next(), "waiting")
    button:Click()
    ctx.ok(tour.buttons.next:IsShown(), "review accepted")
    tour.buttons.next:Click()
    ctx.ok(done and not tour.frame:IsShown(), "finished")
    ctx.eq(tour.frame:GetNumPoints(), 0, "detached")
end)

ct.test("companion controls and tutorials share a host", function(ctx)
    local lib = LibStub(major)
    local host = CreateFrame("Frame", nil, UIParent)
    host:SetSize(120, 320)
    host:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 10, -20)
    local tab, page, saved, clicked
    local panel = assert(lib.NewCompanionWindow(host, {
        title="Review", width=330, height=340, background=.85, scroll=true, status=true,
        detailHeight=54, settings={title="Settings", run=function() saved=true end},
        tabs={{id="sell",title="Sell"},{id="hold",title="Hold"}},
        onTab=function(id) tab=id end, onPage=function(n) page=n end,
        actions={{id="show",title="Details",run=function() clicked=true end}},
    }))
    ctx.eq(panel.side, "RIGHT", "free edge")
    ctx.ok(panel.frame:IsVisible(), "open")
    ctx.eq(panel.content:GetParent(),panel.scroll,"scroll child")
    ctx.eq(panel.detail:GetHeight(),54,"detail height")
    panel.content:SetHeight(460)
    panel.status:SetText("Review")
    panel.settings:Click()
    panel.actions.show:Click()
    ctx.ok(saved and clicked,"host actions")
    local guide = lib.NewTutorial(panel.frame, 300, {
        {id="hold",target=panel.tabs.hold,title="Review",text="Held items"},
    }, {skip="Skip",back="Back",next="Next",finish="Finish"})
    guide.Start()
    panel.tabs.hold:Click()
    ctx.eq(tab,"hold","original tab action")
    ctx.ok(panel.tabs.hold.mark:IsShown() and not panel.tabs.sell.mark:IsShown(),"selected tab")
    ctx.ok(not panel.SetPages(0,3) and not panel.SetPages(3,2),"invalid pages")
    ctx.ok(not panel.Select("unknown"),"invalid tab")
    guide.buttons.next:Click()
    ctx.ok(panel.SetPages(1,3),"pagination")
    panel.scroll:SetVerticalScroll(32)
    panel.next:Click()
    ctx.eq(page,2,"page forward")
    ctx.eq(panel.scroll:GetVerticalScroll(),0,"page resets offset")
    panel.previous:Click()
    ctx.eq(page,1,"page back")
    panel.close:Click()
    ctx.ok(not panel.frame:IsShown() and host:IsShown(),"close only this companion")
    host:Hide()
    host:Show()
    ctx.ok(panel.frame:IsVisible(),"new visit")
    host:Hide()
    ctx.ok(not panel.frame:IsVisible(),"hidden with host")
end)

ct.test("companions coordinate space across independent library lookups", function(ctx)
    local host = CreateFrame("Frame", nil, UIParent)
    local visits = 0
    host:SetScript("OnShow", function() visits=visits+1 end)
    local screen = UIParent:GetRight()
    local function position(left, right)
        host:ClearAllPoints()
        host:SetSize(screen-left-right, 120)
        host:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left, 0)
    end
    position(350,350)
    local function attach(title)
        return assert(LibStub(major).NewCompanionWindow(host, {title=title,width=320,height=230}))
    end
    local a, b = attach("SellThat"), attach("KeepThat")
    ctx.eq(a.side,"RIGHT","first right")
    ctx.eq(b.side,"LEFT","second left")
    ctx.ok(a.frame:GetBottom()>=0,"clamped vertically")
    ctx.ok(b.frame:GetRight()<host:GetLeft() and a.frame:GetLeft()>host:GetRight(),"clear host")
    position(0,680)
    a.Refresh()
    ctx.ok(a.frame:GetRight()<b.frame:GetLeft(),"same side, separate slots")
    host:SetWidth(screen-350)
    -- CheckThat SetWidth stores the width without firing the resize script.
    assert(host:GetScript("OnSizeChanged"))(host, host:GetWidth(), host:GetHeight())
    ctx.ok(a.cycle:IsShown() and not b.frame:IsShown(),"one slot")
    a.cycle:Click()
    ctx.ok(not a.frame:IsShown() and b.frame:IsShown(),"switch to second")
    b.cycle:Click()
    ctx.ok(a.frame:IsShown() and not b.frame:IsShown(),"wrap")
    a.close:Click()
    ctx.ok(b.frame:IsShown() and not b.cycle:IsShown(),"dismiss frees slot")
    host:Hide()
    position(0,0)
    host:Show()
    ctx.eq(visits,1,"original script preserved")
    ctx.ok(not a.frame:IsShown() and not b.frame:IsShown(),"no free edge")
    position(680,0)
    b.Refresh()
    ctx.ok(a.frame:IsShown() and b.frame:IsShown(),"space restored")
    ctx.ok(b.frame:GetRight()<a.frame:GetLeft(),"both left")
end)

ct.test("merchant example refreshes content and clears its guide on close", function(ctx)
    local host = CreateFrame("Frame", nil, UIParent)
    host:SetSize(180, 380)
    host:SetPoint("CENTER")
    local draws = 0
    local panel, tour = ctx.ns.merchant(host, function() end, function(view, tab, page)
        draws = draws+1
        view.SetPages(page, tab=="review" and 4 or 1)
        view.status:SetText(tab)
    end)
    ctx.eq(draws,1,"initial render")
    panel.next:Click()
    ctx.eq(panel.page,2,"next page")
    panel.tabs.keep:Click()
    ctx.eq(panel.status:GetText(),"keep","tab render")
    ctx.eq(panel.page,1,"page reset")
    panel.actions.refresh:Click()
    ctx.eq(draws,4,"recheck")
    panel.actions.guide:Click()
    ctx.ok(tour.frame:IsVisible(),"guide opened")
    tour.buttons.next:Click()
    tour.buttons.back:Click()
    assert(not tour.buttons.back:IsShown())
    tour.buttons.skip:Click()
    assert(not tour.frame:IsShown())
    panel.tabs.keep:Hide()
    assert(not tour.Start() and not tour.frame:IsShown())
    panel.tabs.keep:Show()
    assert(tour.Start())
    panel.actions.refresh:Hide()
    assert(not tour.frame:IsShown())
    assert(tour.Start() and not tour.Next())
    panel.actions.refresh:Show()
    assert(tour.Start() and tour.Next() and tour.Next())
    assert(not tour.frame:IsShown())
    ctx.eq(draws,4,"practice never activates Recheck")
    panel.actions.guide:Click()
    tour.buttons.next:Click()
    panel.close:Click()
    ctx.ok(not tour.frame:IsShown(),"guide dismissed")
end)

ct.test("merchant list scrolls independently within the host height", function(ctx)
    local host = CreateFrame("Frame", nil, UIParent)
    host:SetSize(300, 450)
    host:SetPoint("CENTER")
    local function render(panel, tab)
        panel.SetContentHeight(tab=="review" and 17*32 or 0)
        panel.status:SetText("17 stacks")
    end
    local panel = ctx.ns.merchant(host, function() end, render)
    local list = panel.scroll
    ctx.eq(panel.frame:GetHeight(),400,"requested maximum")
    ctx.eq(list:GetHeight(),5*32,"five visible rows")
    ctx.eq(list.scrollStep,32,"one row per wheel step")
    ctx.advance(.05) -- The game knows the scroll range one frame after the layout.
    ctx.eq(list:GetVerticalScrollRange(),12*32,"last stack reachable")
    local detail, action = panel.detail:GetTop(), panel.actions.refresh:GetBottom()
    list:SetVerticalScroll(12*32)
    panel.actions.refresh:Click()
    ctx.eq(list:GetVerticalScroll(),12*32,"same list retains offset")
    ctx.eq(panel.detail:GetTop(),detail,"detail fixed")
    ctx.eq(panel.actions.refresh:GetBottom(),action,"actions fixed")
    local function resize(h)
        host:SetHeight(h)
        assert(host:GetScript("OnSizeChanged"))(host, host:GetWidth(), h)
    end
    resize(336)
    ctx.eq(panel.frame:GetHeight(),336,"host maximum")
    ctx.eq(list:GetHeight(),3*32,"only list shrinks")
    ctx.eq(list:GetVerticalScroll(),12*32,"resize keeps valid offset")
    ctx.eq(panel.actions.refresh:GetBottom(),panel.frame:GetBottom()+12,"footer follows bottom")
    ctx.eq(panel.detail:GetTop(),list:GetBottom()-8,"detail below list")
    list:SetVerticalScroll(14*32)
    resize(500)
    ctx.eq(panel.frame:GetHeight(),400,"restored maximum")
    ctx.eq(list:GetVerticalScroll(),12*32,"growth clamps offset")
    ctx.ok(not panel.SetContentHeight(-1),"reject invalid heights")
    panel.SetContentHeight(6*32)
    ctx.eq(list:GetVerticalScroll(),32,"shorter list clamps offset")
    panel.tabs.keep:Click()
    ctx.eq(list:GetVerticalScroll(),0,"tab resets offset")
    ctx.eq(list:GetVerticalScrollRange(),0,"empty list")
    panel.tabs.review:Click()
    ctx.eq(list:GetVerticalScroll(),0,"fresh list starts at top")
    resize(180)
    ctx.ok(not panel.frame:IsShown(),"no room for fixed controls")
    resize(400)
    ctx.ok(panel.frame:IsShown(),"recovered")
end)

ct.test("standalone collection selection and inspection require no Ace modules",function(ctx)
    local lib=LibStub(major)
    local items={{id="a",title="Arcanite",owned="7+"},{id="b",title="Thorium",shortage=7}}
    local state={calls=0}
    local browser=assert(lib.NewCollectionBrowser(UIParent,{
        groups=function() return {{id="smith",title="Smith",expanded=true}} end,
        children=function() return items end,
        detail=function(group,item)
            state.calls=state.calls+1
            return {description=item.title,sections={{title="Stock",rows={"Partial count"}}}}
        end
    }))
    browser.Layout(650,290)
    ctx.eq(browser.mode,"tree")
    ctx.eq(state.calls,0)
    browser.buttons[2]:Click()
    ctx.eq(browser.selected[2],"a")
    browser.modes.ledger:Click()
    browser.Sort()
    ctx.eq(browser.buttons[1].title:GetText(),"Thorium")
    browser.modes.gallery:Click()
    local window=browser.inspector
    ctx.ok(window.frame:IsShown())
    browser.buttons[3]:Click()
    ctx.eq(browser.selected[2],"b")
    ctx.eq(browser.inspector,window)
    browser.Close()
    ctx.ok(not window.frame:IsShown())
end)
