import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from tools.campanhas import transfer
from build import install, NAME, MODULES, configure, preflight


class TestOffline(unittest.TestCase):
    def test_install_restore(self):
        with TemporaryDirectory() as root:
            target = Path(root)
            active = target / "scripts/.data/leonida_outbreak.json"
            active.parent.mkdir(parents=True)
            raw = b'{"outbreak1":{"schema":1,"day":1,"members":[]}}'
            active.write_bytes(raw)
            for path in ["vise.ini","plugins/vise-luau.asi","plugins/vise-menu.asi",
                         *(f"scripts/lib/{m}.luau" for m in MODULES)]:
                (target/path).parent.mkdir(exist_ok=True,parents=True)
                (target/path).touch()
            install(target,{NAME+".luau":b"first"})
            install(target,{NAME+".luau":b"second"})
            self.assertTrue(list(target.glob("outbreak-backup/before-*/*.json")))
            transfer(target,1,False)
            active.write_bytes(b"damaged")
            with self.assertRaises(ValueError):
                transfer(target,1,False)
            transfer(target,1,True)
            self.assertEqual(active.read_bytes(),raw)
            self.assertEqual(next(active.parent.glob("*.bak")).read_bytes(),b"damaged")


    def test_config_scope_and_reinstall(self):
        original = b"\xef\xbb\xbf[other]\r\nmax_storage_bytes = 1\r\n[luau]\r\n  max_source_bytes = 800000 ; keep\r\n  max_storage_bytes=1024 ; raise\r\n"
        result = configure(original)
        self.assertEqual(result, original.replace(b"1024",b"262144"))
        self.assertEqual(configure(result),result)
        self.assertIn(b"[luau]\nmax_source_bytes",configure(b"[luau]"))

    def test_install_rollback(self):
        from unittest.mock import patch
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            for name in ["vise.ini","plugins/vise-luau.asi","plugins/vise-menu.asi",
                         *(f"scripts/lib/{m}.luau" for m in MODULES)]:
                path = root/name
                path.parent.mkdir(exist_ok=True,parents=True)
                path.touch()
            ui = root/"scripts/lib/ui_kit.luau"
            ui.write_text('local example = require("ui_kit_missing")')
            with self.assertRaisesRegex(ValueError,"ui_kit_missing"):
                preflight(root)
            ui.write_text("")
            script = root/"scripts"/(NAME+".luau")
            script.write_bytes(b"old")
            previous = Path.replace
            def fail_write(src,dest):
                if dest == script:
                    raise PermissionError("locked")
                return previous(src,dest)
            with patch.object(Path,"replace",fail_write):
                with self.assertRaises(PermissionError):
                    install(root,{NAME+"/radio/1.wav":b"new",NAME+".luau":b"update"})
            self.assertEqual(script.read_bytes(),b"old")
            self.assertEqual((root/"vise.ini").read_bytes(),b"")
            self.assertFalse((root/"scripts"/NAME/"radio/1.wav").exists())
            self.assertFalse(list(root.rglob("*.outbreak-tmp")))

    def test_backup_banks(self):
        import json
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            path = root/"scripts/.data/leonida_outbreak.json"
            path.parent.mkdir(parents=True)
            data = {"lo_2_garage_1": {"LO-1": {}, "LO-2": {}}}
            data["outbreak1"] = {"schema": 2, "day": 30, "members": [], "campaign": {
                "bank": 2, "pages": {"garage": 1, "fallen": 0, "depots": 0},
                "entries": {"garage": 2, "fallen": 0, "depots": 0}}}
            path.write_text(json.dumps(data))
            transfer(root, 2, False)
            data["outbreak1"]["schema"] = 3
            data["outbreak1"]["campaign"]["regionPage"] = True
            data["lo_2_regions"] = [{} for _ in range(7)]
            for name in ("survival", "cane", "bag", "mycar", "stash", "locker", "safehouse", "mycar_fuel", "config"):
                data["lo_2_state_"+name] = ({"items": []} if name in ("bag","stash","locker")
                    else {} if name in ("config","survival") else False)
            path.write_text(json.dumps(data))
            transfer(root, 3, False)
            slot = root/"outbreak-backup/campanha-3.json"
            good = path.read_bytes()
            for key in ("lo_2_state_bag", "lo_2_regions", "lo_2_garage_1"):
                altered = dict(data)
                del altered[key]
                slot.write_text(json.dumps(altered))
                with self.assertRaises(ValueError):
                    transfer(root, 3, True)
                self.assertEqual(good, path.read_bytes())
            del data["lo_2_garage_1"]["LO-2"]
            slot.write_text(json.dumps(data))
            with self.assertRaises(ValueError):
                transfer(root, 3, True)
            self.assertEqual(good, path.read_bytes())


