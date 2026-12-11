import ArgenLEAN.Const
import ArgenLEAN.Kernel.Cite
import ArgenLEAN.Hallazgos.Generado
/-!
# Las disposiciones transitorias como normas con plazo

Antes, el estado de cada transitoria («vigente», «agotada», «incumplida») era una
etiqueta escrita a mano en `tools/hallazgos.py`. Este archivo lo **calcula**:

1. Cada transitoria se descompone en partes deónticas: una norma permanente, una
   norma que rige *mientras* se cumpla una condición, una que rige *hasta* una fecha
   o un hecho, o una **obligación** con plazo que se cumple o no.
2. Los plazos salen del texto: cada uno tiene su `cite` («dentro de los dieciocho
   meses de esta sanción», «antes de la finalización del año 1996»…) y se calculan
   con aritmética de calendario (`dia`, `masMeses`, `masAnios`).
3. Lo que **no** está en el texto son los hechos: cuándo se sancionó una ley, si se
   eligió a alguien. Están en `Hechos`, cada uno con su fuente. Son datos, no
   teoremas: si un hecho está mal, el estado calculado está mal.

Con eso, el kernel verifica que el estado calculado coincide con la etiqueta a mano
(`coincide_con_hallazgos`), que la lista de agotadas es la que usa el porcentaje de
texto que ya no rige (`agotadas_son_las_del_porcentaje`), que la única obligación
incumplida es la de la sexta y que hubo dos obligaciones cumplidas tarde.

Qué no modela: si un plazo vencido sin cumplir hace caer la norma (la doctrina lo
discute para la sexta), plazos suspendidos o prorrogados por leyes salvo el de la
octava, ni el contenido sustantivo de cada transitoria.
-/

namespace Argen.Reglas.Transitorias

open Argen

/-! ## Calendario

Una fecha es un natural `AAAAMMDD`. `dia` la convierte en número de día
(algoritmo «days from civil» de H. Hinnant), para poder sumar días. -/

abbrev Fecha := Nat

def Fecha.anio (f : Fecha) : Nat := f / 10000
def Fecha.mes (f : Fecha) : Nat := f / 100 % 100
def Fecha.dd (f : Fecha) : Nat := f % 100

/-- Número de día de una fecha (proléptico gregoriano). -/
def dia (f : Fecha) : Nat :=
  let y := if f.mes ≤ 2 then f.anio - 1 else f.anio
  let era := y / 400
  let yoe := y - era * 400
  let mp := if f.mes > 2 then f.mes - 3 else f.mes + 9
  let doy := (153 * mp + 2) / 5 + f.dd - 1
  let doe := yoe * 365 + yoe / 4 - yoe / 100 + doy
  era * 146097 + doe

def masMeses (f : Fecha) (k : Nat) : Fecha :=
  let t := f.mes - 1 + k
  (f.anio + t / 12) * 10000 + (t % 12 + 1) * 100 + f.dd

def masAnios (f : Fecha) (k : Nat) : Fecha := f + k * 10000

/-- El calendario funciona: el año 2000 fue bisiesto y 1900 no. -/
theorem calendario_ok :
    dia 20000301 - dia 20000228 = 2 ∧ dia 19000301 - dia 19000228 = 1 ∧
    dia 19950101 - dia 19940101 = 365 := by decide

/-! ## Fechas de la reforma -/

/-- La Convención sancionó el texto el 22 de agosto de 1994. -/
def sancion : Fecha := 19940822
/-- Se publicó el 23 de agosto de 1994 y, según la decimosexta, rige desde el día
    siguiente. -/
def vigencia : Fecha := 19940824

cite rige_al_dia_siguiente : t16 says "Esta reforma entra en vigencia al día siguiente de su publicación"

/-! ## Los plazos, citados del texto -/

cite plazo_t3 : t3 says "dentro de los dieciocho meses de esta sanción"
cite plazo_t4 : t4 says "durarán hasta el nueve de diciembre del dos mil uno"
cite plazo_t5 : t5 says "dentro de los dos meses anteriores al diez de diciembre del dos mil uno"
cite plazo_t6 : t6 says "serán establecidos antes de la finalización del año 1996"
cite hasta_t6 : t6 says "hasta el dictado del mencionado régimen de coparticipación"
cite mientras_t7 : t7 says "mientras sea capital de la Nación"
cite plazo_t8 : t8 says "caducará a los cinco años de la vigencia de esta disposición"
cite plazo_t10 : t10 says "se extinguirá el 10 de diciembre de 1999"
cite plazo_t11 : t11 says "entrarán en vigencia a los cinco años de la sanción de esta reforma"
cite plazo_t12 : t12 says "entrarán en vigencia el 8 de julio de 1995"
cite plazo_t13 : t13 says "A partir de los trescientos sesenta días de la vigencia de esta reforma"
cite evento_t14 : t14 says "al momento de instalarse el Consejo de la Magistratura"
cite hasta_t15 : t15 says "Hasta tanto se constituyan los poderes"
cite plazo_t15_jefe : t15 says "El jefe de Gobierno será elegido durante el año mil novecientos noventa y cinco"
cite plazo_t15_ley : t15 says "deberá ser sancionada dentro del plazo de doscientos setenta días a partir de la vigencia"
cite plazo_t16 : t16 says "el día 24 de agosto de 1994"
cite permanente_t1 : t1 says "objetivo permanente e irrenunciable"
cite piso_t2 : t2 says "no podrán ser inferiores a las vigentes al tiempo de sancionarse esta Constitución"

