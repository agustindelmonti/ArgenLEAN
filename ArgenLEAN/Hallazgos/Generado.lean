import ArgenLEAN.Const
import ArgenLEAN.Kernel.Cite
/-!
# Hallazgos verificados por el kernel

Generado por `tools/hallazgos.py`. Cada `cite` es un teorema: si el texto
oficial no contiene la cita, el archivo no compila.
-/

namespace Argen.Hallazgos

open Argen

/-! ## Derecho muerto en el articulado -/

/-- Libera a los esclavos que existían al jurarse la Constitución (1853) y manda indemnizar a sus dueños. -/
cite muerto0 : a15 says "los pocos que hoy existen quedan libres desde la jura de esta Constitución; y una ley especial reglará las indemnizaciones a que dé lugar esta declaración"

/-- Reparte los diputados de la primera Legislatura (1854) entre las 14 provincias de entonces. -/
cite muerto1 : a46 says "Artículo 46.- Los diputados para la primera Legislatura se nombrarán en la proporción siguiente: por la provincia de Buenos Aires doce: por la de Córdoba seis: por la de Catamarca tres: por la de Corrientes cuatro: por la de Entre Ríos dos: por la de Jujuy dos: por la de Mendoza tres: por la de La Rioja dos: por la de Salta tres: por la de Santiago cuatro: por la de San Juan dos: por la de Santa Fe dos: por la de San Luis dos: y por la de Tucumán tres."

/-- Manda hacer un censo para la segunda Legislatura, que se reunió en 1856. -/
cite muerto2 : a47 says "Para la segunda Legislatura deberá realizarse el censo general, y arreglarse a él el número de diputados"

/-- Regla de una sola vez para la primera elección de diputados. -/
cite muerto3 : a49 says "Por esta vez las Legislaturas de las provincias reglarán los medios de hacer efectiva la elección directa de los diputados de la Nación"

/-- Sorteo de los diputados de la primera Legislatura que salen en el primer bienio. -/
cite muerto4 : a50 says "a cuyo efecto los nombrados para la primera Legislatura, luego que se reúnan, sortearán los que deban salir en el primer período"

/-- Juramento de los primeros jueces de la Corte Suprema, que se instaló en 1863. -/
cite muerto5 : a112 says "En la primera instalación de la Corte Suprema, los individuos nombrados prestarán juramento en manos del Presidente de la Nación, de desempeñar sus obligaciones, administrando justicia bien y legalmente, y en conformidad a lo que prescribe la Constitución."

/-- Exige a senadores (y por el art. 89 al presidente) una renta en pesos fuertes, moneda extinguida en 1881. Es inaplicable y nunca se exige. -/
cite muerto6 : a55 says "disfrutar de una renta anual de dos mil pesos fuertes o de una entrada equivalente"

def fragmentosMuertos : List (Article × Text) := [
  (a15, law!"los pocos que hoy existen quedan libres desde la jura de esta Constitución; y una ley especial reglará las indemnizaciones a que dé lugar esta declaración"),
  (a46, law!"Artículo 46.- Los diputados para la primera Legislatura se nombrarán en la proporción siguiente: por la provincia de Buenos Aires doce: por la de Córdoba seis: por la de Catamarca tres: por la de Corrientes cuatro: por la de Entre Ríos dos: por la de Jujuy dos: por la de Mendoza tres: por la de La Rioja dos: por la de Salta tres: por la de Santiago cuatro: por la de San Juan dos: por la de Santa Fe dos: por la de San Luis dos: y por la de Tucumán tres."),
  (a47, law!"Para la segunda Legislatura deberá realizarse el censo general, y arreglarse a él el número de diputados"),
  (a49, law!"Por esta vez las Legislaturas de las provincias reglarán los medios de hacer efectiva la elección directa de los diputados de la Nación"),
  (a50, law!"a cuyo efecto los nombrados para la primera Legislatura, luego que se reúnan, sortearán los que deban salir en el primer período"),
  (a112, law!"En la primera instalación de la Corte Suprema, los individuos nombrados prestarán juramento en manos del Presidente de la Nación, de desempeñar sus obligaciones, administrando justicia bien y legalmente, y en conformidad a lo que prescribe la Constitución."),
  (a55, law!"disfrutar de una renta anual de dos mil pesos fuertes o de una entrada equivalente")
]

