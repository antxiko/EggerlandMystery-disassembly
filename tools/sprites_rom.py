#!/usr/bin/env python3
"""Los personajes de la hoja de sprites, SACADOS DEL CODIGO: que dibujos junta cada rutina y con que color.

Todo se lee de la ROM: las tablas (anima_jugador 0x64FB, la del rodador 0x650B, la calavera 0x5C7F, el fuego
0x54D0, las vueltas al morir 0x6120, el huevo que vuela 0x52AA) y los operandos de las instrucciones que ponen
dibujos y colores (cada uno se comprueba con su codigo de operacion antes de leerlo).

  grupos()   [(nombre, [[(dibujo, color), ...], ...])], el sprite de numero mas bajo primero (encima)
  colores()  {dibujo: [colores]}: los colores con que sale cada dibujo

Uso: sprites_rom.py [--coteja]   (--coteja: lo compara con tools/sprites_medidos.json, medido en el emulador)
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
ROM = open(os.path.join(os.path.dirname(AQUI), "eggerland.rom"), "rb").read()

LD_A = 0x3E   # ld a,n
LD_C = 0x0E   # ld c,n
LD_HL = 0x21  # ld hl,nn
ADD_A = 0xC6  # add a,n
XOR = 0xEE    # xor n


def rb(d):
    return ROM[d - 0x4000]


def op(d, codigo):
    """El operando de 8 bits de la instruccion de 0xd, comprobando que es la que se espera."""
    assert rb(d) == codigo, "0x%04X: esperaba %02X y hay %02X" % (d, codigo, rb(d))
    return rb(d + 1)


def op16(d, codigo):
    assert rb(d) == codigo, "0x%04X: esperaba %02X y hay %02X" % (d, codigo, rb(d))
    return rb(d + 1) | rb(d + 2) << 8


def tabla(d, n):
    return [rb(d + i) for i in range(n)]


def anima(base):
    """Los dibujos que deja anima (0x6498) por sentido: el quieto (0xD016) y el del paso (0xD014). Fila de 4
    bytes por sentido: el quieto y los pasos; en vertical (sentidos 0 y 2) los tres pasos por la fila, en
    horizontal (1 y 3) solo los dos primeros por la columna. Sin quieto (0), el quieto es el paso."""
    sale = []
    for s in range(4):
        fila = tabla(base + 4 * s, 4)
        pasos = fila[1:4] if s % 2 == 0 else fila[1:3]
        for p in pasos:
            sale.append((p, fila[0] or p))
    return sale


def grupos():
    blanco = op(0x4199, LD_A)                  # 0x0F en 0xD01C, 0xD020, 0xD0D5, 0xD0CE y 0xD0A8 + 8n
    ocho = op(0x4173, LD_A)                    # 8 en 0xD0A6 + 8n (rodador) y 0xD0DB + 6n (fuegos)
    assert op16(0x4178, LD_HL) == 0xD0A6 and op16(0x4181, LD_HL) == 0xD0DB and op16(0x41AA, LD_HL) == 0xD0A8
    cuatro = op(0x4163, LD_A)                  # 0xD01E: el color del 2o sprite del jugador
    huevo_c = op(0x418A, LD_A)                 # 0xD024 y 0xD22C: el color del huevo
    bloque_c2 = huevo_c + 1                    # inc a: 0xD022, el 2o del bloque
    assert rb(0x4192) == 0x3C                  # inc a

    g = []
    # calavera: sprite_doble(0xD1FE, 0x5C7F), dibujo y color de cada uno
    t = tabla(0x5C7F, 4)
    g.append(("calavera", [[(t[0], t[1]), (t[2], t[3])]]))
    # rodador: anima con la tabla 0x650B; el paso con el color 8, el quieto con 0x0F; rodando, 0x68 y 0x6C
    assert op16(0x5B6A, 0x01) == 0x650B        # ld bc,0x650B
    rod = [[(p, ocho), (q, blanco)] for p, q in anima(0x650B)]
    rod += [[(op(0x5A09, LD_A), ocho)], [(op(0x5A52, LD_A), ocho)]]
    g.append(("rodador", rod))
    # rayo de la medusa: 0x2C en horizontal, 0x30 en vertical, color 0xD0CE
    g.append(("rayo", [[(op(0x55A5, LD_A), blanco)], [(op(0x55B8, LD_A), blanco)]]))
    # fuego: la cuenta de partida de 0x54D0 segun el sentido, +16 al chocar; color 8 (0xD0DB + 6n)
    mas = op(0x54B7, ADD_A)
    assert op(0x5349, ADD_A) == mas and op16(0x5451, LD_HL) == 0x54D0
    fuegos = sorted(set(tabla(0x54D0, 4)) | {d + mas for d in tabla(0x54D0, 4)})
    g.append(("fuego", [[(d, ocho)] for d in fuegos]))
    # huevo: empujado 0x70 (0x74 si esta roto), en su sitio 0x70, saliendo 0xB0 y 0xB4, volando el de 0x52AA
    vuela = tabla(0x52AA, 2)
    huevo = [op(0x4D83, LD_C), op(0x4D8C, LD_C), op(0x4B46, LD_A), op(0x4B7E, LD_A), op(0x4F49, LD_A)]
    hl = [[(d, huevo_c)] for d in dict.fromkeys(huevo)]
    if [(vuela[0], vuela[1])] not in hl:
        hl.append([(vuela[0], vuela[1])])
    g.append(("huevo", hl))
    # bloque empujado: 0xD01F-0xD022
    g.append(("bloque", [[(op(0x41BB, LD_A), blanco), (op(0x41C0, LD_A), bloque_c2)]]))
    # disparo: 0xB8 en horizontal, 0xBC en vertical (ld c / ld c), color 0xD0D5
    bv = op(0x50D8, LD_C)
    g.append(("disparo", [[(bv, blanco)], [(bv + 4, blanco)]]))
    # protagonista: anima 0x64FB (paso 0xD01B color 15 encima, quieto 0xD01D color 4); al pasar de ronda salta
    # 0x98 <-> 0x98 ^ 0x58 y al morir 0x98 <-> 0x98 ^ 0x5C con el quieto que tuviera; luego las vueltas de 0x6120
    pro = [[(p, blanco), (q, cuatro)] for p, q in anima(0x64FB)]
    quietos = list(dict.fromkeys(q for _, q in anima(0x64FB)))
    salto = op(0x4691, LD_A)
    assert op(0x60A9, LD_A) == salto
    for d in (salto, salto ^ op(0x46A6, XOR), salto ^ op(0x60BE, XOR)):
        for q in quietos:
            if [(d, blanco), (q, cuatro)] not in pro:
                pro.append([(d, blanco), (q, cuatro)])
    k = 0x6120
    while rb(k):
        if [(rb(k), blanco), (rb(k + 1), cuatro)] not in pro:
            pro.append([(rb(k), blanco), (rb(k + 1), cuatro)])
        k += 2
    g.append(("protagonista", pro))
    return g


def colores():
    sale = {}
    for _, lista in grupos():
        for capas in lista:
            for d, c in capas:
                if c not in sale.setdefault(d, []):
                    sale[d].append(c)
    return {d: sorted(c) for d, c in sorted(sale.items())}


def coteja():
    medido = json.load(open(os.path.join(AQUI, "sprites_medidos.json"), encoding="utf-8"))
    vistos = set()
    for lista in medido["llamadas"].values():
        vistos |= set(lista)
    rom = set()
    for _, lista in grupos():
        for capas in lista:
            rom.add("_".join("%02X:%d" % dc for dc in capas))
    solo_rom, solo_medido = sorted(rom - vistos), sorted(vistos - rom)
    print("parejas: del codigo %d, medidas %d, comunes %d" % (len(rom), len(vistos), len(rom & vistos)))
    print("  solo del codigo:", solo_rom)
    print("  solo medidas:", solo_medido)
    col_m = {int(k, 16): sorted(v) for k, v in medido["colores"].items()}
    col_r = colores()
    dif = {d: (col_r.get(d), col_m.get(d)) for d in set(col_r) | set(col_m) if col_r.get(d) != col_m.get(d)}
    print("colores distintos (codigo, medido):", {"%02X" % d: v for d, v in sorted(dif.items())})
    return solo_medido, dif


if __name__ == "__main__":
    if "--coteja" in sys.argv:
        solo_medido, _ = coteja()
        sys.exit(1 if solo_medido else 0)
    for nombre, lista in grupos():
        print(nombre, " ".join("_".join("%02X:%d" % dc for dc in capas) for capas in lista))
