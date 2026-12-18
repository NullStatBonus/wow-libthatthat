"""Time two new projects, verify their ZIPs, then exercise both independent installs."""
import os
from pathlib import Path
from subprocess import check_output, run
import sys
from tempfile import TemporaryDirectory
from time import monotonic
from zipfile import ZipFile

from packages import clients
from tools.inventory import verify

ace = Path(sys.argv[1]).resolve()
sha = check_output(["git","rev-parse","HEAD"],text=True).strip()
ct = os.environ.get("CT","ct")
with TemporaryDirectory(dir=".") as tmp:
    root = Path(tmp)
    install = root / "install"
    for name in ("FirstThat","SecondThat"):
        start=monotonic()
        project=root/name
        run([sys.executable,"tools/starter.py",name,project,"--ace",ace,"--revision",sha],check=True)
        addon=project/name
        archive=project/(name+".zip")
        verify(addon,archive)
        with ZipFile(archive) as z:
            z.extractall(install)
        run([ct,"test",addon,"--tests",project/"tests","--client","both"],check=True)
        print(f"{name} generated, verified and tested in {monotonic()-start:.1f}s, {archive.stat().st_size} bytes",flush=True)
    driver=install/"StarterPair"
    driver.mkdir()
    for client,interface in clients.items():
        (driver/f"StarterPair_{client}.toc").write_text(
            f"## Interface: {interface}\n## Dependencies: FirstThat, SecondThat\n")
    tests=root/"pair"
    tests.mkdir()
    (tests/"test_pair.lua").write_text('''local ct=...
ct.test("independent generated addons", {checkThat="missing"},function(ctx)
    local ace=LibStub("AceAddon-3.0")
    local a,b=ace:GetAddon("FirstThat"),ace:GetAddon("SecondThat")
    assert(a.db~=b.db and FirstThatDB~=SecondThatDB)
    ctx.slash("/firstthat");ctx.slash("/secondthat")
    a.db.profile.greet=false
    ctx.eq(b.db.profile.greet,true)
    ctx.reload()
    local again=LibStub("AceAddon-3.0")
    ctx.eq(again:GetAddon("FirstThat").db.profile.greet,false)
    ctx.eq(again:GetAddon("SecondThat").db.profile.greet,true)
end)
''')
    run([ct,"test",driver,"--tests",tests,"--client","both"],check=True)
