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
                      f"  text := law!{lit(d['text'])}", ""]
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
