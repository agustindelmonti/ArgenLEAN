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
2. Cada plazo es un `PlazoCitado`: la frase está en la transitoria y **contiene la
   cantidad escrita**, generada desde el número que usa el cálculo («dieciocho
   meses», «10 de diciembre de 1999», «nueve de diciembre del dos mil uno»). Si se
   cambia el número en el código o la palabra en el texto, `plazos_ok` no compila.
   El léxico de numerales (`numeral`) es una tabla chica escrita a mano con los que
   aparecen en las transitorias; no es un lector general de castellano.
3. Lo que **no** está en el texto son los hechos: cuándo se sancionó una ley, si se
   eligió a alguien. Están en `Hechos`, cada uno con su fuente. Son datos, no
   teoremas: si un hecho está mal, el estado calculado está mal.

Con eso, el kernel verifica que el estado calculado coincide con la etiqueta a mano
que genera `tools/hallazgos.py` (`coincide_con_hallazgos`), que la lista de agotadas es la que usa el porcentaje de
texto que ya no rige (`agotadas_son_las_del_porcentaje`), que la única obligación
incumplida es la de la sexta y que hubo dos obligaciones cumplidas tarde.

Qué no prueba: que la frase citada sea la que fija el plazo de esa parte (eso lo
decidimos nosotros al armar `normas`), ni lo que dice el resto de la oración: una
negación fuera de la frase citada no se detecta. Tampoco modela si un plazo vencido sin cumplir hace caer la norma (la doctrina lo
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

/-! ## Los plazos, atados al texto

`Text.app` concatena textos; `numeral`, `digitos` y `mesNombre` escriben un número
o una fecha como aparece en la Constitución. -/

def Text.app (a b : Text) : Text := ⟨a.len + b.len, a.code + 256 ^ a.len * b.code⟩

local infixl:65 " +++ " => Text.app

/-- Numerales en letras: solo los que usan las transitorias. -/
def numeral : Nat → Option Text
  | 5 => some law!"cinco"
  | 9 => some law!"nueve"
  | 10 => some law!"diez"
  | 18 => some law!"dieciocho"
  | 270 => some law!"doscientos setenta"
  | 360 => some law!"trescientos sesenta"
  | 1995 => some law!"mil novecientos noventa y cinco"
  | 2001 => some law!"dos mil uno"
  | _ => none

def digitosL : Nat → Nat → List Nat
  | 0, _ => []
  | f + 1, n => if n < 10 then [48 + n] else digitosL f (n / 10) ++ [48 + n % 10]

/-- Un número escrito con cifras. -/
def digitos (n : Nat) : Text := let l := digitosL 10 n; ⟨l.length, enc l⟩

def mesNombre : Nat → Text
  | 1 => law!"enero" | 2 => law!"febrero" | 3 => law!"marzo" | 4 => law!"abril"
  | 5 => law!"mayo" | 6 => law!"junio" | 7 => law!"julio" | 8 => law!"agosto"
  | 9 => law!"septiembre" | 10 => law!"octubre" | 11 => law!"noviembre" | _ => law!"diciembre"

inductive Unidad where
  | dias
  | meses
  | anios
  deriving Repr, DecidableEq

def Unidad.texto : Unidad → Text
  | .dias => law!"días"
  | .meses => law!"meses"
  | .anios => law!"años"

inductive Ancla where
  | sancion
  | vigencia
  deriving Repr, DecidableEq

def Ancla.fecha : Ancla → Fecha
  | .sancion => Transitorias.sancion
  | .vigencia => Transitorias.vigencia

inductive Plazo where
  /-- «dieciocho meses de esta sanción» -/
  | relativo (cantidad : Nat) (u : Unidad) (desde : Ancla)
  /-- «10 de diciembre de 1999» -/
  | fecha (f : Fecha)
  /-- «nueve de diciembre del dos mil uno» -/
  | fechaEnLetras (f : Fecha)
  /-- «año 1996» o «año mil novecientos noventa y cinco»: vence el 31/12. -/
  | finDeAnio (y : Nat) (enLetras : Bool)
  deriving Repr, DecidableEq

/-- Lo que la frase citada tiene que contener para este plazo. -/
def Plazo.texto : Plazo → Option Text
  | .relativo n u _ => (numeral n).map (· +++ law!" " +++ u.texto)
  | .fecha f => some (digitos f.dd +++ law!" de " +++ mesNombre f.mes +++ law!" de " +++ digitos f.anio)
  | .fechaEnLetras f => match numeral f.dd, numeral f.anio with
    | some d, some y => some (d +++ law!" de " +++ mesNombre f.mes +++ law!" del " +++ y)
    | _, _ => none
  | .finDeAnio y false => some (law!"año " +++ digitos y)
  | .finDeAnio y true => (numeral y).map (law!"año " +++ ·)

/-- Día en que vence. -/
def Plazo.vence : Plazo → Nat
  | .relativo n .dias a => dia a.fecha + n
  | .relativo n .meses a => dia (masMeses a.fecha n)
  | .relativo n .anios a => dia (masAnios a.fecha n)
  | .fecha f => dia f
  | .fechaEnLetras f => dia f
  | .finDeAnio y _ => dia (y * 10000 + 1231)

structure PlazoCitado where
  art : Article
  frase : Text
  plazo : Plazo

/-- La frase está en la transitoria y contiene el plazo escrito. -/
def PlazoCitado.ok (p : PlazoCitado) : Bool :=
  p.art.speaks p.frase && match p.plazo.texto with
    | some t => p.frase.contains t
    | none => false

def PlazoCitado.vence (p : PlazoCitado) : Nat := p.plazo.vence

def pT3 : PlazoCitado := ⟨t3, law!"dentro de los dieciocho meses de esta sanción", .relativo 18 .meses .sancion⟩
def pT4 : PlazoCitado := ⟨t4, law!"durarán hasta el nueve de diciembre del dos mil uno", .fechaEnLetras 20011209⟩
def pT5 : PlazoCitado := ⟨t5, law!"dentro de los dos meses anteriores al diez de diciembre del dos mil uno", .fechaEnLetras 20011210⟩
def pT6 : PlazoCitado := ⟨t6, law!"serán establecidos antes de la finalización del año 1996", .finDeAnio 1996 false⟩
def pT8 : PlazoCitado := ⟨t8, law!"caducará a los cinco años de la vigencia de esta disposición", .relativo 5 .anios .vigencia⟩
def pT10 : PlazoCitado := ⟨t10, law!"se extinguirá el 10 de diciembre de 1999", .fecha 19991210⟩
def pT11 : PlazoCitado := ⟨t11, law!"entrarán en vigencia a los cinco años de la sanción de esta reforma", .relativo 5 .anios .sancion⟩
def pT12 : PlazoCitado := ⟨t12, law!"entrarán en vigencia el 8 de julio de 1995", .fecha 19950708⟩
def pT13 : PlazoCitado := ⟨t13, law!"A partir de los trescientos sesenta días de la vigencia de esta reforma", .relativo 360 .dias .vigencia⟩
def pT15jefe : PlazoCitado := ⟨t15, law!"El jefe de Gobierno será elegido durante el año mil novecientos noventa y cinco", .finDeAnio 1995 true⟩
def pT15ley : PlazoCitado := ⟨t15, law!"deberá ser sancionada dentro del plazo de doscientos setenta días a partir de la vigencia", .relativo 270 .dias .vigencia⟩
def pT16 : PlazoCitado := ⟨t16, law!"el día 24 de agosto de 1994", .fecha 19940824⟩

def plazosCitados : List PlazoCitado := [pT3, pT4, pT5, pT6, pT8, pT10, pT11, pT12, pT13, pT15jefe, pT15ley, pT16]

/-- Cada frase está en su transitoria y contiene, escrito, el número que usa el cálculo. -/
theorem plazos_ok : plazosCitados.all (·.ok) = true := by decide +kernel

cite hasta_t6 : t6 says "hasta el dictado del mencionado régimen de coparticipación"
cite mientras_t7 : t7 says "mientras sea capital de la Nación"
/-- La novena no tiene plazo: se refiere al mandato del presidente de 1994. -/
cite sin_plazo_t9 : t9 says "El mandato del presidente en ejercicio al momento de sancionarse esta reforma deberá ser considerado como primer período"
cite evento_t14 : t14 says "al momento de instalarse el Consejo de la Magistratura"
cite hasta_t15 : t15 says "Hasta tanto se constituyan los poderes"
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
/-- El presidente en ejercicio en 1994 terminó su segundo mandato el 10/12/1999 sin
    poder volver a presentarse: la novena ya no tiene a quién aplicarse. -/
def mandato1994Terminado : Bool := true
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
  ("T3", [.obligacion pT3.vence (some (dia Hechos.ley24747))]),
  ("T4", [.hasta pT4.vence]),
  ("T5", [.obligacion pT5.vence (some (dia Hechos.senado2001))]),
  ("T6", [.obligacion pT6.vence (Hechos.coparticipacion.map dia),
          .hastaHecho Hechos.coparticipacion.isSome]),
  ("T7", [.mientras Hechos.capital]),
  ("T8", [.hasta (dia Hechos.finDelegacion)]),
  ("T9", [.hastaHecho Hechos.mandato1994Terminado]),
  ("T10", [.hasta pT10.vence]),
  ("T11", [.hasta pT11.vence]),
  ("T12", [.hasta pT12.vence]),
  ("T13", [.hasta pT13.vence]),
  ("T14", [.hastaHecho Hechos.consejoInstalado]),
  ("T15", [.hastaHecho Hechos.poderesCiudad,
           .obligacion pT15jefe.vence (some (dia Hechos.jefeGobierno)),
           .obligacion pT15ley.vence (some (dia Hechos.ley24588))]),
  ("T16", [.hasta pT16.vence]),
  ("T17", [.hastaHecho Hechos.textoOrdenado])
]

