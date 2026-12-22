"""Cria o instalador da release sem incluir a base ou a mídia de terceiros."""
import hashlib
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from build import VERSION

ENTRY = '''"""Instala Leonida Outbreak a partir dos arquivos verificados."""
import argparse
import hashlib
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("pasta", type=Path, help="Pasta do Vodka com VISE 0.9.1")
parser.add_argument("--source", type=Path)
parser.add_argument("--archive", type=Path)
args = parser.parse_args()
root = Path(__file__).resolve().parent
for line in (root / "MANIFEST.sha256").read_text(encoding="utf8").splitlines():
    digest, name = line.split("  ", 1)
    if hashlib.sha256((root/name).read_bytes()).hexdigest() != digest:
        raise SystemExit("Arquivo alterado ou incompleto em " + name)
from build import preflight, build, install
preflight(args.pasta)
print("Obtendo e verificando a base e os recursos de Leonida Zombie 1.1.0...")
install(args.pasta, build(args.source, args.archive))
'''

HELP = """Leonida Outbreak • {version} • Testes offline no modo história
Windows x64, GTA VI 1.0.2.1, Vodka, VISE 0.9.1 com vise-vfs e Python 3.10+.

1. Feche o jogo. Preserve uma cópia do save de história e do JSON do mod.
2. Extraia o ZIP completo em uma pasta separada.
3. Abra o PowerShell nessa pasta e ajuste o destino do comando abaixo.

python instalar.py "$HOME\\Downloads\\vodka-win64"

O instalador baixa o código e a mídia da base Leonida Zombie 1.1.0 de
RavnVarg no GitHub. Confere os hashes antes de montar o mod. O instalador
da base não é executado. Para usar arquivos já baixados, acrescente
--source caminho-do-script --archive caminho-do-zip-original.

Use F4 para ativar e Alt+K para abrir a Central. Leia docs/GUIA.md e
TESTES.md. Em caso de erro, preserve o JSON e o vise.log.
"""


def package(destination):
    files = {name: (ROOT/name).read_bytes() for name in (
        "VERSION", "build.py", "integrate.py", "catalog.py", "media.json",
        "README.md", "PROGRESS.md", "TESTES.md", "ROADMAP.md", "docs/GUIA.md",
        "docs/AUDITORIA.md", "tools/campanhas.py", "assets/lo_outbreak.zcd",
        "content/calls.json", "content/scenes.json", "content/README.md", "src/pt.txt")}
    for path in sorted((ROOT/"src").glob("*.luau")):
        files["src/"+path.name] = path.read_bytes()
    for i in range(1, 10):
        name = f"assets/radio/{i}.wav"
        files[name] = (ROOT/name).read_bytes()
    files["instalar.py"] = ENTRY.encode()
    files["LEIA-ME.txt"] = HELP.format(version=VERSION).encode("utf-8-sig")
    files["MANIFEST.sha256"] = "".join(
        f"{hashlib.sha256(raw).hexdigest()}  {name}\n" for name, raw in sorted(files.items())
    ).encode()
    destination.parent.mkdir(exist_ok=True, parents=True)
    with zipfile.ZipFile(destination, "w") as archive:
        for name, raw in sorted(files.items()):
            archive.writestr(zipfile.ZipInfo(name), raw, compress_type=zipfile.ZIP_DEFLATED)
    print(destination)


if __name__ == "__main__":
    package(ROOT/"build"/f"Leonida-Outbreak-{VERSION}-installer.zip")
