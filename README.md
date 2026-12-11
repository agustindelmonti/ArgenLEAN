# ArgenLEAN

La Constitución de la Nación Argentina (texto oficial de 1994, Ley 24.430) escrita como un programa de [Lean 4](https://lean-lang.org). Cada una de sus 148 disposiciones está codificada byte a byte desde [InfoLEG](https://servicios.infoleg.gob.ar/infolegInternet/anexos/0-4999/804/norma.htm), y encima hay citas y modelos que verifica el kernel de Lean: si una cita no está en el texto, el proyecto no compila.

**Sitio:** explorador con todos los hallazgos y el texto completo (ver `site/`).

## Qué encontró

| | |
| - | - |
| **10,6 %** | del texto vigente es derecho muerto (8 466 de 79 367 bytes): 14 de las 17 disposiciones transitorias están agotadas o vencidas, y siete fragmentos de 1853 regulan la primera Legislatura, la primera Corte o los esclavos de entonces. |
| **18** | redacciones distintas para 23 mayorías especiales. Tres (arts. 30, 85 y 101) dicen solo «miembros», sin aclarar si son los presentes o todos. |
| **1395** | diputados exige la letra del art. 45 con el censo 2022. Hay 257. |
| **36** | senadores alcanzan para sostener un DNU indefinidamente bajo la Ley 26.122. |
| **48 de 72** | bancas, exactamente dos tercios del Senado, para quien gane los 24 distritos, aunque sea con 34 % de los votos. |
| **8** | pasajes repetidos literalmente entre artículos; 5 erratas tipográficas. |

### Derecho muerto (Lean: el kernel prueba que cada cita está y suma los bytes)

| Dónde | Qué regula | Desde |
| - | - | - |
| Art. 15 | Libera a «los pocos» esclavos existentes y manda indemnizar a sus dueños | 1853 |
| Art. 46 | Diputados de la primera Legislatura, para 14 provincias | 1854 |
| Art. 47 | Censo para la segunda Legislatura | 1856 |
| Art. 49 | «Por esta vez» las provincias reglan la primera elección | 1854 |
| Art. 50 | Sorteo de la primera Legislatura | 1854 |
| Art. 112 | Juramento de la primera Corte Suprema | 1863 |
| Art. 55 (y 89) | Renta de «dos mil pesos fuertes» para senadores y, por remisión, para el presidente | 1881 |
| Transitorias 3–5, 8–17 | Plazos y transiciones de 1994–2001 | 1995–2001 |
| Transitoria 6 | Coparticipación «antes de la finalización del año 1996». Nunca se sancionó | vencida |

### Redundancias (Lean)

- Arts. 60 y 115: «sujeta a acusación, juicio y castigo conforme a las leyes ante los tribunales ordinarios».
- Arts. 48 y 55: el mismo requisito de origen o residencia para diputados y senadores.
- Arts. 100 inc. 10 y 104: la memoria anual de los ministros, pedida dos veces.
- Arts. 99 inc. 3 y 100 inc. 13: el trámite de los DNU, descripto dos veces.
- Arts. 75 inc. 18 y 125: el programa de 1853 (ferrocarriles, canales, colonización) para la Nación y para las provincias.
- «jurados» aparece exactamente en los arts. 24, 75 y 118: prometido tres veces, nunca implementado en la justicia federal.

### Erratas (Lean)

- Transitoria 11: «Undécimo», cuando las otras 16 usan el femenino.
- Art. 123: «Artículo 5°» con signo de grado (U+00B0) en lugar del ordinal (U+00BA).
- Transitorias 12, 15 y 16: puntuación faltante.

### Modelos (Lean)

`ArgenLEAN/Model/`: Senado (art. 54), DNU (art. 99 inc. 3 y Ley 26.122), Diputados (art. 45), Veto (art. 83), Balotaje (arts. 97–98), Reelección (art. 90), Formación de leyes (art. 81), Tratados (art. 75 incs. 22 y 24), Reforma (art. 30) y Estado de sitio.

## Cómo funciona

1. `tools/fetch.py` descarga la Ley 24.430 de InfoLEG y registra el SHA-256 en `data/MANIFEST.json`.
2. `tools/parse.py` la separa en 148 disposiciones (`data/constitucion.json`). Solo normaliza espacios y saltos de línea del HTML; documentado en el propio script.
3. `tools/gen_lean.py` escribe `ArgenLEAN/Const/*.lean`. Cada texto es un número natural (sus bytes UTF-8 en base 256), así que citar es aritmética que el kernel verifica.
4. `tools/hallazgos.py` es la fuente única de los hallazgos: genera `ArgenLEAN/Hallazgos/Generado.lean` y `data/hallazgos.json`.
5. `lake build` compila y prueba todo. Sin Mathlib, sin `sorry`, sin `native_decide`, sin axiomas propios.

```lean
cite renta_senador : a55 says "dos mil pesos fuertes"
absent sin_totalidad : a30 lacks "totalidad"
```

## Correrlo

```bash
lake build                     # compila y prueba todo
bash tools/audit.sh            # sin sorry / native_decide; solo axiomas estándar
python3 tools/export.py        # estadísticas
python3 tools/lean_index.py    # data/lean.json: teoremas por artículo para el modo estudiante
python3 tools/build_site.py    # site/dist/*.html (una por página de site/pages/)
python3 tools/og.py            # site/og/*.png: imágenes para compartir (requiere Playwright)
```

Para regenerar desde la fuente: `python3 tools/fetch.py && python3 tools/parse.py && python3 tools/gen_lean.py && python3 tools/hallazgos.py`.

## Límites

Es un modelo de la letra. No sabe de jurisprudencia, de práctica parlamentaria ni de cómo se resuelven en los hechos los choques que encuentra. Los hallazgos marcados **Lean** son teoremas; los marcados **Leído** tienen la cita verificada pero la lectura jurídica o histórica no fue revisada por abogados. El historial de reformas (1853 → 1860 → 1866 → 1898 → 1957 → 1994) todavía no está modelado. No es una edición oficial ni asesoramiento legal.

## Colaborar

Issues y PRs bienvenidos: correcciones de lectura, erratas, modelos nuevos o mejoras del sitio. Ver [CONTRIBUTING.md](CONTRIBUTING.md).

## Fuentes y licencia

Código y pruebas: [Apache 2.0](LICENSE). Texto constitucional: dominio público, InfoLEG. Arquitectura inspirada en [chiLEAN](https://github.com/maria-rcks/chiLEAN) y [leanvidhan](https://github.com/Kuberwastaken/leanvidhan). Ver [NOTICE](NOTICE).
