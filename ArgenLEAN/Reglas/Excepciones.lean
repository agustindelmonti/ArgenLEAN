import ArgenLEAN.Const
import ArgenLEAN.Kernel.Cite
/-!
# Reglas con excepciones (arts. 99 inc. 3, 76 y 69)

Muchas normas de la Constitución tienen la forma «nunca X, salvo Y, pero nunca en
el caso Z». Es la estructura que los lenguajes de formalización legal llaman
*derrotable* (Catala la escribe con `exception`; la lógica derrotable, con
prioridades). Acá se escribe igual: una lista de reglas de mayor a menor prioridad
y una conclusión por defecto. Gana la primera regla que se aplica.

`decidir_*` son teoremas generales sobre ese mecanismo; después vienen tres normas
concretas, cada regla atada a la frase que la funda.
-/

namespace Argen.Reglas

open Argen

/-- Una regla: cuándo se aplica y qué concluye. -/
structure Regla (α : Type) where
  aplica : α → Bool
  concluye : Bool

/-- Gana la primera regla que se aplica; si ninguna, vale `base`. -/
def decidir {α : Type} : List (Regla α) → Bool → α → Bool
  | [], base, _ => base
  | r :: rs, base, x => if r.aplica x then r.concluye else decidir rs base x

theorem decidir_primera {α : Type} (r : Regla α) (rs : List (Regla α)) (base : Bool) (x : α)
    (h : r.aplica x = true) : decidir (r :: rs) base x = r.concluye := by
  simp [decidir, h]

theorem decidir_salta {α : Type} (r : Regla α) (rs : List (Regla α)) (base : Bool) (x : α)
    (h : r.aplica x = false) : decidir (r :: rs) base x = decidir rs base x := by
  simp [decidir, h]

theorem decidir_ninguna {α : Type} (rs : List (Regla α)) (base : Bool) (x : α)
    (h : ∀ r ∈ rs, r.aplica x = false) : decidir rs base x = base := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
    rw [decidir_salta _ _ _ _ (h r (by simp))]
    exact ih (fun r' hr' => h r' (by simp [hr']))

/-! ## DNU (art. 99 inc. 3) -/

cite dnu_regla : a99 inc 3 says "no podrá en ningún caso bajo pena de nulidad absoluta e insanable, emitir disposiciones de carácter legislativo"
cite dnu_excepcion : a99 inc 3 says "Solamente cuando circunstancias excepcionales hicieran imposible seguir los trámites ordinarios"
cite dnu_contraexcepcion : a99 inc 3 says "y no se trate de normas que regulen materia penal, tributaria, electoral o de régimen de los partidos políticos"
cite dnu_forma : a99 inc 3 says "decididos en acuerdo general de ministros que deberán refrendarlos, conjuntamente con el jefe de gabinete de ministros"

inductive Materia where
  | penal
  | tributaria
  | electoral
  | partidos
  | otra
  deriving Repr, DecidableEq

/-- Cada materia prohibida del modelo tiene su palabra en el inciso. -/
theorem materias_del_texto :
    [law!"penal", law!"tributaria", law!"electoral", law!"partidos políticos"].all
      (fun w => a99.incSpeaks 3 w) = true := by decide +kernel

structure Decreto where
  materia : Materia
  /-- Circunstancias excepcionales que hacen imposible el trámite ordinario. -/
  excepcional : Bool
  acuerdoGeneral : Bool
  refrendoJefe : Bool
  deriving Repr, DecidableEq

def reglasDNU : List (Regla Decreto) := [
  -- contraexcepción, la de mayor prioridad: las materias prohibidas
  ⟨fun d => d.materia != .otra, false⟩,
  -- excepción: necesidad y urgencia, con la forma que pide el inciso
  ⟨fun d => d.excepcional && d.acuerdoGeneral && d.refrendoJefe, true⟩ ]

/-- Por defecto, el Ejecutivo no legisla («en ningún caso»). -/
def dnuValido (d : Decreto) : Bool := decidir reglasDNU false d

/-- Un DNU en materia tributaria nunca es válido, por urgente que sea. -/
theorem tributaria_nunca (d : Decreto) (h : d.materia = .tributaria) : dnuValido d = false := by
  simp [dnuValido, reglasDNU, decidir, h]

/-- Sin circunstancias excepcionales, nunca. -/
theorem sin_urgencia_nunca (d : Decreto) (h : d.excepcional = false) : dnuValido d = false := by
  cases hm : d.materia <;> simp [dnuValido, reglasDNU, decidir, h, hm]

