local ct = ...
local major = "LibThatThat-1.0"

ct.test("standalone host embeds the pinned library without CheckThat", {checkThat="missing"}, function(ctx)
    local lib, minor = LibStub:GetLibrary(major)
    ctx.eq(minor, 2, "minor")
    ctx.ok(ctx.ns.bind and ctx.ns.paint, "consumer loaded")
    ctx.ok(type(lib.NewCopyWindow)=="function", "copy capability")
    ctx.ok(not lib.NewCopyWindow(nil), "missing GUI stays a host decision")
    ctx.same(ctx.said(), {}, "no unsolicited chat")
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
