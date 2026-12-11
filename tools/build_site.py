#!/usr/bin/env python3
"""Arma site/dist/*.html (páginas autocontenidas) desde site/pages, site/common.css y data/*.json."""
import json, pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
rd = lambda p: json.loads((ROOT / "data" / p).read_text())
audit = (ROOT / "Audit.lean").read_text() if (ROOT / "Audit.lean").exists() else ""
MODELOS = [
    ("Senado: un tercio de los votos, dos tercios de las bancas", "Art. 54: dos bancas al primero y una al segundo en cada distrito. Ganar los 24 distritos da <b>exactamente 48 de 72 bancas, los dos tercios</b> que piden el veto, el juicio político y el acuerdo para la Corte, aunque se gane cada distrito con 34 % contra 33 % y 33 %. El tercer partido queda sin bancas.", "ArgenLEAN/Model/Senado.lean"),
    ("DNU: 36 senadores bastan", "Con la Ley 26.122 un DNU cae solo si lo rechazan ambas Cámaras. Si todos los demás votan el rechazo, un bloque de <b>36 senadores</b> lo impide en el Senado (con o sin quórum), y con eso el DNU queda vigente: 10,9 % del Congreso. Una ley necesita 129 diputados y 37 senadores. Choca con el art. 82, que excluye «en todos los casos» la sanción tácita.", "ArgenLEAN/Model/DNU.lean"),
    ("Diputados: con la base de 1853 serían 1395", "Art. 45: un diputado cada 33 000 habitantes, base que el Congreso puede aumentar. Con el censo 2022 (46 044 703, provisional) y esa base serían <b>1395</b>. La Ley 22.847 (1983) la llevó a 161 000, más tres por distrito, sobre el censo de 1980, y no se actualizó desde entonces: hay 257, uno cada 179 162 habitantes.", "ArgenLEAN/Model/Diputados.lean"),
    ("Veto: el mismo número para insistir y para bloquear", "Art. 83 pide «dos tercios de votos». Contando que todos los presentes votan, con quórum justo <b>86 diputados y 25 senadores</b> insisten contra un veto; con las Cámaras completas, 86 y 25 son exactamente la minoría que lo bloquea.", "ArgenLEAN/Model/Veto.lean"),
    ("Balotaje: los bordes", "Arts. 97 y 98: más del 45 %, o 40 % con más de diez puntos. 45,00 % no alcanza; 40 % contra 30 % tampoco. Con votos en blanco se puede ganar en primera vuelta con 38 % de los votos emitidos. La regla clasifica bien las ocho elecciones de 1995 a 2023.", "ArgenLEAN/Model/Ballotage.lean"),
    ("Reelección: 28 de 40 años", "Art. 90 prohíbe tres períodos consecutivos y nada más. Revisando todas las combinaciones: en 10 períodos se pueden ejercer <b>7</b>; hasta 30 períodos, dos de cada tres. La vicepresidencia cuenta igual que la presidencia.", "ArgenLEAN/Model/Reeleccion.lean"),
    ("Formación de leyes: gana la Cámara de origen", "Art. 81: la Cámara de origen impone su texto si iguala la mayoría de la revisora. Si no la iguala, el modelo deja el texto de la revisora; para la mayoría absoluta el artículo no lo dice y es nuestra lectura.", "ArgenLEAN/Model/Leyes.lean"),
    ("Tratados: aprobar cuesta la mitad que denunciar", "Un tratado se aprueba como ley con 65 diputados y 19 senadores (quórum justo); denunciar uno con jerarquía constitucional exige 172 y 48, y con las Cámaras completas 86 diputados o 25 senadores lo impiden.", "ArgenLEAN/Model/Tratados.lean"),
    ("Reforma constitucional: tres lecturas del art. 30", "«Dos terceras partes, al menos, de sus miembros»: si son los presentes alcanzan 86 diputados; si es la totalidad, 172; si es el Congreso reunido, hacen falta 220 de 329: los diputados solos llegan, y con todo el Senado a favor alcanzan 148 diputados.", "ArgenLEAN/Model/Mayorias.lean"),
    ("Estado de sitio sin plazo numérico", "La Constitución no fija un número de días: solo «por un término limitado». Con la letra sola, declaraciones sucesivas cubren cualquier período; si hay un límite, sale de la interpretación.", "ArgenLEAN/Model/EstadoSitio.lean"),
]
data = {"hallazgos": rd("hallazgos.json"), "estadisticas": rd("estadisticas.json"),
        "constitucion": rd("constitucion.json"), "manifest": rd("MANIFEST.json"),
        "teoremas": len(re.findall(r"^#print axioms", audit, re.M)),
        "modelos": [{"titulo": t, "texto": x, "archivo": a} for t, x, a in MODELOS]}
