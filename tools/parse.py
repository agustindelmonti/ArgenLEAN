#!/usr/bin/env python3
"""data/raw/norma.htm (InfoLEG, windows-1252) -> data/constitucion.json

Normalizaciones (las únicas; todo lo demás es byte a byte el texto de InfoLEG):
  1. decodificar windows-1252 y pasar a Unicode NFC;
  2. descartar etiquetas HTML; <p> y <br> separan párrafos, que se unen con "\\n";
  3. los saltos de línea del código fuente HTML y las secuencias de espacios
     (incluido &nbsp;) se reducen a un espacio; se recortan los extremos;
  4. se omiten los párrafos vacíos.
"""
import html, json, pathlib, re, unicodedata, hashlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw" / "norma.htm"
OUT = ROOT / "data" / "constitucion.json"
MANIFEST = ROOT / "data" / "MANIFEST.json"

ORD = ["Primera", "Segunda", "Tercera", "Cuarta", "Quinta", "Sexta", "Séptima", "Octava", "Novena",
       "Décima", "Undécim[ao]", "Duodécima", "Decimotercera", "Decimocuarta", "Decimoquinta",
       "Decimosexta", "Decimoséptima"]
ART = re.compile(r"^Art[íi]culo (\d+)( bis)?[º°]?\.-")
TRANS = re.compile(r"^(" + "|".join(ORD) + r")\. ")


def paragraphs(raw: bytes):
    s = raw.decode("cp1252")
    s = re.sub(r"(?is)<(script|style|head)\b.*?</\1>", "", s)
    s = s.replace("\r", " ").replace("\n", " ")
    s = re.sub(r"(?i)<br\s*/?>", "\n", s)
    s = re.sub(r"(?i)</?p\b[^>]*>", "\n", s)
    s = re.sub(r"<[^>]+>", "", s)
    s = unicodedata.normalize("NFC", html.unescape(s))
    for p in s.split("\n"):
        p = re.sub(r"\s+", " ", p.replace("\xa0", " ")).strip()
        if p:
            yield p


# Ubicación canónica por rango de artículos (los encabezados de InfoLEG tienen
# mayúsculas y tildes inconsistentes; se verificó que coinciden con estos rangos).
RANGOS = [
    (1, 35, "Primera Parte · Capítulo Primero: Declaraciones, derechos y garantías"),
    (36, 43, "Primera Parte · Capítulo Segundo: Nuevos derechos y garantías"),
    (44, 44, "Segunda Parte · Título Primero · Sección Primera: Del Poder Legislativo"),
    (45, 53, "Poder Legislativo · Capítulo Primero: De la Cámara de Diputados"),
    (54, 62, "Poder Legislativo · Capítulo Segundo: Del Senado"),
    (63, 74, "Poder Legislativo · Capítulo Tercero: Disposiciones comunes a ambas Cámaras"),
    (75, 76, "Poder Legislativo · Capítulo Cuarto: Atribuciones del Congreso"),
    (77, 84, "Poder Legislativo · Capítulo Quinto: De la formación y sanción de las leyes"),
    (85, 85, "Poder Legislativo · Capítulo Sexto: De la Auditoría General de la Nación"),
    (86, 86, "Poder Legislativo · Capítulo Séptimo: Del Defensor del Pueblo"),
    (87, 93, "Poder Ejecutivo · Capítulo Primero: De su naturaleza y duración"),
    (94, 98, "Poder Ejecutivo · Capítulo Segundo: De la forma y tiempo de la elección"),
    (99, 99, "Poder Ejecutivo · Capítulo Tercero: Atribuciones del Poder Ejecutivo"),
    (100, 107, "Poder Ejecutivo · Capítulo Cuarto: Del jefe de gabinete y demás ministros"),
    (108, 115, "Poder Judicial · Capítulo Primero: De su naturaleza y duración"),
    (116, 119, "Poder Judicial · Capítulo Segundo: Atribuciones del Poder Judicial"),
    (120, 120, "Sección Cuarta: Del Ministerio Público"),
    (121, 129, "Segunda Parte · Título Segundo: Gobiernos de provincia"),
]


