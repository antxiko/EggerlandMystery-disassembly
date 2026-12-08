# Secretos

## Las rondas 101 a 105 y la palabra especial

La tabla de claves acaba en la ronda 100, pero hay 105 rondas. Las cinco últimas solo se juegan en el TYPE A, tras
la ronda 100 y su sala BONUS, metiendo una SPECIAL WORD de diez iconos en la pantalla de la clave (0x6183); mal
metida, de vuelta al título. La palabra se va dando de icono en icono al acabar las salas BONUS, y solo en las salas
en las que no ha quedado ningún enemigo. Está todo en [Las claves](LAS-CLAVES.html), con los diez iconos.

[![](../imagenes/palabra_especial_x2.png)](../imagenes/palabra_especial.png)

## Rendirse: STOP

Una ronda se puede quedar sin salida (un bloque empujado a una esquina, un huevo perdido en el agua). STOP mata al
protagonista en el acto (`tecla_stop`, 0x55F8), a costa de una vida, y la ronda vuelve a empezar.

## Acabar la partida: CTRL

Si se tiene CTRL pulsado cuando muere el protagonista, la partida se acaba en el acto, sin GAME OVER ni cuenta
atrás, queden las vidas que queden: el cartucho marca la partida como demostración (`0xC819` = 1, 0x612F) y una
demostración siempre acaba en el título.

Las dos cosas, comprobadas en nuestro emulador (`tools/prueba_stop_ctrl.py`): STOP quita una vida y empieza otra vez la
ronda; STOP con CTRL va derecho al final de la partida con tres vidas.

## Código que nadie llama

Hay dos trozos de código a los que no se llega nunca: ninguna instrucción salta a ellos y ninguna ejecución del
cartucho (la demostración, partidas, el editor) pasa por ellos:

- **0x61BE**, 11 bytes: `ld a,c / and 4 / jp nz,0x43F5 / ld a,0x1B / jp 0x652F`. Según el bit 2 de C pinta al
  protagonista (`dibuja_jugador`) o quita de la pantalla los sprites 0x1B y 0x1C (`quita_sprite_doble`): un
  protagonista que parpadea, hecho de otra manera en el juego que queda.
- **0xABF3**, 36 bytes: suma 0x10 al byte de 0xD86F y con él llena los colores de los caracteres 0xD0-0xD3 en los
  tres tercios de la pantalla (0x2680, 0x2E80 y 0x3680, con FILVRM). Los caracteres 0xD0-0xD3 son la cara del
  protagonista en el editor: esto la haría cambiar de color.

Y tres colas de bytes que nadie lee, tras los gráficos comprimidos: 7 en 0x9090, 14 en 0x9279 y 9 en 0x967E. Los
descompresores se paran en su marca de fin antes de llegar a ellos.
