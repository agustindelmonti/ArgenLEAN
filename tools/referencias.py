#!/usr/bin/env python3
"""Grafo de remisiones entre disposiciones de la Constitución.

Lee data/constitucion.json y data/hallazgos.json y genera:
  - data/referencias.json: nodos (con vigencia) y aristas (con la frase que remite).
  - ArgenLEAN/Hallazgos/Referencias.lean: cada arista es un `cite`, así que si la
    frase no está en el texto oficial, `lake build` falla.

Tipos de arista:
  "cita": el cuerpo de la disposición nombra a otra («Artículo 23», «inc. 2 del
          Artículo 75», «arts. 100 y 101»).
  "corresponde": anotación «(Corresponde al Artículo N)» de una cláusula transitoria.
  "implicita": remisión sin número, por el nombre de la institución o del acto
               (lista curada IMPLICITAS; la frase la verifica Lean, la lectura no).

Vigencia de cada nodo:
  "vigente"   rige entera.
  "parcial"   rige, pero tiene un fragmento de derecho muerto (hallazgos.muerto).
  "agotada"   ya cumplió su objeto (transitorias agotadas y art. 46).
  "incumplida" transitoria cuyo plazo venció sin cumplirse (T6).
"""
import json, pathlib, re

ROOT = pathlib.Path(__file__).resolve().parent.parent

NUM = r"(\d+)\s*[º°]?(\s+bis)?(?:,?\s*inc(?:iso|\.)\s*(\d+))?"
# «Artículo 23», «artículos 100 y 101», «arts. 99 inc. 7, 100 y 101»
LISTA = re.compile(r"\b(?:[Aa]rt[ií]culos?|arts?\.)\s+" + NUM + r"((?:\s*(?:,|\by\b)\s*" + NUM + r")*)")
ITEM = re.compile(NUM)
# «inc. 2 del Artículo 75», «inc. 12 del Artículo 75»
INC_DEL = re.compile(r"\binc(?:iso|\.)\s*(\d+)\s+del\s+[Aa]rt[ií]culo\s+(\d+)")
CORRESPONDE = re.compile(r"\(Corresponde a[l]? [^)]*\)")
# (origen, destino, inciso, frase textual del origen, nota)
IMPLICITAS = [
    ("89", "55", None, "las demás calidades exigidas para ser elegido senador",
     "Los requisitos de presidente incluyen los de senador, con la renta en pesos fuertes."),
    ("59", "53", None, "a los acusados por la Cámara de Diputados",
     "El Senado juzga a quienes acusa Diputados en juicio político."),
    ("60", "59", None, "Su fallo no tendrá más efecto que destituir al acusado",
     "«Su fallo» es el del Senado en el juicio político."),
    ("80", "99", "3", "el procedimiento previsto para los decretos de necesidad y urgencia",
     "La promulgación parcial sigue el trámite de los DNU."),
    ("99", "114", None, "propuesta vinculante en terna del Consejo de la Magistratura",
     "El presidente nombra jueces inferiores a propuesta del Consejo."),
    ("99", "53", None, "excepto en los casos de acusación por la Cámara de Diputados",
     "No hay indulto para quien fue acusado en juicio político."),
    ("100", "76", None, "los decretos que ejercen facultades delegadas por el Congreso",
     "El jefe de gabinete refrenda los decretos delegados."),
    ("100", "99", "3", "los decretos de necesidad y urgencia",
     "El jefe de gabinete refrenda los DNU."),
    ("100", "80", None, "los decretos que promulgan parcialmente leyes",
     "El jefe de gabinete refrenda la promulgación parcial."),
    ("43", "86", None, "el defensor del pueblo",
     "El amparo colectivo lo puede interponer el Defensor del Pueblo."),
]
HEADER = re.compile(r"^(?:Artículo\s+\d+\s*[º°]?(?:\s+bis)?\s*\.-|[A-ZÁÉÍÓÚ][a-záéíóú]+\.)\s*")


def ident(i):
    if i == "Preambulo": return "preambulo"
    if i.startswith("T"): return "t" + i[1:]
    return "a" + i


