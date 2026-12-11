import ArgenLEAN.Kernel.Syntax
import ArgenLEAN.Kernel.Search
/-!
# Segunda Parte · Título Primero · Sección Cuarta · Del Ministerio Público

Texto oficial de InfoLEG (Ley 24.430), generado por `tools/gen_lean.py`.
No editar a mano.
-/

namespace Argen

def a120 : Article where
  id := "120"
  title := "Artículo 120"
  parte := .segunda
  seccion := "Sección Cuarta: Del Ministerio Público"
  text := law!"Artículo 120.- El Ministerio Público es un órgano independiente con autonomía funcional y autarquía financiera que tiene por función promover la actuación de la justicia en defensa de la legalidad de los intereses generales de la sociedad en coordinación con las demás autoridades de la República.\nEstá integrado por un procurador general de la Nación y un defensor general de la Nación y los demás miembros que la ley establezca.\nSus miembros gozan de inmunidades funcionales e intangibilidad de remuneraciones."

def bloqueMinisterioPublico : List Article := [a120]

theorem bloqueMinisterioPublico_wf : bloqueMinisterioPublico.all (fun a => decide a.text.Wf) = true := by decide +kernel

theorem bloqueMinisterioPublico_bytes : (bloqueMinisterioPublico.map (·.text.len)).sum = 526 := by decide +kernel

end Argen