theorem fragmentos_estan : fragmentosMuertos.all (fun (a, q) => a.speaks q) = true := by decide +kernel

theorem bytes_fragmentos : (fragmentosMuertos.map (·.2.len)).sum = 1339 := by decide +kernel

/-! ## Disposiciones transitorias agotadas -/

def transitoriasAgotadas : List Article := [t3, t4, t5, t8, t9, t10, t11, t12, t13, t14, t15, t16, t17]

theorem bytes_transitorias : (transitoriasAgotadas.map (·.text.len)).sum = 6304 := by decide +kernel

theorem total_texto : (constitution.map (·.text.len)).sum = 79367 := total_bytes

/-- Fragmentos que ya no rigen más transitorias agotadas: 9,6 % de los bytes del texto
    (por mil, truncado). Usa las sumas de arriba: si cambia la selección, cambia el número. La
    selección es nuestra; la T6 (incumplida) no se cuenta. -/
theorem por_mil_muerto :
    ((fragmentosMuertos.map (·.2.len)).sum + (transitoriasAgotadas.map (·.text.len)).sum) * 1000
      / (constitution.map (·.text.len)).sum = 96 := by
  rw [bytes_fragmentos, bytes_transitorias, total_bytes]

/-! ## Redundancias -/

/-- Efecto del juicio político (art. 60) y del jurado de enjuiciamiento (art. 115): la misma frase dos veces. -/
theorem redundancia0 : Says a60 (law!"sujeta a acusación, juicio y castigo conforme a las leyes ante los tribunales ordinarios") ∧ Says a115 (law!"sujeta a acusación, juicio y castigo conforme a las leyes ante los tribunales ordinarios") := by
  refine ⟨?_, ?_⟩ <;> exact Article.speaks_iff.mp (by decide +kernel)

/-- Requisito de origen o residencia, idéntico para diputados y senadores. -/
theorem redundancia1 : Says a48 (law!"y ser natural de la provincia que lo elija, o con dos años de residencia inmediata en ella.") ∧ Says a55 (law!"y ser natural de la provincia que lo elija, o con dos años de residencia inmediata en ella.") := by
  refine ⟨?_, ?_⟩ <;> exact Article.speaks_iff.mp (by decide +kernel)

/-- La memoria anual de los ministros: art. 104 (1853) y art. 100 inc. 10 (1994) la piden dos veces. -/
theorem redundancia2 : Says a100 (law!"una memoria detallada del estado de la Nación en lo relativo a los negocios de") ∧ Says a104 (law!"una memoria detallada del estado de la Nación en lo relativo a los negocios de") := by
  refine ⟨?_, ?_⟩ <;> exact Article.speaks_iff.mp (by decide +kernel)

/-- Ministros y jefe de gabinete pueden ir al Congreso y debatir sin votar: art. 106 (1853) y art. 100 inc. 9 (1994). -/
theorem redundancia3 : Says a100 (law!"pero no votar.") ∧ Says a106 (law!"pero no votar.") := by
  refine ⟨?_, ?_⟩ <;> exact Article.speaks_iff.mp (by decide +kernel)

/-- El trámite de los DNU se describe en el art. 99 inc. 3 y otra vez en el art. 100 inc. 13. -/
theorem redundancia4 : Says a99 (law!"a consideración de la Comisión Bicameral Permanente") ∧ Says a100 (law!"a consideración de la Comisión Bicameral Permanente") := by
  refine ⟨?_, ?_⟩ <;> exact Article.speaks_iff.mp (by decide +kernel)

/-- El programa económico de 1853 (ferrocarriles, canales, colonización) está dos veces: para la Nación y para las provincias. -/
theorem redundancia5 : Says a75 (law!"la inmigración, la construcción de ferrocarriles y canales navegables, la colonización de tierras de propiedad") ∧ Says a125 (law!"la inmigración, la construcción de ferrocarriles y canales navegables, la colonización de tierras de propiedad") := by
  refine ⟨?_, ?_⟩ <;> exact Article.speaks_iff.mp (by decide +kernel)

