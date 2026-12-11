import ArgenLEAN.Kernel.Article
/-!
# Búsqueda dentro del kernel

`Text.contains` busca dentro del kernel de Lean, de modo que tanto `true` como
`false` quedan probados (adaptado de chiLEAN, Apache 2.0).
-/

namespace Argen

namespace Text

def scan (t q : Text) : Nat → Bool
  | 0 => t.has 0 q
  | i + 1 => t.has (i + 1) q || scan t q i

/-- `q` aparece en algún lugar de `t`. -/
def contains (t q : Text) : Bool := scan t q (t.len - q.len)

theorem scan_iff (t q : Text) : ∀ n, scan t q n = true ↔ ∃ i, i ≤ n ∧ t.has i q = true
  | 0 => by
    constructor
    · intro h; exact ⟨0, Nat.le_refl _, h⟩
    · rintro ⟨i, hi, h⟩
      have : i = 0 := by omega
      subst this; exact h
  | n + 1 => by
    simp only [scan, Bool.or_eq_true, scan_iff t q n]
    constructor
    · rintro (h | ⟨i, hi, h⟩)
      · exact ⟨n + 1, Nat.le_refl _, h⟩
      · exact ⟨i, by omega, h⟩
    · rintro ⟨i, hi, h⟩
      by_cases e : i = n + 1
      · subst e; exact Or.inl h
      · exact Or.inr ⟨i, by omega, h⟩

theorem contains_iff {t q : Text} : t.contains q = true ↔ ∃ i, t.has i q = true := by
  unfold contains
  rw [scan_iff]
  constructor
  · rintro ⟨i, _, h⟩; exact ⟨i, h⟩
  · rintro ⟨i, h⟩
    refine ⟨i, ?_, h⟩
    simp only [has, Bool.and_eq_true] at h
    have := Nat.le_of_ble_eq_true h.1
    omega

end Text

/-- Las palabras `q` están en la disposición `a`. -/
def Says (a : Article) (q : Text) : Prop := ∃ i, a.text.has i q = true

def Article.speaks (a : Article) (q : Text) : Bool := a.text.contains q

theorem Article.speaks_iff {a : Article} {q : Text} : a.speaks q = true ↔ Says a q :=
  Text.contains_iff

theorem Says.bytes {a : Article} {q : Text} (h : Says a q) :
    ∃ i, (a.text.bytes.drop i).take q.len = q.bytes := by
  obtain ⟨i, hi⟩ := h
  exact ⟨i, Text.has_sound hi⟩

end Argen
