#!/usr/bin/env python3
"""Coteja las rondas dibujadas desde la ROM (tools/pinta_ronda.py) con el cartucho ejecutado.

El emulador no pinta ninguna imagen de la web: aqui solo se juega el cartucho ronda a ronda (en el
bucle de cada una se marca ronda superada, 0xD25B, y el cartucho pasa solo a la siguiente; tras la
5n, la sala BONUS n y la pantalla de la clave) y, en el primer cuadro del bucle 0x4277 en que se ve
al jugador, se comparan:
  - la tabla de nombres entera (32 x 24) con la de pinta_ronda.tabla_de_nombres
  - la imagen de 256 x 192 pixeles (fondo y sprites) con pinta_ronda.imagen

Uso: coteja_rondas.py [hasta]     (por omision, las 105 y las 10 salas BONUS distintas)
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import egg_formatos as F  # noqa: E402
import guion  # noqa: E402
import pinta_ronda as P  # noqa: E402
import vdp  # noqa: E402
from egg_run import pulsa  # noqa: E402

ROM = P.ROM


def jugador_visible(g):
    """El cuadro de la media vuelta en que la tabla de atributos que se ve tiene al jugador (dibujo 0x98)."""
    for _ in range(4):
        g.un_cuadro()
        v = g.vdp.vram
        sat = (g.vdp.regs[5] & 0x7F) * 0x80
        if any(v[sat + 4 * k] < 192 and v[sat + 4 * k + 2] == 0x98 for k in range(32)):
            return True
    return False


def mete_iconos(g, iconos):
    for ic in iconos:
        assert g.hasta_pc(guion.CLAVE) == guion.CLAVE
        g.mem[0xD915] = 3 + 3 * ((ic - 1) // 7)
        g.mem[0xD916] = 6 + 3 * ((ic - 1) % 7)
        pulsa(g, ["espacio"]); g.cuadros(3); pulsa(g, []); g.cuadros(3)


def recorre(cada, hasta=105, en_clave=None):
    """Juega las rondas en orden y llama a cada(g, ronda, sala) en el cuadro del cotejo; en_clave(g, que),
    si se da, en la pantalla de la clave tras cada sala ("sala n") y en la de la palabra especial."""
    g = guion.partida(0)
    hechas = set()
    while True:
        assert g.hasta_pc(0x4277) == 0x4277
        n, s = g.mem[0xC81B], g.mem[0xC81C]
        assert jugador_visible(g), (n, s)
        dire = F.direccion_ronda(ROM, n, s)
        if not (s and dire in hechas):
            cada(g, n, s)
        hechas.add(dire)
        if not s and n >= hasta:
            return
        if s:
            g.mem[0xD268] = 0                    # todos los enemigos de la sala hundidos
        g.mem[0xD25B] = 1                        # ronda superada
        if s:
            assert g.hasta_pc(0xAE35, 3000) == 0xAE35
            g.cuadros(30)
            if en_clave:
                en_clave(g, "sala %d" % s)
            pulsa(g, ["espacio"]); g.cuadros(3); pulsa(g, [])
            r = g.hasta_pc([guion.CLAVE, 0x424A], 3000)
            if r == guion.CLAVE:                 # tras la ronda 100: la SPECIAL WORD
                g.cuadros(20)
                if en_clave:
                    en_clave(g, "palabra")
                monta = []
                antes = g.vigila

                def v(p):
                    if p == 0x424A:
                        monta.append(1)
                    if antes:
                        antes(p)
                g.vigila = v
                mete_iconos(g, F.palabra_especial(ROM))
                g.vigila = antes
                r = 0x424A if monta else g.hasta_pc(0x424A, 3000)
        else:
            r = g.hasta_pc(0x424A, 3000)
        assert r == 0x424A


def main(argv):
    hasta = int(argv[1]) if len(argv) > 1 else 105
    malas = []

    def cada(g, n, s):
        nombre = "sala %d" % s if s else "ronda %d" % n
        mia, _, _ = P.tabla_de_nombres(n, s)
        suya = bytes(g.vdp.vram[0x1800:0x1B00])
        dif = [i for i in range(768) if mia[i] != suya[i]]
        im_mia = P.imagen(n, s)
        im_suya = vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=1)
        px = sum(1 for a, b in zip(im_mia.getdata(), im_suya.convert(im_mia.mode).getdata()) if a != b)
        print("%-9s nombres distintos %3d  pixeles distintos %5d" % (nombre, len(dif), px))
        if dif or px:
            malas.append((nombre, [(i // 32, i % 32, mia[i], suya[i]) for i in dif[:12]], px))

    recorre(cada, hasta)
    for m in malas:
        print("MAL", m)
    print("rondas con diferencias:", len(malas))
    return 1 if malas else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
