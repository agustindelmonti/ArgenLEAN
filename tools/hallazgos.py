#!/usr/bin/env python3
"""Fuente única de los hallazgos. Genera data/hallazgos.json (para el sitio) y
ArgenLEAN/Hallazgos/Generado.lean (cada cita es un teorema: si el texto no la
contiene, `lake build` falla).

Nivel de verificación de cada hallazgo:
  "Lean": el kernel prueba lo que se afirma sobre el texto (citas, ausencias, conteos).
  "Leído": la cita la verifica Lean; la lectura jurídica/histórica no.

Qué NO prueba Lean acá: las listas de abajo (qué es derecho muerto, qué es una
redundancia, qué es una errata, qué mayorías hay) son una selección nuestra,
hecha leyendo el texto. Lean comprueba que cada cita está en el texto de InfoLEG
y hace las sumas; la clasificación no.
"""
import json, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent

# Fragmentos que regulan algo que ya ocurrió o que ya no puede ocurrir.
MUERTO = [
    ("15", "los pocos que hoy existen quedan libres desde la jura de esta Constitución; y una ley especial reglará las indemnizaciones a que dé lugar esta declaración",
     "Libera a los esclavos que existían al jurarse la Constitución (1853) y manda indemnizar a sus dueños.", "1853"),
    ("46", None, "Reparte los diputados de la primera Legislatura (1854) entre las 14 provincias de entonces.", "1854"),
    ("47", "Para la segunda Legislatura deberá realizarse el censo general, y arreglarse a él el número de diputados",
     "Manda hacer un censo para la segunda Legislatura, que se reunió en 1856.", "1856"),
    ("49", "Por esta vez las Legislaturas de las provincias reglarán los medios de hacer efectiva la elección directa de los diputados de la Nación",
     "Regla de una sola vez para la primera elección de diputados.", "1854"),
    ("50", "a cuyo efecto los nombrados para la primera Legislatura, luego que se reúnan, sortearán los que deban salir en el primer período",
     "Sorteo de los diputados de la primera Legislatura que salen en el primer bienio.", "1854"),
    ("112", "En la primera instalación de la Corte Suprema, los individuos nombrados prestarán juramento en manos del Presidente de la Nación, de desempeñar sus obligaciones, administrando justicia bien y legalmente, y en conformidad a lo que prescribe la Constitución.",
     "Juramento de los primeros jueces de la Corte Suprema, que se instaló en 1863.", "1863"),
    ("55", "disfrutar de una renta anual de dos mil pesos fuertes o de una entrada equivalente",
     "Exige a senadores (y por el art. 89 al presidente) una renta en pesos fuertes, moneda extinguida en 1881. Es inaplicable y nunca se exige.", "1881"),
]

# Disposiciones transitorias: estado al 2026.
TRANSITORIAS = [
    ("T1", "vigente", "Malvinas: objetivo permanente."),
    ("T2", "vigente", "Piso para las acciones positivas del art. 37."),
    ("T3", "agotada", "Ley de iniciativa popular en 18 meses (hasta febrero de 1996). La Ley 24.747 se sancionó en noviembre de 1996: nueve meses tarde."),
    ("T4", "agotada", "Elección indirecta de senadores 1995-1998; mandatos hasta el 9/12/2001."),
    ("T5", "agotada", "Elección de todo el Senado en 2001 y sorteo de los bienios."),
    ("T6", "incumplida", "Régimen de coparticipación antes del fin de 1996. Nunca se sancionó: el plazo venció hace 30 años y la cláusula de congelamiento sigue rigiendo. No se cuenta como texto que ya no rige: el mandato sigue pendiente."),
    ("T7", "vigente", "Atribuciones del Congreso en la Ciudad mientras sea capital."),
    ("T8", "agotada", "Caducidad de la legislación delegada preexistente a los cinco años (1999), prorrogada por leyes hasta 2010."),
    ("T9", "agotada", "El mandato de Menem en 1994 cuenta como primer período."),
    ("T10", "agotada", "El mandato que empezó el 8/7/1995 termina el 10/12/1999."),
    ("T11", "agotada", "Límite de edad de los jueces (art. 99 inc. 4) desde 1999."),
    ("T12", "agotada", "Jefe de gabinete desde el 8/7/1995."),
    ("T13", "agotada", "Designación de jueces por el Consejo de la Magistratura a los 360 días."),
    ("T14", "agotada", "Causas de juicio político en trámite al instalarse el Consejo (1998)."),
    ("T15", "agotada", "Transición de la Ciudad de Buenos Aires. Pedía elegir jefe de Gobierno en 1995: se eligió el 30/6/1996. La ley del art. 129 debía salir en 270 días (mayo de 1995): la Ley 24.588 es de noviembre de 1995."),
    ("T16", "agotada", "Vigencia y jura del 24 de agosto de 1994."),
    ("T17", "agotada", "El texto ordenado reemplaza al anterior: se agotó al publicarse."),
]

