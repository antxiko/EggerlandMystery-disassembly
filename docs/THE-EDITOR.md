# The editor

CONSTRUCTION, the third option of the menu, is a round editor (`editor`, 0x9875). It works with five rounds at a
time, and it starts with rounds 1-5 of the game in them (`editor_nuevo`, 0x996D). It is driven with the keyboard
(CHGET, the key table at 0x98B0), not with the joystick.

[![](imagenes/editor_x2.png)](imagenes/editor.png)

On the left, the round; on the right, the menu (FIELD, CAST, POWER, FILER, ROUND) and the panel of the option
chosen. There are two cursors: the one on the round and the one on the panel.

## The keys

| key | what it does | code |
|---|---|---|
| cursor keys | move the cursor on the round (at the edge it jumps to the other side) | `tecla_derecha` and the others, 0x9B8D-0x9BC6 |
| SHIFT + cursor keys | move the cursor on the panel | the same |
| space | puts the panel's piece on the round square; the empty square of the panel erases | `tecla_espacio`, 0x9BD9 |
| SELECT (SHIFT + SELECT) | next (previous) option | `tecla_select`, 0x9E89 |
| HOME (in FIELD) | after ARE YOU SURE (Y/N), fills the whole round with the FIELD piece under the panel cursor and removes the hero and the chest | `tecla_home`, 0x9E31 |
| ESC | finish: the five rounds become rounds 1-5 of the game | `editor_esc`, 0x98C9 |

## The panels

FIELD (above) has the floor pieces: walls, water and currents, one-way arrows, bridges, the chest and the return
rings. CAST has the characters, the hearts and the green block. POWER sets the three powers of the round: which
one (bridge, arrow turn or block) and after which heart; the number cannot go beyond the hearts in the round
(`ajusta_marcas`, 0xA21C). FILER saves and loads. ROUND chooses which of the five rounds is edited (keys 1-5).

[![](imagenes/editor_cast_x2.png)](imagenes/editor_cast.png) [![](imagenes/editor_power_x2.png)](imagenes/editor_power.png) [![](imagenes/editor_filer_x2.png)](imagenes/editor_filer.png)

The three panels after pressing SELECT, drawn from the ROM by `tools/pinta_pantallas.py` and checked against the
cartridge with 0 different pixels. The two cursors are drawn in their first colour: in the game it cycles every
frame (`editor_parpadeo`, 0x999E).

## The limits

Every piece is looked up in a table of 28 entries at 0xAAD7 (9 bytes each: the code in the round, and its four
characters for each of the two layers of the map). Before putting a character, the editor counts the ones already
in the round (0x9CB8):

| piece | how many |
|---|---|
| medusa, skull, green snake, return ring | 10 of each |
| red roller | 5 |
| pink dragon (its four directions together) | 10 |
| heart with shots | 49 (`pon_marca`, 0x9C7A) |

There is one hero and one chest: putting them again moves them. The chest can sit on a green block (code 0xF8, 0x9CA6),
and nothing else can be put on a block.

## Playing your rounds

ESC first checks that the five rounds have a hero and a chest; if not, ERROR: NO PLAYER OR CHEST. If they do, it
packs them into 0xD5F8 (`empaqueta_rondas`, 0xA37B), which is where the game reads rounds 1-5 from, and goes back
to the title: TYPE A then plays the rounds just built. Each round is packed by rows and by columns, and the
shorter one is kept (`empaqueta_mejor`, 0xA3CA).

Checked on our emulator and in openMSX (`tools/omsx_editor.tcl`): a return ring put on the second square of round 1 is
there in the editor, in 0xD5F8 and in round 1 of the game that follows.

## Tape and disk

FILER packs the five rounds into 0xD5F8 and saves them, as far as the packing reaches (`guarda_rondas`, 0xA36B),
under a name of up to six letters. With a disk drive it uses
the disk, with files ending in .PZL, and FILES lists them; without one, the tape. Either way the file is a BSAVE
file: on tape the cartridge calls the BASIC's own BSAVE and BLOAD routines (`graba`, 0xA59F; `lee`, 0xA627), and on
disk it writes the same header itself (0xFE, start, end, run) through the BDOS (`graba_disco`, 0xA5CD).
