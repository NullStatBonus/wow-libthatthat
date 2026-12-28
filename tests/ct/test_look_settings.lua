-- One set of names, order, and limits for size and look, in every place that shows them.
local ct=...
local NAMES={"Size","Background color","Background opacity","Text opacity","Icon opacity"}
local function rows(frame)
    local all={}
    local function find(f)
        for _,r in ipairs({f:GetRegions()}) do
            if r:GetObjectType()=="FontString" and r:IsVisible() and (r:GetText() or "")~="" then all[#all+1]={t=r:GetText(),y=r:GetTop(),x=r:GetLeft(),r=r} end
        end
        for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then find(c) end end
    end
    find(frame)
    table.sort(all,function(a,b) if math.abs(a.y-b.y)>2 then return a.y>b.y end return a.x<b.x end)
    return all
end
local function shown(frame,from)
    local want,list={},{}
    for _,n in ipairs(NAMES) do want[n]=true end
    for _,e in ipairs(rows(frame)) do if want[e.t] then list[#list+1]=e.t end end
    return table.concat(list,", ")
end
local function draw(view) view.frame:SetPoint("TOPLEFT");view.frame:Show();view.Refresh(600);return view.frame end
local function named(frame,text) for _,e in ipairs(rows(frame)) do if e.t==text then return e.r:GetParent() end end end

ct.test("look settings/bad input gives a reason",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local function no(o,why) local ok,reason=lib.NewLookSettings(UIParent,nil,o);ctx.eq(ok,nil);ctx.eq(reason,why) end
    ctx.eq(select(2,lib.NewLookSettings()),"parent")
    ctx.eq(select(2,lib.NewLookSettings(UIParent,1)),"reflow")
    no(nil,"options");no({set=print},"get");no({get=print},"set")
    no({get=print,set=print,fields=1},"fields");no({get=print,set=print,sample=true},"sample")
    no({get=print,set=print,minimum={scale=2}},"minimum");no({get=print,set=print,minimum={opacity=.999}},"minimum");no({get=print,set=print,fields={"future"}},"fields")
end)

ct.test("look settings/the theme, the notices, and an addon's own surface show the same rows",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    UIParent:SetSize(1920,1080)
    local look={}
    local themes=assert(lib.NewThemes({id="Look",addon="Look",saved={},look=function() return look end,get=function() end,set=function() return true end}))
    local notices=assert(lib.RegisterNotices("Look",{title="Look",saved={}}))
    local want=table.concat(NAMES,", ")
    local own=assert(lib.NewLookSettings(UIParent,nil,{get=function() end,set=print}))
    ctx.eq(shown(draw(own)),want);own.frame:Hide()
    local theme=assert(themes.NewSettings(UIParent));ctx.eq(shown(draw(theme)),want);theme.frame:Hide()
    local tab=assert(notices.NewSettings(UIParent));ctx.eq(shown(draw(tab)),want);tab.frame:Hide()
    notices.Release()
end)

ct.test("look settings/values, lock, and actions reach the addon",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    UIParent:SetSize(1920,1080)
    local saved,ran,off={scale=1.5},{},nil
    local function run(name) return function() ran[#ran+1]=name end end
    local view=assert(lib.NewLookSettings(UIParent,nil,{
        fields={"locked","scale","opacity"},minimum={opacity=.2},
        get=function(name) return saved[name] end,set=function(name,value) saved[name]=value;return true end,
        disabled=function() return off end,strings={Size="Taille"},
        sample=run("sample"),move=run("move"),resetPosition=run("reset"),defaults=run("defaults")}))
    local f=draw(view)
    ctx.ok(named(f,"Taille") and not named(f,"Text opacity"))
    local boxes={}
    local function find(p) for _,c in ipairs({p:GetChildren()}) do if c:GetObjectType()=="EditBox" then boxes[#boxes+1]=c end;find(c) end end
    find(f)
    ctx.eq(boxes[1]:GetText(),"150")
    local function enter(box,value) box:SetFocus();box:HighlightText();ctx.type(box,value);box:GetScript("OnEnterPressed")(box) end
    enter(boxes[2],"5");ctx.ok((saved.opacity or 1)>=.2,"no value under the minimum")
    enter(boxes[2],"60");ctx.eq(saved.opacity,.6)
    for _,name in ipairs({"Show sample","Move","Reset position","Default look"}) do ctx.click(named(f,name)) end
    ctx.eq(table.concat(ran," "),"sample move reset defaults")
    saved.locked=true;view.Refresh(600)
    named(f,"Move"):Click();named(f,"Reset position"):Click();ctx.eq(#ran,4,"a locked place does not move")
    ctx.click(named(f,"Default look"));ctx.eq(#ran,5)
    off="No";view.Refresh(600);named(f,"Show sample"):Click();named(f,"Default look"):Click();ctx.eq(#ran,5)
end)
