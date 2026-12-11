/-!
# Cantidad de diputados (art. 45)

"El número de representantes será de uno por cada treinta y tres mil habitantes o
fracción que no baje de dieciséis mil quinientos. Después de la realización de
cada censo, el Congreso fijará la representación con arreglo al mismo, pudiendo
aumentar pero no disminuir la base expresada para cada diputado."

La Cámara tiene 257 bancas desde 1983. Las fijó la Ley 22.847 (gobierno de facto,
BO 14-07-1983) sobre el censo de 1980: un diputado cada 161 000 habitantes o
fracción no menor de 80 500, más tres por distrito, con un mínimo de cinco. Es
decir, la base del art. 45 ya se aumentó, como el artículo permite; lo que no se
hizo es actualizar la representación después de los censos posteriores.

`segunLetra` aplica la base *original* de 33 000. Su resultado (1395) muestra
cuánto se apartó la base vigente de la de 1853, no un número que la Constitución
exija hoy.

Población del censo 2022 (INDEC, resultados provisionales): 46 044 703.
-/

namespace Argen.Diputados

def base : Nat := 33000
def fraccion : Nat := 16500

/-- Diputados de un distrito con `h` habitantes según la letra del art. 45. -/
def segunLetra (h : Nat) : Nat := h / base + (if h % base ≥ fraccion then 1 else 0)

def poblacion2022 : Nat := 46044703
def bancas : Nat := 257

/-- Con la base original de 33 000 y todo el país como un solo distrito, da 1395. -/
theorem letra_total : segunLetra poblacion2022 = 1395 := by decide

/-- La Cámara real tiene menos de un quinto de eso. -/
theorem fraccion_real : 5 * bancas < segunLetra poblacion2022 := by decide

/-- Habitantes por diputado hoy: más de 179 000, contra la base de 33 000. -/
theorem habitantes_por_banca : poblacion2022 / bancas = 179162 := by decide

/-- Con la población de 2022, 257 bancas equivalen a una base de unos 179 000
    habitantes por diputado (sin contar los tres fijos por distrito de la Ley 22.847). -/
theorem base_implicita : segunLetra poblacion2022 > bancas ∧ poblacion2022 / 179162 = bancas := by
  decide

end Argen.Diputados
