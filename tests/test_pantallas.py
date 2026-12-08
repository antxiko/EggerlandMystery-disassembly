"""Las pantallas dibujadas desde la ROM (tools/pinta_pantallas.py) contra el cartucho ejecutado.

Aqui las nueve que salen sin recorrer la partida; las once con `make coteja-pantallas-rom`.
"""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja_pantallas_rom as C  # noqa: E402
import pinta_pantallas as P  # noqa: E402


class Pantallas(unittest.TestCase):
    def test_nueve_pantallas(self):
        suyas = C.del_cartucho(lento=False)
        self.assertEqual(len(suyas), 9)
        for n, suya in suyas.items():
            mia = P.PANTALLAS[n]()
            self.assertEqual(bytes(mia[0x1800:0x1B00]), suya[0][0x1800:0x1B00], n)
            for a, c in ((0, 0x1800), (0x2000, 0x3800)):
                dif = [i for i in range(a, c) if mia[i] != suya[0][i]]
                # el caracter 1 (agua) rota de color en la partida y no sale en estas pantallas
                dif = [i for i in dif if (i & 0x7F8) != 0x008 or i < 0x2000]
                self.assertEqual(dif, [], n)
            px, _ = C.compara(n, mia, suya)
            self.assertEqual(px, 0, n)


if __name__ == "__main__":
    unittest.main()
