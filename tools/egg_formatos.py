"""Los formatos de datos del cartucho, leidos del codigo.

Cada descompresor devuelve (bytes, direccion siguiente al ultimo byte leido),
para poder cerrar los rangos de datos de las notas con la medida exacta.

  patrones(rom, a)   0x6CB8: dos bytes de cabecera, C (mascara) y B (marca).
                     Un byte con (byte & C) == B es una orden; su cuenta es
                     (byte & ~C), corrida un bit a la derecha si C tiene el bit 0.
                       cuenta >= 2: el byte siguiente, cuenta + 1 veces
                       cuenta 0 y 0xFF detras: fin
                       cuenta 0 / 1: copia el caracter n (8 bytes) ya hecho,
                                     tal cual (0) o volteado de izquierda a derecha (1)
                     Cualquier otro byte va tal cual.
  rle(rom, a)        0x6D1A: la misma cabecera; una orden repite el byte
                     siguiente cuenta + 3 veces; la marca seguida de B acaba.
"""

ORG = 0x4000


def _b(rom, a):
    return rom[a - ORG]


def _cuenta(c, orden):
    n = (~c & 0xFF) & orden
    if c & 1:
        n >>= 1
    return n


def _voltea(x):
    return int(f"{x:08b}"[::-1], 2)


def patrones(rom, a):
    c, b = _b(rom, a), _b(rom, a + 1)
    a += 2
    out = bytearray()
    while True:
        x = _b(rom, a)
        if x & c != b:
            out.append(x)
            a += 1
            continue
        n = _cuenta(c, x)
        a += 1
        if n >= 2:
            out += bytes([_b(rom, a)]) * (n + 1)
            a += 1
            continue
        t = _b(rom, a)
        if n == 0 and t == 0xFF:
            return bytes(out), a + 1
        tile = out[t * 8:t * 8 + 8]
        if len(tile) != 8:
            raise ValueError(f"copia del caracter {t} que aun no existe en {a:#x}")
        out += tile if n == 0 else bytes(_voltea(y) for y in tile)
        a += 1


def rle(rom, a):
    c, b = _b(rom, a), _b(rom, a + 1)
    a += 2
    out = bytearray()
    while True:
        x = _b(rom, a)
        if x & c != b:
            out.append(x)
            a += 1
            continue
        if _b(rom, a + 1) == b:
            return bytes(out), a + 2
        out += bytes([_b(rom, a + 1)]) * (_cuenta(c, x) + 3)
        a += 2


def ronda(rom, a, ram_d5f8=None):
    """Una ronda empaquetada (0xA4B0 / 0xA506): 3 marcas, jugador, cofre,
    longitud (bit 7: por columnas) y pares pieza|cuenta-1. Devuelve
    (marcas, jugador, cofre, casillas 11x11 por filas, siguiente)."""
    leer = (lambda x: _b(rom, x))
    marcas = [leer(a + i) for i in range(3)]
    jugador, cofre = leer(a + 3), leer(a + 4)
    lon = leer(a + 5)
    p = a + 6
    lineal = []
    for _ in range(lon & 0x7F):
        x = leer(p)
        lineal += [x & 0xF8] * ((x & 7) + 1)
        p += 1
    if lon & 0x80:
        # 0xA517: baja por columnas; al llegar a 11 filas, la columna siguiente
        cas = [0] * 121
        for i, v in enumerate(lineal[:121]):
            col, fila = divmod(i, 11)
            cas[fila * 11 + col] = v
    else:
        cas = lineal[:121]
    return marcas, jugador, cofre, cas, p


def direccion_ronda(rom, ronda=1, sala=0):
    """0xA824: la ronda 1-105 (tabla 0x6D56, un puntero por cada 5) o la sala BONUS 1-4 de la
    tabla 0x6D80 (sala = 0xC81C). El primer puntero es 0xD5F8, la copia en RAM de 0x6D88."""
    if sala:
        tabla, n = 0x6D80, sala - 1
    else:
        tabla, n = 0x6D56, ronda - 1
    p = tabla + 2 * (n // 5)
    a = _b(rom, p) | _b(rom, p + 1) << 8
    if a == 0xD5F8:
        a = 0x6D88
    for _ in range(n % 5):
        a += 5
        a += (_b(rom, a) & 0x7F) + 1
    return a


def claves(rom):
    """0xB04A: 20 claves de 5 iconos (1-34); la n da hasta la ronda 6, 11, ... 96 y la ultima la 100 (0xAD76)."""
    out, ronda = [], 6
    for i in range(20):
        out.append((ronda, list(rom[0xB04A - ORG + 5 * i:0xB04A - ORG + 5 * i + 5])))
        ronda = ronda + 5 if ronda + 5 != 101 else 100
    return out


def palabra_especial(rom):
    """0xB0AE: los 10 iconos de la SPECIAL WORD; 0xAEE2 ensena el (ronda - 2) / 10 al pasar cada sala."""
    return list(rom[0xB0AE - ORG:0xB0AE - ORG + 10])
