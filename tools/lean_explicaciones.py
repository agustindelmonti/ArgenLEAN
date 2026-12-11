"""Explicaciones en castellano llano de los teoremas de los modelos (modo estudiante).

Clave: nombre completo del teorema. Valor: qué prueba, sin jerga. Si un teorema no
está acá, tools/lean_index.py usa su docstring y una plantilla según el tipo
(cite, absent, redundancia, apariciones, errata). Mantener frases cortas.
"""

EXPLICA = {
    # --- Mayorías (arts. 30 y 64) ---
    "Argen.Mayorias.quorum_dip": "Para que Diputados pueda sesionar hace falta la mitad más uno de sus 257 miembros: 129 (art. 64).",
    "Argen.Mayorias.quorum_sen": "El Senado sesiona con 37 de sus 72 miembros.",
    "Argen.Mayorias.dos_tercios_dip": "Dos tercios de la Cámara de Diputados completa son 172 bancas.",
    "Argen.Mayorias.dos_tercios_sen": "Dos tercios del Senado completo son 48 bancas.",
    "Argen.Mayorias.dos_tercios_congreso": "Dos tercios de los 329 legisladores juntos son 220.",
    "Argen.Mayorias.dos_tercios_dip_spec": "No es solo una cuenta: para cualquier número de votos v, «v es al menos dos tercios de 257» equivale exactamente a «v ≥ 172». Así se descarta que 171 alcance.",
    "Argen.Mayorias.dos_tercios_sen_spec": "Lo mismo para el Senado: cualquier cantidad de votos llega a dos tercios de 72 si y solo si es 48 o más.",
    "Argen.Mayorias.presentes_mitad": "El art. 30 pide «dos terceras partes, al menos, de sus miembros» para declarar la necesidad de reformar la Constitución. Si se cuentan los presentes con quórum justo bastan 86 diputados; si se cuentan todos los miembros, 172. La letra no decide entre las dos.",
    "Argen.Mayorias.congreso_unido_min": "Si el art. 30 se leyera como dos tercios del Congreso reunido, harían falta al menos 148 diputados: con los 72 senadores a favor se llega justo a 220.",
    "Argen.Mayorias.diputados_solos_alcanzan": "Si el art. 30 se leyera como dos tercios del Congreso reunido (220 de 329), los 257 diputados solos alcanzarían: el Senado quedaría afuera de la decisión.",
    # --- DNU (arts. 99 inc. 3 y 82) ---
    "Argen.DNU.treinta_y_seis_senadores": "Con la regla de la Ley 26.122 (un DNU cae solo si lo rechazan las dos Cámaras), un bloque de 36 senadores alcanza para que el decreto siga vigente: sin ellos el Senado no junta quórum ni mayoría para rechazarlo. Supone que todos los demás votan el rechazo.",
    "Argen.DNU.treinta_y_cinco_no": "Con 35 senadores no alcanza: los otros 37 pueden sesionar y rechazar el decreto.",
    "Argen.DNU.diputados_umbral": "Si el bloque estuviera en Diputados, necesitaría 129 propios; con 128 la oposición rechaza.",
    "Argen.DNU.porcentaje": "Esos 36 senadores son el 10,9 % de los 329 legisladores.",
    "Argen.DNU.ley_vs_dnu": "Para aprobar una ley el gobierno necesita 129 diputados y 37 senadores (166 en total). Para sostener un DNU le alcanzan 36: menos de un cuarto. Esto contrasta con el art. 82, que excluye «en todos los casos» la sanción tácita.",
    "Argen.DNU.una_camara": "Si se cambiara la ley para que baste el rechazo de una sola Cámara, el gobierno necesitaría 129 diputados y además 36 senadores para sostener el decreto.",
    # --- Senado (art. 54) ---
    "Argen.Senado.total_bancas": "Dos bancas por distrito para el primero y una para el segundo, en 24 distritos, suman las 72 bancas del Senado.",
    "Argen.Senado.barrida_es_dos_tercios": "Un partido que sale primero en los 24 distritos obtiene 48 bancas, que son justo los dos tercios del Senado.",
    "Argen.Senado.barrida_spec": "Otra forma de decir lo mismo, sin redondeos: 3 × 48 = 2 × 72.",
    "Argen.Senado.tercio_de_votos_dos_tercios_de_bancas": "Si en cada distrito los votos quedan 34 %, 33 % y 33 %, el primero se lleva 2 de las 3 bancas. Repetido en los 24 distritos, un tercio de los votos da dos tercios del Senado.",
    "Argen.Senado.tercero_sin_bancas": "En ese mismo escenario el tercer partido, con un tercio de los votos en todo el país, no obtiene ninguna banca.",
    "Argen.Senado.minorias_no_bloquean_sin_ausencias": "Para bloquear una decisión que exige dos tercios hacen falta 25 senadores. Si un partido gana todos los distritos, los 24 segundos juntos no llegan.",
    # --- Diputados (art. 45) ---
    "Argen.Diputados.letra_total": "Con la base original del art. 45 (un diputado cada 33 000 habitantes) y la población del censo 2022, serían 1395 diputados. El mismo artículo permite aumentar la base, y la Ley 22.847 de 1983 la llevó a 161 000.",
    "Argen.Diputados.fraccion_real": "La Cámara real (257) tiene menos de la quinta parte de lo que daría la base original.",
    "Argen.Diputados.habitantes_por_banca": "Hoy hay un diputado cada 179 162 habitantes, más de cinco veces la base del art. 45.",
    "Argen.Diputados.base_implicita": "Con la población de 2022, las 257 bancas equivalen a un diputado cada 179 162 habitantes. La base vigente (Ley 22.847) es 161 000 más tres bancas fijas por distrito, calculada sobre el censo de 1980.",
    # --- Veto (art. 83) ---
    "Argen.Veto.quorum_justo_dip": "Para insistir contra un veto el art. 83 pide dos tercios de los votos. Con quórum justo (129 presentes) son 86 diputados.",
    "Argen.Veto.quorum_justo_sen": "En el Senado, con quórum justo (37), alcanzan 25 senadores.",
    "Argen.Veto.cuerpo_completo": "Con las Cámaras completas hacen falta 172 diputados y 48 senadores.",
    "Argen.Veto.bloqueo": "Con las Cámaras completas, 86 diputados o 25 senadores alcanzan para impedir la insistencia.",
    "Argen.Veto.mismo_numero": "El mismo número (86 y 25) sirve para insistir si hay quórum justo y para bloquear si están todos. El resultado depende de quién se sienta.",
    "Argen.Veto.quorum_con_oposicion": "Con 129 presentes, 86 a favor y 43 en contra ya son dos tercios: la oposición puede estar presente y perder igual.",
    # --- Balotaje (arts. 97 y 98) ---
    "Argen.Ballotage.cuarenta_y_cinco_justo": "Con 45 % exacto no se gana en primera vuelta: el art. 97 pide más del 45 %.",
    "Argen.Ballotage.cuarenta_y_cinco_y_un_poco": "Con 45,01 % sí se gana.",
    "Argen.Ballotage.cuarenta_diez_justos": "Con 40 % y exactamente 10 puntos de ventaja tampoco: el art. 98 pide una diferencia mayor de diez puntos.",
    "Argen.Ballotage.cuarenta_diez_y_un_poco": "Con 40 % y 10,01 puntos de ventaja se gana.",
    "Argen.Ballotage.mas_votos_no_basta": "Más votos no siempre es mejor: 40 % contra 29 % gana en primera vuelta, y 44 % contra 35 % va a balotaje.",
    "Argen.Ballotage.art98_segundo_acotado": "Vale para cualquier elección: si alguien gana por el art. 98 sin superar el 45 %, el segundo tiene menos del 35 %.",
    "Argen.Ballotage.gana_con_38_por_ciento_de_emitidos": "Los votos en blanco no cuentan. Con suficientes blancos, una fórmula gana en primera vuelta con el 38 % de los votos emitidos.",
    "Argen.Ballotage.historial_consistente": "La regla de los arts. 97 y 98, escrita en Lean, predice bien si hubo balotaje en las ocho elecciones de 1995 a 2023 (con los porcentajes cargados en el archivo).",
    "Argen.Ballotage.margen_2007": "En 2007 la fórmula ganadora superó el 45 % por 29 centésimas.",
    # --- Reelección (art. 90) ---
    "Argen.Reeleccion.tres_seguidos_prohibido": "Tres períodos seguidos (como presidente o vice) no están permitidos.",
    "Argen.Reeleccion.dos_y_vuelve": "Dos períodos, uno de descanso y otros dos sí están permitidos.",
    "Argen.Reeleccion.diez_periodos_siete": "En 40 años (10 períodos) una misma persona puede ejercer 7 períodos: 28 años. Lean lo comprueba probando todas las combinaciones.",
    "Argen.Reeleccion.cota_exhaustiva": "Para horizontes de 0 a 10 períodos, el máximo legal es siempre n − n/3. Se revisaron todas las carreras posibles (hasta 1024 por horizonte).",
    "Argen.Reeleccion.patron_optimo": "El patrón «dos mandatos y un descanso» es legal y alcanza ese máximo en todos los horizontes hasta 30 períodos.",
    # --- Formación de leyes (art. 81) ---
    "Argen.Leyes.a_lo_sumo_tres": "Un proyecto pasa como máximo tres veces por las Cámaras: origen, revisora y origen. El tope está escrito en la definición del modelo (el art. 81 no permite una cuarta vuelta); el teorema solo lo confirma.",
    "Argen.Leyes.origen_prevalece": "Para cualquier votación: si la Cámara de origen iguala la mayoría que usó la revisora, impone su texto. Sale directo de cómo está escrito el modelo.",
    "Argen.Leyes.dos_tercios_siempre_bastan": "Dos tercios en la Cámara de origen siempre alcanzan, sea cual sea la mayoría de la revisora.",
    "Argen.Leyes.empate_gana_origen": "Si las dos Cámaras votan con dos tercios, gana la de origen: 48 senadores le ganan a 172 diputados.",
    "Argen.Leyes.sin_dos_tercios_gana_revisora": "Con 47 senadores (65 %) el Senado de origen ya no puede insistir frente a dos tercios de Diputados.",
    # --- Tratados (art. 75 incs. 22 y 24) ---
    "Argen.Tratados.ley_comun": "Con quórum justo, un tratado se aprueba con 65 diputados y 19 senadores.",
    "Argen.Tratados.jerarquia": "Darle jerarquía constitucional, o denunciarlo después, exige 172 diputados y 48 senadores.",
    "Argen.Tratados.trinquete": "Aprobar un tratado como ley común cuesta menos de la mitad de votos que denunciar uno con jerarquía constitucional. Darle jerarquía a uno nuevo cuesta lo mismo que denunciarlo.",
    "Argen.Tratados.minoria_de_bloqueo": "Con las Cámaras completas, 86 diputados o 25 senadores alcanzan para impedir la denuncia.",
    # --- Estado de sitio ---
    "Argen.EstadoSitio.sin_techo": "Para cualquier cantidad de días, hay una sucesión de estados de sitio de 30 días que la cubre. El modelo no tiene restricciones porque la letra no fija un número; si hay un límite, viene de la interpretación, que el modelo no representa.",
    # --- Constitución completa ---
    "Argen.cantidad": "La Constitución cargada tiene 148 disposiciones: preámbulo, 130 artículos (1 a 129 más el 14 bis) y 17 transitorias.",
    "Argen.Hallazgos.fragmentos_estan": "Los siete fragmentos que marcamos como derecho muerto (esclavos, primera Legislatura, primera Corte, pesos fuertes) están, letra por letra, en el texto vigente.",
    "Argen.Hallazgos.bytes_fragmentos": "Esos siete fragmentos suman 1339 bytes de texto.",
    "Argen.Hallazgos.bytes_transitorias": "Las 13 disposiciones transitorias que marcamos como agotadas suman 6304 bytes. La sexta (coparticipación) no se cuenta: está incumplida.",
    "Argen.Hallazgos.total_texto": "Repite, para este archivo, que el texto completo mide 79 367 bytes.",
    "Argen.Hallazgos.por_mil_muerto": "Fragmentos muertos más transitorias agotadas son 96 de cada 1000 bytes (9,6 %). La cuenta usa las dos sumas anteriores; qué cuenta como muerto lo decidimos nosotros.",
    "Argen.Hallazgos.sitio_sin_plazo": "Ninguna de las cinco disposiciones sobre estado de sitio (arts. 23, 43 y 61, art. 75 inc. 29 y art. 99 inc. 16) dice «días», «meses» ni «plazo». Es un chequeo literal.",
    "Argen.Reglas.citadas": "Cada una de las mayorías especiales relevadas está, letra por letra, en su artículo o inciso.",
    "Argen.Reglas.leidas": "Un clasificador por palabras clave escrito en Lean («dos tercios», «totalidad», «presentes») saca de cada frase de mayoría la fracción y la base: coinciden con las que escribimos a mano. No es una lectura general del castellano.",
    "Argen.Reglas.umbrales_distintos": "Las mayorías especiales, escritas de muchas formas, piden muy pocos umbrales distintos.",
    "Argen.Reglas.sin_calificar": "Solo los arts. 30, 85 y 101 dicen «miembros» sin aclarar si son los presentes o la totalidad.",
    "Argen.Reglas.veto_presentes_86": "Leyendo «votos» como los presentes, con quórum justo hacen falta 86 diputados para insistir contra un veto, y con menos no alcanza.",
    "Argen.Reglas.veto_emitidos_1": "Leyendo «votos» como solo los emitidos, si todos los demás se abstienen un voto afirmativo ya son dos tercios. Es una lectura extrema; por eso es una variante.",
    "Argen.Reglas.veto_172_siempre": "Con quórum, 172 diputados insisten contra un veto con cualquier lectura.",
    "Argen.Reglas.reforma_172_siempre": "Con quórum, 172 diputados alcanzan para declarar la necesidad de reforma con cualquier lectura por Cámara.",
    "Argen.Leyes.sin_mayoria_depende": "Si la Cámara de origen no junta mayoría absoluta frente a una corrección por mayoría absoluta, el art. 81 no dice qué pasa: el resultado depende de la lectura.",
    "Argen.Hallazgos.errata_t16_sin_punto": "La disposición transitoria decimosexta termina sin punto final: el último carácter del texto no es un punto.",
    "Argen.Reglas.veto_lecturas_coinciden": "El art. 83 manda votar «por si o por no». Si nadie se abstiene, contar los votos sobre los presentes o sobre los emitidos da lo mismo: el propio artículo descarta la lectura en la que un solo voto alcanza.",
    "Argen.Reglas.congreso_calla_no_hay_ley": "Si una Cámara no se pronuncia, no hay ley: el art. 82 excluye la sanción tácita.",
    "Argen.Reglas.ejecutivo_calla_es_ley": "Si el Ejecutivo no devuelve un proyecto en diez días útiles, queda aprobado (art. 80).",
    "Argen.Reglas.asimetria": "El mismo silencio del Congreso que nunca hace una ley mantiene vigente un DNU.",
    "Argen.Reglas.un_rechazo_depende": "Con la Ley 26.122 el rechazo de una sola Cámara no deroga un DNU; con la regla de una sola Cámara, sí. El resultado depende de la ley, no de la Constitución.",
    "Argen.Reglas.tributaria_nunca": "Un decreto de necesidad y urgencia sobre materia tributaria nunca es válido, haya o no urgencia: la excepción del art. 99 inc. 3 gana sobre la regla.",
    "Argen.Reglas.dnu_valido_iff": "Un DNU es válido si y solo si hay circunstancias excepcionales, no toca materia penal, tributaria, electoral ni de partidos, y cumple la forma (acuerdo de ministros).",
    "Argen.Reglas.sin_flagrancia_nunca": "Un legislador no puede ser arrestado salvo que lo sorprendan en flagrancia por un delito con pena grave (art. 69).",
    "Argen.Reglas.Transitorias.coincide_con_hallazgos": "El estado de cada disposición transitoria (vigente, agotada o incumplida) se calcula a partir de los plazos del texto y de hechos con fuente, y coincide con el que figura en los hallazgos.",
    "Argen.Reglas.Transitorias.agotadas_son_las_del_porcentaje": "Las transitorias que el cálculo da por agotadas son exactamente las que entran en el porcentaje de texto que ya no rige.",
    "Argen.Reglas.Transitorias.solo_la_sexta_incumplida": "La única obligación con plazo vencido y sin cumplir es la de la sexta: la ley de coparticipación, que debía sancionarse antes de fin de 1996.",
    "Argen.Reglas.Transitorias.cumplidas_tarde": "La tercera (ley de iniciativa popular) y la decimoquinta (jefe de Gobierno y ley de la Ciudad) se cumplieron, pero después del plazo.",
    "Argen.Reglas.Transitorias.estable": "Como todos los plazos son anteriores a 2011, el resultado es el mismo para cualquier fecha de corte posterior.",
    "Argen.total_bytes": "El texto completo ocupa 79 367 bytes. Si alguien agrega o quita texto, este número cambia y el proyecto no compila; un cambio de igual largo no lo mueve, y solo lo detectan las citas que pasen por ese lugar.",
}

