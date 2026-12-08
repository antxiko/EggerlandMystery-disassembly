#!/usr/bin/env python3
"""Que dibujos de sprite llegan a verse, y con que color, mirando la tabla de atributos que muestra el VDP en cada
cuadro (R#5), sin enganchar el Z80: la demostracion de fabrica, el editor y la pantalla de la clave, y la cadena de
rondas (0xD25B, como tools/imagenes.py) jugando al azar N cuadros en cada una, con vidas de sobra y muriendo a
veces. Ademas engancha sprite_doble (0x6426) y pon_sprite (0x643A) para apuntar que dibujos y colores pide cada
instruccion que los llama (la pareja de sprite_doble es un personaje: dos sprites en el mismo sitio).
Escribe work/sprites_vistos.json: {"dibujos": {dibujo: {"colores", "donde"}}, "llamadas": {"dibujos@llamada": n}}.
Uso: sprites_vistos.py [N]   (la web usa N=120: rondas 1-89)

tools/sprites_medidos.json, lo que lee tools/imagenes.py, es este resultado por llamada (sin las que caen dentro
de la interrupcion, 0xC802) y con los colores del fuego (0xD0DB) y del huevo (0xD22C) leidos del codigo
("del_codigo"), que esa pasada no saca en pantalla.
"""
import json
import os
import random
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import guion  # noqa: E402
from egg_run import Juego, pulsa  # noqa: E402

vistos = {}
llamadas = {}


def engancha(g):
    """Cada sprite_doble y pon_sprite visible (Y != 0xD1): la instruccion que salto a ellos y lo que pinta."""
    ant = [0]

    def v(p):
        if p in (0x6426, 0x643A) and g.mem[0xD009] != 0xD1 and not 0x6426 <= ant[0] < 0x643A:
            hl = g.hl
            n = 4 if p == 0x6426 else 2
            b = [g.mem[(hl + i) & 0xFFFF] for i in range(n)]
            k = "_".join("%02X:%d" % (b[i] & 0xFC, b[i + 1] & 15) for i in range(0, n, 2)) + "@%04X" % ant[0]
            llamadas[k] = llamadas.get(k, 0) + 1
        ant[0] = p
    g.vigila = v


def mira(g, donde):
    v, sat = g.vdp.vram, (g.vdp.regs[5] & 0x7F) * 0x80
    for k in range(32):
        y, _, d, c = v[sat + 4 * k:sat + 4 * k + 4]
        if y == 0xD0:
            break
        if (y < 0xBF or y > 0xE0) and c & 0x0F:
            e = vistos.setdefault("%02X" % (d & 0xFC), {"colores": set(), "donde": set()})
            e["colores"].add(c & 0x0F)
            e["donde"].add(donde)


def cuadros(g, n, donde):
    for _ in range(n):
        g.un_cuadro()
        mira(g, donde)


def main(n_azar):
    random.seed(7)
    # la demostracion de fabrica
    g = Juego(); g.arranca(); pulsa(g, []); engancha(g)
    assert g.hasta_pc(0x40DF, 3000) == 0x40DF
    cuadros(g, 3800, "demo")
    # el editor
    g = Juego(); g.arranca(); guion.suelta(g, 30)
    assert g.hasta_pc(0xB30C) == 0xB30C
    pulsa(g, ["espacio"]); g.cuadros(3); guion.suelta(g)
    guion.palanca_en(g, guion.MENU, "abajo"); guion.palanca_en(g, guion.MENU, "abajo")
    guion.boton_en(g, guion.MENU)
    assert g.hasta_pc(0x988E) == 0x988E
    cuadros(g, 30, "editor")
    # la clave y la cadena de rondas
    g = guion.partida(0, g=None); engancha(g)
    for _ in range(130):
        assert g.hasta_pc(0x4277) == 0x4277
        n, s = g.mem[0xC81B], g.mem[0xC81C]
        sitio = "sala" if s else "ronda"
        for f in range(n_azar // 6):
            k = random.choice([["arriba"], ["abajo"], ["izq"], ["der"], ["espacio"], ["espacio", "der"], []])
            pulsa(g, k)
            cuadros(g, 6, sitio)
            g.mem[0xC811] = 5
        pulsa(g, [])
        if not s and n >= 100:
            break
        if s:
            g.mem[0xD268] = 0
        g.mem[0xD25B] = 1
        if s:
            r = g.hasta_pc([0xAE35, 0x424A], 3000)
            if r == 0xAE35:
                cuadros(g, 30, "clave")
                pulsa(g, ["espacio"]); g.cuadros(3); pulsa(g, [])
                g.hasta_pc(0x424A, 3000)
        else:
            while g.hasta_pc([0x424A], 1) is None:
                mira(g, "ronda superada")
        print(n, s, len(vistos), len(llamadas), flush=True)
        json.dump({"dibujos": {k: {"colores": sorted(e["colores"]), "donde": sorted(e["donde"])}
                               for k, e in sorted(vistos.items())}, "llamadas": dict(sorted(llamadas.items()))},
                  open(os.path.join(os.path.dirname(AQUI), "work", "sprites_vistos.json"), "w", encoding="utf-8"),
                  indent=0)
    return 0


if __name__ == "__main__":
    sys.exit(main(int(sys.argv[1]) if len(sys.argv) > 1 else 300))
