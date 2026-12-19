local ct = ...

ct.test("per-host title colors always use brackets and stop before the body",function(ctx)
    local format = LibStub("LibThatThat-1.0").FormatChatLine
    local opts={title="Nom |r",color="01A2b3"}
    ctx.eq(format(opts,"Body"),"|cff01A2b3[Nom ||r]|r Body")
    ctx.eq(format("Other","Body"),"|cff8ee6c2[Other]|r Body")
    ctx.eq(format({title="Another",color=false},"Body"),"[Another] Body")
    ctx.eq(format({title="Another"},"Body"),"|cff8ee6c2[Another]|r Body")
    for _,color in ipairs({"#0088ff","FF00FF00","abc","aabbc|","aabbcc|r",1,true,{}}) do
        local line,why=format({title="Name",color=color},"Body")
        ctx.eq(line,nil)
        ctx.eq(why,"color")
    end
    for _,style in ipairs({"plain","colon","|r"}) do
        ctx.eq(format({title="Name",style=style},"Body"),nil)
    end
end)

ct.test("local chat text stays literal and only explicit links survive", {checkThat="missing"}, function(ctx)
    local format = LibStub("LibThatThat-1.0").FormatChatLine
    local before = #ctx.said()
    local item = "|cff1eff00|Hitem:12360::::::::|h[Arcanite Bar]|h|r"
    local spell = "|Hspell:122|h[Frost Nova]|h"
    local link = {link=item}
    ctx.eq(format("SellThat","20 × ",link," + ",{link=spell}),
        "|cff8ee6c2[SellThat]|r 20 × "..item.." + "..spell)
    ctx.eq(link.link,item)
    ctx.eq(format("Ä|ß","値 0 |cffff0000Bank|r ",spell," ||"),
        "|cff8ee6c2[Ä||ß]|r 値 0 ||cffff0000Bank||r ||Hspell:122||h[Frost Nova]||h ||||")
    ctx.eq(format("A",{link=spell}),"|cff8ee6c2[A]|r "..spell)
    ctx.eq(format("B","100%"),"|cff8ee6c2[B]|r 100%")
    ctx.eq(#ctx.said(),before)
    ctx.eq(#ctx.sent(),0)
end)

ct.test("invalid segments reject the entire local reply", {checkThat="missing"}, function(ctx)
    local format = LibStub("LibThatThat-1.0").FormatChatLine
    local before = #ctx.said()
    local function reject(reason,...)
        local line,why = format(...)
        ctx.eq(line,nil)
        ctx.eq(why,reason)
    end
    for _,title in ipairs({"","   ","[B]","A\nB","A\0B",false}) do reject("title",title,"OK") end
    reject("title",nil,"OK")
    reject("empty","A")
    reject("empty","A","","  ")
    reject("text","A","start",nil,"end")
    reject("text","A",false)
    reject("text","A",123)
    reject("text","A","line\r\ntwo")
    reject("link","A",setmetatable({},{__index=function() error("unsafe lookup") end}))
    for _,link in ipairs({true,0,"","plain","|Hitem:9|h[X]","|Hitem:9|h[X]|h suffix",
        "|Hitem:9|h[\n]|h","|Hitem:9|h[|Ticon|t]|h","|cff112233|Hitem:9|h[X]|h",
        "|Hitem:9|h[X]|h|Hitem:2|h[Y]|h","|czzzzzzzz|Hspell:1|h[X]|h|r"}) do
        reject("link","A","before",{link=link},"after")
    end
    ctx.eq(#ctx.said(),before)
    ctx.eq(#ctx.sent(),0)
end)
