# The music

Six pieces of music, played by the cartridge's own sound engine on our emulator and turned into MP3 with an
AY-3-8910 written in Python (`tools/musica.py`). Sound effects are not here.

| | piece | when | length | |
|---|---|---|---|---|
| 0x08 | Start | the button on the title, before the game | 5.5 s | <audio controls preload="none" src="audio/01_inicio.mp3"></audio> |
| 0x01 | Round | from the hero's first step, over and over (0x4340) | 31.6 s, then from 5.6 s | <audio controls preload="none" src="audio/02_ronda.mp3"></audio> |
| 0x06 | Round cleared | stepping on the open chest (`ronda_superada`, 0x4681) | 1.2 s | <audio controls preload="none" src="audio/03_ronda_superada.mp3"></audio> |
| 0x07 | Death | `muere`, 0x6094 | 1.8 s | <audio controls preload="none" src="audio/04_muerte.mp3"></audio> |
| 0x0B | Game over | with the countdown from 10 (`pantalla_fin`, 0xAF03) | 4.1 s | <audio controls preload="none" src="audio/05_game_over.mp3"></audio> |
| 0x12 | BONUS room | on entering it (0x471C) | 2.2 s | <audio controls preload="none" src="audio/06_sala_bonus.mp3"></audio> |

The round music lasts 1,896 frames and then goes back to frame 336; the MP3 is one whole pass.

## How it is checked

The six pieces were played in openMSX by the cartridge itself (`tools/omsx_psg.tcl`: the editor screen, and
`toca` called with each number) and the 14 PSG registers written frame by frame compared with ours
(`tools/coteja_psg.py`): no register differs in 4,100 turns of the engine, with hearts left and without them.

## The engine

`toca` (0xB6A9) asks for sound A; the interrupt (0x6C78) calls `sonido_cuadro` (0xB765) once per frame. There are
22 sounds (the addresses at 0xB723), each one with a priority (0xB74F): 0x28 marks the music. Music and effects
keep separate states (0xDD76 and 0xDD4F), and a copy of the PSG registers in RAM (0xDD7C) is what reaches the
PSG. The 64 notes have their tone periods at 0xB8FB and the scores are at 0xB97B-0xBF9E.

**Faster with no hearts left**: when the last heart is taken (`0xD1F2` = 0) the round music doubles its speed
(0xB799) and a full pass lasts 949 frames instead of 1,896; the same check against openMSX holds that way too.
