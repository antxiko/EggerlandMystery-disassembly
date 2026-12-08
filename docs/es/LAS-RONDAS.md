# Las rondas

Hay 105 rondas y 10 salas BONUS. Cada imagen es la pantalla al empezar la ronda, a tamaño real (256 x 192),
**dibujada desde la ROM**: `tools/pinta_ronda.py` lee los bytes de la ronda y monta la pantalla como lo hace el
propio código del juego (siguiente apartado), con los caracteres, colores y sprites del cartucho. Ningún emulador
las pinta.

Para comprobarlas, `tools/coteja_rondas.py` (`make coteja-rondas`) recorre la partida desde la ronda 1 en nuestro
emulador: en cada ronda se marca "ronda superada" (`0xD25B`) y el cartucho pasa solo a la siguiente, a la sala
BONUS tras cada quinta y a la pantalla de la clave tras cada sala; la palabra especial se mete para llegar a la
ronda 101. En el primer cuadro de cada ronda se comparan su tabla de nombres (32 x 24) y la imagen de 256 x 192
con las nuestras: **las 105 rondas y las 10 salas salen iguales, ni un carácter ni un píxel de diferencia**.

## Cómo se guarda una ronda

De 0x6D88 a 0x8B97, una detrás de otra: tres bytes para los tres poderes (el tipo en los bits 6-7, el
número de corazón en los 0-5), la casilla del jugador y la del cofre (columna en el nibble alto, fila en
el bajo), un byte de longitud (bit 7: las casillas van por columnas en vez de por filas) y parejas pieza | cuenta - 1
en un byte (bits 3-7 la pieza, bits 0-2 cuántas más), 121 casillas en total. La tabla de 0x6D56 tiene
un puntero cada cinco rondas; el primero es 0xD5F8, la copia en RAM de las rondas 1-5, y por eso el editor puede
cambiarlas (ver [El editor](EL-EDITOR.html)).

## Cómo se dibuja una ronda

Los mismos pasos que el cartucho, en `tools/pinta_ronda.py`:

1. **El marco** (0x699C): el borde de ladrillo, la columna del marcador y sus textos (TOP, 1UP, POWER, ROUND, o
   TIME en las salas BONUS).
2. **Dos capas** (0x99E0): cada uno de los 121 códigos de casilla se busca en la tabla de piezas de 0xAAD7 (28
   entradas de 9 bytes: el código, cuatro caracteres para la capa del suelo y cuatro para la de encima). Las
   casillas del jugador y del cofre toman la entrada vacía; un cofre sobre un bloque toma el bloque.
3. **La sala** (0x6716): primero el cofre, y luego las dos capas casilla a casilla: puentes y flechas del suelo;
   bloques, corazones (el 0xEC es el corazón que da disparos), agua (la que corre se pinta como agua quieta),
   serpientes, calaveras, medusas y dragones de la de encima. Los rodadores no se pintan en la sala: son sprites.
   Cada pieza son cuatro caracteres, con las formas especiales de 0x65E6 (agua, el ladrillo 0x70, los
   dragones 0xB0, 0xB2, 0xBA...).
4. **La primera vuelta del bucle** (0x4277): en la sala BONUS los dragones despiertan ya, porque no hay cofre que
   abrir (0x54D4); la medusa que está en la fila o la columna del jugador abre los ojos (0x4BDC).
5. **El marcador**: los tres poderes de la ronda con su número (0x47FD), la ronda (0x5DAB) y los disparos
   (0x5D8D).
6. **Los sprites**: el jugador (0x98 en blanco y 0x80 en azul, 0x43F5) y cada rodador mirando abajo (tabla
   0x650B, 0x5A65). El cartucho escribe dos tablas de sprites y las alterna cada cuadro (con más de cuatro sprites
   en una línea, parpadean); la imagen usa la de 0x1B80.

## Rondas 1-105

A las rondas 101 a 105 solo se llega con la palabra especial (ver [Las claves](LAS-CLAVES.html)).

**Rondas 1-5**

