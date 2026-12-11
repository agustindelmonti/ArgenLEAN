import ArgenLEAN.Kernel.Syntax
import ArgenLEAN.Kernel.Search
/-!
# Segunda Parte · Título Primero · Sección Tercera · Del Poder Judicial

Texto oficial de InfoLEG (Ley 24.430), generado por `tools/gen_lean.py`.
No editar a mano.
-/

namespace Argen

def a108 : Article where
  id := "108"
  title := "Artículo 108"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Primero: De su naturaleza y duración"
  text := law!"Artículo 108.- El Poder Judicial de la Nación será ejercido por una Corte Suprema de Justicia, y por los demás tribunales inferiores que el Congreso estableciere en el territorio de la Nación."

def a109 : Article where
  id := "109"
  title := "Artículo 109"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Primero: De su naturaleza y duración"
  text := law!"Artículo 109.- En ningún caso el presidente de la Nación puede ejercer funciones judiciales, arrogarse el conocimiento de causas pendientes o restablecer las fenecidas."

def a110 : Article where
  id := "110"
  title := "Artículo 110"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Primero: De su naturaleza y duración"
  text := law!"Artículo 110.- Los jueces de la Corte Suprema y de los tribunales inferiores de la Nación conservarán sus empleos mientras dure su buena conducta, y recibirán por sus servicios una compensación que determinará la ley, y que no podrá ser disminuida en manera alguna, mientras permaneciesen en sus funciones."

def a111 : Article where
  id := "111"
  title := "Artículo 111"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Primero: De su naturaleza y duración"
  text := law!"Artículo 111.- Ninguno podrá ser miembro de la Corte Suprema de Justicia, sin ser abogado de la Nación con ocho años de ejercicio, y tener las calidades requeridas para ser senador."

def a112 : Article where
  id := "112"
  title := "Artículo 112"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Primero: De su naturaleza y duración"
  text := law!"Artículo 112.- En la primera instalación de la Corte Suprema, los individuos nombrados prestarán juramento en manos del Presidente de la Nación, de desempeñar sus obligaciones, administrando justicia bien y legalmente, y en conformidad a lo que prescribe la Constitución. En lo sucesivo lo prestarán ante el presidente de la misma Corte."

def a113 : Article where
  id := "113"
  title := "Artículo 113"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Primero: De su naturaleza y duración"
  text := law!"Artículo 113.- La Corte Suprema dictará su reglamento interior y nombrará a sus empleados."

def a114 : Article where
  id := "114"
  title := "Artículo 114"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Primero: De su naturaleza y duración"
  text := law!"Artículo 114.- El Consejo de la Magistratura, regulado por una ley especial sancionada por la mayoría absoluta de la totalidad de los miembros de cada Cámara, tendrá a su cargo la selección de los magistrados y la administración del Poder Judicial.\nEl Consejo será integrado periódicamente de modo que se procure el equilibrio entre la representación de los órganos políticos resultantes de la elección popular, de los jueces de todas las instancias y de los abogados de la matrícula federal. Será integrado, asimismo, por otras personas del ámbito académico y científico, en el número y la forma que indique la ley.\nSerán sus atribuciones:\n1. Seleccionar mediante concursos públicos los postulantes a las magistraturas inferiores.\n2. Emitir propuestas en ternas vinculantes, para el nombramiento de los magistrados de los tribunales inferiores.\n3. Administrar los recursos y ejecutar el presupuesto que la ley asigne a la administración de justicia.\n4. Ejercer facultades disciplinarias sobre magistrados.\n5. Decidir la apertura del procedimiento de remoción de magistrados, en su caso ordenar la suspensión, y formular la acusación correspondiente.\n6. Dictar los reglamentos relacionados con la organización judicial y todos aquellos que sean necesarios para asegurar la independencia de los jueces y la eficaz prestación de los servicios de justicia."
  incisos := [⟨1, 660, 91⟩, ⟨2, 752, 113⟩, ⟨3, 866, 105⟩, ⟨4, 972, 55⟩, ⟨5, 1028, 146⟩, ⟨6, 1175, 204⟩]

