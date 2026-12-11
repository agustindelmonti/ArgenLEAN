import ArgenLEAN.Model.Mayorias
/-!
# Senado: dos bancas para el primero, una para el segundo (art. 54)

Cada provincia y la Ciudad de Buenos Aires eligen tres senadores: dos para el
partido con mayor número de votos y uno para el que le sigue. Son 24 distritos y
72 bancas. El reparto no depende de cuántos votos se sacan, solo del orden.

Consecuencia que el kernel verifica: un partido que sale primero en los 24
distritos obtiene **exactamente 48 bancas = 2/3 del Senado**, el umbral para
insistir sobre un veto (art. 83), acusar en juicio político (art. 59) o dar
acuerdo a jueces de la Corte (art. 99 inc. 4), aunque haya ganado cada distrito
con apenas algo más de un tercio de los votos.
-/

namespace Argen.Senado

open Argen.Mayorias

def distritos : Nat := 24

/-- Bancas que obtiene un partido que sale primero en `p` distritos y segundo en `s`. -/
def bancas (p s : Nat) : Nat := 2 * p + s

theorem total_bancas : bancas distritos 0 + bancas 0 distritos = senadores := by decide

/-- Ganar los 24 distritos da exactamente los dos tercios del cuerpo. -/
theorem barrida_es_dos_tercios : bancas distritos 0 = atLeast senadores 2 3 := by decide

/-- Con dos tercios propios, el oficialismo no necesita a nadie más: 48 de 72. -/
theorem barrida_spec : 3 * bancas distritos 0 = 2 * senadores := by decide

/-- Reparto de un distrito a partir de los votos de cada partido (lista ordenada
    por partido). Devuelve las bancas de cada uno: 2 al primero, 1 al segundo. -/
def reparto3 (a b c : Nat) : Nat × Nat × Nat :=
  if a ≥ b ∧ a ≥ c then (2, (if b ≥ c then 1 else 0), (if b ≥ c then 0 else 1))
  else if b ≥ c then ((if a ≥ c then 1 else 0), 2, (if a ≥ c then 0 else 1))
  else ((if a ≥ b then 1 else 0), (if a ≥ b then 0 else 1), 2)

/-- Tres partidos casi empatados (34 %, 33 %, 33 %) en cada distrito: el primero
    se lleva 2 de cada 3 bancas con un tercio de los votos. -/
theorem tercio_de_votos_dos_tercios_de_bancas :
    reparto3 34 33 33 = (2, 1, 0) ∧ 24 * (reparto3 34 33 33).1 = 48 := by decide

/-- El tercer partido no obtiene ninguna banca aunque tenga 33 % en todos lados:
    un tercio del electorado sin representación en el Senado. -/
theorem tercero_sin_bancas : (reparto3 34 33 33).2.2 = 0 := by decide

/-- Con el cuerpo completo hacen falta 25 senadores para bloquear una decisión de 2/3.
    Si un partido gana los 24 distritos, las 24 primeras minorías juntas no llegan. -/
theorem minorias_no_bloquean_sin_ausencias : bancas 0 distritos < senadores - atLeast senadores 2 3 + 1 := by
  decide

end Argen.Senado
