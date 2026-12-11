/-!
# Formación de las leyes (art. 81)

Un proyecto aprobado por la Cámara de origen pasa a la revisora. Si la revisora
lo modifica, debe indicar si lo hizo por mayoría absoluta o por dos tercios de
los presentes. La Cámara de origen puede aceptar las modificaciones o insistir en
su texto original: con mayoría absoluta si la revisora usó mayoría absoluta, con
dos tercios si la revisora usó dos tercios. La de origen no puede introducir
nuevos cambios. Hay como máximo tres intervenciones.

Lectura del modelo: si la Cámara de origen no alcanza la mayoría que corresponde,
queda el texto de la revisora. El art. 81 lo dice para el caso de dos tercios; para
el de mayoría absoluta no lo dice, y el modelo aplica la misma regla. Con esa
lectura, la Cámara de origen impone su texto si iguala la mayoría de la revisora
(`origen_prevalece`, que sale directo de la definición).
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

/-- Intervenciones: origen, revisora, origen. El tope de tres está en la definición
    (el art. 81 no permite una cuarta), no se deduce. -/
def intervenciones : Bool → Nat
  | false => 2   -- la revisora aprueba sin cambios
  | true => 3    -- la revisora modifica y vuelve a origen, que decide

theorem a_lo_sumo_tres (cambia : Bool) : intervenciones cambia ≤ 3 := by
  cases cambia <;> decide

/-- La Cámara de origen prevalece si iguala la mayoría de la revisora (por definición). -/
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

/-! ## La lectura escondida, como variante

Si la revisora corrigió por mayoría absoluta y la Cámara de origen no junta mayoría
absoluta ni para aceptar ni para insistir, el art. 81 no dice qué pasa. `resultado`
asume que queda el texto de la revisora (como en el caso de dos tercios). La otra
lectura posible es que el proyecto no avanza. -/

inductive Lectura81 where
  /-- Queda el texto de la revisora (lo que asume `resultado`). -/
  | revisora
  /-- El proyecto no avanza. -/
  | noAvanza
  deriving Repr, DecidableEq

inductive Salida where
  | origen
  | revisora
  | noAvanza
  deriving Repr, DecidableEq

def resultadoL (l : Lectura81) (m : Mayoria) (v p : Nat) : Salida :=
  if alcanza m v p then .origen
  else match m, l with
    | .dosTercios, _ => .revisora   -- el art. 81 lo dice expresamente
    | .absoluta, .revisora => .revisora
    | .absoluta, .noAvanza => .noAvanza

/-- **Robusto.** Con la mayoría que corresponde, la Cámara de origen impone su texto
    con cualquier lectura. -/
theorem origen_prevalece_siempre (l : Lectura81) (m : Mayoria) (v p : Nat)
    (h : alcanza m v p = true) : resultadoL l m v p = .origen := by
  simp [resultadoL, h]

/-- **Robusto.** Si la revisora corrigió por dos tercios y la de origen no los junta,
    queda la versión de la revisora con cualquier lectura. -/
theorem dos_tercios_revisora_siempre (l : Lectura81) (v p : Nat)
    (h : alcanza .dosTercios v p = false) : resultadoL l .dosTercios v p = .revisora := by
  simp [resultadoL, h]

/-- **Dependiente de la lectura.** Con 64 de 129 presentes en origen, frente a una
    corrección por mayoría absoluta, el resultado depende de cómo se lea el art. 81. -/
theorem sin_mayoria_depende :
    resultadoL .revisora .absoluta 64 129 = .revisora ∧
    resultadoL .noAvanza .absoluta 64 129 = .noAvanza := by decide

/-- `resultado` es la lectura `revisora`. -/
theorem resultado_es_lectura_revisora (m : Mayoria) (v p : Nat) :
    (resultado m v p = .origen ↔ resultadoL .revisora m v p = .origen) := by
  by_cases h : alcanza m v p = true <;> cases m <;> simp_all [resultado, resultadoL]

end Argen.Leyes