# Pasajes repetidos en dos o más disposiciones.
REDUNDANCIAS = [
    (["60", "115"], "sujeta a acusación, juicio y castigo conforme a las leyes ante los tribunales ordinarios",
     "Efecto del juicio político (art. 60) y del jurado de enjuiciamiento (art. 115): la misma frase dos veces."),
    (["48", "55"], "y ser natural de la provincia que lo elija, o con dos años de residencia inmediata en ella.",
     "Requisito de origen o residencia, idéntico para diputados y senadores."),
    (["100", "104"], "una memoria detallada del estado de la Nación en lo relativo a los negocios de",
     "La memoria anual de los ministros: art. 104 (1853) y art. 100 inc. 10 (1994) la piden dos veces."),
    (["100", "106"], "pero no votar.",
     "Ministros y jefe de gabinete pueden ir al Congreso y debatir sin votar: art. 106 (1853) y art. 100 inc. 9 (1994)."),
    (["99", "100"], "a consideración de la Comisión Bicameral Permanente",
     "El trámite de los DNU se describe en el art. 99 inc. 3 y otra vez en el art. 100 inc. 13."),
    (["75", "125"], "la inmigración, la construcción de ferrocarriles y canales navegables, la colonización de tierras de propiedad",
     "El programa económico de 1853 (ferrocarriles, canales, colonización) está dos veces: para la Nación y para las provincias."),
    (["81", "83"], "podrá repetirse en las sesiones de aquel año.", "Regla de no repetir un proyecto rechazado en el mismo año."),
    (["97", "98"], "sus integrantes serán proclamados como Presidente y vicepresidente de la Nación.",
     "Los dos supuestos de victoria en primera vuelta repiten la misma consecuencia."),
]

# Una palabra o frase que aparece en exactamente estas disposiciones (lo prueba el kernel).
APARICIONES = [
    ("jurados", ["24", "75", "118"], "El juicio por jurados se promete tres veces desde 1853 y nunca se implementó en la justicia federal."),
    ("estado de sitio", ["23", "43", "61", "75", "99"], "El estado de sitio aparece en cinco artículos, ninguno con un plazo máximo."),
    ("pesos fuertes", ["55"], "Única mención de una moneda: el peso fuerte, extinguido en 1881."),
    ("esclavos", ["15"], "La esclavitud sigue en el texto."),
    ("República", ["3", "10", "15", "20", "23", "35", "61", "75", "118", "120", "T12"], "El art. 35 admite tres nombres; la Constitución usa \"Nación\" y en once disposiciones \"República\"."),
]

