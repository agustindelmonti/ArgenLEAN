/-!
# Reelección (art. 90)

"El presidente y vicepresidente duran en sus funciones el término de cuatro años y
podrán ser reelegidos o sucederse recíprocamente por un solo período consecutivo.
Si han sido reelectos o se han sucedido recíprocamente no pueden ser elegidos
para ninguno de ambos cargos, sino con el intervalo de un período."

Una carrera es una lista de períodos: `true` si la persona ejerce la presidencia
o la vicepresidencia. Que la vicepresidencia cuente igual que la presidencia
("sucederse recíprocamente") es una decisión de modelado, no algo que se
deduzca: el modelo no distingue los dos cargos. La regla prohíbe tres períodos
consecutivos y nada más: no hay tope total.
-/

namespace Argen.Reeleccion

def legal : List Bool → Bool
  | true :: true :: true :: _ => false
  | _ :: rest => legal rest
  | [] => true

def periodos (c : List Bool) : Nat := c.countP id

/-- Todas las carreras de `n` períodos. -/
def todas : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => (todas n).flatMap (fun c => [true :: c, false :: c])

/-- Máximo de períodos ejercidos legalmente en una carrera de `n` períodos. -/
def maximo (n : Nat) : Nat :=
  ((todas n).filter legal).foldl (fun m c => max m (periodos c)) 0

/-- Dos mandatos, descanso, dos mandatos, descanso... -/
def patron : Nat → List Bool
  | 0 => []
  | n + 1 => (match n % 3 with | 2 => false | _ => true) :: patron n

theorem tres_seguidos_prohibido : legal [true, true, true] = false := by decide
theorem dos_y_vuelve : legal [true, true, false, true, true] = true := by decide

/-- En 40 años (10 períodos) se pueden ejercer 7 períodos: 28 años. -/
theorem diez_periodos_siete : maximo 10 = 7 := by decide +kernel

/-- La cota exacta es `n - n / 3`, verificada por búsqueda exhaustiva sobre todas
    las carreras posibles para cada `n ≤ 10`. No está probada para todo `n`. -/
theorem cota_exhaustiva : (List.range 11).all (fun n => maximo n == n - n / 3) = true := by
  decide +kernel

/-- El patrón "dos y descanso" es legal y alcanza la cota, comprobado para `n ≤ 30`. -/
theorem patron_optimo : (List.range 31).all
    (fun n => legal (patron n) && periodos (patron n) == n - n / 3) = true := by
  decide +kernel

end Argen.Reeleccion
