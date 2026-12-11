#!/usr/bin/env python3
"""Sol de Mayo dibujado como SVG (16 rayos rectos y 16 flamígeros, cara simple).

Dibujo propio del proyecto, sin recursos de terceros. Lo usa build_site.py:
  sol(sticker=True)  -> calcomanía troquelada para la portada (rayos que giran)
  sol(icono=True)    -> versión chica para la marca de la barra
"""
import math

ORO, BORDE = "#F6B40E", "#843511"


def _pt(r, d, th):
    u, v = (math.cos(th), math.sin(th)), (-math.sin(th), math.cos(th))
    return (r * u[0] + d * v[0], r * u[1] + d * v[1])


def _fmt(pts):
    return " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)


def _recto(th, r0, r1, w):
    return "M" + _fmt([_pt(r0, -w, th), _pt(r1, 0, th), _pt(r0, w, th)]) + "Z"


def _flamigero(th, r0, r1, w, a):
    izq, der = [], []
    n = 18
    for k in range(n + 1):
        t = k / n
        r = r0 + (r1 - r0) * t
        d = a * math.sin(3 * math.pi * t) * min(1, t * 2.2)
        hw = w * (1 - t) ** 0.85 + 0.5 * (1 - t)
        izq.append(_pt(r, d - hw, th))
        der.append(_pt(r, d + hw, th))
    return "M" + _fmt(izq + der[::-1]) + "Z"


def _rayos(icono):
    out = []
    for k in range(32):
        th = 2 * math.pi * k / 32 - math.pi / 2
        if k % 2 == 0:
            out.append(_recto(th, 33, 94, 9 if icono else 6.2))
        elif not icono:
            out.append(_flamigero(th, 33, 86, 5.6, 4.2))
    return out


CARA = (
    # cejas
    '<path d="M-21,-10 C-16,-16 -9,-16 -5,-12"/><path d="M21,-10 C16,-16 9,-16 5,-12"/>'
    # ojos
    '<path d="M-20,-4 C-16,-8.5 -9,-8.5 -5,-4 C-9,-1 -16,-1 -20,-4Z"/>'
    '<path d="M20,-4 C16,-8.5 9,-8.5 5,-4 C9,-1 16,-1 20,-4Z"/>'
    '<circle cx="-12.5" cy="-4.4" r="2" fill="#843511"/><circle cx="12.5" cy="-4.4" r="2" fill="#843511"/>'
    # nariz
    '<path d="M1.5,-10 C0,-2 -4,5 -1.5,8 C0.5,9.6 3.5,9 5,7.5"/>'
    # boca
    '<path d="M-10,16 C-5,19.5 5,19.5 10,16"/><path d="M-5.5,20.5 C-2,22.5 2,22.5 5.5,20.5"/>'
)


def sol(sticker=False, icono=False, clase="sol", titulo="Sol de Mayo"):
    rayos = _rayos(icono)
    d = "".join(rayos)
    if icono:
        return (f'<svg class="{clase}" viewBox="-100 -100 200 200" aria-hidden="true" focusable="false">'
                f'<path d="{d}" fill="{ORO}" stroke="{BORDE}" stroke-width="6" stroke-linejoin="round"/>'
                f'<circle r="40" fill="{ORO}" stroke="{BORDE}" stroke-width="6"/></svg>')
    troquel = ""
    if sticker:
        troquel = (f'<circle r="40" fill="#fff"/>')
        troquel_rayos = f'<path d="{d}" fill="#fff" stroke="#fff" stroke-width="16" stroke-linejoin="round"/>'
    else:
        troquel_rayos = ""
    return (
        f'<svg class="{clase}" viewBox="-112 -112 224 224" role="img" aria-label="{titulo}">'
        f'{troquel}<g class="rayos">{troquel_rayos}'
        f'<path d="{d}" fill="{ORO}" stroke="{BORDE}" stroke-width="1.6" stroke-linejoin="round"/></g>'
        f'<circle r="34" fill="{ORO}" stroke="{BORDE}" stroke-width="1.8"/>'
        f'<g class="cara" fill="none" stroke="{BORDE}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">{CARA}</g>'
        f'</svg>'
    )


if __name__ == "__main__":
    print(sol(sticker=True))
