# Curiosities

## The demo is your last game

While a game is played, the cartridge writes down the controls: each byte holds the direction and the button in
the high half and, in the low half, how many turns they lasted, up to 15 (`graba_demo`, 0x447D, into 0xD2D6). It
also keeps the round and the TYPE (0x4259). Left alone on the title, the demo plays that round with those
controls. Before any game has been played, it plays the factory recording: 68 bytes at 0x4206, in round 86.

Checked on our emulator (`tools/prueba_demo_propia.py`): round 1 played with a few moves, the last life lost and the title
left alone; the demo that follows is round 1, and the hero goes through the same squares, turn by turn, as in the
game.

## The music speeds up

As soon as no heart is left (`0xD1F2` = 0) the sound engine gives the round music an extra step every frame
(0xB799): from then on it plays twice as fast until the round is over. A whole pass goes from 1,896 frames to 949.

## Two PSG registers nobody writes

The engine sends the 14 PSG registers from a copy in RAM (0xDD7C), but nothing in the cartridge ever writes the
bytes for R6 (noise period) and R11 (envelope period), 0xDD82 and 0xDD87: they are whatever the RAM held when the
computer was switched on. In openMSX they are 0xFF, and with that value our PSG matches openMSX's register by
register.

## Sprites that take turns

There are two sprite attribute tables, at 0x1B00 and 0x1B80, and during the game the interrupt switches between
them every frame (`alterna_sprites`, 0x6C96). Every sprite is written to both, but in the second one in a
different order (the table at 0x6478): the MSX shows only four sprites per line, and the ones that do not fit
take turns instead of disappearing.

## The seed is the R register

When a game starts, the random seed is taken from the Z80's refresh register, R, and its negative (0x4123): it
depends on how long the player took to press the button. The four eggs of TYPE B and the BONUS room enemies
depend on it.

## The rounds are packed two ways

Each round can be stored by rows or by columns (bit 7 of its length byte), and the editor tries both and keeps the
shorter one (`empaqueta_mejor`, 0xA3CA). Of the 105 rounds of the cartridge, 47 are stored by columns, and 3 of
the 10 BONUS rooms.

## Rounds 1-5 live in RAM

At start-up 605 bytes from 0x6D88 are copied to 0xD5F8 (0x404F), and the first pointer of the table of rounds
points there. Rounds 1-5 take the first 209 bytes; the rest is room for the editor's five rounds, which can take
more (605 = 5 x 121). That is the trick behind the editor: what it packs into 0xD5F8 is what TYPE A plays.

## The names on the title

The title screen credits F.NAKAMURA, I.OKUYAMA and H.SUGI.
