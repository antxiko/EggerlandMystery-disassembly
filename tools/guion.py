"""Llevar el cartucho a la partida siguiendo los bucles de espera del codigo (no a ciegas).

    titulo    0xB301-0xB317: espera el boton (0x6BE5) 600 vueltas; sin el, la demostracion
    menu      0xB328: boton -> elige; palanca 1/5 mueve 0xC81A (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
    clave     0xACA7: boton -> mete el icono del cursor; 5 iconos y compara con la tabla 0xB04A
    ronda     0xADAB: palanca 1/5 cambia 0xC81B hasta 0xD866; boton -> empieza
"""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from egg_run import Juego, pulsa  # noqa: E402

MENU, CLAVE, RONDA = 0xB328, 0xACA7, 0xADAB


def suelta(g, n=3):
    pulsa(g, []); g.cuadros(n)


def boton_en(g, pc):
    assert g.hasta_pc(pc) == pc, "no llego a 0x%04X" % pc
    pulsa(g, ['espacio']); g.cuadros(3); suelta(g)


def palanca_en(g, pc, d):
    assert g.hasta_pc(pc) == pc
    pulsa(g, [d]); g.cuadros(3); suelta(g)


def partida(tipo=0, ronda=1, g=None):
    """TYPE A (tipo 0) o B (1); con TYPE A, la clave falsa deja solo la ronda 1."""
    g = g or Juego()
    g.arranca()
    suelta(g, 30)
    assert g.hasta_pc(0xB30C) == 0xB30C
    pulsa(g, ['espacio']); g.cuadros(3); suelta(g)
    for _ in range(tipo):
        palanca_en(g, MENU, 'abajo')
    boton_en(g, MENU)
    if tipo == 0:
        for _ in range(5):
            boton_en(g, CLAVE)
        boton_en(g, RONDA)
    return g


if __name__ == "__main__":
    import vdp
    g = partida(int(sys.argv[1]) if len(sys.argv) > 1 else 0)
    for i, n in enumerate(map(int, sys.argv[2:])):
        g.cuadros(n)
        vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=2).save('work/g%d.png' % i)
        print(i, g.cuadro, 'ronda', g.mem[0xC81B])
