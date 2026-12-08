# El editor

CONSTRUCTION, la tercera opción del menú, es un editor de rondas (`editor`, 0x9875). Trabaja con cinco rondas a la
vez, y empieza con las rondas 1-5 del juego dentro (`editor_nuevo`, 0x996D). Se maneja con el teclado (CHGET, la
tabla de teclas de 0x98B0), no con la palanca.

[![](../imagenes/editor_x2.png)](../imagenes/editor.png)

A la izquierda, la ronda; a la derecha, el menú (FIELD, CAST, POWER, FILER, ROUND) y el panel de la opción elegida.
Hay dos cursores: el de la ronda y el del panel.

## Las teclas

| tecla | qué hace | código |
|---|---|---|
| cursores | mueven el cursor de la ronda (en el borde salta al otro lado) | `tecla_derecha` y las otras, 0x9B8D-0x9BC6 |
| SHIFT + cursores | mueven el cursor del panel | las mismas |
| espacio | pone la pieza del panel en la casilla de la ronda; el hueco vacío del panel borra | `tecla_espacio`, 0x9BD9 |
| SELECT (SHIFT + SELECT) | la opción siguiente (la anterior) | `tecla_select`, 0x9E89 |
| HOME (en FIELD) | tras ARE YOU SURE (Y/N), llena la ronda entera con la pieza de FIELD que hay bajo el cursor del panel y quita al protagonista y el cofre | `tecla_home`, 0x9E31 |
| ESC | acabar: las cinco rondas pasan a ser las rondas 1-5 del juego | `editor_esc`, 0x98C9 |

## Los paneles

FIELD (arriba) tiene las piezas del suelo: muros, agua y corrientes, flechas de un solo sentido, puentes, el cofre
y los anillos de vuelta. CAST tiene los personajes, los corazones y el bloque verde. POWER pone los tres poderes
de la ronda: cuál (puente, giro de flecha o bloque) y tras qué corazón; el número no puede pasar de los corazones
que hay en la ronda (`ajusta_marcas`, 0xA21C). FILER guarda y carga. ROUND elige cuál de las cinco rondas se edita
(teclas 1-5).

[![](../imagenes/editor_cast_x2.png)](../imagenes/editor_cast.png) [![](../imagenes/editor_power_x2.png)](../imagenes/editor_power.png) [![](../imagenes/editor_filer_x2.png)](../imagenes/editor_filer.png)

Los tres paneles tras pulsar SELECT, dibujados desde la ROM por `tools/pinta_pantallas.py` y cotejados con el
cartucho, con 0 píxeles distintos. Los dos cursores van en su primer color: en el juego rota cada cuadro
(`editor_parpadeo`, 0x999E).

## Los límites

Cada pieza se busca en una tabla de 28 entradas en 0xAAD7 (9 bytes cada una: el código en la ronda y sus cuatro
caracteres para cada una de las dos capas del mapa). Antes de poner un personaje, el editor cuenta los que ya hay
en la ronda (0x9CB8):

| pieza | cuántas |
|---|---|
| medusa, calavera, serpiente verde, anillo de vuelta | 10 de cada |
| bicho rojo que rueda | 5 |
| dragón rosa (sus cuatro sentidos juntos) | 10 |
| corazón con disparos | 49 (`pon_marca`, 0x9C7A) |

Hay un protagonista y un cofre: ponerlos otra vez los cambia de sitio. El cofre puede ir encima de un bloque verde
(código 0xF8, 0x9CA6), y encima de un bloque no se puede poner nada más.

## Jugar tus rondas

ESC mira primero que las cinco rondas tengan protagonista y cofre; si no, ERROR: NO PLAYER OR CHEST. Si los tienen,
las empaqueta en 0xD5F8 (`empaqueta_rondas`, 0xA37B), que es de donde lee el juego sus rondas 1-5, y vuelve al
título: el TYPE A juega entonces las rondas recién hechas. Cada ronda se empaqueta por filas y por columnas, y se
queda lo que ocupe menos (`empaqueta_mejor`, 0xA3CA).

Comprobado en nuestro emulador y en openMSX (`tools/omsx_editor.tcl`): un anillo de vuelta puesto en la segunda
casilla de la ronda 1 está en el editor, en 0xD5F8 y en la ronda 1 de la partida que sigue.

## Cinta y disco

FILER empaqueta las cinco rondas en 0xD5F8 y las guarda, hasta donde llegue lo empaquetado (`guarda_rondas`,
0xA36B), con un nombre de hasta seis letras. Con disquetera usa el disco, con ficheros acabados en .PZL, y FILES
los lista; sin ella, la cinta. En los dos casos el fichero es de BSAVE: en cinta el cartucho llama a las rutinas de
BSAVE y BLOAD del propio BASIC (`graba`, 0xA59F; `lee`, 0xA627), y en disco escribe él mismo la misma cabecera
(0xFE, inicio, fin, ejecución) por el BDOS (`graba_disco`, 0xA5CD).