/-! ## Hechos (fuera del texto, con fuente) -/

namespace Hechos
/-- Ley 24.747 (iniciativa popular), sancionada el 27/11/1996 (InfoLEG). -/
def ley24747 : Fecha := 19961127
/-- Elección de todo el Senado, 14/10/2001. -/
def senado2001 : Fecha := 20011014
/-- Ningún régimen de coparticipación del art. 75 inc. 2 se sancionó hasta hoy. -/
def coparticipacion : Option Fecha := none
/-- Buenos Aires sigue siendo la capital. -/
def capital : Bool := true
/-- Las leyes 25.148, 25.645, 25.918, 26.135 y 26.519 prorrogaron la delegación
    preexistente hasta el 24/8/2010. -/
def finDelegacion : Fecha := 20100824
/-- El Consejo de la Magistratura se instaló en 1998. -/
def consejoInstalado : Bool := true
/-- La Ciudad eligió jefe de Gobierno el 30/6/1996 y constituyó sus poderes ese año. -/
def jefeGobierno : Fecha := 19960630
def poderesCiudad : Bool := true
/-- Ley 24.588 (art. 129), sancionada el 8/11/1995 (InfoLEG). -/
def ley24588 : Fecha := 19951108
/-- El texto ordenado se publicó el 23/8/1994. -/
def textoOrdenado : Bool := true
end Hechos

/-! ## Normas -/

/-- Una parte deóntica de una transitoria. Las fechas son números de día. -/
inductive Parte where
  /-- Rige sin término. -/
  | permanente
  /-- Rige mientras valga la condición. -/
  | mientras (vale : Bool)
  /-- Rige hasta ese día inclusive. -/
  | hasta (fin : Nat)
  /-- Rige hasta que ocurra un hecho. -/
  | hastaHecho (ocurrio : Bool)
  /-- Manda hacer algo antes de `plazo`; `cumplida` es el día en que se hizo. -/
  | obligacion (plazo : Nat) (cumplida : Option Nat)
  deriving Repr, DecidableEq

inductive Estado where
  | vigente
  | agotada
  | incumplida
  deriving Repr, DecidableEq

def Parte.estado (hoy : Nat) : Parte → Estado
  | .permanente => .vigente
  | .mientras v => if v then .vigente else .agotada
  | .hasta fin => if hoy ≤ fin then .vigente else .agotada
  | .hastaHecho o => if o then .agotada else .vigente
  | .obligacion plazo c => match c with
    | some _ => .agotada
    | none => if hoy ≤ plazo then .vigente else .incumplida

/-- Una transitoria está incumplida si alguna obligación venció sin cumplirse;
    agotada si todas sus partes se agotaron; si no, vigente. -/
def estado (hoy : Nat) (ps : List Parte) : Estado :=
  let es := ps.map (·.estado hoy)
  if es.contains .incumplida then .incumplida
  else if es.all (· == .agotada) then .agotada
  else .vigente

/-- Obligaciones cumplidas después del plazo. -/
def tardia : Parte → Bool
  | .obligacion plazo (some c) => plazo < c
  | _ => false

/-- Las diecisiete transitorias, parte por parte. -/
def normas : List (String × List Parte) := [
  ("T1", [.permanente]),
  ("T2", [.permanente]),
  ("T3", [.obligacion (dia (masMeses sancion 18)) (some (dia Hechos.ley24747))]),
  ("T4", [.hasta (dia 20011209)]),
  ("T5", [.obligacion (dia 20011209) (some (dia Hechos.senado2001))]),
  ("T6", [.obligacion (dia 19961231) (Hechos.coparticipacion.map dia),
          .hastaHecho Hechos.coparticipacion.isSome]),
  ("T7", [.mientras Hechos.capital]),
  ("T8", [.hasta (dia Hechos.finDelegacion)]),
  ("T9", [.hasta (dia 19991210)]),
  ("T10", [.hasta (dia 19991210)]),
  ("T11", [.hasta (dia (masAnios sancion 5))]),
  ("T12", [.hasta (dia 19950708)]),
  ("T13", [.hasta (dia vigencia + 360)]),
  ("T14", [.hastaHecho Hechos.consejoInstalado]),
  ("T15", [.hastaHecho Hechos.poderesCiudad,
           .obligacion (dia 19951231) (some (dia Hechos.jefeGobierno)),
           .obligacion (dia vigencia + 270) (some (dia Hechos.ley24588))]),
  ("T16", [.hasta (dia 19940824)]),
  ("T17", [.hastaHecho Hechos.textoOrdenado])
]

