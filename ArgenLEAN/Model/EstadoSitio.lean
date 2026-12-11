/-!
# Estado de sitio sin techo (arts. 23, 61, 75 inc. 29, 99 inc. 16)

El estado de sitio se declara "por un término limitado" (art. 99 inc. 16) y lo
declara o aprueba el Congreso. La Constitución no fija ningún número: ni días
por declaración, ni cantidad de prórrogas, ni duración total. El modelo lo
muestra: cualquier horizonte se alcanza con declaraciones sucesivas de término
finito, cada una legal por separado.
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
