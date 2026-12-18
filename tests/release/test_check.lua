local ct=...
ct.test("native review fixture opens and dismisses both dialogs", {checkThat="missing"},function(ctx)
    ctx.slash("/lttcheck")
    local w=ctx.ns.check
    ctx.eq(w.frame:IsVisible(),true)
    for _,button in ipairs(w.buttons) do
        button:Click()
        local found=false
        for _,f in ipairs({w.frame:GetChildren()}) do
            if f:IsVisible() and f:GetFrameStrata()=="FULLSCREEN_DIALOG" then
                assert(f:GetHeight()<=UIParent:GetHeight())
                f:GetScript("OnKeyDown")(f,"ESCAPE")
                found=true
            end
        end
        assert(found)
    end
    w.Close();ctx.slash("/lttcheck")
    ctx.eq(w.frame:IsVisible(),true)
end)
