import ArgenLEAN.Reglas.Clausulas
import ArgenLEAN.Model.Mayorias
import ArgenLEAN.Model.Veto
import ArgenLEAN.Model.Leyes
import ArgenLEAN.Model.Tratados
/-!
# Los modelos, atados al texto

Hasta acá los modelos de `Model/` tenían sus umbrales escritos a mano. Este archivo
prueba que coinciden con los umbrales que `clasificar` lee en las frases citadas de
la Constitución (`Reglas/Clausulas.lean`). La cadena completa es:

1. `Const/`: el texto de cada artículo;
2. `Clausulas.citadas`: la frase está en ese artículo o inciso;
3. `Clausulas.leidas`: de la frase sale el umbral (fracción y base);
4. este archivo: con ese umbral, la regla del modelo da los mismos números.

Si el art. 83 dijera «tres quintos de votos», fallaría el paso 3; si dijera «dos
tercios de los miembros», fallaría acá.

Además, cada resultado se separa en **robusto** (vale con cualquier lectura de
«miembros» y de «votos») o **dependiente de la lectura**.
-/

namespace Argen.Reglas

open Argen Argen.Mayorias

/-- Lo que se usa de cada cláusula: que está citada y que se lee como dice. -/
theorem del_texto (c : Clausula) (h : c ∈ clausulas) : c.citada = true ∧ c.leida = true := by
  have h1 := List.all_eq_true.mp citadas c h
  have h2 := List.all_eq_true.mp leidas c h
  exact ⟨h1, h2⟩

/-- La cita, como teorema sobre el artículo: una cláusula citada en un inciso está en
    el artículo entero. -/
theorem Clausula.says (c : Clausula) (hc : c.citada = true) (hr : c.art.incisosEnRango = true) :
    Says c.art c.frase := by
  unfold Clausula.citada at hc
  cases hk : c.inciso with
  | none => rw [hk] at hc; exact Article.speaks_iff.mp hc
  | some k => rw [hk] at hc; exact SaysInc.says hr (Article.incSpeaks_iff.mp hc)

/-! ## Veto (art. 83): «mayoría de dos tercios de votos» -/

theorem veto_umbral : Clausulas.a83.umbral = ⟨.dosTercios, .votos⟩ ∧
    clasificar Clausulas.a83.frase = some Clausulas.a83.umbral ∧ Says a83 Clausulas.a83.frase :=
  ⟨rfl, by decide +kernel, Article.speaks_iff.mp (by decide +kernel)⟩

/-- Con la lectura «votos = presentes» (el modelo `Veto`), el umbral leído del texto
    es exactamente `Veto.insistencia`: dos tercios de los presentes. -/
