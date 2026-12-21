local ct=...
local function fixture()
    local p=CreateFrame("Frame",nil,UIParent)
    p:SetSize(172,350)
    return LibStub("LibThatThat-1.0"),p
end
local function top(b)
    local _,_,_,_,y=b:GetPoint(1)
    return -y
end

ct.test("layout/nav-rows navigation keeps five destinations fixed across long queues and rail widths",function(ctx)
    local lib,p=fixture()
    local reads=0
    local list=assert(lib.NewList(p,{navigation=true,selected=function() reads=reads+1;return "buy" end}))
    local rows={{id="today",title="Today",detail="Today's trading plan"},
        {id="sell",title="Sell",detail="0 ready"},
        {id="buy",title="Buy to Resell",detail="15 in budget"},
        {id="vendor",title="Buy to Vendor",detail="0 deals"},{id="fin",title="Finance"}}
    for _,w in ipairs({155,172}) do
        for _,detail in ipairs({"0 ready",string.rep("18g 96s · 12 ready · 0 hold ",8)}) do
            rows[2].detail=detail
            assert(list.Render(rows,w,271))
            ctx.eq(list.scroll:GetWidth(),w)
            for i,b in ipairs(list.buttons) do
                ctx.eq(top(b),(i-1)*55)
                ctx.eq(b:GetHeight(),51)
                ctx.eq(b:GetWidth(),w)
                ctx.eq(b.title:GetText(),rows[i].title)
                ctx.ok(not b.title:CanWordWrap() and not b.info:CanWordWrap())
                ctx.eq(b.info:IsShown(),i~=5)
                ctx.eq(b.mark:IsShown(),i==3)
                ctx.ok(not b.edges and not b.rim)
            end
            ctx.eq(list.buttons[2].info:GetText(),detail)
            assert(list.Reveal("fin"))
            ctx.eq(list.scroll:GetVerticalScroll(),0)
        end
    end
    rows[2].detail="None"
    reads=0
    assert(list.Invalidate("sell"))
    assert(list.Invalidate("sell"))
    ctx.advance(.1)
    ctx.eq(reads,1)
    ctx.eq(list.buttons[2].info:GetText(),"None")
    ctx.eq(top(list.buttons[3]),110)
    ctx.eq(list.buttons[2]:GetHeight(),51)
    ctx.eq(list.buttons[2].tip,nil)
    p:Hide()
end)

ct.test("layout/nav-overflow navigation exposes clipped text and preserves explicit help and disabled reasons",function(ctx)
    local lib,p=fixture()
    local list=assert(lib.NewList(p,{navigation=true,select=function()end}))
    local title,detail=string.rep("Buy to Resell ",8),string.rep("18g · 0 hold ",8)
    local row={id=1,title=title,detail=detail,tip="More information"}
    assert(list.Render({row,{id=2,title="Finance",tip="Flip net"},
        {id=3,title="Buy",disabledReason="Busy"}},155,180))
    local b=list.buttons[1]
    ctx.ok(b.title:IsTruncated() and b.info:IsTruncated())
    local ok,tip=list.Focus(1)
    ctx.ok(ok and GameTooltip:IsOwned(b))
    ctx.eq(tip,title.."\n"..detail.."\nMore information")
    row.title,row.detail,row.tip="Buy\nitems","More|ndetails",nil
    assert(list.Invalidate(1))
    ctx.advance(.1)
    ctx.eq(b.title:GetText(),"Buy items")
    ctx.eq(b.info:GetText(),"More details")
    ctx.ok(GameTooltip:IsOwned(b))
    list.Blur()
    ctx.ok(not GameTooltip:IsOwned(b))
    local _,note=list.Focus(2)
    ctx.eq(note,"Flip net")
    list.Blur()
    local allowed,why=list.Focus(3)
    ctx.eq(allowed,nil);ctx.eq(why,"Busy")
    ctx.hover(b)
    ctx.ok(GameTooltip:IsOwned(b))
    assert(list.Render({{id=4,title="Today"}},155,180))
    ctx.ok(not b.tip and not b.info:IsShown() and not GameTooltip:IsOwned(b))
    p:Hide()
end)

ct.test("layout/nav-focus navigation selection, focus, opacity and pooled mouse targets stay independent",function(ctx)
    local lib,p=fixture()
    local rows,calls,chosen={},{},1
    for i=1,40 do rows[i]={id=i,title="Page "..i,detail="Summary "..i} end
    local list=assert(lib.NewList(p,{navigation=true,selected=function()return chosen end,
        select=function(id,row)ctx.eq(row.id,id);chosen=id;calls[#calls+1]=id end}))
    assert(list.Render(rows,172,106))
    ctx.eq(list.scroll:GetWidth(),144)
    local b=list.buttons[1]
    assert(list.SetOpacity(0,1,0,.8))
    ctx.ok(b.mark:IsShown() and b.mark:GetAlpha()==1 and not b.rim)
    ctx.eq(b.fill:GetAlpha(),0)
    ctx.eq(b.info:GetAlpha(),1)
    ctx.eq(list.frame:GetScript("OnKeyDown"),nil)
    assert(list.Focus(1))
    local key=list.frame:GetScript("OnKeyDown")
    assert(list.SetOpacity(0,0,1,1))
    ctx.ok(not b:IsMouseEnabled() and not list.Focus(1))
    ctx.eq(list.frame:GetScript("OnKeyDown"),nil)
    key(list.frame,"ENTER")
    ctx.eq(#calls,0)
    assert(list.SetOpacity())
    assert(list.Focus(1))
    assert(list.Reveal(40))
    key(list.frame,"SPACE")
    ctx.eq(#calls,0)
    ctx.eq(list.Anchor(),39)
    ctx.eq(list.buttons[1],b)
    ctx.ok(not b.mark:IsShown() and b:IsMouseEnabled())
    ctx.eq(b.info:GetText(),"Summary 39")
    ctx.click(b)
    ctx.eq(chosen,39)
    assert(list.Focus(40))
    list.frame:GetScript("OnKeyDown")(list.frame,"ENTER")
    ctx.eq(chosen,40)
    ctx.eq(#calls,2)
    ctx.eq(list.frame:GetScript("OnKeyDown"),nil)
    for offset=51,54 do
        assert(list.Render(rows,172,106,offset))
        ctx.eq(list.Focus(1),nil)
        ctx.eq(b.info:GetText(),"Summary 2")
        ctx.eq(list.Anchor(),2)
        local reordered={rows[3],rows[4],rows[2],rows[5],rows[6]}
        assert(list.Render(reordered,172,106))
        ctx.eq(list.Anchor(),2)
        ctx.eq(b.info:GetText(),"Summary 2")
    end
    p:Hide()
end)

ct.test("layout/nav-options navigation rejects competing layouts and invalid rows before changing the current list",function(ctx)
    local lib,p=fixture()
    ctx.eq(lib.NewList(p,{navigation="true"}),nil)
    ctx.eq(lib.NewList(p,{navigation=true,measure=function()return 50 end}),nil)
    local list=assert(lib.NewList(p,{navigation=true}))
    assert(list.Render({{id=1,title="Today"}},155,160))
    for _,row in ipairs({{id=2,title=""},{id=2,title="Buy",icon=123},{id=2,title="Sell",extra="Other"},
        {id=2,title="Buy",trailing="5g"},{id=2,title="Buy",tip={}},{id=2,title="Sell",detail=false}}) do
        ctx.eq(list.Render({row},155,160),nil)
        ctx.eq(list.Anchor(),1)
    end
    p:Hide()
end)
