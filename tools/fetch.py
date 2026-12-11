#!/usr/bin/env python3
"""Descarga (o toma de un archivo local) el texto oficial de la Constitución
Nacional publicado por InfoLEG (Ley 24.430, norma 804) y registra su SHA-256.

    python3 tools/fetch.py                       # descarga a data/raw/norma.htm
    python3 tools/fetch.py --from ~/norma.htm    # usa un HTML guardado a mano
"""
import argparse, hashlib, json, pathlib, shutil, urllib.request, datetime

URL = "https://servicios.infoleg.gob.ar/infolegInternet/anexos/0-4999/804/norma.htm"
ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw" / "norma.htm"
MANIFEST = ROOT / "data" / "MANIFEST.json"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--from", dest="src", help="HTML local en lugar de descargar")
    ap.add_argument("--user-agent", default="ArgenLEAN/0.1 (+https://github.com/agustindelmonti/ArgenLEAN)")
    a = ap.parse_args()
    RAW.parent.mkdir(parents=True, exist_ok=True)
    if a.src:
        shutil.copyfile(a.src, RAW)
    else:
        req = urllib.request.Request(URL, headers={"User-Agent": a.user_agent})
        with urllib.request.urlopen(req, timeout=60) as r:
            RAW.write_bytes(r.read())
    data = RAW.read_bytes()
    m = json.loads(MANIFEST.read_text()) if MANIFEST.exists() else {}
    m["source"] = {
        "url": URL,
        "norma": "Ley 24.430 — Constitución de la Nación Argentina (texto 1994)",
        "sha256": hashlib.sha256(data).hexdigest(),
        "bytes": len(data),
        "retrieved": datetime.date.today().isoformat(),
    }
    MANIFEST.write_text(json.dumps(m, ensure_ascii=False, indent=2) + "\n")
    print(m["source"])


if __name__ == "__main__":
    main()
