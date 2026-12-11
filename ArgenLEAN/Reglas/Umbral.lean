/-!
# Umbrales de votación, con sus lecturas

Una mayoría especial de la Constitución se describe con dos datos:

- la **fracción**: más de la mitad, o al menos dos tercios;
- la **base** sobre la que se cuenta: la totalidad de los miembros, los presentes,
  los votos, o «miembros» sin aclarar.

La base «miembros» sin calificar (arts. 30, 85 y 101) y la base «votos» (arts. 66,
70 y 83) admiten más de una lectura. En vez de elegir una en silencio, la lectura
es un parámetro (`Lectura`) y cada teorema dice si vale para todas las lecturas
(robusto) o solo para alguna (dependiente de la lectura).

Una sesión tiene `n` miembros, `p` presentes, `si` votos afirmativos y `no`
negativos; el resto de los presentes se abstiene. Quórum: más de la mitad de los
miembros (art. 64).
-/

namespace Argen.Reglas

inductive Fraccion where
  /-- Más de la mitad. -/
  | mitad
  /-- Al menos dos tercios. -/
  | dosTercios
  deriving Repr, DecidableEq, BEq

inductive Base where
  | totalidad
  | presentes
  | votos
  /-- «miembros» sin aclarar si son los presentes o la totalidad. -/
  | miembros
  deriving Repr, DecidableEq, BEq

structure Umbral where
  frac : Fraccion
  base : Base
  deriving Repr, DecidableEq, BEq

/-- Cómo se lee «miembros» sin calificar. -/
inductive LecturaMiembros where
  | totalidad
  | presentes
  deriving Repr, DecidableEq

/-- Cómo se leen los «votos»: todos los presentes (las abstenciones cuentan en la
    base) o solo los votos emitidos, afirmativos y negativos. -/
inductive LecturaVotos where
  | presentes
  | emitidos
  deriving Repr, DecidableEq

structure Lectura where
  miembros : LecturaMiembros
  votos : LecturaVotos
  deriving Repr, DecidableEq

def lecturas : List Lectura :=
  [⟨.totalidad, .presentes⟩, ⟨.totalidad, .emitidos⟩, ⟨.presentes, .presentes⟩, ⟨.presentes, .emitidos⟩]

theorem lecturas_completas (l : Lectura) : l ∈ lecturas := by
  obtain ⟨m, v⟩ := l
  cases m <;> cases v <;> simp [lecturas]

structure Sesion where
  n : Nat
  p : Nat
  si : Nat
  no : Nat
  deriving Repr, DecidableEq

/-- Una sesión posible: los votos no superan a los presentes, ni estos a los miembros. -/
def Sesion.Ok (s : Sesion) : Prop := s.si + s.no ≤ s.p ∧ s.p ≤ s.n

def Sesion.quorum (s : Sesion) : Bool := 2 * s.p > s.n

def Fraccion.alcanza : Fraccion → Nat → Nat → Bool
  | .mitad, si, base => 2 * si > base
  | .dosTercios, si, base => 3 * si ≥ 2 * base

/-- Sobre cuántos se cuenta, según la base y la lectura. -/
def Umbral.baseDe (u : Umbral) (l : Lectura) (s : Sesion) : Nat :=
  match u.base with
  | .totalidad => s.n
  | .presentes => s.p
  | .votos => match l.votos with
    | .presentes => s.p
    | .emitidos => s.si + s.no
  | .miembros => match l.miembros with
    | .totalidad => s.n
    | .presentes => s.p

/-- La votación alcanza el umbral: hay quórum, al menos un voto afirmativo y la
    fracción se cumple sobre la base. -/
def Umbral.aprueba (u : Umbral) (l : Lectura) (s : Sesion) : Bool :=
  s.quorum && 0 < s.si && u.frac.alcanza s.si (u.baseDe l s)

/-! ## Teoremas generales -/

/-- La base nunca es mayor que la totalidad de los miembros. -/
theorem baseDe_le (u : Umbral) (l : Lectura) (s : Sesion) (h : s.Ok) : u.baseDe l s ≤ s.n := by
  obtain ⟨h1, h2⟩ := h
  obtain ⟨f, b⟩ := u; obtain ⟨m, v⟩ := l
  cases b <;> cases m <;> cases v <;> simp [Umbral.baseDe] <;> omega

/-- **Robusto.** Alcanzar la fracción sobre la totalidad de los miembros, con quórum,
    basta bajo cualquier base y cualquier lectura. -/
theorem totalidad_basta (u : Umbral) (l : Lectura) (s : Sesion) (h : s.Ok)
    (hq : s.quorum = true) (h0 : 0 < s.si) (ht : u.frac.alcanza s.si s.n = true) :
    u.aprueba l s = true := by
  have hb := baseDe_le u l s h
  simp only [Umbral.aprueba, hq, Bool.true_and, decide_eq_true h0]
  obtain ⟨f, b⟩ := u
  cases f <;> simp [Fraccion.alcanza] at ht ⊢ <;> omega

/-- Leer «miembros» como presentes nunca exige más votos que leerlo como totalidad. -/
theorem presentes_mas_facil (f : Fraccion) (v : LecturaVotos) (s : Sesion) (h : s.Ok)
    (ht : (Umbral.mk f .miembros).aprueba ⟨.totalidad, v⟩ s = true) :
    (Umbral.mk f .miembros).aprueba ⟨.presentes, v⟩ s = true := by
  obtain ⟨h1, h2⟩ := h
  simp only [Umbral.aprueba, Umbral.baseDe, Bool.and_eq_true] at ht ⊢
  refine ⟨ht.1, ?_⟩
  have := ht.2
  cases f <;> simp [Fraccion.alcanza] at this ⊢ <;> omega

end Argen.Reglas
