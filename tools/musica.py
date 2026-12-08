#!/usr/bin/env python3
"""Las musicas de Eggerland Mystery, tocadas por el motor del propio cartucho (tools/motor_musica.py).

toca (0xB6A9, A = el sonido) pide; sonido_cuadro (0xB765) es el motor de cada cuadro, que la interrupcion
(0x6C78) llama una vez por cuadro. Antes, inicia_sonido (0xB68B) deja los dos canales parados como el arranque.
0xD1F2 (los corazones que quedan) se pone a 1: con 0 la musica da pasos de mas (0xB799).
0xDD82 y 0xDD87 (R6 y R11 en la copia del PSG) no los escribe nunca el cartucho: se dejan a 0xFF, la RAM sin
iniciar del Philips VG 8020 de openMSX (cotejado con tools/coteja_psg.py).

Uso: musica.py barrido 0 21 | registros N | mp3 N fichero | todas carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import motor_musica as M  # noqa: E402

CFG = {
    "rom": "eggerland.rom",
    "org": 0x4000,
    "frame": 0xB765,
    "pide": 0xB6A9,
    "init": [(0xB68B, {})],
    "ram0": [(0xD1F2, 1), (0xDD82, 0xFF), (0xDD87, 0xFF)],
    "ram": (0xDD4F, 0xDDAB),
    "hz": 60,
    "maquina": "Philips_VG_8020",
    "piezas": [(0x08, "01_inicio.mp3", "Start"),
               (0x01, "02_ronda.mp3", "Round"),
               (0x06, "03_ronda_superada.mp3", "Round cleared"),
               (0x07, "04_muerte.mp3", "Death"),
               (0x0B, "05_game_over.mp3", "Game over"),
               (0x12, "06_sala_bonus.mp3", "BONUS room")],
}

if __name__ == "__main__":
    sys.exit(M.main(CFG, sys.argv[1:]))
