local ct=...
ct.test("settings targets resolve after layout, expose reasons and return to search",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local opened,writes=false,0
    local disabled="Join a guild"
    local registry=LibStub("AceConfigRegistry-3.0")
    registry:RegisterOptionsTable("Fields",{type="group",name="Fields",args={
        options={type="group",name="Options",args={
            edit={type="input",name="Text",get=function()return "initial" end,
                set=function() writes=writes+1 end}}}}})
    local search,field
    local view=assert(lib.NewSettingsWindow({app="Fields",title="Preferences",pages={
        {id="home",title="Home",render=function(body,w,v)
            search=search or assert(v.NewSearch(body,{empty="Nothing here"}))
            search.frame:SetPoint("TOPLEFT")
            assert(search.Refresh(w,230))
            return 230
        end},
        {id="alerts",title="Alerts",targets={
            {id="loot",title="Rare find",aliases={"treasure","Étoffe"},
                expand=function() opened=true end,
                resolve=function() return field end},
            {id="guild",title="Guild alerts",disabled=function()return disabled end,
                resolve=function() return nil,"Hidden" end}},
            render=function(body,w)
                if opened then
                    field=field or assert(lib.NewFieldRow(body,{title="Rare find",kind="text",
                        get=function()return "initial" end,set=function()writes=writes+1 end}))
                    field.frame:SetPoint("TOPLEFT",body,"TOPLEFT",0,-850)
                    field.Layout(w)
                end
                return 950
            end},
        {id="options",title="Options",targets={{id="edit",title="Edit text"}}}
    }}))
    assert(view.Open("home"))
    local _,why=view.Reveal("alerts","guild")
    ctx.eq(why,"Join a guild")
    ctx.eq(view.id,"home")
    ctx.eq(view.Reveal("invalid","missing"),nil)
    search.search:SetText("treasure")
    search.search:GetScript("OnTextChanged")(search.search,true)
    ctx.eq(#search.filtered,1)
    search.rows[1]:Click()
    ctx.eq(view.id,"alerts")
    local body=field.frame:GetParent()
    local s=body:GetParent()
    ctx.ok(s:GetVerticalScroll()>0,"target scroll")
    ctx.ok(view.highlight:IsVisible())
    ctx.eq(writes,0)
    view.frame:GetScript("OnKeyDown")(view.frame,"ESCAPE")
    ctx.eq(view.id,"home")
    ctx.ok(search.search:HasFocus())
    ctx.eq(search.query,"treasure")
    ctx.eq(view.highlight:IsShown(),false)
    search.search:SetText("Étoffe")
    search.search:GetScript("OnTextChanged")(search.search,true)
    ctx.eq(#search.filtered,1)
    assert(view.Reveal("options","edit"))
    ctx.ok(view.highlight:IsVisible())
    assert(view.Refresh())
    ctx.eq(view.highlight:IsShown(),false)
    disabled=nil
    local _,reason=view.Reveal("alerts","guild")
    ctx.eq(reason,"Hidden")
    ctx.eq(writes,0)
    view.Close()
end)

ct.test("in-page and disappearing targets return to the visible search",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local search,field,page,reason
    local view=assert(lib.NewSettingsWindow({app="InlineSearch",title="Inline search",pages={
        {id="home",title="Home",targets={{id="find",title="Find",resolve=function()return field end}},
            render=function(body,w,v)
                page=body:GetParent()
                search=search or assert(v.NewSearch(body,{unavailable=function(r)reason=r end}))
                search.frame:SetPoint("TOPLEFT")
                assert(search.Refresh(w,192))
                field=field or CreateFrame("Frame",nil,body)
                field:SetSize(w,40)
                field:SetPoint("TOPLEFT",body,"TOPLEFT",0,-825)
                return 980
            end},
        {id="extra",title="Extra",targets={{id="missing",title="Locked",
            resolve=function()return nil,"Unavailable"end}},render=function()return 12 end}
    }}))
    assert(view.Open("home"))
    page:SetVerticalScroll(4)
    search.rows[1]:Click()
    ctx.ok(page:GetVerticalScroll()>100)
    assert(view.Back())
    ctx.eq(page:GetVerticalScroll(),4)
    search.rows[2]:Click()
    ctx.eq(reason,"Unavailable")
    ctx.eq(view.id,"home")
    ctx.ok(search.search:HasFocus())
    view.Close()
end)