# Ancla de simuladores.html para cada modelo (hilo Simuladores).
SIMULADOR = {
    "Mayorias": "mayorias", "DNU": "dnu", "Senado": "senado", "Diputados": "diputados",
    "Veto": "veto", "Ballotage": "balotaje", "Reeleccion": "reeleccion", "Leyes": "leyes",
}

# Artículos que formaliza cada modelo (ids de data/constitucion.json).
MODELO_ARTS = {
    "Mayorias": ["30", "64"], "DNU": ["99", "82"], "Senado": ["54"], "Diputados": ["45"],
    "Veto": ["83"], "Ballotage": ["94", "97", "98"], "Reeleccion": ["90"], "Leyes": ["81"],
    "Tratados": ["75"], "EstadoSitio": ["23", "61", "99"],
}

# Teoremas de modelos con artículos propios (reemplaza MODELO_ARTS para ese teorema).
TEOREMA_ARTS = {
    "Argen.Reglas.Transitorias.solo_la_sexta_incumplida": ["T6"],
    "Argen.Reglas.Transitorias.cumplidas_tarde": ["T3", "T15"],
    "Argen.Hallazgos.sitio_sin_plazo": ["23", "43", "61", "75", "99"],
    "Argen.Mayorias.quorum_dip": ["64"], "Argen.Mayorias.quorum_sen": ["64"],
    "Argen.Mayorias.dos_tercios_dip": ["30"], "Argen.Mayorias.dos_tercios_sen": ["30"],
    "Argen.Mayorias.dos_tercios_congreso": ["30"],
    "Argen.Mayorias.dos_tercios_dip_spec": ["30"], "Argen.Mayorias.dos_tercios_sen_spec": ["30"],
    "Argen.Mayorias.presentes_mitad": ["30"], "Argen.Mayorias.congreso_unido_min": ["30"], "Argen.Mayorias.diputados_solos_alcanzan": ["30"],
    "Argen.Senado.barrida_es_dos_tercios": ["54", "83", "59"],
    "Argen.Veto.quorum_justo_dip": ["83", "64"], "Argen.Veto.quorum_justo_sen": ["83", "64"],
    "Argen.Ballotage.cuarenta_y_cinco_justo": ["97"], "Argen.Ballotage.cuarenta_y_cinco_y_un_poco": ["97"],
    "Argen.Ballotage.cuarenta_diez_justos": ["98"], "Argen.Ballotage.cuarenta_diez_y_un_poco": ["98"],
    "Argen.Ballotage.art98_segundo_acotado": ["98"], "Argen.Ballotage.margen_2007": ["97"],
    "Argen.Ballotage.gana_con_38_por_ciento_de_emitidos": ["97", "98"],
}
