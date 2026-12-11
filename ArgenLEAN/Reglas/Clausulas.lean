import ArgenLEAN.Const
import ArgenLEAN.Kernel.Cite
import ArgenLEAN.Reglas.Umbral
/-!
# Mayorías especiales: de la frase al umbral

Generado por `tools/hallazgos.py`. Cada cláusula tiene la frase tal cual está en la
Constitución (y su inciso, si lo tiene) y el umbral que nosotros leímos en ella.
Tres teoremas atan las dos cosas:

- `citadas`: cada frase está en su artículo o inciso (si cambia el texto, no compila);
- `leidas`: `clasificar`, un lector chico escrito en Lean, saca de cada frase el mismo
  umbral que escribimos a mano (si una frase dijera «tres quintos», no compila);
- los modelos de `Model/` toman sus umbrales de acá (ver `Reglas/Conexion.lean`).

`clasificar` reconoce palabras clave, no entiende castellano: «dos tercios» y «dos
terceras partes» dan lo mismo; «totalidad», «total» (y la errata «totalidad da los
miembros») también. Una redacción que no use esas palabras no se reconoce: el build
falla y hay que ampliar el lector a la vista.
-/

namespace Argen.Reglas

open Argen

/-- La fracción que pide una frase de mayoría. -/
def fraccionDe (q : Text) : Option Fraccion :=
  if q.contains law!"dos tercios" || q.contains law!"dos terceras partes" then some .dosTercios
  else if q.contains law!"mayoría absoluta" || q.contains law!"mayoría de uno sobre la mitad" then some .mitad
  else none

/-- Sobre qué se cuenta. El orden importa: «la totalidad de los miembros presentes» no aparece. -/
def baseDe (q : Text) : Option Base :=
  if q.contains law!"totalidad" || q.contains law!"del total" then some .totalidad
  else if q.contains law!"presentes" then some .presentes
  else if q.contains law!"votos" then some .votos
  else if q.contains law!"miembros" then some .miembros
  else none

def clasificar (q : Text) : Option Umbral :=
  match fraccionDe q, baseDe q with
  | some f, some b => some ⟨f, b⟩
  | _, _ => none

structure Clausula where
  que : String
  art : Article
  inciso : Option Nat
  frase : Text
  umbral : Umbral

def Clausula.citada (c : Clausula) : Bool :=
  match c.inciso with
  | some k => c.art.incSpeaks k c.frase
  | none => c.art.speaks c.frase

def Clausula.leida (c : Clausula) : Bool := clasificar c.frase == some c.umbral

namespace Clausulas

/-- Declarar la necesidad de reforma (art. 30). -/
def a30 : Clausula := ⟨"Declarar la necesidad de reforma", Argen.a30, none, law!"dos terceras partes, al menos, de sus miembros", ⟨.dosTercios, .miembros⟩⟩

/-- Ley de iniciativa popular (art. 39). -/
def a39 : Clausula := ⟨"Ley de iniciativa popular", Argen.a39, none, law!"mayoría absoluta de la totalidad de los miembros de cada Cámara", ⟨.mitad, .totalidad⟩⟩

/-- Ley de consulta popular (art. 40). -/
def a40 : Clausula := ⟨"Ley de consulta popular", Argen.a40, none, law!"mayoría absoluta de la totalidad de los miembros de cada Cámara", ⟨.mitad, .totalidad⟩⟩

/-- Acusar en juicio político (art. 53). -/
def a53 : Clausula := ⟨"Acusar en juicio político", Argen.a53, none, law!"dos terceras partes de sus miembros presentes", ⟨.dosTercios, .presentes⟩⟩

/-- Condenar en juicio político (art. 59). -/
def a59 : Clausula := ⟨"Condenar en juicio político", Argen.a59, none, law!"dos tercios de los miembros presentes", ⟨.dosTercios, .presentes⟩⟩

/-- Corregir, remover o excluir a un legislador (art. 66). -/
def a66 : Clausula := ⟨"Corregir, remover o excluir a un legislador", Argen.a66, none, law!"dos tercios de votos", ⟨.dosTercios, .votos⟩⟩

/-- Aceptar la renuncia de un legislador (art. 66). -/
def a66_2 : Clausula := ⟨"Aceptar la renuncia de un legislador", Argen.a66, none, law!"mayoría de uno sobre la mitad de los presentes", ⟨.mitad, .presentes⟩⟩

/-- Suspender a un legislador querellado (art. 70). -/
def a70 : Clausula := ⟨"Suspender a un legislador querellado", Argen.a70, none, law!"dos tercios de votos", ⟨.dosTercios, .votos⟩⟩

