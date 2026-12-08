#!/usr/bin/env python3
"""Las imagenes de la web.

  rondas    las 105 rondas y las 10 salas BONUS distintas, DIBUJADAS desde la ROM por tools/pinta_ronda.py
            (sin emulador); tools/coteja_rondas.py comprueba que salen iguales a las del cartucho ejecutado
  claves    la pantalla de la clave tras la sala 1 y la de la palabra especial (cartucho ejecutado)
  pantallas el titulo, el menu, la clave, la ronda elegida, el editor y GAME OVER
  demo      GIF de la demostracion de fabrica (0x4206, ronda 86), jugada por el cartucho

Uso: imagenes.py rondas|claves|pantallas|sprites|demo|todo <carpeta>
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import egg_formatos as F  # noqa: E402
import guion  # noqa: E402
import vdp  # noqa: E402
from egg_run import Juego, pulsa  # noqa: E402

ROM = open(os.path.join(os.path.dirname(AQUI), "eggerland.rom"), "rb").read()


def foto(g, escala=1):
    return vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=escala)


def en_pc(g, pc, hacer, siempre=False):
    """Llama a hacer(g) justo cuando el PC llega a `pc` (una vez, o cada vez con siempre)."""
    hecho = []
    antes = g.vigila

    def v(p):
        if p == pc and (siempre or not hecho):
            hecho.append(1)
            hacer(g)
        if antes:
            antes(p)
    g.vigila = v
    return lambda: setattr(g, "vigila", antes)


def rondas(carpeta, hasta=105):
    """Las 105 rondas y las 10 salas BONUS distintas, DIBUJADAS desde la ROM (tools/pinta_ronda.py: el
    marco, las dos capas de la tabla 0xAAD7, monta_sala 0x6716 y el primer paso del bucle, con los
    patrones, colores y sprites del cartucho). Sin emulador: tools/coteja_rondas.py comprueba que
    salen iguales, tabla de nombres y pixeles, a lo que pinta el cartucho ejecutado."""
    import pinta_ronda
    os.makedirs(carpeta, exist_ok=True)
    for n in range(1, hasta + 1):
        pinta_ronda.imagen(n).save(os.path.join(carpeta, "ronda_%03d.png" % n))
    vistas = set()
    for s in range(1, 21):                       # las salas 11-20 repiten las 1-10 (tabla 0x6D80)
        dire = F.direccion_ronda(ROM, 1, s)
        if dire not in vistas:
            pinta_ronda.imagen(1, s).save(os.path.join(carpeta, "sala_bonus_%02d.png" % s))
        vistas.add(dire)
    print("rondas", hasta, "salas", len(vistas))
    return 0


def fotos_de_la_clave(carpeta):
    """La pantalla de la clave tras la sala BONUS 1 y la de la palabra especial tras la ronda 100,
    del cartucho ejecutado (el mismo recorrido que tools/coteja_rondas.py)."""
    import coteja_rondas

    def en_clave(g, que):
        if que == "sala 1":
            foto(g).save(os.path.join(carpeta, "clave_tras_sala.png"))
        if que == "palabra":
            foto(g).save(os.path.join(carpeta, "palabra_especial.png"))
    coteja_rondas.recorre(lambda g, n, s: None, 105, en_clave)
    return 0


def pantallas(carpeta):
    """Devuelve {nombre: (vram, registros)} para el cotejo con openMSX (tools/coteja_pantallas.py)."""
    os.makedirs(carpeta, exist_ok=True)
    vistas = {}

    def guarda(g, nombre, esperar=20):
        g.cuadros(esperar)
        foto(g).save(os.path.join(carpeta, nombre))
        vistas[nombre[:-4]] = (bytes(g.vdp.vram), bytes(g.vdp.regs))
        print(nombre, g.cuadro)

    # titulo, menu, clave y eleccion de ronda (TYPE A)
    g = Juego()
    g.arranca()
    guion.suelta(g, 30)
    assert g.hasta_pc(0xB30C) == 0xB30C
    guarda(g, "titulo.png", 0)
    pulsa(g, ["espacio"]); g.cuadros(3); guion.suelta(g)
    assert g.hasta_pc(guion.MENU) == guion.MENU
    guarda(g, "menu.png", 0)
    guion.boton_en(g, guion.MENU)
    assert g.hasta_pc(guion.CLAVE) == guion.CLAVE
    guarda(g, "clave.png", 0)
    for _ in range(5):
        guion.boton_en(g, guion.CLAVE)
    assert g.hasta_pc(guion.RONDA) == guion.RONDA
    guarda(g, "elige_ronda.png", 0)
    # GAME OVER: la ultima vida
    guion.boton_en(g, guion.RONDA)
    assert g.hasta_pc(0x4277) == 0x4277
    g.mem[0xC811] = 1
    g.mem[0xD210] = 1
    assert g.hasta_pc(0xAF35, 3000) == 0xAF35
    guarda(g, "game_over.png", 30)
    # el editor (CONSTRUCTION)
    g = Juego()
    g.arranca()
    guion.suelta(g, 30)
    assert g.hasta_pc(0xB30C) == 0xB30C
    pulsa(g, ["espacio"]); g.cuadros(3); guion.suelta(g)
    guion.palanca_en(g, guion.MENU, "abajo")
    guion.palanca_en(g, guion.MENU, "abajo")
    guion.boton_en(g, guion.MENU)
    assert g.hasta_pc(0x988E) == 0x988E
    guarda(g, "editor.png", 10)
    for nombre in ("editor_cast.png", "editor_power.png", "editor_filer.png"):
        g.buffer.append(0x18)                    # SELECT: la opcion siguiente (0xD90F)
        guarda(g, nombre, 15)
    return vistas


def tiras_claves(carpeta):
    """Cada clave como una tira de sus iconos (16x16, 4 de hueco), recortados de la pantalla de la clave
    (clave.png, sacada por pantallas): el icono n esta en la fila 3 + 3 * ((n - 1) // 7) y la columna
    6 + 3 * ((n - 1) % 7), en caracteres (0xAE98)."""
    from PIL import Image
    fondo = Image.open(os.path.join(carpeta, "clave.png"))
    os.makedirs(os.path.join(carpeta, "claves"), exist_ok=True)

    def tira(iconos, nombre):
        im = Image.new(fondo.mode, (20 * len(iconos) - 4, 16))
        if fondo.mode == "P":
            im.putpalette(fondo.getpalette())
        for i, ic in enumerate(iconos):
            x, y = 8 * (6 + 3 * ((ic - 1) % 7)), 8 * (3 + 3 * ((ic - 1) // 7))
            im.paste(fondo.crop((x, y, x + 16, y + 16)), (20 * i, 0))
        im.save(os.path.join(carpeta, "claves", nombre + ".png"))
        im.resize((im.width * 2, im.height * 2), Image.NEAREST).save(os.path.join(carpeta, "claves", nombre + "_x2.png"))
    for ronda, iconos in F.claves(ROM):
        tira(iconos, "clave_%03d" % ronda)
    tira(F.palabra_especial(ROM), "palabra_especial")
    print("claves: 20 y la palabra especial")


def dobles(carpeta, nombres):
    """La version al doble (NEAREST) de cada imagen pequena, para ensenarla; enlaza a la real."""
    from PIL import Image
    for n in nombres:
        im = Image.open(os.path.join(carpeta, n + ".png"))
        im.resize((im.width * 2, im.height * 2), Image.NEAREST).save(os.path.join(carpeta, n + "_x2.png"))


def hoja_sprites(carpeta, colores=None):
    """Los 56 dibujos de sprite de la ROM (0x9287, descomprimidos con 0x6CB8), 8 por fila, cada uno en el color o
    los colores con que sale en pantalla (colores = {dibujo: [colores]}; un dibujo con dos colores sale dos veces,
    uno junto al otro). Escribe sprites.png (1:1) y sprites_x3.png. Cada dibujo de 16x16: 32 bytes, los cuatro 8x8
    arriba-izquierda, abajo-izquierda, arriba-derecha, abajo-derecha."""
    from PIL import Image
    spr, _ = F.patrones(ROM, 0x9287)
    colores = colores or {}
    casillas = [(n, c) for n in range(56) for c in (colores.get(n * 4) or [15])]
    filas = (len(casillas) + 7) // 8
    im = Image.new("P", (8 * 20 + 4, filas * 20 + 4), 1)
    pal = []
    for c in vdp.PALETA:
        pal += list(c)
    im.putpalette(pal + [0] * (768 - len(pal)))
    for k, (n, c) in enumerate(casillas):
        _pinta_dibujo(im, spr, n, c, 4 + 20 * (k % 8), 4 + 20 * (k // 8))
    im.save(os.path.join(carpeta, "sprites.png"))
    im.resize((im.width * 3, im.height * 3), Image.NEAREST).save(os.path.join(carpeta, "sprites_x3.png"))
    print("sprites: %d dibujos, %d casillas" % (56, len(casillas)))
    return casillas


def _pinta_dibujo(im, spr, n, tinta, x0, y0):
    for b in range(32):
        fila = spr[n * 32 + b]
        px, py = (8 if b >= 16 else 0), b % 16
        for i in range(8):
            if fila & (0x80 >> i):
                im.putpixel((x0 + px + i, y0 + py), tinta)


# Los personajes como salen en pantalla, por la rutina que los pone (tools/sprites_medidos.json: lo que pide cada
# llamada a sprite_doble/pon_sprite medido con tools/sprites_vistos.py; el fuego y la salida del huevo, del codigo).
GRUPOS = [
    ("calavera", ["5BEC"]),
    ("rodador", ["5B76", "5A21", "5A60"]),
    ("rayo", ["5553"]),
    ("fuego", [["0C:8"], ["10:8"], ["14:8"], ["18:8"], ["1C:8"], ["20:8"], ["24:8"], ["28:8"]]),
    ("huevo", ["4D9D", ["B0:11"], ["B4:11"]]),
    ("bloque", ["5E12"]),
    ("disparo", ["5120"]),
    ("protagonista", ["43FD"]),
]


def grupos_de_personajes():
    """[(nombre, [[(dibujo, color), ...], ...])]: cada personaje con sus sprites en el orden de la tabla."""
    medido = json.load(open(os.path.join(AQUI, "sprites_medidos.json"), encoding="utf-8"))
    sale = []
    for nombre, fuentes in GRUPOS:
        lista = []
        for f in fuentes:
            claves = sorted(medido["llamadas"][f]) if isinstance(f, str) else ["_".join(f)]
            for k in claves:
                capas = [(int(c.split(":")[0], 16), int(c.split(":")[1])) for c in k.split("_")]
                if capas not in lista:
                    lista.append(capas)
        sale.append((nombre, lista))
    return sale


def hoja_personajes(carpeta):
    """Una tira por grupo (personajes/<grupo>.png 1:1 y _x3): cada personaje montado como lo ensena el VDP, con el
    sprite de numero mas bajo encima."""
    from PIL import Image
    spr, _ = F.patrones(ROM, 0x9287)
    pal = []
    for c in vdp.PALETA:
        pal += list(c)
    os.makedirs(os.path.join(carpeta, "personajes"), exist_ok=True)
    hecho = []
    for nombre, lista in grupos_de_personajes():
        im = Image.new("P", (20 * len(lista) + 4, 24), 1)
        im.putpalette(pal + [0] * (768 - len(pal)))
        for k, capas in enumerate(lista):
            for d, c in reversed(capas):
                _pinta_dibujo(im, spr, d // 4, c, 4 + 20 * k, 4)
        im.save(os.path.join(carpeta, "personajes", nombre + ".png"))
        im.resize((im.width * 3, im.height * 3), Image.NEAREST).save(
            os.path.join(carpeta, "personajes", nombre + "_x3.png"))
        hecho.append((nombre, lista))
    print("personajes:", ", ".join("%s %d" % (n, len(l)) for n, l in hecho))
    return hecho


def demo(carpeta, nombre="demo.gif"):
    """La demostracion de fabrica (0x4206, ronda 86): del titulo sin tocar nada a 0x40DF, y cada cuadro hasta
    que vuelve al titulo (0xB2DA)."""
    os.makedirs(carpeta, exist_ok=True)
    g = Juego()
    g.arranca()
    pulsa(g, [])
    assert g.hasta_pc(0x40DF, 3000) == 0x40DF
    assert g.hasta_pc(0x4277) == 0x4277
    gif = vdp.Gif()
    fin = []
    quita = en_pc(g, 0xB2DA, lambda g: fin.append(1))
    n = 0
    while not fin and n < 6000:
        g.un_cuadro()
        gif.pon(foto(g))
        n += 1
    quita()
    gif.guarda(os.path.join(carpeta, nombre))
    print(nombre, n, "cuadros", len(gif), "imagenes", "ronda", g.mem[0xD2D4])
    return 0


def main(argv):
    if len(argv) < 2:
        sys.exit(__doc__)
    que, carpeta = argv[0], argv[1]
    if que in ("rondas", "todo"):
        rondas(os.path.join(carpeta, "rondas"), int(argv[2]) if len(argv) > 2 else 105)
    if que in ("claves", "todo"):
        fotos_de_la_clave(carpeta)
    if que in ("pantallas", "todo"):
        pantallas(carpeta)
        tiras_claves(carpeta)
        dobles(carpeta, ["titulo", "menu", "clave", "elige_ronda", "game_over", "editor", "editor_cast",
                         "editor_power", "editor_filer", "clave_tras_sala", "palabra_especial"])
    if que in ("sprites", "todo"):
        medido = json.load(open(os.path.join(AQUI, "sprites_medidos.json"), encoding="utf-8"))
        hoja_sprites(carpeta, {int(k, 16): v for k, v in medido["colores"].items()})
        hoja_personajes(carpeta)
    if que in ("demo", "todo"):
        demo(carpeta)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