def canonical(i):
    if i == "Preambulo": return "Preámbulo"
    if i.startswith("T"): return "Disposiciones transitorias"
    n = int(i.replace("bis", ""))
    return next(s for a, b, s in RANGOS if a <= n <= b)


def title_case(h):
    return h[0] + h[1:].lower() if h.isupper() else h


def main():
    paras = list(paragraphs(RAW.read_bytes()))
    start = paras.index("PREÁMBULO")
    end = next(i for i, p in enumerate(paras) if p.startswith("DADA EN LA SALA DE SESIONES DE LA CONVENCIÓN"))
    body = paras[start:end]
    docs, cur = [], None
    parte, ctx = "preambulo", {}
    pending = []  # encabezados consecutivos

    def seccion():
        keys = ["parte", "titulo", "seccion", "capitulo"]
        return " · ".join(ctx[k] for k in keys if ctx.get(k))

    def heading(p):
        nonlocal parte
        up = p.upper()
        if up in ("PRIMERA PARTE", "SEGUNDA PARTE", "DISPOSICIONES TRANSITORIAS"):
            parte = {"PRIMERA PARTE": "primera", "SEGUNDA PARTE": "segunda"}.get(up, "transitoria")
            ctx.clear(); ctx["parte"] = title_case(p); return "parte"
        if up.startswith("TITULO") or up.startswith("TÍTULO"):
            for k in ("titulo", "seccion", "capitulo"): ctx.pop(k, None)
            ctx["titulo"] = title_case(p); return "titulo"
        if up.startswith("SECCION") or up.startswith("SECCIÓN"):
            for k in ("seccion", "capitulo"): ctx.pop(k, None)
            ctx["seccion"] = title_case(p); return "seccion"
        if up.startswith("CAPITULO") or up.startswith("CAPÍTULO"):
            ctx["capitulo"] = title_case(p); return "capitulo"
        return None

    last = None
    for p in body:
        if p == "PREÁMBULO":
            cur = {"id": "Preambulo", "title": "Preámbulo", "parte": "preambulo", "seccion": "Preámbulo", "paras": []}
            docs.append(cur); continue
        h = heading(p)
        if h:
            last = h; cur = None; continue
        m, t = ART.match(p), TRANS.match(p)
        if m:
            n = m.group(1) + ("bis" if m.group(2) else "")
            cur = {"id": n, "title": f"Artículo {m.group(1)}{' bis' if m.group(2) else ''}",
                   "parte": parte, "seccion": seccion(), "paras": [p]}
            docs.append(cur); last = None; continue
        if t and parte == "transitoria":
            k = next(i for i, o in enumerate(ORD) if re.fullmatch(o, t.group(1))) + 1
            cur = {"id": f"T{k}", "title": f"Disposición transitoria {t.group(1)}",
                   "parte": "transitoria", "seccion": "Disposiciones transitorias", "paras": [p]}
            docs.append(cur); last = None; continue
        if cur is None:
            # subtítulo de un encabezado ("De la Cámara de Diputados", "GOBIERNO FEDERAL"...)
            key = last or "parte"
            ctx[key] = ctx.get(key, "") + " — " + title_case(p) if ctx.get(key) else title_case(p)
            continue
        cur["paras"].append(p)

    out = []
    for d in docs:
        d["seccion"] = canonical(d["id"])
        text = "\n".join(d.pop("paras"))
        if d["id"] == "Preambulo":
            pass
        d["text"] = text
        out.append(d)
    ids = [d["id"] for d in out]
    expected = ["Preambulo"] + [str(i) for i in range(1, 15)] + ["14bis"] + [str(i) for i in range(15, 130)] + [f"T{i}" for i in range(1, 18)]
    assert ids == expected, [x for x in expected if x not in ids] or ids
    OUT.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
    blob = "\n\n".join(d["text"] for d in out).encode()
    m = json.loads(MANIFEST.read_text())
    m["text"] = {"disposiciones": len(out), "bytes": sum(len(d["text"].encode()) for d in out),
                 "sha256": hashlib.sha256(blob).hexdigest()}
    MANIFEST.write_text(json.dumps(m, ensure_ascii=False, indent=2) + "\n")
    print(m["text"])


if __name__ == "__main__":
    main()