/-- Ley convenio de coparticipación (art. 75 inc. 2). -/
def a75i2 : Clausula := ⟨"Ley convenio de coparticipación", Argen.a75, some 2, law!"mayoría absoluta de la totalidad de los miembros de cada Cámara", ⟨.mitad, .totalidad⟩⟩

/-- Asignaciones específicas de recursos coparticipables (art. 75 inc. 3). -/
def a75i3 : Clausula := ⟨"Asignaciones específicas de recursos coparticipables", Argen.a75, some 3, law!"por ley especial aprobada por la mayoría absoluta de la totalidad de los miembros de cada Cámara", ⟨.mitad, .totalidad⟩⟩

/-- Denunciar un tratado con jerarquía constitucional (art. 75 inc. 22). -/
def a75i22 : Clausula := ⟨"Denunciar un tratado con jerarquía constitucional", Argen.a75, some 22, law!"previa aprobación de las dos terceras partes de la totalidad de los miembros de cada Cámara", ⟨.dosTercios, .totalidad⟩⟩

/-- Dar jerarquía constitucional a otro tratado de derechos humanos (art. 75 inc. 22). -/
def a75i22_2 : Clausula := ⟨"Dar jerarquía constitucional a otro tratado de derechos humanos", Argen.a75, some 22, law!"dos terceras partes de la totalidad de los miembros de cada Cámara para gozar de la jerarquía constitucional", ⟨.dosTercios, .totalidad⟩⟩

/-- Aprobar un tratado de integración latinoamericano (art. 75 inc. 24). -/
def a75i24 : Clausula := ⟨"Aprobar un tratado de integración latinoamericano", Argen.a75, some 24, law!"con Estados de Latinoamérica requerirá la mayoría absoluta de la totalidad de los miembros de cada Cámara", ⟨.mitad, .totalidad⟩⟩

/-- Tratado de integración con otros Estados, 1.er paso (art. 75 inc. 24). -/
def a75i24_2 : Clausula := ⟨"Tratado de integración con otros Estados, 1.er paso", Argen.a75, some 24, law!"mayoría absoluta de los miembros presentes de cada Cámara", ⟨.mitad, .presentes⟩⟩

/-- Tratado de integración con otros Estados, 2.º paso (art. 75 inc. 24). -/
def a75i24_3 : Clausula := ⟨"Tratado de integración con otros Estados, 2.º paso", Argen.a75, some 24, law!"mayoría absoluta de la totalidad de los miembros de cada Cámara, después de ciento veinte días", ⟨.mitad, .totalidad⟩⟩

/-- Denunciar un tratado de integración (art. 75 inc. 24). -/
def a75i24_4 : Clausula := ⟨"Denunciar un tratado de integración", Argen.a75, some 24, law!"mayoría absoluta de la totalidad da los miembros de cada Cámara", ⟨.mitad, .totalidad⟩⟩

/-- Leyes electorales y de partidos políticos (art. 77). -/
def a77 : Clausula := ⟨"Leyes electorales y de partidos políticos", Argen.a77, none, law!"mayoría absoluta del total de los miembros de las Cámaras", ⟨.mitad, .totalidad⟩⟩

/-- Delegar en comisión la aprobación en particular (art. 79). -/
def a79 : Clausula := ⟨"Delegar en comisión la aprobación en particular", Argen.a79, none, law!"puede delegar en sus comisiones la aprobación en particular del proyecto, con el voto de la mayoría absoluta del total de sus miembros", ⟨.mitad, .totalidad⟩⟩

/-- Aprobación en particular en comisión (art. 79). -/
def a79_2 : Clausula := ⟨"Aprobación en particular en comisión", Argen.a79, none, law!"La aprobación en comisión requerirá el voto de la mayoría absoluta del total de sus miembros", ⟨.mitad, .totalidad⟩⟩

/-- Revisora e insistencia de origen (art. 81). -/
def a81 : Clausula := ⟨"Revisora e insistencia de origen", Argen.a81, none, law!"mayoría absoluta de los presentes", ⟨.mitad, .presentes⟩⟩

/-- Revisora e insistencia de origen (agravada) (art. 81). -/
def a81_2 : Clausula := ⟨"Revisora e insistencia de origen (agravada)", Argen.a81, none, law!"dos terceras partes de los presentes", ⟨.dosTercios, .presentes⟩⟩

/-- Insistir contra el veto (art. 83). -/
def a83 : Clausula := ⟨"Insistir contra el veto", Argen.a83, none, law!"mayoría de dos tercios de votos", ⟨.dosTercios, .votos⟩⟩

/-- Ley de la Auditoría General de la Nación (art. 85). -/
def a85 : Clausula := ⟨"Ley de la Auditoría General de la Nación", Argen.a85, none, law!"mayoría absoluta de los miembros de cada Cámara", ⟨.mitad, .miembros⟩⟩

