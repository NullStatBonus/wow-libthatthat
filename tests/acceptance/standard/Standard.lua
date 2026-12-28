-- Compare what an addon asks the library to show with docs/SETTINGS-STANDARD.md.
-- Record.lua keeps every page, form and control. This file reads them, so it does not depend on colors or positions.
local _,ns=...
local ORDER={"Show at once","Stack direction","Size","Background color","Background opacity","Text opacity","Icon opacity","Lock position"}
local PLACE={}
for i,name in ipairs(ORDER) do PLACE[name]=i end
local LOOK_OLD={Scale=true,Background=true,Text=true,["Text and icon opacity"]=true}
local BUTTON_OLD={["Preview"]=true,["Show a sample"]=true,["Move preview"]=true,["Move on screen"]=true}
local LAST={["Move"]=1,["Reset position"]=2,["Default look"]=3}
local LOOK_BUTTON={["Show sample"]=true,["Move"]=true,["Reset position"]=true,["Default look"]=true,["Use the look of all notices"]=true}
local UNIT={["%"]=true,s=true,sec=true,seconds=true,min=true,minutes=true,h=true,hours=true,days=true,px=true,pixels=true,percent=true}
local YES={On=true,Off=true,Yes=true,No=true,Enabled=true,Disabled=true}
local LEFT,WIDE=206,600
local GROUPS={Setup=1,Integrations=2,Display=3,Addon=4}
local STATES={Available=true,["Not installed"]=true,["Turned off"]=true}

