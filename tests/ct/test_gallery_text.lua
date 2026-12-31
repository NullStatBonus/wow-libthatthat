local ct=...
local function fixture()
    local parent=CreateFrame("Frame",nil,UIParent)
    parent:SetSize(380,330)
    parent:SetPoint("CENTER")
    return LibStub("LibThatThat-1.0"),parent
end

ct.test("multiline history preserves selection on redraw, ignores edits and clamps on shrink",function(ctx)
    local lib,p=fixture()
    local text=string.rep("Moonwake Pier\n",50)
    local tab,escaped,alpha=0,0,.6
    local v=assert(lib.NewMultiline(p,{mode="history",height=90,get=function() return text end,
        textAlpha=function() return alpha end,nextField=function(step) tab=step end,
        escape=function() escaped=escaped+1 end}))
    ctx.eq(v.Refresh(300),90)
    ctx.eq(v.edit:GetHeight()%1,0)
    ctx.eq(v.edit:GetText(),text)
    ctx.eq(v.edit:GetAlpha(),alpha)
    ctx.ok(v.SelectAll())
    local changes=0
    v.edit:HookScript("OnTextChanged",function() changes=changes+1 end)
    v.edit:SetCursorPosition(3)
    v.edit:HighlightText(0,3)
    alpha=1
    v.Refresh(300)
    ctx.eq(changes,0)
    ctx.eq(v.edit:GetCursorPosition(),3)
    ctx.eq(v.edit:GetAlpha(),1)
    v.scroll:SetVerticalScroll(64)
    text=text.."Amberfin\n"
    v.Refresh(300)
    ctx.eq(v.scroll:GetVerticalScroll(),64)
    ctx.type(v.edit,"unwanted")
    ctx.eq(v.edit:GetText(),text)
    v.edit:GetScript("OnTabPressed")(v.edit)
    ctx.eq(tab,1)
    ctx.modifier("shift",true)
    ctx.ok(v.Focus())
    v.edit:GetScript("OnTabPressed")(v.edit)
    ctx.modifier("shift",false)
    ctx.eq(tab,-1)
    ctx.ok(v.Focus())
    v.edit:GetScript("OnEscapePressed")(v.edit)
    ctx.eq(escaped,1)
    ctx.ok(not v.edit:HasFocus())
    text=""
    v.Refresh(300)
    ctx.eq(v.scroll:GetVerticalScroll(),0)
    ctx.eq(v.edit:GetText(),"")
    p:Hide()
end)

ct.test("inline history composes with the outer NewWindow scroll and measures its rows",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local text=string.rep("Amberfin\n",60)
    local v
    local w=assert(lib.NewWindow({title="Journal",width=520,height=350,render=function(body,width)
        v=v or assert(lib.NewMultiline(body,{mode="history",get=function() return text end}))
        v.frame:SetPoint("TOPLEFT")
        return v.Refresh(width)
    end}))
    w.Open()
    ctx.ok(w.body:GetHeight()>w.scroll:GetHeight())
    w.scroll:SetVerticalScroll(43)
    text=text.."New catch"
    w.Refresh()
    ctx.eq(w.scroll:GetVerticalScroll(),43)
    text=""
    w.Refresh()
    ctx.eq(w.scroll:GetVerticalScroll(),0)
    ctx.ok(w.body:GetHeight()>0)
    w.Close()
end)

local function options()
    return {mode="paste",maxBytes=10,limitReason="Too large",invalidReason="Invalid list",
        submitTitle="Import",cancelTitle="Cancel",validate=function(text)
            if text=="bad" then return false,"Unknown item" end
            return true,string.rep("Line\n",25)
        end,commit=function() end}
end

ct.test("multiline paste uses byte bounds, never commits on validation or refresh and cancels drafts",function(ctx)
    local lib,p=fixture()
    local o=options()
    local calls,validated,cancelled=0,0,0
    local validate=o.validate
    o.validate=function(text) validated=validated+1; return validate(text) end
    o.commit=function() calls=calls+1 end
    o.cancel=function() cancelled=cancelled+1 end
    local v=assert(lib.NewMultiline(p,o))
    v.frame:SetPoint("TOPLEFT") -- a scroll frame without a place has no range
    local h=v.Refresh(270)
    ctx.ok(h>100 and h<300)
    ctx.ok(not v.submit:IsEnabled())
    local large=string.rep("É",6)
    v.SetDraft(large)
    ctx.eq(v.Draft(),large)
    ctx.eq(v.preview:GetText(),o.limitReason)
    ctx.eq(validated,0)
    ctx.ok(not v.Submit())
    v.SetDraft("")
    ctx.type(v.edit,"bad")
    ctx.eq(v.preview:GetText(),"Unknown item")
    ctx.ok(not v.submit:IsEnabled())
    ctx.ok(not v.Submit())
    v.Refresh(180)
    ctx.eq(v.Draft(),"bad")
    ctx.eq(calls,0)
    ctx.click(v.cancel)
    ctx.eq(v.Draft(),"")
    ctx.eq(cancelled,1)
    v.SetDraft("Tin")
    ctx.advance(.05)
    ctx.ok(v.previewScroll:GetVerticalScrollRange()>0)
    -- The event for the addon's own text arrives late and changes nothing.
    local checks=validated
    v.edit:GetScript("OnTextChanged")(v.edit,false)
    ctx.eq(validated,checks);ctx.eq(v.Draft(),"Tin")
    local height=v.Refresh(270)
    ctx.eq(height,h)
    v.edit:GetScript("OnEscapePressed")(v.edit)
    ctx.eq(v.Draft(),"")
    ctx.eq(v.previewScroll:GetVerticalScroll(),0)
    ctx.eq(cancelled,2)
    ctx.eq(calls,0)
    p:Hide()
end)

