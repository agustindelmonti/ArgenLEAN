import ArgenLEAN.Kernel.Syntax
import ArgenLEAN.Kernel.Search
/-!
# Segunda Parte · Título Segundo · Gobiernos de Provincia

Texto oficial de InfoLEG (Ley 24.430), generado por `tools/gen_lean.py`.
No editar a mano.
-/

namespace Argen

def a121 : Article where
  id := "121"
  title := "Artículo 121"
  parte := .segunda
  seccion := "Segunda Parte · Título Segundo: Gobiernos de provincia"
  text := law!"Artículo 121.- Las provincias conservan todo el poder no delegado por esta Constitución al Gobierno federal, y el que expresamente se hayan reservado por pactos especiales al tiempo de su incorporación."

def a122 : Article where
  id := "122"
  title := "Artículo 122"
  parte := .segunda
  seccion := "Segunda Parte · Título Segundo: Gobiernos de provincia"
  text := law!"Artículo 122.- Se dan sus propias instituciones locales y se rigen por ellas. Eligen sus gobernadores, sus legisladores y demás funcionarios de provincia, sin intervención del Gobierno federal."

def a123 : Article where
  id := "123"
  title := "Artículo 123"
  parte := .segunda
  seccion := "Segunda Parte · Título Segundo: Gobiernos de provincia"
  text := law!"Artículo 123.- Cada provincia dicta su propia constitución, conforme a lo dispuesto por el Artículo 5° asegurando la autonomía municipal y reglando su alcance y contenido en el orden institucional, político, administrativo, económico y financiero."

def a124 : Article where
  id := "124"
  title := "Artículo 124"
  parte := .segunda
  seccion := "Segunda Parte · Título Segundo: Gobiernos de provincia"
  text := law!"Artículo 124.- Las provincias podrán crear regiones para el desarrollo económico y social y establecer órganos con facultades para el cumplimiento de sus fines y podrán también celebrar convenios internacionales en tanto no sean incompatibles con la política exterior de la Nación y no afecten las facultades delegadas al Gobierno federal o el crédito público de la Nación; con conocimiento del Congreso Nacional. La ciudad de Buenos Aires tendrá el régimen que se establezca a tal efecto.\nCorresponde a las provincias el dominio originario de los recursos naturales existentes en su territorio."

def a125 : Article where
  id := "125"
  title := "Artículo 125"
  parte := .segunda
  seccion := "Segunda Parte · Título Segundo: Gobiernos de provincia"
  text := law!"Artículo 125.- Las provincias pueden celebrar tratados parciales para fines de administración de justicia, de intereses económicos y trabajos de utilidad común, con conocimiento del Congreso Federal; y promover su industria, la inmigración, la construcción de ferrocarriles y canales navegables, la colonización de tierras de propiedad provincial, la introducción y establecimiento de nuevas industrias, la importación de capitales extranjeros y la exploración de sus ríos, por leyes protectoras de estos fines, y con sus recursos propios.\nLas provincias y la ciudad de Buenos Aires pueden conservar organismos de seguridad social para los empleados públicos y los profesionales; y promover el progreso económico, el desarrollo humano, la generación de empleo, la educación, la ciencia, el conocimiento y la cultura."

def a126 : Article where
  id := "126"
  title := "Artículo 126"
  parte := .segunda
  seccion := "Segunda Parte · Título Segundo: Gobiernos de provincia"
  text := law!"Artículo 126.- Las provincias no ejercen el poder delegado a la Nación. No pueden celebrar tratados parciales de carácter político; ni expedir leyes sobre comercio, o navegación interior o exterior; ni establecer aduanas provinciales; ni acuñar moneda; ni establecer bancos con facultad de emitir billetes, sin autorización del Congreso Federal; ni dictar los Códigos Civil, Comercial, Penal y de Minería, después que el Congreso los haya sancionado; ni dictar especialmente leyes sobre ciudadanía y naturalización, bancarrotas, falsificación de moneda o documentos del Estado; ni establecer derechos de tonelaje; ni armar buques de guerra o levantar ejércitos, salvo el caso de invasión exterior o de un peligro tan inminente que no admita dilación dando luego cuenta al Gobierno federal; ni nombrar o recibir agentes extranjeros."

def a127 : Article where
  id := "127"
  title := "Artículo 127"
  parte := .segunda
  seccion := "Segunda Parte · Título Segundo: Gobiernos de provincia"
  text := law!"Artículo 127.- Ninguna provincia puede declarar, ni hacer la guerra a otra provincia. Sus quejas deben ser sometidas a la Corte Suprema de Justicia y dirimidas por ella. Sus hostilidades de hecho son actos de guerra civil, calificados de sedición o asonada, que el Gobierno federal debe sofocar y reprimir conforme a la ley."

def a128 : Article where
  id := "128"
  title := "Artículo 128"
  parte := .segunda
  seccion := "Segunda Parte · Título Segundo: Gobiernos de provincia"
  text := law!"Artículo 128.- Los gobernadores de provincia son agentes naturales del Gobierno federal para hacer cumplir la Constitución y las leyes de la Nación."

def a129 : Article where
  id := "129"
  title := "Artículo 129"
  parte := .segunda
  seccion := "Segunda Parte · Título Segundo: Gobiernos de provincia"
  text := law!"Artículo 129.- La ciudad de Buenos Aires tendrá un régimen de Gobierno autónomo con facultades propias de legislación y jurisdicción, y su jefe de gobierno será elegido directamente por el pueblo de la ciudad.\nUna ley garantizará los intereses del Estado nacional mientras la ciudad de Buenos Aires sea capital de la Nación.\nEn el marco de lo dispuesto en este artículo, el Congreso de la Nación convocará a los habitantes de la ciudad de Buenos Aires para que, mediante los representantes que elijan a ese efecto, dicten el Estatuto Organizativo de sus instituciones."

def bloqueProvincias : List Article := [a121, a122, a123, a124, a125, a126, a127, a128, a129]

theorem bloqueProvincias_wf : bloqueProvincias.all (fun a => decide a.text.Wf) = true := by decide +kernel

theorem bloqueProvincias_bytes : (bloqueProvincias.map (·.text.len)).sum = 3998 := by decide +kernel

end Argen
