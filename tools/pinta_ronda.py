#!/usr/bin/env python3
"""Las rondas DIBUJADAS desde la ROM, sin ejecutar el cartucho: el codigo del juego pasado a Python.

  marco()          0x699C marco_y_marcador: ladrillo (0x6A41), columna 24 (0x70), huecos (0x6A44),
                   TOP/1UP (0x6A4A, 0x6A4E), POWER y ROUND o TIME (0x6A56, 0x6A5C / 0x6A68),
                   el jugador 0xD4 (casilla 0x340E) y el huevo 0xCC (0x3412) del marcador
  capas(cas)       0x99E0 ronda_hl_a_capas: cada codigo de casilla, buscado en la tabla de piezas
                   0xAAD7 (9 bytes: codigo, 4 caracteres de la capa 0xD97D, 4 de la capa 0xDB61);
                   0x88 (jugador) y 0xF0 (cofre) usan la entrada vacia, 0xF8 la de 0xAAF2;
                   0x08-0x0B no se copia a la primera capa ni 0xD0-0xD3 a la segunda
  monta(...)       0x6716 monta_sala: el cofre (pieza 0x08), y las dos capas leidas casilla a casilla
                   (el caracter de arriba a la izquierda, 0x690F) con las reglas de 0x67E8 y 0x680F
  pinta_casilla    0x65E6 con sus formas (0x6652-0x66B5)
  marcador         0x47FD las marcas (tabla 0x4860), 0x5DAB el numero de ronda, 0x5D8D los disparos

La pantalla se pinta con los patrones y colores de la ROM (0x8B97, 0x9097, 0x9687/0x97D8) y los
sprites del jugador con sus dibujos (0x9287). El emulador NO pinta nada: solo se usa en
tools/coteja_rondas.py para comprobar que la tabla de nombres y la imagen salen iguales.
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import egg_formatos as F  # noqa: E402

ROM = open(os.path.join(os.path.dirname(AQUI), "eggerland.rom"), "rb").read()


def b(a):
    return ROM[a - 0x4000]


def texto(a):
    """Los caracteres de la ROM desde `a` hasta el 0xFF (lo que escribe 0x66B6)."""
    out = []
    while b(a) != 0xFF:
        out.append(b(a))
        a += 1
    return out


class Pantalla:
    """La tabla de nombres (32 x 24) como la deja el cartucho."""

    def __init__(self):
        self.t = bytearray(768)

    def escribe(self, vram, cars):
        for i, c in enumerate(cars):
            self.t[vram - 0x1800 + i] = c
        return vram + len(cars)

    def pinta_casilla(self, hl, a):
        """0x65E6: la pieza A en la casilla HL (H columna, L fila, en medias casillas)."""
        ix = [a, (a + 1) & 0xFF, (a + 2) & 0xFF, (a + 3) & 0xFF]
        if a == 0:
            ix = [0, 0, 0, 0]
        if a == 1:
            ix = [1, 1, 1, 1]
        if a == 0x04:                       # pieza_abajo: A, A+1 abajo (A cambia a A+1)
            ix[2], ix[3] = a, a + 1
            a += 1
        if a == 0x06:                       # pieza_6: A, A, A+1, A+1
            ix[1] = a
            a += 1
            ix[2] = ix[3] = a
        if a == 0x70:
            ix[2], ix[3] = a, a + 1
            a += 1
        if a == 0xB0:                       # 0xA0, A, 0xA2, A+1
            ix = [0xA0, a, 0xA2, a + 1]
            a += 1
        if a == 0xB2:                       # A, 0xA5, A+1, 0xA7
            ix[1] = 0xA5
            a += 1
            ix[2] = a
            ix[3] = 0xA7
        if a == 0xBA:                       # A+2, A+3, A, A+1
            ix = [a + 2, a + 3, a, a + 1]
        if a == 0x5C:
            ix = [0x5C] * 4
        h, l = hl >> 8, hl & 0xFF
        v = 0x1800 + (l // 2) * 32 + h // 2     # 0x658F dir_nombres
        self.escribe(v, ix[:2])
        self.escribe(v + 32, ix[2:])


def marco(p, sala, dos_jugadores=False):
    """0x699C marco_y_marcador."""
    ladrillo = texto(0x6A41)
    v = 0x1800
    for _ in range(17):
        v = p.escribe(v, ladrillo)
    v = 0x183E
    for _ in range(21):
        v = p.escribe(v, ladrillo)
        v = p.escribe(v, ladrillo)
        v += 0x1C
    for _ in range(17):
        v = p.escribe(v, ladrillo)
    v = 0x1838
    for _ in range(22):
        p.escribe(v, [0x70])
        v += 0x20
    for v in (0x1979, 0x1A79, 0x1A99):
        p.escribe(v, texto(0x6A44))
    p.escribe(0x1839, texto(0x6A4A))
    p.escribe(0x1879, texto(0x6A4E))
    if dos_jugadores:
        p.escribe(0x18B9, texto(0x6A52))
    p.escribe(0x1999, texto(0x6A56))
    p.escribe(0x1AB9, texto(0x6A68 if sala else 0x6A5C))
    p.pinta_casilla(0x340E, 0xD4)
    p.pinta_casilla(0x3412, 0xCC)


def piezas():
    """La tabla 0xAAD7: {codigo: (direccion de la entrada)}; 28 entradas de 9 bytes."""
    return {b(0xAAD7 + 9 * i): 0xAAD7 + 9 * i for i in range(28)}


def capas(cas):
    """0x99E0: los 121 codigos a las dos capas de 22 x 22 caracteres (0xD97D y 0xDB61)."""
    tabla = piezas()
    c1, c2 = bytearray(484), bytearray(484)
    for i, cod in enumerate(cas):
        if cod in (0x88, 0xF0):
            e = 0xAAD7
        elif cod == 0xF8:
            e = 0xAAF2
        else:
            e = tabla[cod]
        f, c = divmod(i, 11)
        o = 2 * f * 22 + 2 * c
        # copia_si_no_08 (capa 0xD97D) y copia_si_no_d0 (capa 0xDB61): por filas de dos
        for capa, base, malo in ((c1, e + 1, range(0x08, 0x0C)), (c2, e + 5, range(0xD0, 0xD4))):
            for fila in range(2):
                x = b(base + 2 * fila)
                if x not in malo:
                    capa[o + 22 * fila] = x
                    capa[o + 22 * fila + 1] = b(base + 2 * fila + 1)
    return c1, c2


def casilla_a_pos(x):
    """0x6705: columna en el nibble alto, fila en el bajo -> H = col*4+4, L = fila*4+2."""
    return ((x >> 4) * 4 + 4) << 8 | ((x & 0x0F) * 4 + 2)


def monta(p, ronda, sala):
    """0x6716 monta_sala (y lo que pinta: 0x67E8, 0x680F). Devuelve lo que pone como sprites."""
    a = F.direccion_ronda(ROM, ronda, sala)
    marcas, jugador, cofre, cas, _ = F.ronda(ROM, a)
    c1, c2 = capas(cas)
    if not sala:
        p.pinta_casilla(casilla_a_pos(cofre), 0x08)
    rodadores, dragones, medusas = [], [], []
    for capa, regla in ((c1, 1), (c2, 2)):
        for i in range(121):
            f, c = divmod(i, 11)
            hl = (c * 4 + 4) << 8 | (f * 4 + 2)
            x = capa[2 * f * 22 + 2 * c]
            if regla == 1:
                if x & 0xFC == 0x04 or x & 0xF0 == 0x10:
                    p.pinta_casilla(hl, x)
                continue
            if x == 0xFC:                    # el bloque verde
                x = 0x74
            if x & 0xF8 == 0x70:
                p.pinta_casilla(hl, x)
            if x == 0xEC:                    # el corazon de los disparos
                x = 0x7C
                p.pinta_casilla(hl, x)
            if x in (0x78, 0x5C):
                p.pinta_casilla(hl, x)
            if x & 0xF0 == 0x60:             # agua con corriente: se pinta como agua quieta
                p.pinta_casilla(hl, 0x5C)
            if x & 0xF0 == 0x80:
                p.pinta_casilla(hl, x)
            if x & 0xF0 == 0x90:             # rodador: solo en el mapa (va con sprites)
                rodadores.append(hl)
            if x in (0xB8, 0xC4):
                p.pinta_casilla(hl, x)
            if x == 0xC4:
                medusas.append(hl)
            if x == 0xB2:
                x = 0xA4
            if x == 0xB4:
                x = 0xA8
            if x & 0xF0 == 0xA0:
                p.pinta_casilla(hl, x)
                dragones.append((hl, b(0x68F9 + ((x >> 2) & 3))))   # apunta_salida3: el sentido
    jug = casilla_a_pos(jugador)
    primera_vuelta(p, sala, jug, dragones, medusas)
    return marcas, jug, rodadores


def primera_vuelta(p, sala, jug, dragones, medusas):
    """Lo que cambia el primer paso del bucle 0x4277 en la tabla de nombres, antes de la imagen:
    0x54D4 despiertan_dragones: en la sala BONUS (no hay cofre que abrir) despiertan ya, salvo los
           que miran arriba (1): 0xB0 a la derecha (3), 0xB4 abajo (5), 0xB2 a la izquierda (7)
    0x4BDC ojos_vigilan (no en la sala BONUS): la medusa a menos de una casilla (4 medias) de la
           fila o la columna del jugador pone la cara 0xC8; si no, la 0xC4"""
    if sala:
        for hl, sentido in dragones:
            if sentido != 1:
                p.pinta_casilla(hl, {3: 0xB0, 5: 0xB4}.get(sentido, 0xB2))
        return
    for hl in medusas:
        cerca = abs((hl & 0xFF) - (jug & 0xFF)) < 4 or abs((hl >> 8) - (jug >> 8)) < 4
        p.pinta_casilla(hl, 0xC8 if cerca else 0xC4)


def cifras(n, cuantas):
    """0x5DC2 / 0x6B15: un cero delante sale en blanco (0x20)."""
    s = str(n).rjust(cuantas, "0")
    out, visto = [], False
    for i, d in enumerate(s):
        if d != "0" or visto or i == cuantas - 1:
            visto = True
            out.append(0x30 | int(d))
        else:
            out.append(0x20)
    return out


def marcador(p, ronda, sala, marcas):
    """0x47FD pinta_marcas, 0x5DAB pinta_ronda y 0x5D8D pinta_disparos al empezar la ronda."""
    if not sala:
        sitios = ((0x341A, 0x19D9, 0x31), (0x341E, 0x1A19, 0x32), (0x3422, 0x1A59, 0x33))
        for m, (hl, v, num) in zip(marcas, sitios):
            if not m & 0xC0:
                break
            p.pinta_casilla(hl, b(0x4860 + ((m >> 6) & 3) - 1))
            p.escribe(v, [num])
    p.escribe(0x1ADA, cifras(sala or ronda, 3))
    if not sala:
        p.escribe(0x195C, cifras(0, 2))      # 0xD0D0: ningun disparo al empezar


def tabla_de_nombres(ronda, sala=0):
    p = Pantalla()
    marco(p, sala)
    marcas, jug, rod = monta(p, ronda, sala)
    marcador(p, ronda, sala, marcas)
    return bytes(p.t), jug, rod


# Los registros del VDP: INIGRP (SCREEN 2) con sprites de 16 x 16 (0x4062: bit 1 de 0xF3E0) y el
# borde BDRCLR = 1 (0x405D). Las dos tablas de atributos se alternan cada cuadro (0x43DA); con mas
# de 4 sprites en una linea cada una deja ver otros. Se pinta la de 0x1B80 (R#5 = 0x37), en la que
# el jugador va de los primeros (tabla 0x6478), como en el cuadro del cotejo.
REGS = bytes([0x02, 0xE2, 0x06, 0xFF, 0x03, 0x37, 0x07, 0x01])


def pon_sprite(v, n, y, x, dibujo, color):
    """0x643A: el sprite n en la tabla 0x1B00 y en el sitio que le da 0x6478 en la de 0x1B80."""
    v[0x1B00 + 4 * n:0x1B04 + 4 * n] = bytes([y, x, dibujo, color])
    m = 0x1B80 + 4 * b(0x6478 + n)
    v[m:m + 4] = bytes([y, x, dibujo, color])


def vram(ronda, sala=0):
    """La VRAM entera de la ronda, con lo que deja en ella el cartucho y nada mas que la ROM."""
    v = bytearray(0x4000)
    pat, _ = F.patrones(ROM, 0x8B97)        # 0x6B59 carga_graficos: los mismos en los tres tercios
    col, _ = F.rle(ROM, 0x9097)
    pf, _ = F.patrones(ROM, 0x9687)         # carga_sprites: los caracteres 0xF0-0xFF
    cf, _ = F.rle(ROM, 0x97D8)
    for t in range(3):
        v[t * 0x800:t * 0x800 + 0x800] = pat
        v[0x2000 + t * 0x800:0x2800 + t * 0x800] = col
        v[t * 0x800 + 0x780:t * 0x800 + 0x800] = pf[0x140:0x1C0]
        v[0x2780 + t * 0x800:0x2800 + t * 0x800] = cf[0x140:0x1C0]
        v[0x2008 + t * 0x800:0x2010 + t * 0x800] = bytes([0x01]) * 8   # 0x4C14 colores_agua: 0xD21C = 1
    spr, _ = F.patrones(ROM, 0x9287)
    v[0x3800:0x3800 + len(spr)] = spr
    nombres, jug, rodadores = tabla_de_nombres(ronda, sala)
    v[0x1800:0x1B00] = nombres
    v[0x1B00:0x1C00] = bytes([0xD1]) * 0x100                # 0x412C sprites_fuera: las dos tablas
    # 0x43F5 dibuja_jugador: sprites 0x1B y 0x1C; Y = fila*4-1, X = columna*4 (0x657A);
    # dibujo 0x98 en blanco (0x41CF, 0x4199) y 0x80 en azul (0x41C5, 0x4163)
    y, x = (jug & 0xFF) * 4 - 1, (jug >> 8) * 4
    pon_sprite(v, 0x1B, y, x, 0x98, 0x0F)
    pon_sprite(v, 0x1C, y, x, 0x80, 0x04)
    # 0x5A65 rodadores_andan: cada rodador quieto con sprite_rodador (0x5B6A), sprites 0x0C, 0x0E...
    # Mira abajo (sentido 5, 0x67CF): fila 2 de la tabla 0x650B; quieto = su primer dibujo y, en
    # vertical con la fila par, el segundo (0x6498 anima). Colores 8 (0x4178) y 0x0F (0x41AA).
    fila = 0x650B + 4 * (5 // 2)
    quieto, paso = b(fila), b(fila + 1)
    for k, hl in enumerate(rodadores):
        y, x = (hl & 0xFF) * 4 - 1, (hl >> 8) * 4
        pon_sprite(v, 0x0C + 2 * k, y, x, paso, 0x08)
        pon_sprite(v, 0x0D + 2 * k, y, x, quieto, 0x0F)
    return bytes(v)


def imagen(ronda, sala=0, escala=1):
    import vdp
    return vdp.imagen(vram(ronda, sala), REGS, escala=escala)
