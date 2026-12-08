#!/usr/bin/env python3
"""Las pantallas fijas dibujadas desde la ROM (tools/pinta_pantallas.py, via tools/imagenes.py) contra los volcados de openMSX de tools/omsx_pantallas.tcl.

Compara la tabla de nombres, patrones y colores, los registros del VDP y los sprites que se ven (Y, X y dibujo;
el color no, que en el editor rota cada cuadro). Lo unico distinto que queda es el color del caracter 1 (el
agua, que rota con 0x4C14) en GAME OVER, donde no sale en pantalla. Deja al lado
las dos imagenes en work/omsx/p_<nombre>_cotejo.png.
Uso: coteja_pantallas.py   (antes: PANTALLAS=juego y PANTALLAS=editor con openMSX)
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import imagenes  # noqa: E402
import vdp  # noqa: E402


def visibles(v, r):
    sat = (r[5] & 0x7F) * 0x80
    out = []
    for k in range(32):
        e = v[sat + 4 * k:sat + 4 * k + 4]
        if e[0] == 0xD0:
            break
        if e[0] < 192 or e[0] > 0xE0:
            out.append(tuple(e))
    return sorted(out)


def main():
    from PIL import Image
    nuestras = imagenes.pantallas(os.path.join(RAIZ, "work", "tmp", "pant"))
    mal = 0
    for n in ("titulo", "menu", "clave", "elige_ronda", "game_over", "editor", "editor_cast",
              "editor_power", "editor_filer"):
        v, r = nuestras[n]
        base = os.path.join(RAIZ, "work", "omsx", "p_" + n)
        o = open(base + ".vram", "rb").read()
        ro = open(base + ".regs", "rb").read()
        nom = sum(1 for a in range(0x1800, 0x1B00) if v[a] != o[a])
        agua = set()
        if 1 not in o[0x1800:0x1B00]:          # el caracter 1 (agua) no sale: su color rotado no cuenta
            agua = {t + 8 + i for t in (0x2000, 0x2800, 0x3000) for i in range(8)}
        pat = sum(1 for a in list(range(0, 0x1800)) + list(range(0x2000, 0x3800))
                  if v[a] != o[a] and a not in agua)
        regs = [i for i in range(8) if r[i] != ro[i] and i != 5]
        # el cursor del editor cambia de color cada cuadro (0x999E): los sprites se comparan sin el color
        spr = [e[:3] for e in visibles(v, r)] == [e[:3] for e in visibles(o, ro)]
        print("%-12s nombres %3d  patrones+colores %4d  registros %s  sprites (sin color) %s"
              % (n, nom, pat, regs or "iguales", "iguales" if spr else "DISTINTOS"))
        mal += nom + pat + len(regs) + (0 if spr else 1)
        a = vdp.imagen(v, r, escala=1)
        b = vdp.imagen(o, ro, escala=1)
        im = Image.new("RGB", (a.width * 2 + 8, a.height))
        im.paste(a, (0, 0))
        im.paste(b, (a.width + 8, 0))
        im.save(base + "_cotejo.png")
    return 1 if mal else 0


if __name__ == "__main__":
    sys.exit(main())