[![](../imagenes/rondas/ronda_001.png)](../imagenes/rondas/ronda_001.png) [![](../imagenes/rondas/ronda_002.png)](../imagenes/rondas/ronda_002.png) [![](../imagenes/rondas/ronda_003.png)](../imagenes/rondas/ronda_003.png) [![](../imagenes/rondas/ronda_004.png)](../imagenes/rondas/ronda_004.png) [![](../imagenes/rondas/ronda_005.png)](../imagenes/rondas/ronda_005.png)

**Rondas 6-10**

[![](../imagenes/rondas/ronda_006.png)](../imagenes/rondas/ronda_006.png) [![](../imagenes/rondas/ronda_007.png)](../imagenes/rondas/ronda_007.png) [![](../imagenes/rondas/ronda_008.png)](../imagenes/rondas/ronda_008.png) [![](../imagenes/rondas/ronda_009.png)](../imagenes/rondas/ronda_009.png) [![](../imagenes/rondas/ronda_010.png)](../imagenes/rondas/ronda_010.png)

**Rondas 11-15**

[![](../imagenes/rondas/ronda_011.png)](../imagenes/rondas/ronda_011.png) [![](../imagenes/rondas/ronda_012.png)](../imagenes/rondas/ronda_012.png) [![](../imagenes/rondas/ronda_013.png)](../imagenes/rondas/ronda_013.png) [![](../imagenes/rondas/ronda_014.png)](../imagenes/rondas/ronda_014.png) [![](../imagenes/rondas/ronda_015.png)](../imagenes/rondas/ronda_015.png)

**Rondas 16-20**

[![](../imagenes/rondas/ronda_016.png)](../imagenes/rondas/ronda_016.png) [![](../imagenes/rondas/ronda_017.png)](../imagenes/rondas/ronda_017.png) [![](../imagenes/rondas/ronda_018.png)](../imagenes/rondas/ronda_018.png) [![](../imagenes/rondas/ronda_019.png)](../imagenes/rondas/ronda_019.png) [![](../imagenes/rondas/ronda_020.png)](../imagenes/rondas/ronda_020.png)

**Rondas 21-25**

[![](../imagenes/rondas/ronda_021.png)](../imagenes/rondas/ronda_021.png) [![](../imagenes/rondas/ronda_022.png)](../imagenes/rondas/ronda_022.png) [![](../imagenes/rondas/ronda_023.png)](../imagenes/rondas/ronda_023.png) [![](../imagenes/rondas/ronda_024.png)](../imagenes/rondas/ronda_024.png) [![](../imagenes/rondas/ronda_025.png)](../imagenes/rondas/ronda_025.png)

**Rondas 26-30**

[![](../imagenes/rondas/ronda_026.png)](../imagenes/rondas/ronda_026.png) [![](../imagenes/rondas/ronda_027.png)](../imagenes/rondas/ronda_027.png) [![](../imagenes/rondas/ronda_028.png)](../imagenes/rondas/ronda_028.png) [![](../imagenes/rondas/ronda_029.png)](../imagenes/rondas/ronda_029.png) [![](../imagenes/rondas/ronda_030.png)](../imagenes/rondas/ronda_030.png)

**Rondas 31-35**

[![](../imagenes/rondas/ronda_031.png)](../imagenes/rondas/ronda_031.png) [![](../imagenes/rondas/ronda_032.png)](../imagenes/rondas/ronda_032.png) [![](../imagenes/rondas/ronda_033.png)](../imagenes/rondas/ronda_033.png) [![](../imagenes/rondas/ronda_034.png)](../imagenes/rondas/ronda_034.png) [![](../imagenes/rondas/ronda_035.png)](../imagenes/rondas/ronda_035.png)

**Rondas 36-40**

[![](../imagenes/rondas/ronda_036.png)](../imagenes/rondas/ronda_036.png) [![](../imagenes/rondas/ronda_037.png)](../imagenes/rondas/ronda_037.png) [![](../imagenes/rondas/ronda_038.png)](../imagenes/rondas/ronda_038.png) [![](../imagenes/rondas/ronda_039.png)](../imagenes/rondas/ronda_039.png) [![](../imagenes/rondas/ronda_040.png)](../imagenes/rondas/ronda_040.png)

**Rondas 41-45**

