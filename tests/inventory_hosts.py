"""Validate staged ZIP inventories and actual LibStub versions from five real manifests."""
from pathlib import Path
from shutil import copytree
import os
import sys
from subprocess import check_output, run
from tempfile import TemporaryDirectory

from consumers import pins
from tools.inventory import CLIENTS, inventory, package, paths, libraries

projects = Path(sys.argv[1] if len(sys.argv) > 1 else "..")
hosts = {**pins, "CheckThat": ("checkthat", "0463d7ce929e0216084e0ee798d174b4da5d78a6")}  # v1.9.0
with TemporaryDirectory(dir=".") as temp:
    base = Path(temp)
    tests = base / "tests"
    tests.mkdir()
    (tests / "test_registry.lua").write_text('''local ct=...
ct.test("compare LibStub registrations with manifest",{checkThat="missing"},function(ctx)
    ctx.eq(LibStub.minor,2)
    for name,minor in pairs(ctx.ns.expected) do
        local _,active=LibStub:GetLibrary(name)
        ctx.eq(active,minor,name)
    end
    for name in LibStub:IterateLibraries() do
        assert(ctx.ns.expected[name],name)
    end
end)
''')
    for name, (repo,sha) in hosts.items():
        source = projects / ("wow-"+repo)
        run(["tar","-xf","-","-C",base],input=check_output(["git","-C",source,"archive",sha,name]),check=True)
        host=base/name
        records=inventory(host)
        assert records==inventory(host) and any(p["major"]=="CallbackHandler-1.0" for p in records)
        package(host,base/(name+".zip"))
        # Exercise the resolved library scripts in isolation from gameplay.
        probe=base/("Probe"+name)
        probe.mkdir()
        files=paths(host)
        copytree(host/"Libs",probe/"Libs")
        entries=",".join('["%s"]=%s'%(p["major"],p["minor"]) for p in records)
        (probe/"Expected.lua").write_text("local _,ns=...; ns.expected={"+entries+"}\n")
        for client,interface in CLIENTS.items():
            order=libraries(host,files,client,interface)
            (probe/f"{probe.name}_{client}.toc").write_text("\n".join([
                f"## Interface: {interface}",*order,"Expected.lua",""]))
        print(name, sha, entries, flush=True)
        run([os.environ.get("CT","ct"),"test",probe,"--tests",tests,"--client","both"],check=True)
