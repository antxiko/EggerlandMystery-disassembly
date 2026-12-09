# Under the hood

## Rebuilding the ROM

You need the cartridge dump as `eggerland.rom` in the root (32,768 bytes, sha1
e49f66e8ba45d0647c93a57bbc1fb7aba4665a6e), Python 3, pasmo and make:

    make            # trace, listing, verify (byte for byte), sanity and tests
    make notas      # rebuilds src/eggerland.notes: src/eggerland.mano plus what tools/anota.py adds

The commented listing is `src/eggerland.asm`. `make verify` assembles it and compares the result with the dump: the
same 32,768 bytes must come out. `make sanity` checks that no byte of the cartridge is left unexplained: 17,215 of
traced code and 15,553 of identified data. 1,087 routines, 8,602 instructions and 3,482 comments (40.5%).

The hand-written notes are in `src/eggerland.mano` (names, explanations and data areas); `tools/anota.py` adds on
each instruction what is already identified: the RAM variable it touches, what the called routine does and the
parameters of the BIOS calls.

## The machine

A 32 KB cartridge without mapper at 0x4000-0xBFFF. INIT (0x4010) does not take over the computer: it puts a jump
to 0x4037 in H.STKE and goes back, so the MSX finishes starting up (and a disk drive gets ready, for the editor's
files) before the game begins. At 0x4037 the cartridge also opens itself in page 2, keeps the old H.TIMI and puts
its own.

SCREEN 2 with 16x16 sprites (bit 1 of 0xF3E0 set before INIGRP, 0x4062): patterns at 0, names at 0x1800, colours
at 0x2000, sprite drawings at 0x3800 and two attribute tables, 0x1B00 and 0x1B80, that take turns every frame
(see [Curiosities](CURIOSITIES.html)).

## The interrupt and the loop

H.TIMI points to 0x6C78: it marks the frame, counts in 0xD219 and 0xD21A, switches the sprite table, runs the
sound engine and ends in the H.TIMI that was there before.

The round runs in `bucle_de_juego` (0x4277): two half turns, and each one waits until six interrupts have passed
(`espera_media_vuelta`, 0x43C5), so a turn is 12 frames. The first half reads the controls, checks the
collisions and moves the hero and every enemy; the second moves again the shot, the pushed block or egg, the
rollers that are rolling and the fires, and finishes the hero's step if he stopped between squares. The demo
controls and the recording of the player's go through the same waiting routine.

## The map

A square is 2 x 2 characters, and the round is 11 x 11 squares inside a brick frame. Positions are kept in units
of 4 pixels (`xy_de_hl`, 0x657A: Y = row x 4 - 1, X = column x 4), so a square is four steps and a half square two.
There are three maps in RAM:

| address | what |
|---|---|
| 0xC81E | the name table as it is on screen (what is drawn now) |
| 0xCB1E | the layer underneath: what is left when something moves off a square |
| 0xCE1E | 22 x 22 half squares: the direction of the water currents and the directions kept for the enemies |

Each piece of the editor's table (0xAAD7) says which characters it puts in each of the two layers, which is how a
chest can sit on a block.

## The enemies

Five groups, each with its count and its table: snakes (0xD025), skulls (0xD044), dragons (0xD063), medusas
(0xD082) and rollers (0xD0A1, 8 bytes each). Each enemy has a state (0xD113 and on): 0 in play
and the others for the egg and what becomes of it (breaking, flying, sunk, floating), with a clock that moves it
to the next one (`reloj_grupo`, 0x4E72). The return points of the round (0xD1CA) are where they come back.

## The graphics

The 256 characters are packed with a compressor of HAL's own (`descomprime_patrones`, 0x6CB8): a mask byte and a
mark byte, and orders to repeat a byte or to copy a character already made, as it is or mirrored. The colours, the
title and the screens of the password and the game over use an RLE with a mask and a mark too (0x6D1A). The 56
sprite drawings and the 16 characters 0xF0-0xFF go through the first one.

## The RAM

| address | what |
|---|---|
| 0xC000 | the round being unpacked (and the editor's five) |
| 0xC802-0xC81D | the game: old H.TIMI, records, lives, points, players, demo, menu, round, BONUS room, time |
| 0xD003-0xD01E | frame counter, controls, the hero's position, direction and sprite |
| 0xD025-0xD0D6 | the five groups of enemies, the medusa's ray and the shot |
| 0xD0D7 | the dragons' fires, 6 bytes each |
| 0xD1C7-0xD268 | the chest, the return points, hearts, powers, eggs, clocks and counters of the round |
| 0xD2D2 | the demo: pointer, round, TYPE and, from 0xD2D6, the recorded controls |
| 0xD5F6 | the random seed |
| 0xD5F8 | rounds 1-5 (605 bytes): the copy from the ROM or the editor's |
| 0xD855-0xD875 | the password screen |
| 0xD87B | the editor: powers, heroes and chests of its rounds, cursors, and its two layers at 0xD97D and 0xDB61 |
| 0xDD4F-0xDDAB | the sound engine: the effect, the music and the copy of the PSG registers |

## The tools

| tool | what it does |
|---|---|
| `tools/egg_run.py` | the cartridge run whole, frame by frame: the Z80 of `tools/z80run.py` with the BIOS of `tools/bios.py` |
| `tools/guion.py` | from the title to a game, following the program's own waiting loops |
| `tools/egg_formatos.py` | the decoders: graphics, rounds, passwords and special word |
| `tools/imagenes.py` | every picture and GIF of this site |
| `tools/pinta_ronda.py` | the rounds drawn from the ROM, with the game's own steps (no emulator) |
| `tools/coteja_rondas.py`, `tests/test_rondas.py` | those rounds against the running cartridge: name table and pixels |
| `tools/musica.py`, `tools/motor_musica.py` | the music, played by the cartridge's engine, and the MP3 |
| `tools/pinta_pantallas.py` | the other eleven screens (title, menu, passwords, GAME OVER, editor) drawn from the ROM |
| `tools/coteja_pantallas_rom.py`, `tests/test_pantallas.py` | those screens against the running cartridge: VRAM and pixels |
| `tools/coteja_pantallas.py`, `tools/omsx_pantallas.tcl` | the same screens against openMSX's VRAM |
| `tools/motor_demo.py` | the demo played by the game's routines turned into Python (no emulator) |
| `tools/coteja_demo_rom.py`, `tests/test_demo.py` | that demo against the running cartridge: RAM, VRAM, VDP and every frame |
| `tools/sprites_rom.py`, `tests/test_sprites_rom.py` | the characters' sprite pairs and colours read from the code, against those measured |
| `tools/coteja_demo.py`, `tools/omsx_demo.tcl` | the demo against openMSX, turn by turn |
| `tools/coteja_psg.py`, `tools/omsx_psg.tcl` | the music against openMSX's PSG |
| `tests/test_formatos.py` | each decoder against what the running cartridge leaves in VRAM and RAM |
| `tests/test_listado.py` | the listing: header, hooks, tables, texts, density |
