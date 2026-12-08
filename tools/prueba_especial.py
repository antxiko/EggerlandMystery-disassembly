"""Tras la ronda 100: TYPE A con la palabra especial mal -> titulo; TYPE B -> ronda 1 (sin palabra)."""
import sys
sys.path.insert(0, 'tools')
import guion, imagenes as I
from egg_run import pulsa

def hasta_tras_100(tipo):
    g = guion.partida(tipo)
    q = I.en_pc(g, 0x412C, lambda g: g.mem.__setitem__(0xC81B, 100)); g.hasta_pc(0x4277); q()
    g.mem[0xD25B] = 1
    assert g.hasta_pc(0x424A, 3000) == 0x424A
    g.hasta_pc(0x4277)
    print('TYPE', 'AB'[tipo], 'tras la 100: ronda', g.mem[0xC81B], 'sala', g.mem[0xC81C])
    g.mem[0xD25B] = 1
    return g

g = hasta_tras_100(0)
assert g.hasta_pc(0xAE35, 3000) == 0xAE35
g.cuadros(30); pulsa(g, ['espacio']); g.cuadros(3); pulsa(g, [])
assert g.hasta_pc(guion.CLAVE, 3000) == guion.CLAVE
print('TYPE A: pide la palabra, modo', g.mem[0xD864])
vuelta = []
I.en_pc(g, 0x409F, lambda g: vuelta.append('vuelve_al_titulo'))
I.en_pc(g, 0x424A, lambda g: vuelta.append('monta_ronda'))
I.mete_iconos(g, [1] * 10)
g.cuadros(100)
print('TYPE A con palabra falsa ->', vuelta)

g = hasta_tras_100(1)
r = g.hasta_pc([0x424A, guion.CLAVE, 0xAE35], 3000)
print('TYPE B ->', hex(r), 'ronda', g.mem[0xC81B], 'sala', g.mem[0xC81C])
