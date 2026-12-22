"""Validate declarative radio content and emit only plain Luau table literals."""
import json
from pathlib import Path
import re
import sys

LIMITS = {"defender": (5, 180), "kit": (1, 1), "pecas": (1, 20),
          "provisoes": (1, 20), "sucata": (1, 20), "retornar": (0, 0),
          "resgate": (0, 0), "emboscada": (0, 0)}


def rows(path, width, minimum):
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    if not isinstance(data, list) or not minimum <= len(data) <= 80:
        raise ValueError(f"{path}: esperado de {minimum} a 80 registros")
    names = set()
    for i, row in enumerate(data, 1):
        if (not isinstance(row, list) or len(row) != width or not isinstance(row[0], str)
                or not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9 .!?-]{0,31}", row[0])
                or row[0].lower() in names):
            raise ValueError(f"{path}: nome ou campos inválidos no registro {i}")
        names.add(row[0].lower())
    return data


def number(value, low, high):
    return type(value) is int and low <= value <= high


def catalog(folder):
    scenes = rows(folder / "scenes.json", 3, 15)
    calls = rows(folder / "calls.json", 5, 12)
    for label, left, right in scenes:
        if not all(number(v, 1, 23) for v in (left, right)):
            raise ValueError(f"{label}: projeto inexistente")
    for label, channel, scene, action, amount in calls:
        if (not number(channel, 1, 5) or not number(scene, 1, len(scenes))
                or not isinstance(action, str) or action not in LIMITS
                or not number(amount, *LIMITS[action])):
            raise ValueError(f"{label}: canal, cenário, ação ou quantidade inválida")
    if calls[11][3] != "resgate":
        raise ValueError("Reserve a rota 12 para o resgate de moradores")
    lines = []
    for name, data in (("scenes", scenes), ("calls", calls)):
        lines.append(f"local {name} = {{")
        for record in data:
            lines.append("    {" + ", ".join(map(json.dumps, record)) + "},")
        lines.append("}")
    return "\n".join(lines)


if __name__ == "__main__":
    print(catalog(Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent / "content"))
