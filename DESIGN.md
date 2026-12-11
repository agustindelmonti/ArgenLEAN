# ArgenLEAN · sistema visual

## Idea

La Constitución como objeto cívico que se lee y se pone a prueba. El mundo visual sale de la bandera y de los papeles oficiales: celeste y blanco en campos grandes, el Sol de Mayo como calcomanía, tinta azul sobre papel, y el lacre de los sellos para lo que ya no rige. Rechaza dos defaults: el tablero de datos genérico y la estética editorial de papel crema con serif.

Escena física: gente que lee en el celular de día y estudiantes en una notebook. Por eso el modo principal es claro; el oscuro existe para leer de noche.

## Color (`site/common.css`)

| Token | Claro | Uso |
|---|---|---|
| `--papel` | #F5F8FC | fondo |
| `--hoja` | #FFFFFF | superficies, páginas del libro |
| `--tinta` | #13294B | texto, botones primarios |
| `--tinta-2` | #46566F | texto secundario (6,9:1 sobre papel) |
| `--celeste` | #74ACDF | campos de bandera, tapa del libro, barras |
| `--celeste-osc` | #1D5A96 | enlaces, vigente, comprobado, «alcanza» |
| `--sol` | #F6B40E | resaltado, transitorias agotadas, foco |
| `--sol-osc` | #7A4E00 | interpretación, incumplida (texto) |
| `--lacre` | #A3312A | lo que ya no rige, «no alcanza» |
| `--linea` / `--linea-2` | #D3DCE8 / #B7C5D8 | bordes |

Estrategia: neutros teñidos de azul más tres roles con significado fijo (celeste, sol, lacre). En la portada el celeste pasa a ser campo dominante (la bandera). Los nombres viejos (`--acc`, `--lean`, `--read`, `--dead`, `--soft`) quedan como alias.

## Tipografía

- **Archivo** (Omnibus-Type, Buenos Aires), variable en peso y ancho. Interfaz y títulos. Los títulos grandes usan `font-stretch` 112–125 % y tracking negativo hasta −0,045em.
- **Alegreya** (Huerta Tipográfica, Argentina). Solo la letra de la Constitución y las citas.
- Monoespaciada del sistema, solo para código en las páginas técnicas.
- Autoalojadas en `site/fonts/` (SIL OFL), copiadas a `dist/fonts/` por `build_site.py`.

## Componentes

- **Barra:** franja celeste-blanco-celeste de 4 px, marca con sol chico, links; «Cómo funciona» va separado como botón con borde.
- **Botones:** `.btn` (tinta llena) y `.btn.sec` (contorno). Radio 6 px.
- **Sellos:** `.badge.b-lean` → «Comprobado»; `.badge.b-sup` → «Cuenta con supuestos» (tinta secundaria, borde punteado); `.badge.b-read` → «Interpretación». Mayúsculas chicas con punto, borde de 1,5 px, radio 3 px (sello de goma, no píldora).
- **Calcomanía del sol:** `__SOL__` en las plantillas; SVG dibujado en `tools/sol.py` (16 rayos rectos, 16 flamígeros, troquel blanco). Los rayos giran (120 s por vuelta) y se pega con una animación al cargar.
- **Libro** (`constitucion.html`): tapa celeste, pliego de dos páginas (izquierda: sección, número grande, vigencia, notas; derecha: texto con marcas), cantos de hojas cuyo grosor indica la posición en la Constitución, folios. Pasar de artículo gira una hoja en 3D (`.hoja-gira`, Web Animations). En pantallas angostas es una sola página. Sin animación con `prefers-reduced-motion`.
- **Marcas en el texto:** tachado sobre lacre claro (ya no rige), subrayado punteado celeste (repetido), recuadro punteado sol (errata), subrayado celeste (mayoría), subrayado rayado sol (interpretación), fondo sol (búsqueda).
- **Renglones de hallazgos** (portada): número grande en Archivo ancho, frase en Alegreya, enlace «Ver la prueba».
- **Fichas** (`.kpi`, `.tiles`, `.art`, `.sim`): blancas, borde de 1 px, radio 10 px, sin sombra.

## Movimiento

Curva `--salida: cubic-bezier(.16,1,.3,1)`. Un momento por página: la calcomanía en la portada, la hoja en el libro. Hover discreto (1 px de elevación en botones). Todo se apaga con `prefers-reduced-motion`.

## Reglas

Ver `.claude/skills/argenlean-redaccion/SKILL.md`, sección 6.
