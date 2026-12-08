"""Las rondas dibujadas desde la ROM (tools/pinta_ronda.py) contra el cartucho ejecutado.

Aqui las rondas 1-6 y la sala BONUS 1 (con dragones que despiertan); las 115 enteras con
`make coteja-rondas` (tools/coteja_rondas.py).
"""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja_rondas as C  # noqa: E402
import pinta_ronda as P  # noqa: E402
import vdp  # noqa: E402


class Rondas(unittest.TestCase):
    def test_rondas_1_a_6_y_sala_1(self):
        vistas = []

        def cada(g, n, s):
            mia, _, _ = P.tabla_de_nombres(n, s)
            self.assertEqual(mia, bytes(g.vdp.vram[0x1800:0x1B00]), (n, s))
            a = P.imagen(n, s)
            b = vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=1).convert(a.mode)
            self.assertEqual(list(a.getdata()), list(b.getdata()), (n, s))
            vistas.append((n, s))
        C.recorre(cada, 6)
        # la sala BONUS 1 se juega con la ronda ya en 6
        self.assertEqual(vistas, [(1, 0), (2, 0), (3, 0), (4, 0), (5, 0), (6, 1), (6, 0)])

    def test_tabla_de_piezas(self):
        # 0xAAD7: 28 entradas de 9 bytes, la primera el hueco vacio (0x08) y la ultima el jugador
        t = P.piezas()
        self.assertEqual(len(t), 28)
        self.assertEqual(t[0x08], 0xAAD7)
        self.assertEqual(t[0x88], 0xAAD7 + 27 * 9)


if __name__ == "__main__":
    unittest.main()