# Citas con su lectura (la cita la verifica Lean; la lectura no).
CITAS = [
    ("30", "dos terceras partes, al menos, de sus miembros", "quorum", "Leído",
     "Reforma constitucional: no dice si son los presentes, la totalidad o el Congreso reunido. Desde 1860 se discute."),
    ("75", "dos terceras partes de la totalidad de los miembros de cada Cámara", "quorum", "Lean",
     "Cuando la Constitución quiere decir 'totalidad', lo dice (art. 75 inc. 22). El art. 30 no lo dice."),
    ("83", "mayoría de dos tercios de votos", "quorum", "Lean", "Insistencia contra el veto: dos tercios de votos, no de miembros."),
    ("82", "se excluye, en todos los casos, la sanción tácita o ficta", "dnu", "Leído",
     "Pero un DNU sigue vigente mientras ambas Cámaras no lo rechacen (Ley 26.122, art. 24)."),
    ("99", "materia penal, tributaria, electoral o de régimen de los partidos políticos", "dnu", "Lean", "Materias prohibidas para los DNU."),
    ("97", "más del cuarenta y cinco por ciento de los votos afirmativos válidamente emitidos", "balotaje", "Lean", "Primera vuelta: más del 45 %."),
    ("98", "una diferencia mayor de diez puntos porcentuales", "balotaje", "Lean", "Primera vuelta con 40 %: diez puntos de ventaja estrictos."),
    ("90", "por un solo período consecutivo", "reeleccion", "Lean", "Reelección: un período consecutivo, sin tope total."),
    ("54", "correspondiendo dos bancas al partido político que obtenga el mayor número de votos", "senado", "Lean", "Dos bancas al primero, una al segundo."),
    ("45", "uno por cada treinta y tres mil habitantes o fracción que no baje de dieciséis mil quinientos", "diputados", "Lean",
     "Con el censo 2022 la letra da 1395 diputados; hay 257."),
    ("89", "las demás calidades exigidas para ser elegido senador", "muerto", "Leído",
     "Por remisión al art. 55, la renta en pesos fuertes también se exige al presidente."),
    ("75", "Códigos Civil, Comercial, Penal, de Minería, y del Trabajo y Seguridad Social", "inconsistencia", "Leído",
     "El Congreso dicta cinco códigos (art. 75 inc. 12)..."),
    ("126", "Códigos Civil, Comercial, Penal y de Minería", "inconsistencia", "Leído",
     "...pero a las provincias solo se les prohíbe dictar cuatro (art. 126): el de Trabajo y Seguridad Social no figura. Además, desde 2015 el Civil y el Comercial son un solo código."),
    ("99", "por un término limitado", "sitio", "Leído", "El estado de sitio es 'por un término limitado', sin número."),
    ("69", "pena de muerte", "muerto", "Leído", "Inmunidad de arresto salvo flagrancia en crimen con 'pena de muerte', abolida en Argentina en 2008."),
    ("25", "fomentará la inmigración europea", "anacronismo", "Leído", "Preferencia por la inmigración europea."),
    ("2", "sostiene el culto católico apostólico romano", "anacronismo", "Leído", "Sostén del culto católico."),
    ("73", "Los eclesiásticos regulares no pueden ser miembros del Congreso", "anacronismo", "Leído", "Inhabilidad de los religiosos de órdenes."),
    ("21", "Todo ciudadano argentino está obligado a armarse", "anacronismo", "Leído", "Servicio de armas obligatorio; el servicio militar obligatorio se suspendió en 1994."),
    ("24", "el establecimiento del juicio por jurados", "mandato", "Leído", "Mandato al Congreso de 1853, incumplido a nivel federal."),
    ("T6", "antes de la finalización del año 1996", "mandato", "Leído", "Plazo vencido para la ley de coparticipación."),
    ("T15", "El jefe de Gobierno será elegido durante el año mil novecientos noventa y cinco.", "mandato", "Leído", "Se eligió en 1996."),
]

