# Los dibujos

Todo lo que se mueve es un sprite de 16x16, y casi todos los personajes son dos en el mismo sitio, cada uno de su
color: un cuerpo y sus detalles encima. En el MSX el sprite de número más bajo se pinta encima, y `sprite_doble`
(0x6426) pone el primero de la pareja (dibujo y color) en el sprite A y el segundo en el A+1. Aquí están montados
como los enseña el VDP, con las parejas y los colores que pone cada rutina: leídos del código
(`tools/sprites_rom.py`), de las tablas de animación (la del protagonista en 0x64FB, la del bicho rojo en 0x650B, la
de la calavera en 0x5C7F, la del fuego en 0x54D0, las vueltas al morir en 0x6120) y de las instrucciones que cargan
cada dibujo y cada color. Nuestro emulador solo coteja: cada pareja que pidió el cartucho con `sprite_doble` y
`pon_sprite` (0x643A) enganchadas, durante la demostración, el editor y la cadena de rondas 1-89 jugadas al azar
(`tools/sprites_vistos.py`), sale del código (`tests/test_sprites_rom.py`).

## Los personajes

### La calavera

[![](../imagenes/personajes/calavera_x3.png)](../imagenes/personajes/calavera.png)

00 (blanco) con el 08 (rojo) encima.

### El bicho rojo

[![](../imagenes/personajes/rodador_x3.png)](../imagenes/personajes/rodador.png)

Andando en los cuatro sentidos (cuerpo rojo, cara blanca), y luego rodando (68) y entre dos casillas (6C).

### El rayo de la medusa

[![](../imagenes/personajes/rayo_x3.png)](../imagenes/personajes/rayo.png)

De lado (2C) y de arriba abajo (30).

### El fuego de un dragón

[![](../imagenes/personajes/fuego_x3.png)](../imagenes/personajes/fuego.png)

Un solo sprite rojo; su dibujo es su propia cuenta de pasos (de 0x54D0 según el sentido, 16 más en 0x54B4): dos dibujos por sentido.

### El huevo

[![](../imagenes/personajes/huevo_x3.png)](../imagenes/personajes/huevo.png)

Entero (70), resquebrajado cuando se empuja y su estado no es 1 (74, 0x4D8C), y más pequeño cuando el enemigo sale de él (B0, B4); el color 0x0B se pone al empezar la ronda (0x418A).

### El bloque empujado

[![](../imagenes/personajes/bloque_x3.png)](../imagenes/personajes/bloque.png)

El marco blanco (78) con el verde dentro (7C).

### El disparo

[![](../imagenes/personajes/disparo_x3.png)](../imagenes/personajes/disparo.png)

De lado (B8) y de arriba abajo (BC).

### El protagonista

[![](../imagenes/personajes/protagonista_x3.png)](../imagenes/personajes/protagonista.png)

Cuerpo azul (80 u 8C) y los detalles blancos encima: andando, de espaldas, con el cofre abierto (C0) y la vuelta de la muerte (C4-DC).

## Los 56 dibujos

Todos los dibujos de sprite de la ROM (0x9287, descomprimidos en 0x3800 por 0x6CB8; los mismos bytes que en la VRAM), con su color. Los que salen en dos colores, dos veces.

[![](../imagenes/sprites_x3.png)](../imagenes/sprites.png)

