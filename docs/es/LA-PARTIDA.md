# La partida

Cada ronda es una sala cerrada de 11 x 11 casillas. El protagonista tiene que coger todos los corazones (las
baldosas amarillas con un rombo rosa); al coger el último se abre el cofre (`abre_cofre`, 0x61D7), y pisar el cofre
abierto supera la ronda (`coge_premio`, 0x4724). Por medio, los enemigos: unos solo estorban, otros matan al
tocarlos, miran a lo largo de su fila o persiguen.

[![](../imagenes/titulo_x2.png)](../imagenes/titulo.png)

La pantalla de título. Como todas las imágenes de esta web, la dibuja nuestro propio código desde la ROM
(`tools/pinta_pantallas.py`, que sigue `graficos_titulo`, 0xB38E, y `pantalla_titulo`, 0xB3CA: sus caracteres,
la pantalla RLE y el texto), no es una captura; el cartucho en nuestro emulador y openMSX solo sirven para
cotejarla, con 0 píxeles distintos (`make coteja-pantallas-rom`). Las imágenes pequeñas se enseñan al doble y
enlazan a la de tamaño real.

## El menú

[![](../imagenes/menu_x2.png)](../imagenes/menu.png)

1PLAYER o 2PLAYER (los dos se turnan, `0xC80E`), y tres modos en `0xC81A`:

- **TYPE A**: las 105 rondas en orden. Empieza en la pantalla de la clave (ver [Las claves](LAS-CLAVES.html)): sin
  clave, la ronda 1.
- **TYPE B**: las mismas rondas contra el reloj. El tiempo empieza en 150 (`0x41CA`) y corre desde el primer paso;
  al llegar a 0 el protagonista muere (`reloj_tipo_b`, 0x44F0). Cuatro huevos se esconden en casillas libres al
  azar (`siembra_huevos`, 0x45D4) y cada uno que se coge sube el premio de la ronda.
- **CONSTRUCTION**: el editor de rondas (ver [El editor](EL-EDITOR.html)).

## Los mandos

| tecla | qué hace | dónde se lee |
|---|---|---|
| cursores o palanca | andar, empujar | `mueve_jugador`, 0x5EE3 |
| espacio o botón | disparar; con un poder guardado, usarlo en su lugar | `boton_jugador`, 0x5074; `usa_poder`, 0x48C6 |
| STOP | rendirse: el protagonista muere (para una sala sin salida) | `tecla_stop`, 0x55F8 |
| CTRL al morir | acaba la partida, como en la demostración | `fin_de_vida`, 0x612F |

## Las piezas

Los paneles del editor enseñan todas las piezas con las que están hechas las rondas. FIELD tiene las del suelo y
CAST los personajes:

[![](../imagenes/editor_x2.png)](../imagenes/editor.png)

[![](../imagenes/editor_cast_x2.png)](../imagenes/editor_cast.png)

- **Muros** (ladrillo) y **bloques verdes**: los bloques se empujan una casilla si la de detrás está libre
  (`empuja_bloque`, 0x5F63).
- **Corazones**: la baldosa del rombo rosa. La del rombo azul da además **dos disparos** (`coge_corazon`, 0x5F38).
- **Agua**: no se pasa, salvo montado en un huevo que flote. El agua con flecha es una corriente que arrastra el
  huevo (`sitio_agua`, 0x693C).
- **Flechas de un solo sentido**: solo se cruzan en el sentido al que apuntan (`flecha_abajo` y las otras,
  0x63AF-0x63E2).
- **El cofre**: cerrado hasta el último corazón, y luego abierto.
- **Puentes** sobre el agua.

## Disparos y huevos

Un disparo convierte a un enemigo en **huevo** durante un rato (`a_huevo`, 0x5234); un segundo disparo manda el
huevo volando fuera de la pantalla con la música 0x13 (`huevo_vuela`, 0x5273). Si no pasa nada más, el enemigo
rompe el huevo y sale (`sale_del_huevo`, 0x4C4D). El huevo se puede empujar (`empuja_huevo`, 0x5F6D); empujado al
agua, el enemigo se pierde y da puntos (`se_hunde`, 0x4F54) y el huevo flota como una balsa a la que el
protagonista puede subirse para cruzar (`huevo_al_agua`, 0x5FD0), arrastrada por las corrientes. El enemigo
quitado de en medio vuelve más tarde por uno de los puntos de vuelta de la ronda, los anillos negros
(`busca_salida`, 0x4FC4).

