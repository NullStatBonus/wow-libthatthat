-- LTT Guide Lab: "/guidelab changes" opens every case of 1.0.22, every control changes what shows, and Clear all leaves nothing.
local ct=...
local H=require("guide_helpers")
local function near(ctx,got,want,what,by) ctx.ok(type(got)=="number" and math.abs(got-want)<(by or .02),what..": "..tostring(got).." is not "..want) end
local function walk(frame,see)
    for _,r in ipairs({frame:GetRegions()}) do if r:IsVisible() then see(r) end end
    for _,c in ipairs({frame:GetChildren()}) do if c:IsVisible() then see(c);walk(c,see) end end
end
local function texts(frame)
    local all={}
    walk(frame,function(r) if r:GetObjectType()=="FontString" and (r:GetText() or "")~="" and r:GetTop() then all[#all+1]=r end end)
    return all
end
local function named(frame,words) for _,r in ipairs(texts(frame)) do if r:GetText()==words then return r:GetParent(),r end end end
local function has(frame,part) for _,r in ipairs(texts(frame)) do if r:GetText():find(part,1,true) then return r:GetText() end end end
local function contrast(a,b)
    local function light(c)
        local v={}
        for i=1,3 do v[i]=c[i]<=.03928 and c[i]/12.92 or ((c[i]+.055)/1.055)^2.4 end
        return .2126*v[1]+.7152*v[2]+.0722*v[3]
    end
    local x,y=light(a),light(b)
    return (math.max(x,y)+.05)/(math.min(x,y)+.05)
end
local function copy(v)
    if type(v)~="table" then return tostring(v) end
    local keys,out={},{}
    for k in pairs(v) do keys[#keys+1]=tostring(k) end
    table.sort(keys)
    for i,k in ipairs(keys) do local x=v[k];if x==nil then x=v[tonumber(k)] end;out[i]=k.."="..copy(x) end
    return "{"..table.concat(out,",").."}"
end
-- Every visible frame right under the screen, and the saved data.
local function left()
    local n,list=0,{}
    for _,f in ipairs({UIParent:GetChildren()}) do
        if f:IsVisible() then
            local words={}
            for _,t in ipairs(texts(f)) do words[#words+1]=t:GetText() end
            if #words>0 then n=n+1;list[n]=table.concat(words," / "):sub(1,120) end
        end
    end
    table.sort(list)
    return table.concat(list," ;; "),copy(LTTGuideLabDB)
end
-- A click as in the game: the window under the mouse comes to the front first.
local function click(ctx,b)
    local foci=GetMouseFoci
    GetMouseFoci=function() return {b} end
    local ok,why=pcall(ctx.fire,"GLOBAL_MOUSE_DOWN","LeftButton")
    GetMouseFoci=foci
    assert(ok,why)
    ctx.click(b)
end
local function case(i,name,run)
    ct.test("guide changes/"..name,function(ctx)
        H.world()
        -- A common small screen.
        UIParent:ClearAllPoints();UIParent:SetPoint("BOTTOMLEFT");UIParent:SetSize(1366,768)
        ctx.advance(.1)
        ctx.slash("/guidelab changes")
        ctx.advance(.2)
        local ns,main=ctx.ns,ctx.ns.changes
        ctx.ok(main.frame:IsVisible())
        ctx.ok(not (ns.panel and ns.panel.frame:IsShown()),"the guide panel opened too")
        local frames,saved=left()
        local function press(words,frame)
            local b=named(frame or main.frame,words)
            ctx.ok(b,words)
            ctx.ok(not b.IsEnabled or b:IsEnabled(),words.." is off")
            click(ctx,b);ctx.advance(.7)
            if ctx.capture then ctx.capture(i.." "..words) end
        end
        local function clean(what)
            ctx.advance(1)
            local f,s=left()
            ctx.eq(f,frames,what);ctx.eq(s,saved,what.." saved data")
            ctx.ok(has(main.frame,"Nothing is set up."),what)
        end
        local c=main.cases[i]
        if not c then return run(ctx,main,press,clean) end
        press("Set up "..i)
        ctx.ok(c.on);ctx.ok(has(main.frame,"1 set up."));ctx.ok((named(main.frame,"Clear "..i)))
        local function inView(what)
            local view,r=main.scroll,main.rows[i]
            ctx.ok(r.frame:GetTop()<=view:GetTop()+.5 and (r.frame:GetBottom()>=view:GetBottom()-.5 or math.abs(r.frame:GetTop()-view:GetTop())<1),what.." is out of view")
        end
        inView("the row")
        run(ctx,c.demo,press,main,c)
        if c.on then inView("the result") end
        -- The button again.
        if not c.on then press("Set up "..i) end
        press("Clear "..i);ctx.ok(not c.on)
        c.note=nil;main.Refresh();clean("the button")
        -- Clear all, and then the window of the page itself.
        press("Set up "..i);ctx.ok(c.on);press("Clear all");ctx.ok(not c.on);ctx.eq(c.note,nil);clean("Clear all")
        press("Set up "..i);ctx.slash("/guidelab changes");ctx.ok(not main.frame:IsShown(),"the page stays open");ctx.ok(not c.on,"the case stays on")
        ctx.slash("/guidelab changes");ctx.advance(.2);clean("closing the page")
    end)
end

case(0,"shows a row for each item without cut text",function(ctx,main,press,clean)
    ctx.eq(#main.cases,12)
    for i,c in ipairs(main.cases) do
        local r=main.rows[i]
        ctx.ok((named(r.frame,"Set up "..i)));ctx.eq(r.title:GetText(),c.title)
        ctx.ok(r.help:GetBottom()>=r.frame:GetBottom(),c.title.." leaves its row")
        ctx.ok(r.help:GetRight()<=r.button.frame:GetLeft(),c.title.." runs into its button")
        if i>1 then ctx.ok(r.frame:GetTop()<=main.rows[i-1].frame:GetBottom()+.1,c.title.." covers the row above") end
    end
    -- All at once, and everything goes.
    for i in ipairs(main.cases) do press("Set up "..i);ctx.ok(main.cases[i].on,i.." is not on") end
    ctx.ok(has(main.frame,"12 set up."))
    press("Clear all");clean("Clear all")
    for i,c in ipairs(main.cases) do ctx.ok(not c.on,i);ctx.eq(c.note,nil) end
    -- The command without a word still opens the guide panel.
    ctx.slash("/guidelab");ctx.ok(ctx.ns.panel.frame:IsShown());ctx.slash("/guidelab")
end)
case(1,"shows readable text in settings and a question",function(ctx,d,press)
    local function readable(frame,least)
        local all=texts(frame)
        ctx.ok(#all>=least,"only "..#all.." texts")
        for _,t in ipairs(all) do ctx.ok(select(4,t:GetTextColor())>=.69 and t:GetAlpha()>=.69,t:GetText().." is faint") end
    end
    readable(d.frame,7)
    for _,t in ipairs({"Saved text opacity: 0%","Sample check","This help text must stay readable too."}) do
        local _,r=named(d.frame,t)
        ctx.ok(r and r:GetLeft()>=d.frame:GetLeft() and r:GetRight()<=d.frame:GetRight() and r:GetBottom()>=d.frame:GetBottom(),t)
    end
    press("Open question",d.frame)
    ctx.ok(d.question.frame:IsVisible());readable(d.question.frame,4)
    press("Yes, I can",d.question.frame);ctx.ok(not d.question.frame:IsVisible());ctx.ok(d.frame:IsVisible())
    press("Open question",d.frame)
end)
case(2,"shows readable colors on and off",function(ctx,d,press)
    local ground={.9,.85,.7}
    local function worst(frame)
        local low,found=99,0
        for _,part in ipairs({"Sample heading","Sample description","Sample option","Sample help"}) do
            for _,t in ipairs(texts(frame)) do if t:GetText():find(part,1,true) then found,low=found+1,math.min(low,contrast({t:GetTextColor()},ground)) end end
        end
        ctx.eq(found,4,"not every sample text shows")
        return low
    end
    local on,off=d.windows[true].frame,d.windows[false].frame
    ctx.ok(on:IsVisible() and not off:IsVisible());ctx.ok(worst(on)>=4.5,"on "..worst(on))
    press("Readable off",on);ctx.ok(off:IsVisible() and not on:IsVisible());ctx.ok(worst(off)<4.5,"off "..worst(off))
    press("Readable on",off);ctx.ok(on:IsVisible() and not off:IsVisible())
end)
case(3,"shows a window that fits the screen",function(ctx,d,press)
    local lib,f=ctx.ns.lib,d.window.frame
    local function inside(what)
        local s=f:GetScale()
        ctx.ok(f:GetLeft()*s>=UIParent:GetLeft()-.5 and f:GetRight()*s<=UIParent:GetRight()+.5 and f:GetBottom()*s>=UIParent:GetBottom()-.5
            and f:GetTop()*s<=UIParent:GetTop()+.5,what.." leaves the screen")
    end
    local function chosen(w,h) local a,b=lib.WindowSize(f);near(ctx,a,w,"width",1);near(ctx,b,h,"height",1) end
    chosen(480,320)
    press("Scale 150%",f);near(ctx,f:GetScale(),1.5,"scale");inside("150%");chosen(480,320);ctx.ok(has(f,"Scale: 150%"))
    press("Too large",f);inside("Too large");chosen(3000,2000);ctx.ok(has(f,"Chosen size: 3000 x 2000"));ctx.ok(f:GetWidth()<3000)
    press("Old size",f);near(ctx,f:GetScale(),1,"scale");near(ctx,f:GetWidth(),480,"width",1);near(ctx,f:GetHeight(),320,"height",1);inside("Old size")
end)
case(4,"shows item marks that stay, change and go",function(ctx,d,press)
    local f=d.window.frame
    local function drawn(n,badge)
        ctx.ok(has(f,"Marked icons: "..n.." of 4"))
        for _,cell in ipairs(d.cells) do
            ctx.eq(cell.mark.drawn,n>0);ctx.eq(has(cell.frame,badge or "A")~=nil,n>0)
        end
    end
    drawn(4,"A");press("Same mark again",f);drawn(4,"A")
    press("Other mark",f);drawn(4,"B");ctx.ok(not has(d.cells[1].frame,"A"))
    press("Hide or show icons",f);ctx.ok(has(f,"The icons are hidden."));press("Hide or show icons",f);drawn(4,"B")
    press("Clear marks",f);drawn(0);press("Same mark again",f);drawn(0);press("Other mark",f);drawn(4,"A")
end)
case(5,"shows two panels that come forward in one piece",function(ctx,d,press)
    local a,b=d.panels[1],d.panels[2]
    ctx.ok(a:GetRight()>b:GetLeft() and a:GetBottom()<b:GetTop(),"the panels do not overlap")
    -- The fake client does not draw the order. So look for the call and for the two settings that the game uses.
    local raised={}
    for i,f in ipairs(d.panels) do hooksecurefunc(f,"Raise",function() raised[#raised+1]=i end);ctx.ok(f:IsToplevel() and f.lttOnePiece,"not in one piece") end
    press("Button of A",a);press("Button of B",b);ctx.eq(table.concat(raised," "),"1 2")
    -- The X of a panel ends the case too.
    for _,c in ipairs({a:GetChildren()}) do if c:GetObjectType()=="Button" and c:GetWidth()==24 then ctx.click(c) break end end
    ctx.ok(not a:IsVisible() and not b:IsVisible(),"the X")
end)
case(6,"shows a tour in front of its window",function(ctx,d,press,main,c)
    local tip,f=d.Tour().frame,d.window.frame
    local function front() ctx.ok(tip:IsVisible());ctx.eq(tip:GetFrameStrata(),"FULLSCREEN");ctx.ok(f:GetFrameStrata()~="FULLSCREEN") end
    ctx.ok(has(tip,"First step"));front()
    press("Bring window forward",f);front()
    press("Next",tip);ctx.ok(has(tip,"Second step"));front()
    press("Back",tip);ctx.ok(has(tip,"First step"));press("Skip",tip);ctx.ok(not tip:IsVisible());ctx.ok(f:IsVisible())
    press("Start tour again",f);press("Next",tip);press("Finish",tip);ctx.ok(has(main.frame,"The tour ended: finished."))
    press("Start tour again",f);click(ctx,d.window.close);ctx.advance(.2)
    ctx.ok(not tip:IsVisible());ctx.ok(not c.on);ctx.ok(has(main.frame,"The tour ended before its last step."))
end)
case(7,"shows the fill of a role, an own color and the theme",function(ctx,d,press)
    local f,lib=d.window.frame,ctx.ns.lib
    local now
    local fill=d.window.surface.fill
    local paint=fill.SetColorTexture
    fill.SetColorTexture=function(self,...) now={...};return paint(self,...) end
    local function is(want,what) for i=1,3 do near(ctx,now and now[i],want[i],what) end end
    press("Role color",f);is({lib.RoleColor(d.role,f)},"role");ctx.ok(has(f,"Fill: color of a role"))
    press("Own color",f);is(d.own,"own");press("Next theme",f);is(d.own,"own in the next theme");ctx.ok(has(f,"Theme: wildgrove"))
    press("Back to the theme",f);is(d.themes.Style().surface,"theme")
    press("Next theme",f);ctx.ok(has(f,"Theme: frostguard"));is(d.themes.Style().surface,"theme follows")
    press("Role color",f);press("Next theme",f);is({lib.RoleColor(d.role,f)},"role in the next theme")
end)
case(8,"shows side windows of every kind",function(ctx,d,press,main)
    local function side(name) local b=named(d.sets[d.mode],name);return b and b:IsVisible() and b or nil end
    local a,b=side("Normal companion"),side("Neutral companion")
    ctx.ok(a and b);ctx.ok(a:GetLeft()>=main.frame:GetRight() and b:GetLeft()>=a:GetRight(),"the side windows overlap")
    press("Own size");ctx.ok(not a:IsVisible() and not b:IsVisible())
    local s=side("Companion with its own look");ctx.ok(s);near(ctx,s:GetScale(),1,"own size")
    local function check(f) for _,c in ipairs({f:GetChildren()}) do if c:IsVisible() then
        if c:GetObjectType()=="CheckButton" then return c end
        local x=check(c);if x then return x end end end end
    ctx.ok(has(main.frame,"Follow the theme"))
    ctx.click(check(d.form.frame));ctx.advance(.5);ctx.eq(d.saved.follow,true);near(ctx,s:GetScale(),.8,"size of the theme")
    ctx.click(check(d.form.frame));ctx.advance(.5);ctx.eq(d.saved.follow,false);near(ctx,s:GetScale(),1,"own size again")
    -- Type another size.
    local box
    walk(d.form.frame,function(x) if not box and x:GetObjectType()=="EditBox" then box=x end end)
    ctx.ok(box,"no box for the size");box:SetFocus();box:SetText("75");box:GetScript("OnTextChanged")(box,true);box:GetScript("OnEnterPressed")(box);ctx.advance(.5)
    near(ctx,s:GetScale(),.75,"75%")
    press("Three companions");ctx.ok(not s:IsVisible())
    local seen={}
    for _=1,3 do
        local shown
        for i,v in ipairs(d.third) do if v.frame:IsVisible() then ctx.eq(shown,nil,"two at a time");shown=i end end
        ctx.ok(shown);seen[shown]=true
        local v=d.third[shown]
        if shown==2 then near(ctx,v.frame:GetScale(),1,"the one with its own size") end
        ctx.ok(v.frame:GetRight()*v.frame:GetScale()<=UIParent:GetRight()+.5 and v.frame:GetLeft()>=main.frame:GetRight(),"side window "..shown.." has no room")
        ctx.click(v.cycle);ctx.advance(.3)
    end
    ctx.ok(seen[1] and seen[2] and seen[3],"not every side window showed")
    press("Normal and neutral");ctx.ok(side("Normal companion"))
end)
case(9,"shows the reason why a window closed",function(ctx,d,press,main,c)
    local w=d.window
    for why,run in pairs({button=function() click(ctx,w.close) end,escape=function() ctx.key(w.frame,"ESCAPE") end,
            addon=function() press("Close by addon",w.frame) end,hidden=function() press("Hide the parent",w.frame) end}) do
        if not c.on then press("Set up 9") end
        ctx.ok(w.frame:IsVisible(),why);run();ctx.advance(.2)
        ctx.ok(not w.frame:IsVisible());ctx.ok(not c.on);ctx.ok(has(main.frame,"("..why..")"),why..": "..tostring(c.note))
    end
end)
case(10,"shows a notice that repeats and its plain text",function(ctx,d,press,main)
    local id=d.record.id
    ctx.ok(has(UIParent,"Repeated notice"));ctx.ok(has(main.frame,"Count: 1, ID: "..id..", same as"))
    local first=d.record.at
    ctx.advance(3);press("Send again");press("Send again")
    ctx.ok(has(main.frame,"Count: 3, ID: "..id..", same as"),has(main.frame,"Count:"));ctx.eq(d.record.at,first)
    press("Send plain text");ctx.ok(has(UIParent,"Text from outside"));ctx.ok(has(UIParent,"||cffff0000Red text||r"))
    ctx.advance(20);ctx.ok(has(main.frame,"The notice ended."));ctx.ok(not has(UIParent,"Text from outside"))
    press("Send again");ctx.ok(d.record.id~=id);ctx.ok(has(main.frame,"Count: 1, ID: "..d.record.id))
end)
case(11,"shows tracker rows wide and narrow",function(ctx,d,press)
    local f,t=d.window.frame,d.Tracker()
    local function rows(what)
        ctx.ok(t.frame:IsVisible());ctx.eq(#t.items,5)
        for i=1,5 do
            local r=t.rows[i]
            ctx.ok(r.title:GetWidth()>=14,what.." row "..i.." is too narrow")
            for _,x in ipairs(texts(r)) do ctx.ok(x:GetRight()<=t.frame:GetRight()+1,what.." row "..i.." is cut") end
        end
    end
    rows("narrow");near(ctx,t.frame:GetWidth(),170,"narrow",1)
    press("Wide",f);rows("wide");ctx.ok(t.frame:GetWidth()>300);press("Narrow",f);near(ctx,t.frame:GetWidth(),170,"narrow",1)
    ctx.click(t.rows[2]);ctx.eq(t.selected,"normal");ctx.click(t.rows[1]);ctx.eq(t.selected,"normal","the heading took the click")
    local warn,plain={t.rows[3].title:GetTextColor()},{t.rows[2].title:GetTextColor()}
    ctx.ok(math.abs(warn[2]-plain[2])+math.abs(warn[3]-plain[3])>.1,"the warning has no color")
end)
case(12,"shows a new notice group beside the shared stack",function(ctx,d,press)
    local function spot(words)
        local _,t=named(UIParent,words)
        ctx.ok(t,words)
        local f=t:GetParent()
        while f:GetWidth()<270 do f=f:GetParent() end
        return f:GetLeft(),f:GetTop()
    end
    local function check()
        local x,y=spot("Shared stack");local a,b=spot("New group")
        near(ctx,b,y,"height",1);near(ctx,math.abs(a-x),296,"distance",1)
    end
    check();ctx.advance(20);ctx.ok(not has(UIParent,"New group"));press("Send both again");check()
end)
