/-!
# Primera vuelta y balotaje (arts. 94, 97 y 98)

Art. 97: gana en primera vuelta la fórmula con **más del 45 %** de los votos
afirmativos válidamente emitidos. Art. 98: también gana con **40 % por lo menos**
y una diferencia **mayor de diez puntos** sobre la segunda. Si no, hay segunda
vuelta entre las dos más votadas (art. 96).

Los porcentajes se calculan sobre votos *afirmativos*: los votos en blanco no
cuentan. Todo se modela con números naturales (centésimas de punto o votos), sin
racionales, multiplicando en cruz.
-/

namespace Argen.Ballotage

/-- `a` y `b`: votos de la primera y la segunda fórmula; `v`: total de votos
    afirmativos válidamente emitidos. -/
def ganaArt97 (a v : Nat) : Bool := 100 * a > 45 * v

def ganaArt98 (a b v : Nat) : Bool := 100 * a ≥ 40 * v && 100 * (a - b) > 10 * v

def primeraVuelta (a b v : Nat) : Bool := ganaArt97 a v || ganaArt98 a b v

/-! ## Bordes exactos -/

/-- 45 % justo no alcanza (hace falta *más* del 45 %), y sin diez puntos de ventaja va a segunda vuelta. -/
theorem cuarenta_y_cinco_justo : primeraVuelta 4500 4400 10000 = false := by decide
theorem cuarenta_y_cinco_y_un_poco : primeraVuelta 4501 4400 10000 = true := by decide

/-- 40 % con exactamente diez puntos de ventaja tampoco alcanza ("mayor de diez"). -/
theorem cuarenta_diez_justos : primeraVuelta 4000 3000 10000 = false := by decide
theorem cuarenta_diez_y_un_poco : primeraVuelta 4000 2999 10000 = true := by decide

/-- No monotonía: con 40 % se gana y con 44 % no, según cuánto saque el segundo. -/
theorem mas_votos_no_basta :
    primeraVuelta 4000 2900 10000 = true ∧ primeraVuelta 4400 3500 10000 = false := by decide

/-- Si se gana por el art. 98, el segundo tiene menos del 35 % de los votos afirmativos
    (y menos del 30 % cuando el primero no supera el 40 %). -/
theorem art98_segundo_acotado (a b v : Nat) (h : ganaArt98 a b v = true) (ha : 100 * a ≤ 45 * v) :
    100 * b < 35 * v := by
  simp [ganaArt98] at h
  omega

/-! ## Votos en blanco

Los blancos no entran en `v`. Una fórmula puede ganar en primera vuelta con menos
del 40 % de los votos *emitidos* si hay suficientes votos en blanco. -/

/-- 1000 votantes: 380 a la primera, 260 a la segunda, 200 a otras, 160 en blanco.
    Sobre afirmativos: 45,2 %, gana. Sobre emitidos: 38 %. -/
theorem gana_con_38_por_ciento_de_emitidos :
    primeraVuelta 380 260 (380 + 260 + 200) = true ∧ 100 * 380 < 40 * 1000 := by decide

/-! ## Elecciones presidenciales 1995–2023

Porcentajes de las dos fórmulas más votadas sobre votos afirmativos, en
centésimas de punto (Dirección Nacional Electoral; datos de referencia, no
verificados por el kernel contra una fuente). La regla los clasifica bien. -/

structure Eleccion where
  anio : Nat
  primero : Nat
  segundo : Nat
  balotaje : Bool
  deriving Repr

def historial : List Eleccion := [
  ⟨1995, 4994, 2930, false⟩,
  ⟨1999, 4837, 3827, false⟩,
  ⟨2003, 2445, 2225, true⟩,
  ⟨2007, 4529, 2304, false⟩,
  ⟨2011, 5411, 1681, false⟩,
  ⟨2015, 3708, 3415, true⟩,
  ⟨2019, 4824, 4028, false⟩,
  ⟨2023, 3678, 2999, true⟩ ]

/-- La regla de los arts. 97 y 98 predice correctamente cada elección. -/
theorem historial_consistente :
    historial.all (fun e => primeraVuelta e.primero e.segundo 10000 == !e.balotaje) = true := by
  decide

/-- 2007: Cristina Fernández ganó por el art. 97 (45,29 %) por 29 centésimas. -/
theorem margen_2007 : ganaArt97 4529 10000 = true ∧ ganaArt97 4500 10000 = false := by decide

end Argen.Ballotage
