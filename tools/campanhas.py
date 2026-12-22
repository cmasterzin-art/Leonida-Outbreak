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
    state = d.get("outbreak1") if isinstance(d, dict) else None
    if not isinstance(state, dict) or type(state.get("schema")) is not int or state["schema"] not in (1, 2, 3):
        raise ValueError("Versão incompatível")
    if not isinstance(state.get("members"), (list, dict)) or not isinstance(state.get("day"), int):
        raise ValueError("Dados da campanha incompletos")
    v = state.get("campaign", {})
    if not isinstance(v,dict):
        raise ValueError("Campanha inválida")
    if state["schema"] >= 2:
        if not isinstance(v.get("pages"),dict) or not isinstance(v.get("entries",{}),dict):
            raise ValueError("Índice de páginas inválido")
        if not isinstance(v, dict) or v.get("bank") not in (1, 2):
            raise ValueError("Banco inválido")
        prefix = f"lo_{v['bank']}_"
        if state["schema"] == 3:
            regions = d.get(prefix+"regions")
            if not v.get("regionPage") or not isinstance(regions, list) or len(regions) != 7:
                raise ValueError("Banco regional inválido")
            for name in ("bag","stash","locker"):
                box = d.get(prefix+"state_"+name)
                if not isinstance(box,dict) or not isinstance(box.get("items"),(list,dict)):
                    raise ValueError("Inventário inválido em " + name)
            for name in ("survival","config"):
                if not isinstance(d.get(prefix+"state_"+name),dict):
                    raise ValueError("Estado inválido em " + name)
            for name in ("survival", "cane", "bag", "mycar", "stash", "locker", "safehouse", "mycar_fuel", "config"):
                if d.get(prefix+"state_"+name) is None:
                    raise ValueError("Estado ausente de " + name)
        for key in ("garage", "depots", "fallen"):
            count = v.get("pages", {}).get(key)
            if type(count) is not int or not 0 <= count <= 256:
                raise ValueError("Índice inválido de " + key)
            ids = set()
            for i in range(1, count + 1):
                page = d.get(f"{prefix}{key}_{i}")
                if not isinstance(page, dict) or not page or ids.intersection(page):
                    raise ValueError("Página inválida de " + key)
                ids.update(page)
            if ("entries" in v or state["schema"] == 3) and v.get("entries", {}).get(key) != len(ids):
                raise ValueError("Registros incompletos de " + key)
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
