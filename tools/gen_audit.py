#!/usr/bin/env python3
"""Genera Audit.lean: #print axioms de cada teorema del proyecto."""
import pathlib, re
ROOT = pathlib.Path(__file__).resolve().parent.parent
out = ["import ArgenLEAN", "/-! Auditoría de axiomas: `lake env lean Audit.lean` (ver tools/audit.sh). -/", ""]
for f in sorted((ROOT / "ArgenLEAN").rglob("*.lean")):
    src = f.read_text()
    ns = []
    for line in src.splitlines():
        m = re.match(r"^namespace (\S+)", line)
        if m: ns.append(m.group(1)); continue
        if re.match(r"^end ", line) and ns: ns.pop(); continue
        m = re.match(r"^(?:@\[[^\]]*\] )?(?:theorem|cite|absent) ([A-Za-z0-9_'.]+)", line)
        if m:
            full = ".".join(ns + [m.group(1)])
            out.append(f"#print axioms {full}")
(ROOT / "Audit.lean").write_text("\n".join(out) + "\n")
print(len(out) - 3, "teoremas")
