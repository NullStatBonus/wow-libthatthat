import tempfile
import unittest
from pathlib import Path
from hashlib import sha256
from subprocess import check_output
from unittest.mock import patch
from zipfile import ZipFile

from tools import embed, inventory


class InventoryTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = root = Path(tmp.name) / "Pilot"
        embed.stage(root, embed.bundle())
        self.handler = root / "Libs/CallbackHandler-1.0.lua"
        self.handler.write_text('local MAJOR, MINOR = "CallbackHandler-1.0", 8\n')
        (root / "Libs/LICENSE-Ace3.txt").write_text("License")
        (root / "Libs/VERSIONS.txt").write_text("Commit: " + "a"*40)
        (root / "Libs/inner.xml").write_text('<Ui><Script file="CallbackHandler-1.0.lua"/></Ui>')
        (root / "embeds.xml").write_text('<Ui><Include file="Libs\\inner.xml"/></Ui>')
        for client, interface in inventory.CLIENTS.items():
            toc = root / f"Pilot_{client}.toc"
            toc.write_text("\n".join([f"## Interface: {interface}", *embed.SCRIPTS,
                                      "embeds.xml" if client == "Vanilla" else "Libs/CallbackHandler-1.0.lua"]))
        self.toc = toc
        self.zip = root.parent / "addon.zip"

    def test_inventory(self):
        files = embed.bundle(self.root / "Libs")
        self.assertIn(b'CallbackHandler-1.0', files[embed.VERSIONS])
        self.assertIn(b'revision="aaaa', files[embed.VERSIONS])
        self.assertEqual(files, embed.bundle(self.root / "Libs"))
        (self.root / embed.VERSIONS).write_bytes(files[embed.VERSIONS])
        inventory.package(self.root, self.zip)
        inventory.verify(self.root, self.zip)
        self.handler.write_text(self.handler.read_text() + "-- changed")
        with self.assertRaises(ValueError):
            inventory.verify(self.root, self.zip)

    def test_ordinary_host_with_custom_loader(self):
        for name in ("Loader.lua", "Locales.lua", "Main.lua"):
            (self.root / name).write_text("local addon,ns=...")
        for toc in self.root.glob("*.toc"):
            toc.write_text(toc.read_text() + "\nLoader.lua\nLocales.lua\nMain.lua\n")
        (self.root / embed.VERSIONS).write_bytes(embed.bundle(self.root / "Libs")[embed.VERSIONS])
        inventory.package(self.root, self.zip)
        self.assertIsNone(inventory.inventory(self.root)[0]["revision"])

    def test_reject(self):
        original = self.toc.read_text()
        for text in (original.replace("CallbackHandler","callbackHandler"), original+"\nLibs/CallbackHandler-1.0.lua",
                     original.rsplit("\n",1)[0],original+"\n../outside.lua",original+"\nLibs/LibStub/LibStub.lua"):
            self.toc.write_text(text)
            with self.assertRaises(ValueError):
                inventory.modules(self.root)
        self.toc.write_text(original)
        (self.root / "embeds.xml").write_text('<Ui><Include file="embeds.xml"/></Ui>')
        with self.assertRaises(ValueError):
            inventory.modules(self.root)

    def test_host_before_modules(self):
        (self.root / "Main.lua").write_text('local addon=LibStub("AceAddon-3.0"):NewAddon(name)')
        for client, interface in inventory.CLIENTS.items():
            toc = self.root / f"Pilot_{client}.toc"
            before = toc.read_text()
            for offset in [1, 4]:
                with self.subTest(client=client, offset=offset):
                    lines = before.splitlines()
                    lines.insert(offset, "Main.lua")
                    toc.write_text("\n".join(lines))
                    with self.assertRaises(ValueError):
                        inventory.modules(self.root)
            toc.write_text(before)

    def test_preload_namespace_and_locales(self):
        (self.root / "Main.lua").write_text("local _, ns=...\nns.locale={}")
        for toc in self.root.glob("*.toc"):
            toc.write_text(toc.read_text().replace("Libs/LibStub", "Main.lua\nLibs/LibStub"))
        self.assertIn("CallbackHandler-1.0", inventory.modules(self.root))

    def test_foundry_catalog(self):
        self.assertEqual(inventory.FOUNDRY_VERSION, "v1.0.118")
        self.assertEqual(inventory.FOUNDRY_COMMIT, "c3766067807513133b16eabc926a46c128cc954c")
        self.assertEqual(set(inventory.FOUNDRY_PIN),
                         {"Foundry.lua", "Modules/Events.lua", "Modules/Lifecycle.lua", "LICENSE"})
        for digest in inventory.FOUNDRY_PIN.values():
            self.assertRegex(digest, r"^[0-9a-f]{64}$")

    def test_archive_mutations(self):
        (self.root / embed.VERSIONS).write_bytes(embed.bundle(self.root / "Libs")[embed.VERSIONS])
        files = dict(inventory.shipping(self.root))
        for target, replacement in (("Libs/LibStub/LibStub.lua", b"tampered"),
                                    ("Libs/CallbackHandler-1.0.lua", None),
                                    ("Libs/LICENSE-Ace3.txt", None),
                                    ("Pilot_Camelot.toc", b"## Interface: 11509")):
            with self.subTest(target=target), ZipFile(self.zip, "w") as archive:
                for name,path in files.items():
                    if name != "Pilot/"+target:
                        archive.write(path,name)
                    elif replacement:
                        archive.writestr(name,replacement)
            with self.assertRaises(ValueError):
                inventory.verify(self.root,self.zip)

    def test_unexpected_member(self):
        (self.root / embed.VERSIONS).write_bytes(embed.bundle(self.root / "Libs")[embed.VERSIONS])
        with ZipFile(self.zip, "w") as archive:
            archive.writestr("Pilot/tests/dev.lua", b"test")
        with self.assertRaises(ValueError):
            inventory.verify(self.root,self.zip)