/-- Los 6 incisos del art. 114: dentro del texto, consecutivos y numerados. -/
theorem a114_incisos : a114.incisosOk = true ∧ a114.incisosEnRango = true ∧
    ((a114.inciso 1).any (·.has 0 (law!"1. ")) && (a114.inciso 2).any (·.has 0 (law!"2. ")) && (a114.inciso 3).any (·.has 0 (law!"3. ")) && (a114.inciso 4).any (·.has 0 (law!"4. ")) && (a114.inciso 5).any (·.has 0 (law!"5. ")) && (a114.inciso 6).any (·.has 0 (law!"6. "))) = true := by decide +kernel

def a115 : Article where
  id := "115"
  title := "Artículo 115"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Primero: De su naturaleza y duración"
  text := law!"Artículo 115.- Los jueces de los tribunales inferiores de la Nación serán removidos por las causales expresadas en el Artículo 53, por un jurado de enjuiciamiento integrado por legisladores, magistrados y abogados de la matrícula federal.\nSu fallo, que será irrecurrible, no tendrá más efecto que destituir al acusado. Pero la parte condenada quedará no obstante sujeta a acusación, juicio y castigo conforme a las leyes ante los tribunales ordinarios.\nCorresponderá archivar las actuaciones y, en su caso, reponer al juez suspendido, si transcurrieren ciento ochenta días contados desde la decisión de abrir el procedimiento de remoción, sin que haya sido dictado el fallo.\nEn la ley especial a que se refiere el Artículo 114, se determinará la integración y procedimiento de este jurado."

def a116 : Article where
  id := "116"
  title := "Artículo 116"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Segundo: Atribuciones del Poder Judicial"
  text := law!"Artículo 116.- Corresponde a la Corte Suprema y a los tribunales inferiores de la Nación, el conocimiento y decisión de todas las causas que versen sobre puntos regidos por la Constitución, y por las leyes de la Nación, con la reserva hecha en el inc. 12 del Artículo 75: y por los tratados con las naciones extranjeras: de las causas concernientes a embajadores, ministros públicos y cónsules extranjeros: de las causas de almirantazgo y jurisdicción marítima: de los asuntos en que la Nación sea parte: de las causas que se susciten entre dos o más provincias; entre una provincia y los vecinos de otra; entre los vecinos de diferentes provincias; y entre una provincia o sus vecinos, contra un Estado o ciudadano extranjero."

def a117 : Article where
  id := "117"
  title := "Artículo 117"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Segundo: Atribuciones del Poder Judicial"
  text := law!"Artículo 117.- En estos casos la Corte Suprema ejercerá su jurisdicción por apelación según las reglas y excepciones que prescriba el Congreso; pero en todos los asuntos concernientes a embajadores, ministros y cónsules extranjeros, y en los que alguna provincia fuese parte, la ejercerá originaria y exclusivamente."

def a118 : Article where
  id := "118"
  title := "Artículo 118"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Segundo: Atribuciones del Poder Judicial"
  text := law!"Artículo 118.- Todos los juicios criminales ordinarios, que no se deriven del derecho de acusación concedido a la Cámara de Diputados se terminarán por jurados, luego que se establezca en la República esta institución. La actuación de estos juicios se hará en la misma provincia donde se hubiere cometido el delito; pero cuando éste se cometa fuera de los límites de la Nación, contra el derecho de gentes, el Congreso determinará por una ley especial el lugar en que haya de seguirse el juicio."

def a119 : Article where
  id := "119"
  title := "Artículo 119"
  parte := .segunda
  seccion := "Poder Judicial · Capítulo Segundo: Atribuciones del Poder Judicial"
  text := law!"Artículo 119.- La traición contra la Nación consistirá únicamente en tomar las armas contra ella, o en unirse a sus enemigos prestándoles ayuda y socorro. El Congreso fijará por una ley especial la pena de este delito; pero ella no pasará de la persona del delincuente, ni la infamia del reo se transmitirá a sus parientes de cualquier grado."

def bloqueJudicial : List Article := [a108, a109, a110, a111, a112, a113, a114, a115, a116, a117, a118, a119]

theorem bloqueJudicial_wf : bloqueJudicial.all (fun a => decide a.text.Wf) = true := by decide +kernel

theorem bloqueJudicial_bytes : (bloqueJudicial.map (·.text.len)).sum = 5408 := by decide +kernel

end Argen