/-- Designar y remover al Defensor del Pueblo (art. 86). -/
def a86 : Clausula := ⟨"Designar y remover al Defensor del Pueblo", Argen.a86, none, law!"dos terceras partes de los miembros presentes de cada una de las Cámaras", ⟨.dosTercios, .presentes⟩⟩

/-- Ley de trámite de los DNU (art. 99 inc. 3). -/
def a99i3 : Clausula := ⟨"Ley de trámite de los DNU", Argen.a99, some 3, law!"mayoría absoluta de la totalidad de los miembros de cada Cámara", ⟨.mitad, .totalidad⟩⟩

/-- Acuerdo del Senado para jueces de la Corte (art. 99 inc. 4). -/
def a99i4 : Clausula := ⟨"Acuerdo del Senado para jueces de la Corte", Argen.a99, some 4, law!"dos tercios de sus miembros presentes", ⟨.dosTercios, .presentes⟩⟩

/-- Interpelar al jefe de gabinete para una moción de censura (art. 101). -/
def a101 : Clausula := ⟨"Interpelar al jefe de gabinete para una moción de censura", Argen.a101, none, law!"mayoría absoluta de la totalidad de los miembros de cualquiera de las Cámaras", ⟨.mitad, .totalidad⟩⟩

/-- Remover al jefe de gabinete (art. 101). -/
def a101_2 : Clausula := ⟨"Remover al jefe de gabinete", Argen.a101, none, law!"mayoría absoluta de los miembros de cada una de las Cámaras", ⟨.mitad, .miembros⟩⟩

/-- Ley del Consejo de la Magistratura (art. 114). -/
def a114 : Clausula := ⟨"Ley del Consejo de la Magistratura", Argen.a114, none, law!"mayoría absoluta de la totalidad de los miembros de cada Cámara", ⟨.mitad, .totalidad⟩⟩

end Clausulas

def clausulas : List Clausula := [Clausulas.a30, Clausulas.a39, Clausulas.a40, Clausulas.a53, Clausulas.a59, Clausulas.a66, Clausulas.a66_2, Clausulas.a70, Clausulas.a75i2, Clausulas.a75i3, Clausulas.a75i22, Clausulas.a75i22_2, Clausulas.a75i24, Clausulas.a75i24_2, Clausulas.a75i24_3, Clausulas.a75i24_4, Clausulas.a77, Clausulas.a79, Clausulas.a79_2, Clausulas.a81, Clausulas.a81_2, Clausulas.a83, Clausulas.a85, Clausulas.a86, Clausulas.a99i3, Clausulas.a99i4, Clausulas.a101, Clausulas.a101_2, Clausulas.a114]

/-- Cada frase está en su artículo o inciso. -/
theorem citadas : clausulas.all (·.citada) = true := by decide +kernel

/-- El lector `clasificar` saca de cada frase el umbral que escribimos a mano. -/
theorem leidas : clausulas.all (·.leida) = true := by decide +kernel

theorem cuantas : clausulas.length = 29 := by decide

/-- Lo que lee `clasificar` en las 29 frases da 7 umbrales distintos. El conteo es sobre la salida
    del lector, no sobre el campo escrito a mano (que `leidas` ya iguala al del lector). -/
theorem umbrales_distintos : (clausulas.filterMap (clasificar ·.frase)).eraseDups.length = 7 := by decide +kernel

/-! ## Cobertura

La lista de cláusulas es nuestra. Este teorema no prueba que esté completa frase por frase,
pero sí que ninguna disposición que diga «mayoría», «tercios» o «terceras» quedó afuera sin
motivo: o tiene al menos una cláusula, o está en `noClasificadas`. No detecta una segunda
mayoría dentro de un artículo que ya tiene una, ni remisiones como «por igual mayoría» (art. 83)
o «con igual número de votos» (art. 79), que no se clasifican. -/

def palabrasMayoria : List Text := [law!"mayoría", law!"tercios", law!"terceras"]

/-- Disposiciones que mencionan una mayoría pero no fijan un umbral de votación, con el motivo. -/
def noClasificadas : List (String × String) := [
  ("64", "«mayoría absoluta de sus miembros» es el quórum para sesionar, no un umbral de votación")]

theorem cobertura : (constitution.filter (fun a => palabrasMayoria.any a.speaks)).all
    (fun a => clausulas.any (·.art.id == a.id) || noClasificadas.any (·.1 == a.id)) = true := by
  decide +kernel

/-- Las que dicen «miembros» sin aclarar si son los presentes o la totalidad. -/
theorem sin_calificar : (clausulas.filter (·.umbral.base == .miembros)).map (·.art.id) = ["30", "85", "101"] := by decide

end Argen.Reglas
