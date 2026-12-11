/-!
# Formación de las leyes (art. 81)

Un proyecto aprobado por la Cámara de origen pasa a la revisora. Si la revisora
lo modifica, debe indicar si lo hizo por mayoría absoluta o por dos tercios de
los presentes. La Cámara de origen puede aceptar las modificaciones o insistir en
su texto original: con mayoría absoluta si la revisora usó mayoría absoluta, con
dos tercios si la revisora usó dos tercios. La de origen no puede introducir
nuevos cambios. Hay como máximo tres intervenciones.

Resultado verificado: la Cámara de origen **siempre** puede imponer su texto si
iguala la mayoría que usó la revisora. La revisora nunca gana con mayoría igual.
-/

namespace Argen.Leyes

inductive Mayoria where
  | absoluta
  | dosTercios
  deriving Repr, DecidableEq

/-- `v` votos a favor de `p` presentes alcanzan la mayoría `m`. -/
def alcanza : Mayoria → Nat → Nat → Bool
  | .absoluta, v, p => 2 * v > p
  | .dosTercios, v, p => 3 * v ≥ 2 * p

inductive Texto where
  | origen
  | revisora
  deriving Repr, DecidableEq

/-- Tercera intervención: la revisora modificó con mayoría `m`; en la Cámara de
    origen `v` de `p` presentes votan por insistir en el texto original. -/
def resultado (m : Mayoria) (v p : Nat) : Texto :=
  if alcanza m v p then .origen else .revisora

/-- Intervenciones: origen, revisora, origen. Nunca hay una cuarta. -/
def intervenciones : Bool → Nat
  | false => 2   -- la revisora aprueba sin cambios
  | true => 3    -- la revisora modifica y vuelve a origen, que decide

theorem a_lo_sumo_tres (cambia : Bool) : intervenciones cambia ≤ 3 := by
  cases cambia <;> decide

/-- La Cámara de origen prevalece si iguala la mayoría de la revisora. -/
theorem origen_prevalece (m : Mayoria) (v p : Nat) (h : alcanza m v p = true) :
    resultado m v p = .origen := by
  simp [resultado, h]

/-- Dos tercios en origen siempre bastan, sea cual sea la mayoría de la revisora. -/
theorem dos_tercios_siempre_bastan (m : Mayoria) (v p : Nat) (hp : 0 < p)
    (h : alcanza .dosTercios v p = true) : resultado m v p = .origen := by
  cases m <;> simp [resultado, alcanza] at * <;> omega

/-- Asimetría: con dos tercios en la revisora (172 de 257 diputados) y dos tercios
    en origen (48 de 72 senadores), gana el Senado si fue Cámara de origen. -/
theorem empate_gana_origen : resultado .dosTercios 48 72 = .origen := by decide

/-- Con 47 senadores (65 %) el Senado de origen ya no puede insistir frente a dos
    tercios de la revisora. -/
theorem sin_dos_tercios_gana_revisora : resultado .dosTercios 47 72 = .revisora := by decide

end Argen.Leyes
