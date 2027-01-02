-- #149: text from outside the addon shows as it is, without codes of the game.
local ct=...
ct.test("plain text/codes lose their meaning",function(ctx)
    local plain=LibStub("LibThatThat-1.0").PlainText
    ctx.eq(plain("Wool"),"Wool");ctx.eq(plain(""),"")
    ctx.eq(plain("a|b"),"a||b");ctx.eq(plain("|cffff0000Red|r |Hitem:1|h[x]|h |Tpath:0|t |n"),
        "||cffff0000Red||r ||Hitem:1||h[x]||h ||Tpath:0||t ||n")
    ctx.eq(plain("50% %1 é"),"50% %1 é")
    ctx.eq(select("#",plain("a|b")),1,"more than one result")
end)

ct.test("plain text/values that are not text",function(ctx)
    local plain=LibStub("LibThatThat-1.0").PlainText
    for _,bad in ipairs({5,true,{},print}) do
        local ok,why=plain(bad);ctx.eq(ok,nil);ctx.eq(why,"text")
    end
    ctx.eq(select(2,plain()),"text")
    local before=issecretvalue
    issecretvalue=function(v) return v=="hidden" end
    local ok,why=plain("hidden")
    issecretvalue=before
    ctx.eq(ok,nil);ctx.eq(why,"protected")
end)

ct.test("plain text/a notice keeps the codes of the addon itself",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local source=assert(lib.RegisterNotices("Plain",{title="Plain",saved={}}))
    local title="|cffff0000"..lib.PlainText("A|nB").."|r"
    assert(source.Send({type="t",title=title}))
    ctx.advance(.1)
    ctx.eq(lib.notices.root.places.shared.rows[1].title:GetText(),"|cffff0000A||nB|r")
end)