class StarterInventoryTests(unittest.TestCase):
    """Exercise metadata with synthetic releases. The starter suite also uses the real pins."""
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name) / "Pilot"
        self.archive = self.root.parent / "Pilot.zip"
        self.revision = check_output(["git", "rev-parse", "HEAD"], cwd=embed.ROOT, text=True).strip()
        embed.stage(self.root, embed.bundle(revision=self.revision))
        self.ace = {"LICENSE-Ace3.txt": b"ace license"}
        for name in ["CallbackHandler-1.0", "AceDB-3.0", "AceAddon-3.0", "AceEvent-3.0"]:
            self.ace[f"{name}/{name}.lua"] = f'local MAJOR,MINOR="{name}",1\n'.encode()
            self.ace[f"{name}/{name}.xml"] = f'<Ui><Script file="{name}.lua"/></Ui>'.encode()
        self.foundry = {"LICENSE": b"foundry license", "Foundry.lua": b"local API_VERSION = 7\n",
                        "Modules/Events.lua": b"local API_VERSION = 2\n",
                        "Modules/Lifecycle.lua": b"local API_VERSION = 4\n"}
        for name, files in [("ACE_PIN", self.ace), ("FOUNDRY_PIN", self.foundry)]:
            pins = patch.object(inventory, name, {k: sha256(v).hexdigest() for k, v in files.items()})
            pins.start()
            self.addCleanup(pins.stop)

    def write(self, name, raw):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
        return path

    def generate(self, preset="native", events=False):
        order = list(embed.SCRIPTS)
        if preset != "tracker":
            names = ["CallbackHandler-1.0", "AceDB-3.0"]
            if preset == "ace3":
                names.append("AceAddon-3.0")
                if events:
                    names.append("AceEvent-3.0")
            for name in names:
                for ext in ("lua", "xml"):
                    rel = f"{name}/{name}.{ext}"
                    self.write("Libs/" + rel, self.ace[rel])
                order.append(f"Libs/{name}/{name}.xml")
            self.write("Libs/LICENSE-Ace3.txt", self.ace["LICENSE-Ace3.txt"])
            self.write("Libs/VERSIONS.txt", f"Ace3\nCommit: {inventory.ACE_COMMIT}\n".encode())
        if preset == "foundry":
            for name, raw in self.foundry.items():
                self.write("Libs/Foundry-1.0/" + name, raw)
                if name.endswith(".lua"):
                    order.append("Libs/Foundry-1.0/" + name)
            self.write("Libs/Foundry-1.0/VERSIONS.txt",
                       f"Foundry {inventory.FOUNDRY_VERSION}\nCommit: {inventory.FOUNDRY_COMMIT}\n".encode())
        for name in ("Locales.lua", "ProfileActions.lua", "Main.lua"):
            if name == "ProfileActions.lua" and preset == "tracker":
                continue
            self.write(name, b"local _,ns=...")
            order.append(name)
        loader = "native" if preset == "tracker" else preset
        self.write("Loader.lua", (embed.ROOT / "samples/starter/loaders" / f"{loader}.lua").read_bytes())
        order.append("Loader.lua")
        self.tocs = []
        for client, interface in inventory.CLIENTS.items():
            header = [f"## Interface: {interface}", f"## X-LTT-Starter: {preset}",
                      f"## X-LTT-Events: {str(events).lower()}"]
            if preset != "tracker":
                header.append("## SavedVariables: PilotDB")
            self.tocs.append(self.write(f"Pilot_{client}.toc", "\n".join(header + order).encode()))
        if preset != "tracker":
            self.write(embed.VERSIONS, embed.bundle(self.root / "Libs", self.revision)[embed.VERSIONS])

    def reject(self, path, raw):
        old = path.read_bytes()
        try:
            path.write_bytes(raw)
            with self.assertRaises(ValueError):
                inventory.package(self.root, self.archive)
            self.assertFalse(self.archive.exists())
        finally:
            path.write_bytes(old)

    def test_expanded_order_and_evidence(self):
        self.generate()
        toc = self.tocs[0]
        self.write("host.xml", b'<Ui><Include file="inner.xml"/></Ui>')
        inner = self.write("inner.xml", b'<Ui><Script file="Main.lua"/><Script file="Loader.lua"/></Ui>')
        toc.write_text(toc.read_text().replace("Main.lua\nLoader.lua", "host.xml"))
        self.assertEqual(inventory.inventory(self.root)[-1]["major"], "AceDB-3.0")
        evidence = inventory.startup_evidence(self.root)
        self.assertFalse(evidence["events"])
        self.assertEqual(evidence["preset"], "native")
        self.assertEqual(evidence["scripts"]["Vanilla"], evidence["scripts"]["Camelot"])
        self.assertEqual(evidence["scripts"]["Vanilla"][-5:],
                         ["Libs/AceDB-3.0/AceDB-3.0.lua", "Locales.lua", "ProfileActions.lua", "Main.lua", "Loader.lua"])
        self.reject(inner, b'<Ui><Script file="Loader.lua"/><Script file="Main.lua"/></Ui>')
        self.reject(inner, b'<Ui><Script>print("oops")</Script><Script file="Main.lua"/><Script file="Loader.lua"/></Ui>')
        self.reject(toc, toc.read_bytes().replace(b"host.xml", b"").replace(
            b"Libs/LibStub", b"host.xml\nLibs/LibStub"))
        self.reject(toc, toc.read_bytes().replace(b"host.xml", b"Main.lua"))

    def test_tracker_has_no_database(self):
        self.generate("tracker")
        inventory.inventory(self.root)
        for toc in self.tocs:
            self.reject(toc, toc.read_bytes() + b"\n## SavedVariables: PilotDB")
        for toc in self.tocs:
            toc.write_text(toc.read_text().replace("Events: false", "Events: true"))
        with self.assertRaises(ValueError):
            inventory.inventory(self.root)

    def test_both_manifests_cannot_agree_on_wrong_state(self):
        self.generate()
        old = [toc.read_bytes() for toc in self.tocs]
        for replacement in (b"\n##  SavedVariables: OtherDB", b"\n## Interface: 120000"):
            for toc, text in zip(self.tocs, old):
                toc.write_bytes(text + replacement)
            with self.assertRaises(ValueError):
                inventory.inventory(self.root)

    def test_ace_event_choice_and_manifest_consistency(self):
        self.generate("ace3", True)
        self.assertEqual(inventory.inventory(self.root)[-1]["major"], "AceEvent-3.0")
        for toc in self.tocs:
            raw = toc.read_bytes()
            for before, after in [(b"Events: true", b"Events: false"), (b"ace3", b"native"),
                                  (b"## X-LTT-Events: true", b""), (b"PilotDB", b"OtherDB"),
                                  (b"Main.lua\nLoader.lua", b"Loader.lua\nMain.lua")]:
                self.reject(toc, raw.replace(before, after))
        for toc in self.tocs:
            toc.write_text(toc.read_text().replace("Events: true", "Events: false"))
        with self.assertRaises(ValueError):
            inventory.inventory(self.root)

    def test_stale_metadata_and_licenses(self):
        self.generate()
        for file in ("Libs/LICENSE-Ace3.txt", "Libs/VERSIONS.txt", "Libs/LibThatThat-1.0/LICENSE",
                     "Libs/AceDB-3.0/AceDB-3.0.lua", "Libs/CallbackHandler-1.0/CallbackHandler-1.0.xml"):
            with self.subTest(file=file):
                self.reject(self.root / file, b"")
        for toc in self.tocs:
            toc.write_text("\n".join(l for l in toc.read_text().splitlines() if not l.startswith("## X-LTT-")))
        with self.assertRaises(ValueError):
            inventory.inventory(self.root)

    def test_rewritten_runtime_and_metadata(self):
        self.generate("foundry")
        runtime = self.root / embed.PREFIX / embed.LUA
        metadata = self.root / embed.VERSIONS
        original = sha256(runtime.read_bytes()).hexdigest()
        runtime.write_bytes(runtime.read_bytes() + b"\n-- changed runtime\n")
        self.reject(metadata, metadata.read_text().replace(original, sha256(runtime.read_bytes()).hexdigest()).encode())

    def test_missing_or_unresolvable_ltt_revision(self):
        self.generate("tracker")
        metadata = self.root / embed.VERSIONS
        source = metadata.read_text()
        self.reject(metadata, source.replace(f', revision="{self.revision}"', "").encode())
        for wrong in ("0" * 40, self.revision.upper(), self.revision[:8]):
            self.reject(metadata, source.replace(self.revision, wrong).encode())

    def test_embed_updates_an_addon_that_grew_from_the_starter(self):
        self.generate()
        self.write("Engine.lua", b"local _,ns=...")
        for toc in self.tocs:
            toc.write_bytes(toc.read_bytes().replace(b"\nMain.lua", b"\nEngine.lua\nMain.lua"))
        loader = self.root / "Loader.lua"
        loader.write_bytes(loader.read_bytes() + b"\n-- changed by the addon\n")
        with self.assertRaises(ValueError):
            inventory.inventory(self.root)
        text = embed.bundle(self.root / "Libs", self.revision)[embed.VERSIONS].decode()
        for name in ("CallbackHandler-1.0", "AceDB-3.0"):
            self.assertRegex(text, f'major="{name}".*revision="{inventory.ACE_COMMIT}"')

    def test_bootstrap_must_match_declared_preset(self):
        self.generate("foundry")
        for wrong in ("ace3", "native"):
            self.reject(self.root / "Loader.lua", (embed.ROOT / "samples/starter/loaders" / f"{wrong}.lua").read_bytes())

    def test_foundry_release_identity_and_actual_contents(self):
        self.generate("foundry")
        pins = inventory.inventory(self.root)[-3:]
        self.assertEqual([(p["major"], p["minor"]) for p in pins],
                         [("Foundry-1.0", 7), ("Foundry-1.0.Events", 2), ("Foundry-1.0.Lifecycle", 4)])
        self.assertTrue(all(p["revision"] == inventory.FOUNDRY_COMMIT for p in pins))
        versions = self.root / embed.VERSIONS
        self.reject(versions, versions.read_bytes().replace(b"Foundry-1.0.Events", b"Missing"))
        for rel in [*self.foundry, "VERSIONS.txt"]:
            path = self.root / "Libs/Foundry-1.0" / rel
            self.reject(path, path.read_bytes() + b"unverified\n")
        self.write("Libs/Foundry-1.0/Modules/DB.lua", b"-- not needed")
        with self.assertRaises(ValueError):
            inventory.inventory(self.root)