/-- Regla de no repetir un proyecto rechazado en el mismo año. -/
theorem redundancia6 : Says a81 (law!"podrá repetirse en las sesiones de aquel año.") ∧ Says a83 (law!"podrá repetirse en las sesiones de aquel año.") := by
  refine ⟨?_, ?_⟩ <;> exact Article.speaks_iff.mp (by decide +kernel)

/-- Los dos supuestos de victoria en primera vuelta repiten la misma consecuencia. -/
theorem redundancia7 : Says a97 (law!"sus integrantes serán proclamados como Presidente y vicepresidente de la Nación.") ∧ Says a98 (law!"sus integrantes serán proclamados como Presidente y vicepresidente de la Nación.") := by
  refine ⟨?_, ?_⟩ <;> exact Article.speaks_iff.mp (by decide +kernel)

/-- El juicio por jurados se promete tres veces desde 1853 y nunca se implementó en la justicia federal. -/
theorem aparece0 : (constitution.filter (fun a => a.speaks law!"jurados")).map (·.id) = ["24", "75", "118"] := by decide +kernel

/-- El estado de sitio aparece en cinco artículos, ninguno con un plazo máximo. -/
theorem aparece1 : (constitution.filter (fun a => a.speaks law!"estado de sitio")).map (·.id) = ["23", "43", "61", "75", "99"] := by decide +kernel

/-- Única mención de una moneda: el peso fuerte, extinguido en 1881. -/
theorem aparece2 : (constitution.filter (fun a => a.speaks law!"pesos fuertes")).map (·.id) = ["55"] := by decide +kernel

/-- La esclavitud sigue en el texto. -/
theorem aparece3 : (constitution.filter (fun a => a.speaks law!"esclavos")).map (·.id) = ["15"] := by decide +kernel

/-- El art. 35 admite tres nombres; la Constitución usa "Nación" y en once disposiciones "República". -/
theorem aparece4 : (constitution.filter (fun a => a.speaks law!"República")).map (·.id) = ["3", "10", "15", "20", "23", "35", "61", "75", "118", "120", "T12"] := by decide +kernel

/-! ## Citas con lectura -/

/-- Reforma constitucional: no dice si son los presentes, la totalidad o el Congreso reunido. Desde 1860 se discute. -/
cite cita0 : a30 says "dos terceras partes, al menos, de sus miembros"

/-- Cuando la Constitución quiere decir 'totalidad', lo dice (art. 75 inc. 22). El art. 30 no lo dice. -/
cite cita1 : a75 says "dos terceras partes de la totalidad de los miembros de cada Cámara"

/-- Insistencia contra el veto: dos tercios de votos, no de miembros. -/
cite cita2 : a83 says "mayoría de dos tercios de votos"

/-- Pero un DNU sigue vigente mientras ambas Cámaras no lo rechacen (Ley 26.122, art. 24). -/
cite cita3 : a82 says "se excluye, en todos los casos, la sanción tácita o ficta"

/-- Materias prohibidas para los DNU. -/
cite cita4 : a99 says "materia penal, tributaria, electoral o de régimen de los partidos políticos"

/-- Primera vuelta: más del 45 %. -/
cite cita5 : a97 says "más del cuarenta y cinco por ciento de los votos afirmativos válidamente emitidos"

/-- Primera vuelta con 40 %: diez puntos de ventaja estrictos. -/
cite cita6 : a98 says "una diferencia mayor de diez puntos porcentuales"

/-- Reelección: un período consecutivo, sin tope total. -/
cite cita7 : a90 says "por un solo período consecutivo"

/-- Dos bancas al primero, una al segundo. -/
cite cita8 : a54 says "correspondiendo dos bancas al partido político que obtenga el mayor número de votos"

/-- Con el censo 2022 la letra da 1395 diputados; hay 257. -/
cite cita9 : a45 says "uno por cada treinta y tres mil habitantes o fracción que no baje de dieciséis mil quinientos"

/-- Por remisión al art. 55, la renta en pesos fuertes también se exige al presidente. -/
cite cita10 : a89 says "las demás calidades exigidas para ser elegido senador"

/-- El Congreso dicta cinco códigos (art. 75 inc. 12)... -/
cite cita11 : a75 says "Códigos Civil, Comercial, Penal, de Minería, y del Trabajo y Seguridad Social"

