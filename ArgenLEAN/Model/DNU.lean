import ArgenLEAN.Model.Mayorias
/-!
# Decretos de necesidad y urgencia (art. 99 inc. 3, art. 82, Ley 26.122)

La Constitución remite a una ley especial el trámite de control de los DNU. La
Ley 26.122 (2006) exige, para dejarlo sin efecto, el **rechazo de ambas Cámaras**
(art. 24); el silencio no lo deroga. Mientras tanto, el art. 82 de la
Constitución dice que la voluntad de cada Cámara debe ser expresa y excluye "en
todos los casos, la sanción tácita o ficta".

En septiembre y octubre de 2025 el Congreso tramitó una reforma para que baste
el rechazo de una sola Cámara; a la última verificación pública (octubre de 2025)
no tenía sanción definitiva. El modelo es paramétrico en la regla de rechazo, porque la ley puede cambiar:
`ambas` (Ley 26.122, art. 24) o `una` (cualquiera de las Cámaras basta).
-/

namespace Argen.DNU

open Argen.Mayorias

inductive Regla where
  | ambas
  | una
  deriving Repr, DecidableEq

/-- Una Cámara de `n` miembros rechaza el DNU si hay quórum y mayoría absoluta de
    presentes por el rechazo. `b` es el bloque oficialista, que puede ausentarse.
    Supuestos: todos los que no son del bloque votan por el rechazo, y nadie se
    abstiene. El modelo no tiene tiempo: dice si el DNU puede caer, no por cuánto
    tiempo sigue. La regla de la Ley 26.122 está escrita a mano. -/
def puedeRechazar (n b : Nat) : Bool :=
  -- sin el bloque, los demás forman quórum solos y votan; con el bloque presente
  -- necesitan más de la mitad de n. Ambas condiciones coinciden: n - b ≥ n/2 + 1.
  n - b ≥ absoluta n

def subsiste (r : Regla) (bDip bSen : Nat) : Bool :=
  match r with
  | .ambas => !(puedeRechazar diputados bDip && puedeRechazar senadores bSen)
  | .una => !(puedeRechazar diputados bDip || puedeRechazar senadores bSen)

/-- Con la Ley 26.122, 36 senadores propios (y ningún diputado) sostienen un DNU. -/
theorem treinta_y_seis_senadores : subsiste .ambas 0 36 = true := by decide

/-- 35 no alcanzan. -/
theorem treinta_y_cinco_no : subsiste .ambas 0 35 = false := by decide

/-- En Diputados hacen falta 129 propios. -/
theorem diputados_umbral : subsiste .ambas 129 0 = true ∧ subsiste .ambas 128 0 = false := by decide

/-- 36 senadores son el 10,9 % de los 329 legisladores. -/
theorem porcentaje : 1000 * 36 / congreso = 109 := by decide

/-- Para sancionar una ley con el cuerpo completo, el Ejecutivo necesita 129
    diputados **y** 37 senadores (166 legisladores). Para sostener un DNU le bastan
    36 senadores: menos de un cuarto de eso. -/
theorem ley_vs_dnu : absoluta diputados + absoluta senadores = 166 ∧ 4 * 36 < 166 := by decide

/-- Con la regla de una sola Cámara, hacen falta 129 diputados **y** 36 senadores. -/
theorem una_camara : subsiste .una 129 36 = true ∧ subsiste .una 0 36 = false ∧
    subsiste .una 129 35 = false := by decide

end Argen.DNU
