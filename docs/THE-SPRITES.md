# The sprites

Every moving thing is a 16x16 sprite, and almost every character is two of them on the same spot, each with its
own colour: a body and its details on top. On the MSX the sprite with the lower number is drawn on top, and
`sprite_doble` (0x6426) puts the first of the pair (drawing, colour) in sprite A and the second in A+1. Here they
are put together as the VDP shows them, with the pairs and colours each routine puts: read from the code
(`tools/sprites_rom.py`), from the animation tables (the hero's at 0x64FB, the roller's at 0x650B, the skull's at
0x5C7F, the fire's at 0x54D0, the death spin at 0x6120) and from the instructions that load each drawing and colour.
Our emulator only checks it: every pair the cartridge asked for with `sprite_doble` and `pon_sprite` (0x643A)
hooked, during the demo, the editor and the chain of rounds 1-89 played at random (`tools/sprites_vistos.py`), comes
out of the code (`tests/test_sprites_rom.py`).

## The characters

### The skull

[![](imagenes/personajes/calavera_x3.png)](imagenes/personajes/calavera.png)

00 (white) with 08 (red) on top.

### The red roller

[![](imagenes/personajes/rodador_x3.png)](imagenes/personajes/rodador.png)

Walking in the four directions (red body, white face), then rolling (68) and between squares (6C).

### The medusa's ray

[![](imagenes/personajes/rayo_x3.png)](imagenes/personajes/rayo.png)

Across (2C) and up-down (30).

### A dragon's fire

[![](imagenes/personajes/fuego_x3.png)](imagenes/personajes/fuego.png)

A single red sprite; its drawing is its own step count (from 0x54D0 by direction, 16 more at 0x54B4): two drawings per direction.

### The egg

[![](imagenes/personajes/huevo_x3.png)](imagenes/personajes/huevo.png)

Whole (70), cracked when it is pushed and its state is not 1 (74, 0x4D8C), and smaller as the enemy comes out of it (B0, B4); the colour 0x0B is set when the round starts (0x418A).

### The pushed block

[![](imagenes/personajes/bloque_x3.png)](imagenes/personajes/bloque.png)

White frame (78) with the green inside (7C).

### The shot

[![](imagenes/personajes/disparo_x3.png)](imagenes/personajes/disparo.png)

Across (B8) and up-down (BC).

### The hero

[![](imagenes/personajes/protagonista_x3.png)](imagenes/personajes/protagonista.png)

Blue body (80 or 8C) and the white details on top: walking, back turned, with the chest open (C0) and the death spin (C4-DC).

## The 56 drawings

All the sprite drawings of the ROM (0x9287, unpacked to 0x3800 by 0x6CB8; the same bytes as the VRAM), in their colour. Those seen in two colours come twice.

[![](imagenes/sprites_x3.png)](imagenes/sprites.png)

| drawing | colour | who puts it on screen |
|---|---|---|
| 0x00 | white | the skull: `calaveras_andan`, 0x5BEC, with 0x08 on top; in the editor, the cursor (another drawing loaded over it, 0xABD3), in all 15 colours |
| 0x04 | — | nobody: no routine asks for it and no instruction loads its number |
| 0x08 | red | the skull's eyes and nose: `calaveras_andan`, 0x5BEC (the pair at 0x5C7F) |
| 0x0C | red | a dragon's fire: `mueve_fuegos`, 0x52EF |
| 0x10 | red | a dragon's fire: `mueve_fuegos`, 0x52EF |
| 0x14 | red | a dragon's fire: `mueve_fuegos`, 0x52EF |
| 0x18 | red | a dragon's fire: `mueve_fuegos`, 0x52EF |
| 0x1C | red | a dragon's fire: `mueve_fuegos`, 0x52EF |
| 0x20 | red | a dragon's fire: `mueve_fuegos`, 0x52EF |
| 0x24 | red | a dragon's fire: `mueve_fuegos`, 0x52EF |
| 0x28 | red | a dragon's fire: `mueve_fuegos`, 0x52EF |
| 0x2C | white | the medusa's ray: `sprite_rayo`, 0x5553 |
| 0x30 | white | the medusa's ray: `sprite_rayo`, 0x5553 |
| 0x34 | red | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x38 | red | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x3C | white | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x40 | red | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x44 | red | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x48 | white | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x4C | red | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x50 | red | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x54 | red | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x58 | white | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x5C | red / white | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x60 | red / white | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x64 | red / white | the red roller walking: `sprite_rodador`, 0x5B76 (table 0x650B) |
| 0x68 | red | the red roller rolling: `rodadores_ruedan`, 0x5A21 |
| 0x6C | red | the red roller rolling, half way between squares: `rodador_entre_casillas`, 0x5A60 |
| 0x70 | light yellow | the egg: pushed (`huevo_empujado`, 0x4D9D), flying (0x52AA, from 0x4C9E and 0x5299) and floating (`huevo_quieto`, 0x4BD7) |
| 0x74 | light yellow | the cracked egg, pushed: `huevo_empujado`, 0x4D8C (when its state is not 1) |
| 0x78 | white | the pushed block, frame and inside: `bloque_empujado`, 0x5E12 |
| 0x7C | green | the pushed block, frame and inside: `bloque_empujado`, 0x5E12 |
| 0x80 | dark blue | the hero's body (two of them, by direction): `sprite_jugador`, 0x43FD |
| 0x84 | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0x88 | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0x8C | dark blue | the hero's body (two of them, by direction): `sprite_jugador`, 0x43FD |
| 0x90 | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0x94 | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0x98 | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0x9C | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0xA0 | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0xA4 | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0xA8 | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0xAC | white | the hero's face, hands and feet walking, over 0x80 or 0x8C: `sprite_jugador`, 0x43FD |
| 0xB0 | light yellow | the egg as the enemy comes out of it (`huevo_choca`, 0x4B7E), in sprite 0x1D |
| 0xB4 | light yellow | the same, from 0x4F49 (`rueda_a_estado_a`), in sprite 0x1D |
| 0xB8 | white | the hero's shot, across and up-down: `mueve_disparo`, 0x5120 |
| 0xBC | white | the hero's shot, across and up-down: `mueve_disparo`, 0x5120 |
| 0xC0 | white | the hero with the chest open, over 0x80 or 0x8C (`ronda_superada`) |
| 0xC4 | white | the hero dying (`muere`), over 0x80/0x8C or over C8, D0 and D8: `sprite_jugador`, 0x43FD |
| 0xC8 | dark blue | the hero's body while dying: `sprite_jugador`, 0x43FD |
| 0xCC | white | the hero dying (`muere`), over 0x80/0x8C or over C8, D0 and D8: `sprite_jugador`, 0x43FD |
| 0xD0 | dark blue | the hero's body while dying: `sprite_jugador`, 0x43FD |
| 0xD4 | white | the hero dying (`muere`), over 0x80/0x8C or over C8, D0 and D8: `sprite_jugador`, 0x43FD |
| 0xD8 | dark blue | the hero's body while dying: `sprite_jugador`, 0x43FD |
| 0xDC | white | the hero dying (`muere`), over 0x80/0x8C or over C8, D0 and D8: `sprite_jugador`, 0x43FD |