/-- Fecha de corte de este cálculo: 11 de diciembre de 2026. -/
def corte : Nat := dia 20261211

def estados (hoy : Nat) : List (String × Estado) := normas.map fun (id, ps) => (id, estado hoy ps)

def conEstado (hoy : Nat) (e : Estado) : List String :=
  (estados hoy).filterMap fun (id, e') => if e' == e then some id else none

/-! ## Teoremas -/

/-- Los plazos calculados: la tercera vencía el 22/2/1996, la decimotercera el
    19/8/1995 y la ley del art. 129 el 21/5/1995. -/
theorem plazos_calculados :
    masMeses sancion 18 = 19960222 ∧ dia vigencia + 360 = dia 19950819 ∧
    dia vigencia + 270 = dia 19950521 ∧ masAnios sancion 5 = 19990822 := by decide

/-- El estado calculado de cada transitoria coincide con la etiqueta escrita a mano
    en `tools/hallazgos.py`. -/
theorem coincide_con_hallazgos : estados corte = [
    ("T1", .vigente), ("T2", .vigente), ("T3", .agotada), ("T4", .agotada),
    ("T5", .agotada), ("T6", .incumplida), ("T7", .vigente), ("T8", .agotada),
    ("T9", .agotada), ("T10", .agotada), ("T11", .agotada), ("T12", .agotada),
    ("T13", .agotada), ("T14", .agotada), ("T15", .agotada), ("T16", .agotada),
    ("T17", .agotada)] := by decide

/-- Las agotadas calculadas son exactamente las que entran en el porcentaje de texto
    que ya no rige (`Hallazgos.transitoriasAgotadas`). -/
theorem agotadas_son_las_del_porcentaje :
    conEstado corte .agotada = Hallazgos.transitoriasAgotadas.map (·.id) := by decide +kernel

/-- La única obligación vencida sin cumplir es la de la sexta (coparticipación). -/
theorem solo_la_sexta_incumplida : conEstado corte .incumplida = ["T6"] := by decide

/-- Dos transitorias se cumplieron tarde: la tercera (iniciativa popular) y la
    decimoquinta (jefe de Gobierno y ley de garantías de la Ciudad, las dos tarde). -/
theorem cumplidas_tarde :
    normas.filterMap (fun (id, ps) => if ps.any tardia then some id else none) = ["T3", "T15"] ∧
    ((normas.lookup "T15").getD []).countP tardia = 2 := by decide

/-- **La sexta depende de un hecho, no de una etiqueta.** Si se sancionara la ley de
    coparticipación, la sexta pasaría a agotada (cumplida tarde) sin tocar nada más. -/
theorem sexta_si_hubiera_ley (d : Nat) :
    estado corte [.obligacion (dia 19961231) (some d), .hastaHecho true] = .agotada := by
  simp [estado, Parte.estado]

/-- Sin la prórroga legal la octava se habría agotado el 24/8/1999; con ella, en 2010.
    Agotada en ambos casos. -/
theorem octava_con_o_sin_prorroga :
    estado corte [.hasta (dia (masAnios vigencia 5))] = .agotada ∧
    estado corte [.hasta (dia Hechos.finDelegacion)] = .agotada := by decide

/-! ### Estabilidad: el resultado no depende de la fecha de corte

Todas las fechas de las normas son anteriores a 2011, así que cualquier día posterior
da los mismos estados. -/

def Parte.fecha : Parte → Nat
  | .hasta fin => fin
  | .obligacion plazo _ => plazo
  | _ => 0

theorem Parte.estado_estable (p : Parte) (h₁ h₂ : Nat) (e₁ : p.fecha < h₁) (e₂ : p.fecha < h₂) :
    p.estado h₁ = p.estado h₂ := by
  cases p with
  | hasta fin =>
    simp only [Parte.fecha] at e₁ e₂
    simp only [Parte.estado, show ¬ h₁ ≤ fin by omega, show ¬ h₂ ≤ fin by omega, ite_false]
  | obligacion plazo c =>
    simp only [Parte.fecha] at e₁ e₂
    cases c <;> simp only [Parte.estado, show ¬ h₁ ≤ plazo by omega, show ¬ h₂ ≤ plazo by omega, ite_false]
  | _ => rfl

theorem fechas_antes_de_2011 : ∀ n ∈ normas, ∀ p ∈ n.2, p.fecha < dia 20110101 := by decide

theorem estable (hoy : Nat) (h : dia 20110101 ≤ hoy) : estados hoy = estados corte := by
  unfold estados
  apply List.map_congr_left
  intro n hn
  have hc : dia 20110101 ≤ corte := by decide
  have : n.2.map (·.estado hoy) = n.2.map (·.estado corte) :=
    List.map_congr_left fun p hp =>
      Parte.estado_estable p hoy corte (by have := fechas_antes_de_2011 n hn p hp; omega)
        (by have := fechas_antes_de_2011 n hn p hp; omega)
  simp only [estado, this]

end Argen.Reglas.Transitorias
