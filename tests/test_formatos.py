"""Los formatos de tools/egg_formatos.py contra el cartucho ejecutado (tools/egg_run.py).

Cada decodificador se compara con lo que deja el propio codigo del cartucho en la VRAM o en la RAM.
"""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import egg_formatos as F  # noqa: E402
from egg_run import Juego, pulsa  # noqa: E402

ROM = open(os.path.join(RAIZ, "eggerland.rom"), "rb").read()


def foto_en(g, pc, tope=600):
    """La VRAM en el momento en que el PC pasa por `pc`."""
    foto = []
    antes = g.vigila

    def v(p):
        if p == pc and not foto:
            foto.append(bytes(g.vdp.vram))
    g.vigila = v
    try:
        for _ in range(tope):
            g.un_cuadro()
            if foto:
                return foto[0]
    finally:
        g.vigila = antes
    raise AssertionError("no paso por 0x%04X" % pc)


class Graficos(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        g = Juego()
        g.arranca()
        cls.tras_graficos = foto_en(g, 0x6BA0)      # carga_graficos acabada, empieza carga_sprites
        cls.tras_todo = foto_en(g, 0x4073)          # carga_todo acabada (arranque)
        cls.titulo = foto_en(g, 0xB3D0)             # el titulo en la tabla de nombres

    def test_patrones_en_los_tres_tercios(self):
        pat, fin = F.patrones(ROM, 0x8B97)
        self.assertEqual(len(pat), 2048)
        self.assertEqual(fin, 0x9090)
        for t in range(3):
            self.assertEqual(self.tras_graficos[t * 0x800:t * 0x800 + 0x800], pat)

    def test_colores_en_los_tres_tercios(self):
        col, fin = F.rle(ROM, 0x9097)
        self.assertEqual((len(col), fin), (2048, 0x9279))
        for t in range(3):
            self.assertEqual(self.tras_graficos[0x2000 + t * 0x800:0x2800 + t * 0x800], col)

    def test_sprites(self):
        spr, fin = F.patrones(ROM, 0x9287)
        self.assertEqual((len(spr), fin), (1792, 0x967E))
        self.assertEqual(self.tras_todo[0x3800:0x3800 + 1792], spr)

    def test_caracteres_f0(self):
        pat, _ = F.patrones(ROM, 0x9687)
        col, fin = F.rle(ROM, 0x97D8)
        self.assertEqual(fin, 0x9875)
        for t in range(3):
            self.assertEqual(self.tras_todo[t * 0x800 + 0x780:t * 0x800 + 0x800], pat[0x140:0x1C0])
            self.assertEqual(self.tras_todo[0x2780 + t * 0x800:0x2800 + t * 0x800], col[0x140:0x1C0])

    def test_pantalla_del_titulo(self):
        nom, fin = F.rle(ROM, 0xB3F0)
        # 15 filas: el LDIRVM de 0x6D50 copia 768 bytes, pero las filas 15-23 las pone 0xB3D0 despues
        self.assertEqual((len(nom), fin), (480, 0xB506))
        self.assertEqual(self.titulo[0x1800:0x1800 + 480], nom)


class Rondas(unittest.TestCase):
    """0xA824 desempaqueta la ronda 0xC81B (o la sala 0xC81C) en 0xC000: 121 casillas por filas y un 0xFF."""

    @classmethod
    def setUpClass(cls):
        cls.g = Juego()
        cls.g.arranca()
        cls.g.hasta_pc(0x4079)                       # las rondas 1-5 ya copiadas a 0xD5F8

    def desempaqueta(self, ronda, sala):
        g = self.g
        g.mem[0xC81B] = ronda
        g.mem[0xC81C] = sala
        g.llama(0xA824)
        return g

    def test_las_105_rondas(self):
        a = F.direccion_ronda(ROM, 1)
        self.assertEqual(a, 0x6D88)
        for n in range(1, 106):
            self.assertEqual(F.direccion_ronda(ROM, n), a, "ronda %d" % n)
            marcas, jug, cofre, cas, a = F.ronda(ROM, a)
            g = self.desempaqueta(n, 0)
            self.assertEqual(bytes(g.mem[0xC000:0xC079]), bytes(cas), "ronda %d" % n)
            self.assertEqual(g.mem[0xC079], 0xFF)
            self.assertEqual(list(g.mem[0xD87B:0xD87E]), marcas, "ronda %d" % n)
            self.assertEqual((g.mem[0xD88A], g.mem[0xD88B]), (jug, cofre), "ronda %d" % n)
        self.assertEqual(a, 0x8955)

    def test_las_salas_de_clave(self):
        vistas = set()
        for sala in range(1, 21):
            a = F.direccion_ronda(ROM, sala=sala)
            vistas.add(a)
            _, jug, cofre, cas, fin = F.ronda(ROM, a)
            self.assertLessEqual(fin, 0x8B97)
            g = self.desempaqueta(1, sala)
            self.assertEqual(bytes(g.mem[0xC000:0xC079]), bytes(cas), "sala %d" % sala)
            self.assertEqual((g.mem[0xD88A], g.mem[0xD88B]), (jug, cofre))
        self.assertEqual(len(vistas), 10)


class Claves(unittest.TestCase):
    """Cada clave de 0xB04A metida en la pantalla de la clave deja elegir hasta su ronda (0xD866)."""

    def test_las_20_claves(self):
        for ronda, iconos in F.claves(ROM):
            g = Juego()
            g.arranca()
            pulsa(g, [])
            g.cuadros(30)
            self.assertEqual(g.hasta_pc(0xB30C), 0xB30C)
            pulsa(g, ["espacio"]); g.cuadros(3); pulsa(g, []); g.cuadros(3)
            self.assertEqual(g.hasta_pc(0xB328), 0xB328)          # menu, TYPE A
            pulsa(g, ["espacio"]); g.cuadros(3); pulsa(g, []); g.cuadros(3)
            for ic in iconos:
                self.assertEqual(g.hasta_pc(0xACA7), 0xACA7)
                g.mem[0xD915] = 3 + 3 * ((ic - 1) // 7)          # el cursor de los iconos: fila
                g.mem[0xD916] = 6 + 3 * ((ic - 1) % 7)           # y columna
                pulsa(g, ["espacio"]); g.cuadros(3); pulsa(g, []); g.cuadros(3)
            self.assertEqual(g.hasta_pc(0xADAB), 0xADAB)
            self.assertEqual(g.mem[0xD866], ronda, "clave de la ronda %d" % ronda)

    def test_clave_falsa(self):
        g = Juego()
        g.arranca()
        pulsa(g, [])
        g.cuadros(30)
        g.hasta_pc(0xB30C)
        pulsa(g, ["espacio"]); g.cuadros(3); pulsa(g, []); g.cuadros(3)
        g.hasta_pc(0xB328)
        pulsa(g, ["espacio"]); g.cuadros(3); pulsa(g, []); g.cuadros(3)
        for _ in range(5):
            g.hasta_pc(0xACA7)
            pulsa(g, ["espacio"]); g.cuadros(3); pulsa(g, []); g.cuadros(3)
        self.assertEqual(g.hasta_pc(0xADAB), 0xADAB)
        self.assertEqual(g.mem[0xD866], 1)


if __name__ == "__main__":
    unittest.main()
