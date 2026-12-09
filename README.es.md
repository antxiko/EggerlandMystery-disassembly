# Eggerland Mystery - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Eggerland Mystery** (HAL Laboratory, 1985) para MSX: un cartucho de 32 KB sin mapper con la cabecera en 0x4000.

- **100 %** del binario explicado: 17.215 bytes de código y 15.553 de datos con nombre, ni un byte sin asignar.
- **40,5 %** del listado comentado, 1.087 rutinas y etiquetas, ninguna por debajo del 10 % de comentarios.
- El listado vuelve a dar el volcado de 32 KB **byte a byte** (`make verify`).
- Las 105 rondas y las 10 salas BONUS se dibujan desde la ROM con los pasos del propio juego (`tools/pinta_ronda.py`), y salen idénticas, carácter a carácter y píxel a píxel, al cartucho ejecutado (`make coteja-rondas`).
- Las otras once pantallas (título, menú, claves, GAME OVER, el editor) también se dibujan desde la ROM (`tools/pinta_pantallas.py`) y se cotejan con el cartucho ejecutado en un Z80 escrito en Python y con openMSX: 0 píxeles distintos. El GIF de la demostración lo juegan las rutinas del juego pasadas a Python (`tools/motor_demo.py`), cotejado con el cartucho y con openMSX; los colores de los personajes se leen del código (`tools/sprites_rom.py`); las seis músicas se cotejan con el PSG de openMSX.
- Las rondas 101 a 105, detrás de una palabra especial de diez iconos que dan de uno en uno las salas BONUS que se dejan sin enemigos.

La web: <https://antxiko.github.io/EggerlandMystery-disassembly/es/>
(en inglés: <https://antxiko.github.io/EggerlandMystery-disassembly/>).

## Rehacerlo

La imagen de la ROM no se distribuye. Pon la tuya en la raíz como `eggerland.rom` (el volcado `[!]` de GoodMSX, sha1 `e49f66e8...`) y ejecuta `make`. El detalle, en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de HAL Laboratory y de sus titulares de derechos. La `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación de aquí. Ver [AVISO-LEGAL.md](AVISO-LEGAL.md).
