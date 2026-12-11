import ArgenLEAN.Const
import ArgenLEAN.Kernel.Cite
import ArgenLEAN.Model.DNU
/-!
# Silencio, plazos y sanción tácita (arts. 80, 82, 83 y 99 inc. 3)

Qué pasa cuando un órgano **no hace nada**. La Constitución da tres respuestas
distintas, y este archivo las pone lado a lado:

- **Ejecutivo** (art. 80): un proyecto «no devuelto en el término de diez días
  útiles» se reputa aprobado. El silencio del Ejecutivo hace ley.
- **Congreso** (art. 82): «se excluye, en todos los casos, la sanción tácita o
  ficta». El silencio de una Cámara nunca hace ley.
- **DNU** (art. 99 inc. 3 y Ley 26.122): el decreto ya rige; el Congreso solo puede
  derogarlo rechazándolo. El silencio del Congreso lo mantiene, con cualquiera de
  las dos reglas de rechazo de `DNU.Regla`.

El modelo es de resultados: cada órgano decide expresamente que sí, que no, o calla.
Las citas atan cada regla a su artículo.
-/

namespace Argen.Reglas

open Argen

/-- Lo que hace un órgano frente a un proyecto o decreto. -/
inductive Voluntad where
  | si
  | no
  | calla
  deriving Repr, DecidableEq

/-! ## Citas -/

cite ejecutivo_tacito : a80 says "Se reputa aprobado por el Poder Ejecutivo todo proyecto no devuelto en el término de diez días útiles"

cite congreso_expreso : a82 says "La voluntad de cada Cámara debe manifestarse expresamente; se excluye, en todos los casos, la sanción tácita o ficta"

cite veto_insistencia : a83 says "si lo confirma por mayoría de dos tercios de votos, pasa otra vez a la Cámara de revisión"

cite dnu_tratamiento : a99 inc 3 says "al plenario de cada Cámara para su expreso tratamiento, el que de inmediato considerarán las Cámaras"

/-- El art. 99 inc. 3 pide tratamiento «de inmediato», pero no fija días para que las
    Cámaras decidan: los únicos plazos del inciso son los dos de diez días del jefe de
    gabinete y de la Comisión Bicameral. -/
theorem dnu_dos_plazos :
    SaysInc a99 3 (law!"dentro de los diez días someterá la medida") ∧
    SaysInc a99 3 (law!"elevará su despacho en un plazo de diez días") :=
  ⟨Article.incSpeaks_iff.mp (by decide +kernel), Article.incSpeaks_iff.mp (by decide +kernel)⟩

/-! ## Leyes -/

/-- Plazo del Ejecutivo para devolver un proyecto, en días útiles (art. 80). -/
def plazoEjecutivo : Nat := 10

/-- Lo que hizo el Ejecutivo: nada, o devolvió (vetó) o promulgó en el día `d`. -/
inductive RespEjecutivo where
  | nada
  | promulga (d : Nat)
  | veta (d : Nat)
  deriving Repr, DecidableEq

/-- Lo que cuenta jurídicamente: un veto después del plazo llega tarde, el proyecto
    ya se reputó aprobado. -/
def RespEjecutivo.efecto : RespEjecutivo → Voluntad
  | .nada => .calla
  | .promulga _ => .si
  | .veta d => if d ≤ plazoEjecutivo then .no else .calla

structure TramiteLey where
  /-- Sanción en la Cámara de origen y en la revisora (sin modificaciones). -/
  origen : Voluntad
  revisora : Voluntad
  ejecutivo : RespEjecutivo
  /-- Tras un veto: las dos Cámaras insisten con dos tercios (art. 83). -/
  insistencia : Voluntad
  deriving Repr, DecidableEq

def esLey (t : TramiteLey) : Bool :=
  match t.origen, t.revisora with
  | .si, .si =>
    match t.ejecutivo.efecto with
    | .si | .calla => true
    | .no => t.insistencia == .si
  | _, _ => false