ct.test("paste in NewForm rechecks host policy and commits exact UTF-8 once",function(ctx)
    local lib,p=fixture()
    local o=options()
    local calls,received,v,allowed=0,nil,nil,true
    o.validate=function() return allowed,"Review" end
    o.commit=function(text)
        calls=calls+1
        received=text
        ctx.ok(not v.Submit())
    end
    local form=assert(lib.NewForm(p,{{create=function(parent)
        v=assert(lib.NewMultiline(parent,o))
        return v
    end}}))
    form.Refresh(300)
    local draft=" É\nÉÉÉ"
    v.SetDraft(draft)
    ctx.eq(v.Draft(),draft)
    ctx.ok(v.submit:IsEnabled())
    allowed=false
    ctx.ok(not v.Submit())
    ctx.eq(calls,0)
    allowed=true
    form.Refresh(250)
    ctx.eq(calls,0)
    ctx.click(v.submit)
    ctx.eq(calls,1)
    ctx.eq(received,draft)
    ctx.eq(v.Draft(),"")
    ctx.ok(not v.Submit())
    v.SetDraft("second")
    v.frame:Hide()
    ctx.eq(v.Draft(),"")
    ctx.eq(calls,1)
    p:Hide()
end)

ct.test("multiline paste fails closed on bad hosts and rejected commits retain the exact draft",function(ctx)
    local lib,p=fixture()
    ctx.ok(not lib.NewMultiline(p,{mode="history"}))
    ctx.ok(not lib.NewMultiline(p,{mode="paste"}))
    local o=options()
    local calls=0
    o.validate=function(text)
        if text=="fail" then error("private content") end
        return true,"Ready"
    end
    o.commit=function() calls=calls+1; return false end
    local v=assert(lib.NewMultiline(p,o))
    v.Refresh(220)
    v.SetDraft("fail")
    ctx.eq(v.preview:GetText(),o.invalidReason)
    ctx.ok(not v.Submit())
    ctx.ok(not v.SetDraft("a\0b"))
    v.SetDraft("valid")
    v.Refresh(220,"Profile locked")
    ctx.ok(not v.Submit())
    ctx.eq(calls,0)
    v.Refresh(220)
    ctx.click(v.submit)
    ctx.eq(calls,1)
    ctx.eq(v.Draft(),"valid")
    ctx.eq(v.preview:GetText(),o.invalidReason)
    p:Hide()
end)

ct.test("validation cannot submit a cleared, substituted or nested draft",function(ctx)
    local lib,p=fixture()
    local o=options()
    local v,action,calls=nil,nil,0
    o.validate=function(value)
        local fn=action
        action=nil
        if fn then fn() end
        return true,"Review "..value
    end
    o.commit=function(value)
        calls=calls+1
        ctx.eq(value,"Étoffe")
    end
    v=assert(lib.NewMultiline(p,o))
    v.Refresh(230)
    action=function() v.Submit() end
    v.SetDraft("Étoffe")
    ctx.eq(calls,0)
    action=function() v.Submit() end
    v.Refresh(240)
    ctx.eq(calls,0)
    ctx.eq(v.edit:GetText(),v.Draft())
    action=function() v.Submit() end
    assert(v.Submit())
    ctx.eq(calls,1)
    v.SetDraft("Tin")
    action=function() v.frame:Hide() end
    ctx.ok(not v.Submit())
    ctx.eq(calls,1)
    v.frame:Show()
    v.SetDraft("Tin")
    action=function() v.SetDraft("Iron") end
    ctx.ok(not v.Submit())
    ctx.eq(calls,1)
    ctx.eq(v.Draft(),"Iron")
    ctx.ok(not v.SetDraft("Tin\0invalid"))
    ctx.ok(not v.Submit())
    ctx.eq(calls,1)
    p:Hide()
end)
