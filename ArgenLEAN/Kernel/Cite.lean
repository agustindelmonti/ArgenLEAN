import Lean
import ArgenLEAN.Kernel.Syntax
import ArgenLEAN.Kernel.Search
/-!
# Citas que no pueden estar mal copiadas

    cite necesidad_reforma : a30 says "dos terceras partes, al menos, de sus miembros"

elabora a un teorema verificado por el kernel (`decide +kernel`) de que esos
bytes UTF-8 exactos están en el art. 30. Si no están, el archivo no compila y el
error muestra el texto real del artículo.

    absent sin_plazo : a23 lacks "días"

prueba lo contrario: esas palabras no aparecen en la disposición.

Las dos son comparaciones literales de bytes contra la copia de InfoLEG en
`Const/`: distinguen mayúsculas y tildes, no reconocen una frase dicha con otras
palabras y `cite … inc k` y `absent … inc k` hacen lo mismo dentro del inciso `k`
(`SaysInc`); `SaysInc.says` prueba que lo que dice un inciso lo dice el artículo. Ningún modelo de `Model/` usa todavía estas citas.
-/
open Lean Elab Command Meta Term

namespace Argen

def findBytes (hay needle : ByteArray) : Option Nat := Id.run do
  if needle.size > hay.size then return none
  for i in [0:hay.size - needle.size + 1] do
    let mut ok := true
    for j in [0:needle.size] do
      if hay.get! (i + j) != needle.get! j then ok := false; break
    if ok then return some i
  return none

unsafe def evalWordsUnsafe (a : Expr) : MetaM String := do
  let e ← mkAppM ``Text.words #[← mkAppM ``Article.text #[a]]
  evalExpr String (mkConst ``String) e

@[implemented_by evalWordsUnsafe] opaque evalWords (a : Expr) : MetaM String

syntax (name := citeIncCmd) (docComment)? "cite " ident " : " term:max " inc " num " says " str : command
syntax (name := absentIncCmd) (docComment)? "absent " ident " : " term:max " inc " num " lacks " str : command
syntax (name := citeCmd) (docComment)? "cite " ident " : " term:max " says " str : command
syntax (name := absentCmd) (docComment)? "absent " ident " : " term:max " lacks " str : command

elab_rules : command
  | `($[$doc:docComment]? cite $n : $a says $q) => do
    let pos ← liftTermElabM do
      let ae ← elabTermEnsuringType a (mkConst ``Article)
      synthesizeSyntheticMVarsNoPostponing
      let w ← evalWords (← instantiateMVars ae)
      let some i := findBytes w.toUTF8 q.getString.toUTF8
        | throwErrorAt q "estas palabras no están en la disposición. Dice:\n{w}"
      return i
    let i := Syntax.mkNumLit (toString pos)
    elabCommand (← `($[$doc:docComment]? theorem $n : Says $a (law!$q) := ⟨$i, by decide +kernel⟩))

elab_rules : command
  | `($[$doc:docComment]? absent $n : $a lacks $q) => do
    elabCommand (← `($[$doc:docComment]? theorem $n : Article.speaks $a (law!$q) = false := by decide +kernel))

/-- `cite n : a75 inc 22 says "…"`: la frase está en el inciso 22 (`SaysInc`). -/
elab_rules : command
  | `($[$doc:docComment]? cite $n : $a inc $k says $q) => do
    elabCommand (← `($[$doc:docComment]? theorem $n : SaysInc $a $k (law!$q) :=
      Article.incSpeaks_iff.mp (by decide +kernel)))

elab_rules : command
  | `($[$doc:docComment]? absent $n : $a inc $k lacks $q) => do
    elabCommand (← `($[$doc:docComment]? theorem $n : Article.incSpeaks $a $k (law!$q) = false := by decide +kernel))

end Argen
