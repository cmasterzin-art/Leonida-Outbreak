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