data["referencias"] = rd("referencias.json")  # grafo de remisiones (tools/referencias.py)
# Páginas del sitio: (slug, etiqueta en la barra). Cada una vive en
# site/pages/<slug>.html y sale a site/dist/<slug>.html. Las que todavía no
# tienen archivo se omiten (ni se generan ni aparecen en la barra).
PAGES = [
    ("index", "Inicio"),
    ("constitucion", "Leer"),
    ("hallazgos", "Hallazgos"),
    ("simuladores", "Simuladores"),
    ("grafo", "Remisiones"),
    ("como-funciona", "Cómo funciona"),
    ("estudiante", "Modo estudiante"),
]
# Páginas técnicas: van a la derecha de la barra; estudiante cuelga de
# como-funciona y no tiene link propio.
TECNICAS = {"como-funciona", "estudiante"}
OCULTAS = {"estudiante"}
SITE = ROOT / "site"
css = (SITE / "common.css").read_text()
present = [(s, l) for s, l in PAGES if (SITE / "pages" / f"{s}.html").exists()]
extra = sorted(p.stem for p in (SITE / "pages").glob("*.html") if p.stem not in dict(PAGES))
assert not extra, f"páginas sin entrada en PAGES: {extra}"
data["paginas"] = [s for s, _ in present]
blob = json.dumps(data, ensure_ascii=False).replace("</", "<\\/")
sys.path.insert(0, str(ROOT / "tools"))
from sol import sol  # noqa: E402
from og import LAMINAS  # noqa: E402
SOLITO = sol(icono=True)
def nav(active):
    act = "como-funciona" if active == "estudiante" and "como-funciona" in dict(present) else active
    links = "".join(f'<a href="{s}.html"{" class=\'on\'" if s == act else ""}'
                    f'{" aria-current=page" if s == act else ""}>{l}</a>'
                    for s, l in present if s != "index" and s not in TECNICAS)
    tec = "".join(f'<a href="{s}.html" class="tec{" on" if s == act else ""}">{l}</a>'
                  for s, l in present if s in TECNICAS and s not in OCULTAS)
    return (f'<nav aria-label="Principal"><div><a href="index.html" class="brand">{SOLITO}'
            f'<b>Argen<span>LEAN</span></b></a>{links}{tec}</div></nav>')
M = data["manifest"]["source"]
MESES = "enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre".split()
_a, _m, _d = (int(x) for x in M["retrieved"][:10].split("-"))
PIE = (f'<footer><p>Texto oficial de la Constitución Nacional (Ley 24.430), tomado de InfoLEG el {_d} de {MESES[_m-1]} de {_a}. '
       'No es una edición oficial ni asesoramiento legal.</p>'
       '<p><a href="como-funciona.html">Cómo funciona</a> · '
       '<a href="https://github.com/agustindelmonti/ArgenLEAN">Colaborá en GitHub</a> · '
       'Tipografías: Archivo y Alegreya.</p></footer>')
dist = SITE / "dist"
dist.mkdir(parents=True, exist_ok=True)
# Vista previa al compartir (Open Graph y Twitter): título y descripción salen
# del <title> y la meta description de cada página; la imagen, de site/og
# (tools/og.py). Las URLs tienen que ser absolutas.
URL = "https://argenlean.vercel.app"
OG_IMG = {"estudiante": "como-funciona"}
def og(slug, html):
    t = re.search(r"<title>(.*?)</title>", html, re.S).group(1).strip()
    d = re.search(r'<meta name="description" content="([^"]*)"', html).group(1)
    img = OG_IMG.get(slug, slug)
    if slug in LAMINAS:  # el titular de la imagen, sin marcas
        t = re.sub(r"<[^>]+>", "", LAMINAS[slug][0]).replace("&nbsp;", " ")
    elif slug != "index":
        t = t.replace(" · ArgenLEAN", "")
    if not (SITE / "og" / f"{img}.png").exists():
        img = "index"
    page = URL + "/" + ("" if slug == "index" else f"{slug}.html")
    tags = (f'<link rel="canonical" href="{page}">'
            f'<meta property="og:type" content="website"><meta property="og:site_name" content="ArgenLEAN">'
            f'<meta property="og:locale" content="es_AR"><meta property="og:url" content="{page}">'
            f'<meta property="og:title" content="{t}"><meta property="og:description" content="{d}">'
            f'<meta property="og:image" content="{URL}/og/{img}.png"><meta property="og:image:width" content="1200">'
            f'<meta property="og:image:height" content="630"><meta property="og:image:alt" content="ArgenLEAN: {t}">'
            f'<meta name="twitter:card" content="summary_large_image"><meta name="twitter:title" content="{t}">'
            f'<meta name="twitter:description" content="{d}"><meta name="twitter:image" content="{URL}/og/{img}.png">')
    return html.replace("</head>", tags + "\n</head>", 1)
for slug, _ in present:
    tpl = (SITE / "pages" / f"{slug}.html").read_text()
    html = (tpl.replace("__CSS__", css).replace("__NAV__", nav(slug))
               .replace("__PAGE__", slug).replace("__PIE__", PIE)
               .replace("__SOL__", sol(sticker=True, clase="sol sticker")).replace("__SOLITO__", SOLITO)
               .replace("__DATA__", blob))
    html = og(slug, html)
    (dist / f"{slug}.html").write_text(html)
    print(dist / f"{slug}.html", len(html.encode()), "bytes")
print(len(present), "páginas,", data["teoremas"], "teoremas")
# Modo estudiante: script y teoremas de Lean, que cualquier página carga con
# <script src="estudiante.js"> y un contenedor data-lean-for="<id>".
import shutil
for f in (SITE / "estudiante.js", SITE / "libro.js", ROOT / "data" / "lean.json"):
    if f.exists():
        shutil.copy(f, dist / f.name)
(dist / "og").mkdir(exist_ok=True)
for f in (SITE / "og").glob("*.png"):
    shutil.copy(f, dist / "og" / f.name)
# Tipografías autoalojadas (SIL OFL).
(dist / "fonts").mkdir(exist_ok=True)
for f in (SITE / "fonts").glob("*"):
    shutil.copy(f, dist / "fonts" / f.name)
