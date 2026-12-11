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

/-! ## Incisos -/

/-- El texto del inciso `k`, cortado del texto del artículo. -/
def Article.inciso (a : Article) (k : Nat) : Option Text :=
  (a.incisos.find? (·.num == k)).map fun i => a.text.slice i.ini i.len

/-- Las palabras `q` están en el inciso `k` de la disposición `a`. -/
def SaysInc (a : Article) (k : Nat) (q : Text) : Prop :=
  ∃ t, a.inciso k = some t ∧ ∃ i, t.has i q = true

def Article.incSpeaks (a : Article) (k : Nat) (q : Text) : Bool :=
  match a.inciso k with
  | some t => t.contains q
  | none => false

theorem Article.incSpeaks_iff {a : Article} {k : Nat} {q : Text} :
    a.incSpeaks k q = true ↔ SaysInc a k q := by
  unfold Article.incSpeaks SaysInc
  cases h : a.inciso k with
  | none => simp
  | some t => simp [Text.contains_iff]

/-- Los incisos están dentro del texto, en orden, cada uno empieza justo después
    del anterior más un salto de línea, y van numerados 1, 2, 3… -/
def incisosConsecutivos (t : Text) : Nat → List Inciso → Bool
  | _, [] => true
  | k, [i] => i.num == k && i.ini + i.len ≤ t.len
  | k, i :: j :: rest => i.num == k && j.ini == i.ini + i.len + 1 &&
      t.has (i.ini + i.len) ⟨1, 10⟩ && incisosConsecutivos t (k + 1) (j :: rest)

def Article.incisosOk (a : Article) : Bool := incisosConsecutivos a.text 1 a.incisos

/-! ## Del inciso al artículo -/

theorem Text.slice_window (c i n j m : Nat) (h : j + m ≤ n) :
    c / 256 ^ i % 256 ^ n / 256 ^ j % 256 ^ m = c / 256 ^ (i + j) % 256 ^ m := by
  have e : 256 ^ n = 256 ^ j * 256 ^ (n - j) := by rw [← Nat.pow_add]; congr 1; omega
  rw [e, Nat.mod_mul_right_div_self, Nat.div_div_eq_div_mul, ← Nat.pow_add]
  exact Nat.mod_mod_of_dvd _ (Nat.pow_dvd_pow 256 (by omega))

/-- Una frase que está en un corte del texto está en el texto. -/
theorem Text.has_slice {t q : Text} {i n j : Nat} (hb : i + n ≤ t.len)
    (h : (t.slice i n).has j q = true) : t.has (i + j) q = true := by
  simp only [Text.has, Text.slice, Bool.and_eq_true] at h ⊢
  have h1 := Nat.le_of_ble_eq_true h.1
  refine ⟨Nat.ble_eq_true_of_le (by omega), ?_⟩
  have h2 := Nat.eq_of_beq_eq_true h.2
  rw [Text.slice_window _ _ _ _ _ h1] at h2
  exact Nat.beq_eq_true_eq _ _ ▸ (by simp [h2])

def Article.incisosEnRango (a : Article) : Bool :=
  a.incisos.all (fun i => Nat.ble (i.ini + i.len) a.text.len)

/-- Lo que dice un inciso lo dice su artículo. -/
theorem SaysInc.says {a : Article} {k : Nat} {q : Text} (hr : a.incisosEnRango = true)
    (h : SaysInc a k q) : Says a q := by
  obtain ⟨t, ht, j, hj⟩ := h
  unfold Article.inciso at ht
  cases hf : a.incisos.find? (·.num == k) with
  | none => simp [hf] at ht
  | some inc =>
    simp only [hf, Option.map_some, Option.some.injEq] at ht
    subst ht
    have hmem := List.mem_of_find?_eq_some hf
    simp only [Article.incisosEnRango, List.all_eq_true] at hr
    have hb := Nat.le_of_ble_eq_true (hr inc hmem)
    exact ⟨inc.ini + j, Text.has_slice hb hj⟩

theorem Says.bytes {a : Article} {q : Text} (h : Says a q) :
    ∃ i, (a.text.bytes.drop i).take q.len = q.bytes := by
  obtain ⟨i, hi⟩ := h
  exact ⟨i, Text.has_sound hi⟩

end Argen
