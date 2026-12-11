import ArgenLEAN.Model.Mayorias
/-!
# Tratados: aprobar es más fácil que denunciar (art. 75 incs. 22 y 24)

- Un tratado común se aprueba por ley: mayoría de presentes con quórum.
- Darle jerarquía constitucional a un tratado de derechos humanos posterior a 1994
  exige dos tercios de la totalidad de los miembros de cada Cámara (inc. 22).
- Denunciar uno con jerarquía constitucional exige *previamente* dos tercios de la
  totalidad (inc. 22).
- Un tratado de integración con Estados latinoamericanos se aprueba por mayoría
  absoluta de la totalidad; con otros Estados, en dos pasos separados por 120 días
  (inc. 24). Su denuncia exige mayoría absoluta de la totalidad.
-/

namespace Argen.Tratados

open Argen.Mayorias

/-- Votos mínimos afirmativos en una Cámara de `n` miembros. -/
inductive Umbral where
  | presentesConQuorum   -- mayoría de presentes, quórum justo
  | absolutaTotalidad
  | dosTerciosTotalidad
  deriving Repr, DecidableEq

def votos (n : Nat) : Umbral → Nat
  | .presentesConQuorum => absoluta (absoluta n)
  | .absolutaTotalidad => absoluta n
  | .dosTerciosTotalidad => atLeast n 2 3

theorem ley_comun : votos diputados .presentesConQuorum = 65 ∧ votos senadores .presentesConQuorum = 19 := by
  decide

theorem jerarquia : votos diputados .dosTerciosTotalidad = 172 ∧ votos senadores .dosTerciosTotalidad = 48 := by
  decide

/-- Aprobar un tratado como ley común (65 diputados, 19 senadores con quórum justo)
    cuesta menos de la mitad de votos que denunciar uno con jerarquía constitucional
    (172 y 48). Ojo: darle jerarquía a un tratado posterior a 1994 cuesta lo mismo
    que denunciarlo; la asimetría es plena para los once que la recibieron en 1994. -/
theorem trinquete : 2 * votos diputados .presentesConQuorum < votos diputados .dosTerciosTotalidad ∧
    2 * votos senadores .presentesConQuorum < votos senadores .dosTerciosTotalidad := by decide

/-- Con las Cámaras completas, 86 diputados o 25 senadores impiden la denuncia. -/
theorem minoria_de_bloqueo :
    diputados - votos diputados .dosTerciosTotalidad + 1 = 86 ∧
    senadores - votos senadores .dosTerciosTotalidad + 1 = 25 := by decide

end Argen.Tratados
