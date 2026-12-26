-- Uses the demo as a player does.
local ct=...

local function find(frame,text)
    for _,child in ipairs({frame:GetChildren()}) do
        if child:IsVisible() then
            local label=child:GetObjectType()=="Button" and child:GetText()
            for _,region in ipairs({child:GetRegions()}) do
                if region:GetObjectType()=="FontString" and region:GetText()==text and child:GetObjectType()=="Button" then label=text end
            end
            if label==text then return child end
            local inside=find(child,text)
            if inside then return inside end
        end
    end
end
local function shown(place)
    local out,root={},LibStub("LibThatThat-1.0").notices.root
    for _,row in ipairs(root and root.places[place or "shared"] and root.places[place or "shared"].rows or {}) do
        if row:IsVisible() then out[#out+1]=row.title:GetText() end
    end
    return table.concat(out,", ")
end

ct.test("demo/opens and sends every kind of notice",function(ctx)
    SlashCmdList.LTTNOTICES("")
    local window
    for _,f in ipairs(LibStub("LibThatThat-1.0").windows) do window=f end
    ctx.ok(window and window:IsVisible())
    local function press(text) local b=assert(find(window,text),text); ctx.click(b); ctx.advance(.1) end
    press("High")
    ctx.eq(shown(),"Arcanite Bar x1")
    press("Clear all")
    ctx.eq(shown(),"")
    press("Six at once")
    ctx.eq(shown(),"high 4, normal 1, normal 2")
    press("Four emergencies")
    ctx.eq(shown(),"emergency 7, emergency 8, emergency 9")
    press("Clear all")
    press("Same one again");press("Same one again")
    ctx.eq(shown(),"Copper Ore x12")
    press("Clear all")
    press("Long text")
    press("Clear all")
    for _=1,11 do press("Six at once") end
    press("Clear all")
end)
ct.test("demo/the window stays clear of the notices on a small screen",function(ctx)
    UIParent:SetSize(1024,768)
    SlashCmdList.LTTNOTICES("")
    local windows=LibStub("LibThatThat-1.0").windows
    ctx.ok(windows[#windows]:GetRight()<=(1024-280)/2)
end)
ct.test("demo/the choices for each addon work",function(ctx)
    local a=LTTNoticesDemoDB.LTTDemoLoot
    a.notices={version=1,scopes={default={detached=true,own={point="TOPRIGHT",x=-40,y=-240}}}}
    SlashCmdList.LTTNOTICES("")
    local window=LibStub("LibThatThat-1.0").windows[#LibStub("LibThatThat-1.0").windows]
    ctx.click(assert(find(window,"High")))
    ctx.advance(.1)
    ctx.eq(shown("own:LTTDemoLoot"),"Arcanite Bar x1")
end)
ct.test("demo/the slider and the box change where and how many",function(ctx)
    UIParent:SetSize(1920,1080)
    SlashCmdList.LTTNOTICES("")
    local window=LibStub("LibThatThat-1.0").windows[#LibStub("LibThatThat-1.0").windows]
    local function slider(frame)
        for _,child in ipairs({frame:GetChildren()}) do
            if child:GetObjectType()=="Slider" and child:IsVisible() and select(2,child:GetMinMaxValues())==20 then return child end
            local inside=slider(child)
            if inside then return inside end
        end
    end
    assert(slider(window),"no slider"):SetValue(10,true)
    ctx.click(assert(find(window,"Twenty at once")))
    ctx.advance(.1)
    local _,commas=shown():gsub(",","")
    ctx.eq(commas+1,10)
    ctx.eq(LTTNoticesDemoDB.look.notices.shared.rows,10)
end)
