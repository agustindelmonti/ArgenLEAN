---
name: argenlean-redaccion
description: Usar al escribir o revisar cualquier texto o pantalla del sitio de ArgenLEAN (site/pages, tools/build_site.py, data/*.json visibles): reglas de redacción, lista de muletillas a sacar, glosario sin jerga y reglas de diseño del sistema visual.
---

# Redacción y diseño de ArgenLEAN

El sitio le habla a la ciudadanía y a estudiantes de derecho. La tecnología es el medio, nunca el tema, salvo en `como-funciona.html` y `estudiante.html`. Antes de tocar una pantalla, leé `PRODUCT.md` (para quién y qué tiene que lograr) y `DESIGN.md` (tokens y componentes). Para críticas y auditorías de diseño usá la skill `impeccable` (vendorizada en `.claude/skills/impeccable`).

## 1. Cómo suena

- Castellano rioplatense con voseo: «buscá», «mové», «tocá». Nunca «busque» ni «busca».
- Frases cortas, sujeto y verbo al principio. Una idea por oración.
- Primero el dato, después la explicación: «La letra pide 1395 diputados. Hay 257.»
- Números concretos en vez de adjetivos. «36 senadores» y no «un puñado de senadores».
- Se puede tener gracia, pero el dato manda. Nada de signos de exclamación.
- Primera persona del plural solo para lo que hicimos nosotros: «encontramos», «nuestra interpretación».

## 2. Escribí el contenido, no el pedido

La regla más importante, y la que más se rompe. Quien escribe con una IA tiende a pasar al sitio el requerimiento que recibió («para curiosos», «sin jerga», «explicá qué es») o la intención de diseño, y a explicar el método en lugar de dar el dato. El lector no leyó el pedido: solo quiere la Constitución y lo que encontramos.

- **No describas la página ni a quién va dirigida.** Nada de «Esta página explica…», «Acá vas a encontrar…», «para curiosos», «para estudiantes», «el resto del sitio…». El título y el contenido ya lo dicen.
- **No justifiques decisiones de diseño o de redacción.** El lector no necesita saber por qué elegimos una tipografía, un color o un tono.
- **No expliques el método en las páginas para el público.** Un dato se da y se linkea a su prueba. Cómo se comprueba va en `como-funciona.html`, una sola vez. En el resto, a lo sumo un enlace «Cómo funciona».
- **No definas lo que se entiende solo.** Si un sello dice «Comprobado», no hace falta una oración que lo defina en cada página.
- **Cada oración tiene que sumar un dato o una acción.** Si al borrarla no se pierde nada, se borra.
- **Si te sale una oración simétrica o de dos mitades** («El resto del sitio habla de X; esta página habla de Y»), casi seguro estás describiendo el pedido. Reescribila como un hecho o borrala.

| Mal (el pedido o el método se filtran) | Bien (el contenido) |
|---|---|
| «Cómo funciona. La parte técnica, para curiosos. El resto del sitio habla de la Constitución; esta página habla de cómo se comprueba lo que dice el resto del sitio.» | «Cómo funciona. Cada dato de ArgenLEAN tiene una demostración que revisó una computadora. Acá está cómo.» o directamente el primer apartado, sin introducción. |
| «En 10 períodos se pueden ejercer 7. Se demuestra revisando todas las combinaciones posibles.» | «En 10 períodos se pueden ejercer 7.» |
| «El porcentaje se calcula sobre el texto completo, letra por letra.» | (borrar) |
| «Cada simulador aplica la regla tal como está escrita en la Constitución, con las mismas cuentas que demostramos para todos los casos.» | «Mové bancas y votos y mirá si alcanza.» |
| «Comprobado quiere decir que la cita y la cuenta están demostradas; Interpretación, que…» en la intro de cada página | La explicación vive en el `title` del sello y en Cómo funciona. |
| «Vigente. Rige hoy en su totalidad.» | «Vigente.» |
| «Tipografías Archivo y Alegreya, diseñadas en la Argentina.» | «Tipografías: Archivo y Alegreya.» (o nada) |
| «ArgenLEAN es el texto oficial puesto a prueba por una computadora que no deja pasar nada.» | «ArgenLEAN revisa la Constitución con una computadora: cada cita se compara con el texto oficial y cada cuenta se demuestra.» |

## 3. Glosario: qué decir en lugar de la jerga

Fuera de las páginas técnicas, estas palabras no aparecen:

| No | Sí |
|---|---|
| Lean, Lean 4, kernel | «una computadora lo comprueba», «comprobado» |
| teorema, prueba formal | «demostración», «está demostrado» (solo si la frase publicada es el enunciado del teorema) |
| verificado por Lean / insignia «Lean» | sello **Comprobado** |
| resultado de un modelo con datos o supuestos externos | sello **Cuenta con supuestos** |
| «Leído» | sello **Interpretación** |
| compilar, build, código, repo | «si algo no cierra, no se publica» |
| bytes, UTF-8, base 256 | «letra por letra», «caracteres» |
| modelo (de una regla) | «regla», «la regla puesta a prueba» |
| grafo | «mapa de remisiones» |
| derecho muerto (en títulos) | «lo que ya no rige» (en el cuerpo se puede explicar la expresión) |
| nombres de teoremas, rutas `tools/…`, `Argen.…` | nada: se linkea a `como-funciona.html` |

La marca «ArgenLEAN» se mantiene. Si hace falta explicar el nombre, se hace en `como-funciona.html`.

## 4. Muletillas a sacar (deslopificación)

Revisá cada texto contra esta lista y reescribí lo que aparezca:

- «No es X, es Y» y «no solo X, sino también Y» como recurso retórico.
- Tríadas de adjetivos o sustantivos («claro, simple y poderoso»).
- Verbos de folleto: potenciar, descubrir, explorar (como llamado vacío), sumergirse, desbloquear, revolucionar, empoderar.
- Rellenos: «es importante destacar que», «cabe mencionar», «en este sentido», «a la hora de», «de manera integral».
- Preguntas retóricas como título de sección («¿Qué es…?») salvo cuando la página entera responde esa pregunta (los simuladores: «¿Alcanza?»).
- Rayas (—) decorativas para meter incisos. Usá coma, punto o paréntesis.
- Emojis y caracteres Unicode como íconos (✓ ✗ ★ →). Los íconos son SVG del sistema.
- Kickers o «eyebrows» encima de los títulos («SIMULADORES · …»). El título solo.
- Mayúsculas de título en castellano («Por Dónde Seguir»): solo la primera palabra y los nombres propios.
- Cierres vacíos: «¡Y mucho más!», «Esto es solo el comienzo».

## 5. Reglas de contenido

- **Citas exactas.** La letra de la Constitución va entre comillas latinas «», en Alegreya, tal cual el texto oficial (con sus erratas). Nunca se parafrasea dentro de comillas.
- **Tres sellos, sin redondear para arriba.**
  - **Comprobado**: solo si lo que dice la línea es, tal cual, el enunciado de un teorema (una cita, una ausencia, una aparición exhaustiva, una suma).
  - **Cuenta con supuestos**: la cuenta está demostrada, pero dentro de un modelo que usa datos que no salen del texto (una ley como la 26.122, un censo, las 257 bancas) o supone cómo vota cada uno.
  - **Interpretación**: depende de una lectura jurídica o histórica, o de una selección nuestra.
  Nunca «demostrado» ni «comprobado» para listas curadas (qué es derecho muerto, qué es una repetición o una errata, qué mayorías hay) ni para conteos que se hacen en Python. Si un dato depende de un supuesto, el supuesto va en una línea junto al dato: eso no es explicar el método.
- **No se inventan datos:** todo número sale de `data/*.json` o de un teorema.
- **Texto oficial:** decimos «el texto que publica InfoLEG», no «el texto oficial» a secas, cuando hablamos de erratas; no lo cotejamos con el Boletín Oficial.
- **Artículos.** «Art. 45» en listas y enlaces; «el artículo 45» en prosa. Transitorias: «Transitoria 6». Siempre linkeados a `constitucion.html#art-<id>`.
- **Números.** Formato es-AR: 46 044 703 con espacio fino o `toLocaleString('es-AR')`, decimales con coma (10,6 %), espacio antes de %.
- **Botones y enlaces** dicen la acción con verbo y objeto: «Leer la Constitución», «Copiar enlace», «Ver la prueba». Nunca «Click acá» ni «Más».
- **Límites, una vez por página como máximo.** «No es una edición oficial ni asesoramiento legal» ya está en el pie común (`__PIE__`).

## 6. Reglas de diseño

Los tokens están en `site/common.css` y se documentan en `DESIGN.md`. Resumen:

- **Materia:** papel (`--papel`), tinta (`--tinta`), celeste de la bandera (`--celeste`, `--celeste-osc` para texto y enlaces), sol (`--sol`, `--sol-osc` para texto), lacre (`--lacre`) para lo que ya no rige. Nada de hex sueltos en las páginas: siempre variables.
- **Significados fijos:** celeste oscuro = vigente / comprobado / alcanza; lacre = ya no rige / no alcanza; sol = interpretación / incumplida / resaltado de búsqueda. No reutilizar un color para otra cosa.
- **Tipografía:** Archivo (Omnibus-Type, Buenos Aires) para interfaz y títulos, con el eje de ancho (`font-stretch` 108–125 %) en los títulos grandes; Alegreya (Huerta Tipográfica) solo para la letra de la Constitución y las citas. Monoespaciada solo para código, en las páginas técnicas.
- **Componentes:** `.btn` / `.btn.sec`, `.badge.b-lean` (Comprobado), `.badge.b-sup` (Cuenta con supuestos) y `.badge.b-read` (Interpretación), `.chip`, `.tiles`, tablas con encabezado subrayado en tinta, el libro (`.libro`, en `constitucion.html`) y la calcomanía del sol (`__SOL__`, dibujada en `tools/sol.py`).
- **Formas:** radios chicos (`--r` 6px, `--r-lg` 10px), sin píldoras de 999px, sin sombras de color ni gradientes de texto, sin tarjetas dentro de tarjetas, sin barras de color en un solo costado de una caja.
- **Movimiento:** un momento por página (la calcomanía que se pega, la hoja que gira), con `--salida` como curva, y siempre respetando `prefers-reduced-motion`.
- **Accesibilidad:** contraste 4,5:1 en texto, foco visible (`:focus-visible` en sol), enlaces que se entienden fuera de contexto, `aria-label` en controles sin texto.

## 7. Cómo revisar un cambio

1. `python3 tools/build_site.py` y abrí `site/dist/*.html` servido por HTTP (el modo estudiante usa `fetch`).
2. Capturas con Playwright a 1440 px y 390 px, modo claro y oscuro.
3. Buscá jerga que se haya filtrado:
   `grep -n -i "lean\|kernel\|teorema\|byte" site/dist/{index,constitucion,hallazgos,simuladores,grafo}.html` y revisá que cada aparición sea código, no texto visible.
4. Leé cada texto nuevo con la sección 2 (¿describe el pedido o el método?) y con la lista de muletillas (sección 4).
5. Detector de Impeccable sobre las páginas servidas (las plantillas sin armar dan falsos positivos):
   `.claude/skills/impeccable/scripts/impeccable detect --json http://localhost:8765/<página>.html`. Tiene que dar vacío, salvo excepciones documentadas con `<!-- impeccable-disable regla: motivo -->`. El hook de `.claude/settings.json` lo corre solo al editar.
6. `node tools/test_simuladores.mjs` si tocaste simuladores.