# Mayorías: cada redacción tal cual aparece. base: sobre qué se cuenta.
MAYORIAS = [
    ("30", "Declarar la necesidad de reforma", "dos terceras partes, al menos, de sus miembros", "miembros (sin calificar)"),
    ("39", "Ley de iniciativa popular", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "totalidad"),
    ("40", "Ley de consulta popular", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "totalidad"),
    ("53", "Acusar en juicio político", "dos terceras partes de sus miembros presentes", "presentes"),
    ("59", "Condenar en juicio político", "dos tercios de los miembros presentes", "presentes"),
    ("66", "Corregir, remover o excluir a un legislador", "dos tercios de votos", "votos"),
    ("66", "Aceptar la renuncia de un legislador", "mayoría de uno sobre la mitad de los presentes", "presentes"),
    ("70", "Suspender a un legislador querellado", "dos tercios de votos", "votos"),
    ("75", "Ley convenio de coparticipación (inc. 2)", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "totalidad"),
    ("75", "Jerarquía constitucional de tratados (inc. 22)", "dos terceras partes de la totalidad de los miembros de cada Cámara", "totalidad"),
    ("75", "Integración con Estados no latinoamericanos, 1.er paso (inc. 24)", "mayoría absoluta de los miembros presentes de cada Cámara", "presentes"),
    ("77", "Leyes electorales y de partidos políticos", "mayoría absoluta del total de los miembros de las Cámaras", "total"),
    ("79", "Aprobación en particular en comisión", "mayoría absoluta del total de sus miembros", "total"),
    ("81", "Revisora e insistencia de origen", "mayoría absoluta de los presentes", "presentes"),
    ("81", "Revisora e insistencia de origen (agravada)", "dos terceras partes de los presentes", "presentes"),
    ("83", "Insistir contra el veto", "mayoría de dos tercios de votos", "votos"),
    ("85", "Ley de la Auditoría General de la Nación", "mayoría absoluta de los miembros de cada Cámara", "miembros (sin calificar)"),
    ("86", "Designar y remover al Defensor del Pueblo", "dos terceras partes de los miembros presentes de cada una de las Cámaras", "presentes"),
    ("99", "Ley de trámite de los DNU (inc. 3)", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "totalidad"),
    ("99", "Acuerdo del Senado para jueces de la Corte (inc. 4)", "dos tercios de sus miembros presentes", "presentes"),
    ("101", "Interpelar al jefe de gabinete para una moción de censura", "mayoría absoluta de la totalidad de los miembros de cualquiera de las Cámaras", "totalidad"),
    ("101", "Remover al jefe de gabinete", "mayoría absoluta de los miembros de cada una de las Cámaras", "miembros (sin calificar)"),
    ("114", "Ley del Consejo de la Magistratura", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "totalidad"),
]

# Posibles erratas en el texto de InfoLEG (no cotejado con el Boletín Oficial).
# (id, dice, debería, nota, contraste opcional: (id, frase que muestra la forma usual)).
ERRATAS = [
    ("T11", "Undécimo.", "Undécima.", "Las otras 16 transitorias usan el femenino (Primera, Segunda...). La undécima dice 'Undécimo'.",
     ("T12", "Duodécima.")),
    ("123", "Artículo 5° ", "Artículo 5º ", "Usa el signo de grado (°, U+00B0) en vez del ordinal (º, U+00BA), que es el que usan la remisión del art. 17 («Artículo 4º») y los encabezados de los arts. 1 a 9.",
     ("17", "Artículo 4º")),
    ("T15", "de esta Constitución\nHasta tanto", "de esta Constitución.\nHasta tanto", "Falta el punto final del tercer párrafo.", None),
    ("T12", "el 8 de julio de 1995 hasta esa fecha", "el 8 de julio de 1995; hasta esa fecha", "Falta puntuación entre dos oraciones.", None),
    ("75", "la totalidad da los miembros", "la totalidad de los miembros", "Inc. 24, denuncia de tratados de integración: «da» en lugar de «de». Las otras seis veces el art. 75 dice «de los miembros».",
     ("75", "la totalidad de los miembros")),
]


def ident(i):
    if i == "Preambulo": return "preambulo"
    if i.startswith("T"): return "t" + i[1:]
    return "a" + i