theorem veto_conecta (m : LecturaMiembros) (s : Sesion) :
    Clausulas.a83.umbral.aprueba ⟨m, .presentes⟩ s = true ↔
      (s.quorum = true ∧ 0 < s.si ∧ Veto.insistencia s.p ≤ s.si) := by
  simp only [Clausulas.a83, Umbral.aprueba, Umbral.baseDe, Fraccion.alcanza, Veto.insistencia, atLeast,
    Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨⟨hq, h0⟩, h⟩; exact ⟨hq, h0, by omega⟩
  · rintro ⟨hq, h0, h⟩; exact ⟨⟨hq, h0⟩, by omega⟩

/-- **Dependiente de la lectura.** Si los votos son los presentes, con quórum justo
    en Diputados hacen falta 86 (el número del modelo `Veto`)… -/
theorem veto_presentes_86 :
    (Clausulas.a83.umbral.aprueba ⟨.totalidad, .presentes⟩ ⟨257, 129, 86, 43⟩ = true) ∧
    ∀ s : Sesion, s.Ok → s.n = 257 →
      Clausulas.a83.umbral.aprueba ⟨.totalidad, .presentes⟩ s = true → 86 ≤ s.si := by
  refine ⟨by decide, ?_⟩
  intro s ⟨h1, h2⟩ hn h
  simp only [Clausulas.a83, Umbral.aprueba, Umbral.baseDe, Fraccion.alcanza, Sesion.quorum,
    Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- …pero si los votos son solo los emitidos y el resto se abstiene, un voto
    afirmativo contra ninguno negativo ya son «dos tercios de votos». Es una lectura
    extrema de la letra, y el mismo artículo la descarta (ver `veto_sin_abstencion`). -/
theorem veto_emitidos_1 :
    Clausulas.a83.umbral.aprueba ⟨.totalidad, .emitidos⟩ ⟨257, 129, 1, 0⟩ = true := by decide

/-- El art. 83 exige votaciones «nominales, por si o por no»: no prevé abstención. -/
cite veto_por_si_o_no : a83 says "nominales, por si o por no"

/-- Una sesión en la que cada presente vota sí o no. -/
def Sesion.SinAbstencion (s : Sesion) : Prop := s.si + s.no = s.p

/-- **El texto resuelve la ambigüedad.** Si todos los presentes votan por sí o por no,
    como manda el mismo art. 83, las dos lecturas de «votos» dan el mismo resultado:
    el caso de `veto_emitidos_1` (abstenciones) queda fuera de la letra. -/
theorem veto_lecturas_coinciden (m : LecturaMiembros) (s : Sesion) (h : s.SinAbstencion) :
    Clausulas.a83.umbral.aprueba ⟨m, .presentes⟩ s =
      Clausulas.a83.umbral.aprueba ⟨m, .emitidos⟩ s := by
  simp only [Clausulas.a83, Umbral.aprueba, Umbral.baseDe, Sesion.SinAbstencion] at h ⊢
  rw [h]

/-- **Robusto.** Con quórum, 172 diputados insisten contra el veto con cualquier lectura. -/
theorem veto_172_siempre (l : Lectura) (s : Sesion) (h : s.Ok) (hn : s.n = 257)
    (hq : s.quorum = true) (hs : 172 ≤ s.si) : Clausulas.a83.umbral.aprueba l s = true :=
  totalidad_basta _ l s h hq (by omega) (by simp [Clausulas.a83, Fraccion.alcanza]; omega)

/-! ## Reforma (art. 30): «dos terceras partes, al menos, de sus miembros» -/

theorem reforma_umbral : Clausulas.a30.umbral = ⟨.dosTercios, .miembros⟩ ∧
    clasificar Clausulas.a30.frase = some Clausulas.a30.umbral ∧ Says a30 Clausulas.a30.frase :=
  ⟨rfl, by decide +kernel, Article.speaks_iff.mp (by decide +kernel)⟩

/-- Las dos lecturas por Cámara de `Mayorias.Lectura` salen del mismo umbral: con
    «miembros = totalidad» hacen falta `minDip .totalidad` diputados… -/
theorem reforma_totalidad (v : LecturaVotos) (s : Sesion) (hn : s.n = 257)
    (ha : Clausulas.a30.umbral.aprueba ⟨.totalidad, v⟩ s = true) : minDip .totalidad ≤ s.si := by
  simp only [Clausulas.a30, Umbral.aprueba, Umbral.baseDe, Fraccion.alcanza, Bool.and_eq_true,
    decide_eq_true_eq] at ha
  simp only [minDip, atLeast, diputados]
  omega

/-- …y con «miembros = presentes» alcanzan `minDip .presentes` (86). -/
theorem reforma_presentes :
    Clausulas.a30.umbral.aprueba ⟨.presentes, .presentes⟩ ⟨257, 129, minDip .presentes, 0⟩ = true := by
  decide

/-- **Robusto.** 172 diputados alcanzan con cualquier lectura por Cámara. (La lectura
    «Congreso reunido» de `Mayorias` no es por Cámara y queda aparte.) -/
theorem reforma_172_siempre (l : Lectura) (s : Sesion) (h : s.Ok) (hn : s.n = 257)
    (hq : s.quorum = true) (hs : 172 ≤ s.si) : Clausulas.a30.umbral.aprueba l s = true :=
  totalidad_basta _ l s h hq (by omega) (by simp [Clausulas.a30, Fraccion.alcanza]; omega)

/-! ## Formación de leyes (art. 81) -/

theorem leyes_umbrales :
    Clausulas.a81.umbral = ⟨.mitad, .presentes⟩ ∧ Clausulas.a81_2.umbral = ⟨.dosTercios, .presentes⟩ ∧
    clasificar Clausulas.a81.frase = some Clausulas.a81.umbral ∧
    clasificar Clausulas.a81_2.frase = some Clausulas.a81_2.umbral :=
  ⟨rfl, rfl, by decide +kernel, by decide +kernel⟩

/-- `Leyes.alcanza` es la fracción leída del texto del art. 81 sobre los presentes. -/
theorem leyes_conecta (v p : Nat) :
    Leyes.alcanza .absoluta v p = Clausulas.a81.umbral.frac.alcanza v p ∧
    Leyes.alcanza .dosTercios v p = Clausulas.a81_2.umbral.frac.alcanza v p := ⟨rfl, rfl⟩

/-! ## Tratados (art. 75 incs. 22 y 24) -/

theorem tratados_umbrales :
    Clausulas.a75i22.umbral = ⟨.dosTercios, .totalidad⟩ ∧
    Clausulas.a75i24_4.umbral = ⟨.mitad, .totalidad⟩ ∧
    clasificar Clausulas.a75i22.frase = some Clausulas.a75i22.umbral ∧
    clasificar Clausulas.a75i24_4.frase = some Clausulas.a75i24_4.umbral ∧
    SaysInc a75 22 Clausulas.a75i22.frase ∧ SaysInc a75 24 Clausulas.a75i24_4.frase :=
  ⟨rfl, rfl, by decide +kernel, by decide +kernel,
   Article.incSpeaks_iff.mp (by decide +kernel), Article.incSpeaks_iff.mp (by decide +kernel)⟩

/-- **Robusto** (la base es la totalidad, no hay lectura que elegir): denunciar un
    tratado con jerarquía exige `Tratados.votos 257 .dosTerciosTotalidad` diputados. -/
theorem denuncia_conecta (l : Lectura) (s : Sesion) (hn : s.n = 257)
    (ha : Clausulas.a75i22.umbral.aprueba l s = true) :
    Tratados.votos diputados .dosTerciosTotalidad ≤ s.si := by
  simp only [Clausulas.a75i22, Umbral.aprueba, Umbral.baseDe, Fraccion.alcanza, Bool.and_eq_true,
    decide_eq_true_eq] at ha
  simp only [Tratados.votos, atLeast, diputados]
  omega

/-- La errata «totalidad da los miembros» (inc. 24) no cambia el umbral: el lector
    reconoce «totalidad» igual. -/
theorem errata_no_cambia : clasificar Clausulas.a75i24_4.frase = clasificar Clausulas.a75i24.frase := by
  decide +kernel

end Argen.Reglas