local function plain(t)
    t=tostring(t or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|T.-|t",""):gsub("|n"," ")
    return (t:gsub("^%s+",""):gsub("%s+$",""))
end
local function value(v,...) if type(v)=="function" then return v(...) end return v end
local function letters(t) return select(2,t:gsub("[^\128-\191]","")) end
-- How many sentences are in a text? Short forms such as "e.g." do not end one.
local function sentences(t)
    t=t:gsub("etc%.%s+(%l)","etc %1"):gsub("[Ee]%.g%.","eg"):gsub("[Ii]%.e%.","ie"):gsub("vs%.","vs"):gsub("(%d)%.(%d)","%1%2"):gsub("%.%.%.","")
    local n=0
    for _ in (t.." "):gmatch("[%.!%?]+[%s%)\"']") do n=n+1 end
    return math.max(n,1),t:find("[%.!%?][%)\"']?$")~=nil
end
ns.sentences=sentences

local function inside(f,top)
    while f do
        if f==top then return true end
        f=f:GetParent()
    end
end
local function walk(f,run)
    for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then run(c);walk(c,run) end end
end
local function ownTexts(f)
    local list={}
    local function add(x)
        for _,r in ipairs({x:GetRegions()}) do
            if r:GetObjectType()=="FontString" and r:IsVisible() and plain(r:GetText())~="" then list[#list+1]=plain(r:GetText()) end
        end
    end
    if f.GetRegions then add(f);walk(f,add) end
    return list
end

-- One list of everything on the page, in order, also the rows that are hidden now.
local function read(window)
    local record,forms=LTTRecord,{}
    for _,x in ipairs(record.forms) do if inside(x.view.frame,window) then forms[#forms+1]=x end end
    local nested,top={},{}
    for _,x in ipairs(forms) do
        local holder,row
        for _,y in ipairs(forms) do if y~=x and inside(x.view.frame,y.view.frame) then
            for i,r in ipairs(y.view.rows) do
                if r.frame.GetChildren and inside(x.view.frame,r.frame) and (not holder or inside(y.view.frame,holder.view.frame)) then holder,row=y,i end
            end
        end end
        if holder then
            x.nested=true
            nested[holder]=nested[holder] or {}
            nested[holder][row]=nested[holder][row] or {}
            table.insert(nested[holder][row],x)
        elseif x.view.frame:IsVisible() then top[#top+1]=x end
    end
    local list={}
    local function add(e) list[#list+1]=e end
    local function flatten(x,hidden,depth)
        for i,item in ipairs(x.items) do
            local row=x.view.rows[i]
            local away=hidden or item.visible~=nil and not item.visible() or false
            local function own(o,bare,off)
                add({bare=bare,kind=o.kind or "text field",title=plain(value(o.title)),help=o.help and plain(value(o.help)) or nil,o=o,form=x,hidden=away or off or false,row=row,depth=depth})
            end
            if item.heading then add({kind="heading",title=plain(item.heading),rule=item.rule,form=x,hidden=away,depth=depth})
            elseif item.description then add({kind="text",title=plain(item.description),form=x,hidden=away,depth=depth})
            elseif item.actions then
                for _,a in ipairs(item.actions) do add({kind="button",title=plain(a.title),form=x,row=row,hidden=away,depth=depth}) end
            elseif item.create then
                local inner=nested[x] and nested[x][i] or {}
                for _,y in ipairs(inner) do flatten(y,away or not y.view.frame:IsVisible(),depth+1) end
                -- Controls that the row makes itself, also those that it hides.
                local mine={}
                local function free(f)
                    for _,y in ipairs(inner) do if inside(f,y.view.frame) then return false end end
                    for _,m in ipairs(mine) do if f~=m and inside(f,m) then return false end end
                    return inside(f,row.frame)
                end
                for n,kept in ipairs({record.fields,record.controls}) do for _,c in ipairs(kept) do
                    local f=c.view.frame
                    if f and type(c.options)=="table" and free(f) then mine[#mine+1]=f;own(c.options,n==2,not f:IsVisible()) end
                end end
                for _,y in ipairs(inner) do y.rowFrame=row.frame end
                if #inner==0 then
                    add({kind="own",title="",texts=ownTexts(row.frame),form=x,row=row,hidden=away,depth=depth,ltt=record.parts[row.frame]~=nil or row.buttons~=nil})
                end
            else own(item) end
        end
    end
    for _,x in ipairs(top) do flatten(x,false,0) end
    return list,top
end

local function seenIn(list,window)
    for _,x in ipairs(list) do if x.view.frame and x.view.frame:IsVisible() and inside(x.view.frame,window) then return x end end
end
local function whole(n) return math.floor(n+.5) end

-- Names, limits and order.
local function words(addon,window,where,list,bad)
    local ltt=where=="Appearance > Theme" or where=="Appearance > Notices"
    -- A look block can only have the names of the standard. LTT takes translations from the addon, so check what it shows.
    for _,e in ipairs(list) do
        local block=e.form.look
        if block==nil then
            block=false
            for _,l in ipairs(LTTRecord.looks) do if inside(e.form.view.frame,l.view.frame) then block=true end end
            if ltt and e.form.nested then for _,item in ipairs(e.form.items) do if item.kind=="range" then block=true end end end
            e.form.look=block
        end
        if block then
            if e.kind=="button" and not LOOK_BUTTON[e.title] then bad(where,"a look block has the button \""..e.title.."\"")
            elseif e.o and not PLACE[e.title] then bad(where,"a look block has the row \""..e.title.."\"") end
        elseif e.o and PLACE[e.title] and not where:find("^Appearance > ") and not addon.looks[where] then
            bad(where,"has the look row \""..e.title.."\" outside a look block")
        end
    end
    local look
    for i,e in ipairs(list) do
        local t,o=e.title,e.o
        if (e.kind=="heading" or e.kind=="text") and t=="" and not e.hidden then bad(where,"an empty "..e.kind) end
        if e.kind=="heading" then
            if e.rule~=nil then bad(where,"heading \""..t.."\" sets its own line") end
        elseif e.kind=="text" then
            local before=list[i-1]
            if before and before.kind=="heading" and sentences(t)>2 then bad(where,"a text of "..sentences(t).." sentences: "..t:sub(1,50)) end
        elseif e.kind=="button" then
            if BUTTON_OLD[t] then bad(where,"old button name \""..t.."\"") end
        elseif o then
            local number=o.kind=="range" or o.kind=="number"
            if e.help and e.help~="" and sentences(e.help)>1 then bad(where,"help of \""..t.."\" has "..sentences(e.help).." sentences") end
            if o.look=="switch" or o.kind=="switch" then bad(where,"\""..t.."\" is a switch, not a check box") end
            if o.kind=="range" and not o.exact then bad(where,"slider \""..t.."\" has no number box") end
            if number and (t:find("%%$") or t:find("%([%a%%]+%)$") and UNIT[t:match("%(([%a%%]+)%)$"):lower()] or t:find(" in seconds$") or t:find(" in percent$")) then bad(where,"\""..t.."\" has its unit in the title") end
            local choices=o.choices and value(o.choices)
            if type(choices)=="table" and #choices==2 and YES[plain(choices[1].title)] and YES[plain(choices[2].title)] then bad(where,"\""..t.."\" is an on and off choice, not a check box") end
            if t:lower():find("minimap") and (t~="Show the minimap button" or where~="Home" or not addon.minimap) then bad(where,"\""..t.."\" belongs on Home as \"Show the minimap button\"") end
            if PLACE[t] then
                if not look or look.form~=e.form then look={form=e.form,last=0} end
                if not e.hidden then
                    if PLACE[t]<=look.last then bad(where,t.." is out of order") end
                    look.last=PLACE[t]
                end
                if t=="Stack direction" then
                    local names={}
                    for _,c in ipairs(value(o.choices) or {}) do names[#names+1]=plain(c.title) end
                    if table.concat(names,", ")~="By position, Up, Down" then bad(where,"Stack direction has the choices "..table.concat(names,", ")) end
                end
                local kind=t=="Stack direction" and "choice" or t=="Background color" and "color" or t=="Lock position" and "check" or "range"
                if o.kind~=kind and not (kind=="choice" and (o.kind==nil or o.kind=="dropdown")) then bad(where,t.." is a "..tostring(o.kind)) end
                if kind=="range" then
                    local low,high,step=0,100,5
                    if t=="Show at once" then low,high,step=1,20,1
                    elseif t=="Size" then low,high=25,250
                    elseif t=="Text opacity" and where=="Appearance > Theme" then low=20 end
                    local a,b,c=value(o.min),value(o.max),value(o.step)
                    if a~=low or b~=high or c~=step then bad(where,("%s goes from %s to %s in steps of %s"):format(t,tostring(a),tostring(b),tostring(c))) end
                    if t~="Show at once" and value(o.unit)~="%" then bad(where,t.." has no unit %") end
                end
            elseif LOOK_OLD[t] and where:find("^Appearance") then bad(where,"old name \""..t.."\"") end
        end
        -- "Toast" is the name of one style. The message itself is a notice.
        local spoken={t,e.help or "",unpack(e.texts or {})}
        for _,c in ipairs(o and type(value(o.choices))=="table" and value(o.choices) or {}) do spoken[#spoken+1]=plain(value(c.title)) end
        for _,text in ipairs(e.kind=="own" and e.texts or {}) do if BUTTON_OLD[text] then bad(where,"old button name \""..text.."\"") end end
        for _,text in ipairs(where=="About > CLI" and {} or spoken) do
            if (text~="Toast" or text==t and o) and text~="Battle.net toast" and not text:find("%)%s+Toast$") and (text:find("%f[%a][Tt]oasts?%f[%A]") or text:find("%f[%a][Pp]op%-up notices?%f[%A]")) then bad(where,"says toast and not notice: "..text:sub(1,50)) end
        end
    end
    -- Show sample, the rows, then Move, Reset position and Default look, each time.
    local function rest(i,find)
        for j=i+1,#list do
            local x=list[j]
            if x.kind=="heading" or x.kind=="button" and x.title=="Show sample" and find~="Show sample" then return end
            if not x.hidden and (find==x.title or find=="look" and (x.o and PLACE[x.title] or x.kind=="button" and LAST[x.title])) then return j end
        end
    end
    local below,last=false,0
    for i,e in ipairs(list) do
        if e.kind=="heading" then below,last=false,0
        elseif not e.hidden then
            if e.kind=="button" and e.title=="Show sample" then
                if below and not rest(i,"look") then bad(where,"Show sample is below the settings") end
                last=0
            elseif e.kind=="button" and LAST[e.title] then
                if LAST[e.title]<last then bad(where,e.title.." is at the wrong place in the buttons") end
                last,below=LAST[e.title],true
            elseif e.o and PLACE[e.title] then
                if last>0 then bad(where,e.title.." is below the buttons") end
                below=true
            elseif e.o and e.title=="Example" then
                local after=list[i+1]
                while after and after.hidden do i=i+1;after=list[i+1] end
                if not after or after.title~="Show sample" then bad(where,"Example is not directly above Show sample") end
            end
        end
    end
end

-- Positions, widths and heights of everything that shows.
local function places(addon,window,where,list,top,bad)
    local ltt=where=="Appearance > Theme" or where=="Appearance > Notices"
    local summary=where=="About > About"
    local function left(f) return whole(f:GetLeft()-window:GetLeft()) end
    if #top~=1 then bad(where,#top.." separate forms") end
    for _,x in ipairs(top) do
        local f=x.view.frame
        if left(f)~=LEFT then bad(where,"rows start at "..left(f).." and not at "..LEFT) end
        if math.abs(f:GetWidth()-WIDE)>.5 then bad(where,"rows are "..whole(f:GetWidth()).." wide and not "..WIDE) end
        local down,want=whole(window:GetTop()-f:GetTop()),LTTRecord.strip and 160 or 124
        if math.abs(down-want)>1 then bad(where,"the first row is at "..down.." and not at "..want) end
    end
    if summary then return end
    local function layout(x) return x.options and (x.options.headings~="rule" or x.options.actions~="flow") end
    for _,e in ipairs(list) do if layout(e.form) then bad(where,"a form with its own layout") break end end
    local function status(f) for _,s in ipairs(LTTRecord.statuses) do if inside(s.view.frame,f) then return true end end end
    for _,x in ipairs(LTTRecord.forms) do local f=x.view.frame
        if f:IsVisible() and inside(f,window) then
            if x.nested then
                local from=x.look and LEFT+12 or LEFT
                if left(f)~=LEFT and left(f)~=from then bad(where,"rows inside a row start at "..left(f).." and not at "..from) end
                if math.abs(left(f)+f:GetWidth()-(left(f)==LEFT and LEFT+WIDE or LEFT+WIDE-12))>1 and math.abs(left(f)+f:GetWidth()-(LEFT+WIDE))>1 then
                    bad(where,"rows inside a row end at "..whole(left(f)+f:GetWidth()).." and not at "..(LEFT+WIDE))
                end
            end
            local before
            for i,row in ipairs(x.view.rows) do local r,item=row.frame,x.items[i]
                if r:IsVisible() and r:GetHeight()>1 then
                    local name=plain(value(item.heading or item.title or item.description or "own row")):sub(1,30)
                    if before and math.abs(before:GetTop()-r:GetTop())>1 then
                        local gap=before:GetBottom()-r:GetTop()
                        local want=item.heading and 24 or 8
                        if math.abs(gap-want)>1 then bad(where,("gap of %d and not %d above \"%s\""):format(whole(gap),want,name)) end
                    end
                    -- Buttons can share one line. The next line starts below the lowest of them.
                    if not before or math.abs(before:GetTop()-r:GetTop())>1 or r:GetBottom()<before:GetBottom() then before=r end
                    if r.GetChildren then
                        local low,right,high
                        -- A part of the library inside an own row counts as one box.
                        local part=row.buttons~=nil or LTTRecord.parts[r]~=nil
                        local function deep(y)
                            local tall=y:GetHeight() or 0
                            if y.GetStringHeight then tall=math.max(tall,y:GetStringHeight()) end
                            if y:IsVisible() and y:GetTop() and tall>1 then
                                low=math.min(low or y:GetTop()-tall,y:GetTop()-tall);right=math.max(right or y:GetRight(),y:GetRight());high=math.max(high or y:GetTop(),y:GetTop())
                            end
                        end
                        local function parts(y)
                            for _,z in ipairs({y:GetRegions()}) do if z:GetObjectType()~="FontString" or plain(z:GetText())~="" then deep(z) end end
                        end
                        parts(r);walk(r,function(y) if y:GetObjectType()~="Frame" then deep(y) elseif LTTRecord.parts[y] then deep(y) end;parts(y) end)
                        if low and r:GetBottom()-low>2 then bad(where,("\"%s\" is %d shorter than what it shows"):format(name,whole(r:GetBottom()-low))) end
                        if right and right-window:GetLeft()>LEFT+WIDE+1 then bad(where,("\"%s\" ends at %d, past %d"):format(name,whole(right-window:GetLeft()),LEFT+WIDE)) end
                        if item.create and not ltt then
                            if not low then bad(where,"an empty row")
                            elseif not part then
                                if low-r:GetBottom()>4 then bad(where,("an own row is %d higher than what it shows"):format(whole(low-r:GetBottom()))) end
                                if r:GetTop()-high>4 then bad(where,("an own row starts %d above what it shows"):format(whole(r:GetTop()-high))) end
                            end
                        end
                    end
                end
            end
        end
    end
    -- Forms that share one row have the same gaps as rows.
    local shared={}
    for _,x in ipairs(LTTRecord.forms) do local f=x.view.frame
        if x.rowFrame and f:IsVisible() and inside(f,window) and f:GetHeight()>1 then
            shared[x.rowFrame]=shared[x.rowFrame] or {}
            table.insert(shared[x.rowFrame],x)
        end
    end
    for _,group in pairs(shared) do
        table.sort(group,function(a,b) return a.view.frame:GetTop()>b.view.frame:GetTop() end)
        for i=2,#group do
            local gap=group[i-1].view.frame:GetBottom()-group[i].view.frame:GetTop()
            local first
            for n,item in ipairs(group[i].items) do if not first and group[i].view.rows[n].frame:IsVisible() then first=item end end
            local want=first and first.heading and 24 or 8
            if math.abs(gap-want)>1 then bad(where,("gap of %d and not %d between forms in one row"):format(whole(gap),want)) end
        end
    end
    -- What the addon draws itself starts at the same edge, also inside another frame.
    for _,e in ipairs(list) do if e.kind=="own" and not e.hidden and not e.ltt and not status(e.row.frame) and e.row.frame.GetChildren and e.row.frame:IsVisible() then
        local edge
        local function mark(y) if y:IsVisible() and y:GetLeft() and y:GetWidth()>0 then edge=math.min(edge or y:GetLeft(),y:GetLeft()) end end
        local function parts(y) for _,z in ipairs({y:GetRegions()}) do if z:GetObjectType()~="FontString" or plain(z:GetText())~="" then mark(z) end end end
        parts(e.row.frame);walk(e.row.frame,function(y) if y:GetObjectType()~="Frame" then mark(y) end;parts(y) end)
        local off=edge and whole(edge-e.row.frame:GetLeft()) or 0
        if off~=0 then bad(where,("own row \"%s\" starts %d from the edge"):format((e.texts[1] or ""):sub(1,30),off)) end
    end end
end

-- Find something that shows now.
-- A control without a visible label does not count. section: stop at the next heading.
local function has(list,kind,title,after,section)
    for i=(after or 0)+1,#list do local e=list[i]
        if section and e.kind=="heading" then return end
        if not e.hidden and not e.bare and e.kind==kind and e.title==title then return i end
    end
end
-- The parts that a look block shows now.
local function shows(list,titles)
    for _,t in ipairs(titles) do
        local there
        for _,e in ipairs(list) do if e.title==t and not e.hidden and (e.form.look or t=="Show sample") then there=true end end
        if not there then return t end
    end
end
local function says(list,text)
    for i,e in ipairs(list) do if not e.hidden then
        if e.title==text then return i end
        for _,t in ipairs(e.texts or {}) do if t==text then return i end end
    end end
end

-- An addon can have other pages on Classic Era.
function ns.forClient(addon)
    if not addon.era or select(4,GetBuildInfo())>=16000 then return addon end
    local era={}
    for k,x in pairs(addon) do era[k]=x end
    for k,x in pairs(addon.era) do era[k]=x end
    return era
end

-- The same picture can be written with either slash and without its extension.
local function art(icon) return tostring(icon):lower():gsub("/","\\"):gsub("%.%a+$","") end

ns.art=art

-- Check one addon. bad(where,why) gets each difference.
function ns.standard(ctx,addon,bad)
    addon=ns.forClient(addon)
    -- Each accepted difference has a reason in addons.json.
    for _,name in ipairs({"custom","enable","looks","plain"}) do addon[name]=addon[name] or {} end
    local found
    for _,x in ipairs(LTTRecord.windows) do if x.host.title==addon.title and x.view.frame and x.view.frame:IsVisible() then found=x end end
    if not found then return bad("Settings","no settings window") end
    local v,host,window=found.view,found.host,found.view.frame
    local wide,high=whole(window:GetWidth()),whole(window:GetHeight())
    if host.width or host.height or wide~=940 or high~=620 then bad("Window","is "..wide.." x "..high.." or sets its own size") end
    local layout=host.formLayout or {}
    if layout.headings~="rule" or layout.actions~="flow" or layout.maxWidth~=600 then bad("Window","has another formLayout") end
    if not host.icon then bad("Window","has no icon") end

    -- The sidebar and the title, as the player sees them.
    local function tabsOf(title) for _,p in ipairs(addon.pages) do if p.title==title then return p.tabs or {} end end end
    local shown,above={},{}
    local function deep(f)
        for _,r in ipairs({f:GetRegions()}) do if r:GetObjectType()=="FontString" and r:IsVisible() and plain(r:GetText())~="" and r:GetLeft() and r:GetLeft()-window:GetLeft()<LEFT-6 then
            local down=window:GetTop()-r:GetTop()
            local to=down<60 and above or shown
            to[#to+1]={down,(plain(r:GetText()):gsub("^>%s*",""))}
        end end
        for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then deep(c) end end
    end
    deep(window)
    local function join(rows) table.sort(rows,function(a,b) return a[1]<b[1] end);local t={};for i,r in ipairs(rows) do t[i]=r[2] end return table.concat(t,", ") end
    local wanted,group={},nil
    local byTitle,linked={},{}
    for _,p in ipairs(host.pages) do byTitle[p.title]=p end
    for _,p in ipairs(addon.pages) do
        local want=(p.title=="Advanced" or p.title=="Profiles" or p.title=="About") and "Addon" or p.title=="Appearance" and "Display" or p.integration and "Integrations" or "Setup"
        local id=({Home="home",Appearance="appearance",Advanced="advanced",Profiles="profiles",About="about"})[p.title]
        if id and byTitle[p.title] and byTitle[p.title].id~=id then bad(p.title,"has the id "..byTitle[p.title].id.." and not "..id) end
        if p.integration then linked[p.title]=true end
        if want~=group then
            if group and GROUPS[want]<=GROUPS[group] then bad("Window","addons.json has the group "..want.." out of order") end
            wanted[#wanted+1]=want;group=want
        end
        wanted[#wanted+1]=p.title
    end
    wanted=table.concat(wanted,", ")
    if join(shown)~=wanted then bad("Window","has the sidebar "..join(shown).." and not "..wanted) end
    local profile=tabsOf("Profiles") and true
    local first=join(above)
    if profile and not first:find(", Profile: %S") then bad("Window","does not show the profile") end

    -- What every addon must have, also when addons.json is wrong.
    if addon.pages[1].title~="Home" then bad("Window","does not start with the Home page") end
    local look=tabsOf("Appearance")
    if not look then bad("Window","has no Appearance page")
    else
        if look[1]~="Theme" then bad("Appearance","does not start with Theme") end
        if (look[2]=="Notices")~=(addon.notices~=false) then bad("Appearance","needs Notices as its second tab, or a reason why not") end
        for i,t in ipairs(look) do if t=="Sound" and i~=#look then bad("Appearance","Sound is not the last tab") end end
        if addon.sound and look[#look]~="Sound" then bad("Appearance","has no Sound tab") end
    end
    if table.concat(tabsOf("About") or {},", ")~="About, CLI" then bad("About","needs the tabs About and CLI") end
    local advanced=tabsOf("Advanced")
    if not advanced then bad("Window","has no Advanced page")
    elseif #advanced>0 and advanced[#advanced]~="Debug" then bad("Advanced","Debug is not the last tab") end
    local notices=LTTRecord.notices[addon.name]
    if (notices~=nil)~=(addon.notices~=false) then bad("Window",notices and "sends notices, but addons.json says that it does not" or "does not send shared notices") end
    if notices and not notices.options.icon then bad("Window","registers its notices without its icon")
    elseif notices and art(notices.options.icon)~=art(host.icon) then bad("Window","registers its notices with another icon") end

    local function visit(p,tab)
        local where=p.title..(tab and " > "..plain(tab.title) or "")
        if v.status then return bad(where,"could not load") end
        if tab and LTTRecord.tab~=tab.id then return bad(where,"does not open") end
        local list,top=read(window)
        local appearance=p.id=="appearance" and tab and plain(tab.title)
        -- A page shows something.
        local texts=0
        local function count(f)
            for _,r in ipairs({f:GetRegions()}) do if r:GetObjectType()=="FontString" and r:IsVisible() and plain(r:GetText())~="" and r:GetLeft() and r:GetLeft()-window:GetLeft()>=LEFT and window:GetTop()-r:GetTop()>=(LTTRecord.strip and 150 or 114) then texts=texts+1 end end
            for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then count(c) end end
        end
        count(window)
        if texts<(p.id=="profiles" and 6 or 1) then bad(where,"shows nothing") end
        if #top==0 and not addon.custom[where] and p.id~="profiles" then bad(where,"is not built with LTT forms") end
        local help=p.help and plain(p.help)
        for _,t in ipairs({p.title,help or "",tab and plain(tab.title) or ""}) do if t:find("%f[%a][Tt]oasts?%f[%A]") then bad(where,"says toast and not notice: "..t:sub(1,50)) end end
        for _,e in ipairs(list) do
            if e.title==p.title and (e.kind=="heading" or e.kind=="text") and (p.id~="about" or tab==nil) then bad(where,"repeats the page title") end
            local again=help and (e.title==help or e.help==help)
            for _,t in ipairs(e.texts or {}) do if t==help or t==p.title and p.id~="about" then again=true end end
            if again then bad(where,"repeats the page line or title") end
        end
        if #top>0 then
            words(addon,window,where,list,bad)
            if not addon.custom[where] and p.id~="profiles" then places(addon,window,where,list,top,bad) end
        end
        -- Both notice styles always have the same help.
        for _,e in ipairs(list) do for i,t in ipairs(e.texts or {}) do
            local style=t:match("%)%s+(%a+)$")
            local want=style=="Toast" and "A small notice in a group." or style=="Warning" and "A large message in the center."
            if want and e.texts[i+1]~=want then bad(where,"style "..style.." has other help") end
        end end
        local picker=seenIn(LTTRecord.sounds,window)
        if appearance=="Sound" then
            if not picker then bad(where,"has no sound picker")
            else for _,t in ipairs({"Sound cue","Volume channel","Play"}) do
                local there
                for _,x in ipairs(ownTexts(picker.view.frame)) do if x==t then there=true end end
                if not there then bad(where,"has no \""..t.."\"") end
            end end
        else
            if picker then bad(where,"has sound settings") end
            for _,e in ipairs(list) do if e.o and e.title:lower():find("%f[%a]sounds?%f[%A]") then bad(where,"has the sound setting \""..e.title.."\"") end end
        end
        -- A look block belongs to a tab of its own, after Theme and Notices.
        local block,open
        for _,l in ipairs(LTTRecord.looks) do local f=l.view.frame if f and inside(f,window) then
            for _,x in ipairs(top) do if inside(f,x.view.frame) then block=true;open=open or f:IsVisible() end end
        end end
        local miss=appearance=="Theme" and shows(list,{"Size","Background color","Background opacity","Text opacity","Icon opacity","Default look"})
            or appearance=="Notices" and shows(list,{"Show sample","Show at once","Stack direction","Size","Background color","Background opacity","Text opacity","Icon opacity","Move","Reset position","Default look"})
        if miss then bad(where,"does not show \""..miss.."\"") end
        if (appearance=="Theme" or appearance=="Notices") and LTTRecord.from~=appearance.." "..addon.name then bad(where,"was not made by SettingsTab for this addon") end
        local surface=appearance and appearance~="Theme" and appearance~="Notices" and appearance~="Sound"
        if block and not surface and not addon.looks[where] then bad(where,"has the look of an own surface") end
        if surface and open and not has(list,"button","Show sample") then bad(where,"has no Show sample") end
        if surface and not open and not addon.plain[where] then bad(where,"does not use NewLookSettings") end
        if p.id=="home" and notices and not addon.noticesOnly then
            local at=has(list,"heading","Notices")
            if not at or not has(list,"check","Show notices on screen",at,true) then bad(where,"has no Notices section with \"Show notices on screen\"") end
        end
        if p.id=="home" and addon.minimap and not has(list,"check","Show the minimap button") then bad(where,"has no \"Show the minimap button\"") end
        if linked[p.title] and not addon.overview then
            local open={}
            for _,e in ipairs(list) do if not e.hidden then open[#open+1]=e end end
            local bar
            if open[1] and open[1].row then for _,s in ipairs(LTTRecord.statuses) do if s.view.frame:IsVisible() and inside(s.view.frame,open[1].row.frame) then bar=plain(s.view.message:GetText()) end end end
            local state=bar and bar:match("^Status · (.+)$")
            if not state then bad(where,"does not start with its status")
            elseif not STATES[state] then bad(where,"has the status \""..state.."\"") end
            if addon.enable[p.title]=="no check box: only supplies data" and open[2] and open[2].kind=="check" then bad(where,"only supplies data but has a check box") end
            if not addon.enable[p.title] and not (open[2] and open[2].kind=="check" and open[2].title=="Enable "..p.title) then
                bad(where,"has no \"Enable "..p.title.."\" below its status")
            end
        end
        if p.id=="advanced" and (not tab or plain(tab.title)=="Debug") then
            local at=0
            for _,x in ipairs({{"heading","Recording"},{"check","Enable debug recording"},{"heading","Debug report"},
                {"button","Show debug report"},{"heading","Clear"},{"button","Clear recording"}}) do
                local n=has(list,x[1],x[2],at)
                if addon.noReport then if n then bad(where,"has \""..x[2].."\", but addons.json says that it has no report") end
                elseif n then at=n else bad(where,"has no \""..x[2].."\" at its place") end
            end
        end
        if p.id=="about" and tab then
            local cli=plain(tab.title)=="CLI"
            for _,t in ipairs(cli and {"Commands","Enter commands in chat. Replace text in angle brackets with your own value."}
                or {"Getting started","Libraries","Compare the included versions with the ones loaded for this session."}) do
                if not says(list,t) then bad(where,"has no \""..t.."\"") end
            end
            if not cli then
                local title=list[1] and list[1].title or ""
                if not title:sub(#addon.title+1):find("^ · Version %S") or title:sub(1,#addon.title)~=addon.title then bad(where,"starts with \""..title.."\"") end
            else
                for _,x in ipairs({{"Commands","Enter commands in chat. Replace text in angle brackets with your own value."},{"Find the right command","Use topic help for more options and examples."}}) do
                    local at=has(list,"heading",x[1])
                    if at and not (list[at+1] and list[at+1].title==x[2]) then bad(where,"has another text below \""..x[1].."\"") end
                end
                local topic=has(list,"heading","Find the right command")~=nil
                if topic~=(addon.topicHelp==true) then bad(where,topic and "has \"Find the right command\" without topic help" or "has no \"Find the right command\"") end
            end
        end
    end
    local function all(theme)
        local real=bad
        if theme then bad=function(where,why) real(where,why.." in the theme "..theme) end end
        for i,p in ipairs(host.pages) do
            LTTRecord.tab,LTTRecord.strip=nil,nil
            local ok=v.Select(p.id)
            ctx.advance(.3)
            if not ok or v.status or v.id~=p.id then bad(p.title,"could not load")
            else
                local help=p.help and plain(p.help)
                if not help or help=="" then bad(p.title,"has no page line")
                else
                    local n,closed=sentences(help)
                    if letters(help)>100 then bad(p.title,"page line has "..letters(help).." characters") end
                    if n>1 or help:find("\n") then bad(p.title,"page line has "..n.." sentences") end
                    if not closed then bad(p.title,"page line does not end with a period") end
                end
                local tabs,titles=LTTRecord.strip,{}
                for _,t in ipairs(tabs or {}) do titles[#titles+1]=plain(t.title) end
                local want=table.concat(tabsOf(p.title) or {},", ")
                if table.concat(titles,", ")~=want then bad(p.title,"has the tabs "..table.concat(titles,", ").." and not "..want) end
                if not tabs then visit(p)
                else for n,t in ipairs(tabs) do
                    local button=v.tabs and v.tabs.buttons and v.tabs.buttons[n]
                    if button then button:Click();ctx.advance(.3) end
                    visit(p,t)
                end end
            end
        end
        bad=real
    end
    all()
    for _,s in ipairs(LTTRecord.sounds) do if inside(s.view.frame,window) and not addon.sound then bad("Appearance","plays a sound, but addons.json has no \"sound\"") break end end
    -- A new player starts with Classic at 100%.
    local SIZES={"scale","opacity","textOpacity","iconOpacity"}
    local theme
    for _,t in ipairs(LTTRecord.themes) do if t.options.id==addon.name and t.options.saved then theme=t.view end end
    if not theme then bad("Appearance > Theme","does not join the shared theme")
    else
        if theme.Selected()~="classic" then bad("Start","theme is "..tostring(theme.Selected())) end
        local mine=theme.Look()
        for _,name in ipairs(SIZES) do if mine[name]~=nil and mine[name]~=1 then bad("Start",name.." is "..mine[name]) end end
        if mine.color then bad("Start","the background has its own color") end
    end
    if notices then
        local mine=notices.view.Look()
        for _,name in ipairs(SIZES) do if mine[name]~=1 then bad("Start","notice "..name.." is "..tostring(mine[name])) end end
    end
    for _,x in ipairs(LTTRecord.looks) do if inside(x.view.frame,window) then
        for _,name in ipairs(SIZES) do
            local listed=not x.options.fields
            for _,f in ipairs(x.options.fields or {}) do if f==name then listed=true end end
            local n=listed and x.options.get(name)
            if n and n~=1 then bad("Start","an own surface has "..name.." "..n) end
        end
    end end
    -- Everything holds in another theme too.
    if theme then
        local function paint()
            v.Select("home");ctx.advance(.3)
            local t={}
            local function deep(f)
                for _,r in ipairs({f:GetRegions()}) do
                    local get=r:GetObjectType()=="FontString" and r.GetTextColor or r.GetVertexColor
                    if get and r:IsVisible() then for _,c in ipairs({get(r)}) do t[#t+1]=("%.2f"):format(c) end end
                end
                for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then deep(c) end end
            end
            deep(window)
            return table.concat(t," ")
        end
        local before=paint()
        theme.Select("frostguard");ctx.advance(1)
        if theme.Selected()=="frostguard" and paint()==before then bad("Window","does not change with the theme") end
        if theme.Selected()~="frostguard" then bad("Appearance > Theme","cannot change to Frostguard")
        else all("Frostguard") end
        theme.Select("classic");ctx.advance(.3)
    end
    v.Close()
end
