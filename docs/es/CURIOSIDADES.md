# Curiosidades

## La demostración es tu última partida

Mientras se juega, el cartucho apunta los mandos: cada byte lleva la dirección y el botón en la mitad alta y, en la
baja, cuántas vueltas duraron, hasta 15 (`graba_demo`, 0x447D, en 0xD2D6). Guarda también la ronda y el TYPE
(0x4259). Si se deja el título sin tocar, la demostración juega esa ronda con esos mandos. Antes de jugar ninguna
partida, juega la grabación de fábrica: 68 bytes de 0x4206, en la ronda 86.

Comprobado en nuestro emulador (`tools/prueba_demo_propia.py`): la ronda 1 jugada con unos cuantos movimientos, la última
vida perdida y el título sin tocar; la demostración que sigue es la ronda 1, y el protagonista pasa por las mismas
casillas, vuelta a vuelta, que en la partida.

## La música se acelera

En cuanto no queda ningún corazón (`0xD1F2` = 0) el motor de sonido le da a la música de la ronda un paso más en
cada cuadro (0xB799): desde ahí suena al doble de velocidad hasta que se acaba la ronda. Una pasada entera pasa de
1.896 cuadros a 949.

## Dos registros del PSG que nadie escribe

El motor manda los 14 registros del PSG desde una copia en RAM (0xDD7C), pero nada en el cartucho escribe nunca los
bytes de R6 (periodo del ruido) y R11 (periodo de la envolvente), 0xDD82 y 0xDD87: valen lo que tuviera la RAM al
encender el ordenador. En openMSX valen 0xFF, y con ese valor nuestro PSG coincide registro a registro con el de
openMSX.

## Sprites que se turnan

Hay dos tablas de atributos de sprites, en 0x1B00 y 0x1B80, y durante la partida la interrupción cambia de una a
otra en cada cuadro (`alterna_sprites`, 0x6C96). Cada sprite se escribe en las dos, pero en la segunda en otro
orden (la tabla de 0x6478): el MSX solo enseña cuatro sprites por línea, y los que no caben se turnan en vez de
desaparecer.

## La semilla es el registro R

Al empezar la partida, la semilla del azar sale del registro de refresco del Z80, R, y de su negativo (0x4123):
depende de cuánto tardó el jugador en pulsar el botón. De ella dependen los cuatro huevos del TYPE B y los enemigos
de las salas BONUS.

## Las rondas se empaquetan de dos maneras

Cada ronda se puede guardar por filas o por columnas (el bit 7 de su byte de longitud), y el editor prueba las dos
y se queda con la más corta (`empaqueta_mejor`, 0xA3CA). De las 105 rondas del cartucho, 47 van por columnas, y 3
de las 10 salas BONUS.

## Las rondas 1-5 viven en RAM

Al arrancar se copian 605 bytes de 0x6D88 a 0xD5F8 (0x404F), y el primer puntero de la tabla de rondas apunta ahí.
Las rondas 1-5 ocupan los 209 primeros bytes; el resto es sitio para las cinco rondas del editor, que pueden ocupar
más (605 = 5 x 121). Ese es el truco del editor: lo que empaqueta en 0xD5F8 es lo que juega el TYPE A.

## Los nombres del título

La pantalla de título da los créditos a F.NAKAMURA, I.OKUYAMA y H.SUGI.