[![](../imagenes/rondas/ronda_041.png)](../imagenes/rondas/ronda_041.png) [![](../imagenes/rondas/ronda_042.png)](../imagenes/rondas/ronda_042.png) [![](../imagenes/rondas/ronda_043.png)](../imagenes/rondas/ronda_043.png) [![](../imagenes/rondas/ronda_044.png)](../imagenes/rondas/ronda_044.png) [![](../imagenes/rondas/ronda_045.png)](../imagenes/rondas/ronda_045.png)

**Rondas 46-50**

[![](../imagenes/rondas/ronda_046.png)](../imagenes/rondas/ronda_046.png) [![](../imagenes/rondas/ronda_047.png)](../imagenes/rondas/ronda_047.png) [![](../imagenes/rondas/ronda_048.png)](../imagenes/rondas/ronda_048.png) [![](../imagenes/rondas/ronda_049.png)](../imagenes/rondas/ronda_049.png) [![](../imagenes/rondas/ronda_050.png)](../imagenes/rondas/ronda_050.png)

**Rondas 51-55**

[![](../imagenes/rondas/ronda_051.png)](../imagenes/rondas/ronda_051.png) [![](../imagenes/rondas/ronda_052.png)](../imagenes/rondas/ronda_052.png) [![](../imagenes/rondas/ronda_053.png)](../imagenes/rondas/ronda_053.png) [![](../imagenes/rondas/ronda_054.png)](../imagenes/rondas/ronda_054.png) [![](../imagenes/rondas/ronda_055.png)](../imagenes/rondas/ronda_055.png)

**Rondas 56-60**

[![](../imagenes/rondas/ronda_056.png)](../imagenes/rondas/ronda_056.png) [![](../imagenes/rondas/ronda_057.png)](../imagenes/rondas/ronda_057.png) [![](../imagenes/rondas/ronda_058.png)](../imagenes/rondas/ronda_058.png) [![](../imagenes/rondas/ronda_059.png)](../imagenes/rondas/ronda_059.png) [![](../imagenes/rondas/ronda_060.png)](../imagenes/rondas/ronda_060.png)

**Rondas 61-65**

[![](../imagenes/rondas/ronda_061.png)](../imagenes/rondas/ronda_061.png) [![](../imagenes/rondas/ronda_062.png)](../imagenes/rondas/ronda_062.png) [![](../imagenes/rondas/ronda_063.png)](../imagenes/rondas/ronda_063.png) [![](../imagenes/rondas/ronda_064.png)](../imagenes/rondas/ronda_064.png) [![](../imagenes/rondas/ronda_065.png)](../imagenes/rondas/ronda_065.png)

**Rondas 66-70**

[![](../imagenes/rondas/ronda_066.png)](../imagenes/rondas/ronda_066.png) [![](../imagenes/rondas/ronda_067.png)](../imagenes/rondas/ronda_067.png) [![](../imagenes/rondas/ronda_068.png)](../imagenes/rondas/ronda_068.png) [![](../imagenes/rondas/ronda_069.png)](../imagenes/rondas/ronda_069.png) [![](../imagenes/rondas/ronda_070.png)](../imagenes/rondas/ronda_070.png)

**Rondas 71-75**

[![](../imagenes/rondas/ronda_071.png)](../imagenes/rondas/ronda_071.png) [![](../imagenes/rondas/ronda_072.png)](../imagenes/rondas/ronda_072.png) [![](../imagenes/rondas/ronda_073.png)](../imagenes/rondas/ronda_073.png) [![](../imagenes/rondas/ronda_074.png)](../imagenes/rondas/ronda_074.png) [![](../imagenes/rondas/ronda_075.png)](../imagenes/rondas/ronda_075.png)

**Rondas 76-80**

[![](../imagenes/rondas/ronda_076.png)](../imagenes/rondas/ronda_076.png) [![](../imagenes/rondas/ronda_077.png)](../imagenes/rondas/ronda_077.png) [![](../imagenes/rondas/ronda_078.png)](../imagenes/rondas/ronda_078.png) [![](../imagenes/rondas/ronda_079.png)](../imagenes/rondas/ronda_079.png) [![](../imagenes/rondas/ronda_080.png)](../imagenes/rondas/ronda_080.png)

**Rondas 81-85**

