# La música

Seis músicas, tocadas por el propio motor de sonido del cartucho en nuestro emulador y pasadas a MP3 con un
AY-3-8910 escrito en Python (`tools/musica.py`). Los efectos de sonido no están.

| | música | cuándo | duración | |
|---|---|---|---|---|
| 0x08 | Inicio | el botón en el título, antes de la partida | 5,5 s | <audio controls preload="none" src="../audio/01_inicio.mp3"></audio> |
| 0x01 | Ronda | desde el primer paso del protagonista, una y otra vez (0x4340) | 31,6 s, y luego desde los 5,6 s | <audio controls preload="none" src="../audio/02_ronda.mp3"></audio> |
| 0x06 | Ronda superada | al pisar el cofre abierto (`ronda_superada`, 0x4681) | 1,2 s | <audio controls preload="none" src="../audio/03_ronda_superada.mp3"></audio> |
| 0x07 | Muerte | `muere`, 0x6094 | 1,8 s | <audio controls preload="none" src="../audio/04_muerte.mp3"></audio> |
| 0x0B | Game over | con la cuenta atrás desde 10 (`pantalla_fin`, 0xAF03) | 4,1 s | <audio controls preload="none" src="../audio/05_game_over.mp3"></audio> |
| 0x12 | Sala BONUS | al entrar en ella (0x471C) | 2,2 s | <audio controls preload="none" src="../audio/06_sala_bonus.mp3"></audio> |

La música de la ronda dura 1.896 cuadros y luego vuelve al cuadro 336; el MP3 es una pasada entera.

## Cómo se coteja

Las seis músicas se tocaron en openMSX con el propio cartucho (`tools/omsx_psg.tcl`: la pantalla del editor, y
`toca` llamada con cada número) y los 14 registros del PSG escritos cuadro a cuadro se compararon con los nuestros
(`tools/coteja_psg.py`): ningún registro distinto en 4.100 vueltas del motor, con corazones por coger y sin ellos.

## El motor

`toca` (0xB6A9) pide el sonido A; la interrupción (0x6C78) llama a `sonido_cuadro` (0xB765) una vez por cuadro. Hay
22 sonidos (las direcciones en 0xB723), cada uno con su prioridad (0xB74F): 0x28 marca la música. La música y los
efectos llevan estados aparte (0xDD76 y 0xDD4F), y lo que llega al PSG es una copia de sus registros en RAM
(0xDD7C). Las 64 notas tienen sus periodos de tono en 0xB8FB y las partituras están en 0xB97B-0xBF9E.

**Más deprisa sin corazones**: al coger el último corazón (`0xD1F2` = 0) la música de la ronda dobla su velocidad
(0xB799) y una pasada entera dura 949 cuadros en vez de 1.896; el mismo cotejo con openMSX sale igual también así.
