import ArgenLEAN.Kernel.Text
/-!
# Disposiciones de la Constitución Nacional

Texto vigente: sancionado por la Convención Nacional Constituyente (Santa Fe,
22-08-1994), publicado con la Ley 24.430 (BO 10-01-1995). A diferencia de
chiLEAN no hay (todavía) historial de reformas: cada disposición guarda un solo
texto. El historial 1853/60/66/98/1957/1994 es una fase posterior.
-/

namespace Argen

/-- Parte de la Constitución a la que pertenece una disposición. -/
inductive Parte where
  | preambulo
  | primera      -- Primera Parte: arts. 1–43
  | segunda      -- Segunda Parte, Autoridades de la Nación: arts. 44–129
  | transitoria  -- Disposiciones transitorias Primera–Decimoséptima
  deriving Repr, DecidableEq

structure Article where
  /-- "1", "14bis", "75", "T6", "Preambulo" -/
  id : String
  title : String
  parte : Parte
  /-- Título / sección / capítulo, p. ej. "Segunda Parte · Título I · Sección I · Capítulo V". -/
  seccion : String
  text : Text

/-- Día de sanción (yyyymmdd). -/
def sancion : Nat := 19940822
/-- Publicación del texto oficial (Ley 24.430). -/
def publicacion : Nat := 19950110

end Argen