/-- ...pero a las provincias solo se les prohíbe dictar cuatro (art. 126): el de Trabajo y Seguridad Social no figura. Además, desde 2015 el Civil y el Comercial son un solo código. -/
cite cita12 : a126 says "Códigos Civil, Comercial, Penal y de Minería"

/-- El estado de sitio es 'por un término limitado', sin número. -/
cite cita13 : a99 says "por un término limitado"

/-- Inmunidad de arresto salvo flagrancia en crimen con 'pena de muerte', abolida en Argentina en 2008. -/
cite cita14 : a69 says "pena de muerte"

/-- Preferencia por la inmigración europea. -/
cite cita15 : a25 says "fomentará la inmigración europea"

/-- Sostén del culto católico. -/
cite cita16 : a2 says "sostiene el culto católico apostólico romano"

/-- Inhabilidad de los religiosos de órdenes. -/
cite cita17 : a73 says "Los eclesiásticos regulares no pueden ser miembros del Congreso"

/-- Servicio de armas obligatorio; el servicio militar obligatorio se suspendió en 1994. -/
cite cita18 : a21 says "Todo ciudadano argentino está obligado a armarse"

/-- Mandato al Congreso de 1853, incumplido a nivel federal. -/
cite cita19 : a24 says "el establecimiento del juicio por jurados"

/-- Plazo vencido para la ley de coparticipación. -/
cite cita20 : t6 says "antes de la finalización del año 1996"

/-- Se eligió en 1996. -/
cite cita21 : t15 says "El jefe de Gobierno será elegido durante el año mil novecientos noventa y cinco."

/-- El art. 30 no dice 'totalidad'; el art. 75 sí. -/
absent art30_sin_totalidad : a30 lacks "totalidad"

/-- El art. 126 no prohíbe a las provincias un código del trabajo. -/
absent art126_sin_trabajo : a126 lacks "Trabajo"

/-- Los arts. 23 y 61 no dicen «días». Los arts. 75 y 99 también tratan el estado de sitio, pero
    dicen «días» en otros incisos: hasta que el texto se divida en incisos no se pueden chequear. -/
theorem sitio_sin_dias : a23.speaks law!"días" = false ∧ a61.speaks law!"días" = false := by decide +kernel

/-! ## Mayorías especiales: 23 relevadas (selección nuestra, no exhaustiva)

Cada cita prueba que la frase está en el artículo, no en el inciso que dice el comentario:
el texto todavía no está dividido en incisos. -/

/-- Declarar la necesidad de reforma (base: miembros (sin calificar)). -/
cite mayoria0 : a30 says "dos terceras partes, al menos, de sus miembros"

/-- Ley de iniciativa popular (base: totalidad). -/
cite mayoria1 : a39 says "mayoría absoluta de la totalidad de los miembros de cada Cámara"

/-- Ley de consulta popular (base: totalidad). -/
cite mayoria2 : a40 says "mayoría absoluta de la totalidad de los miembros de cada Cámara"

/-- Acusar en juicio político (base: presentes). -/
cite mayoria3 : a53 says "dos terceras partes de sus miembros presentes"

/-- Condenar en juicio político (base: presentes). -/
cite mayoria4 : a59 says "dos tercios de los miembros presentes"

/-- Corregir, remover o excluir a un legislador (base: votos). -/
cite mayoria5 : a66 says "dos tercios de votos"

/-- Aceptar la renuncia de un legislador (base: presentes). -/
cite mayoria6 : a66 says "mayoría de uno sobre la mitad de los presentes"

/-- Suspender a un legislador querellado (base: votos). -/
cite mayoria7 : a70 says "dos tercios de votos"

/-- Ley convenio de coparticipación (inc. 2) (base: totalidad). -/
cite mayoria8 : a75 says "mayoría absoluta de la totalidad de los miembros de cada Cámara"

/-- Jerarquía constitucional de tratados (inc. 22) (base: totalidad). -/
cite mayoria9 : a75 says "dos terceras partes de la totalidad de los miembros de cada Cámara"

/-- Integración con Estados no latinoamericanos, 1.er paso (inc. 24) (base: presentes). -/
cite mayoria10 : a75 says "mayoría absoluta de los miembros presentes de cada Cámara"

/-- Leyes electorales y de partidos políticos (base: total). -/
cite mayoria11 : a77 says "mayoría absoluta del total de los miembros de las Cámaras"

