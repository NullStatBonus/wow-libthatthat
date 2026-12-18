local ct=...
local function library() return LibStub("LibThatThat-1.0") end

ct.test("measured form preserves drafts and skips hidden rows",function(ctx)
    local lib=library()
    local visible,writes=true,0
    local f=lib.NewForm(UIParent,{
        {heading=string.rep("Price ",18)},
        {title="Price",kind="money",get=function()return 124000 end,set=function()writes=writes+1 end},
        {title=string.rep("Limit ",22),kind="check",get=function()return false end,set=error,
            visible=function()return visible end,disabled=function()return "Disabled" end},
        {actions={{title="Save",run=error,disabled=function()return "Locked" end},
            {title=string.rep("Translated ",6),run=error}}},
        {create=function(parent,reflow)
            return {frame=CreateFrame("Frame",nil,parent),Refresh=function()reflow();return 112 end}
        end}})
    for _,w in ipairs({320,480,760}) do
        visible=true
        local h=f.Refresh(w)
        ctx.eq(f.frame:GetHeight(),h)
        local box=f.rows[2].inputs.gold
        box:SetText("23")
        box:GetScript("OnTextChanged")(box,true)
        visible=false
        assert(f.Refresh()<h)
        ctx.eq(box:GetText(),"23")
        ctx.eq(f.rows[3].frame:IsShown(),false)
        ctx.eq(writes,0)
    end
end)

ct.test("native color defers writes, isolates owners and discards invalid replies",function(ctx)
    local lib=library()
    local p=CreateFrame("Frame",nil,UIParent)
    p:Hide()
    ColorPickerFrame=p
    function p:GetColorRGB()return unpack(self.value)end
    function p:SetColorRGB(...) self.value={...}; (self.swatchFunc or self.func)() end
    function p:SetupColorPickerAndShow(i)
        self.swatchFunc,self.cancelFunc=i.swatchFunc,i.cancelFunc
        self:SetColorRGB(i.r,i.g,i.b)
        self:Show()
    end
    local writes,scope,value,preview=0,1,{0,0,0}
    local function field()
        return lib.NewFieldRow(UIParent,{kind="color",pick=true,title="Color",scope=function()return scope end,
            get=function()return value end,set=function(v)value=v;writes=writes+1 end,
            previewColor=function(v)preview=v end})
    end
    local a,b=field(),field()
    a.control:Click()
    local stale=p.swatchFunc
    p:SetColorRGB(.12,.24,.36)
    ctx.eq(preview[1],.12)
    b.control:Click()
    ctx.eq(preview[1],0)
    stale()
    p:SetColorRGB(2,0,0)
    p:Hide()
    p.cancelFunc()
    ctx.eq(writes,0)
    b.control:Click()
    p:SetColorRGB(.9,.65,.2)
    local finish=p.swatchFunc
    p:Hide()
    finish();finish()
    ctx.eq(writes,1)
    ctx.eq(value[1],.9)
    a.control:Click()
    scope=2
    a.Refresh()
    ctx.eq(p:IsShown(),false)
    p.SetupColorPickerAndShow=nil
    a.control:Click()
    p:SetColorRGB(0,1,0)
    a.frame:Hide()
    ctx.eq(writes,1)
    p:Show()
    ctx.eq(lib.PickColor(value,error),false)
    ctx.eq(p:IsShown(),true)
    p:Hide()
    p.SetupColorPickerAndShow=error
    ctx.eq(lib.PickColor(value,error),false)
end)

ct.test("sound pack return, silent state, muted channel, stale scope and failed Play",function(ctx)
    local state={sound="pack",channel="Master"}
    local loaded,muted,scope,count=false,false,1,0
    local v=library().NewSoundPicker(UIParent,{sounds=function()
        if loaded then return {{id="pack",title=string.rep("Cue ",20)},{id="none",title="None",silent=true}} end
        return {}
    end,channels={{id="Master",title="Master"},{id="SFX",title="Effects"}},
    get=function(k)return state[k] end,set=error,scope=function()return scope end,
    muted=function()return muted and "Muted" end,play=function(id,ch)
        count=count+1;ctx.eq(id,"pack");ctx.eq(ch,"SFX");return false,"Failed"
    end})
    v.play:Click()
    ctx.eq(state.sound,"pack")
    loaded=true
    v.Refresh(320)
    muted=true
    v.play:Click()
    ctx.eq(v.reason,"Muted")
    muted=false
    state.channel="SFX"
    v.Refresh(480)
    scope=2
    v.play:Click()
    ctx.eq(count,0)
    v.Refresh(760)
    v.play:Click()
    ctx.eq(count,1)
    ctx.eq(v.reason,"Failed")
    state.sound="none"
    v.Refresh()
    v.play:Click()
    ctx.eq(count,1)
end)

