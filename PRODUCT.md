# ArgenLEAN · producto

## Qué es

La Constitución de la Nación Argentina (texto oficial de 1994, Ley 24.430) cargada letra por letra en un sistema que comprueba cada cita y demuestra cada cuenta. Las clasificaciones (qué ya no rige, qué es una errata) y las lecturas jurídicas son nuestras, y se marcan así. El sitio público (https://argenlean.vercel.app) muestra lo que aparece al hacerlo: partes que ya no rigen, mayorías escritas de 18 maneras, números que no cierran, frases repetidas y erratas.

## Para quién

- **Ciudadanía curiosa.** Llega por un dato compartido («36 senadores sostienen un DNU»). Quiere entenderlo en un minuto y comprobar que es verdad. No sabe qué es un asistente de pruebas ni le importa.
- **Estudiantes de derecho y docentes.** Leen artículos, buscan, comparan, citan en trabajos. Necesitan el texto exacto, la vigencia y un enlace estable por artículo.
- **Curiosos técnicos.** Quieren saber cómo se verifica. Tienen una página propia (`como-funciona.html`) y el modo estudiante (`estudiante.html`).

## Qué tiene que lograr cada visita

1. Entender qué es ArgenLEAN en una pantalla, sin jerga.
2. Leer cualquier artículo con su estado (vigente, con partes que no rigen, agotado, incumplido).
3. Llevarse un hallazgo con su prueba y su enlace.
4. Probar una regla (veto, DNU, reforma) con números propios.

## Restricciones

- Sitio estático: `tools/build_site.py` arma `site/dist/` desde `site/pages/*.html`, `site/common.css` y `data/*.json`. Sin frameworks ni build de JS.
- Anclas públicas estables: `constitucion.html#art-<id>`, `hallazgos.html#kpi-<id>` (antes `index.html#kpi-<id>`, que redirige), `simuladores.html#<sim>`, `grafo.html#art-<id>`.
- La palabra «Lean», nombres de teoremas, rutas de archivos y vocabulario de programación solo aparecen en `como-funciona.html` y `estudiante.html`.
- No es una edición oficial ni asesoramiento legal. Tres sellos: «Comprobado» (la frase es el enunciado de un teorema), «Cuenta con supuestos» (resultado de un modelo con datos o supuestos externos) e «Interpretación» (lectura o selección nuestra).
- Reglas de redacción y diseño: `.claude/skills/argenlean-redaccion/SKILL.md`. Sistema visual: `DESIGN.md`.
