# ArgenLEAN: estado del traspaso (2026-12-11)

## Estado
- 2026-12-11: todo compila (`lake build`), 168 teoremas, auditoría OK. Texto de InfoLEG descargado (UA honesto `ArgenLEAN/0.1`; con UA de navegador lo bloquea el control de permisos).
- `Kernel/Text.lean` y `Kernel/Syntax.lean` son copia casi literal de chiLEAN (compilan allí en v4.36.0), solo cambia el namespace a `Argen`. Riesgo bajo.
- `Kernel/Article.lean`, `Kernel/Search.lean`, `Kernel/Cite.lean`: nuevos/adaptados, escritos sin compilar. Revisar: `mkAppM ``Article.text`, el anti-quote `⟨$i, by decide +kernel⟩` dentro del theorem del macro `cite`, y el comando `absent`.
- `Model/Mayorias.lean`: aritmética pura (decide/omega), sin compilar.
- `ArgenLEAN.lean` importa lo anterior; `import ArgenLEAN.Const` queda comentado hasta generar el texto.

## Decisiones tomadas
- Toolchain `leanprover/lean4:v4.36.0` igual que chiLEAN; sin Mathlib, sin `sorry`, sin `native_decide`, sin axiomas propios (adaptar `tools/audit.sh` + `Audit.lean` de chiLEAN).
- Una sola versión del texto (1994, Ley 24.430). No hay replay de reformas en v0.1; el historial 1853→1860→1866→1898→(1949)→1957→1994 es fase 2 (el `Article` de chiLEAN con `adopted/edits/today` se puede reintroducir entonces).
- `Article := {id, title, parte, seccion, text : Text}`; `Says a q := ∃ i, a.text.has i q = true`.
- DSL: `cite n : a30 says "..."` (teorema por `decide +kernel`) y `absent n : a23 lacks "..."` (`speaks = false`).
- Ids de Lean: `preambulo`, `a1`…`a129`, `a14bis`, `t1`…`t17` (disposiciones transitorias Primera…Decimoséptima).

