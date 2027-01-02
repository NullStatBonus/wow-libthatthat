-- #144: readable mode lifts text to a contrast of 4.5. The themes keep their values.
local ct=...
local ids={"hearthforge","frostguard","wildgrove","arcane-spire","tidecaller"}
local groups={"text","heading","muted","info","warning","error","success"}
local function light(c)
    local function linear(v) return v<=.04045 and v/12.92 or ((v+.055)/1.055)^2.4 end
    return .2126*linear(c[1])+.7152*linear(c[2])+.0722*linear(c[3])
end
local function contrast(a,b)
    local x,y=light(a),light(b)
    return (math.max(x,y)+.05)/(math.min(x,y)+.05)
end
local function theme(lib,id,readable)
    return assert(lib.NewThemes({readable=readable,get=function() return id end,set=function() end}))
end

ct.test("readable colors/every text color of every theme on a window and a row",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local lifted=0
    for _,id in ipairs(ids) do
        local style=theme(lib,id).Style()
        for _,ground in ipairs({"surface","row"}) do
            for _,group in ipairs(groups) do
                local before={unpack(style[group])}
                local c={lib.ReadableColor(style[group],style[ground])}
                local place=id.." "..group.." on "..ground
                ctx.ok(contrast(c,style[ground])>=4.5,place.." "..contrast(c,style[ground]))
                if contrast(before,style[ground])>=4.5 then
                    for i=1,3 do ctx.eq(c[i],before[i],place.." changed") end
                else
                    lifted=lifted+1
                    ctx.ok(contrast(c,style[ground])<4.8,place.." is lifted too far")
                end
                for i=1,3 do ctx.eq(style[group][i],before[i],"the theme changed") end
            end
        end
    end
    ctx.ok(lifted>=10,"only "..lifted.." colors needed it")
    -- Dark text on a light window goes the other way.
    local c={lib.ReadableColor({.6,.6,.6},{1,1,1})}
    ctx.ok(c[1]<.6 and contrast(c,{1,1,1})>=4.5)
    ctx.eq(select(2,lib.ReadableColor({1,2,3},{0,0,0})),"color");ctx.eq(select(2,lib.ReadableColor({1,1,1})),"background")
end)

