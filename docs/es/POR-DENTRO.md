# Por dentro

## Rehacer la ROM

Hace falta el volcado del cartucho como `eggerland.rom` en la raíz (32.768 bytes, sha1
e49f66e8ba45d0647c93a57bbc1fb7aba4665a6e), Python 3, pasmo y make:

    make            # trazado, listado, verify (byte a byte), sanity y tests
    make notas      # rehace src/eggerland.notes: src/eggerland.mano mas lo que pone tools/anota.py

El listado comentado es `src/eggerland.asm`. `make verify` lo ensambla y compara el resultado con el volcado: tienen
que salir los mismos 32.768 bytes. `make sanity` comprueba que no queda ni un byte del cartucho sin explicar: 17.215
de código trazado y 15.553 de datos identificados. 1.087 rutinas, 8.602 instrucciones y 3.482 comentarios (40,5 %).

Las notas escritas a mano están en `src/eggerland.mano` (nombres, explicaciones y zonas de datos); `tools/anota.py`
añade en cada instrucción lo que ya está identificado: la variable de RAM que toca, lo que hace la rutina llamada y
los parámetros de las llamadas a la BIOS.

## La máquina

Un cartucho de 32 KB sin mapper en 0x4000-0xBFFF. El INIT (0x4010) no se queda con el ordenador: pone en H.STKE un
salto a 0x4037 y vuelve, así que el MSX acaba de arrancar (y una disquetera queda lista, para los ficheros del
editor) antes de que empiece el juego. En 0x4037 el cartucho se abre también en la página 2, guarda el H.TIMI que
había y pone el suyo.

SCREEN 2 con sprites de 16x16 (el bit 1 de 0xF3E0 puesto antes de INIGRP, 0x4062): patrones en 0, nombres en
0x1800, colores en 0x2000, dibujos de sprites en 0x3800 y dos tablas de atributos, 0x1B00 y 0x1B80, que se turnan
cada cuadro (ver [Curiosidades](CURIOSIDADES.html)).

## La interrupción y el bucle

H.TIMI apunta a 0x6C78: marca el cuadro, cuenta en 0xD219 y 0xD21A, cambia la tabla de sprites, mueve el motor de
sonido y acaba en el H.TIMI que había antes.

La ronda corre en `bucle_de_juego` (0x4277): dos medias vueltas, y cada una espera a que pasen seis interrupciones
(`espera_media_vuelta`, 0x43C5), así que una vuelta son 12 cuadros. La primera mitad lee el mando, mira los choques
y mueve al protagonista y a todos los enemigos; la segunda vuelve a mover el disparo, el bloque o el huevo
empujados, los bichos que van rodando y los fuegos, y acaba el paso del protagonista si se quedó entre dos
casillas. El mando de la demostración y la grabación del del jugador pasan por la misma rutina de espera.

## El mapa

Una casilla son 2 x 2 caracteres, y la ronda son 11 x 11 casillas dentro de un marco de ladrillo. Las posiciones
se guardan en unidades de 4 píxeles (`xy_de_hl`, 0x657A: Y = fila x 4 - 1, X = columna x 4), así que una casilla
son cuatro pasos y media casilla, dos. Hay tres mapas en RAM:

| dirección | qué |
|---|---|
| 0xC81E | la tabla de nombres tal como está en pantalla (lo que se ve ahora) |
| 0xCB1E | la capa de debajo: lo que queda cuando algo se va de una casilla |
| 0xCE1E | 22 x 22 medias casillas: el sentido de las corrientes y los sentidos guardados para los enemigos |

Cada pieza de la tabla del editor (0xAAD7) dice qué caracteres pone en cada una de las dos capas, y así un cofre
puede ir encima de un bloque.

## Los enemigos

Cinco grupos, cada uno con su cuenta y su tabla: serpientes (0xD025), calaveras (0xD044), dragones (0xD063),
medusas (0xD082) y bichos que ruedan (0xD0A1, 8 bytes cada uno). Cada enemigo tiene un estado (0xD113 en adelante):
0 en juego y los demás para el huevo y lo que pasa con él (romperse, volar, hundirse, flotar), con un reloj que lo
pasa al siguiente (`reloj_grupo`, 0x4E72). Los puntos de vuelta de la ronda (0xD1CA) son por donde vuelven.