/-- Exactamente cuándo es válido. -/
theorem dnu_valido_iff (d : Decreto) : dnuValido d = true ↔
    d.materia = .otra ∧ d.excepcional = true ∧ d.acuerdoGeneral = true ∧ d.refrendoJefe = true := by
  obtain ⟨m, e, a, r⟩ := d
  cases m <;> cases e <;> cases a <;> cases r <;> simp [dnuValido, reglasDNU, decidir]

/-- Lo que el modelo no decide: si hubo «circunstancias excepcionales» es un hecho
    que alguien tiene que juzgar (en la práctica, el Congreso y los jueces). El modelo
    lo recibe como dato. -/
theorem urgencia_decide (m : Materia) (hm : m = .otra) :
    dnuValido ⟨m, true, true, true⟩ = true ∧ dnuValido ⟨m, false, true, true⟩ = false := by
  subst hm; decide

/-! ## Delegación legislativa (art. 76) -/

cite delegacion_regla : a76 says "Se prohíbe la delegación legislativa en el Poder Ejecutivo, salvo en materias determinadas de administración o de emergencia pública, con plazo fijado para su ejercicio y dentro de las bases de la delegación que el Congreso establezca"

inductive MateriaDelegada where
  | administracion
  | emergencia
  | otra
  deriving Repr, DecidableEq

structure Delegacion where
  materia : MateriaDelegada
  plazoFijado : Bool
  bases : Bool
  deriving Repr, DecidableEq

def reglasDelegacion : List (Regla Delegacion) := [
  ⟨fun d => d.materia != .otra && d.plazoFijado && d.bases, true⟩ ]

def delegacionValida (d : Delegacion) : Bool := decidir reglasDelegacion false d

/-- Una delegación sin plazo nunca es válida. -/
theorem sin_plazo_nunca (d : Delegacion) (h : d.plazoFijado = false) : delegacionValida d = false := by
  simp [delegacionValida, reglasDelegacion, decidir, h]

theorem delegacion_valida_iff (d : Delegacion) : delegacionValida d = true ↔
    d.materia ≠ .otra ∧ d.plazoFijado = true ∧ d.bases = true := by
  obtain ⟨m, p, b⟩ := d
  cases m <;> cases p <;> cases b <;> simp [delegacionValida, reglasDelegacion, decidir]

/-! ## Inmunidad de arresto (art. 69) -/

cite inmunidad_regla : a69 says "Ningún senador o diputado, desde el día de su elección hasta el de su cese, puede ser arrestado; excepto el caso de ser sorprendido in fraganti en la ejecución de algún crimen que merezca pena de muerte, infamante, u otra aflictiva"

/-- La pena que merece el crimen. La pena de muerte está en el texto aunque hoy no
    existe en la ley penal argentina: el modelo la conserva porque es la letra. -/
inductive Pena where
  | muerte
  | infamante
  | aflictiva
  | otra
  deriving Repr, DecidableEq

structure Arresto where
  legislador : Bool
  enFuncion : Bool
  inFraganti : Bool
  pena : Pena
  deriving Repr, DecidableEq

def reglasArresto : List (Regla Arresto) := [
  ⟨fun a => !(a.legislador && a.enFuncion), true⟩,  -- la inmunidad solo cubre a legisladores en funciones
  ⟨fun a => a.inFraganti && a.pena != .otra, true⟩,  -- excepción
  ⟨fun _ => true, false⟩ ]  -- regla: no puede ser arrestado

def arrestoPermitido (a : Arresto) : Bool := decidir reglasArresto false a

/-- A un legislador en funciones no se lo puede arrestar sin flagrancia, cualquiera
    sea el delito. -/
theorem sin_flagrancia_nunca (a : Arresto) (h1 : a.legislador = true) (h2 : a.enFuncion = true)
    (h3 : a.inFraganti = false) : arrestoPermitido a = false := by
  simp [arrestoPermitido, reglasArresto, decidir, h1, h2, h3]

/-- Si el crimen no merece una de las penas de la lista, tampoco, aunque sea in fraganti. -/
theorem pena_menor_nunca (a : Arresto) (h1 : a.legislador = true) (h2 : a.enFuncion = true)
    (h3 : a.pena = .otra) : arrestoPermitido a = false := by
  simp [arrestoPermitido, reglasArresto, decidir, h1, h2, h3]

end Argen.Reglas