[![](../imagenes/rondas/ronda_081.png)](../imagenes/rondas/ronda_081.png) [![](../imagenes/rondas/ronda_082.png)](../imagenes/rondas/ronda_082.png) [![](../imagenes/rondas/ronda_083.png)](../imagenes/rondas/ronda_083.png) [![](../imagenes/rondas/ronda_084.png)](../imagenes/rondas/ronda_084.png) [![](../imagenes/rondas/ronda_085.png)](../imagenes/rondas/ronda_085.png)

**Rondas 86-90**

[![](../imagenes/rondas/ronda_086.png)](../imagenes/rondas/ronda_086.png) [![](../imagenes/rondas/ronda_087.png)](../imagenes/rondas/ronda_087.png) [![](../imagenes/rondas/ronda_088.png)](../imagenes/rondas/ronda_088.png) [![](../imagenes/rondas/ronda_089.png)](../imagenes/rondas/ronda_089.png) [![](../imagenes/rondas/ronda_090.png)](../imagenes/rondas/ronda_090.png)

**Rondas 91-95**

[![](../imagenes/rondas/ronda_091.png)](../imagenes/rondas/ronda_091.png) [![](../imagenes/rondas/ronda_092.png)](../imagenes/rondas/ronda_092.png) [![](../imagenes/rondas/ronda_093.png)](../imagenes/rondas/ronda_093.png) [![](../imagenes/rondas/ronda_094.png)](../imagenes/rondas/ronda_094.png) [![](../imagenes/rondas/ronda_095.png)](../imagenes/rondas/ronda_095.png)

**Rondas 96-100**

[![](../imagenes/rondas/ronda_096.png)](../imagenes/rondas/ronda_096.png) [![](../imagenes/rondas/ronda_097.png)](../imagenes/rondas/ronda_097.png) [![](../imagenes/rondas/ronda_098.png)](../imagenes/rondas/ronda_098.png) [![](../imagenes/rondas/ronda_099.png)](../imagenes/rondas/ronda_099.png) [![](../imagenes/rondas/ronda_100.png)](../imagenes/rondas/ronda_100.png)

**Rondas 101-105**

[![](../imagenes/rondas/ronda_101.png)](../imagenes/rondas/ronda_101.png) [![](../imagenes/rondas/ronda_102.png)](../imagenes/rondas/ronda_102.png) [![](../imagenes/rondas/ronda_103.png)](../imagenes/rondas/ronda_103.png) [![](../imagenes/rondas/ronda_104.png)](../imagenes/rondas/ronda_104.png) [![](../imagenes/rondas/ronda_105.png)](../imagenes/rondas/ronda_105.png)


## Las salas BONUS

Tras la ronda 5n viene la sala BONUS n (`0xC81C`). La tabla de 0x6D80 solo tiene cuatro punteros, para las salas
1-5, 6-10, 11-15 y 16-20, y el tercero y el cuarto apuntan a las mismas salas que los dos primeros: hay 10 salas
distintas y las 11-20 repiten las 1-10.

**Salas 1-5**

[![](../imagenes/rondas/sala_bonus_01.png)](../imagenes/rondas/sala_bonus_01.png) [![](../imagenes/rondas/sala_bonus_02.png)](../imagenes/rondas/sala_bonus_02.png) [![](../imagenes/rondas/sala_bonus_03.png)](../imagenes/rondas/sala_bonus_03.png) [![](../imagenes/rondas/sala_bonus_04.png)](../imagenes/rondas/sala_bonus_04.png) [![](../imagenes/rondas/sala_bonus_05.png)](../imagenes/rondas/sala_bonus_05.png)

**Salas 6-10**

[![](../imagenes/rondas/sala_bonus_06.png)](../imagenes/rondas/sala_bonus_06.png) [![](../imagenes/rondas/sala_bonus_07.png)](../imagenes/rondas/sala_bonus_07.png) [![](../imagenes/rondas/sala_bonus_08.png)](../imagenes/rondas/sala_bonus_08.png) [![](../imagenes/rondas/sala_bonus_09.png)](../imagenes/rondas/sala_bonus_09.png) [![](../imagenes/rondas/sala_bonus_10.png)](../imagenes/rondas/sala_bonus_10.png)

