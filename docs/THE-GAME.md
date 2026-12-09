# The game

Each round is a closed room of 11 x 11 squares. The hero has to take every heart in it (the yellow tiles with a
pink diamond); when the last one is taken the chest opens (`abre_cofre`, 0x61D7), and stepping onto the open chest
clears the round (`coge_premio`, 0x4724). Enemies stand in the way: some only block, others kill on touch, look
along their row or chase.

[![](imagenes/titulo_x2.png)](imagenes/titulo.png)

The title screen. Like every picture on this site, it is drawn by our own code from the ROM
(`tools/pinta_pantallas.py`, which follows `graficos_titulo`, 0xB38E, and `pantalla_titulo`, 0xB3CA: their characters,
RLE screen and text), not captured; the cartridge running on our emulator and openMSX are only used to check it, with 0
different pixels (`make coteja-pantallas-rom`). Small pictures are shown doubled and link to the real-size one.

## The menu

[![](imagenes/menu_x2.png)](imagenes/menu.png)

1PLAYER or 2PLAYER (the two take turns, `0xC80E`), and three modes in `0xC81A`:

- **TYPE A**: the 105 rounds in order. It starts on the password screen (see [The passwords](THE-PASSWORDS.html)):
  with no password, round 1.
- **TYPE B**: the same rounds against the clock. The time starts at 150 (`0x41CA`) and runs from the first step;
  when it reaches 0 the hero dies (`reloj_tipo_b`, 0x44F0). Four eggs are hidden at random free squares
  (`siembra_huevos`, 0x45D4) and each one taken raises the prize of the round.
- **CONSTRUCTION**: the round editor (see [The editor](THE-EDITOR.html)).

## The controls

| key | what it does | where it is read |
|---|---|---|
| cursor keys or joystick | walk, push | `mueve_jugador`, 0x5EE3 |
| space or button | shoot; with a power stored, use it instead | `boton_jugador`, 0x5074; `usa_poder`, 0x48C6 |
| STOP | give up: the hero dies (for a room with no way out) | `tecla_stop`, 0x55F8 |
| CTRL after dying | ends the game, as in the demo | `fin_de_vida`, 0x612F |

## The pieces

The editor's panels show every piece the rounds are made of. FIELD has the floor pieces and CAST the characters:

[![](imagenes/editor_x2.png)](imagenes/editor.png)

[![](imagenes/editor_cast_x2.png)](imagenes/editor_cast.png)

- **Walls** (brick) and **green blocks**: blocks can be pushed one square if the square behind is free
  (`empuja_bloque`, 0x5F63).
- **Hearts**: the tile with the pink diamond. The one with a blue diamond also gives **two shots** (`coge_corazon`,
  0x5F38).
- **Water**: impassable, except riding an egg that floats on it. Water with an arrow is a current that carries the
  egg (`sitio_agua`, 0x693C).
- **One-way arrows**: they can only be crossed in the direction they point (`flecha_abajo` and the others,
  0x63AF-0x63E2).
- **The chest**: closed until the last heart, then open.
- **Bridges** over the water.

## Shots and eggs

A shot turns an enemy into an **egg** for a while (`a_huevo`, 0x5234); a second shot sends the egg flying off the
screen with music 0x13 (`huevo_vuela`, 0x5273). If nothing else happens, the enemy breaks out of the egg
(`sale_del_huevo`, 0x4C4D). The egg can be pushed (`empuja_huevo`, 0x5F6D); pushed into the water the enemy is lost
and scores (`se_hunde`, 0x4F54) and the egg floats as a raft the hero can ride across (`huevo_al_agua`, 0x5FD0),
carried by the currents. An enemy that has been got rid of comes back later at one of the round's return points,
the black rings (`busca_salida`, 0x4FC4).

## The enemies

| enemy | what it does | code |
|---|---|---|
| green snake | stands still and turns its head; it only blocks | `serpientes_miran`, 0x5D1C |
| skull | asleep until the last heart; then the skulls wake up and chase | `calaveras_despiertan`, 0x5CC0 |
| medusa | never moves: if the hero is in its row or column with nothing between, it fires a ray that cannot be dodged | `mirada_medusa`, 0x5524 |
| pink dragon | wakes up with the last heart and then spits fire along its row or column | `despiertan_dragones`, 0x54D4; `dragones_miran`, 0x536B |
| red roller | walks towards the hero; when it has him in its row it rolls at him | `rodadores_andan`, 0x5A65; `rodadores_ven`, 0x5961 |

All of them kill on touch while they are not an egg (`choques`, 0x5625).

## Powers

The panel on the right shows up to three **powers** (POWER). Each round says which power is given after which
heart (`mira_marca`, 0x5700): when the heart count reaches that number the power is stored. With a power stored,
the button uses it instead of shooting (`usa_poder`, 0x48C6):

- a **bridge** over four squares of water in front,
- **turning** a one-way arrow,
- a **green block** in the free square in front.

## Lives and points

Five lives (`empieza_partida`, 0x40ED). In TYPE A each round cleared gives **an extra life** (up to 20,
`vida_extra`, 0x44DF) and as many points as lives. Each enemy sunk in the water scores by kind
(`cuenta_hundido`, 0x4CC1). With no lives left, GAME OVER with a countdown from 10: the button continues
(`pantalla_fin`, 0xAF03).

[![](imagenes/game_over_x2.png)](imagenes/game_over.png)

## The BONUS rooms

After rounds 5, 10, 15... comes a BONUS room (`0xC81C`): one shot, a time limit of 35, enemies that cannot kill
and move at random (`sentidos_azar`, 0x5921). Getting rid of them all gives 50 points and a life (0x47A7); when
time runs out the room is simply over, with no life lost (0x60A3). Then the screen shows the password of the next
round. See [The rounds](THE-ROUNDS.html) and [The passwords](THE-PASSWORDS.html).

## The demo

Left alone on the title, the cartridge plays a demo: the round the last game was played in, with the controls the
player used (see [Curiosities](CURIOSITIES.html)). Before any game, the factory one: round 86, from 68 bytes at
0x4206.

[![](imagenes/demo.gif)](imagenes/demo.gif)

The factory demo, played by our own code: the game's routines that the demo goes through (building the room, the
hero, the eggs, the enemies, the shots, the fire, the score, the end of the round) turned into Python, one frame per
interrupt (`tools/motor_demo.py`). The only thing it takes from outside the ROM is the Z80's R register, which the
game reads for its random numbers (the seed at 0x4123 and the serpents turning at 0x5D1C): it depends on how fast
the CPU runs, so it is measured on the running cartridge (`tools/demo_registro_r.json`). Checked against the
cartridge on our emulator (`make coteja-demo-rom`): the game's RAM, the whole VRAM and the VDP registers are the same
at each of the 627 points where the program waits, and of the 3,867 frames only 280 differ: those where the
cartridge is still drawing the first half of the turn, which our code shows already finished. In openMSX the hero
goes through the same squares in each of its 310 turns of the game loop (`tools/coteja_demo.py`).
