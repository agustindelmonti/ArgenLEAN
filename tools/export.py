#!/usr/bin/env python3
"""Estadísticas del texto -> data/estadisticas.json"""
import json, pathlib, re, collections
ROOT = pathlib.Path(__file__).resolve().parent.parent
docs = json.loads((ROOT / "data" / "constitucion.json").read_text())
H = json.loads((ROOT / "data" / "hallazgos.json").read_text())

def words(t): return re.findall(r"\w+", t)

por = [{"id": d["id"], "title": d["title"], "seccion": d["seccion"], "bytes": len(d["text"].encode()),
        "palabras": len(words(d["text"]))} for d in docs]
secc = collections.OrderedDict()
for d, p in zip(docs, por):
    s = secc.setdefault(d["seccion"], {"seccion": d["seccion"], "disposiciones": 0, "palabras": 0, "bytes": 0})
    s["disposiciones"] += 1; s["palabras"] += p["palabras"]; s["bytes"] += p["bytes"]
total_pal = sum(p["palabras"] for p in por)
texto = "\n".join(d["text"] for d in docs)

def cuenta(f): return len(re.findall(f, texto))

remisiones = {
    "«la ley» / «una ley» / «ley especial»": cuenta(r"\b(?:la|una) ley\b|ley especial|leyes especiales"),
    "«el Congreso» como sujeto": cuenta(r"\bel Congreso\b"),
    "«mayoría absoluta»": cuenta(r"mayoría absoluta"),
    "«dos tercios» / «dos terceras partes»": cuenta(r"dos tercios|dos terceras partes"),
}
nombres = {
    "presidente de la Nación": texto.count("presidente de la Nación"),
    "Presidente de la Nación": texto.count("Presidente de la Nación"),
    "presidente de la República": texto.count("presidente de la República"),
    "Presidente de la República": texto.count("Presidente de la República"),
    "Poder Ejecutivo": texto.count("Poder Ejecutivo"),
}
out = {"disposiciones": len(docs), "palabras": total_pal, "bytes": sum(p["bytes"] for p in por),
       "por_disposicion": por, "por_seccion": list(secc.values()),
       "mas_largas": sorted(por, key=lambda p: -p["bytes"])[:10],
       "remisiones": remisiones, "nombres_del_presidente": nombres}
(ROOT / "data" / "estadisticas.json").write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
print(out["disposiciones"], out["palabras"], remisiones, nombres)
print([(p["id"], p["bytes"]) for p in out["mas_largas"][:5]])
