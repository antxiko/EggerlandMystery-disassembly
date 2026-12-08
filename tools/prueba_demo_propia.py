"""La demostracion repite la ultima partida: se juega la ronda 1 con un guion de mando, se pierde la ultima vida,
se deja pasar el GAME OVER y el titulo, y se comparan las posiciones del jugador (0x4277) de la partida y de la demo."""
import sys
sys.path.insert(0, 'tools')
import guion, imagenes as I
from egg_run import pulsa
g = guion.partida(0)
pos = []
reg = I.en_pc(g, 0x4277, lambda g: pos.append((g.mem[0xD018], g.mem[0xD019])), True)
g.hasta_pc(0x4277)
for k, n in [(['der'], 40), (['abajo'], 60), (['der'], 30), (['arriba'], 50), ([], 20), (['izq'], 40), (['abajo'], 40)]:
    pulsa(g, k); g.cuadros(n)
pulsa(g, [])
jugado = list(pos)
reg()
g.mem[0xC811] = 1; g.mem[0xD210] = 1
assert g.hasta_pc(0xAF35, 3000) == 0xAF35
assert g.hasta_pc(0x40DF, 6000) == 0x40DF          # sin tocar nada: la demostracion
print('demo de la ronda', g.mem[0xC81B])
demo = []
I.en_pc(g, 0x4277, lambda g: demo.append((g.mem[0xD018], g.mem[0xD019])), True)
fin = []
I.en_pc(g, 0xB2DA, lambda g: fin.append(1))
while not fin:
    g.un_cuadro()
# la primera vuelta de la partida se apunta antes de tocar el mando (hasta_pc la cuenta): se salta
j = jugado[1:]
n = min(len(j), len(demo))
print('vueltas jugadas', len(j), 'en la demo', len(demo), 'iguales las', n, 'primeras:', j[:n] == demo[:n])
print(jugado[:12]); print(demo[:12])
