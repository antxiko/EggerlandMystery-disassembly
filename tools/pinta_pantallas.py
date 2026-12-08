#!/usr/bin/env python3
"""Las pantallas fijas DIBUJADAS desde la ROM, sin ejecutar el cartucho: sus rutinas pasadas a Python.

Cada pantalla empieza con la VRAM que dejan las cargas del cartucho (carga_graficos 0x6B6A, carga_sprites
0x6BA0) y sigue los pasos de su rutina con los datos de la ROM. El emulador no pinta nada: solo se usa
en tools/coteja_pantallas_rom.py para comprobar que la tabla de nombres y la imagen salen iguales.

  titulo       0xB2F8: graficos_titulo (0xB506, 0xB585), pantalla_titulo (0xB3F0), texto de abajo (0xB5DF)
  menu         0xB31B: el menu de abajo (0xB631) y flecha_menu (0xB362)
  clave        0xAC67: editor_cursor (0xABD3), editor_sprites, fondo_clave (0xB0B8), textos_clave, ronda 1
  elige_ronda  la clave con cinco veces el primer icono (pon_icono 0xAF5C), que no es ninguna clave:
               ronda 1 y los cursores fuera (CLRSPR, 0xADA5)
  palabra_especial  la misma pantalla en el modo SPECIAL WORD (0xD864 = 1)
  game_over    0xAF03 pantalla_fin sobre la ronda 1 con la ultima vida perdida: la ventana 0xB27D en
               la capa 1 (0xAC43, 16 de ancho) volcada al campo (0x9AC4) y la cuenta "10" (0xAC1E)
  clave_tras_sala   0xAE35 muestra_clave tras la sala BONUS 1 (ronda 6) sin enemigos: la ventana
               0xB212 (14 de ancho), los 5 iconos de la clave (0xAE66), el de la palabra especial
               (0xAEE2) y su numero (0xAECD)
  editor, editor_cast, editor_power, editor_filer   0x9875 CONSTRUCTION con la ronda 1 del juego y
               las opciones 1-4 con SELECT (0x9E89): FIELD, CAST, POWER (0xA104) y FILER (0x9F00)

Los cursores del editor y de la clave cambian de color cada cuadro (0x999E); se pintan con el primero,
0x0E (0x98FE).
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import egg_formatos as F  # noqa: E402
import pinta_ronda as R  # noqa: E402

ROM = R.ROM
b = R.b
# INIGRP (SCREEN 2) con sprites de 16 x 16 y borde 1 (0x405D); tabla de atributos 0x1B00
REGS = bytes([0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x01])


class Vram(bytearray):
    def __init__(self):
        super().__init__(0x4000)

    def ldirvm(self, dst, datos):
        self[dst:dst + len(datos)] = bytes(datos)

    def filvrm(self, dst, n, v):
        self[dst:dst + n] = bytes([v]) * n

    def texto_0(self, v, a):
        """0xA0D3: los caracteres de la ROM desde `a` hasta un 0."""
        while b(a):
            self[v] = b(a)
            v += 1
            a += 1
        return v

    def texto_bloque(self, v, a, n, ancho=7):
        """0x9B3F: n caracteres de la ROM en filas de `ancho` (salto a la fila siguiente: 32)."""
        for i in range(n):
            self[v + 32 * (i // ancho) + i % ancho] = b(a + i)

    def clrspr(self):
        """BIOS CLRSPR en SCREEN 2 con sprites de 16 x 16: Y = 209, X = 0, dibujo 4n, color 15."""
        for n in range(32):
            self[0x1B00 + 4 * n:0x1B04 + 4 * n] = bytes([209, 0, 4 * n, 15])

    def imagen(self, regs=REGS, escala=1):
        import vdp
        return vdp.imagen(bytes(self), regs, escala=escala)


def cargas():
    """carga_graficos (0x6B6A) y carga_sprites (0x6BA0): lo que hay en la VRAM al llegar al titulo."""
    v = Vram()
    pat, _ = F.patrones(ROM, 0x8B97)
    col, _ = F.rle(ROM, 0x9097)
    for t in range(3):
        v.ldirvm(t * 0x800, pat)
        v.ldirvm(0x2000 + t * 0x800, col)
    spr, _ = F.patrones(ROM, 0x9287)
    v.ldirvm(0x3800, spr[:0x800])
    pf, _ = F.patrones(ROM, 0x9687)
    cf, _ = F.rle(ROM, 0x97D8)
    for t in range(3):
        v.ldirvm(t * 0x800 + 0x780, pf[0x140:0x1C0])
        v.ldirvm(0x2780 + t * 0x800, cf[0x140:0x1C0])
    v.filvrm(0x1800, 0x300, 0)                     # 0x6B52 limpia_pantalla
    v.clrspr()                                     # 0x40AF titulo: CLRSPR
    return v


def texto_abajo(v, a):
    """0xB3DE: un texto RLE a las 7 filas de abajo (0x1A20, 224 bytes)."""
    t, _ = F.rle(ROM, a)
    v.ldirvm(0x1A20, t[:0xE0])


def titulo():
    v = cargas()
    # 0xB38E graficos_titulo: 216 bytes (27 caracteres) en los tres tercios, patrones y colores
    p, _ = F.patrones(ROM, 0xB506)
    c, _ = F.rle(ROM, 0xB585)
    for t in range(3):
        v.ldirvm(t * 0x800, p[:0xD8])
        v.ldirvm(0x2000 + t * 0x800, c[:0xD8])
    # 0xB3CA pantalla_titulo: la pantalla RLE (sus 15 filas; el resto lo tapan las dos ordenes siguientes)
    n, _ = F.rle(ROM, 0xB3F0)
    v.ldirvm(0x1800, n)
    v.filvrm(0x19E0, 0x40, 0x20)
    texto_abajo(v, 0xB5DF)
    return v


def flecha_menu(v, opcion=0, jugadores=0):
    """0xB362: borra las tres flechas, pone la 0x5E en la opcion y el numero de jugadores."""
    for k in range(3):
        v[0x1A6A + 32 * k] = 0x20
    v[0x1A6A + 32 * opcion] = 0x5E
    v[0x1A2D] = 0x31 + jugadores


def menu():
    v = titulo()
    texto_abajo(v, 0xB631)
    flecha_menu(v)
    return v


def recarga_graficos(v):
    """0xB2F0: al pulsar en el titulo, carga_graficos otra vez (tambien los caracteres 0xF0-0xFF)."""
    pat, _ = F.patrones(ROM, 0x8B97)
    col, _ = F.rle(ROM, 0x9097)
    for t in range(3):
        v.ldirvm(t * 0x800, pat)
        v.ldirvm(0x2000 + t * 0x800, col)


def editor_sprites(v, paleta, campo, color=0x0E):
    """0x9979: los dos cursores (fila, columna en caracteres) como sprites 0 y 1: Y = fila*8-1, X = col*8."""
    for k, (f, c) in enumerate((paleta, campo)):
        v[0x1B00 + 4 * k:0x1B04 + 4 * k] = bytes([(f * 8 - 1) & 0xFF, c * 8, 0, color])
    v[0x1B08] = 0xD0


def tres_cifras(v, dst, n):
    """0xAC17: tres cifras con los ceros de delante en blanco."""
    v.ldirvm(dst, R.cifras(n, 3))


def clave(modo=0, v=None):
    """0xAC67 pantalla_clave (0 PASSWORD, 1 SPECIAL WORD), al llegar a la espera del cursor (0xACA4).
    Desde el menu (TYPE A), o sobre la VRAM de la partida si se da `v`."""
    if v is None:
        v = menu()
        recarga_graficos(v)                        # 0xB2F0, al pulsar en el titulo
    v.ldirvm(0x3800, ROM[0xABD3 - 0x4000:0xABD3 - 0x4000 + 0x20])   # 0x98EB editor_cursor
    campo = (0x13, 6 if modo else 7)
    editor_sprites(v, (3, 6), campo)
    n, _ = F.rle(ROM, 0xB0B8)                      # 0xAFB9 fondo_clave
    v.ldirvm(0x1800, n[:0x300])
    if modo:                                       # 0xAFE8 textos_clave
        v.texto_0(0x1829, 0xB024)
        v.texto_0(0x1A49, 0xB024)
    else:
        v.texto_0(0x182B, 0xB033)
        v.texto_0(0x1A47, 0xB033)
        v.texto_0(0x1A54, 0xB03E)
        v.texto_0(0x1A74, 0xB044)
        tres_cifras(v, 0x1A95, 1)                  # 0xAFCE pinta_ronda_elegida: la ronda 1
    return v


def pon_iconos(v, iconos, modo=0):
    """icono_elegido (0xACFC) y pon_icono (0xAF5C): los 2x2 caracteres de cada icono, leidos de la
    pantalla en su sitio de la paleta, al hueco siguiente de la clave (desde la columna 7 o 6, de 2 en 2)."""
    col = 6 if modo else 7
    for ic in iconos:
        f, c = 3 + 3 * ((ic - 1) // 7), 6 + 3 * ((ic - 1) % 7)
        o = 0x1800 + 32 * f + c
        cars = bytes(v[o:o + 2]) + bytes(v[o + 32:o + 34])
        d = 0x1800 + 32 * 0x13 + col
        v.ldirvm(d, cars[:2])
        v.ldirvm(d + 32, cars[2:])
        col += 2


def elige_ronda():
    v = clave()
    pon_iconos(v, [1] * 5)
    v.clrspr()                                     # 0xADA5 elige_ronda_clave: CLRSPR
    return v


def palabra_especial():
    """Tras la sala BONUS de la ronda 100 (0x6183), pantalla_clave en modo 1 sobre la VRAM de la partida."""
    return clave(1, sobre_la_ronda(100, 0))


def bcd_cero(v, dst, cifras):
    """pinta_bcd3 (0x6AFB) y las vidas (0x6AE5) a cero: blancos y un 0 al final."""
    v.ldirvm(dst, [0x20] * (cifras - 1) + [0x30])


def capa_en_pantalla(v, capa, ceros=False):
    """0x9AC8 editor_capa: 22 x 22 caracteres desde 0x1822; con 0xD875 a 0 los ceros no se escriben."""
    for f in range(22):
        for c in range(22):
            x = capa[22 * f + c]
            if x or ceros:
                v[0x1822 + 32 * f + c] = x


def rectangulo(capa, a_rle, destino, ancho, salto):
    """0xAC43 copia_rectangulo: la pantalla RLE en filas de `ancho`, saltando `salto` en la capa, hasta un 0."""
    t, _ = F.rle(ROM, a_rle)
    o, d = 0, destino - 0xD97D
    while True:
        capa[d:d + ancho] = t[o:o + ancho]
        o += ancho
        d += ancho
        if t[o] == 0:
            return
        d += salto


def sobre_la_ronda(ronda, sala):
    """La VRAM de la ronda (tools/pinta_ronda.py) con los sprites fuera (0x6196 sprites_fuera)."""
    v = Vram()
    v.ldirvm(0, R.vram(ronda, sala))
    v.filvrm(0x1B00, 0x100, 0xD1)
    return v


def game_over():
    v = sobre_la_ronda(1, 0)
    # 0x6AB9 pinta_marcador tras perder la ultima vida: record y puntos a 0, 0 vidas
    bcd_cero(v, 0x1859, 5)
    bcd_cero(v, 0x1899, 5)
    bcd_cero(v, 0x191C, 2)
    capa = bytearray([0x20]) * 0x1E4                # 0xAC57 capas_a_espacio
    rectangulo(capa, 0xB27D, 0xDA04, 16, 6)
    capa_en_pantalla(v, capa)
    v.ldirvm(0x19CC, [0x31, 0x30])                 # 0xAF35: la cuenta empieza en 10
    return v


def icono_de_tabla(tabla, n):
    """0xAE98 icono_en_tabla: el icono n de la pantalla de iconos (desde 0xC066: fila 3, columna 6)."""
    o = 0x66 + 3 * ((n - 1) % 7) + 0x60 * ((n - 1) // 7)
    return tabla[o:o + 2], tabla[o + 32:o + 34]


def clave_tras_sala(ronda=6):
    v = sobre_la_ronda(ronda, 1)
    capa = bytearray([0x20]) * 0x1E4
    rectangulo(capa, 0xB212, 0xD9D9, 14, 8)
    tabla, _ = F.rle(ROM, 0xB0B8)                  # 0xAE66 iconos_clave
    iconos = dict(F.claves(ROM))[ronda]
    for k, ic in enumerate(iconos):                # 0xAEA7: el primero (hueco 5) en 0xDA1D, y 2 mas cada uno
        arriba, abajo = icono_de_tabla(tabla, ic)
        d = 0xDA1D + 2 * k - 0xD97D
        capa[d:d + 2] = arriba
        capa[d + 22:d + 24] = abajo
    ic = F.palabra_especial(ROM)[(ronda - 2) // 10]            # 0xAEE2: el de esta decena, en 0xDABE
    arriba, abajo = icono_de_tabla(tabla, ic)
    d = 0xDABE - 0xD97D
    capa[d:d + 2] = arriba
    capa[d + 22:d + 24] = abajo
    capa_en_pantalla(v, capa)
    v.ldirvm(0x1A11, [0x30 | x for x in divmod((ronda - 2) // 10 + 1, 10)])   # 0xAECD, con el cero delante
    # 0x47A7: la sala superada sin enemigos da 50 puntos; pinta_marcador (0x47B7) va antes de la vida extra
    v.ldirvm(0x1859, b" " * 3 + b"50")
    v.ldirvm(0x1899, b" " * 3 + b"50")
    v.ldirvm(0x191C, b" 5")
    return v


def editor_base():
    """0x9875 editor, hasta su bucle (0x988B): la ronda 1 del juego en el campo y la opcion 1 (FIELD)."""
    v = menu()
    texto_abajo(v, 0xB631)
    flecha_menu(v, 2)                              # CONSTRUCTION
    recarga_graficos(v)
    v.ldirvm(0x3800, ROM[0xABD3 - 0x4000:0xABD3 - 0x4000 + 0x20])   # 0x98EB editor_cursor
    cur = {"paleta": (8, 0x1A), "campo": (1, 2)}
    editor_sprites(v, cur["paleta"], cur["campo"])
    for i in range(0x180):                         # 0x9953 editor_fondo: 0x70 0x71 por toda la pantalla
        v[0x1800 + 2 * i] = 0x70
        v[0x1801 + 2 * i] = 0x71
    # 0x996D editor_nuevo: la ronda vacia (capa 1 a ceros en pantalla) y luego la ronda 1 de 0xD5F8
    capa_en_pantalla(v, bytes(484), ceros=True)
    marcas, jugador, cofre, cas, _ = F.ronda(ROM, F.direccion_ronda(ROM, 1))
    c1, c2 = R.capas(cas)                          # 0x99E0, la misma que en el juego
    capa_en_pantalla(v, c1, ceros=True)            # 0x9A67 editor_dibuja
    capa_en_pantalla(v, c2)

    def dibuja_marca(vram, tabla, pieza):          # 0x9AA9: dos entradas de 5 bytes
        e = tabla + 1 if b(tabla + 1) == pieza else tabla + 5
        v.ldirvm(vram, [b(e), b(e + 1)])
        v.ldirvm(vram + 32, [b(e + 2), b(e + 3)])

    def casilla_a_vram(x):                         # 0x9DC0
        return 0x1822 + 64 * (x & 0x0F) + 2 * (x >> 4)
    dibuja_marca(casilla_a_vram(jugador), 0xABCA, 0xD0)
    d = casilla_a_vram(cofre)
    if v[d] != 0xF8:
        if v[d] == 0x74:
            dibuja_marca(d, 0xAB8B, 0xF8)
        else:
            dibuja_marca(d, 0xAB82, 0x08)
    editor_menu(v, 1)                              # 0x99D2 editor_pinta
    v.texto_bloque(0x1819, 0xAA60, 0x31)           # 0x9B0A editor_opciones
    flecha_opcion(v, 1)
    return v, cur, marcas


def editor_menu(v, opcion):
    """0x9AEB: el panel de la opcion (tabla 0x9B02), 7 columnas desde la fila 7 columna 25."""
    a = b(0x9B00 + 2 * opcion) | b(0x9B01 + 2 * opcion) << 8
    v.texto_bloque(0x18F9, a, 0x77)


def flecha_opcion(v, opcion, base=0x1819):
    """0x9B16 / 0xA0F5: la columna de 5 flechas a 0 y la 0x5E en la opcion."""
    for k in range(5):
        v[base + 32 * k] = 0
    v[base + 32 * (opcion - 1)] = 0x5E


def editor():
    return editor_base()[0]


def editor_cast():
    v, cur, _ = editor_base()
    flecha_opcion(v, 2)                            # 0x9E89 SELECT: recupera los cursores, flecha y panel
    editor_menu(v, 2)
    return v


def editor_power():
    v, cur, marcas = editor_base()
    assert marcas == [0, 0, 0]                     # la ronda 1 no tiene marcas: 0xA21C no cambia nada
    flecha_opcion(v, 3)                            # 0xA104 opcion_marcas
    editor_menu(v, 3)
    for k in range(3):                             # 0xA2E9: sin tipo, el hueco vacio (0xAAD7)
        d = 0x191B + 0x40 * k
        v.ldirvm(d, [b(0xAAD8), b(0xAAD9)])
        v.ldirvm(d + 32, [b(0xAADA), b(0xAADB)])
    for k in range(3):                             # 0xA1EC pinta_numeros: "00" en la columna 29-30
        v.ldirvm(0x191D + 0x40 * k, [0x30, 0x30])
    editor_sprites(v, (8, 0x1B), (0x0F, 0x1A))
    return v


def editor_filer():
    v, cur, _ = editor_base()
    flecha_opcion(v, 4)                            # 0x9F00 opcion_fichero
    editor_menu(v, 4)
    v.ldirvm(0x19DB, [0xF0, 0xF1])                 # 0x9F89 pinta_soporte: cinta (0xD931 = 0)
    v.ldirvm(0x19FB, [0xF2, 0xF3])
    # 0xA33B cursores_fuera: solo la fila a 0x18; las columnas, las del panel POWER de antes
    editor_sprites(v, (0x18, 0x1B), (0x18, 0x1A))
    flecha_opcion(v, 5, 0x18F9)                    # 0xA0F5 flecha_fichero: la opcion 5
    return v


PANTALLAS = {
    "titulo": titulo,
    "menu": menu,
    "clave": clave,
    "elige_ronda": elige_ronda,
    "palabra_especial": palabra_especial,
    "game_over": game_over,
    "clave_tras_sala": clave_tras_sala,
    "editor": editor,
    "editor_cast": editor_cast,
    "editor_power": editor_power,
    "editor_filer": editor_filer,
}
