# The passwords

TYPE A starts on the password screen (`pantalla_clave`, 0xAC67): 34 icons, and the 35th (BS) deletes the last one
(`icono_elegido`, 0xACFC). Five icons make a password.

[![](imagenes/clave_x2.png)](imagenes/clave.png)

After the fifth icon the screen compares them with the 20 passwords of the table at 0xB04A and keeps the highest
round the password reaches in `0xD866`; a wrong password leaves round 1. Then up and down choose the round from 1
to that one, and one step further shows "NG", which goes back to entering icons (`elige_ronda_clave`, 0xADA5).

[![](imagenes/elige_ronda_x2.png)](imagenes/elige_ronda.png)

## The 20 passwords

Each one opens the rounds up to the one in the table: 6, 11, 16... 96 and, the last, 100 (there is none for 101).
Decoded by `tools/egg_formatos.py` (`claves`), and each one entered icon by icon on the cartridge's own screen in
our emulator, with the cursor and the button, gives that round in `0xD866` (`tests/test_formatos.py`).

| up to round | password | | up to round | password |
|---|---|---|---|---|
| 6 | [![](imagenes/claves/clave_006_x2.png)](imagenes/claves/clave_006.png) | | 56 | [![](imagenes/claves/clave_056_x2.png)](imagenes/claves/clave_056.png) |
| 11 | [![](imagenes/claves/clave_011_x2.png)](imagenes/claves/clave_011.png) | | 61 | [![](imagenes/claves/clave_061_x2.png)](imagenes/claves/clave_061.png) |
| 16 | [![](imagenes/claves/clave_016_x2.png)](imagenes/claves/clave_016.png) | | 66 | [![](imagenes/claves/clave_066_x2.png)](imagenes/claves/clave_066.png) |
| 21 | [![](imagenes/claves/clave_021_x2.png)](imagenes/claves/clave_021.png) | | 71 | [![](imagenes/claves/clave_071_x2.png)](imagenes/claves/clave_071.png) |
| 26 | [![](imagenes/claves/clave_026_x2.png)](imagenes/claves/clave_026.png) | | 76 | [![](imagenes/claves/clave_076_x2.png)](imagenes/claves/clave_076.png) |
| 31 | [![](imagenes/claves/clave_031_x2.png)](imagenes/claves/clave_031.png) | | 81 | [![](imagenes/claves/clave_081_x2.png)](imagenes/claves/clave_081.png) |
| 36 | [![](imagenes/claves/clave_036_x2.png)](imagenes/claves/clave_036.png) | | 86 | [![](imagenes/claves/clave_086_x2.png)](imagenes/claves/clave_086.png) |
| 41 | [![](imagenes/claves/clave_041_x2.png)](imagenes/claves/clave_041.png) | | 91 | [![](imagenes/claves/clave_091_x2.png)](imagenes/claves/clave_091.png) |
| 46 | [![](imagenes/claves/clave_046_x2.png)](imagenes/claves/clave_046.png) | | 96 | [![](imagenes/claves/clave_096_x2.png)](imagenes/claves/clave_096.png) |
| 51 | [![](imagenes/claves/clave_051_x2.png)](imagenes/claves/clave_051.png) | | 100 | [![](imagenes/claves/clave_100_x2.png)](imagenes/claves/clave_100.png) |

The icons are cut out of the password screen drawn by the cartridge.

## Where the game gives them

At the end of each BONUS room the screen shows the password of the round that comes next (`muestra_clave`,
0xAE35; the icons, `iconos_clave`, 0xAE66), and under it SPECIAL WORD with a number and, sometimes, one more icon:

[![](imagenes/clave_tras_sala_x2.png)](imagenes/clave_tras_sala.png)

## The special word

Rounds 101 to 105 are behind a second password of **ten** icons, at 0xB0AE:

[![](imagenes/claves/palabra_especial_x2.png)](imagenes/claves/palabra_especial.png)

When round 100 is over (after its BONUS room), TYPE A asks for it on the same screen, titled SPECIAL WORD
(0x6183). Right, round 101 starts (that is how the pictures of rounds 101-105 in [The rounds](THE-ROUNDS.html)
are made); wrong, back to the title (0x6188). It is asked only once per game (`0xC807`).

[![](imagenes/palabra_especial_x2.png)](imagenes/palabra_especial.png)

The ten icons are handed out by the BONUS rooms, one by one: after a room the screen shows SPECIAL WORD n, with n
= (round - 2) / 10 + 1 (`numero_pieza`, 0xAECD), and the n-th icon of the word (`icono_especial`, 0xAEE2). So
every icon is shown by two rooms: the first one by the rooms after rounds 5 and 10, the second by those after 15
and 20, and so on. And it is shown **only if no enemy is left in the room** (`0xD268`, passed to `muestra_clave`
in `0xD867`): rooms left with the clock run out show the number and an empty box.

In TYPE B the BONUS rooms show no password (0x46CF) and there is no special word: after round 100 and its room it
goes back to round 1 (0x6179). Both checked on our emulator (`tools/prueba_especial.py`): a wrong word goes back
to the title, and TYPE B starts round 1 again.
