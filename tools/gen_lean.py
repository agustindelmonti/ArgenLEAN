#!/usr/bin/env python3
"""data/constitucion.json -> ArgenLEAN/Const/*.lean + ArgenLEAN/Const.lean"""
import json, pathlib, hashlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "ArgenLEAN" / "Const"

# bloque -> (título del archivo, predicado sobre la disposición)
BLOQUES = [
    ("Preambulo", "Preámbulo"),
    ("Declaraciones", "Primera Parte · Capítulo Primero · Declaraciones, derechos y garantías"),
    ("NuevosDerechos", "Primera Parte · Capítulo Segundo · Nuevos derechos y garantías"),
    ("Legislativo", "Segunda Parte · Título Primero · Sección Primera · Del Poder Legislativo"),
    ("Ejecutivo", "Segunda Parte · Título Primero · Sección Segunda · Del Poder Ejecutivo"),
    ("Judicial", "Segunda Parte · Título Primero · Sección Tercera · Del Poder Judicial"),
    ("MinisterioPublico", "Segunda Parte · Título Primero · Sección Cuarta · Del Ministerio Público"),
    ("Provincias", "Segunda Parte · Título Segundo · Gobiernos de Provincia"),
    ("Transitorias", "Disposiciones transitorias"),
]


def bloque(d):
    i = d["id"]
    if i == "Preambulo":
        return "Preambulo"
    if i.startswith("T"):
        return "Transitorias"
    n = int(i.replace("bis", ""))
    if n <= 35: return "Declaraciones"
    if n <= 43: return "NuevosDerechos"
    if n <= 86: return "Legislativo"
    if n <= 107: return "Ejecutivo"
    if n <= 119: return "Judicial"
    if n == 120: return "MinisterioPublico"
    return "Provincias"


def ident(i):
    if i == "Preambulo": return "preambulo"
    if i.startswith("T"): return "t" + i[1:]
    return "a" + i


def lit(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t") + '"'


# Párrafos finales que no pertenecen al último inciso (el art. 100 cierra con una
# regla general sobre el jefe de gabinete después del inc. 13).
COLA_FUERA = {"100": 1}


def incisos(d):
    """Incisos numerados «1. …», «2. …» como (num, offset en bytes, largo en bytes).
    Un inciso abarca sus párrafos hasta el siguiente inciso."""
    import re
    ps = d["text"].split("\n")
    idx = [k for k, p in enumerate(ps) if re.match(r"^\d+\.\s", p)]
    if not idx:
        return []
    off = []
    pos = 0
    for p in ps:
        off.append(pos)
        pos += len(p.encode()) + 1
    fin = len(ps) - COLA_FUERA.get(d["id"], 0)
    out = []
    for n, k in enumerate(idx):
        last = (idx[n + 1] if n + 1 < len(idx) else fin) - 1
        a = off[k]
        b = off[last] + len(ps[last].encode())
        num = int(re.match(r"^(\d+)\.", ps[k]).group(1))
        assert num == n + 1, (d["id"], num)
        out.append((num, a, b - a))
    return out


PARTE = {"preambulo": ".preambulo", "primera": ".primera", "segunda": ".segunda", "transitoria": ".transitoria"}


def main():
    docs = json.loads((ROOT / "data" / "constitucion.json").read_text())
    OUT.mkdir(parents=True, exist_ok=True)
    by = {b: [] for b, _ in BLOQUES}
    for d in docs:
        by[bloque(d)].append(d)
    total = 0
    for b, titulo in BLOQUES:
        ds = by[b]
        lc = "bloque" + b
        lines = ["import ArgenLEAN.Kernel.Syntax", "import ArgenLEAN.Kernel.Search", "/-!",
                 f"# {titulo}", "",
                 "Texto oficial de InfoLEG (Ley 24.430), generado por `tools/gen_lean.py`.",
                 "No editar a mano.", "-/", "", "namespace Argen", ""]
        for d in ds:
            n = len(d["text"].encode("utf-8"))
            total += n
            lines += [f"def {ident(d['id'])} : Article where",
                      f"  id := {lit(d['id'])}",
                      f"  title := {lit(d['title'])}",
                      f"  parte := {PARTE[d['parte']]}",
                      f"  seccion := {lit(d['seccion'])}",
                      f"  text := law!{lit(d['text'])}"]
            inc = incisos(d)
            if inc:
                lines.append("  incisos := [" + ", ".join(f"⟨{a}, {b}, {c}⟩" for a, b, c in inc) + "]")
            lines.append("")
            if inc:
                pre = " && ".join(f"({ident(d['id'])}.inciso {a}).any (·.has 0 (law!{lit(str(a) + '. ')}))" for a, _, _ in inc)
                lines += [f"/-- Los {len(inc)} incisos del art. {d['id']}: dentro del texto, consecutivos y numerados. -/",
                          f"theorem {ident(d['id'])}_incisos : {ident(d['id'])}.incisosOk = true ∧ {ident(d['id'])}.incisosEnRango = true ∧",
                          f"    ({pre}) = true := by decide +kernel", ""]
        names = ", ".join(ident(d["id"]) for d in ds)
        size = sum(len(d["text"].encode()) for d in ds)
        lines += [f"def {lc} : List Article := [{names}]", "",
                  f"theorem {lc}_wf : {lc}.all (fun a => decide a.text.Wf) = true := by decide +kernel", "",
                  f"theorem {lc}_bytes : ({lc}.map (·.text.len)).sum = {size} := by decide +kernel", "",
                  "end Argen", ""]
        (OUT / f"{b}.lean").write_text("\n".join(lines))
    lcs = ["bloque" + b for b, _ in BLOQUES]
    imp = "\n".join(f"import ArgenLEAN.Const.{b}" for b, _ in BLOQUES)
    (ROOT / "ArgenLEAN" / "Const.lean").write_text(f"""{imp}
/-!
# Constitución de la Nación Argentina (texto 1994)

{len(docs)} disposiciones, {total} bytes UTF-8. Generado por `tools/gen_lean.py`.
-/

namespace Argen

def constitution : List Article :=
  {' ++ '.join(lcs)}

def bloques : List (String × List Article) := [
{chr(10).join(f'  ("{b}", bloque{b}),' for b, _ in BLOQUES).rstrip(',')}
]

theorem cantidad : constitution.length = {len(docs)} := by decide +kernel

theorem total_bytes : (constitution.map (·.text.len)).sum = {total} := by
  simp [constitution, {', '.join(f'{l}_bytes' for l in lcs)}]

end Argen
""")
    print(len(docs), "disposiciones,", total, "bytes")


if __name__ == "__main__":
    main()
