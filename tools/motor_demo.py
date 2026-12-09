#!/usr/bin/env python3
"""La demostracion de fabrica JUGADA POR CODIGO PROPIO: el motor del juego pasado a Python desde el listado.

Sin emulador: cada rutina que corre en la demostracion (la ronda 86 con el mando grabado de 0x4206) esta
aqui transcrita con su direccion, sobre una copia de la RAM del cartucho con las mismas direcciones (0xC800-
0xDFFF) y una VRAM de 16 KB. Las tablas, dibujos y la ronda salen de la ROM.

Lo unico que no esta en la ROM es el registro R del Z80 (el contador de refresco), que el juego lee dos veces:
la semilla del azar al empezar (0x4123) y, en cada media vuelta, si las serpientes giran (0x5D1C, R & 3 = 0).
Depende de cuantas instrucciones ha ejecutado la CPU desde que se encendio y no sale de ningun dato: el motor
lo recibe de fuera (tools/demo_registro_r.json, medido con tools/coteja_demo_rom.py) y solo decide hacia donde
miran las tres serpientes.

Los ramales que la demostracion no recorre no estan transcritos: si se llegara a uno, el motor se para
(NoEnLaDemo) en vez de inventarlo.

Cuadros: el juego avanza en medias vueltas de 6 interrupciones (0x43C5). El motor apunta una imagen por
interrupcion, con la logica de cada media vuelta ya hecha; en el cartucho la primera media vuelta de cada
vuelta tarda algo mas de un cuadro y en ese primer cuadro la pantalla puede estar a medio pintar.
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import egg_formatos as F  # noqa: E402

ROM = open(os.path.join(os.path.dirname(AQUI), "eggerland.rom"), "rb").read()
REGISTRO_R = os.path.join(AQUI, "demo_registro_r.json")


class NoEnLaDemo(Exception):
    """Un ramal del juego que la demostracion no recorre y no esta transcrito."""


def no(addr):
    raise NoEnLaDemo("0x%04X" % addr)


class Motor:
    def __init__(self, semilla, giros, al_esperar=None):
        """semilla: los dos bytes de 0xD5F6 (de R en 0x4123); giros: R en cada 0x5D1C (se usa R & 3)."""
        self.m = bytearray(0x10000)
        self.m[0x4000:0xC000] = ROM
        self.v = bytearray(0x4000)
        self.regs = bytearray([0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x01])
        self.semilla = semilla
        self.giros = list(giros)
        self.n_giro = 0
        self.cuadros = []                 # (vram, regs) en cada interrupcion
        self.al_esperar = al_esperar      # al_esperar(motor, donde): en 0x4305/0x4356 y en cada espera_b
        self.fin = False

    # --- memoria -------------------------------------------------------------------------------------------
    def rb(self, a):
        return self.m[a & 0xFFFF]

    def wb(self, a, x):
        a &= 0xFFFF
        assert a >= 0xC000, "escritura en la ROM 0x%04X" % a
        self.m[a] = x & 0xFF

    def rw(self, a):
        return self.m[a] | self.m[a + 1] << 8

    def ww(self, a, x):
        self.wb(a, x)
        self.wb(a + 1, x >> 8)

    def wrtvrm(self, a, x):
        self.v[a & 0x3FFF] = x & 0xFF

    def ldirvm(self, src, dst, n):
        for i in range(n):
            self.wrtvrm(dst + i, self.m[src + i])

    # --- el tiempo ------------------------------------------------------------------------------------------
    def interrupcion(self):
        """0x6C78: la imagen de este cuadro y los relojes (la musica no se oye aqui)."""
        self.cuadros.append((bytes(self.v), bytes(self.regs)))
        self.wb(0xD002, 1)
        self.wb(0xD219, self.rb(0xD219) + 1)
        self.wb(0xD21A, self.rb(0xD21A) + 1)

    def alterna_sprites(self):
        """0x6C96: en juego (0xD003), R#5 bit 0 cambia cada cuadro (0x1B00 / 0x1B80)."""
        if self.rb(0xD003):
            self.regs[5] ^= 1
        else:
            self.regs[5] &= 0xFE

    def espera_cuadro(self):
        """0x6C8D."""
        self.wb(0xD002, 0)
        self.interrupcion()
        self.alterna_sprites()

    def espera_b(self, b):
        """0x6CB0."""
        if self.al_esperar:
            self.al_esperar(self, "espera_b")
        for _ in range(b):
            self.espera_cuadro()

    def vuelta_de_espera(self):
        """Una vuelta del bucle de 0x43C5 entre dos interrupciones; True al acabar la media vuelta."""
        # 0x4C14 colores_agua: el color del caracter 1 rota en cada vuelta de este bucle; cuantas vueltas
        # caben en un cuadro depende de la velocidad de la CPU. El caracter 1 no sale en la ronda 86.
        self.sale_del_huevo()
        # 0x6C56 lee_palanca y 0x6BF3 lee_boton: en la demostracion nadie toca el mando (GTSTCK/GTTRIG = 0)
        self.wb(0xD006, 0)
        self.anima_jugador()
        if self.rb(0xD002):
            self.alterna_sprites()
            self.wb(0xD002, 0)
        if self.rb(0xD219) < 6:
            return False
        self.wb(0xD219, 0)
        self.pinta_marcador()
        self.wb(0xD2D0, self.rb(0xD007))
        return True

    def espera_media_vuelta(self, donde):
        """0x43C5."""
        if self.al_esperar:
            self.al_esperar(self, donde)
        if self.vuelta_de_espera():
            return
        while True:
            self.interrupcion()
            if self.vuelta_de_espera():
                return

    # --- arranque ---------------------------------------------------------------------------------------------
    def arranca(self):
        """Lo que deja el arranque (0x4037-0x40AC) y la llegada a la demostracion (0x40DF-0x412A)."""
        m = self
        m.m[0xC802:0xC807] = bytes([0xC9]) * 5            # 0x4044: el H.TIMI que deja la BIOS (5 RET)
        m.m[0xD5F8:0xD5F8 + 0x25D] = ROM[0x6D88 - 0x4000:0x6D88 - 0x4000 + 0x25D]     # 0x404F
        for a in range(0xC808, 0xC80E):
            m.wb(a, 0)
        m.wb(0xC81A, 0)
        m.wb(0xC80E, 0)
        m.m[0xD2D6:0xD2D6 + 0x44] = ROM[0x4206 - 0x4000:0x4206 - 0x4000 + 0x44]       # 0x409F
        m.wb(0xD2D4, 0x56)
        # 0x40DF empieza_demo
        m.wb(0xC81C, 0)
        m.wb(0xC819, 1)
        m.wb(0xC81B, m.rb(0xD2D4))
        # 0x40ED empieza_partida
        m.wb(0xD003, 1)
        m.wb(0xC811, 5)
        m.wb(0xC812, 0)
        m.carga_graficos()
        m.carga_sprites()
        m.limpia_pantalla()
        m.wb(0xD1FF, 0)
        m.marco_y_marcador()
        m.wb(0xC80F, 0)
        for a in range(0xC813, 0xC819):
            m.wb(a, 0)
        m.ww(0xD5F6, m.semilla)
        m.empieza_ronda()

    def descomprime(self, que, org, dst):
        """0x6CB8 / 0x6D1A en el buffer de RAM (lo que no se pisa sigue ahi)."""
        datos, _ = que(ROM, org)
        self.m[dst:dst + len(datos)] = datos

    def carga_graficos(self):
        """0x6B6A: patrones (0x8B97) y colores (0x9097), 0x800 bytes de 0xC000 a cada tercio."""
        self.descomprime(F.patrones, 0x8B97, 0xC000)
        for t in range(3):
            self.ldirvm(0xC000, t * 0x800, 0x800)
        self.descomprime(F.rle, 0x9097, 0xC000)
        for t in range(3):
            self.ldirvm(0xC000, 0x2000 + t * 0x800, 0x800)

    def carga_sprites(self):
        """0x6BA0: los sprites (0x9287, 1.792 bytes) y 0x800 de 0xC000 a 0x3800: los ultimos 256 son lo que
        quedaba en el buffer; los caracteres 0xF0-0xFF (0x9687 y 0x97D8)."""
        self.descomprime(F.patrones, 0x9287, 0xC000)
        self.ldirvm(0xC000, 0x3800, 0x800)
        self.descomprime(F.patrones, 0x9687, 0xC000)
        self.descomprime(F.rle, 0x97D8, 0xC400)
        for t in range(3):
            self.ldirvm(0xC140, 0x780 + t * 0x800, 0x80)
            self.ldirvm(0xC540, 0x2780 + t * 0x800, 0x80)

    def limpia_pantalla(self):
        """0x6B52."""
        self.v[0x1800:0x1B00] = bytes(0x300)
        self.m[0xC81E:0xC81E + 0x7E4] = bytes(0x7E4)

    def sprites_fuera(self):
        """0x619F."""
        self.v[0x1B00:0x1C00] = bytes([0xD1]) * 0x100

    def llena_salto(self, hl, b, c, a):
        """0x44D7."""
        for _ in range(b):
            self.wb(hl, a)
            hl += c

    def empieza_ronda(self):
        """0x412C."""
        m = self
        m.sprites_fuera()
        if m.rb(0xD005) == 2:
            no(0x4136)
        for a in range(0xD025, 0xD2D2):
            m.wb(a, 0)
        for a in (0xD2CF, 0xD2D1, 0xD013, 0xD008, 0xD007):
            m.wb(a, 0)
        m.wb(0xD21C, 1)
        m.wb(0xD01E, 4)
        m.wb(0xD21F, 4)
        m.wb(0xD25F, 5)
        m.wb(0xD1F9, 6)
        m.wb(0xD21D, 8)
        m.llena_salto(0xD0A6, 5, 8, 8)
        m.llena_salto(0xD0DB, 10, 6, 8)
        m.wb(0xD024, 0x0B)
        m.wb(0xD22C, 0x0B)
        m.wb(0xD022, 0x0C)
        m.wb(0xD21E, 0x0C)
        for a in (0xD268, 0xD01C, 0xD020, 0xD0D5, 0xD0CE):
            m.wb(a, 0x0F)
        m.llena_salto(0xD0A8, 5, 8, 0x0F)
        m.wb(0xD0CA, 0x30)
        m.wb(0xD0CB, 0x30)
        m.wb(0xD01F, 0x78)
        m.wb(0xD021, 0x7C)
        m.wb(0xD01D, 0x80)
        m.wb(0xC81D, 0x96)
        m.wb(0xD01B, 0x98)
        m.wb(0xD1FB, 0xBC)
        m.m[0xD23B:0xD25B] = ROM[0x41E6 - 0x4000:0x4206 - 0x4000]
        m.monta_ronda()

    def monta_ronda(self):
        """0x424A."""
        m = self
        m.sprites_fuera()
        m.monta_sala()
        m.carga_sprites()
        m.pinta_marcas()
        if m.rb(0xC81A):
            no(0x45D9)                                    # siembra_huevos: solo TYPE B
        m.wb(0xD2D4, m.rb(0xC81B))
        m.wb(0xD2D5, m.rb(0xC81A))
        m.ww(0xD2D2, 0xD2D6)
        if not m.rb(0xC819):
            no(0x4271)
        m.wb(0xD219, 0)

    # --- la sala ----------------------------------------------------------------------------------------------
    def monta_sala(self):
        """0x6716."""
        m = self
        m.desempaqueta_ronda_juego()
        if m.rb(0xC81C):
            no(0x6722)
        m.m[0xD235:0xD238] = m.m[0xD87B:0xD87E]
        m.ww(0xD018, casilla_a_pos(m.rb(0xD88A)))
        m.wb(0xD01A, 5)
        m.ww(0xD1C7, casilla_a_pos(m.rb(0xD88B)))
        m.pinta_casilla(m.rw(0xD1C7), 0x08)
        m.ww(0xD269, 0x0402)
        hl = 0xD97D
        for _ in range(121):
            m.casilla_capa1(m.rb(hl))
            hl = m.siguiente_sitio(hl)
        m.ww(0xD269, 0x0402)
        hl = 0xDB61
        for _ in range(121):
            m.casilla_capa2(m.rb(hl))
            hl = m.siguiente_sitio(hl)
        m.m[0xD064:0xD064 + 30] = m.m[0xD2B1:0xD2B1 + 30]
        for org, dst in ((0xD26B, 0xD026), (0xD27F, 0xD083), (0xD293, 0xD045)):
            for k in range(10):                          # 0x67BA copia_salidas
                m.wb(dst + 3 * k, m.rb(org + 2 * k))
                m.wb(dst + 3 * k + 1, m.rb(org + 2 * k + 1))
                m.wb(dst + 3 * k + 2, 5)
        for k in range(5):                               # 0x67CF copia_salidas_rodadores
            m.wb(0xD0A2 + 8 * k, m.rb(0xD2A7 + 2 * k))
            m.wb(0xD0A2 + 8 * k + 1, m.rb(0xD2A7 + 2 * k + 1))
            m.wb(0xD0A2 + 8 * k + 2, 5)

    def desempaqueta_ronda_juego(self):
        """0xA824 (y 0xA4B0, 0xA506, 0x99E0)."""
        m = self
        if m.rb(0xC81C):
            no(0xA82D)
        hl = 0x6D56
        a = m.rb(0xC81B) - 1
        while a >= 5:
            a -= 5
            hl += 2
        hl = m.rw(hl)
        if a:
            no(0xA84C)
        # 0xA4B0 desempaqueta_ronda
        m.m[0xD87B:0xD87E] = m.m[hl:hl + 3]
        m.m[0xD88A:0xD88C] = m.m[hl + 3:hl + 5]
        hl += 5
        de = 0xC000
        n = m.rb(hl)
        if n & 0x80:
            no(0xA511)
        hl += 1
        for _ in range(n & 0x7F):                        # 0xA55C por filas
            x = m.rb(hl)
            for _ in range((x & 7) + 1):
                m.wb(de, x & 0xF8)
                de += 1
            hl += 1
        m.ww(0xDD4D, hl)
        m.wb(de, 0xFF)
        m.wb(0xD97C, 1)
        m.ronda_hl_a_capas(0xC000)

    def ronda_hl_a_capas(self, hl):
        """0x99E0: cada codigo en la tabla de piezas 0xAAD7 (9 bytes) a las capas 0xD97D y 0xDB61."""
        m = self
        de = 0xD97D
        while True:
            for _ in range(11):
                a = m.rb(hl)
                if a == 0xFF:
                    return
                if a in (0x88, 0xF0):
                    e = 0xAAD7
                elif a == 0xF8:
                    no(0x9A0C)
                else:
                    e = 0xAAD7
                    while m.rb(e) != a:
                        e += 9
                for capa, base, minimo in ((0, e + 1, 0x08), (0x1E4, e + 5, 0xD0)):
                    for fila in range(2):
                        x = m.rb(base + 2 * fila)
                        if x >= minimo:
                            no(0x9A5D if minimo == 8 else 0x9A50)
                        d = de + capa + 22 * fila
                        m.wb(d, x)
                        m.wb(d + 1, m.rb(base + 2 * fila + 1))
                de += 2
                hl += 1
            de += 0x16

    def casilla_capa1(self, c):
        """0x67E8."""
        if c & 0xFC == 0x04:
            self.pinta_en_sitio(c)
        if c & 0xF0 == 0x10:
            self.pinta_en_sitio(c)
        if c == 0xE8:
            no(0x6800)

    def casilla_capa2(self, c):
        """0x680F."""
        m = self
        if c == 0xFC:
            no(0x6817)
        if c & 0xF8 == 0x70:
            m.pinta_en_sitio(c)
        if c == 0xEC:
            no(0x6826)
        if c == 0x78:
            m.pinta_en_sitio(c)
            m.suma_bcd(0xD1F2)
        if c == 0x5C:
            m.pinta_en_sitio(c)
        if c & 0xF0 == 0x60:
            no(0x684A)
        if c & 0xF0 == 0x80:
            m.pinta_en_sitio(c)
            m.wb(0xD025, m.rb(0xD025) + 1)
            m.apunta_salida(0xD26B, m.rb(0xD025))
        m.wb(0xD1FF, 1)
        if c & 0xF0 == 0x90:
            m.pinta_en_sitio(c)
            m.wb(0xD0A1, m.rb(0xD0A1) + 1)
            m.apunta_salida(0xD2A7, m.rb(0xD0A1))
        m.wb(0xD1FF, 0)
        if c == 0xB8:
            no(0x6888)
        if c == 0xC4:
            no(0x689B)
        if c == 0xB2:
            c = 0xA4
        if c == 0xB4:
            no(0x68B2)
        if c & 0xF0 == 0xA0:
            m.pinta_en_sitio(c)
            m.wb(0xD063, m.rb(0xD063) + 1)
            if m.rb(0xD063) != 1:
                no(0x68DF)
            m.ww(0xD2B1, m.rw(0xD269))                   # 0x68DC apunta_salida3
            m.wb(0xD2B3, m.rb(0x68F9 + ((c >> 2) & 3)))

    def apunta_salida(self, hl, a):
        """0x68CD."""
        self.ww(hl + 2 * (a - 1), self.rw(0xD269))

    def pinta_en_sitio(self, c):
        """0x68FD."""
        self.pinta_casilla(self.rw(0xD269), c)
        self.wb(0xD1FF, 0)

    def siguiente_sitio(self, hl):
        """0x690F."""
        hl += 2
        p = self.rw(0xD269)
        h, l = (p >> 8) + 4, p & 0xFF
        if h >= 0x30:
            l += 4
            h = 4
            hl += 0x16
        self.ww(0xD269, h << 8 | l)
        return hl

    # --- pintar -----------------------------------------------------------------------------------------------
    def pinta_casilla(self, hl, a):
        """0x65E6: la pieza A en la casilla HL, en el mapa (0xC81E / 0xCB1E) y, sin 0xD1FF, en la VRAM."""
        ix = [a, (a + 1) & 0xFF, (a + 2) & 0xFF, (a + 3) & 0xFF]
        if a == 0:
            ix = [0, 0, 0, 0]
        if a == 1:
            ix = [1, 1, 1, 1]
        if a == 0x04:
            ix[2], ix[3] = a, a + 1
            a += 1
        if a == 0x06:
            ix[1] = a
            a += 1
            ix[2] = ix[3] = a
        if a == 0x70:
            ix[2], ix[3] = a, a + 1
            a += 1
        if a == 0xB0:
            ix = [0xA0, a, 0xA2, a + 1]
            a += 1
        if a == 0xB2:
            ix[1] = 0xA5
            a += 1
            ix[2] = a
            ix[3] = 0xA7
        if a == 0xBA:
            ix = [a + 2, a + 3, a, a + 1]
            a += 3
        if a == 0x5C:
            ix = [0x5C] * 4
        self.m[0xD1E6:0xD1EA] = bytes(ix)
        self._cuatro(hl, ix)

    def _cuatro(self, hl, ix):
        """0x662C: los 4 caracteres de 0xD1E6 en su sitio."""
        v = dir_nombres(hl)
        self.pon_caracter(v, ix[0])
        self.pon_caracter(v + 1, ix[1])
        self.pon_caracter(v + 0x20, ix[2])
        self.pon_caracter(v + 0x21, ix[3])

    def pinta_casilla_mezcla(self, hl):
        """0x65A2: las 4 piezas de 0xD200 y, donde esten a 0, las del fondo (0xD204)."""
        for k in range(4):
            if self.rb(0xD200 + k) == 0:
                self.wb(0xD200 + k, self.rb(0xD204 + k))
        # 0x43AE casillas_alrededor: DE = (0xD200), HL = (0xD202); a 0xD1E6 como D, E, H, L
        ix = [self.rb(0xD201), self.rb(0xD200), self.rb(0xD203), self.rb(0xD202)]
        self.m[0xD1E6:0xD1EA] = bytes(ix)
        self._cuatro(hl, ix)

    def pon_caracter(self, hl, a):
        """0x66C2."""
        fondo = a & 0xFC == 0xE8 or (a >= 0xF0) or (2 <= a < 0x30)
        self.wb(mapa_de_vram(hl + (0x300 if fondo else 0)), a)
        if not self.rb(0xD1FF):
            self.wrtvrm(hl, a)

    def escribe_texto(self, hl, de):
        """0x66B6."""
        while self.rb(de) != 0xFF:
            self.pon_caracter(hl, self.rb(de))
            hl += 1
            de += 1
        return hl

    def marco_y_marcador(self):
        """0x699C."""
        m = self
        hl = 0x1800
        for _ in range(17):
            hl = m.escribe_texto(hl, 0x6A41)
        hl = 0x183E
        for _ in range(21):
            hl = m.escribe_texto(hl, 0x6A41)
            hl = m.escribe_texto(hl, 0x6A41)
            hl += 0x1C
        for _ in range(17):
            hl = m.escribe_texto(hl, 0x6A41)
        hl = 0x1838
        for _ in range(22):
            m.pon_caracter(hl, 0x70)
            hl += 0x20
        for hl in (0x1979, 0x1A79, 0x1A99):
            m.escribe_texto(hl, 0x6A44)
        m.escribe_texto(0x1839, 0x6A4A)
        m.escribe_texto(0x1879, 0x6A4E)
        if m.rb(0xC80E):
            no(0x69FB)
        m.escribe_texto(0x1999, 0x6A56)
        if m.rb(0xC81C):
            no(0x6A16)
        m.escribe_texto(0x1AB9, 0x6A5C)
        m.pinta_casilla(0x340E, 0xD4)
        m.pinta_casilla(0x3412, 0xCC)

    def pinta_cifra(self, hl, a, c):
        """0x6B15: devuelve (hl, c)."""
        a &= 0x0F
        if a == 0 and c == 0:
            ch = 0x20
        else:
            ch = a | 0x30
            c += 1
        self.wrtvrm(hl, ch)
        return hl + 1, c

    def pinta_bcd3(self, hl, de):
        """0x6AFB."""
        m = self
        hl, c = m.pinta_cifra(hl, m.rb(de), 0)
        de -= 1
        hl, c = m.pinta_cifra(hl, m.rb(de) >> 4, c)
        hl, c = m.pinta_cifra(hl, m.rb(de), c)
        de -= 1
        hl, c = m.pinta_cifra(hl, m.rb(de) >> 4, c)
        hl, c = m.pinta_cifra(hl, m.rb(de), c + 1)

    def pinta_marcador(self):
        """0x6AB9."""
        m = self
        if m.rb(0xC81A):
            no(0x6AC6)
        m.pinta_bcd3(0x1859, 0xC80A)
        m.pinta_bcd3(0x1899, 0xC815)
        if m.rb(0xC80E):
            no(0x6AE2)
        de = m.vidas_jugador()
        hl, c = m.pinta_cifra(0x191C, m.rb(de) >> 4, 0)
        m.pinta_cifra(hl, m.rb(de), c + 1)

    def vidas_jugador(self):
        """0x6B29."""
        if self.rb(0xC80F):
            no(0x6B31)
        return 0xC811

    def pinta_numero(self, hl, a):
        """0x5DC2: A en tres cifras sin ceros delante."""
        c = 0
        for b in (100, 10, 1):
            if b == 1:
                c += 1
            e, a = divmod(a, b)
            if e == 0 and c == 0:
                ch = 0x20
            else:
                ch = e | 0x30
                c += 1
            self.wrtvrm(hl, ch)
            hl += 1

    def pinta_ronda(self):
        """0x5DAB."""
        m = self
        if m.rb(0xC81C):
            no(0x5DB1)
        if m.rb(0xD25C) and m.rb(0xC81A):
            return
        m.pinta_numero(0x1ADA, m.rb(0xC81B))

    def pinta_disparos(self):
        """0x5D8D."""
        m = self
        if m.rb(0xC81C):
            return
        hl, c = m.pinta_cifra(0x195C, m.rb(0xD0D0) >> 4, 0)
        m.pinta_cifra(hl, m.rb(0xD0D0), c + 1)

    def pinta_marcas(self):
        """0x47FD."""
        for k in range(3):
            self.wb(0xD238 + k, self.rb(0xD235 + k) & 0xC0)
        if self.rb(0xD238):
            no(0x4816)

    def parpadeo_marcas(self):
        """0x47C3."""
        for k in range(3):
            x = self.rb(0xD238 + k)
            c = 0x2C
            if not x & 2:
                c = 0
                if x & 1:
                    no(0x47DD)
            self.pinta_casilla(0x3800 | self.rb(0x47FA + k), c)

    def parpadea_rotulo(self):
        """0x4863."""
        m = self
        de = 0xD23B if m.rb(0xD234) else 0x41E6
        for fila in (0x23C0, 0x23E0):
            for t in (0, 0x800, 0x1000):
                m.ldirvm(de, fila + t, 32)
        for a in range(0xD23B, 0xD25B):
            m.wb(a, m.rb(a) ^ 0x80)

    # --- sprites ----------------------------------------------------------------------------------------------
    def xy_de_hl(self, hl):
        """0x657A."""
        self.wb(0xD009, self.rb(hl) * 4 - 1)
        self.wb(0xD00A, self.rb(hl + 1) * 4)

    def pon_sprite(self, a, hl):
        """0x643A: el sprite A en la tabla 0x1B00 y en su sitio (0x6478) de la 0x1B80."""
        m = self
        m.wb(0xD00B, m.rb(hl))
        m.wb(0xD00C, m.rb(hl + 1))
        e = (a * 4) & 0xFF
        m.ldirvm(0xD009, 0x1B00 + e, 4)
        m.ldirvm(0xD009, 0x1B00 + ((m.rb(0x6478 + ((e >> 2) & 0x1F)) * 4 + 0x80) & 0xFF), 4)

    def sprite_doble(self, a, hl):
        """0x6426."""
        self.m[0xD00D:0xD011] = self.m[hl:hl + 4]
        self.pon_sprite(a, 0xD00D)
        self.pon_sprite(a + 1, 0xD00F)

    def quita_sprite(self, a):
        """0x651B."""
        self.wb(0xD009, 0xD1)
        self.pon_sprite(a, 0x6543)

    def quita_sprite_doble(self, a):
        """0x652F."""
        self.wb(0xD009, 0xD1)
        self.sprite_doble(a, 0x6543)

    def dibuja_jugador(self):
        """0x43F5."""
        self.xy_de_hl(0xD018)
        self.sprite_doble(0x1B, 0xD01B)

    def anima_jugador(self):
        """0x466D."""
        if self.rb(0xD25C):
            return
        if self.rb(0xD219) & 1:
            self.dibuja_jugador()
        else:
            self.quita_sprite_doble(0x1B)

    def anima(self, bc, hl):
        """0x6498: el dibujo segun el sentido y el paso, con el registro de 7 bytes de HL en 0xD011."""
        m = self
        if not m.rb(0xD013):
            return
        m.m[0xD011:0xD018] = m.m[hl:hl + 7]
        b = m.rb(0xD013) >> 1
        t = bc + 4 * b
        m.wb(0xD016, m.rb(t))
        t += 1
        if b & 1:
            if m.rb(0xD012) & 1:
                t += 1
        else:
            f = m.rb(0xD011)
            if f & 1:
                t += 1
                if f & 2:
                    t += 1
        m.wb(0xD014, m.rb(t))
        if not m.rb(0xD016):
            m.wb(0xD016, m.rb(0xD014))
        m.m[hl:hl + 7] = m.m[0xD011:0xD018]

    # --- moverse ----------------------------------------------------------------------------------------------
    def un_paso(self, hl, a):
        """0x6555: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (fila en (HL), columna en (HL+1))."""
        if a == 1:
            self.wb(hl, self.rb(hl) - 1)
        elif a == 3:
            self.wb(hl + 1, self.rb(hl + 1) + 1)
        elif a == 5:
            self.wb(hl, self.rb(hl) + 1)
        elif a == 7:
            self.wb(hl + 1, self.rb(hl + 1) - 1)

    def avanza_hl(self, hl):
        """0x62E8: dos pasos en el sentido 0xD013."""
        self.un_paso(hl, self.rb(0xD013))
        self.un_paso(hl, self.rb(0xD013))

    def avanza_uno(self):
        """0x62E5: 0xD011 dos pasos (media casilla)."""
        self.avanza_hl(0xD011)

    def avanza_dos(self):
        """0x62E0: 0xD011 cuatro pasos (una casilla)."""
        self.avanza_uno()
        self.avanza_hl(0xD011)

    def pos_jugador(self):
        """0x4398."""
        self.wb(0xD013, self.rb(0xD01A))
        self.ww(0xD011, self.rw(0xD018))

    def jugador_a_trabajo(self):
        """0x439E."""
        self.ww(0xD011, self.rw(0xD018))

    def mira_delante(self):
        """0x627C: las 2 piezas de delante en 0xD1EE (mapa) y 0xD1F0 (fondo)."""
        m = self
        antes = m.rw(0xD011)
        m.avanza_uno()                                   # 0x62CA avanza_si
        if m.rb(0xD013) not in (1, 7):
            m.avanza_hl(0xD011)
        v = dir_nombres(m.rw(0xD011))
        for dst, capa in ((0xD1EE, 0), (0xD1F0, 0x300)):
            a = mapa_de_vram(v) + capa
            d = m.rb(a)
            a += 1
            if m.rb(0xD013) & 2:
                a += 0x1F
            m.wb(dst, m.rb(a))
            m.wb(dst + 1, d)
        m.ww(0xD011, antes)
        if m.rb(0xC81C):
            no(0x62A8)

    def delante_libre(self):
        """0x62BF: (D, E) de delante con el cofre y las piezas 1 como libres."""
        self.mira_delante()
        d, e = self.rb(0xD1EF), self.rb(0xD1EE)        # 0x5FA2 cofre_libre
        if d & 0xFC in (0xDC, 0xD8) or e & 0xFC in (0xDC, 0xD8) or d == 1 or e == 1:
            no(0x5FAD)
        return d, e

    def que_hay_delante(self):
        """0x62F4: 0 no se pasa, 1 enemigo, 2 bloque que se empuja, 3 corazon, 4 libre."""
        m = self
        if not m.rb(0xD212):
            d, e = m.rb(0xD1F1), m.rb(0xD1F0)
            flechas = {5: (0x10, 0x11), 1: (0x16, 0x17), 7: (0x19, 0x1B), 3: (0x1C, 0x1E)}.get(m.rb(0xD013))
            if flechas:
                for c in flechas:
                    if compara(d, e, 0xFF, c):
                        no(0x63B4)
        d, e = m.rb(0xD1EF), m.rb(0xD1EE)
        if compara(d, e, 0xFC, 0x70):
            return 0
        if compara(d, e, 0xFC, 0x5C):
            no(0x6380)
        b = compara(d, e, 0xFC, 0x74)
        if b:
            return 2 if b == 3 and d < e else 0
        if compara(d, e, 0xC0, 0x80) or compara(d, e, 0xF0, 0xC0):
            return 1
        if compara(d, e, 0xF8, 0xE0):
            no(0x6375)
        if compara(d, e, 0xF8, 0x78):
            return 3
        if compara(d, e, 0xFF, 0xD4):
            no(0x63AC)
        return 4

    def borra_casilla(self):
        """0x5E3A: la casilla de 0xD011 a 0 en el mapa y en pantalla lo del fondo."""
        m = self
        m.pinta_casilla(m.rw(0xD011), 0)
        v = dir_nombres(m.rw(0xD011))
        for x in (v, v + 1, v + 0x20, v + 0x21):
            m.pon_caracter(x, m.rb(mapa_de_vram(x) + 0x300))

    # --- el jugador -------------------------------------------------------------------------------------------
    def mueve_jugador(self):
        """0x5EE3."""
        m = self
        if m.rb(0xD229):
            no(0x5EE7)
        # 0x6C26 lee_mando (0x447D graba_demo no graba en la demostracion)
        a = m.rb(0xD008)
        if a:
            m.wb(0xD01A, a)
            m.wb(0xD008, 0)
            m.wb(0xD013, a)
            m.jugador_a_trabajo()
            m.mira_delante()
            c = m.que_hay_delante()
            if c < 2:
                a = 0
            elif c == 2:
                a = m.empuja_bloque()
            elif c == 5:
                no(0x5F07)
            else:
                m.wb(0xD22F, 0)
                a = m.rb(0xD01A)
        m.paso_del_jugador(a)

    def paso_del_jugador(self, a):
        """0x5F10."""
        m = self
        m.un_paso(0xD018, a)
        m.anima(0x64FB, 0xD018)
        m.dibuja_jugador()
        if (m.rb(0xD018) ^ m.rb(0xD019)) & 1:
            return
        m.jugador_a_trabajo()
        c = m.rb(mapa_de_vram(dir_nombres(m.rw(0xD011))))
        if c & 0xFB != 0x78:
            return
        # 0x5F38 coge_corazon
        m.borra_casilla()
        m.wb(0xD1F4, m.rb(0xD1F4) + 1)
        m.resta_bcd(0xD1F2)
        if c != 0x78:
            no(0x5F55)

    def empuja_bloque(self):
        """0x5F63 (0x5F7D puede_empujar): devuelve el sentido en que anda el jugador (0 si no puede)."""
        m = self
        m.jugador_a_trabajo()
        m.avanza_dos()
        if m.rb(0xD1FC):
            no(0x603A)                                   # 0x6035 fuego_delante
        d, e = m.delante_libre()
        if d | e:
            return 0
        m.wb(0xD22F, 0)
        m.wb(0xD1EA, 2)
        return m.rb(0xD01A)

    def jugador_entre_casillas(self):
        """0x6405."""
        m = self
        if m.rb(0xD229):
            return
        if not (m.rb(0xD018) ^ m.rb(0xD019)) & 1:
            return
        a = m.rb(0xD01A)
        m.wb(0xD013, a)
        m.wb(0xD25D, 1)
        m.paso_del_jugador(a)

    def bloque_empujado(self):
        """0x5DF0."""
        m = self
        a = m.rb(0xD1EA)
        if not a:
            return
        m.wb(0xD1EA, a - 1)
        if a - 1:
            m.pos_jugador()
            m.avanza_uno()
            m.un_paso(0xD011, m.rb(0xD013))
            m.borra_casilla()
            m.un_paso(0xD011, m.rb(0xD013))
            m.xy_de_hl(0xD011)
            m.sprite_doble(0x1E, 0xD01F)
            m.un_paso(0xD011, m.rb(0xD013))
            m.wb(0xD1FF, 1)
            m.pinta_casilla(m.rw(0xD011), 0x74)
            m.wb(0xD1FF, 0)
        else:
            m.quita_sprite_doble(0x1E)
            m.pos_jugador()
            m.avanza_dos()
            m.un_paso(0xD011, m.rb(0xD013))
            m.pinta_casilla(m.rw(0xD011), 0x74)

    # --- los corazones y el cofre -----------------------------------------------------------------------------
    def resta_bcd(self, hl):
        """0x61C9."""
        self.wb(hl, daa_resta(self.rb(hl)))

    def suma_bcd(self, hl):
        """0x61CF."""
        self.wb(hl, daa_suma(self.rb(hl)))

    def abre_cofre(self):
        """0x61D7."""
        m = self
        m.wb(0xD1FF, 1)
        m.wb(0xD1F3, 1)
        m.pinta_casilla(m.rw(0xD1C7), 0x0C)
        m.wb(0xD1FF, 0)
        hl = m.rw(0xD1C7)
        v = dir_nombres(hl)                              # 0x61F4 piezas_fondo: 0xD200 mapa, 0xD204 fondo
        for dst, capa in ((0xD200, 0), (0xD204, 0x300)):
            a = mapa_de_vram(v) + capa
            m.wb(dst + 1, m.rb(a))
            m.wb(dst, m.rb(a + 1))
            m.wb(dst + 3, m.rb(a + 0x20))
            m.wb(dst + 2, m.rb(a + 0x21))
        m.pinta_casilla_mezcla(hl)

    def coge_corazones(self):
        """0x56E0."""
        m = self
        if not m.rb(0xD1F2):
            m.abre_cofre()
        m.wb(0xD234, 0)
        for k in range(3):
            if m.rb(0xD235 + k) & 0xC0:
                no(0x5705)

    def coge_premio(self):
        """0x4724."""
        m = self
        if m.rb(0xC81C):
            no(0x472B)
        if m.rw(0xD018) != m.rw(0xD1C7):
            return
        if m.rb(0xD25E):
            no(0x473B)
        if not m.rb(0xD1F3):
            return
        m.wb(0xD25B, 1)
        if m.rb(0xC81A):
            no(0x479E)
        m.vidas_jugador()                                 # 0x6A6E suma_puntos y 0x44DF vida_extra: nada en la demostracion
        m.pinta_marcador()

    # --- los enemigos -----------------------------------------------------------------------------------------
    def toca_grupo(self, n, hl, ix, paso=3):
        """0x575F / 0x5790: devuelve IX al acabar."""
        m = self
        for _ in range(n):
            e, d = m.rb(hl), m.rb(hl + 1)
            hl += paso
            if not m.rb(ix):
                if not dist(m.rb(0xD018), e) & 0xFC and not dist(m.rb(0xD019), d) & 0xFC:
                    no(0x5785)
            ix += 1
        return ix

    def toca_fuego(self):
        """0x57C5."""
        m = self
        iy = 0xD0D7
        for _ in range(m.rb(0xD063)):
            if m.rb(iy + 5) & 0x80:
                if dist(m.rb(0xD018), m.rb(iy)) < 4 and dist(m.rb(0xD019), m.rb(iy + 1)) < 4:
                    no(0x57F4)
            iy += 6

    def choques(self):
        """0x5625."""
        m = self
        if m.rb(0xC81C):
            return
        m.coge_corazones()
        if m.rb(0xC81A):
            no(0x5699)
        m.toca_grupo(m.rb(0xD025), 0xD026, 0xD113)
        m.toca_grupo(m.rb(0xD044), 0xD045, 0xD11D)
        m.toca_grupo(m.rb(0xD082), 0xD083, 0x5682)
        m.toca_grupo(m.rb(0xD063), 0xD064, 0xD127)
        ix = m.toca_grupo(m.rb(0xD0A1), 0xD0A2, 0xD131, 8)
        m.toca_grupo(1, 0xD0CA, ix)                     # el rayo de la medusa, con el IX que quedo
        m.toca_fuego()
        if m.rb(0xD082):
            no(0x5809)
        if m.rb(0xD229):
            no(0x5754)

    def relojes_enemigos(self):
        """0x4E11 (0x4E72 reloj_grupo): ningun enemigo tiene reloj en la demostracion."""
        m = self
        for n, iy in ((0xD025, 0xD137), (0xD044, 0xD15F), (0xD063, 0xD187), (0xD0A1, 0xD1AF)):
            for k in range(m.rb(n)):
                if m.rb(iy + 4 * k + 3):
                    no(0x4E7F)
        if m.rb(0xC81C):
            no(0x4E63)

    def aleatorio(self):
        """0x4419."""
        m = self
        a = m.rb(0xD5F6)
        h = m.rb(0xD5F7)
        a = rrca(a) ^ h
        a = rrca(a) ^ h
        a = (rrca(a) + 1) & 0xFF
        m.wb(0xD5F7, (h << 4 | a & 0x0F) & 0xFF)     # rld
        a = a & 0xF0 | h >> 4
        m.wb(0xD5F6, a)
        return a

    def serpientes_miran(self):
        """0x5D1C."""
        m = self
        r = self.giros[self.n_giro]
        self.n_giro += 1
        if r & 3 == 0:
            m.serpientes_giran()
        for k in range(m.rb(0xD025)):
            hl = 0xD026 + 3 * k
            c = ((m.rb(hl + 2) >> 1) << 2) + 0x80
            if not m.rb(0xD113 + k):
                m.pinta_casilla(m.rw(hl), c & 0xFF)

    def serpientes_giran(self):
        """0x5D52."""
        m = self
        if not m.rb(0xD25C) or not m.rb(0xD025):
            return
        b = m.rb(0xD025)
        hl = 0xD02B
        if not m.rb(0xD1FD) & 1:
            b += 1
            hl -= 3
        m.wb(0xD1FD, m.rb(0xD1FD) + 1)
        b >>= 1
        if not b:
            return
        a = ((m.aleatorio() & 3) << 1) | 1
        for _ in range(b):
            m.wb(hl, a)
            hl += 6
            a += 2
            if a >= 8:
                a = 1

    def calaveras_despiertan(self):
        """0x5CC0."""
        m = self
        if not m.rb(0xD25C):
            return
        if not m.rb(0xC81C) and not m.rb(0xD1F3):
            return
        if m.rb(0xD1F8):
            return
        a = m.rb(0xD1F9)
        if not a:
            m.wb(0xD1F9, 6)
            m.wb(0xD1F8, 1)
            return
        m.wb(0xD1F9, a - 1)
        if m.rb(0xD044):
            no(0x5CF8)

    def calaveras(self, donde):
        """0x5B79 calaveras_andan, 0x5C30 calaveras_pintan, 0x5C83 calaveras_piezas."""
        if self.rb(0xD1F8) and self.rb(0xD044):
            no(donde)

    def despiertan_dragones(self):
        """0x54D4."""
        m = self
        if not m.rb(0xC81C) and not m.rb(0xD1F3):
            return
        if m.rb(0xD1FC) or not m.rb(0xD063):
            return
        for k in range(m.rb(0xD063)):
            hl = 0xD064 + 3 * k
            c = m.rb(hl + 2)
            if not m.rb(0xD127 + k) and c != 1:
                m.pinta_casilla(m.rw(hl), {3: 0xB0, 5: 0xB4}.get(c, 0xB2))
        m.wb(0xD1FC, 1)

    def dragones_miran(self):
        """0x536B."""
        m = self
        if m.rb(0xC81C) or not m.rb(0xD25C) or not m.rb(0xD1FC) or not m.rb(0xD063):
            return
        n = m.rb(0xD063)
        for k in range(n):                               # 0x5357 apaga_bit0
            m.wb(0xD0DC + 6 * k, m.rb(0xD0DC + 6 * k) & 0xFE)
        for k in range(n):
            e, d, c = m.rb(0xD064 + 3 * k), m.rb(0xD065 + 3 * k), m.rb(0xD066 + 3 * k)
            iy = 0xD0DC + 6 * k
            if not dist(m.rb(0xD019), d) & 0xFC:
                no(0x539A)                               # mira_vertical
            if not dist(m.rb(0xD018), e) & 0xFC:
                if c & 2:                                # 0x540D mira_horizontal
                    if m.rb(0xD019) >= d:
                        no(0x5418)
                    if c == 7:
                        m.wb(iy, m.rb(iy) | 1)
        for k in range(n):
            if m.rb(0xD0D6) >= 4:
                return
            hl = 0xD0DC + 6 * k
            x = m.rb(hl)
            if not m.rb(0xD127 + k) and x & 1 and not x & 0x80 and not x & 2:
                m.escupe_fuego(k, hl)
        for k in range(n):
            hl = 0xD0DC + 6 * k
            if not m.rb(hl) & 0x80 and m.rb(hl) & 2:
                m.wb(hl, 0)

    def escupe_fuego(self, k, hl):
        """0x5428."""
        m = self
        iy = hl - 5
        m.m[iy:iy + 3] = m.m[0xD064 + 3 * k:0xD067 + 3 * k]
        m.ww(0xD011, m.rw(iy))
        s = m.rb(iy + 2)
        m.wb(0xD013, s)
        m.wb(iy + 3, m.rb(0x54D0 + (s >> 1)))
        d, e = m.delante_libre()
        if d == 0x5C or e == 0x5C:
            no(0x5463)
        if d | e:
            return
        m.avanza_hl(iy)
        m.ww(0xD011, m.rw(iy))
        d, e = m.delante_libre()
        if d == 0x5C or e == 0x5C:
            no(0x5481)
        if d | e:
            m.wb(iy + 3, m.rb(iy + 3) + 0x10)
        else:
            antes = m.rw(iy)
            m.avanza_hl(iy)
            p = m.rw(iy)
            m.ww(iy, antes)
            if dist(m.rb(0xD018), p & 0xFF) < 4 and dist(m.rb(0xD019), p >> 8) < 4:
                m.wb(iy + 3, m.rb(iy + 3) + 0x10)
        m.wb(0xD0D6, m.rb(0xD0D6) + 1)
        m.wb(iy + 5, m.rb(iy + 5) | 0x80)

    def mueve_fuegos(self):
        """0x52AC."""
        m = self
        if not m.rb(0xD1FC) or not m.rb(0xD063):
            return
        m.wb(0xD1FE, 0x17)
        m.quita_sprite_doble(0x17)
        m.quita_sprite_doble(0x19)
        iy = 0xD0D7
        for _ in range(m.rb(0xD063)):
            f = m.rb(iy + 5)
            if f & 0x80:
                if f & 2:
                    m.wb(iy + 5, 2)
                else:
                    m.wb(0xD013, m.rb(iy + 2))
                    m.avanza_hl(iy)
                    m.xy_de_hl(iy)
                    m.pon_sprite(m.rb(0xD1FE), iy + 3)
                    m.wb(0xD1FE, m.rb(0xD1FE) + 1)
                    if m.rb(iy + 3) >= 0x1C:
                        m.wb(iy + 5, m.rb(iy + 5) | 2)
                        m.wb(0xD0D6, m.rb(0xD0D6) - 1)
                    else:
                        m.ww(0xD011, m.rw(iy))
                        m.wb(0xD013, m.rb(iy + 2))
                        d, e = m.delante_libre()
                        if d == 0x5C or e == 0x5C:
                            no(0x531D)
                        choca = bool(d | e)
                        if not choca:
                            m.avanza_uno()
                            p = m.rw(0xD011)
                            if dist(m.rb(0xD018), p & 0xFF) < 4 and dist(m.rb(0xD019), p >> 8) < 4:
                                choca = True
                        if choca:
                            m.wb(iy + 3, m.rb(iy + 3) + 0x10)
            iy += 6

    # --- los rodadores ----------------------------------------------------------------------------------------
    def sprite_rodador(self, iy):
        """0x5B6A."""
        self.anima(0x650B, iy)
        self.xy_de_hl(iy)
        self.sprite_doble(self.rb(0xD1FE), iy + 3)

    def rodadores_ven(self):
        """0x5961."""
        m = self
        if m.rb(0xC81C) or not m.rb(0xD25C):
            return
        for k in range(m.rb(0xD0A1)):
            iy = 0xD0A2 + 8 * k
            if not m.rb(0xD131 + k) and m.rb(0xD018) == m.rb(iy) and not m.rb(iy + 7):
                m.wb(iy + 7, 3 if m.rb(0xD019) >= m.rb(iy + 1) else 7)

    def rodadores_ruedan(self):
        """0x59A6."""
        m = self
        n = m.rb(0xD0A1)
        if not n:
            return
        m.wb(0xD1FE, 0x0C)
        for k in range(n):
            iy = 0xD0A2 + 8 * k
            m.wb(0xD218, m.rb(iy + 2))
            if not m.rb(0xD131 + k) and m.rb(iy + 7):
                m.wb(iy + 2, m.rb(iy + 7))
                m.ww(0xD011, m.rw(iy))
                m.wb(0xD013, m.rb(iy + 2))
                m.wb(0xD212, 1)
                m.wb(iy + 5, 0xC4)
                if m.rb(iy + 1) & 1:
                    m.wb(iy + 3, 0x6C)                   # 0x5A52 rodador_entre_casillas
                    m.un_paso(iy, m.rb(iy + 2))
                    m.xy_de_hl(iy)
                    m.pon_sprite(m.rb(0xD1FE), iy + 3)
                else:
                    d, e = m.delante_libre()
                    m.wb(0xD1EE, e)
                    m.wb(0xD1EF, d)
                    if m.que_hay_delante() != 4:
                        m.wb(iy + 7, 0)
                        m.wb(iy + 2, m.rb(0xD218))
                    else:
                        m.wb(iy + 3, 0x68)
                        m.borra_casilla()
                        m.un_paso(iy, m.rb(iy + 2))
                        de = m.rw(iy)
                        m.quita_sprite_doble(m.rb(0xD1FE))
                        m.xy_de_hl(iy)
                        m.pon_sprite(m.rb(0xD1FE), iy + 3)
                        m.un_paso(iy, m.rb(iy + 2))
                        m.wb(0xD1FF, 1)
                        m.pinta_casilla(m.rw(iy), 0x90)
                        m.wb(0xD1FF, 0)
                        m.ww(iy, de)
            m.wb(0xD1FE, m.rb(0xD1FE) + 2)
        m.wb(0xD212, 0)

    def rodadores_andan(self):
        """0x5A65."""
        m = self
        n = m.rb(0xD0A1)
        if not n:
            return
        m.wb(0xD1FE, 0x0C)
        m.wb(0xD212, 1)
        for k in range(n):
            iy = 0xD0A2 + 8 * k
            if not m.rb(0xD131 + k) and not m.rb(iy + 7):
                m.wb(0xD013, m.rb(iy + 2))
                m.sprite_rodador(iy)
                m.ww(0xD011, m.rw(iy))
                m.wb(0xD013, m.rb(iy + 2))
                m.borra_casilla()
                elegido = None
                if m.rb(0xD25C):
                    m.sentidos_hacia_jugador()
                    for j in range(4):
                        s = m.rb(0xD20C + j)
                        m.wb(0xD013, s)
                        m.mira_delante()
                        if m.rb(0xC81C):
                            no(0x5ABF)
                        guarda = m.rw(0xD011)
                        r = m.que_hay_delante()
                        m.ww(0xD011, guarda)
                        if r == 4:
                            elegido = s
                            break
                if elegido is None:
                    m.wb(0xD013, 0)
                else:
                    m.wb(iy + 2, elegido)
                s = m.rb(0xD013)
                m.un_paso(iy, s)
                de = m.rw(iy)
                m.sprite_rodador(iy)
                m.un_paso(iy, m.rb(0xD013))
                m.wb(0xD1FF, 1)
                m.pinta_casilla(m.rw(iy), 0x90)
                m.wb(0xD1FF, 0)
                m.ww(iy, de)
            m.wb(0xD1FE, m.rb(0xD1FE) + 2)
        m.wb(0xD212, 0)

    def rodadores_sprites(self):
        """0x5B28."""
        m = self
        if not m.rb(0xD25C) or not m.rb(0xD0A1):
            return
        m.wb(0xD1FE, 0x0C)
        for k in range(m.rb(0xD0A1)):
            iy = 0xD0A2 + 8 * k
            if not m.rb(0xD131 + k) and (m.rb(iy) ^ m.rb(iy + 1)) & 1:
                s = m.rb(iy + 2)
                m.wb(0xD013, s)
                m.un_paso(iy, s)
                m.sprite_rodador(iy)
            m.wb(0xD1FE, m.rb(0xD1FE) + 2)

    def sentidos_hacia_jugador(self):
        """0x5888: los 4 sentidos en 0xD20C, primero el eje mas largo; el contrario al de ahora, al final."""
        m = self
        if m.rb(0xC81C):
            no(0x588C)
        p = m.rw(0xD011)
        h, l = p >> 8, p & 0xFF
        d = (m.rb(0xD019) - h) & 0xFF
        r = [0, 0, 0, 0]
        if m.rb(0xD019) >= h:
            r[1], r[3] = 0, 2
        else:
            d = (-d) & 0xFF
            r[1], r[3] = 2, 0
        e = (m.rb(0xD018) - l) & 0xFF
        if m.rb(0xD018) >= l:
            r[0], r[2] = 2, 0
        else:
            e = (-e) & 0xFF
            r[0], r[2] = 0, 2
        r[0] += 1
        r[2] += 1
        if d < e:
            r[0] -= 1
            r[2] -= 1
            r[1] += 1
            r[3] += 1
        m.m[0xD208:0xD20C] = bytes(r)
        c = 1
        for k in range(4):
            m.wb(0xD20C + r[k], c)
            c += 2
        s = m.rb(0xD013)
        if s:
            s ^= 4
            for j in range(3):
                if m.rb(0xD20C + j) == s:
                    m.m[0xD20C + j:0xD20F] = m.m[0xD20C + j + 1:0xD210]
                    m.wb(0xD20F, s)
                    break

    def sale_del_huevo(self):
        """0x4C4D."""
        m = self
        if m.rb(0xD21A) & 3 or m.rb(0xD0CF) or not m.rb(0xD1F6):
            return
        no(0x4C5D)

    # --- la vuelta del bucle ------------------------------------------------------------------------------------
    def lee_demo(self):
        """0x442C."""
        m = self
        hl = m.rw(0xD2D2)
        if not m.rb(0xD2CF):
            m.wb(0xD2CF, m.rb(hl))
            m.ww(0xD2D2, hl + 1)
        m.wb(0xD008, 0)
        m.wb(0xD007, 0)
        c = m.rb(0xD2CF)
        if c == 0x40:
            m.wb(0xD262, 1)
            return
        if c & 0x80:
            m.wb(0xD007, 1)
        m.wb(0xD008, (c & 0x70) >> 4)
        a = (c & 0x0F) - 1
        m.wb(0xD2CF, 0 if a == 0 else (c & 0x70) | (a & 0xFF))

    def cuenta_tiempo(self):
        """0x44F0 reloj_tipo_b y 0x452F cuenta_tiempo."""
        m = self
        if m.rb(0xC81C) or m.rb(0xC81A):
            no(0x44FC)
        if not m.rb(0xD25C) or m.rb(0xD260):
            return
        m.wb(0xD25F, m.rb(0xD25F) - 1)
        if m.rb(0xD25F):
            return
        m.wb(0xD25F, 5)
        m.wb(0xC81D, m.rb(0xC81D) - 1)
        if not m.rb(0xC81D):
            no(0x4549)

    def una_vuelta(self):
        """0x4277 bucle_de_juego; devuelve False al acabar la ronda."""
        m = self
        if m.rb(0xC819) and m.rb(0xD007):
            no(0x4280)
        m.wb(0xD22A, 0)
        m.lee_demo()
        m.pinta_ronda()
        m.choques()
        if m.rb(0xC81A):
            no(0x4551)                                   # pinta_premio: solo TYPE B
        m.cuenta_tiempo()
        if m.rb(0xD210) or m.rb(0xD211):
            no(0x42A3)
        m.coge_premio()
        if m.rb(0xD25B):
            m.ronda_superada()
            return False
        if m.rb(0xD262):
            no(0x42BB)
        if m.rb(0xC80E):
            no(0x6975)
        m.parpadeo_marcas()
        m.pinta_disparos()
        m.despiertan_dragones()
        m.rodadores_ven()
        m.relojes_enemigos()
        if m.rb(0xD22E):
            no(0x5078)
        if (m.rb(0xD018) ^ m.rb(0xD019)) & 1:
            no(0x5081)                                   # boton_jugador a mitad de casilla
        if m.rb(0xD007) or m.rb(0xD230):
            no(0x48CA)
        m.mueve_disparo()
        m.mueve_jugador()
        m.bloque_empujado()
        m.huevo_empujado()
        m.serpientes_miran()
        m.calaveras_despiertan()
        m.calaveras(0x5B83)
        m.rodadores_ruedan()
        m.rodadores_andan()
        m.dragones_miran()
        m.mueve_fuegos()
        if m.rb(0xD082):
            no(0x4BE6)                                   # ojos_vigilan
        m.parpadea_rotulo()
        m.wb(0xD22A, 1)
        m.espera_media_vuelta("4305")
        m.wb(0xD008, 0)
        m.toca_fuego()                                   # 0x568C choques_fuegos
        if m.rb(0xD210):
            no(0x4313)
        m.mueve_disparo()
        m.bloque_empujado()
        m.huevo_empujado()
        m.jugador_entre_casillas()
        m.serpientes_miran()
        m.calaveras_despiertan()
        m.calaveras(0x5C3A)
        m.rodadores_ruedan()
        m.rodadores_sprites()
        m.mueve_fuegos()
        m.parpadea_rotulo()
        m.calaveras(0x5C8D)
        if not m.rb(0xD25C) and m.rb(0xD25D):
            m.wb(0xD25C, 1)                              # y la musica de la ronda (0x4353)
        m.espera_media_vuelta("4356")
        return True

    def mueve_disparo(self):
        """0x50FF."""
        self.quita_sprite(1)
        if self.rb(0xD0CF):
            no(0x5109)

    def huevo_empujado(self):
        """0x4D45 y 0x4AC3 mueve_huevo."""
        if self.rb(0xD1EB):
            no(0x4D4A)
        if not self.rb(0xD22D) and self.rb(0xD220):
            no(0x4ACD)

    def ronda_superada(self):
        """0x4681: el jugador salta 9 veces y la ronda siguiente; en la demostracion, al titulo (0x6129)."""
        m = self
        m.quita_sprite(1)
        m.wb(0xD261, 1)                                  # 0x696B rotulo_jugador_on
        if m.rb(0xC80E):
            no(0x6975)
        m.wb(0xD01B, 0x98)
        m.xy_de_hl(0xD018)
        c = 9
        while True:
            m.sprite_doble(0x1B, 0xD01B)
            c -= 1
            if not c:
                break
            a = m.rb(0xD01B) ^ 0x58
            m.wb(0xD01B, a)
            y = m.rb(0xD009)
            if a == 0xC0:
                y -= 8
            m.wb(0xD009, y + 4)
            m.espera_b(0x10)
        m.espera_b(0x20)
        if m.rb(0xC81C):
            no(0x46CB)
        m.wb(0xC81B, m.rb(0xC81B) + 1)
        if m.rb(0xC81B) == 0x6A:
            no(0x46FA)
        # 0x46FD: la sala BONUS solo tras las rondas 5n; la 87 no
        if (m.rb(0xC81B) - 1) % 5 == 0:
            no(0x4704)
        # 0x6129 fin_de_vida
        m.pinta_marcador()
        m.pinta_disparos()
        p = m.rw(0xD2D2) + 1                             # 0x613D: cierra la grabacion con 0x40
        m.wb(p, 0x40)
        # 0x61AA fin_partida: en la demostracion, al titulo (0x40AF)
        m.wb(0xC81C, 0)
        m.fin = True

    def juega(self):
        self.arranca()
        while self.una_vuelta():
            pass
        return self.cuadros


