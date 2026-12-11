import ArgenLEAN.Model.Mayorias
/-!
# Veto e insistencia (art. 83) con quórum mínimo (art. 64)

Art. 83: un proyecto vetado vuelve a la Cámara de origen, y es ley si "ambas
Cámaras lo sancionan" por "mayoría de dos tercios de votos". Dos tercios de
*votos*, no de miembros. Art. 64: cada Cámara sesiona con la mayoría absoluta de
sus miembros.

Supuesto del modelo: todos los presentes votan (sin abstenciones), así que «votos»
se cuenta como «presentes». Si las abstenciones no cuentan como votos, el umbral
puede ser todavía menor.

El kernel verifica que con quórum justo alcanzan 86 diputados (33 % de la Cámara)
y 25 senadores (35 % del Senado) para insistir contra el veto, la misma cantidad
que con el cuerpo completo alcanza para **bloquear** la insistencia.
-/

namespace Argen.Veto

open Argen.Mayorias

/-- Votos mínimos para dos tercios de `p` presentes. -/
def insistencia (p : Nat) : Nat := atLeast p 2 3

theorem quorum_justo_dip : insistencia (absoluta diputados) = 86 := by decide
theorem quorum_justo_sen : insistencia (absoluta senadores) = 25 := by decide

theorem cuerpo_completo : insistencia diputados = 172 ∧ insistencia senadores = 48 := by decide

/-- Minoría de bloqueo con cuerpo completo: 86 diputados o 25 senadores. -/
theorem bloqueo : diputados - insistencia diputados + 1 = 86 ∧
    senadores - insistencia senadores + 1 = 25 := by decide

/-- El mismo número sirve para insistir (con quórum justo) y para bloquear (con
    cuerpo completo): el resultado depende de quién se sienta. -/
theorem mismo_numero : insistencia (absoluta diputados) = diputados - insistencia diputados + 1 ∧
    insistencia (absoluta senadores) = senadores - insistencia senadores + 1 := by decide

/-- Para insistir con quórum, el bloque opositor tiene que retirarse: si los 86
    afirmativos están solos, hacen falta otros 43 presentes que no voten en contra
    más de 43 veces. Con 129 presentes, 86 a favor y 43 en contra alcanza. -/
theorem quorum_con_oposicion : 3 * 86 ≥ 2 * (86 + 43) ∧ 86 + 43 = absoluta diputados := by decide

end Argen.Veto
