local ct=...
ct.test("CheckThat category expansion delegates to its existing tracker",function(ctx)
    local ns=ctx.ns
    local categories,selected,expanded={},nil,nil
    for i=1,14 do categories[i]={id="category"..i,title="Category "..i,secondary={title="+"}} end
    local tracker=LibStub("LibThatThat-1.0").NewTracker(UIParent,{
        rowHeight=20,search=false,items=function()return categories end,
        select=function(id)selected=id end,
        secondary=function(id)
            ns.Tracker.ToggleSteps({id=id})
            expanded=id
        end})
    assert(tracker.Refresh(380,280))
    ctx.eq(tracker.scroll:GetVerticalScrollRange(),0)
    assert(tracker.Focus(14,true))
    tracker.frame:GetScript("OnKeyDown")(tracker.frame,"ENTER")
    ctx.eq(expanded,"category14")
    ctx.eq(selected,nil)
end)
