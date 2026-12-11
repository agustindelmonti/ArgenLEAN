/-!
# Estado de sitio sin techo (arts. 23, 61, 75 inc. 29, 99 inc. 16)

El estado de sitio se declara "por un término limitado" (art. 99 inc. 16) y lo
declara o aprueba el Congreso. La Constitución no fija ningún número: ni días
por declaración, ni cantidad de prórrogas, ni duración total (esto es lectura del
texto; el kernel solo comprueba que los arts. 23 y 61 no dicen «días»).

El modelo no tiene ninguna restricción, porque la letra no da una cota numérica:
el teorema muestra que, así, cualquier horizonte se cubre con declaraciones
finitas. Si «término limitado» tiene un límite, viene de la interpretación
(razonabilidad, control judicial), que el modelo no representa.
-/

namespace Argen.EstadoSitio

/-- Una sucesión de declaraciones, cada una con su término en días (> 0). -/
def total (ds : List Nat) : Nat := ds.foldr (· + ·) 0

def legales (ds : List Nat) : Bool := ds.all (· > 0)

/-- Para cualquier horizonte `h`, hay una sucesión legal de declaraciones de 30
    días que lo cubre. -/
theorem sin_techo (h : Nat) : ∃ ds, legales ds = true ∧ total ds ≥ h := by
  refine ⟨List.replicate h 30, ?_, ?_⟩
  · simp [legales, List.all_replicate]
  · induction h with
    | zero => simp [total]
    | succ n ih => simp [total, List.replicate_succ] at *; omega

end Argen.EstadoSitio
