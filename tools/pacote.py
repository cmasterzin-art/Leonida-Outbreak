"""Empacote uma montagem local já testada. Não publique este ZIP."""
import hashlib
from pathlib import Path
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from build import OUT, NAME, VERSION, check, ANIM, additions
import json


def package(destination):
    media = json.loads((ROOT / "media.json").read_text())
    files = {NAME + ".luau": (OUT / (NAME + ".luau")).read_bytes()}
    for path, (_, _, digest) in media.items():
        files[NAME + "/" + path] = check((OUT / NAME / path).read_bytes(), digest)
    if len(files) != 31 or not files[NAME + ".luau"].startswith(
        f"-- Leonida Outbreak {VERSION} |".encode()
    ):
        raise ValueError("Monte a versão correspondente antes de empacotar")
    for name, expected in additions().items():
        base = OUT.parent if name == ANIM else OUT
        files[name] = check((base / name).read_bytes(), hashlib.sha256(expected).hexdigest())
    hashes = {name: hashlib.sha256(raw).hexdigest() for name, raw in files.items()}
    with zipfile.ZipFile(destination, "w", zipfile.ZIP_DEFLATED) as archive:
        for name, raw in files.items():
            archive.writestr(name if name == ANIM else "scripts/" + name, raw)
        for name in ("build.py", "integrate.py", "catalog.py", "VERSION", "TESTES.md", "PROGRESS.md",
                     "docs/GUIA.md", "tools/campanhas.py", "ROADMAP.md", "docs/AUDITORIA.md"):
            archive.write(ROOT / name, name)
        archive.writestr("instalar.py", f"""from build import ROOT, check, install, ANIM
from pathlib import Path
import sys

if len(sys.argv) != 2:
    sys.exit('Uso com o jogo fechado: python instalar.py PASTA_DO_VODKA')
hashes = {hashes!r}
files = {{name: check(((ROOT if name == ANIM else ROOT / 'scripts') / name).read_bytes(), digest)
         for name, digest in hashes.items()}}
install(Path(sys.argv[1]), files)
""")
        archive.writestr("LEIA-ME.txt", """Leonida Outbreak • versão experimental offline
Base Leonida Zombie 1.1.0 de RavnVarg (MrInvidioso/Leonida-Zombie).
Montagem local de uso privado. Não redistribua o script ou os recursos.

Extraia tudo em uma pasta separada. Use Python 3.10+ e VISE 0.9.1 com vise-vfs.asi
já instalado no Vodka. Reserve uma cópia do save e do JSON, feche o jogo
e abra o PowerShell na pasta extraída. Ajuste o caminho e execute

python instalar.py "$HOME\\Downloads\\vodka-win64"

Veja docs/GUIA.md e TESTES.md. Para montar a partir do código-fonte,
use o repositório e as instruções no README da branch de desenvolvimento.
""".encode("utf-8-sig"))
    print(destination)


if __name__ == "__main__":
    package(ROOT / "build" / f"Leonida-Outbreak-{VERSION}-local.zip")
