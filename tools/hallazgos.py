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

# Mayorías especiales: (art, inciso o None, para qué, frase tal cual, fracción, base).
# La fracción y la base son nuestra lectura de la frase; Lean la vuelve a leer con
# `Argen.Reglas.clasificar` y el build falla si no coinciden (ver Reglas/Clausulas.lean).
# fracción: "mitad" (más de la mitad) o "dosTercios"; base: totalidad, presentes, votos o
# miembros (sin calificar).
MAYORIAS = [
    ("30", None, "Declarar la necesidad de reforma", "dos terceras partes, al menos, de sus miembros", "dosTercios", "miembros"),
    ("39", None, "Ley de iniciativa popular", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "mitad", "totalidad"),
    ("40", None, "Ley de consulta popular", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "mitad", "totalidad"),
    ("53", None, "Acusar en juicio político", "dos terceras partes de sus miembros presentes", "dosTercios", "presentes"),
    ("59", None, "Condenar en juicio político", "dos tercios de los miembros presentes", "dosTercios", "presentes"),
    ("66", None, "Corregir, remover o excluir a un legislador", "dos tercios de votos", "dosTercios", "votos"),
    ("66", None, "Aceptar la renuncia de un legislador", "mayoría de uno sobre la mitad de los presentes", "mitad", "presentes"),
    ("70", None, "Suspender a un legislador querellado", "dos tercios de votos", "dosTercios", "votos"),
    ("75", 2, "Ley convenio de coparticipación", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "mitad", "totalidad"),
    ("75", 3, "Asignaciones específicas de recursos coparticipables", "por ley especial aprobada por la mayoría absoluta de la totalidad de los miembros de cada Cámara", "mitad", "totalidad"),
    ("75", 22, "Denunciar un tratado con jerarquía constitucional", "previa aprobación de las dos terceras partes de la totalidad de los miembros de cada Cámara", "dosTercios", "totalidad"),
    ("75", 22, "Dar jerarquía constitucional a otro tratado de derechos humanos", "dos terceras partes de la totalidad de los miembros de cada Cámara para gozar de la jerarquía constitucional", "dosTercios", "totalidad"),
    ("75", 24, "Aprobar un tratado de integración latinoamericano", "con Estados de Latinoamérica requerirá la mayoría absoluta de la totalidad de los miembros de cada Cámara", "mitad", "totalidad"),
    ("75", 24, "Tratado de integración con otros Estados, 1.er paso", "mayoría absoluta de los miembros presentes de cada Cámara", "mitad", "presentes"),
    ("75", 24, "Tratado de integración con otros Estados, 2.º paso", "mayoría absoluta de la totalidad de los miembros de cada Cámara, después de ciento veinte días", "mitad", "totalidad"),
    ("75", 24, "Denunciar un tratado de integración", "mayoría absoluta de la totalidad da los miembros de cada Cámara", "mitad", "totalidad"),
    ("77", None, "Leyes electorales y de partidos políticos", "mayoría absoluta del total de los miembros de las Cámaras", "mitad", "totalidad"),
    ("79", None, "Delegar en comisión la aprobación en particular", "puede delegar en sus comisiones la aprobación en particular del proyecto, con el voto de la mayoría absoluta del total de sus miembros", "mitad", "totalidad"),
    ("79", None, "Aprobación en particular en comisión", "La aprobación en comisión requerirá el voto de la mayoría absoluta del total de sus miembros", "mitad", "totalidad"),
    ("81", None, "Revisora e insistencia de origen", "mayoría absoluta de los presentes", "mitad", "presentes"),
    ("81", None, "Revisora e insistencia de origen (agravada)", "dos terceras partes de los presentes", "dosTercios", "presentes"),
    ("83", None, "Insistir contra el veto", "mayoría de dos tercios de votos", "dosTercios", "votos"),
    ("85", None, "Ley de la Auditoría General de la Nación", "mayoría absoluta de los miembros de cada Cámara", "mitad", "miembros"),
    ("86", None, "Designar y remover al Defensor del Pueblo", "dos terceras partes de los miembros presentes de cada una de las Cámaras", "dosTercios", "presentes"),
    ("99", 3, "Ley de trámite de los DNU", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "mitad", "totalidad"),
    ("99", 4, "Acuerdo del Senado para jueces de la Corte", "dos tercios de sus miembros presentes", "dosTercios", "presentes"),
    ("101", None, "Interpelar al jefe de gabinete para una moción de censura", "mayoría absoluta de la totalidad de los miembros de cualquiera de las Cámaras", "mitad", "totalidad"),
    ("101", None, "Remover al jefe de gabinete", "mayoría absoluta de los miembros de cada una de las Cámaras", "mitad", "miembros"),
    ("114", None, "Ley del Consejo de la Magistratura", "mayoría absoluta de la totalidad de los miembros de cada Cámara", "mitad", "totalidad"),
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


def inciso_texto(d, k):
    import sys
    sys.path.insert(0, str(ROOT / "tools"))
    from gen_lean import incisos
    n, o, l = incisos(d)[k - 1]
    assert n == k
    return d["text"].encode()[o:o + l].decode()


def ident(i):
    if i == "Preambulo": return "preambulo"
    if i.startswith("T"): return "t" + i[1:]
    return "a" + i


def lit(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def nombre_clausula(i, inc, vistos):
    base = ident(i) + (f"i{inc}" if inc is not None else "")
    vistos[base] = vistos.get(base, 0) + 1
    return base if vistos[base] == 1 else f"{base}_{vistos[base]}"


def escribir_clausulas(may):
    """Reglas/Clausulas.lean: cada mayoría como dato tipado, atado a su cita."""
    L = ["import ArgenLEAN.Const", "import ArgenLEAN.Kernel.Cite", "import ArgenLEAN.Reglas.Umbral", "/-!",
         "# Mayorías especiales: de la frase al umbral", "",
         "Generado por `tools/hallazgos.py`. Cada cláusula tiene la frase tal cual está en la",
         "Constitución (y su inciso, si lo tiene) y el umbral que nosotros leímos en ella.",
         "Tres teoremas atan las dos cosas:", "",
         "- `citadas`: cada frase está en su artículo o inciso (si cambia el texto, no compila);",
         "- `leidas`: `clasificar`, un lector chico escrito en Lean, saca de cada frase el mismo",
         "  umbral que escribimos a mano (si una frase dijera «tres quintos», no compila);",
         "- los modelos de `Model/` toman sus umbrales de acá (ver `Reglas/Conexion.lean`).", "",
         "`clasificar` reconoce palabras clave, no entiende castellano: «dos tercios» y «dos",
         "terceras partes» dan lo mismo; «totalidad», «total» (y la errata «totalidad da los",
         "miembros») también. Una redacción que no use esas palabras no se reconoce: el build",
         "falla y hay que ampliar el lector a la vista.", "-/", "",
         "namespace Argen.Reglas", "", "open Argen", "",
         "/-- La fracción que pide una frase de mayoría. -/",
         "def fraccionDe (q : Text) : Option Fraccion :=",
         "  if q.contains law!\"dos tercios\" || q.contains law!\"dos terceras partes\" then some .dosTercios",
         "  else if q.contains law!\"mayoría absoluta\" || q.contains law!\"mayoría de uno sobre la mitad\" then some .mitad",
         "  else none", "",
         "/-- Sobre qué se cuenta. El orden importa: «la totalidad de los miembros presentes» no aparece. -/",
         "def baseDe (q : Text) : Option Base :=",
         "  if q.contains law!\"totalidad\" || q.contains law!\"del total\" then some .totalidad",
         "  else if q.contains law!\"presentes\" then some .presentes",
         "  else if q.contains law!\"votos\" then some .votos",
         "  else if q.contains law!\"miembros\" then some .miembros",
         "  else none", "",
         "def clasificar (q : Text) : Option Umbral :=",
         "  match fraccionDe q, baseDe q with",
         "  | some f, some b => some ⟨f, b⟩",
         "  | _, _ => none", "",
         "structure Clausula where",
         "  que : String",
         "  art : Article",
         "  inciso : Option Nat",
         "  frase : Text",
         "  umbral : Umbral", "",
         "def Clausula.citada (c : Clausula) : Bool :=",
         "  match c.inciso with",
         "  | some k => c.art.incSpeaks k c.frase",
         "  | none => c.art.speaks c.frase", "",
         "def Clausula.leida (c : Clausula) : Bool := clasificar c.frase == some c.umbral", "",
         "namespace Clausulas", ""]
    vistos = {}
    nombres = []
    for m in may:
        nm = nombre_clausula(m["art"], m["inc"], vistos)
        m["lean"] = "Argen.Reglas.Clausulas." + nm
        nombres.append(nm)
        inc = f"some {m['inc']}" if m["inc"] is not None else "none"
        L.append(f"/-- {m['que']} (art. {m['art']}{' inc. ' + str(m['inc']) if m['inc'] is not None else ''}). -/")
        L.append(f"def {nm} : Clausula := ⟨{lit(m["que"])}, Argen.{ident(m["art"])}, {inc}, law!{lit(m['cita'])}, ⟨.{m['frac']}, .{m['base']}⟩⟩\n")
    L.append("end Clausulas\n")
    L.append("def clausulas : List Clausula := [" + ", ".join("Clausulas." + n for n in nombres) + "]\n")
    L.append("/-- Cada frase está en su artículo o inciso. -/")
    L.append("theorem citadas : clausulas.all (·.citada) = true := by decide +kernel\n")
    L.append("/-- El lector `clasificar` saca de cada frase el umbral que escribimos a mano. -/")
    L.append("theorem leidas : clausulas.all (·.leida) = true := by decide +kernel\n")
    L.append(f"theorem cuantas : clausulas.length = {len(may)} := by decide\n")
    distintos = len(set((m["frac"], m["base"]) for m in may))
    L.append(f"/-- Lo que lee `clasificar` en las {len(may)} frases da {distintos} umbrales distintos. El conteo es sobre la salida")
    L.append("    del lector, no sobre el campo escrito a mano (que `leidas` ya iguala al del lector). -/")
    L.append(f"theorem umbrales_distintos : (clausulas.filterMap (clasificar ·.frase)).eraseDups.length = {distintos} := by decide +kernel\n")
    L.append("/-! ## Cobertura")
    L.append("")
    L.append("La lista de cláusulas es nuestra. Este teorema no prueba que esté completa frase por frase,")
    L.append("pero sí que ninguna disposición que diga «mayoría», «tercios» o «terceras» quedó afuera sin")
    L.append("motivo: o tiene al menos una cláusula, o está en `noClasificadas`. No detecta una segunda")
    L.append("mayoría dentro de un artículo que ya tiene una, ni remisiones como «por igual mayoría» (art. 83)")
    L.append("o «con igual número de votos» (art. 79), que no se clasifican. -/\n")
    L.append("def palabrasMayoria : List Text := [law!\"mayoría\", law!\"tercios\", law!\"terceras\"]\n")
    L.append("/-- Disposiciones que mencionan una mayoría pero no fijan un umbral de votación, con el motivo. -/")
    L.append("def noClasificadas : List (String × String) := [")
    L.append("  (\"64\", \"«mayoría absoluta de sus miembros» es el quórum para sesionar, no un umbral de votación\")]\n")
    L.append("theorem cobertura : (constitution.filter (fun a => palabrasMayoria.any a.speaks)).all")
    L.append("    (fun a => clausulas.any (·.art.id == a.id) || noClasificadas.any (·.1 == a.id)) = true := by")
    L.append("  decide +kernel\n")
    amb = [m["art"] for m in may if m["base"] == "miembros"]
    L.append("/-- Las que dicen «miembros» sin aclarar si son los presentes o la totalidad. -/")
    L.append("theorem sin_calificar : (clausulas.filter (·.umbral.base == .miembros)).map (·.art.id) = [" + ", ".join(lit(a) for a in amb) + "] := by decide\n")
    L.append("end Argen.Reglas\n")
    (ROOT / "ArgenLEAN" / "Reglas" / "Clausulas.lean").write_text("\n".join(L))
    return distintos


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
    L.append("/-- El estado de cada transitoria tal como lo etiquetamos a mano en `tools/hallazgos.py`.")
    L.append("    `Reglas/Transitorias.lean` lo vuelve a calcular desde los plazos y los hechos. -/")
    L.append("def estadoTransitorias : List (String × String) := [" + ", ".join(f'("{t}", "{e}")' for t, e, _ in TRANSITORIAS) + "]\n")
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
    L.append("/-- Ninguna de las cinco disposiciones que tratan el estado de sitio (arts. 23, 43 y 61 enteros;")
    L.append("    art. 75 inc. 29 y art. 99 inc. 16) dice «días», «meses» ni «plazo». Es un chequeo literal: no")
    L.append("    descarta un plazo dicho de otra forma. -/")
    L.append("theorem sitio_sin_plazo : [law!\"días\", law!\"meses\", law!\"plazo\"].all (fun w =>")
    L.append("    !a23.speaks w && !a43.speaks w && !a61.speaks w && !a75.incSpeaks 29 w && !a99.incSpeaks 16 w) = true := by")
    L.append("  decide +kernel\n")
    L.append("/-- Esos incisos sí hablan del estado de sitio. -/")
    L.append("cite sitio_75_29 : a75 inc 29 says \"estado de sitio\"\n")
    L.append("cite sitio_99_16 : a99 inc 16 says \"estado de sitio\"\n")
    # mayorías
    may = []
    for k, (i, inc, que, q, frac, base) in enumerate(MAYORIAS):
        assert q in docs[i]["text"], (i, q)
        if inc is not None:
            assert q in inciso_texto(docs[i], inc), (i, inc, q)
        may.append({"art": i, "inc": inc, "que": que, "cita": q, "frac": frac, "base": base})
    # Las cláusulas viven en Reglas/Clausulas.lean (ver escribir_clausulas).
    umbrales = escribir_clausulas(may)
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
            "redundancias": reds, "apariciones": apar, "citas": citas, "erratas": err, "mayorias": may,
            "umbrales_distintos": umbrales}
    (ROOT / "data" / "hallazgos.json").write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n")
    print("muerto", bm, bt, total, pct / 10, "%")


if __name__ == "__main__":
    main()
