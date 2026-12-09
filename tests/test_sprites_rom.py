"""Los personajes de la hoja de sprites, leidos del codigo (tools/sprites_rom.py), contra lo medido en el
emulador (tools/sprites_medidos.json): cada pareja que el cartucho llego a pedir sale del codigo."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import sprites_rom as S  # noqa: E402


class SpritesRom(unittest.TestCase):
    def test_lo_medido_sale_del_codigo(self):
        solo_medido, dif = S.coteja()
        self.assertEqual(solo_medido, [])
        # el unico dibujo sin medir: 0x74, el huevo roto empujado, que la partida medida no llego a empujar
        self.assertEqual(sorted(dif), [0x74])

    def test_ocho_personajes(self):
        g = dict(S.grupos())
        self.assertEqual(list(g), ["calavera", "rodador", "rayo", "fuego", "huevo", "bloque", "disparo",
                                   "protagonista"])
        self.assertEqual(sum(len(v) for v in g.values()), 48)


if __name__ == "__main__":
    unittest.main()