def lit(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def main():
    docs = {d["id"]: d for d in json.loads((ROOT / "data" / "constitucion.json").read_text())}
    total = sum(len(d["text"].encode()) for d in docs.values())
    L = ["import ArgenLEAN.Const", "import ArgenLEAN.Kernel.Cite", "/-!",
         "# Hallazgos verificados por el kernel", "",
         "Generado por `tools/hallazgos.py`. Cada `cite` es un teorema: si el texto",
         "oficial no contiene la cita, el archivo no compila.", "-/", "",
         "namespace Argen.Hallazgos", "", "open Argen", ""]
    # derecho muerto
    L.append("/-! ## Derecho muerto en el articulado -/\n")
    muertos = []
    for k, (i, q, why, desde) in enumerate(MUERTO):
        q = q or docs[i]["text"]
        assert q in docs[i]["text"], (i, q)
        L.append(f"/-- {why} -/")
        L.append(f"cite muerto{k} : {ident(i)} says {lit(q)}\n")
        muertos.append({"id": i, "cita": q, "motivo": why, "desde": desde, "bytes": len(q.encode())})
    L.append("def fragmentosMuertos : List (Article × Text) := [")
    L.append(",\n".join(f"  ({ident(m['id'])}, law!{lit(m['cita'])})" for m in muertos))
    L.append("]\n")
    L.append("theorem fragmentos_estan : fragmentosMuertos.all (fun (a, q) => a.speaks q) = true := by decide +kernel\n")
    bm = sum(m["bytes"] for m in muertos)
    L.append(f"theorem bytes_fragmentos : (fragmentosMuertos.map (·.2.len)).sum = {bm} := by decide +kernel\n")
    # transitorias
    L.append("/-! ## Disposiciones transitorias agotadas -/\n")
    ag = [t for t, e, _ in TRANSITORIAS if e == "agotada"]
    L.append("def transitoriasAgotadas : List Article := [" + ", ".join(ident(t) for t in ag) + "]\n")
    bt = sum(len(docs[t]["text"].encode()) for t in ag)
    L.append(f"theorem bytes_transitorias : (transitoriasAgotadas.map (·.text.len)).sum = {bt} := by decide +kernel\n")
    L.append(f"theorem total_texto : (constitution.map (·.text.len)).sum = {total} := total_bytes\n")
    pct = (bm + bt) * 1000 // total
    L.append(f"/-- Fragmentos que ya no rigen más transitorias agotadas: {pct // 10},{pct % 10} % de los bytes del texto")
    L.append("    (por mil, truncado). Usa las sumas de arriba: si cambia la selección, cambia el número. La")
    L.append("    selección es nuestra; la T6 (incumplida) no se cuenta. -/")
    L.append("theorem por_mil_muerto :")
    L.append("    ((fragmentosMuertos.map (·.2.len)).sum + (transitoriasAgotadas.map (·.text.len)).sum) * 1000")
    L.append(f"      / (constitution.map (·.text.len)).sum = {pct} := by")
    L.append("  rw [bytes_fragmentos, bytes_transitorias, total_bytes]\n")
    # redundancias
    L.append("/-! ## Redundancias -/\n")
    reds = []
    for k, (ids, q, why) in enumerate(REDUNDANCIAS):
        for i in ids: assert q in docs[i]["text"], (i, q)
        L.append(f"/-- {why} -/")
        L.append(f"theorem redundancia{k} : " + " ∧ ".join(f"Says {ident(i)} (law!{lit(q)})" for i in ids) + " := by")
        L.append("  refine ⟨" + ", ".join("?_" for _ in ids) + "⟩ <;> exact Article.speaks_iff.mp (by decide +kernel)\n")
        reds.append({"ids": ids, "cita": q, "nota": why})
    apar = []
    for k, (q, ids, why) in enumerate(APARICIONES):
        real = [d["id"] for d in docs.values() if q in d["text"]]
        assert real == ids, (q, real)
        L.append(f"/-- {why} -/")
        L.append(f"theorem aparece{k} : (constitution.filter (fun a => a.speaks law!{lit(q)})).map (·.id) = [{', '.join(lit(i) for i in ids)}] := by decide +kernel\n")
        apar.append({"frase": q, "ids": ids, "nota": why})
    # citas
    L.append("/-! ## Citas con lectura -/\n")
    citas = []
    for k, (i, q, tema, nivel, why) in enumerate(CITAS):
        assert q in docs[i]["text"], (i, q)
        L.append(f"/-- {why} -/")
        L.append(f"cite cita{k} : {ident(i)} says {lit(q)}\n")
        citas.append({"id": i, "cita": q, "tema": tema, "nivel": nivel, "nota": why})
    L.append("/-- El art. 30 no dice 'totalidad'; el art. 75 sí. -/")
    L.append("absent art30_sin_totalidad : a30 lacks \"totalidad\"\n")
    L.append("/-- El art. 126 no prohíbe a las provincias un código del trabajo. -/")
    L.append("absent art126_sin_trabajo : a126 lacks \"Trabajo\"\n")
    L.append("/-- Los arts. 23 y 61 no dicen «días». Los arts. 75 y 99 también tratan el estado de sitio, pero")
    L.append("    dicen «días» en otros incisos: hasta que el texto se divida en incisos no se pueden chequear. -/")
    L.append("theorem sitio_sin_dias : a23.speaks law!\"días\" = false ∧ a61.speaks law!\"días\" = false := by decide +kernel\n")
    # mayorías
    L.append(f"/-! ## Mayorías especiales: {len(MAYORIAS)} relevadas (selección nuestra, no exhaustiva)")
    L.append("")
    L.append("Cada cita prueba que la frase está en el artículo, no en el inciso que dice el comentario:")
    L.append("el texto todavía no está dividido en incisos. -/\n")
    may = []
    for k, (i, que, q, base) in enumerate(MAYORIAS):
        assert q in docs[i]["text"], (i, q)
        L.append(f"/-- {que} (base: {base}). -/")
        L.append(f"cite mayoria{k} : {ident(i)} says {lit(q)}\n")
        may.append({"art": i, "que": que, "cita": q, "base": base})
    # erratas
    L.append("/-! ## Erratas -/\n")
    err = []
    for k, (i, mal, bien, why, contraste) in enumerate(ERRATAS):
        assert mal in docs[i]["text"], (i, mal)
        # Partes: la errata está; si la forma correcta no aparece en el mismo artículo,
        # se prueba que falta; si hay contraste, se prueba que la forma usual está allí.
        props = [f"Says {ident(i)} (law!{lit(mal)})"]
        pfs = ["Article.speaks_iff.mp (by decide +kernel)"]
        if bien not in docs[i]["text"]:
            props.append(f"{ident(i)}.speaks (law!{lit(bien)}) = false"); pfs.append("by decide +kernel")
        if contraste:
            ci, cq = contraste
            assert cq in docs[ci]["text"], contraste
            props.append(f"Says {ident(ci)} (law!{lit(cq)})"); pfs.append("Article.speaks_iff.mp (by decide +kernel)")
        L.append(f"/-- {why} -/")
        L.append(f"theorem errata{k} : " + " ∧ ".join(props) + " :=")
        L.append("  ⟨" + ", ".join(pfs) + "⟩\n")
        err.append({"id": i, "dice": mal, "deberia": bien, "nota": why})
    L.append("/-- La transitoria decimosexta termina sin punto final. -/")
    L.append("theorem errata_t16_sin_punto : t16.text.slice (t16.text.len - 1) 1 ≠ law!\".\" := by decide +kernel\n")
    err.append({"id": "T16", "dice": "juren esta Constitución", "deberia": "juren esta Constitución.", "nota": "Termina sin punto final."})
    L.append("end Argen.Hallazgos\n")
    out = ROOT / "ArgenLEAN" / "Hallazgos" / "Generado.lean"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(L))
    data = {"total_bytes": total, "muerto": {"fragmentos": muertos, "bytes_fragmentos": bm,
            "transitorias": [{"id": t, "estado": e, "nota": n, "bytes": len(docs[t]["text"].encode())} for t, e, n in TRANSITORIAS],
            "bytes_transitorias": bt, "por_mil": pct},
            "redundancias": reds, "apariciones": apar, "citas": citas, "erratas": err, "mayorias": may}
    (ROOT / "data" / "hallazgos.json").write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n")
    print("muerto", bm, bt, total, pct / 10, "%")


if __name__ == "__main__":
    main()
