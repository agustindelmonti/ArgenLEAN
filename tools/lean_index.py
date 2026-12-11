#!/usr/bin/env python3
"""Índice de la formalización para el modo estudiante: data/lean.json.

Lee ArgenLEAN/**/*.lean (sin los bloques de texto Const/*), extrae cada
`theorem`, `cite`, `absent`, `def`, `inductive` y `structure` con su docstring,
su código y su línea, y los asocia a disposiciones de data/constitucion.json
("30", "14bis", "T6", "Preambulo"). Las explicaciones en castellano salen de
tools/lean_explicaciones.py o, si no hay, del docstring más una plantilla.
"""
import json, pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from lean_explicaciones import EXPLICA, SIMULADOR, MODELO_ARTS, TEOREMA_ARTS

REPO = "https://github.com/agustindelmonti/argenlean/blob/main/"
DECL = re.compile(r"^(theorem|lemma|cite|absent|def|inductive|structure|abbrev)\s+([^\s:(]+)")
LEAN_ID = re.compile(r"(?<![\w.])(a\d+(?:bis)?|t\d+|preambulo)(?![\w])")
ids_validos = {a["id"] for a in json.loads((ROOT / "data/constitucion.json").read_text())}


def lean_a_id(x):
    if x == "preambulo":
        return "Preambulo"
    if x.startswith("t"):
        return "T" + x[1:]
    return x[1:]


def parse(path):
    """Devuelve (titulo, intro, secciones, decls) de un archivo Lean."""
    lines = path.read_text().split("\n")
    titulo, intro, decls, ns, seccion = None, "", [], [], None
    i, doc = 0, None
    while i < len(lines):
        ln = lines[i]
        s = ln.strip()
        if s.startswith("/-!"):
            j = i
            while "-/" not in lines[j]:
                j += 1
            body = "\n".join(lines[i:j + 1])[3:].rsplit("-/", 1)[0].strip()
            m = re.match(r"#+\s*(.+)", body)
            if titulo is None and m and body.startswith("# "):
                titulo = m.group(1).strip()
                intro = body[m.end():].strip()
            elif m:
                seccion = m.group(1).strip()
            i = j + 1
            continue
        if s.startswith("/--"):
            j = i
            while "-/" not in lines[j]:
                j += 1
            doc = " ".join(l.strip() for l in lines[i:j + 1])[3:].rsplit("-/", 1)[0].strip()
            i = j + 1
            continue
        m = re.match(r"^namespace\s+(\S+)", ln)
        if m:
            ns.append(m.group(1)); i += 1; continue
        if re.match(r"^end\s+\S+", ln) and ns:
            ns.pop(); i += 1; continue
        m = DECL.match(ln)
        if m:
            j = i + 1
            while j < len(lines) and lines[j].strip() and (lines[j][:1] in " \t|" or lines[j].startswith("  ")):
                j += 1
            src = "\n".join(lines[i:j]).rstrip()
            nombre = ".".join(ns + [m.group(2)])
            decls.append({"tipo": m.group(1), "nombre": nombre, "corto": m.group(2),
                          "linea": i + 1, "lean": src, "doc": doc, "seccion": seccion})
            doc = None
            i = j
            continue
        if s:
            doc = None
        i += 1
    return titulo, intro, decls


def enunciado(src, tipo):
    if tipo in ("cite", "absent"):
        return src.split(":", 1)[1].strip()
    head = src.split(":=", 1)[0]
    head = re.sub(r"^\w+\s+\S+", "", head, count=1).strip()
    return re.sub(r"\s+", " ", head)