## Los enemigos

| enemigo | qué hace | código |
|---|---|---|
| serpiente verde | quieta, gira la cabeza; solo estorba | `serpientes_miran`, 0x5D1C |
| calavera | dormida hasta el último corazón; entonces las calaveras despiertan y persiguen | `calaveras_despiertan`, 0x5CC0 |
| medusa | no se mueve nunca: si el protagonista está en su fila o su columna sin nada en medio, le lanza un rayo que no se puede esquivar | `mirada_medusa`, 0x5524 |
| dragón rosa | despierta con el último corazón y entonces escupe fuego a lo largo de su fila o su columna | `despiertan_dragones`, 0x54D4; `dragones_miran`, 0x536B |
| bicho rojo que rueda | anda hacia el protagonista; cuando lo tiene en su fila, rueda hacia él | `rodadores_andan`, 0x5A65; `rodadores_ven`, 0x5961 |

Todos matan al tocarlos mientras no son huevo (`choques`, 0x5625).

## Los poderes

El panel de la derecha enseña hasta tres **poderes** (POWER). Cada ronda dice qué poder se da tras qué corazón
(`mira_marca`, 0x5700): cuando la cuenta de corazones llega a ese número, el poder se guarda. Con un poder
guardado, el botón lo usa en vez de disparar (`usa_poder`, 0x48C6):

- un **puente** sobre las cuatro casillas de agua de delante,
- **girar** una flecha de un solo sentido,
- un **bloque verde** en la casilla libre de delante.

## Vidas y puntos

Cinco vidas (`empieza_partida`, 0x40ED). En el TYPE A cada ronda superada da **una vida más** (hasta 20,
`vida_extra`, 0x44DF) y tantos puntos como vidas. Cada enemigo hundido en el agua puntúa según su clase
(`cuenta_hundido`, 0x4CC1). Sin vidas, GAME OVER con una cuenta atrás desde 10: con el botón se sigue
(`pantalla_fin`, 0xAF03).

[![](../imagenes/game_over_x2.png)](../imagenes/game_over.png)

## Las salas BONUS

Tras las rondas 5, 10, 15... viene una sala BONUS (`0xC81C`): un disparo, un tiempo de 35, y enemigos que no matan
y se mueven al azar (`sentidos_azar`, 0x5921). Quitarlos a todos de en medio da 50 puntos y una vida (0x47A7);
cuando se acaba el tiempo, la sala se acaba sin más, sin perder vida (0x60A3). Después, la pantalla enseña la
clave de la ronda siguiente. Ver [Las rondas](LAS-RONDAS.html) y [Las claves](LAS-CLAVES.html).

## La demostración

Si se deja el título sin tocar, el cartucho juega una demostración: la ronda en la que se jugó la última partida,
con los mandos que usó el jugador (ver [Curiosidades](CURIOSIDADES.html)). Antes de ninguna partida, la de
fábrica: la ronda 86, con 68 bytes de 0x4206.

[![](../imagenes/demo.gif)](../imagenes/demo.gif)

La demostración de fábrica, jugada por nuestro propio código: las rutinas del juego por las que pasa la
demostración (montar la sala, el protagonista, los huevos, los enemigos, los disparos, el fuego, el marcador, el
final de la ronda) pasadas a Python, un cuadro por interrupción (`tools/motor_demo.py`). Lo único que toma de fuera de
la ROM es el registro R del Z80, que el juego lee para sus números al azar (la semilla en 0x4123 y el giro de las
serpientes en 0x5D1C): depende de la velocidad de la CPU, así que se mide en el cartucho ejecutado
(`tools/demo_registro_r.json`). Cotejada con el cartucho en nuestro emulador (`make coteja-demo-rom`): la RAM del
juego, la VRAM entera y los registros del VDP son iguales en los 627 puntos en que el programa se pone a esperar, y
de los 3.867 cuadros solo difieren 280: aquellos en que el cartucho aún está pintando la primera media vuelta, que
nuestro código enseña ya acabada. En openMSX el protagonista pasa por las mismas casillas en cada una de sus 310
vueltas del bucle de juego (`tools/coteja_demo.py`).
