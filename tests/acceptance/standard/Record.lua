-- Record what every addon asks the library to show. Only the acceptance stage has this part.
do
    local lib=LibStub("LibThatThat-1.0")
    local record={windows={},forms={},pages={},fields={},controls={},parts={},copies={},questions={},commands={},made={},chat={},statuses={},looks={},themes={},sounds={},notices={}}
    LTTRecord=record
    local function pack(...) return {n=select("#",...),...} end
    -- These windows take the theme. The number is the place of their options.
    local STYLED={NewWindow=1,NewSettingsWindow=1,NewCopyWindow=2,NewConfirmation=2,NewCompanionWindow=2}
    local done={}
    local function wrap(name,after,before)
        local real=lib[name]
        done[name]=true
        lib[name]=function(...)
            local args={...}
            if before then args=before(args) end
            local got=pack(real(unpack(args,1,math.max(select("#",...),#args))))
            if STYLED[name] and got[1]~=nil then
                local o=args[STYLED[name]]
                o=type(o)=="table" and o or {}
                record.made[#record.made+1]={name=name,view=got[1],rgb=o.rgb,title=o.title,stack=debugstack(2)}
            end
            if type(got[1])=="table" and got[1].frame then record.parts[got[1].frame]=name end
            if got[1]~=nil then after(got[1],args) end
            return unpack(got,1,got.n)
        end
    end
    wrap("NewSettingsWindow",function(v,a) record.windows[#record.windows+1]={view=v,host=a[1]} end)
    wrap("NewForm",function(v,a) record.forms[#record.forms+1]={view=v,parent=a[1],items=a[2],options=a[4]} end)
    wrap("NewFormPage",function(v,a) record.pages[v]={items=a[1].items,host=a[1]} end)
    wrap("NewTabbedPage",function(v,a) record.pages[v]={tabs=a[1].tabs} end,function(a)
        if type(a[1])~="table" or type(a[1].tabs)~="table" then return a end
        local o,tabs={},{}
        for k,x in pairs(a[1]) do o[k]=x end
        for i,tab in ipairs(a[1].tabs) do
            local copy={}
            for k,x in pairs(tab) do copy[k]=x end
            copy.render=function(...) record.tab,record.strip,record.from=tab.id,o.tabs,nil; return tab.render(...) end
            tabs[i]=copy
        end
        o.tabs=tabs
        return {o,unpack(a,2)}
    end)
    wrap("NewFieldRow",function(v,a) record.fields[#record.fields+1]={view=v,options=a[2]} end)
    wrap("NewControl",function(v,a) record.controls[#record.controls+1]={view=v,options=a[2]} end)
    -- What a report window and a question show each time.
    local function watch(v,name,list)
        local real=v[name]
        v[name]=function(...)
            local got=pack(real(...))
            list[#list+1]={view=v,args={...},ok=got[1],why=got[2],stack=debugstack(2)}
            return unpack(got,1,got.n)
        end
    end
    wrap("NewCopyWindow",function(v) watch(v,"Show",record.copies) end)
    wrap("NewConfirmation",function(v) watch(v,"Open",record.questions) end)
    wrap("NewCommandList",function(v,a) record.commands[#record.commands+1]={view=v,entries=a[2]} end)
    wrap("NewWindow",function() end)
    wrap("NewStatus",function(v) record.statuses[#record.statuses+1]={view=v} end)
    wrap("NewLookSettings",function(v,a) record.looks[#record.looks+1]={view=v,options=a[3]} end)
    -- Which library tab draws now, and for whom.
    local function tabs(v,kind,id)
        local real=v.SettingsTab
        if type(real)~="function" then return end
        v.SettingsTab=function(...)
            local got=pack(real(...))
            local tab=got[1]
            if type(tab)=="table" and type(tab.render)=="function" then
                local render=tab.render
                tab.render=function(...) record.from=kind.." "..tostring(id);return render(...) end
            end
            return unpack(got,1,got.n)
        end
    end
    wrap("NewThemes",function(v,a) record.themes[#record.themes+1]={view=v,options=a[1]};tabs(v,"Theme",a[1].id) end)
    wrap("NewSoundPicker",function(v,a) record.sounds[#record.sounds+1]={view=v,parent=a[1],options=a[2]} end)
    wrap("RegisterNotices",function(v,a) record.notices[a[1]]={view=v,options=a[2]};tabs(v,"Notices",a[1]) end)
    -- How many sounds play.
    record.played=0
    for _,name in ipairs({"PlaySound","PlaySoundFile"}) do hooksecurefunc(name,function() record.played=record.played+1 end) end
    -- Every chat line and the code that wrote it.
    local add=DEFAULT_CHAT_FRAME.AddMessage
    DEFAULT_CHAT_FRAME.AddMessage=function(self,text,...)
        record.chat[#record.chat+1]={text=tostring(text),stack=debugstack(2)}
        return add(self,text,...)
    end
    -- Everything else that LTT builds, so that the check knows what an addon draws itself.
    local rest={}
    for name,f in pairs(lib) do if type(f)=="function" and type(name)=="string" and name:find("^New") and not done[name] then rest[#rest+1]=name end end
    for _,name in ipairs(rest) do wrap(name,function() end) end
end
