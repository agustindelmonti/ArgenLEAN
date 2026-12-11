#!/usr/bin/env bash
# Sin sorry, sin native_decide, sin axiomas propios; solo los tres estándar de Lean.
set -euo pipefail
cd "$(dirname "$0")/.."
if grep -rnE '\bsorry\b|native_decide|^axiom |^\s*axiom ' ArgenLEAN --include=*.lean | grep -v -- '--'; then
  echo "FALLA: sorry / native_decide / axiom en el código"; exit 1
fi
python3 tools/gen_audit.py
out=$(lake env lean Audit.lean 2>&1)
n=$(echo "$out" | grep -c "depends on axioms\|does not depend on any axioms" || true)
bad=$(echo "$out" | grep "depends on axioms" | grep -vE "depends on axioms: \[(propext|Classical.choice|Quot.sound)(, (propext|Classical.choice|Quot.sound))*\]" || true)
if [ -n "$bad" ]; then echo "FALLA:"; echo "$bad"; exit 1; fi
echo "OK: $n teoremas, solo axiomas estándar (propext, Classical.choice, Quot.sound) o ninguno."
