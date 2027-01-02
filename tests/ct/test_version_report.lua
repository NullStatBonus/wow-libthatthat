-- #151: source= and sha256= read like the active copy, so the report also names them as embedded.
local ct=...
ct.test("version report/the embedded copy has clear names and the old fields stay",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local _,active=LibStub:GetLibrary("LibThatThat-1.0")
    local revision,sha=string.rep("a",40),string.rep("b",64)
    local report=assert(lib.VersionReport({{major="LibThatThat-1.0",minor=3,revision=revision,sha256=sha},{major="Gone-1.0",minor=1}}))
    ctx.eq(report,"LibThatThat-1.0 embedded=3 active="..active.." status=newer source="..revision.." sha256="..sha
        .." embeddedRevision="..revision.." embeddedSHA256="..sha.." activeSource=unknown\n"
        .."Gone-1.0 embedded=1 active=- status=missing source=unknown sha256=unknown"
        .." embeddedRevision=unknown embeddedSHA256=unknown activeSource=unknown")
end)
