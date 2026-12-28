-- Every check box in the settings of an addon changes when the player clicks it, and keeps that after a reload.
local ct=...
for _,name in ipairs({"AttuneEndgame","CheckThat","ClosestVendor","DontDoThat","KeepThat","MissedThat","SellThat"}) do ct.test(name.." keeps every changed setting",function(ctx)
    local P=ctx.ns.player
    local addon=P.addon(name)
    if not addon then return end
    UIParent:SetSize(1920,1080)
    local function boxes(frame,list)
        for _,c in ipairs({frame:GetChildren()}) do if c:IsVisible() then
            if c:GetObjectType()=="CheckButton" and c:IsEnabled() then list[#list+1]=c end
            boxes(c,list)
        end end
        return list
    end
    local function title(f)
        for _=1,3 do
            for _,r in ipairs({f:GetRegions()}) do
                if r:GetObjectType()=="FontString" and r:IsVisible() and (r:GetText() or "")~="" then return r:GetText() end
            end
            f=f:GetParent()
        end
    end
    -- A box is known by its title and its place among the boxes with the same title.
    local function named(window)
        local list,seen={},{}
        for _,c in ipairs(boxes(window,{})) do
            local t=title(c)
            if t then seen[t]=(seen[t] or 0)+1;list[#list+1]={box=c,key=seen[t]>1 and t.." "..seen[t] or t} end
        end
        return list
    end
    local function each(run)
        local window,host,view=P.settings(ctx,addon)
        for _,page in ipairs(host.pages) do
            -- The shared tabs have their own tests, and a change there reaches every addon.
            if page.id~="appearance" and page.id~="notices" and page.id~="profiles" and view.Open(page.id) then
                ctx.advance(.3)
                run(window,page.id)
            end
        end
    end
    local function on(b) return b:GetChecked() and true or false end
    local want,count,bad={},0,{}
    each(function(window,page)
        local tried={}
        for _=1,60 do
            local one
            for _,c in ipairs(named(window)) do
                if not tried[c.key] then one=c;tried[c.key]=true;break end
            end
            if not one then break end
            local before=on(one.box)
            -- Some boxes only show the state of the row around them.
            ctx.click(one.box:IsMouseEnabled() and one.box or one.box:GetParent());ctx.advance(.3)
            P.calm(ctx)
            for _,c in ipairs(named(window)) do if c.key==one.key then
                if on(c.box)==before then bad[#bad+1]=page..": "..c.key.." does not change" else count=count+1 end
            end end
        end
    end)
    -- One setting can change another, also on another page, so look once more before the reload.
    each(function(window,page)
        for _,c in ipairs(named(window)) do want[page.."|"..c.key]=on(c.box) end
    end)
    ctx.ok(count>0,"it has a check box")
    ctx.reload()
    each(function(window,page)
        for _,c in ipairs(named(window)) do
            local key=page.."|"..c.key
            if want[key]~=nil and want[key]~=on(c.box) then bad[#bad+1]=key.." is not saved" end
            want[key]=nil
        end
    end)
    for key in pairs(want) do bad[#bad+1]=key.." is gone after a reload" end
    if #bad>0 then error(#bad.." of "..count.." settings\n"..table.concat(bad,"\n"),0) end
end) end
