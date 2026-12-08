#!/usr/bin/env python3
"""La demostracion de fabrica: nuestro emulador contra tools/omsx_demo.tcl, vuelta a vuelta del bucle de juego
(0x4277): la ronda, la fila, la columna y el sentido del jugador y los corazones que quedan."""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from egg_run import Juego, pulsa  # noqa: E402
import imagenes  # noqa: E402


def main():
    g = Juego()
    g.arranca()
    pulsa(g, [])
    assert g.hasta_pc(0x40DF, 3000) == 0x40DF
    filas, fin = [], []
    imagenes.en_pc(g, 0x4277, lambda g: filas.append(
        "%d %d %d %d %d" % tuple(g.mem[a] for a in (0xC81B, 0xD018, 0xD019, 0xD01A, 0xD1F2))), True)
    imagenes.en_pc(g, 0xB2DA, lambda g: fin.append(1))
    while not fin:
        g.un_cuadro()
    o = open(os.path.join(RAIZ, "work", "omsx", "demo.txt")).read().split("\n")
    o = [x for x in o if x]
    dif = [i for i in range(max(len(o), len(filas))) if (o[i:i + 1] != filas[i:i + 1])]
    print("vueltas: openMSX %d, nuestro %d; distintas %d" % (len(o), len(filas), len(dif)))
    if dif:
        i = dif[0]
        print("primera en la vuelta", i, o[i:i + 1], filas[i:i + 1])
    print("ultima:", filas[-1])
    return 1 if dif else 0


if __name__ == "__main__":
    sys.exit(main())