def como_se_prueba(src, tipo, general):
    """Explicación automática de la prueba, según la táctica."""
    if tipo == "cite":
        return ("El comando cite busca esos bytes exactos dentro del texto oficial y el kernel de Lean "
                "verifica la búsqueda (decide +kernel). Si la frase no estuviera, con una sola tilde de diferencia, "
                "el proyecto no compilaría y Lean mostraría el texto real.")
    if tipo == "absent":
        return ("El comando absent recorre el texto entero del artículo y el kernel verifica que la frase "
                "no aparece en ninguna posición.")
    p = src.split(":=", 1)[1] if ":=" in src else ""
    pasos = []
    if "induction" in p:
        pasos.append("por inducción: se prueba para 0 y se muestra que si vale para n vale para n + 1")
    stmt = src.split(":=", 1)[0]
    if ("refine ⟨" in p or "exact ⟨" in p) and "∃" in stmt:
        pasos.append("se exhibe un ejemplo concreto que cumple lo pedido")
    elif "refine ⟨" in p or p.strip().startswith("⟨"):
        pasos.append("se prueba cada parte de la conjunción (∧) por separado")
    if "cases" in p:
        pasos.append("se revisa por separado cada caso posible")
    if "simp" in p:
        pasos.append("se despliegan las definiciones y se simplifica")
    if "omega" in p:
        pasos.append("la táctica omega cierra la aritmética: decide sumas, restas y comparaciones con constantes para todos los números a la vez")
    if "decide +kernel" in p:
        pasos.append("el kernel de Lean calcula la afirmación directamente (decide +kernel), sin confiar en ningún programa auxiliar")
    elif "decide" in p:
        pasos.append("Lean hace la cuenta y comprueba que da lo afirmado (decide), como una calculadora con garantía")
    if "speaks_iff" in p:
        pasos.append("la búsqueda de bytes en el texto se traduce a la afirmación «el artículo dice tal frase»")
    if re.fullmatch(r"\s*\w+\s*", p):
        pasos.append(f"es exactamente el teorema {p.strip()}, ya probado en otro archivo")
    if not pasos:
        return "La prueba combina pasos estándar de Lean; ver el código."
    t = "; ".join(pasos)
    return t[0].upper() + t[1:] + "."


def es_general(src, tipo):
    """True si el teorema vale para todos los valores de alguna variable."""
    if tipo in ("cite", "absent"):
        return False
    head = re.sub(r"^\w+\s+\S+", "", src.split(":=", 1)[0], count=1).strip()
    return head.startswith(("(", "{")) or "∀" in head or "∃" in head


def plantilla(d, arts):
    """Explicación en llano para teoremas de hallazgos sin explicación curada."""
    src, doc = d["lean"], (d["doc"] or "")
    corto = d["corto"]
    q = re.findall(r'"((?:[^"\\]|\\.)*)"', src)
    def lista(xs):
        nums = [x for x in xs]
        if all(x.isdigit() or x == "14bis" for x in nums) and len(nums) > 1:
            return "los arts. " + ", ".join(nums[:-1]) + " y " + nums[-1]
        return ", ".join(nart(x) for x in nums[:-1]) + " y " + nart(nums[-1]) if len(nums) > 1 else nart(nums[0])
    nart = lambda i: "el preámbulo" if i == "Preambulo" else (f"la disposición transitoria {i[1:]}" if i.startswith("T") else f"el art. {i}")
    if d["tipo"] == "cite" and arts:
        base = f"Prueba que {nart(arts[0])} contiene, letra por letra, la frase «{q[-1]}»."
    elif d["tipo"] == "absent" and arts:
        base = f"Prueba que la frase «{q[-1]}» no aparece en ningún lugar de {nart(arts[0])}."
    elif corto.startswith("redundancia") and len(arts) >= 2:
        base = f"Prueba que la misma frase, «{q[0]}», está escrita en {nart(arts[0])} y otra vez en {nart(arts[1])}."
    elif corto.startswith("aparece"):
        base = (f"Lean recorre las 148 disposiciones y prueba que «{q[0]}» aparece exactamente en "
                + lista(arts) + ", y en ninguna otra disposición.")
    elif corto.startswith("errata") and q:
        base = (f"Prueba que {nart(arts[0])} dice «{q[0]}»" + (f" y no «{q[1]}»." if len(q) > 1 else "."))
    else:
        base = ""
    return (base + (" " + doc if doc else "")).strip().replace(" de el ", " del ")


