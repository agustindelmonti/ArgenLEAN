# ArgenLEAN

La Constitución de la Nación Argentina (texto oficial de 1994, Ley 24.430) cargada como dato en [Lean 4](https://lean-lang.org), con búsqueda de citas verificada por el kernel. Cada una de sus 148 disposiciones está codificada desde una versión normalizada del HTML de [InfoLEG](https://servicios.infoleg.gob.ar/infolegInternet/anexos/0-4999/804/norma.htm). Lean no verifica ese origen: verifica que las citas estén en el texto cargado. Encima hay dos cosas distintas:

- **Citas literales** que el kernel de Lean comprueba contra ese texto: si una cita no está, el proyecto no compila.
- **Modelos aritméticos** de algunas reglas (mayorías, veto, DNU, bancas, reelección, balotaje) cuyas consecuencias Lean demuestra bajo supuestos explícitos.

Algunos modelos (veto, reforma, formación de leyes, tratados, transitorias) toman sus umbrales o plazos de frases citadas; si cambia esa frase, dejan de compilar, pero si cambia el resto de la oración (por ejemplo, una negación) no se enteran. Los demás modelos están escritos a mano a partir del texto. Los hallazgos los elegimos leyendo: Lean comprueba las citas y las cuentas, no la clasificación ni la lectura jurídica. El detalle está en [Qué prueba Lean y qué no](#qué-prueba-lean-y-qué-no).

**Sitio:** explorador con todos los hallazgos y el texto completo (ver `site/`).

## Qué encontramos

| | |
| - | - |
| **9,6 %** | del texto regula, según nuestra clasificación, hechos ya ocurridos (7 643 de 79 367 bytes): 13 de las 17 disposiciones transitorias están agotadas, y siete fragmentos de 1853 regulan la primera Legislatura, la primera Corte o los esclavos de entonces. La Transitoria 6 (coparticipación) no se cuenta: está incumplida, no agotada. |
| **3** | de las 29 mayorías especiales que relevamos (arts. 30, 85 y 101) dicen solo «miembros», sin aclarar si son los presentes o todos. Según nuestra clasificación, las 29 piden solo 7 umbrales distintos; un clasificador por palabras clave escrito en Lean coincide con ella en las 29 frases, y Lean comprueba que ninguna disposición que diga «mayoría» o «tercios» quedó fuera de la lista sin motivo. |
| **1395** | diputados daría la base original del art. 45 (uno cada 33 000 habitantes) con el censo 2022. El artículo permite aumentar la base; la Ley 22.847 (1983) la llevó a 161 000 más tres por distrito y no se actualizó desde entonces: hay 257. |
| **36** | senadores que no den quórum ni voten el rechazo impiden derogar un DNU bajo la regla de la Ley 26.122 (rechazo de ambas Cámaras), en un modelo donde todos los demás votan el rechazo y nadie se abstiene. |
| **48 de 72** | bancas, exactamente dos tercios del Senado, para quien gane los 24 distritos; por ejemplo, con 34 % contra 33 % y 33 % en cada uno. |
| **8** | pasajes repetidos literalmente entre artículos; 6 posibles erratas en el texto de InfoLEG (no cotejado con el Boletín Oficial). |

### Derecho muerto (Lean prueba que cada cita está y suma los bytes; la selección es nuestra)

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

Aparte, la Transitoria 6 pedía la ley de coparticipación «antes de la finalización del año 1996». Nunca se sancionó: está incumplida, y por eso no entra en el porcentaje.

### Frases repetidas (Lean comprueba la cita; la selección es nuestra)

- Arts. 60 y 115: «sujeta a acusación, juicio y castigo conforme a las leyes ante los tribunales ordinarios».
- Arts. 48 y 55: el mismo requisito de origen o residencia para diputados y senadores.
- Arts. 100 inc. 10 y 104: la memoria anual de los ministros, pedida dos veces.
- Arts. 99 inc. 3 y 100 inc. 13: el trámite de los DNU, descripto dos veces.
- Arts. 75 inc. 18 y 125: el programa de 1853 (ferrocarriles, canales, colonización) para la Nación y para las provincias.
- «jurados» aparece exactamente en los arts. 24, 75 y 118 (esto Lean lo prueba recorriendo las 148 disposiciones). Que nunca se implementó en la justicia federal es lectura nuestra.

### Posibles erratas (Lean comprueba la forma literal; que sea errata es lectura)

- Transitoria 11: «Undécimo», cuando las otras 16 usan el femenino.
- Art. 123: «Artículo 5°» con signo de grado (U+00B0) en lugar del ordinal (U+00BA) que usa, por ejemplo, el art. 17 («Artículo 4º»).
- Art. 75 inc. 24: «la totalidad da los miembros», por «de».
- Transitorias 12, 15 y 16: puntuación faltante.

### Modelos (Lean demuestra sus consecuencias; los supuestos están en cada archivo)

`ArgenLEAN/Model/`: Senado (art. 54), DNU (art. 99 inc. 3 y Ley 26.122), Diputados (art. 45), Veto (art. 83), Balotaje (arts. 97–98), Reelección (art. 90), Formación de leyes (art. 81), Tratados (art. 75 incs. 22 y 24), Reforma (art. 30) y Estado de sitio.

## Cómo funciona

1. `tools/fetch.py` descarga la Ley 24.430 de InfoLEG y registra el SHA-256 en `data/MANIFEST.json`.
2. `tools/parse.py` la separa en 148 disposiciones (`data/constitucion.json`). Solo normaliza espacios y saltos de línea del HTML; documentado en el propio script.
3. `tools/gen_lean.py` escribe `ArgenLEAN/Const/*.lean`. Cada texto es un número natural (sus bytes UTF-8 en base 256), así que citar es aritmética que el kernel verifica.
4. `tools/hallazgos.py` es la fuente única de los hallazgos: genera `ArgenLEAN/Hallazgos/Generado.lean` y `data/hallazgos.json`.
5. `lake build` compila y chequea todas las demostraciones. Sin Mathlib, sin `sorry`, sin `native_decide`, sin axiomas propios.

```lean
cite renta_senador : a55 says "dos mil pesos fuertes"
absent sin_totalidad : a30 lacks "totalidad"
```

## Correrlo

```bash
lake build                     # compila y chequea todas las demostraciones
bash tools/audit.sh            # sin sorry / native_decide; solo axiomas estándar
python3 tools/export.py        # estadísticas
python3 tools/lean_index.py    # data/lean.json: teoremas por artículo para el modo estudiante
python3 tools/build_site.py    # site/dist/*.html (una por página de site/pages/)
python3 tools/og.py            # site/og/*.png: imágenes para compartir (requiere Playwright)
```

Para regenerar desde la fuente: `python3 tools/fetch.py && python3 tools/parse.py && python3 tools/gen_lean.py && python3 tools/hallazgos.py`.

## Qué prueba Lean y qué no

| Parte | Qué garantiza el kernel | Qué no |
| - | - | - |
| `Const/` | Que el texto cargado mide 79 367 bytes en 148 disposiciones, codificado byte a byte desde InfoLEG (ya normalizado) | Que coincida con el Boletín Oficial |
| `cite` / `absent` | Que una frase está (o no está), byte por byte, en una disposición o en un inciso (`cite x : a75 inc 22 says "…"`, arts. 75, 99, 100 y 114) | Que una frase con otras palabras diga lo mismo |
| `Hallazgos/` | Citas, ausencias, apariciones exhaustivas («jurados» solo en 24, 75 y 118) y sumas de bytes | Qué es derecho muerto, una repetición, una errata o una mayoría: esas listas son nuestras (`tools/hallazgos.py`) |
| `Reglas/` | Que cada una de las 29 mayorías está en su artículo o inciso, que un lector escrito en Lean saca de cada frase la misma fracción y base que escribimos a mano, y que los modelos de veto, reforma, formación de leyes y tratados usan esos umbrales. Las lecturas ambiguas («miembros», «votos», art. 81) son parámetros, y cada resultado dice si vale con todas | Que el lector entienda castellano: reconoce palabras clave («dos tercios», «totalidad», «presentes») |
| `Reglas/Procedimiento` | Qué pasa cuando un órgano calla: el silencio del Ejecutivo hace ley (art. 80), el del Congreso nunca (art. 82) y mantiene un DNU con cualquiera de las dos reglas de rechazo; veto fuera de plazo | Plazos en días hábiles: el modelo cuenta días corridos y no tiene calendario de feriados |
| `Reglas/Excepciones` | Reglas con excepción y contraexcepción en orden de prioridad (DNU del art. 99 inc. 3, delegación del art. 76, arresto del art. 69): qué combinaciones de hechos dan validez, cada regla citada de su inciso | Qué es una «circunstancia excepcional» o una materia «tributaria»: el modelo recibe esos hechos ya calificados |
| `Reglas/Transitorias` | El estado de cada transitoria calculado desde plazos cuyas cifras están escritas en la frase citada («dieciocho meses», «10 de diciembre de 1999») y hechos con fuente (fechas de leyes y elecciones), y que coincide con la etiqueta de `tools/hallazgos.py`; que solo la sexta está incumplida y que la tercera y la decimoquinta se cumplieron tarde | Que los hechos sean ciertos (son datos escritos a mano, con su fuente al lado), que la frase citada sea la que fija esa parte, ni lo que dice el resto de la oración. La novena no tiene plazo: su estado sale de un hecho |
| `Model/` | Las consecuencias de cada modelo, casi siempre para los números de hoy y en pocos casos para cualquier número | Que el modelo refleje bien la regla: está escrito a mano y no depende del texto; si un artículo cambiara, el modelo seguiría compilando |

`tools/audit.sh` cuenta 278 teoremas: unos 120 son chequeos sobre el texto (citas, ausencias, conteos y tamaños), 60 están en los modelos (50 de ellos son instancias con números fijos, probadas por cálculo), 79 en `Reglas/` y 17 en el núcleo. Los modelos de veto, reforma, formación de leyes y tratados ya leen sus umbrales de cláusulas citadas; los de Senado, Diputados, balotaje, reelección y estado de sitio todavía no.

## Límites

Es una revisión de la letra, tal como la publica InfoLEG. No sabe de jurisprudencia, de práctica parlamentaria ni de cómo se resuelven en los hechos los choques que encuentra. En el sitio, **Comprobado** quiere decir que la frase publicada es el enunciado de un teorema; **Cuenta con supuestos**, que la cuenta está demostrada dentro de un modelo con datos externos o supuestos de conducta; **Interpretación**, que la cita es exacta pero la lectura jurídica o histórica es nuestra y no fue revisada por abogados. El historial de reformas (1853 → 1860 → 1866 → 1898 → 1957 → 1994) todavía no está modelado. No es una edición oficial ni asesoramiento legal.

## Colaborar

Issues y PRs bienvenidos: correcciones de lectura, erratas, modelos nuevos o mejoras del sitio. Ver [CONTRIBUTING.md](CONTRIBUTING.md).

## Fuentes y licencia

Código y pruebas: [Apache 2.0](LICENSE). Texto constitucional: dominio público, InfoLEG. Arquitectura inspirada en [chiLEAN](https://github.com/maria-rcks/chiLEAN) y [leanvidhan](https://github.com/Kuberwastaken/leanvidhan). Ver [NOTICE](NOTICE).
