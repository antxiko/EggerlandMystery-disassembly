#!/usr/bin/env python3
"""Coteja las pantallas dibujadas desde la ROM (tools/pinta_pantallas.py) con el cartucho ejecutado.

Se juega el cartucho con tools/guion.py y, la primera vez que el PC llega al punto de cada pantalla,
se comparan la tabla de nombres, los patrones y colores, los atributos de sprites y la imagen.

Uso: coteja_pantallas_rom.py [nombre...]
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import guion  # noqa: E402
import pinta_pantallas as P  # noqa: E402
import vdp  # noqa: E402
from egg_run import Juego, pulsa  # noqa: E402


def _foto_en(g, pc, tope=3000):
    """La VRAM y los registros la primera vez que el PC pasa por `pc`."""
    visto = []
    antes = g.vigila

    def v(p):
        if p == pc and not visto:
            visto.append((bytes(g.vdp.vram), bytes(g.vdp.regs)))
        if antes:
            antes(p)
    g.vigila = v
    try:
        for _ in range(tope):
            g.un_cuadro()
            if visto:
                return visto[0]
    finally:
        g.vigila = antes
    raise AssertionError("no paso por 0x%04X" % pc)


class Fotos:
    """Guarda la VRAM la primera vez que el PC pasa por un punto, desde que se arma; `luego` arma otro."""

    def __init__(self, g):
        self.g, self.armados, self.fotos = g, {}, {}
        g.vigila = self.v

    def v(self, pc):
        n = self.armados.pop(pc, None)
        if n is None:
            return
        if callable(n):
            n()
        else:
            self.fotos[n] = (bytes(self.g.vdp.vram), bytes(self.g.vdp.regs))

    def arma(self, pc, nombre):
        self.armados[pc] = nombre


def del_cartucho(lento=True):
    """{nombre: (vram, regs)} en el punto de cada pantalla."""
    import coteja_rondas
    g = Juego()
    f = Fotos(g)
    f.arma(0xB301, "titulo")                       # pantalla_titulo acabada: la espera del boton
    g.arranca()
    guion.suelta(g, 30)
    assert g.hasta_pc(0xB30C) == 0xB30C
    f.arma(0xB325, "menu")                         # menu y flecha pintados
    pulsa(g, ["espacio"]); g.cuadros(3); guion.suelta(g)
    f.arma(0xACA4, "clave")                        # la espera del cursor, la primera vez
    guion.boton_en(g, guion.MENU)
    f.arma(0xADA8, "elige_ronda")                  # tras CLRSPR
    for _ in range(5):
        guion.boton_en(g, guion.CLAVE)
    assert g.hasta_pc(guion.RONDA) == guion.RONDA
    guion.boton_en(g, guion.RONDA)                 # GAME OVER: la ultima vida en la ronda 1
    assert g.hasta_pc(0x4277) == 0x4277
    g.mem[0xC811] = 1
    g.mem[0xD210] = 1
    f.arma(0xAF3E, "game_over")                    # la cuenta ya en 10
    assert g.hasta_pc(0xAF40, 3000) == 0xAF40
    fotos = dict(f.fotos)
    # el editor: CONSTRUCTION y SELECT tres veces
    g = Juego()
    f = Fotos(g)
    g.arranca()
    guion.suelta(g, 30)
    assert g.hasta_pc(0xB30C) == 0xB30C
    pulsa(g, ["espacio"]); g.cuadros(3); guion.suelta(g)
    guion.palanca_en(g, guion.MENU, "abajo")
    guion.palanca_en(g, guion.MENU, "abajo")
    f.arma(0x988B, "editor")
    guion.boton_en(g, guion.MENU)
    assert g.hasta_pc(0x988E) == 0x988E
    f.arma(0x9899, lambda: f.arma(0x9894, "editor_cast"))
    g.buffer.append(0x18)
    g.cuadros(15)
    f.arma(0xA11F, "editor_power")
    g.buffer.append(0x18)
    g.cuadros(15)
    f.arma(0x9F14, "editor_filer")
    g.buffer.append(0x18)
    g.cuadros(15)
    fotos.update(f.fotos)
    if lento:                                      # las rondas enteras: tras la sala 1 y la palabra especial
        guarda = {}

        def en_clave(g2, que):
            if que == "sala 1":
                guarda["clave_tras_sala"] = (bytes(g2.vdp.vram), bytes(g2.vdp.regs))
            if que == "sala 20":
                f2 = Fotos(g2)
                f2.arma(0xACA4, "palabra_especial")
                guarda["f2"] = f2
        coteja_rondas.recorre(lambda g2, n, s: None, 101, en_clave)
        fotos["clave_tras_sala"] = guarda["clave_tras_sala"]
        fotos.update(guarda["f2"].fotos)
    return fotos


def compara(nombre, mia, suya):
    vs, regs = suya
    vs = bytearray(vs)
    # el color de los dos cursores cambia cada cuadro (0x999E): se pinta con el primero, 0x0E
    for k in range(2):
        if vs[0x1B00 + 4 * k] < 0xD0 and mia[0x1B03 + 4 * k] == 0x0E:
            vs[0x1B03 + 4 * k] = 0x0E
    vs = bytes(vs)
    zonas = {"patrones": (0, 0x1800), "nombres": (0x1800, 0x1B00), "atributos": (0x1B00, 0x1B80),
             "colores": (0x2000, 0x3800)}
    malas = {}
    for z, (a, c) in zonas.items():
        d = [i for i in range(a, c) if mia[i] != vs[i]]
        if d:
            malas[z] = (len(d), ["%04x:%02x/%02x" % (i, mia[i], vs[i]) for i in d[:8]])
    im = mia.imagen(regs)
    ot = vdp.imagen(vs, regs, escala=1).convert(im.mode)
    px = sum(1 for x, y in zip(im.getdata(), ot.getdata()) if x != y)
    if regs != P.REGS:
        malas["registros"] = (regs.hex(), P.REGS.hex())
    print("%-12s pixeles distintos %5d  %s" % (nombre, px, malas or "VRAM igual"))
    return px, malas


def main(argv):
    quiero = argv[1:] or list(P.PANTALLAS)
    suyas = del_cartucho(lento=bool({"clave_tras_sala", "palabra_especial"} & set(quiero)))
    mal = 0
    for n in quiero:
        px, malas = compara(n, P.PANTALLAS[n](), suyas[n])
        mal += bool(px)
    print("pantallas con pixeles distintos:", mal)
    return 1 if mal else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
