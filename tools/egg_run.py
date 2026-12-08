#!/usr/bin/env python3
"""El cartucho ejecutado entero, cuadro a cuadro: el Z80 de tools/z80run.py con la BIOS de tools/bios.py.

El arranque: INIT (0x4010) deja en H.STKE "rst 30h / ranura / 0x4037" y vuelve; el BASIC salta a H.STKE al
acabar de arrancar. Aqui se entra directamente en 0x4037.

La interrupcion: el arranque deja en H.TIMI (0xFD9F) "rst 30h / ranura / 0x6C78". La BIOS, en 0x0038, guarda
los registros, lee el estado del VDP (STATFL, 0xF3E7) y llama a H.TIMI; al volver los saca y hace ei / reti.
Aqui se hace lo mismo: los registros se guardan en Python, se llama a 0x6C78 con una vuelta falsa (0x0039) y
al llegar a ella se restauran.

El teclado de CHGET/CHSNS (el editor) sale de self.buffer, una lista de codigos: CHGET con el buffer vacio
espera al cuadro siguiente, como la BIOS.

El cuadro: 262 lineas de 228 ciclos (59.736, 60 Hz), con los ciclos de tools/ciclos.py. Las rutinas de la
BIOS no gastan ciclos: lo que se mide es el codigo del cartucho.

Lo que se apunta: cada direccion ejecutada (self.ejecutado) y cada byte de la ROM leido como dato (self.leido).
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from bios import Msx  # noqa: E402
from ciclos import ciclos  # noqa: E402

CICLOS_CUADRO = 228 * 262
VUELTA_INT = 0x0039

TECLA = {"espacio": (8, 0), "izq": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "der": (8, 7),
         "ins": (8, 2), "del": (8, 3), "select": (7, 6), "stop": (7, 4), "esc": (7, 2), "ret": (7, 7),
         "f1": (6, 5), "f2": (6, 6), "f3": (6, 7), "f4": (7, 0), "f5": (7, 1), "shift": (6, 0),
         "graph": (6, 2), "ctrl": (6, 1), "home": (8, 1)}
STICK = {frozenset(): 0, frozenset(["arriba"]): 1, frozenset(["arriba", "der"]): 2, frozenset(["der"]): 3,
         frozenset(["abajo", "der"]): 4, frozenset(["abajo"]): 5, frozenset(["abajo", "izq"]): 6,
         frozenset(["izq"]): 7, frozenset(["arriba", "izq"]): 8}


class Juego(Msx):
    def __init__(self, rom=None):
        if rom is None:
            rom = open(os.path.join(RAIZ, "eggerland.rom"), "rb").read()
        super().__init__(rom, 0x4000)
        self.rom = rom
        self.mem[0x0006] = 0x98
        self.mem[0x0007] = 0x98
        self.mem[0xFD9A:0xFDA4] = bytes([0xC9] * 10)
        self.mem[0xFCC1] = 0x00
        self.mem[0xFFA7] = 0xC9               # H.PHYD sin enganchar: no hay disquetera (va por cinta)
        self.iff = False
        self.ciclos = 0
        self.cuadro = 0
        self.ejecutado = set()
        self.leido = set()
        self.lectores = None                  # {direccion de la ROM: {pc que la lee}} si se pide
        self.vigila = None
        self.bios_usadas = set()
        self._pc0 = 0
        self.buffer = []
        self.guardado = None
        self.en_int = False

    def _leer(self, d):
        d &= 0xFFFF
        if 0x4000 <= d < 0xC000 and not (self._pc0 <= d < self._pc0 + 4):
            self.leido.add(d)
            if self.lectores is not None:
                self.lectores.setdefault(d, set()).add(self._pc0)
        return self.mem[d]

    def _escribir(self, d, v):
        d &= 0xFFFF
        if d < 0xC000:
            return
        self.mem[d] = v & 0xFF

    def _bios(self):
        pc = self.pc
        self.bios_usadas.add(pc)
        if pc == VUELTA_INT:                  # fin de H.TIMI: la BIOS saca los registros y hace ei / reti
            (self.pc, self.a, self.f, self.bc, self.de, self.hl, self.ix, self.iy,
             self.af_, self.bc_, self.de_, self.hl_, self.sp) = self.guardado
            self.iff = True
            self.en_int = False
            return
        if pc == 0x0024:                      # ENASLT
            self.pc = self._pop()
        elif pc == 0x013E:                    # RDVDP
            self.a = 0x80
            self.pc = self._pop()
        elif pc == 0x009C:                    # CHSNS: Z si no hay tecla
            self.f = (self.f & ~0x40) | (0x40 if not self.buffer else 0)
            self.pc = self._pop()
        elif pc == 0x009F:                    # CHGET: espera
            if self.buffer:
                self.a = self.buffer.pop(0)
                self.pc = self._pop()
            else:
                self.iff = True
                self.ciclos = max(self.ciclos, CICLOS_CUADRO)
        elif pc == 0x0156:                    # KILBUF
            self.buffer.clear()
            self.pc = self._pop()
        else:
            super()._bios()
            if pc in (0x0047, 0x0093):
                self.iff = True

    def paso(self):
        pc = self.pc
        if pc < 0x4000:
            self._bios()
            return
        self._pc0 = pc
        op = self.mem[pc]
        if op == 0xF3:
            self.iff = False
        elif op == 0xFB:
            self.iff = True
        self.ejecutado.add(pc)
        if self.vigila:
            self.vigila(pc)
        if op == 0x76:
            if not self.iff:
                raise RuntimeError("halt con las interrupciones cerradas en 0x%04X" % pc)
            self.pc = pc + 1
            self.ciclos = max(self.ciclos, CICLOS_CUADRO)
            return
        bc = self.bc
        self._una()
        self.ciclos += ciclos(self.mem, pc, self.pc, bc, self.bc)

    def arranca(self):
        """INIT (pone los ganchos) y luego H.STKE, como el BASIC."""
        self.llama(0x4010)
        assert self.mem[0xFEDA] == 0xF7
        self.sp = 0xF380
        self.pc = self.mem[0xFEDC] | self.mem[0xFEDD] << 8

    def interrupcion(self):
        self.guardado = (self.pc, self.a, self.f, self.bc, self.de, self.hl, self.ix, self.iy,
                         self.af_, self.bc_, self.de_, self.hl_, self.sp)
        self.iff = False
        self.en_int = True
        self.mem[0xF3E7] = 0x80
        if self.mem[0xFD9F] != 0xF7:
            self.iff = True
            self.en_int = False
            return
        self._push(VUELTA_INT)
        self.a = 0x80
        self.pc = self.mem[0xFDA1] | self.mem[0xFDA2] << 8

    def un_cuadro(self):
        while self.ciclos < CICLOS_CUADRO:
            self.paso()
        self.ciclos -= CICLOS_CUADRO
        self.cuadro += 1
        if self.iff and not self.en_int and (self.vdp.regs[1] & 0x20):
            self.interrupcion()

    def hasta_pc(self, pcs, tope=3000):
        """Cuadros hasta que el PC pase por una de `pcs`; devuelve cual (None si se agota el tope)."""
        pcs = set(pcs) if not isinstance(pcs, int) else {pcs}
        visto = []
        antes = self.vigila

        def v(pc):
            if pc in pcs and not visto:
                visto.append(pc)
            if antes:
                antes(pc)
        self.vigila = v
        try:
            for _ in range(tope):
                self.un_cuadro()
                if visto:
                    return visto[0]
        finally:
            self.vigila = antes
        return None

    def cuadros(self, n, cada=None):
        for _ in range(n):
            self.un_cuadro()
            if cada:
                cada(self)


def pulsa(g, teclas):
    t = bytearray([0xFF] * 11)
    for k in teclas:
        if k in TECLA:
            f, b = TECLA[k]
            t[f] &= ~(1 << b) & 0xFF
    g.teclas[:] = t
    g.stick = STICK.get(frozenset(k for k in teclas if k in ("arriba", "abajo", "izq", "der")), 0)
    g.trig = 0xFF if "espacio" in teclas else 0


if __name__ == "__main__":
    import vdp
    g = Juego()
    g.arranca()
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    g.cuadros(n)
    im = vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=2)
    im.save(sys.argv[2] if len(sys.argv) > 2 else "work/cuadro.png")
    print("cuadro", g.cuadro, "ejecutadas", len(g.ejecutado), "bios", sorted(hex(x) for x in g.bios_usadas))