| dibujo | color | quién lo pone en pantalla |
|---|---|---|
| 0x00 | blanco | la calavera: `calaveras_andan`, 0x5BEC, con el 0x08 encima; en el editor, el cursor (otro dibujo cargado encima, 0xABD3), en los 15 colores |
| 0x04 | — | nadie: ninguna rutina lo pide y ninguna instrucción carga su número |
| 0x08 | rojo | los ojos y la nariz de la calavera: `calaveras_andan`, 0x5BEC (la pareja de 0x5C7F) |
| 0x0C | rojo | el fuego de un dragón: `mueve_fuegos`, 0x52EF |
| 0x10 | rojo | el fuego de un dragón: `mueve_fuegos`, 0x52EF |
| 0x14 | rojo | el fuego de un dragón: `mueve_fuegos`, 0x52EF |
| 0x18 | rojo | el fuego de un dragón: `mueve_fuegos`, 0x52EF |
| 0x1C | rojo | el fuego de un dragón: `mueve_fuegos`, 0x52EF |
| 0x20 | rojo | el fuego de un dragón: `mueve_fuegos`, 0x52EF |
| 0x24 | rojo | el fuego de un dragón: `mueve_fuegos`, 0x52EF |
| 0x28 | rojo | el fuego de un dragón: `mueve_fuegos`, 0x52EF |
| 0x2C | blanco | el rayo de la medusa: `sprite_rayo`, 0x5553 |
| 0x30 | blanco | el rayo de la medusa: `sprite_rayo`, 0x5553 |
| 0x34 | rojo | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x38 | rojo | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x3C | blanco | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x40 | rojo | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x44 | rojo | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x48 | blanco | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x4C | rojo | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x50 | rojo | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x54 | rojo | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x58 | blanco | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x5C | rojo / blanco | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x60 | rojo / blanco | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x64 | rojo / blanco | el bicho rojo andando: `sprite_rodador`, 0x5B76 (tabla 0x650B) |
| 0x68 | rojo | el bicho rojo rodando: `rodadores_ruedan`, 0x5A21 |
| 0x6C | rojo | el bicho rojo rodando, entre dos casillas: `rodador_entre_casillas`, 0x5A60 |
| 0x70 | amarillo claro | el huevo: empujado (`huevo_empujado`, 0x4D9D), volando (0x52AA, desde 0x4C9E y 0x5299) y flotando (`huevo_quieto`, 0x4BD7) |
| 0x74 | amarillo claro | el huevo resquebrajado, empujado: `huevo_empujado`, 0x4D8C (cuando su estado no es 1) |
| 0x78 | blanco | el bloque empujado, marco y dentro: `bloque_empujado`, 0x5E12 |
| 0x7C | verde | el bloque empujado, marco y dentro: `bloque_empujado`, 0x5E12 |
| 0x80 | azul oscuro | el cuerpo del protagonista (dos, según el sentido): `sprite_jugador`, 0x43FD |
| 0x84 | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0x88 | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0x8C | azul oscuro | el cuerpo del protagonista (dos, según el sentido): `sprite_jugador`, 0x43FD |
| 0x90 | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0x94 | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0x98 | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0x9C | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0xA0 | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0xA4 | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0xA8 | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0xAC | blanco | la cara, las manos y los pies del protagonista andando, sobre 0x80 o 0x8C: `sprite_jugador`, 0x43FD |
| 0xB0 | amarillo claro | el huevo cuando el enemigo sale de él (`huevo_choca`, 0x4B7E), en el sprite 0x1D |
| 0xB4 | amarillo claro | lo mismo, desde 0x4F49 (`rueda_a_estado_a`), en el sprite 0x1D |
| 0xB8 | blanco | el disparo del protagonista, de lado y de arriba abajo: `mueve_disparo`, 0x5120 |
| 0xBC | blanco | el disparo del protagonista, de lado y de arriba abajo: `mueve_disparo`, 0x5120 |
| 0xC0 | blanco | el protagonista con el cofre abierto, sobre 0x80 o 0x8C (`ronda_superada`) |
| 0xC4 | blanco | el protagonista muriendo (`muere`), sobre 0x80/0x8C o sobre C8, D0 y D8: `sprite_jugador`, 0x43FD |
| 0xC8 | azul oscuro | el cuerpo del protagonista muriendo: `sprite_jugador`, 0x43FD |
| 0xCC | blanco | el protagonista muriendo (`muere`), sobre 0x80/0x8C o sobre C8, D0 y D8: `sprite_jugador`, 0x43FD |
| 0xD0 | azul oscuro | el cuerpo del protagonista muriendo: `sprite_jugador`, 0x43FD |
| 0xD4 | blanco | el protagonista muriendo (`muere`), sobre 0x80/0x8C o sobre C8, D0 y D8: `sprite_jugador`, 0x43FD |
| 0xD8 | azul oscuro | el cuerpo del protagonista muriendo: `sprite_jugador`, 0x43FD |
| 0xDC | blanco | el protagonista muriendo (`muere`), sobre 0x80/0x8C o sobre C8, D0 y D8: `sprite_jugador`, 0x43FD |
