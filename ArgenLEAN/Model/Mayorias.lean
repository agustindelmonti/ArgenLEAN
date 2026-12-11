/-!
# Mayorías y umbrales del Congreso (sin texto: aritmética pura)

Composición: 257 diputados (fijados por la Ley 22.847 de 1983, no por la
Constitución) y 72 senadores (art. 54: tres por provincia y por la Ciudad de
Buenos Aires). Quórum: mayoría absoluta de sus miembros (art. 64).

Estos números están escritos a mano: el modelo todavía no se deriva del texto.
-/

namespace Argen.Mayorias

def diputados : Nat := 257
def senadores : Nat := 72
def congreso : Nat := diputados + senadores

/-- Menor `v` con `v / n ≥ p / q`, es decir `⌈n·p/q⌉`. -/
def atLeast (n p q : Nat) : Nat := (n * p + q - 1) / q

/-- Mayoría absoluta: más de la mitad. -/
def absoluta (n : Nat) : Nat := n / 2 + 1

theorem quorum_dip : absoluta diputados = 129 := by decide
theorem quorum_sen : absoluta senadores = 37 := by decide

theorem dos_tercios_dip : atLeast diputados 2 3 = 172 := by decide
theorem dos_tercios_sen : atLeast senadores 2 3 = 48 := by decide
theorem dos_tercios_congreso : atLeast congreso 2 3 = 220 := by decide

/-- Especificación concreta: 172 es exactamente el mínimo para 2/3 de 257. -/
theorem dos_tercios_dip_spec (v : Nat) : 2 * 257 ≤ 3 * v ↔ 172 ≤ v := by omega
theorem dos_tercios_sen_spec (v : Nat) : 2 * 72 ≤ 3 * v ↔ 48 ≤ v := by omega

/-! ## Art. 30: tres lecturas de "dos terceras partes, al menos, de sus miembros" -/

inductive Lectura where
  /-- 2/3 de los miembros de cada Cámara (lectura mayoritaria). -/
  | totalidad
  /-- 2/3 de los presentes, con quórum mínimo (precedente invocado en 1949). -/
  | presentes
  /-- 2/3 del Congreso como un solo cuerpo (329). -/
  | congresoUnido
  deriving Repr, DecidableEq

/-- Votos afirmativos mínimos de diputados según cada lectura. -/
def minDip : Lectura → Nat
  | .totalidad => atLeast diputados 2 3
  | .presentes => atLeast (absoluta diputados) 2 3
  | .congresoUnido => atLeast congreso 2 3 - senadores  -- aun con los 72 senadores a favor

theorem presentes_mitad : minDip .presentes = 86 ∧ minDip .totalidad = 172 := by decide

/-- Bajo la lectura "Congreso unido" hacen falta al menos 148 diputados: con los
    72 senadores a favor se llega justo a 220. -/
theorem congreso_unido_min : minDip .congresoUnido = 148 ∧ 148 + senadores = atLeast congreso 2 3 := by
  decide

/-- Bajo la lectura "Congreso unido", la Cámara de Diputados sola alcanza los 2/3:
    podría declararse la necesidad de reforma sin un solo voto del Senado. -/
theorem diputados_solos_alcanzan : atLeast congreso 2 3 ≤ diputados := by decide

end Argen.Mayorias
