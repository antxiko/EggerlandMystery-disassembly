"""STOP en la ronda: el jugador muere (0x55F8). CTRL pulsado al morir: la partida acaba sin GAME OVER (0x612F)."""
import sys
sys.path.insert(0, 'tools')
import guion, imagenes as I
from egg_run import pulsa
g = guion.partida(0)
g.hasta_pc(0x4277)
ev = []
for pc, n in ((0x6094, 'muere'), (0xAF03, 'pantalla_fin'), (0x61AA, 'fin_partida'), (0x412C, 'empieza_ronda')):
    I.en_pc(g, pc, lambda g, n=n: ev.append(n), True)
pulsa(g, ['stop']); g.cuadros(20); pulsa(g, [])
g.hasta_pc(0x4277, 3000)
print('STOP:', ev, 'vidas', g.mem[0xC811])
ev.clear()
pulsa(g, ['stop', 'ctrl']); g.cuadros(20)
g.cuadros(400)
pulsa(g, [])
print('STOP + CTRL:', ev, 'vidas', g.mem[0xC811], 'demo', g.mem[0xC819])