-- Every text that LTT draws from a theme color in one window: its color and its group.
local function page(lib,style)
    local parts
    local win=assert(lib.NewWindow({title="Page",width=600,height=500,style=style,status=function() return "Ready" end,
        render=function(body,w)
            if not parts then
                parts={lib.NewForm(body,{{heading="Look"},{title="Name",help="Help",get=function() return "" end,set=function() end}}),
                    lib.NewAbout(body,w,{{major="LibThatThat-1.0",minor=select(2,LibStub("LibThatThat-1.0"))},{major="LibStub",minor=1}},{libraries="Versions",embedded="Embedded",
                        active="Active",missing="Missing",older="Older",newer="Newer",matching="Matching",heading="About",purpose="A test.",
                        gettingStarted="Start",guide="Type a command.",libraryHelp="Versions.",library="Library",status="Status"}),
                    lib.NewCommandList(body,{{"/x <item>","Do it"}})}
            end
            for _,v in ipairs(parts) do assert(v.Refresh(w)) end            return 300
        end}))
    win.Open();win.Refresh()
    local found,list={},{}
    local function add(region,group,role)
        local root=region
        while root and root~=win.frame do root=root:GetParent() end
        if root and region.SetFormattedText and group and group~="icon" then
            list[#list+1]={group,role,{region:GetTextColor()}}
            found[group]=true
        end
    end
    for region,m in pairs(lib.styleMarks) do add(region,m.group,m.role) end
    -- The other text takes the color of its game font.
    local fonts={GameFontNormal="heading",GameFontNormalLarge="heading",GameFontNormalSmall="heading",GameFontHighlight="text",GameFontHighlightSmall="muted"}
    for region,d in pairs(lib.styleFonts) do
        if not lib.styleMarks[region] then add(region,fonts[d.font],d.font) end
    end
    win.Close()
    return list,found
end

ct.test("readable colors/the text that LTT draws follows the option",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    for _,id in ipairs(ids) do
        local style=theme(lib,id).Style()
        local list,found=page(lib,theme(lib,id,true).Style())
        for _,group in ipairs({"text","heading","muted","error","warning","success"}) do ctx.ok(found[group],"no "..group.." text") end
        for _,t in ipairs(list) do
            for _,ground in ipairs({"surface","row"}) do
                ctx.ok(contrast(t[3],style[ground])>=4.5,id.." "..t[2].." on "..ground.." "..contrast(t[3],style[ground]))
            end
        end
        -- Without the option the theme color stays as it is.
        for _,t in ipairs((page(lib,theme(lib,id).Style()))) do
            if style[t[1]] and t[1]~="selection" then
                for i=1,3 do ctx.ok(math.abs(t[3][i]-style[t[1]][i])<.004,id.." "..t[2].." changed") end
            end
        end
    end
end)

ct.test("readable colors/the option follows a live theme and a style table",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local saved
    local themes=assert(lib.NewThemes({readable=true,get=function() return saved end,set=function(id) saved=id end}))
    ctx.eq(next(themes.Style()),nil,"LTT Classic is readable already")
    local win=assert(lib.NewWindow({title="Live",style=themes.Style(),render=function() return 10 end}))
    local row=assert(lib.NewFieldRow(win.body,{title="Name",get=function() return "" end,set=function() end}))
    win.Open()
    themes.Select("frostguard");ctx.advance(1)
    local style=themes.Style()
    ctx.ok(contrast({row.error:GetTextColor()},style.row)>=4.5)
    ctx.ok(contrast(style.error,style.row)<4.5,"the theme values changed")
    themes.Select("classic");ctx.advance(1)
    ctx.ok(math.abs(select(2,row.error:GetTextColor())-.58)<.01)
    win.Close()
    local plain={readable=true}
    for group,c in pairs(theme(lib,"frostguard").Style()) do plain[group]=c end
    local f=CreateFrame("Frame",nil,UIParent)
    assert(lib.SetStyle(f,plain))
    row=assert(lib.NewFieldRow(f,{title="Name",get=function() return "" end,set=function() end}))
    ctx.ok(contrast({row.error:GetTextColor()},plain.row)>=4.5)
end)

ct.test("readable colors/a label without a theme color reads on a light background",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local ground={.9,.85,.7}
    local function labels(style)
        local win=assert(lib.NewWindow({title="Light",style=style,render=function() return 10 end}))
        local row=assert(lib.NewFieldRow(win.body,{title="Name",help="Help",get=function() return "" end,set=function() end}))
        win.Open();row.Layout(300)
        local found={}
        for region,d in pairs(lib.styleFonts) do
            local root=region
            while root and root~=win.frame do root=root:GetParent() end
            if root and region.SetFormattedText and not lib.styleMarks[region] and d.font:find("GameFont") then
                found[#found+1]={region,{region:GetTextColor()},d.own}
            end
        end
        ctx.ok(#found>=2,"only "..#found.." labels")
        return found,win
    end
    local id,look="classic",{color=ground}
    local themes=assert(lib.NewThemes({readable=true,look=function() return look end,get=function() return id end,set=function(v) id=v end}))
    for _,style in ipairs({themes.Style(),{surface=ground,readable=true}}) do
        local found,win=labels(style)
        for _,t in ipairs(found) do ctx.ok(contrast(t[2],ground)>=4.5,(t[1]:GetText() or "").." "..contrast(t[2],ground)) end
        if style~=nil and look.color then
            -- The dark color comes back with a dark theme or the default look.
            if themes.Style().surface and lib.styles[win.frame] and lib.styleThemes[lib.styles[win.frame]] then
                look.color=nil;themes.Refresh();ctx.advance(1)
                for _,t in ipairs(found) do for i=1,3 do ctx.ok(math.abs(select(i,t[1]:GetTextColor())-t[3][i])<.004,"the font color did not come back") end end
                look.color=ground;themes.Refresh();ctx.advance(1)
                for _,t in ipairs(found) do ctx.ok(contrast({t[1]:GetTextColor()},ground)>=4.5,"light again") end
            end
        end
        win.Close()
    end
    -- Without the option, and on a dark background, a label keeps the color of its font.
    for _,style in ipairs({{surface=ground},{surface={.02,.02,.02},readable=true}}) do
        local found,win=labels(style)
        for _,t in ipairs(found) do
            if style.surface==ground or contrast(t[3],style.surface)>=4.5 then
                for i=1,3 do ctx.ok(math.abs(t[2][i]-t[3][i])<.004,"a label changed") end
            end
        end
        win.Close()
    end
end)