/-- **Art. 82.** Si una Cámara calla, no hay ley, haga lo que haga el resto. -/
theorem congreso_calla_no_hay_ley (t : TramiteLey) (h : t.origen = .calla ∨ t.revisora = .calla) :
    esLey t = false := by
  rcases h with h | h <;> simp [esLey, h] <;> split <;> simp_all

/-- **Art. 80.** Sancionado por las dos Cámaras, si el Ejecutivo calla, es ley. -/
theorem ejecutivo_calla_es_ley (t : TramiteLey) (h1 : t.origen = .si) (h2 : t.revisora = .si)
    (h3 : t.ejecutivo = .nada) : esLey t = true := by
  simp [esLey, h1, h2, h3, RespEjecutivo.efecto]

/-- Un veto fuera de plazo no impide la ley. -/
theorem veto_tardio (t : TramiteLey) (h1 : t.origen = .si) (h2 : t.revisora = .si) (d : Nat)
    (hd : plazoEjecutivo < d) (h3 : t.ejecutivo = .veta d) : esLey t = true := by
  have : ¬ d ≤ plazoEjecutivo := by omega
  simp [esLey, h1, h2, h3, RespEjecutivo.efecto, this]

/-- Tras un veto en plazo, el silencio de las Cámaras no es insistencia: tampoco hay
    insistencia tácita. -/
theorem sin_insistencia_tacita (t : TramiteLey) (d : Nat) (hd : d ≤ plazoEjecutivo)
    (h3 : t.ejecutivo = .veta d) (h4 : t.insistencia = .calla) : esLey t = false := by
  simp only [esLey, h3, RespEjecutivo.efecto, hd, ite_true, h4]
  split <;> rfl

/-! ## DNU -/

structure TramiteDNU where
  diputados : Voluntad
  senado : Voluntad
  deriving Repr, DecidableEq

/-- El DNU sigue vigente según la regla de rechazo (`.no` es rechazo expreso). -/
def dnuSigue (r : DNU.Regla) (t : TramiteDNU) : Bool :=
  match r with
  | .ambas => !(t.diputados == .no && t.senado == .no)
  | .una => !(t.diputados == .no || t.senado == .no)

/-- **Robusto respecto de la ley.** Con cualquiera de las dos reglas de rechazo, si
    el Congreso calla el DNU sigue. -/
theorem congreso_calla_dnu_sigue (r : DNU.Regla) : dnuSigue r ⟨.calla, .calla⟩ = true := by
  cases r <;> rfl

/-- La asimetría, en un teorema: el mismo silencio del Congreso que nunca hace una ley
    (art. 82) mantiene un DNU. -/
theorem asimetria (r : DNU.Regla) :
    (∀ e i, esLey ⟨.calla, .calla, e, i⟩ = false) ∧ dnuSigue r ⟨.calla, .calla⟩ = true :=
  ⟨fun _ _ => congreso_calla_no_hay_ley _ (Or.inl rfl), congreso_calla_dnu_sigue r⟩

/-- **Dependiente de la ley.** Con la Ley 26.122 (`ambas`) un rechazo de una sola Cámara
    no alcanza; con la regla de una sola Cámara, sí. -/
theorem un_rechazo_depende :
    dnuSigue .ambas ⟨.no, .calla⟩ = true ∧ dnuSigue .una ⟨.no, .calla⟩ = false := by decide

/-- Con ninguna de las dos reglas el Congreso necesita aprobar expresamente un DNU para
    que siga: nunca hace falta un `si`. -/
theorem nunca_hace_falta_aprobar (r : DNU.Regla) (t : TramiteDNU) (h : dnuSigue r t = true) :
    dnuSigue r ⟨if t.diputados = .si then .calla else t.diputados,
                if t.senado = .si then .calla else t.senado⟩ = true := by
  obtain ⟨d, s⟩ := t
  cases r <;> cases d <;> cases s <;> simp_all [dnuSigue]

end Argen.Reglas
