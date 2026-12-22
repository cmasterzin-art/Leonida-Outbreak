"""Backup e restauração do JSON completo do VISE. Use com o jogo fechado."""
import argparse
import json
import os
from pathlib import Path
from tempfile import NamedTemporaryFile
from datetime import datetime


def inspect(path):
    raw = path.read_bytes()
    d = json.loads(raw)
    state = d["outbreak1"]
    if state["schema"] not in (1, 2, 3):
        raise ValueError("Versão incompatível")
    v = state.get("campaign", {})
    if state["schema"]==3:
        prefix = f"lo_{v['bank']}_"
        if v['bank'] not in (1, 2) or len(d.get(prefix+"regions", [])) != 7:
            raise ValueError("Banco regional inválido")
        for name in ("survival","cane","bag","mycar","stash","locker","safehouse","mycar_fuel","config"):
            if prefix+"state_"+name not in d:
                raise ValueError("Estado ausente: " + name)
    for key, count in v.get("pages", {}).items():
        for i in range(1, count + 1):
            if not isinstance(d[f"lo_{v['bank']}_{key}_{i}"], dict):
                raise ValueError("Página inválida")
    print(path.name, len(raw), "bytes | dia", state["day"], "| modo", v.get("mode",2),
          "| moradores", len(state["members"]), "|", datetime.fromtimestamp(path.stat().st_mtime))
    return raw


def transfer(target, slot, restore):
    active = target/"scripts/.data/leonida_outbreak.json"
    backup = target/"outbreak-backup"/f"campanha-{slot}.json"
    src, dst = (backup, active) if restore else (active, backup)
    raw = inspect(src)
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.exists():
        name = datetime.now().strftime("%Y%m%d-%H%M%S-%f")
        with dst.with_suffix(f".{name}.bak").open("xb") as f:
            f.write(dst.read_bytes())
    with NamedTemporaryFile(dir=dst.parent, delete=False) as f:
        f.write(raw)
        f.flush()
        os.fsync(f.fileno())
    Path(f.name).replace(dst)
    inspect(dst)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pasta", type=Path)
    parser.add_argument("acao", choices=["salvar", "restaurar", "listar"])
    parser.add_argument("slot", choices=["1","2","3"], nargs="?")
    args = parser.parse_args()
    if args.acao == "listar":
        for path in (args.pasta/"outbreak-backup").glob("campanha-?.json"):
            inspect(path)
    elif args.slot:
        transfer(args.pasta, args.slot, args.acao == "restaurar")
    else:
        parser.error("Informe o slot 1, 2 ou 3")
