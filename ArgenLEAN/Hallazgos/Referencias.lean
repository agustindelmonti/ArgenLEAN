import ArgenLEAN.Const
import ArgenLEAN.Kernel.Cite
/-!
# Remisiones entre disposiciones

Generado por `tools/referencias.py`. Cada arista del grafo de remisiones es un
`cite`: si la disposición de origen no contiene la frase que remite, el archivo
no compila.
-/

namespace Argen.Referencias

open Argen

/-- 17 remite a 4 (cita). -/
cite a17_a4 : a17 says "Artículo 4º"

/-- 36 remite a 29 (cita). -/
cite a36_a29 : a36 says "Artículo 29"

/-- 99 remite a 23 (cita). -/
cite a99_a23 : a99 says "Artículo 23"

/-- 101 remite a 71 (cita). -/
cite a101_a71 : a101 says "Artículo 71"

/-- 115 remite a 53 (cita). -/
cite a115_a53 : a115 says "Artículo 53"

/-- 115 remite a 114 (cita). -/
cite a115_a114 : a115 says "Artículo 114"

/-- 116 remite a 75 (cita). -/
cite a116_a75 : a116 says "inc. 12 del Artículo 75"

/-- 123 remite a 5 (cita). -/
cite a123_a5 : a123 says "Artículo 5°"

/-- T2 remite as 37, 37 (cita). -/
cite t2_a37_a37 : t2 says "Artículo 37"

/-- T3 remite a 39 (corresponde). -/
cite t3_a39 : t3 says "Artículo 39"

/-- T4 remite a 62 (cita). -/
cite t4_a62 : t4 says "Artículo 62"

/-- T4 remite a 54 (corresponde). -/
cite t4_a54 : t4 says "Artículo 54"

/-- T5 remite a 54 (cita). -/
cite t5_a54 : t5 says "Artículo 54"

/-- T5 remite a 56 (corresponde). -/
cite t5_a56 : t5 says "Artículo 56"

/-- T6 remite a 75 (cita). -/
cite t6_a75 : t6 says "inc. 2 del Artículo 75"

/-- T6 remite a 75 (corresponde). -/
cite t6_a75_2 : t6 says "Artículo 75 inc. 2"

/-- T7 remite a 129 (cita). -/
cite t7_a129 : t7 says "Artículo 129"

/-- T7 remite a 75 (corresponde). -/
cite t7_a75 : t7 says "Artículo 75 inc. 30"

/-- T8 remite a 76 (corresponde). -/
cite t8_a76 : t8 says "Artículo 76"

/-- T9 remite a 90 (corresponde). -/
cite t9_a90 : t9 says "Artículo 90"

/-- T10 remite a 90 (corresponde). -/
cite t10_a90 : t10 says "Artículo 90"

/-- T11 remite as 99, 99 (cita). -/
cite t11_a99_a99 : t11 says "Artículo 99 inc. 4"

/-- T12 remite as 100, 101 (cita). -/
cite t12_a100_a101 : t12 says "arts. 100 y 101"

/-- T12 remite as 99, 100, 101 (corresponde). -/
cite t12_a99_a100_a101 : t12 says "arts. 99 inc. 7, 100 y 101"

/-- T13 remite a 114 (corresponde). -/
cite t13_a114 : t13 says "Artículo 114"

/-- T14 remite a 114 (cita). -/
cite t14_a114 : t14 says "inc. 5 del Artículo 114"

/-- T14 remite a 115 (corresponde). -/
cite t14_a115 : t14 says "Artículo 115"

/-- T15 remite as 129, 129 (cita). -/
cite t15_a129_a129 : t15 says "Artículo 129"

/-- T15 remite as 114, 115 (cita). -/
cite t15_a114_a115 : t15 says "arts. 114 y 115"

/-- 89 remite a 55 (implicita). -/
cite a89_a55 : a89 says "las demás calidades exigidas para ser elegido senador"

/-- 59 remite a 53 (implicita). -/
cite a59_a53 : a59 says "a los acusados por la Cámara de Diputados"

/-- 60 remite a 59 (implicita). -/
cite a60_a59 : a60 says "Su fallo no tendrá más efecto que destituir al acusado"

/-- 80 remite a 99 (implicita). -/
cite a80_a99 : a80 says "el procedimiento previsto para los decretos de necesidad y urgencia"

/-- 99 remite a 114 (implicita). -/
cite a99_a114 : a99 says "propuesta vinculante en terna del Consejo de la Magistratura"

/-- 99 remite a 53 (implicita). -/
cite a99_a53 : a99 says "excepto en los casos de acusación por la Cámara de Diputados"

/-- 100 remite a 76 (implicita). -/
cite a100_a76 : a100 says "los decretos que ejercen facultades delegadas por el Congreso"

/-- 100 remite a 99 (implicita). -/
cite a100_a99 : a100 says "los decretos de necesidad y urgencia"

/-- 100 remite a 80 (implicita). -/
cite a100_a80 : a100 says "los decretos que promulgan parcialmente leyes"

/-- 43 remite a 86 (implicita). -/
cite a43_a86 : a43 says "el defensor del pueblo"

end Argen.Referencias