ct.test("queue and preview share rich rendering and terminal events",function(ctx)
    local lib=library()
    local sample={title="Ore",subtitle=string.rep("Recipe ",10),icon=12360}
    local events,style={},{background=0,text=0,icon=0,accent={1,1,0}}
    local stack=lib.NewToastStack(UIParent,320,1)
    local queue=lib.NewToastQueue(UIParent,320,1,{duration=2,fade=.4,glide=.2,limit=1,
        appearance=function()return style end,notify=function(_,event)table.insert(events,event)end})
    queue.Push(sample);queue.Push(sample);queue.Push(sample)
    local row=queue.stack.rows[1]
    for _,scale in ipairs({.5,1,2}) do
        style.scale=scale
        assert(stack.Render({sample},0,0,0,style))
        ctx.eq(queue.Refresh(),stack.height)
        ctx.eq(row.subtitle:GetAlpha(),0)
        ctx.eq(row.accent:IsShown(),false)
        ctx.eq(row.fill:IsShown(),false)
    end
    queue.clock:GetScript("OnUpdate")(nil,2)
    queue.Cancel();queue.Cancel()
    ctx.eq(table.concat(events,","),"show,queue,discard,show,expire,cancel")
    ctx.eq(queue.clock:GetScript("OnUpdate"),nil)
    queue.Push({text="Old"})
    ctx.eq(row,queue.stack.rows[1])
    ctx.eq(row.subtitle:IsShown(),false)
    queue.Cancel()
end)

ct.test("pooled decorations preserve the source and independently release owners",function(ctx)
    local b=CreateFrame("Button",nil,UIParent)
    local texture=b:CreateTexture()
    texture:SetSize(36,36)
    texture:SetTexture(12360)
    local lib=library()
    local a,c=lib.NewIconOverlay(texture),lib.NewIconOverlay(b)
    local opts={color={1,.8,0},opacity=.15,border=true,corner=true,badge="!",description="Warning"}
    local count=select("#",b:GetRegions())
    for i=1,20 do assert(a.Update(opts));assert(c.Update(opts)) end
    a.Release()
    ctx.eq(c.description,"Warning")
    ctx.eq(a.Update(opts),nil)
    a=lib.NewIconOverlay(texture)
    assert(a.Update(opts))
    ctx.eq(select("#",b:GetRegions()),count)
    opts.opacity=0
    a.Update(opts)
    ctx.eq(a.description,nil)
    b:Hide()
    ctx.eq(c.description,nil)
    ctx.eq(texture:GetTexture(),12360)
end)

ct.test("native tooltip ordering, refresh, stale replies and independent removal",function(ctx)
    local lib=library()
    local sections=lib.ItemTooltips
    local lines,post,hooks,reply={},nil,{},nil
    local tip={}
    function tip:AddLine(left)table.insert(lines,left)end
    function tip:AddDoubleLine(left,right)table.insert(lines,left..right)end
    function tip:HasScript()return true end
    function tip:HookScript(name,callback)assert(not hooks[name]);hooks[name]=callback end
    TooltipDataProcessor={AddTooltipPostCall=function(_,cb) assert(not post);post=cb end}
    Enum.TooltipDataType={Item=1}
    local function register(name,n)
        return sections.Register(name,"item",n,function(id,shift,respond)
            if id==2 then reply=respond;return end
            return {heading=name,rows={{label="More",value="12",shift=true}}}
        end)
    end
    local remove=register("SellThat",2)
    register("KeepThat",2)
    register("CV",1)
    sections.Register("Bad","oops",0,error)
    sections.Register("Off","nil",1,function()end)
    local detach=sections.Attach(tip)
    local again=sections.Attach(tip)
    lines={"Native"}
    post(tip,{id=1});post(tip,{id=1})
    ctx.eq(table.concat(lines,","),"Native,CV,KeepThat,SellThat")
    again()
    hooks.OnTooltipCleared()
    lines={}
    post(tip,{id=2});post(tip,{id=1})
    reply({heading="Stale"})
    ctx.eq(#lines,3)
    remove()
    hooks.OnHide()
    for i=1,8 do
        lines={}
        sections.Render(tip,1,i%2==1)
        ctx.eq(#lines,i%2==1 and 4 or 2)
    end
    detach()
    lines={}
    post(tip,{id=1})
    ctx.eq(#lines,0)
end)

ct.test("legacy tooltip hooks are installed once and never clear foreign lines",function(ctx)
    local v=library().ItemTooltips
    local item,hooks,count=12360,{},0
    local tip={}
    TooltipDataProcessor=nil
    function tip:GetItem()return "Item",item and "item:"..item end
    function tip:HasScript()return true end
    function tip:HookScript(name,fn)assert(not hooks[name]);hooks[name]=fn end
    function tip:AddLine()count=count+1 end
    v.Register("A","one",1,function()return {status="Hello"} end)
    v.Attach(tip)
    v.Attach(tip)
    hooks.OnTooltipSetItem();hooks.OnTooltipSetItem()
    ctx.eq(count,1)
    item=nil
    hooks.OnTooltipSetItem()
    ctx.eq(count,1)
    item=12360
    hooks.OnTooltipSetItem()
    ctx.eq(count,2)
end)
