-- Model AceGUI's shared pool, AddChild ordering, recursive Hide and native edit scripts.
local function pool()
    local gui = {free={}, live={}, created=0, released=0}
    local function hit(name)
        if gui.fail == name then error(name) end
    end
    local function original() end
    local function edit()
        local raw = {scripts={OnEscapePressed=original, OnTextChanged=original}}
        function raw:GetScript(k) return self.scripts[k] end
        function raw:SetScript(k, v) self.scripts[k]=v end
        return raw
    end
    function gui:Create(kind)
        hit(kind)
        local w = self.free[kind] or {type=kind, children={}}
        self.free[kind],self.live[w] = nil,true
        self.created=self.created+1
        if kind=="Frame" then
            function w:SetTitle(s) self.title=s end
            function w:SetStatusText(s) self.hint=s end
            function w:SetWidth(n) self.width=n end
            function w:SetHeight(n) self.height=n end
            function w:SetLayout(s) self.layout=s end
            function w:SetCallback(k,f) self[k]=f end
            function w:AddChild(child)
                hit("before")
                self.children[1]=child
                hit("after")
            end
            self.frame=w
        else
            local key = kind=="EditBox" and "editbox" or "editBox"
            w[key]=w[key] or edit()
            function w:SetLabel(s) self.label=s end
            function w:DisableButton(b) self.disabled=b end
            function w:SetMaxLetters(n) self.limit=n end
            function w:SetText(s)
                self.text=gui.fail=="truncate" and s:sub(1,2) or s
                local changed=self[key].scripts.OnTextChanged
                if changed then changed(self[key], false) end
            end
            function w:GetText() hit("read");return self.text end
            function w:SetFocus() hit("focus");self.focus=true end
            function w:HighlightText() assert(self.focus);self.selected=self.text end
            self.box,self.raw=w,w[key]
        end
        return w
    end
    function gui:Release(w)
        assert(self.live[w], "double release")
        self.live[w]=nil
        self.released=self.released+1
        if w.OnClose then w:OnClose();w.OnClose=nil end
        if w.children[1] then self:Release(w.children[1]);w.children[1]=nil end
        if w.type~="Frame" then
            local raw=w.editbox or w.editBox
            assert(raw.scripts.OnEscapePressed==original and raw.scripts.OnTextChanged==original)
            assert(not raw.scripts.OnEnterPressed and w.text=="")
            w.selected,w.focus=nil,nil
        end
        self.free[w.type]=w
    end
    function gui:clean()
        assert(self.created==self.released and not next(self.live))
    end
    return gui
end

local hint="Press Ctrl+A to select everything, then Ctrl+C to copy."
local cases={
    {"Closest Vendor","diagnostics","bags=0 durability=87% ammo=bullet:2541"},
    {"Don't Do That","diagnostics","Aspect of the Beast · Rank 1\n68s 40c"},
    {"KeepThat","quick","|Hitem:12360|h[Arcanite Bar]|h"},
    {"SellThat","diagnostics",""},
    {"CheckThat","export","ct: 1\nkind: results\n"..string.rep("  - café  中文\r\n",5000)},
}

local function exercise(lib)
    assert(not lib.NewCopyWindow(nil) and not lib.NewCopyWindow({Create=error}))
    -- Host allowlist. Only the version inventory and reviewed issue summary
    -- enter this copy slot, even when a local report changes during review.
    local source={player="Mira-Test",profile="Private Alt",history={"hidden note"},
        chat="Local reply",evidence="confirm: declined",summary="No active alert",
        pins={{major="LibThatThat-1.0",minor=12,owner="Mira-Test"}}}
    local function preview()
        return source.summary.."\\n"..assert(lib.VersionReport(source.pins))
    end
    local shown=preview()
    for _,value in ipairs({source.player,source.profile,source.history[1],source.chat,source.evidence}) do
        assert(not shown:find(value,1,true))
    end
    source.summary="Later event"
    local report=pool()
    local slot=lib.NewCopyWindow(report)
    assert(slot.Show("diagnostics","Support",shown,hint))
    assert(report.box.selected==shown and report.box.selected~=preview())
    assert(slot.Close())
    report:clean()
    for _,entry in ipairs(cases) do
        local gui=pool()
        local c=assert(lib.NewCopyWindow(gui))
        local title,kind,text=unpack(entry)
        assert(c.Show(kind,title,text,hint))
        local f,b,raw=gui.frame,gui.box,gui.raw
        assert(f.layout=="Fill" and f.title==title and f.hint==hint)
        assert(f.width==(kind=="quick" and 440 or 640) and f.height==(kind=="quick" and 200 or 460))
        assert(b.label=="" and b.disabled and b.limit==0 and b.selected==text)
        assert(b.type==(kind=="quick" and "EditBox" or "MultiLineEditBox"))
        b:SetText("edited");assert(b.text==text and b.selected==text)
        assert(not c.Show("unknown",title,text,hint))
        assert(not c.Show("quick",title,"two\nlines",hint))
        assert(not c.Show(kind,"",text,hint) and not c.Show(kind,title,{},hint))
        assert(not c.Show(kind,title,"bad\0data",hint) and not c.Show(kind,title,text,nil))
        assert(gui.created==2 and gui.released==0)
        local lateClose,lateEdit=f.OnClose,raw.scripts.OnTextChanged
        assert(c.Show(kind,title,"replacement",hint))
        assert(gui.frame==f and gui.box==b and gui.released==2)
        lateClose();lateEdit()
        assert(b.text=="replacement" and gui.live[f])
        raw.scripts.OnEscapePressed()
        assert(not gui.live[f] and c.Close())
        gui:clean()
        assert(c.Show(kind,title,text,hint))
        if kind=="quick" then raw.scripts.OnEnterPressed() else f:OnClose() end
        gui:clean()
    end
    local gui=pool()
    local a,b=lib.NewCopyWindow(gui),lib.NewCopyWindow(gui)
    assert(a.Show("diagnostics","CV","a",hint))
    local first=gui.frame
    assert(b.Show("export","CT","b",hint))
    assert(a.Close() and gui.live[gui.frame] and not gui.live[first] and gui.box.text=="b")
    assert(b.Close());gui:clean()
    assert(a.Show("diagnostics","Report","original",hint))
    gui.fail="read"
    gui.box:SetText("tampered")
    gui:clean()
    gui.fail=nil
    for _,fault in ipairs({"Frame","MultiLineEditBox","before","after","focus","truncate"}) do
        gui.fail=fault
        local ok,reason=a.Show("diagnostics","Report","secret",hint)
        assert(not ok and reason)
        gui:clean()
        gui.fail=nil
        assert(a.Show("quick","Retry","ok",hint) and a.Close())
        gui:clean()
    end
end
return exercise,pool
