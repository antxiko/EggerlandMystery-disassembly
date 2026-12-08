#!/usr/bin/env python3
"""Las musicas en nuestro emulador como en tools/omsx_psg.tcl, y el cotejo con work/omsx/psg.txt.

El cartucho va al editor (CONSTRUCTION) con las mismas teclas; al entrar, 0xD1F2 = 1; en las mismas vueltas del
motor se pide cada pieza llamando a toca (0xB6A9) desde el bucle del editor (0x988B). Despues de cada vuelta del
motor (0x6C89) se apuntan los registros 0-13 del PSG. Se comparan vuelta a vuelta los registros (los 14: 0-13).
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import guion  # noqa: E402
from egg_run import Juego, pulsa  # noqa: E402

PIDE = {10: 1, 2410: 0, 2420: 8, 2900: 6, 3100: 7, 3350: 11, 3750: 18, 4000: 0}
VUELTAS = 4100


def nuestro(corazones=1):
    g = Juego()
    g.psg[7] = 0xB8                              # el mezclador y R11 como los deja la BIOS al arrancar
    g.psg[11] = 0x0B
    g.arranca()
    guion.suelta(g, 30)
    assert g.hasta_pc(0xB30C) == 0xB30C
    pulsa(g, ['espacio']); g.cuadros(3); guion.suelta(g)
    guion.palanca_en(g, guion.MENU, 'abajo')
    guion.palanca_en(g, guion.MENU, 'abajo')
    guion.boton_en(g, guion.MENU)
    assert g.hasta_pc(0x988B) == 0x988B
    g.mem[0xD1F2] = corazones
    # R6 y R11 salen de la copia del PSG (0xDD82, 0xDD87), que el cartucho no escribe nunca: RAM sin iniciar,
    # 0xFF en el Philips VG 8020 de openMSX
    g.mem[0xDD82] = g.mem[0xDD87] = 0xFF
    est = {"n": 0, "pend": -1}
    filas = []

    def v(pc):
        if pc == 0x988B and est["pend"] >= 0:
            g._push(0x988B)
            g.a = est["pend"]
            g.pc = 0xB6A9
            est["pend"] = -1
        elif pc == 0x6C89:
            filas.append([est["n"]] + list(g.psg[:14]))
            est["n"] += 1
            if est["n"] in PIDE:
                est["pend"] = PIDE[est["n"]]
    g.vigila = v
    while est["n"] < VUELTAS:
        g.un_cuadro()
    return filas


def main(corazones=1):
    o = [list(map(int, ln.split())) for ln in open(os.path.join(RAIZ, "work", "omsx", "psg_c%d.txt" % corazones))]
    m = nuestro(corazones)
    regs = list(range(14))
    malas = [(a[0], r, a[1 + r], b[1 + r]) for a, b in zip(o, m) for r in regs
             if a[1 + r] != b[1 + r]]
    print("vueltas cotejadas: %d (openMSX %d, nuestro %d)" % (min(len(o), len(m)), len(o), len(m)))
    print("registros distintos: %d" % len(malas))
    for x in malas[:20]:
        print("  vuelta %d R%d: openMSX %d, nuestro %d" % x)
    return 1 if malas else 0


if __name__ == "__main__":
    sys.exit(main(int(sys.argv[1]) if len(sys.argv) > 1 else 1))