def lit(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def target(num, bis):
    return num + ("bis" if bis else "")


def extraer(doc):
    """Devuelve [(destino, inciso|None, frase, tipo)] sin duplicados ni autorreferencias."""
    texto = doc["text"]
    head = HEADER.match(texto)
    start = head.end() if head and doc["id"] != "Preambulo" else 0
    out, vistos = [], set()

    def add(a, inc, frase, tipo):
        if a == doc["id"]: return
        k = (a, tipo)
        if k in vistos: return
        vistos.add(k)
        out.append({"a": a, "inciso": inc, "frase": frase, "tipo": tipo})

    spans_corr = [m.span() for m in CORRESPONDE.finditer(texto)]
    in_corr = lambda p: any(s <= p < e for s, e in spans_corr)

    for m in INC_DEL.finditer(texto, start):
        add(m.group(2), m.group(1), m.group(0), "corresponde" if in_corr(m.start()) else "cita")
    for m in LISTA.finditer(texto, start):
        tipo = "corresponde" if in_corr(m.start()) else "cita"
        frase = m.group(0).rstrip(" ,.")
        add(target(m.group(1), m.group(2)), m.group(3), frase, tipo)
        for it in ITEM.finditer(m.group(4) or ""):
            add(target(it.group(1), it.group(2)), it.group(3), frase, tipo)
    return out


def main():
    docs = json.loads((ROOT / "data" / "constitucion.json").read_text())
    ids = {d["id"] for d in docs}
    h = json.loads((ROOT / "data" / "hallazgos.json").read_text())
    trans = {t["id"]: t for t in h["muerto"]["transitorias"]}
    frag = {}
    for f in h["muerto"]["fragmentos"]:
        frag.setdefault(f["id"], f)

    nodos = []
    for d in docs:
        i = d["id"]
        if i in trans:
            vig, nota = trans[i]["estado"], trans[i]["nota"]
        elif i in frag and frag[i]["cita"].startswith(d["text"][:40]):
            vig, nota = "agotada", frag[i]["motivo"]
        elif i in frag:
            vig, nota = "parcial", frag[i]["motivo"]
        else:
            vig, nota = "vigente", ""
        nodos.append({"id": i, "titulo": d["title"], "parte": d["parte"], "seccion": d["seccion"],
                      "vigencia": vig, "nota": nota})

    aristas = []
    for d in docs:
        for r in extraer(d):
            assert r["a"] in ids, (d["id"], r)
            aristas.append({"de": d["id"], **r})
    textos = {d["id"]: d["text"] for d in docs}
    for de, a, inc, frase, nota in IMPLICITAS:
        assert frase in textos[de] and a in ids, (de, frase)
        aristas.append({"de": de, "a": a, "inciso": inc, "frase": frase, "tipo": "implicita", "nota": nota})

    entrantes = {}
    for a in aristas:
        if a["tipo"] != "corresponde":
            entrantes.setdefault(a["a"], set()).add(a["de"])
    conectados = {a["de"] for a in aristas} | {a["a"] for a in aristas}
    top = sorted(entrantes.items(), key=lambda kv: (-len(kv[1]), kv[0]))
    stats = {
        "aristas": len(aristas),
        "citas": sum(a["tipo"] == "cita" for a in aristas),
        "corresponde": sum(a["tipo"] == "corresponde" for a in aristas),
        "implicitas": sum(a["tipo"] == "implicita" for a in aristas),
        "conectados": len(conectados),
        "aislados": len(docs) - len(conectados),
        "mas_citado": {"id": top[0][0], "por": sorted(top[0][1])} if top else None,
    }
    data = {"nodos": nodos, "aristas": aristas, "stats": stats}
    (ROOT / "data" / "referencias.json").write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n")

    L = ["import ArgenLEAN.Const", "import ArgenLEAN.Kernel.Cite", "/-!",
         "# Remisiones entre disposiciones", "",
         "Generado por `tools/referencias.py`. Cada arista del grafo de remisiones es un",
         "`cite`: si la disposición de origen no contiene la frase que remite, el archivo",
         "no compila.", "-/", "", "namespace Argen.Referencias", "", "open Argen", ""]
    hechas, nombres = set(), set()
    for a in aristas:
        k = (a["de"], a["frase"])
        if k in hechas: continue
        hechas.add(k)
        destinos = [b["a"] for b in aristas if (b["de"], b["frase"]) == k]
        nombre = f"{ident(a['de'])}_{'_'.join(ident(x) for x in destinos)}"
        base, n = nombre, 2
        while nombre in nombres:
            nombre, n = f"{base}_{n}", n + 1
        nombres.add(nombre)
        txt = "s " if len(destinos) > 1 else " "
        L.append(f"/-- {a['de']} remite a{txt}{', '.join(destinos)} ({a['tipo']}). -/")
        L.append(f"cite {nombre} : {ident(a['de'])} says {lit(a['frase'])}\n")
    L.append("end Argen.Referencias")
    (ROOT / "ArgenLEAN" / "Hallazgos" / "Referencias.lean").write_text("\n".join(L) + "\n")
    print("referencias", stats)


if __name__ == "__main__":
    main()