def casilla_a_pos(x):
    """0x6705."""
    return ((x >> 4) * 4 + 4) << 8 | ((x & 0x0F) * 4 + 2)


def dir_nombres(hl):
    """0x658F: 0x1800 + L * 16 + H / 2."""
    return (0x1800 + (hl & 0xFF) * 16 + ((hl >> 8) >> 1)) & 0xFFFF


def mapa_de_vram(hl):
    """0x66EE."""
    return (hl - 0x1800 + 0xC81E) & 0xFFFF


def compara(d, e, h, c):
    """0x63F3: bit 0 si D es la pieza C, bit 1 si E."""
    return (d & h == c) | (e & h == c) << 1


def dist(a, b):
    """sub / jr nc / neg."""
    x = (a - b) & 0xFF
    return x if a >= b else (-x) & 0xFF


def rrca(a):
    return (a >> 1 | a << 7) & 0xFF


def daa_suma(a):
    """add a,1 / daa."""
    r = (a + 1) & 0xFF
    if (a & 0x0F) + 1 > 9:
        r = (r + 6) & 0xFF
    if a + 1 > 0x99 or (r & 0xF0) > 0x90:
        r = (r + 0x60) & 0xFF
    return r


def daa_resta(a):
    """sub 1 / daa."""
    r = (a - 1) & 0xFF
    if a & 0x0F == 0:
        r = (r - 6) & 0xFF
    if a == 0:
        r = (r - 0x60) & 0xFF
    return r


def registro_r():
    with open(REGISTRO_R, encoding="utf-8") as f:
        d = json.load(f)
    return d["semilla"], d["giros"]


def demo(al_esperar=None):
    semilla, giros = registro_r()
    m = Motor(semilla, giros, al_esperar)
    m.juega()
    return m


if __name__ == "__main__":
    m = demo()
    print("cuadros", len(m.cuadros), "giros usados", m.n_giro)