class TestPackage(unittest.TestCase):
    def test_private_bundle(self):
        import subprocess
        import sys
        import zipfile
        from tools.pacote import package
        from build import OUT
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            archive = root / "local.zip"
            package(archive)
            contents = root / "package"
            with zipfile.ZipFile(archive) as z:
                self.assertIsNone(z.testzip())
                z.extractall(contents)
            target = root / "vodka"
            for name in ["vise.ini", "plugins/vise-luau.asi", "plugins/vise-menu.asi",
                         *(f"scripts/lib/{m}.luau" for m in MODULES)]:
                path = target / name
                path.parent.mkdir(exist_ok=True, parents=True)
                path.touch()
            cmd = [sys.executable, str(contents / "instalar.py"), str(target)]
            subprocess.run(cmd, cwd=root, check=True)
            for path in (contents / "scripts").rglob("*"):
                if path.is_file():
                    self.assertEqual(path.read_bytes(), (target / path.relative_to(contents)).read_bytes())
            from build import ANIM
            import wave
            self.assertEqual((contents / ANIM).read_bytes(), (target / ANIM).read_bytes())
            self.assertTrue((target / ANIM).read_bytes().startswith(b"RSC8"))
            for i in range(1, 10):
                with wave.open(str(target/"scripts"/NAME/f"radio/{i}.wav")) as w:
                    self.assertEqual((w.getnchannels(), w.getframerate(), w.getsampwidth()), (1,22050,2))
                    self.assertGreater(w.getnframes(), 22050)
            script = NAME + ".luau"
            (contents / "scripts" / script).write_bytes(b"bad")
            result = subprocess.run(cmd, cwd=root, capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(b"SHA-256", result.stderr)
            self.assertEqual((OUT / script).read_bytes(), (target / "scripts" / script).read_bytes())


class TestCatalog(unittest.TestCase):
    def test_extensions(self):
        import json
        from build import ROOT
        from catalog import catalog
        with TemporaryDirectory() as tmp:
            folder = Path(tmp)
            (folder / "scenes.json").write_bytes((ROOT / "content/scenes.json").read_bytes())
            base = json.loads((ROOT / "content/calls.json").read_text())
            for label, scene, count in [("Novo", 15, 5), ("Duplicado", 0, 15),
                                         ("Teste", 1, True), ('Unsafe"', 2, 10)]:
                rows = base + [[label, 1, scene, "defender", count]]
                (folder / "calls.json").write_text(json.dumps(rows))
                if label == "Novo":
                    self.assertIn('"Novo"', catalog(folder))
                else:
                    with self.assertRaises(ValueError):
                        catalog(folder)


class TestRelease(unittest.TestCase):
    def test_release_does_not_bundle_upstream(self):
        import subprocess
        import sys
        import zipfile
        from tools.release import package
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            path = root/"release.zip"
            package(path)
            with zipfile.ZipFile(path) as archive:
                self.assertIsNone(archive.testzip())
                self.assertTrue(all(not f.startswith(("build/", "scripts/")) for f in archive.namelist()))
                self.assertFalse(any(f.endswith((".exe", ".asi", ".png", ".dll")) for f in archive.namelist()))
                self.assertEqual(9, sum(f.endswith(".wav") for f in archive.namelist()))
                archive.extractall(root)
            (root/"assets/radio/1.wav").write_bytes(b"bad")
            result = subprocess.run([sys.executable, root/"instalar.py", root], capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(b"assets/radio/1.wav",result.stderr)
