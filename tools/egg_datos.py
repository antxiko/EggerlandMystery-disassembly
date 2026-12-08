"""Lo que se sabe de la RAM y la VRAM de Eggerland Mystery, para tools/anota.py.

Solo datos: la maquinaria esta en anota.py. Cada nombre sale de leer el codigo
que la usa (las rutinas de src/eggerland.mano); lo dudoso no esta.
"""

NOMBRE = "eggerland"

VARIABLES = {
    # --- partida (0xC800-0xC81D) ---
    0xC000: "el buffer de descompresion (y las rondas del editor)",
    0xC802: "el H.TIMI que habia (5 bytes)",
    0xC808: "el record del TYPE A (BCD)", 0xC80A: "el record del TYPE A (alto)",
    0xC80B: "el record del TYPE B (BCD)", 0xC80D: "el record del TYPE B (alto)",
    0xC80E: "dos jugadores", 0xC80F: "el jugador que juega", 0xC810: "el jugador de antes de la sala BONUS",
    0xC811: "las vidas del jugador 1", 0xC812: "las vidas del jugador 2",
    0xC813: "los puntos del jugador 1 (BCD)", 0xC815: "los puntos del jugador 1 (alto)",
    0xC816: "los puntos del jugador 2 (BCD)", 0xC818: "los puntos del jugador 2 (alto)",
    0xC819: "la demostracion", 0xC81A: "el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)",
    0xC81B: "la ronda", 0xC81C: "la sala BONUS (0 = ronda normal)", 0xC81D: "el tiempo (TYPE B)",
    0xC81E: "el mapa de la pantalla (copia de la tabla de nombres)", 0xC81F: "el mapa de la pantalla",
    0xCB1E: "la capa de fondo del mapa", 0xCE1E: "los sentidos guardados por casilla",
    # --- mando y trabajo ---
    0xD002: "el cuadro marcado por la interrupcion", 0xD003: "la cuenta de cuadros",
    0xD004: "el mando (0 teclado, 1-2 palancas)", 0xD007: "el boton pulsado", 0xD008: "la direccion del mando",
    0xD009: "la Y del sprite", 0xD00A: "la X del sprite",
    0xD011: "la posicion de trabajo (fila)", 0xD012: "la posicion de trabajo (columna)",
    0xD013: "el sentido de trabajo", 0xD014: "el dibujo de la animacion", 0xD016: "el paso de la animacion",
    0xD018: "el jugador: fila", 0xD019: "el jugador: columna", 0xD01A: "el jugador: sentido",
    0xD01B: "el sprite del jugador (dibujo y color)",
    0xD01C: "el color del jugador", 0xD01D: "el 2o sprite del jugador (dibujo)", 0xD01E: "el 2o sprite del jugador (color)",
    0xD01F: "los 2 sprites del bloque empujado (dibujo, color, dibujo, color)", 0xD023: "el sprite del huevo empujado (dibujo y color)",
    0xD0CD: "el sprite del rayo (dibujo y color)",
    # --- enemigos ---
    0xD025: "cuantas serpientes verdes", 0xD026: "las serpientes verdes",
    0xD044: "cuantas calaveras", 0xD045: "las calaveras",
    0xD063: "cuantos dragones", 0xD064: "los dragones",
    0xD082: "cuantas medusas", 0xD083: "las medusas",
    0xD0A1: "cuantos rodadores", 0xD0A2: "los rodadores (8 bytes cada uno)",
    0xD0CA: "el rayo de la medusa: posicion", 0xD0CC: "el rayo de la medusa: sentido",
    0xD0CF: "el disparo en vuelo (0 no, 2 chocando)", 0xD0D0: "los disparos que quedan",
    0xD0D1: "el disparo: posicion", 0xD0D3: "el disparo: sentido", 0xD0D4: "el sprite del disparo (dibujo y color)",
    0xD21B: "el disparo dio a un enemigo",
    0xD0D7: "los fuegos de los dragones (6 bytes cada uno)",
    0xD113: "estados de las serpientes", 0xD11D: "estados de las calaveras", 0xD127: "estados de los dragones",
    0xD131: "estados de los rodadores", 0xD136: "estados de las medusas",
    0xD1C7: "el sitio del cofre", 0xD1C9: "cuantos sitios de salida", 0xD1CA: "los sitios de salida",
    0xD1DE: "los 4 huevos del TYPE B",
    0xD1EA: "el bloque empujado (pasos)", 0xD1EB: "el huevo empujado (pasos)",
    0xD1EE: "las 2 piezas de delante (capa del mapa)", 0xD1F0: "las 2 piezas de delante (capa de fondo)",
    0xD1F2: "los corazones que quedan", 0xD1F3: "el cofre abierto", 0xD1F4: "los corazones cogidos",
    0xD1F5: "corazon en esta casilla", 0xD1F8: "las calaveras despiertas", 0xD1F9: "la cuenta para despertar",
    0xD1FA: "que mitad de calaveras se mueve", 0xD1FB: "el dibujo de las calaveras",
    0xD1FF: "pintar solo en el mapa",
    0xD1FE: "el primer sprite del enemigo que toca (2 por enemigo)",
    0xD212: "mueve un rodador (no mira flechas ni sube al huevo)", 0xD213: "el rayo ya lanzado",
    0xD200: "las 4 piezas de la casilla", 0xD204: "las 4 piezas de fondo de la casilla",
    0xD20C: "los 4 sentidos hacia el jugador", 0xD210: "el jugador muere", 0xD211: "la medusa le ve",
    0xD219: "el reloj de cuadros", 0xD21A: "el reloj lento",
    0xD220: "el huevo flotando", 0xD221: "el actor: IX", 0xD223: "el actor: IY",
    0xD225: "los 4 sentidos de la casilla", 0xD229: "el jugador montado en el huevo",
    0xD22D: "el rededor ocupado",
    0xD22E: "los poderes guardados", 0xD231: "los puentes", 0xD232: "los giros de flecha", 0xD233: "los bloques",
    0xD234: "la marca que toca", 0xD235: "las 3 marcas de la ronda", 0xD238: "las marcas que parpadean",
    0xD23B: "los colores del rotulo de abajo",
    0xD22A: "la media vuelta (0 o 1)", 0xD25C: "el jugador ya se movio (suena la musica, corre el tiempo)",
    0xD25F: "la cuenta de 5 para el tiempo", 0xD262: "fin de la demostracion",
    0xD2CF: "la demostracion: la entrada en curso", 0xD2D0: "el boton para grabar", 0xD2D1: "grabando",
    0xD25B: "la ronda superada", 0xD25D: "sigue andando", 0xD25E: "el premio de la ronda",
    0xD260: "el tiempo agotado", 0xD263: "los enemigos hundidos por grupo", 0xD268: "los enemigos que quedan",
    0xD269: "la casilla de trabajo de la sala",
    0xD26B: "los sitios de las serpientes", 0xD27F: "los sitios de las medusas", 0xD293: "los sitios de las calaveras",
    0xD2A7: "los sitios de los rodadores", 0xD2B1: "los sitios de los dragones",
    0xD2D2: "la demostracion: puntero", 0xD2D4: "la demostracion: la ronda", 0xD2D6: "la demostracion: el mando grabado",
    0xD5F6: "la semilla del azar", 0xD5F8: "las rondas 1-5 (copia en RAM) y el buffer del fichero",
    # --- clave ---
    0xD855: "el icono elegido", 0xD856: "los caracteres del icono", 0xD85A: "la clave metida",
    0xD864: "el modo de la clave (0 PASSWORD, 1 SPECIAL WORD)", 0xD866: "la ronda mas alta que da la clave",
    0xD867: "sin icono especial", 0xD870: "el ancho del rectangulo", 0xD871: "el salto del rectangulo",
    0xD875: "el hueco del icono",
    # --- editor ---
    0xD87B: "las marcas de las rondas del editor", 0xD88A: "el jugador y el cofre de las rondas del editor",
    0xD894: "la longitud empaquetada", 0xD895: "la ronda empaquetada",
    0xD90F: "la opcion del editor", 0xD910: "el caracter que hay en la casilla del campo", 0xD914: "la opcion de ficheros",
    0xD915: "el cursor de la paleta: fila", 0xD916: "el cursor de la paleta: columna",
    0xD917: "el cursor del campo: fila", 0xD918: "el cursor del campo: columna", 0xD922: "los cursores guardados",
    0xD92C: "la pila para volver de un error", 0xD92E: "la direccion del fichero",
    0xD930: "hay disquetera", 0xD931: "el soporte (0 cinta, 1 disco)", 0xD932: "el FCB del fichero",
    0xD957: "el byte del fichero", 0xD97C: "la ronda del editor", 0xD97D: "la capa 1", 0xDB61: "la capa 2",
    # --- sonido ---
    0xDD4F: "el efecto que suena", 0xDD50: "el efecto: partitura", 0xDD52: "el efecto: pila",
    0xDD54: "el efecto: espera", 0xDD55: "el efecto: prioridad", 0xDD56: "la duracion por omision",
    0xDD75: "escribir en la copia (musica)", 0xDD76: "la musica que suena", 0xDD77: "la musica: partitura",
    0xDD79: "la musica: pila", 0xDD7B: "la musica: espera", 0xDD7C: "la copia de los registros del PSG",
    0xDDAA: "el ritmo de la musica deprisa (y el fondo de su pila)",
}

