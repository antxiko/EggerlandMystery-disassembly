#!/usr/bin/env python3
"""La demostracion jugada por tools/motor_demo.py contra el cartucho ejecutado en nuestro emulador.

1. Mide en el cartucho el registro R donde el juego lo lee (0x4123, la semilla; 0x5D1C, el giro de las
   serpientes) y lo guarda en tools/demo_registro_r.json: es lo unico que el motor recibe de fuera.
2. Compara, en cada punto en que el programa se pone a esperar (las dos medias vueltas, 0x4305 y 0x4356, y
   cada espera_b de la salida, 0x6CB0), la RAM del juego y la VRAM entera del cartucho con las del motor.
   Quedan fuera los relojes de cuadros (0xD002, 0xD219, 0xD21A), los colores del agua (0xD21C-0xD21F y el
   color del caracter 1 en la VRAM: rotan en cada vuelta del bucle de espera, segun la velocidad de la CPU)
   y lo que la BIOS y el sonido tocan (0xD004-0xD006, la pila).
   R#5 se compara sin su bit 0: el juego cambia de tabla de atributos cada cuadro (0x43DA), y si la
   interrupcion cae entre 0x43DA y 0x43DE el cartucho pierde un cambio; depende del reloj (se cuenta aparte).
3. Compara las imagenes de cada cuadro: las del motor contra las del cartucho en cada interrupcion. Solo
   pueden diferir los cuadros en que el cartucho estaba aun haciendo la logica de la media vuelta (el motor
   la da hecha): se comprueba que todos los distintos son de esos.

Uso: coteja_demo_rom.py [--mide]   (--mide: vuelve a medir el registro R)
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import motor_demo as M  # noqa: E402
import vdp  # noqa: E402
from egg_run import Juego, pulsa  # noqa: E402

PUNTOS = {0x4305: "4305", 0x4356: "4356", 0x6CB0: "espera_b"}
FUERA_RAM = {0xD002, 0xD219, 0xD21A, 0xD21C, 0xD21D, 0xD21E, 0xD21F, 0xD004, 0xD005, 0xD006}
RAM = [(0xC800, 0xC820), (0xC81E, 0xD002), (0xD003, 0xD300), (0xD5F6, 0xD5F8), (0xD87B, 0xDD4F)]
AGUA = set(a + t + k for t in (0x2008, 0x2808, 0x3008) for a in (0,) for k in range(8))


def cartucho():
    """(semilla, giros, [(donde, ram, vram, regs)], [(vram, regs, a_medias) por cuadro])."""
    g = Juego()
    g.arranca()
    pulsa(g, [])
    semilla, giros, puntos, cuadros = [], [], [], []
    en_juego = []
    logica = [False]
    antes = g.vigila

    def v(pc):
        if pc == 0x412C and not semilla:
            semilla.append(g.mem[0xD5F6] | g.mem[0xD5F7] << 8)
        if pc == 0x4277 and not en_juego:
            en_juego.append(1)
        if en_juego and pc == 0x5D1E:
            giros.append(g.a)
        if en_juego and pc in PUNTOS:
            puntos.append((PUNTOS[pc], bytes(g.mem), bytes(g.vdp.vram), bytes(g.vdp.regs)))
        if pc in (0x43E9, 0x4277):
            logica[0] = True
        if pc in (0x43C5, 0x6C8D):
            logica[0] = False
        if en_juego and pc == 0xB2DA:
            en_juego.append(2)
        if antes:
            antes(pc)
    g.vigila = v
    while not en_juego:
        g.un_cuadro()
    while len(en_juego) < 2:
        g.un_cuadro()
        if len(en_juego) < 2:
            cuadros.append((bytes(g.vdp.vram), bytes(g.vdp.regs), logica[0]))
    return semilla[0], giros, puntos, cuadros


def diferencias(ram1, vram1, regs1, ram2, vram2, regs2):
    d = []
    for a0, a1 in RAM:
        d += ["ram %04x:%02x/%02x" % (a, ram1[a], ram2[a]) for a in range(a0, a1)
              if a not in FUERA_RAM and ram1[a] != ram2[a]]
    d += ["vram %04x:%02x/%02x" % (a, vram1[a], vram2[a]) for a in range(0x4000)
          if a not in AGUA and not 0x1C00 <= a < 0x2000 and vram1[a] != vram2[a]]
    if bytes(r & (0xFE if i == 5 else 0xFF) for i, r in enumerate(regs1)) !=             bytes(r & (0xFE if i == 5 else 0xFF) for i, r in enumerate(regs2)):
        d.append("regs %s/%s" % (regs1.hex(), regs2.hex()))
    return d


def main(argv):
    semilla, giros, suyos, suyas = cartucho()
    if "--mide" in argv or not os.path.exists(M.REGISTRO_R):
        with open(M.REGISTRO_R, "w", encoding="utf-8") as f:
            json.dump({"que": "el registro R del Z80 donde el juego lo lee: la semilla (0xD5F6, de 0x4123) "
                              "y R en cada 0x5D1C (las serpientes giran si R & 3 = 0); medido con "
                              "tools/coteja_demo_rom.py en el cartucho ejecutado",
                       "semilla": semilla, "giros": giros}, f, indent=0)
        print("registro R medido:", len(giros), "lecturas")
    mios = []

    def al_esperar(m, donde):
        mios.append((donde, bytes(m.m), bytes(m.v), bytes(m.regs)))
    try:
        m = M.demo(al_esperar)
        fallo = None
    except M.NoEnLaDemo as e:
        m, fallo = None, e
    malos = r5 = 0
    for k in range(min(len(suyos), len(mios))):
        (dn1, ram1, vram1, regs1), (dn2, ram2, vram2, regs2) = suyos[k], mios[k]
        d = diferencias(ram1, vram1, regs1, ram2, vram2, regs2)
        r5 += regs1[5] != regs2[5]
        if dn1 != dn2:
            d.insert(0, "punto %s/%s" % (dn1, dn2))
        if d:
            malos += 1
            if malos <= 3:
                print("punto", k, dn1, len(d), "diferencias:", d[:16])
    print("puntos de espera: cartucho %d, motor %d, con diferencias %d (R#5 cambiado de tabla en %d)"
          % (len(suyos), len(mios), malos, r5))
    if fallo:
        print("EL MOTOR SE PARO en un ramal sin transcribir:", fallo)
        return 1
    # los cuadros: el motor apunta uno por interrupcion desde la primera vuelta; el cartucho empieza a
    # contar en la interrupcion siguiente a 0x4277
    mias = m.cuadros[1:]
    distintos = []
    for k in range(min(len(mias), len(suyas))):
        a = vdp.imagen(mias[k][0], mias[k][1], escala=1)
        b = vdp.imagen(suyas[k][0], suyas[k][1], escala=1)
        if a.tobytes() != b.tobytes():
            distintos.append(k)
    print("cuadros: cartucho %d, motor %d, imagenes distintas %d" % (len(suyas), len(mias), len(distintos)))
    otros = [k for k in distintos if not suyas[k][2]]
    print("  de ellos, con el cartucho a mitad de la logica: %d; otros: %s" % (len(distintos) - len(otros),
                                                                            otros[:40]))
    if "--guarda" in sys.argv:
        for k in distintos[:3] + otros[:3]:
            vdp.imagen(mias[k][0], mias[k][1], escala=2).save("work/demo/c%04d_motor.png" % k)
            vdp.imagen(suyas[k][0], suyas[k][1], escala=2).save("work/demo/c%04d_cartucho.png" % k)
    return 1 if malos or otros or len(mias) != len(suyas) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
