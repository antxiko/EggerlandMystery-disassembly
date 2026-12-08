# Secrets

## Rounds 101 to 105 and the special word

The password table stops at round 100, but there are 105 rounds. The last five are only played in TYPE A, after
round 100 and its BONUS room, by entering a ten-icon SPECIAL WORD on the password screen (0x6183); wrong, back to
the title. The word is handed out one icon at a time at the end of the BONUS rooms, and only in the rooms where
every enemy has been got rid of. It is all in [The passwords](THE-PASSWORDS.html), with the ten icons.

[![](imagenes/palabra_especial_x2.png)](imagenes/palabra_especial.png)

## Giving up: STOP

A round can be left with no way out (a block pushed into a corner, an egg lost in the water). STOP kills the hero
there and then (`tecla_stop`, 0x55F8), at the price of a life, and the round starts again.

## Ending the game: CTRL

If CTRL is held down when the hero dies, the game ends at once, with no GAME OVER and no countdown, however many
lives are left: the cartridge marks the game as a demo (`0xC819` = 1, 0x612F) and a demo always ends on the title.

Both checked on our emulator (`tools/prueba_stop_ctrl.py`): STOP takes a life and restarts the round; STOP with CTRL goes
straight to the end of the game with three lives left.

## Code nobody calls

Two pieces of code are never reached: no instruction jumps to them and no run of the cartridge (the demo, games,
the editor) goes through them:

- **0x61BE**, 11 bytes: `ld a,c / and 4 / jp nz,0x43F5 / ld a,0x1B / jp 0x652F`. Depending on bit 2 of C it
  draws the hero (`dibuja_jugador`) or takes sprites 0x1B and 0x1C off the screen (`quita_sprite_doble`): a
  blinking hero, made in some other way in the game that remains.
- **0xABF3**, 36 bytes: it adds 0x10 to the byte at 0xD86F and fills with it the colours of characters 0xD0-0xD3
  in the three thirds of the screen (0x2680, 0x2E80 and 0x3680, with FILVRM). Characters 0xD0-0xD3 are the hero's
  face in the editor: this would make it change colour.

And three tails of bytes that nobody reads, after the compressed graphics: 7 at 0x9090, 14 at 0x9279 and 9 at
0x967E. The decompressors stop at their end mark before them.
