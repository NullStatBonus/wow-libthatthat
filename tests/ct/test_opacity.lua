local ct=...
local function host()
    local p=CreateFrame("Frame",nil,UIParent)
    p:SetSize(360,240)
    p:SetPoint("CENTER")
    return LibStub("LibThatThat-1.0"),p
end

local function alpha(region,expected)
    assert(math.abs(region:GetAlpha()-expected)<1/255)
end

ct.test("progress preserves unknown totals, current value and legacy opacity on reuse",function(ctx)
    local lib,p=host()
    local v=assert(lib.NewProgress(p))
    assert(v.SetOpacity(0,.75,.5))
    assert(v.Render(200,"Scan 1/4",1,4,.4))
    ctx.ok(not v.track:IsShown() and not v.fill:IsShown())
    alpha(v.label,.75)
    assert(v.Update("Scan 3/4",3,4))
    assert(v.SetOpacity(.5,.25,1,0))
    alpha(v.fill,.5);alpha(v.track,.5);alpha(v.label,.25)
    ctx.eq(v.fill:GetWidth(),150)
    ctx.ok(v.fill:IsShown() and v.track:IsShown())
    assert(v.Update("Scan",3,nil))
    assert(v.SetOpacity(1,1,1))
    ctx.ok(not v.track:IsShown() and not v.fill:IsShown())
    assert(v.Update("Scan 0/3",0,3))
    ctx.ok(v.track:IsShown() and not v.fill:IsShown())
    assert(v.SetOpacity())
    alpha(v.track,.4)
    assert(v.SetOpacity(.5,0,1))
    v.Clear()
    ctx.ok(not v.frame:IsShown())
    assert(v.Render(180,"Again",9,3,0))
    alpha(v.fill,.5);alpha(v.label,0)
    ctx.eq(v.fill:GetWidth(),180)
    ctx.eq(v.SetOpacity(2,.5,1),nil)
    alpha(v.fill,.5);alpha(v.label,0)
    assert(v.SetOpacity())
    ctx.ok(not v.track:IsShown() and not v.fill:IsShown())
    alpha(v.label,1)
    p:Hide()
end)

ct.test("summary preserves selection and sparkline while hiding anonymous clicks",function(ctx)
    local lib,p=host()
    local selected,locked,calls="vendor",false,0
    local o={id="vendor",title="Vendors",icon=134400,selected=function()return selected end,
        disabled=function()if locked then return "Locked" end end,
        select=function(id)calls=calls+1;selected=id end}
    local v=assert(lib.NewSummaryCard(p,o))
    local other=assert(lib.NewSummaryCard(p,o))
    local b=v.frame
    local rows={{id=1,values={vendor=1}},{id=2,values={vendor=3}}}
    assert(v.SetOpacity(0,.75,.25))
    assert(v.Render(280,"5g","Net",rows,.5))
    assert(other.Render(280,"5g","Net",rows,.5))
    ctx.ok(not b.fill:IsShown() or b.fill:GetAlpha()==0)
    ctx.ok(b.mark:IsShown() and v.spark.marks[1]:IsShown())
    alpha(b.mark,1);alpha(b.title,.75);alpha(b.icon,.25);alpha(b.info,.75)
    alpha(other.frame.fill,1);alpha(other.frame.title,1);alpha(other.frame.icon,1)
    local amount
    for _,region in ipairs({b:GetRegions()}) do
        if region.GetText and region:GetText()=="5g" then amount=region end
    end
    alpha(amount,.75)
    assert(v.SetOpacity(.5,.75,.25))
    alpha(b.fill,.5)
    b:Click()
    ctx.eq(calls,1)
    assert(v.Render(170,"7g","Change",rows,0))
    ctx.ok(not b.mark:IsShown() and not v.spark.marks[1]:IsShown())
    alpha(b.fill,.32*.5);alpha(amount,.75)
    assert(v.SetOpacity(0,0,1))
    assert(v.Render(280,"8g","Net",rows,.5))
    ctx.ok(not b:IsMouseEnabled())
    b:Click()
    ctx.eq(calls,1)
    locked=true
    assert(v.Render(280,"8g","Net",rows,.5))
    assert(v.SetOpacity())
    b:Click()
    ctx.eq(calls,1)
    ctx.eq(b.reason,"Locked")
    locked=false
    assert(v.Render(280,"8g","Net",rows,.5))
    alpha(b.fill,.32);alpha(b.title,1);alpha(b.icon,1);alpha(amount,1)
    ctx.ok(b:IsMouseEnabled())
    b:Click()
    ctx.eq(calls,2)
    p:Hide()
end)

ct.test("history panel, edge and text opacity stay independent of focus and selection",function(ctx)
    local lib,p=host()
    local legacy=.4
    local v=assert(lib.NewMultiline(p,{mode="history",height=90,get=function()return "Field notes" end,
        textAlpha=function()return legacy end}))
    assert(v.Refresh(300))
    local regions={v.scroll:GetParent():GetRegions()}
    local fill=regions[1]
    alpha(v.edit,.4)
    assert(v.SelectAll())
    v.edit:SetCursorPosition(3)
    assert(v.SetOpacity(0,.75,1,.5))
    ctx.ok(not fill:IsShown())
    for i=2,5 do alpha(regions[i],.5);ctx.ok(regions[i]:IsShown()) end
    legacy=.2
    assert(v.Refresh(240))
    alpha(v.edit,.75)
    ctx.ok(v.edit:HasFocus())
    ctx.eq(v.edit:GetCursorPosition(),3)
    assert(v.SetOpacity(.5,0,1))
    alpha(fill,.5);alpha(v.edit,0)
    ctx.ok(not v.edit:HasFocus() and not v.edit:IsMouseEnabled())
    ctx.eq(v.Focus(),nil)
    assert(v.Refresh(200))
    ctx.eq(v.SelectAll(),nil)
    assert(v.SetOpacity())
    alpha(fill,1);alpha(v.edit,.2)
    ctx.ok(v.edit:IsMouseEnabled())
    assert(v.Focus())
    legacy=0
    assert(v.Refresh(240))
    ctx.ok(not v.edit:HasFocus())
    ctx.eq(v.Focus(),nil)
    assert(v.Refresh(240,"Unavailable"))
    assert(v.SetOpacity(1,1,1))
    ctx.eq(v.Focus(),nil)
    p:Hide()
end)