/-- Fecha de corte de este cálculo: 11 de diciembre de 2026. -/
def corte : Nat := dia 20261211

def estados (hoy : Nat) : List (String × Estado) := normas.map fun (id, ps) => (id, estado hoy ps)

def conEstado (hoy : Nat) (e : Estado) : List String :=
  (estados hoy).filterMap fun (id, e') => if e' == e then some id else none

/-! ## Teoremas -/


def Estado.nombre : Estado → String
  | .vigente => "vigente"
  | .agotada => "agotada"
  | .incumplida => "incumplida"

/-- El estado calculado de cada transitoria coincide con la etiqueta escrita a mano
    en `tools/hallazgos.py` (que llega a Lean como `Hallazgos.estadoTransitorias`). -/
theorem coincide_con_hallazgos :
    (estados corte).map (fun (i, e) => (i, e.nombre)) = Hallazgos.estadoTransitorias := by decide +kernel

/-- Los plazos calculados: la tercera vencía el 22/2/1996, la decimotercera el
    19/8/1995 y la ley del art. 129 el 21/5/1995. -/
theorem plazos_calculados :
    pT3.vence = dia 19960222 ∧ pT13.vence = dia 19950819 ∧
    pT15ley.vence = dia 19950521 ∧ pT11.vence = dia 19990822 := by decide +kernel

/-- Las agotadas calculadas son exactamente las que entran en el porcentaje de texto
    que ya no rige (`Hallazgos.transitoriasAgotadas`). -/
theorem agotadas_son_las_del_porcentaje :
    conEstado corte .agotada = Hallazgos.transitoriasAgotadas.map (·.id) := by decide +kernel

/-- La única obligación vencida sin cumplir es la de la sexta (coparticipación). -/
theorem solo_la_sexta_incumplida : conEstado corte .incumplida = ["T6"] := by decide +kernel

/-- Dos transitorias se cumplieron tarde: la tercera (iniciativa popular) y la
    decimoquinta (jefe de Gobierno y ley de garantías de la Ciudad, las dos tarde). -/
theorem cumplidas_tarde :
    normas.filterMap (fun (id, ps) => if ps.any tardia then some id else none) = ["T3", "T15"] ∧
    ((normas.lookup "T15").getD []).countP tardia = 2 := by decide +kernel

/-- **La sexta depende de un hecho, no de una etiqueta.** Si se sancionara la ley de
    coparticipación, la sexta pasaría a agotada (cumplida tarde) sin tocar nada más. -/
theorem sexta_si_hubiera_ley (d : Nat) :
    estado corte [.obligacion (dia 19961231) (some d), .hastaHecho true] = .agotada := by
  simp [estado, Parte.estado]

/-- Sin la prórroga legal la octava se habría agotado el 24/8/1999; con ella, en 2010.
    Agotada en ambos casos. -/
theorem octava_con_o_sin_prorroga :
    estado corte [.hasta pT8.vence] = .agotada ∧
    estado corte [.hasta (dia Hechos.finDelegacion)] = .agotada := by decide +kernel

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

theorem fechas_antes_de_2011 : ∀ n ∈ normas, ∀ p ∈ n.2, p.fecha < dia 20110101 := by decide +kernel

theorem estable (hoy : Nat) (h : dia 20110101 ≤ hoy) : estados hoy = estados corte := by
  unfold estados
  apply List.map_congr_left
  intro n hn
  have hc : dia 20110101 ≤ corte := by decide +kernel
  have : n.2.map (·.estado hoy) = n.2.map (·.estado corte) :=
    List.map_congr_left fun p hp =>
      Parte.estado_estable p hoy corte (by have := fechas_antes_de_2011 n hn p hp; omega)
        (by have := fechas_antes_de_2011 n hn p hp; omega)
  simp only [estado, this]

end Argen.Reglas.Transitorias
