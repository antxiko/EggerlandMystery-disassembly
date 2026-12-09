#!/usr/bin/env python3
"""EL CONTENIDO de la web de esta ROM: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de
ningun juego: lo leen de aqui.

Todas las cifras de aqui estan medidas sobre esta ROM, con las herramientas
de tools/: CODIGO y DATOS los imprime tools/presupuesto.py (make sanity), sobre
los 32 KB del cartucho; INSTRUCCIONES, COMENTARIOS y RUTINAS los da tools/densidad.py
(make densidad: "de N" rutinas, "N instrucciones, M comentarios").
"""

NOMBRE = "Eggerland Mystery"
EDITOR = "HAL Laboratory"
ANIO = 1985
REPOSITORIO = "https://github.com/antxiko/EggerlandMystery-disassembly"
SHA1 = "e49f66e8ba45d0647c93a57bbc1fb7aba4665a6e"

CODIGO = 17215
DATOS = 15553
RUTINAS = 1087
INSTRUCCIONES = 8602
COMENTARIOS = 3482


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>Eggerland Mystery</em> lo public&oacute; HAL Laboratory en 1985 para MSX, en un cartucho de 32 KB. "
          "Todos los derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, "
          "estudio y documentaci&oacute;n, y la imagen de la ROM no se distribuye.",
    "en": "<em>Eggerland Mystery</em> was published by HAL Laboratory in 1985 for MSX, on a 32 KB cartridge. All "
          "rights in the game remain with their holders. This is preservation, study and documentation work, and "
          "the ROM image is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Eggerland Mystery - desensamblado comentado",
        claim="Un rompecabezas de 105 rondas: coger todos los corazones de la sala, abrir el cofre y salir, "
              "empujando bloques y convirtiendo a los enemigos en huevos. Diez salas BONUS, una clave cada cinco "
              "rondas, cinco rondas finales tras una palabra especial de diez iconos y un editor para construir "
              "las tuyas. Todas las im&aacute;genes las dibuja nuestro c&oacute;digo desde la ROM.",
        ficha=["HAL Laboratory - <b>(c) 1985</b>",
               "Cartucho de <b>32 KB</b> sin mapper (cabecera en 0x4000)",
               "<b>MSX</b>", "Volcado <b>e49f66e8...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas.</b> Cada imagen la dibuja <b>nuestro propio c&oacute;digo desde la "
              "ROM</b>, y la demostraci&oacute;n la juegan las rutinas del juego pasadas a Python; el cartucho "
              "ejecutado en un Z80 escrito en Python y openMSX solo cotejan. Las m&uacute;sicas, cotejadas con el "
              "PSG de openMSX.",
    ),
    "en": dict(
        titulo="Eggerland Mystery - commented disassembly",
        claim="A 105-round puzzle: take every heart in the room, open the chest and leave, pushing blocks and "
              "turning enemies into eggs. Ten BONUS rooms, a password every five rounds, five final rounds behind a "
              "ten-icon special word and an editor to build your own. Every picture is drawn from the ROM by our own code.",
        ficha=["HAL Laboratory - <b>(c) 1985</b>",
               "<b>32 KB</b> cartridge, no mapper (header at 0x4000)",
               "<b>MSX</b>", "Dump <b>e49f66e8...</b>"],
        aviso="<b>There are no screenshots here.</b> Every picture is drawn <b>from the ROM by our own code</b>, "
              "and the demo is played by the game's routines turned into Python; the cartridge running on a Z80 "
              "written in Python and openMSX only check them. The music, checked against openMSX's PSG.",
    ),
}

PAGINAS = [
    [("THE-GAME.html", "LA-PARTIDA.html", "The game", "La partida",
      "the controls, the pieces, the enemies, the powers, TYPE A and TYPE B, lives and points",
      "los mandos, las piezas, los enemigos, los poderes, el TYPE A y el TYPE B, vidas y puntos"),
     ("THE-ROUNDS.html", "LAS-RONDAS.html", "The rounds", "Las rondas",
      "the 105 rounds and the 10 BONUS rooms, drawn from the ROM",
      "las 105 rondas y las 10 salas BONUS, dibujadas desde la ROM"),
     ("THE-PASSWORDS.html", "LAS-CLAVES.html", "The passwords", "Las claves",
      "the 20 passwords, the special word for rounds 101-105 and how the screen checks them",
      "las 20 claves, la palabra especial de las rondas 101-105 y c&oacute;mo las comprueba la pantalla"),
     ("THE-EDITOR.html", "EL-EDITOR.html", "The editor", "El editor",
      "CONSTRUCTION: the keys, the limits per piece, tape and disk, and playing your rounds",
      "CONSTRUCTION: las teclas, los l&iacute;mites por pieza, cinta y disco, y jugar tus rondas"),
     ("THE-SPRITES.html", "LOS-DIBUJOS.html", "The sprites", "Los dibujos",
      "the 56 sprite drawings of the ROM and who puts each one on screen",
      "los 56 dibujos de sprite de la ROM y qui&eacute;n pone cada uno en pantalla"),
     ("THE-MUSIC.html", "LA-MUSICA.html", "The music", "La m&uacute;sica",
      "the six tunes in MP3 and the sound engine", "las seis m&uacute;sicas en MP3 y el motor de sonido")],
    [("CURIOSITIES.html", "CURIOSIDADES.html", "Curiosities", "Curiosidades",
      "a demo that replays your last game, music that speeds up, registers nobody writes",
      "una demostraci&oacute;n que repite tu &uacute;ltima partida, una m&uacute;sica que se acelera, registros que nadie escribe"),
     ("SECRETS.html", "SECRETOS.html", "Secrets", "Secretos",
      "the special word and its icons, giving up with STOP, ending with CTRL, and code nobody calls",
      "la palabra especial y sus iconos, rendirse con STOP, acabar con CTRL, y c&oacute;digo que nadie llama")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding the ROM, the interrupt, the two map layers, the compressed graphics, the RAM and the tools",
      "rehacer la ROM, la interrupci&oacute;n, las dos capas del mapa, los gr&aacute;ficos comprimidos, la RAM y las herramientas")],
]

# Repositorio nuevo: no hay paginas viejas que redirigir.
VIEJAS = {}

LOGOTIPO = "titulo.png"
