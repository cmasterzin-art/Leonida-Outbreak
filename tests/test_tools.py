import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from tools.campanhas import transfer
from build import install, NAME


class TestOffline(unittest.TestCase):
    def test_install_restore(self):
        with TemporaryDirectory() as root:
            target = Path(root)
            active = target / "scripts/.data/leonida_outbreak.json"
            active.parent.mkdir(parents=True)
            raw = b'{"outbreak1":{"schema":1,"day":1,"members":[]}}'
            active.write_bytes(raw)
            for path in ["vise.ini","plugins/vise-luau.asi","plugins/vise-menu.asi",
                         "scripts/lib/ui_kit.luau","scripts/lib/debug_draw.luau"]:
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
                         "scripts/lib/ui_kit.luau", "scripts/lib/debug_draw.luau"]:
                path = target / name
                path.parent.mkdir(exist_ok=True, parents=True)
                path.touch()
            cmd = [sys.executable, str(contents / "instalar.py"), str(target)]
            subprocess.run(cmd, cwd=root, check=True)
            for path in (contents / "scripts").rglob("*"):
                if path.is_file():
                    self.assertEqual(path.read_bytes(), (target / path.relative_to(contents)).read_bytes())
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