## Codificación del texto oficial byte a byte (pendiente)
1. `tools/fetch.py`: bajar `https://servicios.infoleg.gob.ar/infolegInternet/anexos/0-4999/804/norma.htm` a `data/raw/` (gitignored), decodificar (InfoLEG suele ser windows-1252/latin-1, verificar el meta charset), guardar SHA-256 del HTML crudo en `data/MANIFEST.json`.
2. `tools/parse.py`: HTML → texto plano normalizado (NFC, colapsar espacios, conservar saltos de párrafo como `\n`), partir por encabezados `Artículo N…` / `Artículo 14 bis` / `Primera.-`…`Decimoséptima.-` en la sección "Disposiciones transitorias", y el Preámbulo. Exportar `data/constitucion.json` [{id,title,parte,seccion,text}]. Autochequeo: 130 artículos (1–129 + 14 bis), 17 transitorias, preámbulo = 148 disposiciones. Documentar cada normalización tipográfica (como chiLEAN) para que "byte a byte" sea respecto del texto normalizado y reproducible.
3. `tools/gen_lean.py`: un archivo por bloque con `def aN : Article where … text := law!"…"`, lista del bloque y `theorem <bloque>_wf : <bloque>.all (fun a => decide a.text.Wf) = true := by decide +kernel`. `ArgenLEAN/Const.lean` junta todo en `constitution` y prueba `total_bytes` = suma registrada en MANIFEST.
   Bloques (estructura de 1994):
   - Preambulo
   - Declaraciones (1–35, Primera Parte Cap. I), NuevosDerechos (36–43, Cap. II)
   - Legislativo (44–86: Cap I Diputados 45–53, II Senado 54–62, III Disp. comunes 63–74, IV Atribuciones 75–76, V Formación y sanción de las leyes 77–84, VI AGN 85, VII Defensor del Pueblo 86)
   - Ejecutivo (87–107: I 87–93, II elección 94–98, III atribuciones 99, IV Jefe de Gabinete y ministros 100–107)
   - Judicial (108–119: I 108–115, II atribuciones 116–119), MinisterioPublico (120, Sección Cuarta)
   - Provincias (121–129, Título Segundo)
   - Transitorias (Primera–Decimoséptima)
   Escapar `"` y `\` en el literal; ojo con el costo de `law!` en artículos largos (art. 75 ~ 10 KB), chiLEAN ya lo resuelve con divide-and-conquer.

## Casos planeados (Cases/), todos con citas verificadas + modelo
Las citas abajo son de memoria: el macro `cite` falla mostrando el texto real si no coinciden; ajustar ahí.
1. **Art. 30, quórum ambiguo** — `cite a30 says "dos terceras partes, al menos, de sus miembros"`; contraste con art. 75 inc. 22 que dice "dos terceras partes de la totalidad de los miembros de cada Cámara" (`absent a30 lacks "totalidad"`). Modelo en `Model/Mayorias.lean`: lectura "presentes" exige 86 diputados vs 172; lectura "Congreso unido" (220 de 329) se alcanza con diputados solos.
2. **DNU (art. 99 inc. 3 vs art. 82 + Ley 26.122)** — citas: art. 82 "se excluye, en todos los casos, la sanción tácita o ficta"; art. 99 inc. 3 "materia penal, tributaria, electoral o el régimen de los partidos políticos" y "acuerdo general de ministros". Modelo paramétrico de la regla de rechazo: `ambasCamaras` (Ley 26.122 art. 24, vigente: verificado en prensa a feb-2026 que la reforma tenía solo media sanción/ida y vuelta; reconfirmar al cierre) vs `unaCamara`. Teoremas: con `ambasCamaras` un DNU subsiste si una sola cámara no lo rechaza (incluido silencio), mientras una ley exige voluntad expresa de ambas (asimetría con art. 82); minoría de bloqueo: 36 senadores (negando quórum de 37) mantienen un DNU vigente.
3. **Veto e insistencia (art. 83)** — "mayoría de dos tercios" sobre votos (presentes); minoría de bloqueo con cámara completa: 86 diputados / 25 senadores.
4. **Formación de leyes (art. 81)** — modelo del ida y vuelta con máximo tres intervenciones; la cámara de origen prevalece igualando la mayoría de la revisora (absoluta o 2/3). Teorema de terminación (≤ 3 pasos).
5. **Reelección (art. 90)** — carrera como `List Bool` por período; legal sii no hay tres períodos consecutivos (pres o vice, "sucederse recíprocamente"). Teoremas por `decide +kernel`: máx. 2 consecutivos; en 10 períodos se puede ejercer 7 (sin tope total). Transitoria novena: mandato vigente en 1994 cuenta como primer período.
6. **Transitorias vencidas** — Sexta: régimen de coparticipación "antes de la finalización del año 1996" (nunca sancionado; ~30 años de mora). Octava: legislación delegada preexistente caduca a los cinco años salvo ratificación. Clasificar las 17 como vigentes/agotadas en `data/transitorias.json` tras leer el texto real; métrica de "derecho muerto" estilo chiLEAN.
7. **Estado de sitio (arts. 23, 61, 99 inc. 16)** — "por un término limitado" sin cota numérica; modelo de prórrogas ilimitadas análogo a EmergencyLoop de chiLEAN.
8. (Read) Art. 118 juicio por jurados nunca implementado a nivel federal; art. 75 inc. 22 jerarquía constitucional: 11 instrumentos en el texto + 3 agregados por ley con 2/3 (Leyes 24.820, 25.778, 27.044) = 14.

## Pendiente adicional
- README en español con tabla de hallazgos (Lean / Read), sección Límites (modelo de la letra, no jurisprudencia, no asesoramiento legal).
- `tools/audit.sh` + `Audit.lean` (#print axioms de cada teorema titular).
- Repo GitHub: preguntar a Agus antes de crearlo (cuenta agustindelmonti).
- Agus pidió respuestas en español; es dev senior.
