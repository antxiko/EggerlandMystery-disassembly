# Las claves

El TYPE A empieza en la pantalla de la clave (`pantalla_clave`, 0xAC67): 34 iconos, y el 35 (BS) borra el último
(`icono_elegido`, 0xACFC). Cinco iconos hacen una clave.

[![](../imagenes/clave_x2.png)](../imagenes/clave.png)

Tras el quinto icono, la pantalla los compara con las 20 claves de la tabla de 0xB04A y guarda en `0xD866` la
ronda más alta a la que llega la clave; una clave mala deja la ronda 1. Luego arriba y abajo eligen la ronda de la
1 a esa, y un paso más allá sale "NG", que vuelve a meter iconos (`elige_ronda_clave`, 0xADA5).

[![](../imagenes/elige_ronda_x2.png)](../imagenes/elige_ronda.png)

## Las 20 claves

Cada una abre las rondas hasta la de la tabla: 6, 11, 16... 96 y, la última, 100 (no hay ninguna para la 101). Las
descodifica `tools/egg_formatos.py` (`claves`), y cada una metida icono a icono en la propia pantalla del cartucho
en nuestro emulador, con el cursor y el botón, da esa ronda en `0xD866` (`tests/test_formatos.py`).

| hasta la ronda | clave | | hasta la ronda | clave |
|---|---|---|---|---|
| 6 | [![](../imagenes/claves/clave_006_x2.png)](../imagenes/claves/clave_006.png) | | 56 | [![](../imagenes/claves/clave_056_x2.png)](../imagenes/claves/clave_056.png) |
| 11 | [![](../imagenes/claves/clave_011_x2.png)](../imagenes/claves/clave_011.png) | | 61 | [![](../imagenes/claves/clave_061_x2.png)](../imagenes/claves/clave_061.png) |
| 16 | [![](../imagenes/claves/clave_016_x2.png)](../imagenes/claves/clave_016.png) | | 66 | [![](../imagenes/claves/clave_066_x2.png)](../imagenes/claves/clave_066.png) |
| 21 | [![](../imagenes/claves/clave_021_x2.png)](../imagenes/claves/clave_021.png) | | 71 | [![](../imagenes/claves/clave_071_x2.png)](../imagenes/claves/clave_071.png) |
| 26 | [![](../imagenes/claves/clave_026_x2.png)](../imagenes/claves/clave_026.png) | | 76 | [![](../imagenes/claves/clave_076_x2.png)](../imagenes/claves/clave_076.png) |
| 31 | [![](../imagenes/claves/clave_031_x2.png)](../imagenes/claves/clave_031.png) | | 81 | [![](../imagenes/claves/clave_081_x2.png)](../imagenes/claves/clave_081.png) |
| 36 | [![](../imagenes/claves/clave_036_x2.png)](../imagenes/claves/clave_036.png) | | 86 | [![](../imagenes/claves/clave_086_x2.png)](../imagenes/claves/clave_086.png) |
| 41 | [![](../imagenes/claves/clave_041_x2.png)](../imagenes/claves/clave_041.png) | | 91 | [![](../imagenes/claves/clave_091_x2.png)](../imagenes/claves/clave_091.png) |
| 46 | [![](../imagenes/claves/clave_046_x2.png)](../imagenes/claves/clave_046.png) | | 96 | [![](../imagenes/claves/clave_096_x2.png)](../imagenes/claves/clave_096.png) |
| 51 | [![](../imagenes/claves/clave_051_x2.png)](../imagenes/claves/clave_051.png) | | 100 | [![](../imagenes/claves/clave_100_x2.png)](../imagenes/claves/clave_100.png) |

Los iconos están recortados de la pantalla de la clave que pinta el cartucho.

## Dónde las da el juego

Al acabar cada sala BONUS, la pantalla enseña la clave de la ronda que viene (`muestra_clave`, 0xAE35; los iconos,
`iconos_clave`, 0xAE66), y debajo SPECIAL WORD con un número y, a veces, un icono más:

[![](../imagenes/clave_tras_sala_x2.png)](../imagenes/clave_tras_sala.png)

## La palabra especial

Las rondas 101 a 105 están detrás de una segunda clave de **diez** iconos, en 0xB0AE:

[![](../imagenes/claves/palabra_especial_x2.png)](../imagenes/claves/palabra_especial.png)

Acabada la ronda 100 (tras su sala BONUS), el TYPE A la pide en la misma pantalla, con el título SPECIAL WORD
(0x6183). Bien metida, empieza la ronda 101 (así salen las imágenes de las rondas 101-105 de
[Las rondas](LAS-RONDAS.html)); mal, de vuelta al título (0x6188). Se pide una sola vez por partida (`0xC807`).

[![](../imagenes/palabra_especial_x2.png)](../imagenes/palabra_especial.png)

Los diez iconos los van dando las salas BONUS, de uno en uno: tras una sala, la pantalla enseña SPECIAL WORD n, con
n = (ronda - 2) / 10 + 1 (`numero_pieza`, 0xAECD), y el icono n de la palabra (`icono_especial`, 0xAEE2). Así, cada
icono lo enseñan dos salas: el primero, las de después de las rondas 5 y 10; el segundo, las de después de la 15 y
la 20, y así. Y solo se enseña **si no queda ningún enemigo en la sala** (`0xD268`, que pasa a `muestra_clave` en
`0xD867`): las salas que se acaban por tiempo enseñan el número y el hueco vacío.

En el TYPE B las salas BONUS no enseñan clave (0x46CF) y no hay palabra especial: tras la ronda 100 y su sala se
vuelve a la ronda 1 (0x6179). Las dos cosas, comprobadas en nuestro emulador (`tools/prueba_especial.py`): una
palabra mala vuelve al título, y el TYPE B empieza otra vez en la ronda 1.
