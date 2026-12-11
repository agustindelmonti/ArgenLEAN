import ArgenLEAN.Const.Preambulo
import ArgenLEAN.Const.Declaraciones
import ArgenLEAN.Const.NuevosDerechos
import ArgenLEAN.Const.Legislativo
import ArgenLEAN.Const.Ejecutivo
import ArgenLEAN.Const.Judicial
import ArgenLEAN.Const.MinisterioPublico
import ArgenLEAN.Const.Provincias
import ArgenLEAN.Const.Transitorias
/-!
# Constitución de la Nación Argentina (texto 1994)

148 disposiciones, 79367 bytes UTF-8. Generado por `tools/gen_lean.py`.
-/

namespace Argen

def constitution : List Article :=
  bloquePreambulo ++ bloqueDeclaraciones ++ bloqueNuevosDerechos ++ bloqueLegislativo ++ bloqueEjecutivo ++ bloqueJudicial ++ bloqueMinisterioPublico ++ bloqueProvincias ++ bloqueTransitorias

def bloques : List (String × List Article) := [
  ("Preambulo", bloquePreambulo),
  ("Declaraciones", bloqueDeclaraciones),
  ("NuevosDerechos", bloqueNuevosDerechos),
  ("Legislativo", bloqueLegislativo),
  ("Ejecutivo", bloqueEjecutivo),
  ("Judicial", bloqueJudicial),
  ("MinisterioPublico", bloqueMinisterioPublico),
  ("Provincias", bloqueProvincias),
  ("Transitorias", bloqueTransitorias)
]

theorem cantidad : constitution.length = 148 := by decide +kernel

theorem total_bytes : (constitution.map (·.text.len)).sum = 79367 := by
  simp [constitution, bloquePreambulo_bytes, bloqueDeclaraciones_bytes, bloqueNuevosDerechos_bytes, bloqueLegislativo_bytes, bloqueEjecutivo_bytes, bloqueJudicial_bytes, bloqueMinisterioPublico_bytes, bloqueProvincias_bytes, bloqueTransitorias_bytes]

end Argen