def main():
    files = sorted(p for p in (ROOT / "ArgenLEAN").rglob("*.lean")
                   if "Const" not in p.parts and p.parts[-2] != "Kernel")
    files.append(ROOT / "ArgenLEAN" / "Const.lean")
    teoremas, modelos, loc, por_art = {}, {}, {}, {}
    for f in files:
        rel = f.relative_to(ROOT).as_posix()
        titulo, intro, decls = parse(f)
        modelo = f.stem if f.parent.name == "Model" else None
        if modelo:
            # notas de trabajo que no son para el lector
            intro = re.sub(r"(?m)^.*Sin compilar.*$\n?", "", intro).strip()
            modelos[modelo] = {
                "titulo": titulo, "intro": intro, "archivo": rel, "url": REPO + rel,
                "articulos": MODELO_ARTS.get(modelo, []), "simulador": SIMULADOR.get(modelo),
                "definiciones": [{"nombre": d["nombre"], "lean": d["lean"], "doc": d["doc"], "linea": d["linea"]}
                                 for d in decls if d["tipo"] in ("def", "inductive", "structure", "abbrev")],
            }
        for d in decls:
            loc[d["nombre"]] = f"{rel}#L{d['linea']}"
            if d["tipo"] not in ("theorem", "lemma", "cite", "absent"):
                continue
            if modelo:
                arts = TEOREMA_ARTS.get(d["nombre"], MODELO_ARTS.get(modelo, []))
            else:
                stmt = enunciado(d["lean"], d["tipo"])
                arts = [lean_a_id(x) for x in LEAN_ID.findall(stmt.split('"')[0] if d["tipo"] in ("cite", "absent") else re.sub(r'"(?:[^"\\]|\\.)*"', "", stmt))]
                lista = re.search(r"=\s*\[((?:\"[^\"]*\",?\s*)+)\]", stmt)
                if lista:
                    arts += re.findall(r'"([^"]*)"', lista.group(1))
                if d["corto"] == "fragmentos_estan" or d["corto"] == "bytes_transitorias":
                    pass
            arts = list(dict.fromkeys(a for a in arts if a in ids_validos))
            general = es_general(d["lean"], d["tipo"])
            t = {
                "nombre": d["nombre"], "corto": d["corto"], "tipo": d["tipo"],
                "archivo": rel, "linea": d["linea"], "url": f"{REPO}{rel}#L{d['linea']}",
                "lean": d["lean"], "enunciado": enunciado(d["lean"], d["tipo"]),
                "doc": d["doc"], "seccion": d["seccion"],
                "explicacion": EXPLICA.get(d["nombre"]) or plantilla(d, arts) or (d["doc"] or ""),
                "prueba": como_se_prueba(d["lean"], d["tipo"], general),
                "alcance": "general" if general else "concreto",
                "articulos": arts, "modelo": modelo,
            }
            teoremas[d["nombre"]] = t
            for a in arts:
                # la misma cita puede estar en dos secciones de hallazgos: mostrarla una vez
                if any(teoremas[n]["tipo"] == t["tipo"] and teoremas[n]["enunciado"] == t["enunciado"]
                       for n in por_art.get(a, [])):
                    continue
                por_art.setdefault(a, []).append(d["nombre"])
    # modelos de cada artículo
    art_modelos = {}
    for k, m in modelos.items():
        for a in m["articulos"]:
            art_modelos.setdefault(a, []).append(k)
    sin_art = [n for n, t in teoremas.items() if not t["articulos"]]
    out = {
        "repo": REPO,
        "articulos": por_art,
        "articulo_modelos": art_modelos,
        "generales": sin_art,
        "teoremas": teoremas,
        "modelos": modelos,
        "loc": loc,
    }
    (ROOT / "data" / "lean.json").write_text(json.dumps(out, ensure_ascii=False, indent=1, sort_keys=True) + "\n")
    print(f"data/lean.json: {len(teoremas)} teoremas, {len(por_art)} disposiciones con formalización, "
          f"{len(modelos)} modelos, {sum(1 for t in teoremas.values() if t['nombre'] in EXPLICA)} explicaciones curadas")


if __name__ == "__main__":
    main()
