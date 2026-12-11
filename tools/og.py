#!/usr/bin/env python3
"""Imágenes para compartir (Open Graph, 1200×630), una por página.

Arma una lámina con el estilo de la portada (bandera, calcomanía del sol,
titular) y la fotografía con Playwright en site/og/<slug>.png. Las PNG se
commitean: el CI no necesita navegador. Correr de nuevo si cambia un texto
de OG o el sol:  python3 tools/og.py
"""
import pathlib, subprocess, sys, tempfile, json

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from sol import sol  # noqa: E402

# slug -> (titular, bajada). El <em> va en celeste, como en la portada.
LAMINAS = {
    "index": ("La&nbsp;Constitución, revisada <em>letra por letra</em>.",
              "Casi el 10 % ya no rige. 36 senadores pueden sostener un DNU. El texto publicado tiene erratas."),
    "constitucion": ("Leé la Constitución <em>como un libro</em>.",
                     "Artículo por artículo, con lo que ya no rige tachado."),
    "hallazgos": ("Lo que apareció al <em>revisarla</em>.",
                  "Lo que ya no rige, tres mayorías ambiguas, frases repetidas y erratas."),
    "simuladores": ("¿Alcanzan <em>los votos</em>?",
                    "Veto, DNU, reforma, reelección y balotaje, con la regla tal como está escrita."),
    "grafo": ("Qué artículo <em>cita a cuál</em>.",
              "El mapa de remisiones de la Constitución, con lo vigente y lo que ya no rige."),
    "como-funciona": ("Cada cita y cada cuenta, <em>comprobadas</em>.",
                      "La Constitución cargada en Lean 4 y revisada por computadora."),
}

FONTS = (ROOT / "site" / "fonts").as_uri()
CSS = f"""
@font-face{{font-family:Archivo;src:url({FONTS}/archivo.woff2);font-weight:100 900;font-stretch:62% 125%}}
@font-face{{font-family:Alegreya;src:url({FONTS}/alegreya.woff2);font-weight:400 900}}
*{{box-sizing:border-box;margin:0}}
html,body{{width:1200px;height:630px;overflow:hidden}}
body{{display:grid;grid-template-columns:700px 500px;background:#F5F8FC;color:#13294B;font-family:Archivo,sans-serif}}
.txt{{padding:56px 40px 52px 64px;display:flex;flex-direction:column}}
.marca{{display:flex;align-items:center;gap:12px;font:800 30px/1 Archivo;font-stretch:112%;letter-spacing:-.01em}}
.marca svg{{width:44px;height:44px}}
.marca span{{color:#1D5A96}}
h1{{margin-top:auto;font-size:68px;font-weight:800;font-stretch:116%;line-height:.98;letter-spacing:-.035em;max-width:12ch}}
h1 em{{font-style:normal;color:#1D5A96}}
p{{margin-top:26px;font:400 28px/1.3 Alegreya,serif;color:#46566F;max-width:32ch}}
.campo{{position:relative;background:#74ACDF;overflow:hidden;display:grid;place-items:center;isolation:isolate}}
.campo::before{{content:"";position:absolute;inset:33.3% 0;background:#fff;z-index:-1}}
.st{{width:400px;height:400px;rotate:-9deg;filter:drop-shadow(0 2px 1px rgb(19 41 75/.18)) drop-shadow(0 14px 22px rgb(19 41 75/.28))}}
.st svg{{width:100%;height:100%;display:block}}
.etq{{position:absolute;right:30px;bottom:44px;rotate:6deg;background:#fff;border-radius:10px;padding:13px 18px 12px;font:800 20px/1.1 Archivo;font-stretch:118%;letter-spacing:.02em;text-transform:uppercase;box-shadow:0 0 0 5px #fff,0 10px 20px -6px rgb(19 41 75/.45)}}
.etq small{{display:block;font:600 15px/1.3 Archivo;letter-spacing:.08em;color:#1D5A96;margin-top:4px}}
"""


def lamina(titular, bajada):
    return (f'<!doctype html><meta charset="utf-8"><style>{CSS}</style>'
            f'<div class="txt"><div class="marca">{sol(icono=True)}<b>Argen<span>LEAN</span></b></div>'
            f'<h1>{titular}</h1><p>{bajada}</p></div>'
            f'<div class="campo"><div class="st">{sol(sticker=True, clase="sticker")}</div>'
            f'<div class="etq">Constitución Nacional<small>1853 · reformada en 1994</small></div></div>')


SHOT = r"""
const {chromium} = require('playwright');
const jobs = JSON.parse(process.argv[1]);
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({viewport: {width: 1200, height: 630}, deviceScaleFactor: 1});
  for (const [src, out] of jobs) {
    await p.goto('file://' + src);
    await p.evaluate(() => document.fonts.ready);
    await p.screenshot({path: out});
    console.log(out);
  }
  await b.close();
})();
"""

if __name__ == "__main__":
    out = ROOT / "site" / "og"
    out.mkdir(exist_ok=True)
    tmp = pathlib.Path(tempfile.mkdtemp())
    jobs = []
    for slug, (t, b) in LAMINAS.items():
        f = tmp / f"{slug}.html"
        f.write_text(lamina(t, b))
        jobs.append([str(f), str(out / f"{slug}.png")])
    subprocess.run(["node", "-e", SHOT, json.dumps(jobs)], check=True)