## Los gráficos

Los 256 caracteres van empaquetados con un compresor propio de HAL (`descomprime_patrones`, 0x6CB8): un byte de
máscara y uno de marca, y órdenes para repetir un byte o copiar un carácter ya hecho, tal cual o en espejo. Los
colores, el título y las pantallas de la clave y del game over usan un RLE también con máscara y marca (0x6D1A). Los
56 dibujos de sprites y los 16 caracteres 0xF0-0xFF pasan por el primero.

## La RAM

| dirección | qué |
|---|---|
| 0xC000 | la ronda que se desempaqueta (y las cinco del editor) |
| 0xC802-0xC81D | la partida: el H.TIMI viejo, récords, vidas, puntos, jugadores, demostración, menú, ronda, sala BONUS, tiempo |
| 0xD003-0xD01E | la cuenta de cuadros, el mando, y la posición, el sentido y el sprite del protagonista |
| 0xD025-0xD0D6 | los cinco grupos de enemigos, el rayo de la medusa y el disparo |
| 0xD0D7 | los fuegos de los dragones, 6 bytes cada uno |
| 0xD1C7-0xD268 | el cofre, los puntos de vuelta, corazones, poderes, huevos, relojes y cuentas de la ronda |
| 0xD2D2 | la demostración: puntero, ronda, TYPE y, desde 0xD2D6, el mando grabado |
| 0xD5F6 | la semilla del azar |
| 0xD5F8 | las rondas 1-5 (605 bytes): la copia de la ROM o las del editor |
| 0xD855-0xD875 | la pantalla de la clave |
| 0xD87B | el editor: poderes, protagonistas y cofres de sus rondas, cursores, y sus dos capas en 0xD97D y 0xDB61 |
| 0xDD4F-0xDDAB | el motor de sonido: el efecto, la música y la copia de los registros del PSG |

## Las herramientas

| herramienta | qué hace |
|---|---|
| `tools/egg_run.py` | el cartucho ejecutado entero, cuadro a cuadro: el Z80 de `tools/z80run.py` con la BIOS de `tools/bios.py` |
| `tools/guion.py` | del título a una partida, siguiendo los bucles de espera del propio programa |
| `tools/egg_formatos.py` | los decodificadores: gráficos, rondas, claves y palabra especial |
| `tools/imagenes.py` | todas las imágenes y GIF de esta web |
| `tools/pinta_ronda.py` | las rondas dibujadas desde la ROM, con los pasos del propio juego (sin emulador) |
| `tools/coteja_rondas.py`, `tests/test_rondas.py` | esas rondas contra el cartucho ejecutado: tabla de nombres y píxeles |
| `tools/musica.py`, `tools/motor_musica.py` | la música, tocada por el motor del cartucho, y el MP3 |
| `tools/pinta_pantallas.py` | las otras once pantallas (título, menú, claves, GAME OVER, editor) dibujadas desde la ROM |
| `tools/coteja_pantallas_rom.py`, `tests/test_pantallas.py` | esas pantallas contra el cartucho ejecutado: VRAM y píxeles |
| `tools/coteja_pantallas.py`, `tools/omsx_pantallas.tcl` | las mismas pantallas contra la VRAM de openMSX |
| `tools/motor_demo.py` | la demostración jugada por las rutinas del juego pasadas a Python (sin emulador) |
| `tools/coteja_demo_rom.py`, `tests/test_demo.py` | esa demostración contra el cartucho ejecutado: RAM, VRAM, VDP y cada cuadro |
| `tools/sprites_rom.py`, `tests/test_sprites_rom.py` | las parejas y colores de sprite de los personajes leídos del código, contra los medidos |
| `tools/coteja_demo.py`, `tools/omsx_demo.tcl` | la demostración contra openMSX, vuelta a vuelta |
| `tools/coteja_psg.py`, `tools/omsx_psg.tcl` | la música contra el PSG de openMSX |
| `tests/test_formatos.py` | cada decodificador contra lo que deja el cartucho ejecutado en la VRAM y la RAM |
| `tests/test_listado.py` | el listado: cabecera, ganchos, tablas, textos, densidad |
