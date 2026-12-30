local ct=...
-- CheckThat draws its Categories window with NewTracker. This runs the real window on this library.
ct.test("CheckThat expands a category in its own window without changing the current step",function(ctx)
    local ns=ctx.ns
    local function step(id)
        return {id=id,title="Step "..id,action={kind="manual",text="Look"},expect="Shown",verify={"player"}}
    end
    local plan={kind="plan",ct=1,addon="Example",title="Checklist",sections={}}
    for i=1,14 do
        plan.sections[i]={id="c"..i,title="Category "..i,steps={step("s"..i.."a"),step("s"..i.."b")}}
    end
    assert(ns.App.ImportPlan(assert(ns.Codec.Encode(plan))))
    local run=assert(ns.App.Start("Example"))
    local current=ns.Run.CurrentId(run)
    ns.Tracker.Show()
    ctx.advance(.1)
    local view=ns.Tracker.window
    local tracker=view.rows
    ctx.eq(#tracker.items,14)
    ctx.eq(tracker.scroll:GetVerticalScrollRange(),0)
    assert(tracker.Focus(1,"expand"))
    ctx.key(tracker.frame,"ENTER")
    ctx.eq(view.expanded.c1,true)
    ctx.ok(tracker.items[2].title:find("Step s1a",1,true),"the steps follow their category")
    ctx.ok(tracker.items[3].title:find("Step s1b",1,true))
    ctx.eq(ns.Run.CurrentId(run),current)
    ctx.click(tracker.rows[1].expand)
    ctx.eq(view.expanded.c1,nil)
    ctx.eq(#tracker.items,14)
    ctx.eq(ns.Run.CurrentId(run),current)
end)
