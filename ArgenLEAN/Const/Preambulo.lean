import ArgenLEAN.Kernel.Syntax
import ArgenLEAN.Kernel.Search
/-!
# Preámbulo

Texto oficial de InfoLEG (Ley 24.430), generado por `tools/gen_lean.py`.
No editar a mano.
-/

namespace Argen

def preambulo : Article where
  id := "Preambulo"
  title := "Preámbulo"
  parte := .preambulo
  seccion := "Preámbulo"
  text := law!"Nos los representantes del pueblo de la Nación Argentina, reunidos en Congreso General Constituyente por voluntad y elección de las provincias que la componen, en cumplimiento de pactos preexistentes, con el objeto de constituir la unión nacional, afianzar la justicia, consolidar la paz interior, proveer a la defensa común, promover el bienestar general, y asegurar los beneficios de la libertad, para nosotros, para nuestra posteridad, y para todos los hombres del mundo que quieran habitar en el suelo argentino: invocando la protección de Dios, fuente de toda razón y justicia: ordenamos, decretamos y establecemos esta Constitución, para la Nación Argentina."

def bloquePreambulo : List Article := [preambulo]

theorem bloquePreambulo_wf : bloquePreambulo.all (fun a => decide a.text.Wf) = true := by decide +kernel

theorem bloquePreambulo_bytes : (bloquePreambulo.map (·.text.len)).sum = 672 := by decide +kernel

end Argen
