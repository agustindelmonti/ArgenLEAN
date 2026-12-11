/-!
# Cantidad de diputados (art. 45)

"El número de representantes será de uno por cada treinta y tres mil habitantes o
fracción que no baje de dieciséis mil quinientos. Después de la realización de
cada censo, el Congreso fijará la representación con arreglo al mismo, pudiendo
aumentar pero no disminuir la base expresada para cada diputado."

La Cámara tiene 257 bancas desde 1983, fijadas por el decreto-ley 22.847 sobre
el censo de 1980. Ninguna ley posterior al censo actualizó la representación.

Población del censo 2022 (INDEC, resultados provisionales): 46 044 703.
-/

namespace Argen.Diputados

def base : Nat := 33000
def fraccion : Nat := 16500

/-- Diputados de un distrito con `h` habitantes según la letra del art. 45. -/
def segunLetra (h : Nat) : Nat := h / base + (if h % base ≥ fraccion then 1 else 0)

def poblacion2022 : Nat := 46044703
def bancas : Nat := 257

/-- Aun sumando todo el país como un solo distrito, la letra da 1395 diputados. -/
theorem letra_total : segunLetra poblacion2022 = 1395 := by decide

/-- La Cámara real tiene menos de un quinto de eso. -/
theorem fraccion_real : 5 * bancas < segunLetra poblacion2022 := by decide

/-- Habitantes por diputado hoy: más de 179 000, contra la base de 33 000. -/
theorem habitantes_por_banca : poblacion2022 / bancas = 179162 := by decide

/-- La base que justificaría 257 bancas es de unos 179 000 habitantes: el Congreso
    puede aumentar la base (el art. 45 lo permite), pero nunca lo hizo por ley. -/
theorem base_implicita : segunLetra poblacion2022 > bancas ∧ poblacion2022 / 179162 = bancas := by
  decide

end Argen.Diputados