# Lo que va en el registro antes de llamar a una rutina: (registro, rutina) -> texto con %d.
PARAMETROS = {
    ("a", "toca"): "el sonido %d",
    ("b", "espera_b"): "%d cuadros",
}


def vram(a):
    """SCREEN 2 del juego: patrones 0x0000, nombres 0x1800, atributos 0x1B00 y 0x1B80
    (se alternan cada cuadro), colores 0x2000, dibujos de sprites 0x3800."""
    if a < 0x1800:
        return "patrones, tercio %d caracter 0x%02X" % (a // 0x800 + 1, (a % 0x800) // 8)
    if a < 0x1B00:
        return "pantalla, fila %d columna %d" % ((a - 0x1800) // 32, (a - 0x1800) % 32)
    if a < 0x1C00:
        t = 1 if a < 0x1B80 else 2
        return "atributos de sprites (tabla %d), el %d" % (t, ((a - 0x1B00) % 0x80) // 4)
    if 0x2000 <= a < 0x3800:
        return "colores, tercio %d caracter 0x%02X" % ((a - 0x2000) // 0x800 + 1, ((a - 0x2000) % 0x800) // 8)
    if 0x3800 <= a < 0x4000:
        return "dibujos de sprites, el 0x%02X" % ((a - 0x3800) // 8)
    return "VRAM 0x%04X" % a
