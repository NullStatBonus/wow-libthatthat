local ct=...
-- AceGUI lends one settings pane to many addons. A style must stay with its own window.
ct.test("#116 a pane that returns from a styled window has the default look",function(ctx)
    local lib,registry=LibStub("LibThatThat-1.0"),LibStub("AceConfigRegistry-3.0")
    local function open(app,style)
        registry:RegisterOptionsTable(app,{type="group",name=app,args={home={type="group",name="Home",args={
            a={type="toggle",name="First",desc="Help",order=1,get=function() return true end,set=function() end},
            go={type="execute",name="Go",order=2,func=function() end}}}}})
        local v=assert(lib.NewSettingsWindow({app=app,title=app,style=style,pages={{id="home",title="Home"}},fallback=function() end}))
        assert(v.Open())
        return v
    end
    local function look(v)
        local row=assert(v.pane.lines[1])
        local face=select(2,next(v.pane.buttons))
        return {row.help:GetTextColor()},{face.title:GetTextColor()}
    end
    local plain=open("Plain")
    local help,ink=look(plain)
    local first=plain.pane
    plain.Close()
    local style={muted={.1,.9,.2},command={1,1,1}}
    local styled=open("Styled",style)
    local other,dark=look(styled)
    ctx.eq(styled.pane,first,"Ace lends the same pane")
    ctx.ok(math.abs(other[2]-.9)<.01,"styled help")
    ctx.ok(dark[1]<.3,"an Ace button follows the command color")
    styled.Close()
    local again=open("Again")
    ctx.eq(again.pane,first)
    local back,light=look(again)
    for i=1,3 do
        ctx.ok(math.abs(back[i]-help[i])<.01,"help "..i)
        ctx.ok(math.abs(light[i]-ink[i])<.01,"button "..i)
    end
end)
