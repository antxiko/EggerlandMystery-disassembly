"""La demostracion de fabrica jugada por tools/motor_demo.py (el motor del juego en Python) contra el cartucho
ejecutado: la RAM del juego, la VRAM y los registros del VDP en cada punto en que el programa se pone a esperar.
Las imagenes de los 3867 cuadros, con `make coteja-demo-rom`."""
import json
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja_demo_rom as C  # noqa: E402
import motor_demo as M  # noqa: E402


class Demo(unittest.TestCase):
    def test_motor_igual_al_cartucho(self):
        semilla, giros, suyos, _ = C.cartucho()
        r = json.load(open(M.REGISTRO_R, encoding="utf-8"))
        # lo unico que el motor recibe de fuera: el registro R, medido en el cartucho
        self.assertEqual((r["semilla"], r["giros"]), (semilla, giros))
        mios = []
        M.demo(lambda m, donde: mios.append((donde, bytes(m.m), bytes(m.v), bytes(m.regs))))
        self.assertEqual(len(mios), len(suyos))
        for k, ((dn1, *a), (dn2, *b)) in enumerate(zip(suyos, mios)):
            self.assertEqual(dn1, dn2, k)
            self.assertEqual(C.diferencias(*a, *b), [], k)


if __name__ == "__main__":
    unittest.main()
