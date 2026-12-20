local _,ns=...
local lib=LibStub("LibThatThat-1.0")
local g=ns.gallery

g.pages[8]=function(parent)
    local recipes={"Glimmerleaf Tincture","Silverthorn Tea","Glimmerleaf Oil","Duskstone Dust",
        "Silverthorn Infusion","Winterglass Powder","Cinderbloom Balm","Whisperfin Stew"}
    local s={calls=0,query=""}
    g.stock=s
    local guide=g.label(parent,"Type Glimmerleaf quickly. Pause for 250 ms or press Enter to search.",0,0,280)
    local status=g.label(parent,"",0,92,280)
    local list=g.label(parent,"",0,122,280)
    local function render()
        local found={}
        for _,name in ipairs(recipes) do
            if name:lower():find(s.query:lower(),1,true) then found[#found+1]=name end
        end
        s.matches=#found
        status:SetText(("Apothecary stock    %d / %d    Searches    %d"):format(s.matches,#recipes,s.calls))
        list:SetText(s.matches>0 and table.concat(found,"\n\n") or "No recipes found")
    end
    s.search=assert(lib.NewControl(parent,{kind="search",searchDelay=.25,get=function() return s.query end,
        set=function(value)
            s.query=value
            s.calls=s.calls+1
            render()
        end}))
    g.place(s.search.frame,0,46)
    s.reset=g.button(parent,"Reset count",160,46,114,function()
        s.calls,s.query=0,""
        s.search.Refresh(true)
        render()
        s.search.Focus()
    end)
    render()
    return function(width)
        guide:SetWidth(width)
        status:SetWidth(width)
        list:SetWidth(width)
        s.search.Refresh(width-124)
        g.place(s.reset.frame,width-114,46)
        return 350
    end
end

g.pages[9]=function(parent)
    local j={lines={}}
    g.journal=j
    local fish={"Glassfin trout","Iridescent pearl","Ambergill","Siltfin eel","Waterlogged satchel","Moonfin perch"}
    local guide=g.label(parent,"Moonwake Pier · Scroll up, add a catch, then select text and copy it.",0,0,280)
    local status=g.label(parent,"",0,264,280)
    local function catch()
        local i=#j.lines
        local minutes=(19*60+3*i)%1440
        j.lines[i+1]=("%02d:%02d    %s"):format(math.floor(minutes/60),minutes%60,fish[i%#fish+1])
    end
    for _=1,19 do catch() end
    j.view=assert(lib.NewMultiline(parent,{mode="history",height=200,get=function()return table.concat(j.lines,"\n")end}))
    g.place(j.view.frame,0,48)
    j.add=g.button(parent,"Add catch",0,288,92,function()catch();g.refresh()end)
    j.select=g.button(parent,"Select all",98,288,92,function()j.view.SelectAll()end)
    j.clear=g.button(parent,"Clear",196,288,76,function()j.lines={};g.refresh()end)
    return function(width)
        guide:SetWidth(width)
        j.view.Refresh(width)
        status:SetText(("Fishing journal · %d entries"):format(#j.lines))
        return 330
    end
end

g.pages[11]=function(parent)
    local sample="8 Moonbloom\n3 Étoile dust\n1 Starfall crystal\n5 Silverleaf"
    local m={imports=0}
    g.manifest=m
    local guide=g.label(parent,"Caravan manifest · Paste one quantity and item per line. Limit 192 bytes.",0,0,280)
    local status=g.label(parent,"Practice imports stay in this window.",0,304,280)
    local function validate(raw)
        local total,items=0,{}
        for line in raw:gmatch("[^\r\n]+") do
            local amount,name=line:match("^%s*([1-9]%d?)%s+([%a\128-\255][%a\128-\255 '%-]*)$")
            if not amount then return false,"Use 1–99 and an item name on each line." end
            total=total+tonumber(amount)
            items[#items+1]=name.." × "..amount
        end
        if total==0 then return false,"Add an item first." end
        return true,("%d items · %d / 192 bytes\n%s"):format(total,#raw,table.concat(items,"\n"))
    end
    m.view=assert(lib.NewMultiline(parent,{mode="paste",height=100,maxBytes=192,
        submitTitle="Import list",cancelTitle="Cancel",invalidReason="Check the manifest.",
        limitReason="Over 192 bytes. Shorten the list.",validate=validate,
        commit=function()
            m.imports=m.imports+1
            status:SetText("Practice imports completed    "..m.imports)
        end,
        cancel=function()status:SetText("Draft discarded.")end}))
    g.place(m.view.frame,0,90)
    parent:SetScript("OnHide",function()
        if m.view.Draft()~="" then m.view.Cancel() end
    end)
    m.sample=g.button(parent,"Example",0,48,86,function()m.view.SetDraft(sample)end)
    m.invalid=g.button(parent,"Invalid",92,48,80,function()m.view.SetDraft("8 Moonbloom\n0 Silverleaf")end)
    m.large=g.button(parent,"Oversized",178,48,100,function()m.view.SetDraft(string.rep(sample.."\n",5))end)
    m.view.SetDraft(sample)
    return function(width)
        guide:SetWidth(width)
        status:SetWidth(width)
        local h=m.view.Refresh(width)
        g.place(status,0,100+h)
        return h+136
    end
end
