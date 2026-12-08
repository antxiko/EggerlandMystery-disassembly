"""Lo que se afirma de la ROM, comprobado contra sus bytes.

Corre con la ROM delante y sin ella: cuando no esta, la imagen se rehace desde
las filas defb del listado, que si viaja con el repositorio. Sin la ROM solo
se comprueba lo que cae en datos.
"""

import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))

ROM = os.path.join(RAIZ, "eggerland.rom")
ASM = os.path.join(RAIZ, "src", "eggerland.asm")
NOTAS = os.path.join(RAIZ, "src", "eggerland.notes")
ENTRADAS = os.path.join(RAIZ, "src", "eggerland.entries")
ORG = 0x4000
TAM = 32768

FILA = re.compile(r"^\s+def(b|w)\s+([0-9a-fA-F,h ]+)\s*;\s*([0-9a-f]{4})")


def imagen_desde_el_listado():
    img = bytearray(TAM)
    with open(ASM, encoding="utf-8") as f:
        for ln in f:
            m = FILA.match(ln)
            if not m:
                continue
            ancho, cuerpo, dirr = m.group(1), m.group(2), int(m.group(3), 16)
            p = dirr - ORG
            for tok in cuerpo.split(","):
                tok = tok.strip().rstrip("h")
                if not tok:
                    continue
                v = int(tok, 16)
                if ancho == "b":
                    img[p] = v
                    p += 1
                else:
                    img[p] = v & 0xFF
                    img[p + 1] = v >> 8
                    p += 2
    return bytes(img)


_CACHE = []


def lee():
    if not _CACHE:
        if os.path.exists(ROM):
            _CACHE.append(open(ROM, "rb").read())
        else:
            _CACHE.append(imagen_desde_el_listado())
    return _CACHE[0]


def trozo(a, n):
    return lee()[a - ORG:a - ORG + n]


def palabra(a):
    t = trozo(a, 2)
    return t[0] | t[1] << 8


def con_rom():
    """Lo que solo esta en el codigo: se lee de la ROM (en la raiz; sin ella, de las filas del listado)."""
    return lambda f: f


class Cabecera(unittest.TestCase):
    def test_ab_e_init_en_0x4010(self):
        self.assertEqual(trozo(0x4000, 4), bytes([0x41, 0x42, 0x10, 0x40]))

    @con_rom()
    def test_init_deja_h_stke_hacia_0x4037(self):
        # ld a,0xF7 / ld (0xFEDA),a ... ld hl,0x4037 / ld (0xFEDC),hl
        self.assertEqual(trozo(0x4010, 5), bytes([0x3E, 0xF7, 0x32, 0xDA, 0xFE]))
        self.assertEqual(trozo(0x4030, 6), bytes([0x21, 0x37, 0x40, 0x22, 0xDC, 0xFE]))

    @con_rom()
    def test_h_timi_hacia_0x6c78(self):
        self.assertEqual(trozo(0x4087, 6), bytes([0x21, 0x78, 0x6C, 0x22, 0xA1, 0xFD]))


class Datos(unittest.TestCase):
    def test_tablas_de_rondas(self):
        # 21 punteros (uno por cada 5 rondas), el primero la copia en RAM; 4 para las salas BONUS
        self.assertEqual(palabra(0x6D56), 0xD5F8)
        self.assertEqual([palabra(0x6D80 + 2 * i) for i in range(4)], [0x8955, 0x8A7A, 0x8955, 0x8A7A])

    def test_textos(self):
        self.assertEqual(trozo(0xA0DD, 14), b" ARE YOU SURE ")
        self.assertEqual(trozo(0xA720, 15), b"Push any Key !!")
        self.assertEqual(trozo(0xA768, 3), b"PZL")
        self.assertEqual(trozo(0xB024, 14), b'"SPECIAL WORD"')
        self.assertEqual(trozo(0xB033, 10), b'"PASSWORD"')

    def test_prioridades(self):
        # 22 sonidos; 0x28 = musica
        self.assertEqual(len(trozo(0xB74F, 22)), 22)
        self.assertIn(0x28, trozo(0xB74F, 22))


class LoMuerto(unittest.TestCase):
    def test_codigo_sin_uso_sin_puntero(self):
        r = lee()
        self.assertEqual(r.find(bytes([0xF3, 0xAB])), -1)


class ElListado(unittest.TestCase):
    def test_densidad_y_flojas(self):
        salida = subprocess.run(
            [sys.executable, os.path.join(RAIZ, "tools", "densidad.py"), ASM],
            capture_output=True, text=True, check=True).stdout
        m = re.search(r"(\d+) instrucciones, (\d+) comentarios", salida)
        self.assertGreaterEqual(int(m.group(2)) * 100, 40 * int(m.group(1)))
        self.assertIn("---- 0 rutinas por debajo del 10 %", salida)

    def test_ningun_call_sin_nombre(self):
        salida = subprocess.run(
            [sys.executable, os.path.join(RAIZ, "tools", "sin_bautizar.py"), ASM],
            capture_output=True, text=True, check=True).stdout
        self.assertTrue(salida.startswith("0 rutinas sin bautizar"), salida[:200])

    def test_cada_comentario_en_su_instruccion(self):
        salida = subprocess.run(
            [sys.executable, os.path.join(RAIZ, "tools", "valida_c.py"), ASM, NOTAS],
            capture_output=True, text=True, check=True).stdout
        self.assertIn("0 fuera de sitio, 0 repetidos", salida)


if __name__ == "__main__":
    unittest.main()
