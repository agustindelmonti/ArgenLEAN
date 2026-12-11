# Cómo colaborar

ArgenLEAN está abierto. Sirve tanto una corrección de una línea como un modelo nuevo.

## Sin escribir código

Abrí un [issue](https://github.com/agustindelmonti/ArgenLEAN/issues) si:

- un hallazgo te parece mal leído, o falta un matiz jurídico o histórico;
- un simulador da un resultado que no cierra;
- encontraste otra errata, otra repetición u otra regla que se pueda contar;
- algo del sitio se lee mal o no se entiende.

Si sos abogado o abogada, las lecturas marcadas como «Interpretación» son las que más necesitan una revisión.

## Con código

Necesitás [elan](https://github.com/leanprover/elan) (instala Lean con la versión de `lean-toolchain`), Python 3 y Node.

```bash
lake build                       # compila y prueba todo
bash tools/audit.sh              # sin sorry ni native_decide; solo axiomas estándar
node tools/test_simuladores.mjs  # las reglas del sitio contra los modelos
python3 tools/build_site.py      # arma site/dist
```

Antes de abrir el PR:

- Los archivos generados (`data/*.json`, `ArgenLEAN/Hallazgos/*.lean`, `Audit.lean`) se regeneran con los scripts de `tools/`, no a mano. El CI falla si quedan desactualizados.
- Si cambiás un modelo de `ArgenLEAN/Model/`, actualizá también las reglas de `site/pages/simuladores.html`.
- Si agregás un teorema, sumá su explicación en `tools/lean_explicaciones.py`.
- Los textos del sitio siguen la guía de `.claude/skills/argenlean-redaccion/SKILL.md`: castellano rioplatense, sin jerga técnica fuera de «Cómo funciona».

## Ideas abiertas

- El historial de reformas (1853, 1860, 1866, 1898, 1957, 1994).
- Más modelos: juicio político, intervención federal, presupuesto.
- Constituciones provinciales.

El código se publica bajo [Apache 2.0](LICENSE). Al contribuir aceptás esa licencia para tu aporte.