/-- Aprobación en particular en comisión (base: total). -/
cite mayoria12 : a79 says "mayoría absoluta del total de sus miembros"

/-- Revisora e insistencia de origen (base: presentes). -/
cite mayoria13 : a81 says "mayoría absoluta de los presentes"

/-- Revisora e insistencia de origen (agravada) (base: presentes). -/
cite mayoria14 : a81 says "dos terceras partes de los presentes"

/-- Insistir contra el veto (base: votos). -/
cite mayoria15 : a83 says "mayoría de dos tercios de votos"

/-- Ley de la Auditoría General de la Nación (base: miembros (sin calificar)). -/
cite mayoria16 : a85 says "mayoría absoluta de los miembros de cada Cámara"

/-- Designar y remover al Defensor del Pueblo (base: presentes). -/
cite mayoria17 : a86 says "dos terceras partes de los miembros presentes de cada una de las Cámaras"

/-- Ley de trámite de los DNU (inc. 3) (base: totalidad). -/
cite mayoria18 : a99 says "mayoría absoluta de la totalidad de los miembros de cada Cámara"

/-- Acuerdo del Senado para jueces de la Corte (inc. 4) (base: presentes). -/
cite mayoria19 : a99 says "dos tercios de sus miembros presentes"

/-- Interpelar al jefe de gabinete para una moción de censura (base: totalidad). -/
cite mayoria20 : a101 says "mayoría absoluta de la totalidad de los miembros de cualquiera de las Cámaras"

/-- Remover al jefe de gabinete (base: miembros (sin calificar)). -/
cite mayoria21 : a101 says "mayoría absoluta de los miembros de cada una de las Cámaras"

/-- Ley del Consejo de la Magistratura (base: totalidad). -/
cite mayoria22 : a114 says "mayoría absoluta de la totalidad de los miembros de cada Cámara"

/-! ## Erratas -/

/-- Las otras 16 transitorias usan el femenino (Primera, Segunda...). La undécima dice 'Undécimo'. -/
theorem errata0 : Says t11 (law!"Undécimo.") ∧ t11.speaks (law!"Undécima.") = false ∧ Says t12 (law!"Duodécima.") :=
  ⟨Article.speaks_iff.mp (by decide +kernel), by decide +kernel, Article.speaks_iff.mp (by decide +kernel)⟩

/-- Usa el signo de grado (°, U+00B0) en vez del ordinal (º, U+00BA), que es el que usan la remisión del art. 17 («Artículo 4º») y los encabezados de los arts. 1 a 9. -/
theorem errata1 : Says a123 (law!"Artículo 5° ") ∧ a123.speaks (law!"Artículo 5º ") = false ∧ Says a17 (law!"Artículo 4º") :=
  ⟨Article.speaks_iff.mp (by decide +kernel), by decide +kernel, Article.speaks_iff.mp (by decide +kernel)⟩

/-- Falta el punto final del tercer párrafo. -/
theorem errata2 : Says t15 (law!"de esta Constitución\nHasta tanto") ∧ t15.speaks (law!"de esta Constitución.\nHasta tanto") = false :=
  ⟨Article.speaks_iff.mp (by decide +kernel), by decide +kernel⟩

/-- Falta puntuación entre dos oraciones. -/
theorem errata3 : Says t12 (law!"el 8 de julio de 1995 hasta esa fecha") ∧ t12.speaks (law!"el 8 de julio de 1995; hasta esa fecha") = false :=
  ⟨Article.speaks_iff.mp (by decide +kernel), by decide +kernel⟩

/-- Inc. 24, denuncia de tratados de integración: «da» en lugar de «de». Las otras seis veces el art. 75 dice «de los miembros». -/
theorem errata4 : Says a75 (law!"la totalidad da los miembros") ∧ Says a75 (law!"la totalidad de los miembros") :=
  ⟨Article.speaks_iff.mp (by decide +kernel), Article.speaks_iff.mp (by decide +kernel)⟩

/-- La transitoria decimosexta termina sin punto final. -/
theorem errata_t16_sin_punto : t16.text.slice (t16.text.len - 1) 1 ≠ law!"." := by decide +kernel

end Argen.Hallazgos
