# The rounds

There are 105 rounds and 10 BONUS rooms. Each picture is the screen at the start of the round, at real size
(256 x 192), **drawn from the ROM**: `tools/pinta_ronda.py` reads the round's bytes and builds the screen the way
the game's own code does (next section), with the cartridge's tiles, colours and sprites. No emulator draws them.

To check them, `tools/coteja_rondas.py` (`make coteja-rondas`) plays the cartridge through from round 1 on our
emulator: in each round the "round cleared" flag (`0xD25B`) is set and the cartridge goes on by itself to the next
one, to the BONUS room after every fifth and to the password screen after each room; the special word is entered
to reach round 101. In the first frame of every round, its name table (32 x 24) and the 256 x 192 picture are
compared with ours: **the 105 rounds and the 10 rooms come out the same, not one tile or pixel apart**.

## How a round is stored

From 0x6D88 to 0x8B97, one after the other: three bytes for the three powers (type in bits 6-7, heart number in
bits 0-5), the hero's square and the chest's square (column in the high nibble, row in the low one), a length
byte (bit 7: the squares go by columns instead of rows) and pairs piece | count - 1 in one byte (bits 3-7 the
piece, bits 0-2 how many more), 121 squares in all. The table at 0x6D56 holds a pointer every five rounds; the
first one is 0xD5F8, the copy in RAM of rounds 1-5, which is why the editor can replace them
(see [The editor](THE-EDITOR.html)).

## How a round is drawn

The same steps as the cartridge, in `tools/pinta_ronda.py`:

1. **The frame** (0x699C): the brick border, the score column and its words (TOP, 1UP, POWER, ROUND, or TIME in
   the BONUS rooms).
2. **Two layers** (0x99E0): each of the 121 square codes is looked up in the piece table at 0xAAD7 (28 entries of
   9 bytes: the code, four tiles for the floor layer and four for the layer above). The hero's and the chest's
   squares take the empty entry; a chest on a block takes the block.
3. **The room** (0x6716): the chest first, then both layers square by square: bridges and arrows from the floor;
   blocks, hearts (0xEC is the heart that gives shots), water (moving water is drawn as still water),
   snakes, skulls, medusas and dragons from the layer above. The rolling enemies are not drawn in the room: they
   are sprites. Each piece is four tiles, with the special shapes of 0x65E6 (water, the brick 0x70, the
   dragons 0xB0, 0xB2, 0xBA...).
4. **The first turn of the loop** (0x4277): in a BONUS room the dragons wake up at once, since there is no chest to
   open (0x54D4); a medusa in the hero's row or column opens its eyes (0x4BDC).
5. **The score column**: the three powers of the round with their number (0x47FD), the round (0x5DAB) and the
   shots (0x5D8D).
6. **The sprites**: the hero (0x98 white and 0x80 blue, 0x43F5) and each rolling enemy looking down (table
   0x650B, 0x5A65). The cartridge writes two sprite tables and swaps them every frame (more than four sprites on
   a line flicker); the picture uses the one at 0x1B80.

## Rounds 1-105

Rounds 101 to 105 are only reached with the special word (see [The passwords](THE-PASSWORDS.html)).

**Rounds 1-5**

[![](imagenes/rondas/ronda_001.png)](imagenes/rondas/ronda_001.png) [![](imagenes/rondas/ronda_002.png)](imagenes/rondas/ronda_002.png) [![](imagenes/rondas/ronda_003.png)](imagenes/rondas/ronda_003.png) [![](imagenes/rondas/ronda_004.png)](imagenes/rondas/ronda_004.png) [![](imagenes/rondas/ronda_005.png)](imagenes/rondas/ronda_005.png)

**Rounds 6-10**

[![](imagenes/rondas/ronda_006.png)](imagenes/rondas/ronda_006.png) [![](imagenes/rondas/ronda_007.png)](imagenes/rondas/ronda_007.png) [![](imagenes/rondas/ronda_008.png)](imagenes/rondas/ronda_008.png) [![](imagenes/rondas/ronda_009.png)](imagenes/rondas/ronda_009.png) [![](imagenes/rondas/ronda_010.png)](imagenes/rondas/ronda_010.png)

**Rounds 11-15**

[![](imagenes/rondas/ronda_011.png)](imagenes/rondas/ronda_011.png) [![](imagenes/rondas/ronda_012.png)](imagenes/rondas/ronda_012.png) [![](imagenes/rondas/ronda_013.png)](imagenes/rondas/ronda_013.png) [![](imagenes/rondas/ronda_014.png)](imagenes/rondas/ronda_014.png) [![](imagenes/rondas/ronda_015.png)](imagenes/rondas/ronda_015.png)

**Rounds 16-20**

[![](imagenes/rondas/ronda_016.png)](imagenes/rondas/ronda_016.png) [![](imagenes/rondas/ronda_017.png)](imagenes/rondas/ronda_017.png) [![](imagenes/rondas/ronda_018.png)](imagenes/rondas/ronda_018.png) [![](imagenes/rondas/ronda_019.png)](imagenes/rondas/ronda_019.png) [![](imagenes/rondas/ronda_020.png)](imagenes/rondas/ronda_020.png)

**Rounds 21-25**

[![](imagenes/rondas/ronda_021.png)](imagenes/rondas/ronda_021.png) [![](imagenes/rondas/ronda_022.png)](imagenes/rondas/ronda_022.png) [![](imagenes/rondas/ronda_023.png)](imagenes/rondas/ronda_023.png) [![](imagenes/rondas/ronda_024.png)](imagenes/rondas/ronda_024.png) [![](imagenes/rondas/ronda_025.png)](imagenes/rondas/ronda_025.png)

**Rounds 26-30**

[![](imagenes/rondas/ronda_026.png)](imagenes/rondas/ronda_026.png) [![](imagenes/rondas/ronda_027.png)](imagenes/rondas/ronda_027.png) [![](imagenes/rondas/ronda_028.png)](imagenes/rondas/ronda_028.png) [![](imagenes/rondas/ronda_029.png)](imagenes/rondas/ronda_029.png) [![](imagenes/rondas/ronda_030.png)](imagenes/rondas/ronda_030.png)

**Rounds 31-35**

[![](imagenes/rondas/ronda_031.png)](imagenes/rondas/ronda_031.png) [![](imagenes/rondas/ronda_032.png)](imagenes/rondas/ronda_032.png) [![](imagenes/rondas/ronda_033.png)](imagenes/rondas/ronda_033.png) [![](imagenes/rondas/ronda_034.png)](imagenes/rondas/ronda_034.png) [![](imagenes/rondas/ronda_035.png)](imagenes/rondas/ronda_035.png)

**Rounds 36-40**

[![](imagenes/rondas/ronda_036.png)](imagenes/rondas/ronda_036.png) [![](imagenes/rondas/ronda_037.png)](imagenes/rondas/ronda_037.png) [![](imagenes/rondas/ronda_038.png)](imagenes/rondas/ronda_038.png) [![](imagenes/rondas/ronda_039.png)](imagenes/rondas/ronda_039.png) [![](imagenes/rondas/ronda_040.png)](imagenes/rondas/ronda_040.png)

**Rounds 41-45**

[![](imagenes/rondas/ronda_041.png)](imagenes/rondas/ronda_041.png) [![](imagenes/rondas/ronda_042.png)](imagenes/rondas/ronda_042.png) [![](imagenes/rondas/ronda_043.png)](imagenes/rondas/ronda_043.png) [![](imagenes/rondas/ronda_044.png)](imagenes/rondas/ronda_044.png) [![](imagenes/rondas/ronda_045.png)](imagenes/rondas/ronda_045.png)

**Rounds 46-50**

[![](imagenes/rondas/ronda_046.png)](imagenes/rondas/ronda_046.png) [![](imagenes/rondas/ronda_047.png)](imagenes/rondas/ronda_047.png) [![](imagenes/rondas/ronda_048.png)](imagenes/rondas/ronda_048.png) [![](imagenes/rondas/ronda_049.png)](imagenes/rondas/ronda_049.png) [![](imagenes/rondas/ronda_050.png)](imagenes/rondas/ronda_050.png)

**Rounds 51-55**

[![](imagenes/rondas/ronda_051.png)](imagenes/rondas/ronda_051.png) [![](imagenes/rondas/ronda_052.png)](imagenes/rondas/ronda_052.png) [![](imagenes/rondas/ronda_053.png)](imagenes/rondas/ronda_053.png) [![](imagenes/rondas/ronda_054.png)](imagenes/rondas/ronda_054.png) [![](imagenes/rondas/ronda_055.png)](imagenes/rondas/ronda_055.png)

**Rounds 56-60**

[![](imagenes/rondas/ronda_056.png)](imagenes/rondas/ronda_056.png) [![](imagenes/rondas/ronda_057.png)](imagenes/rondas/ronda_057.png) [![](imagenes/rondas/ronda_058.png)](imagenes/rondas/ronda_058.png) [![](imagenes/rondas/ronda_059.png)](imagenes/rondas/ronda_059.png) [![](imagenes/rondas/ronda_060.png)](imagenes/rondas/ronda_060.png)

**Rounds 61-65**

[![](imagenes/rondas/ronda_061.png)](imagenes/rondas/ronda_061.png) [![](imagenes/rondas/ronda_062.png)](imagenes/rondas/ronda_062.png) [![](imagenes/rondas/ronda_063.png)](imagenes/rondas/ronda_063.png) [![](imagenes/rondas/ronda_064.png)](imagenes/rondas/ronda_064.png) [![](imagenes/rondas/ronda_065.png)](imagenes/rondas/ronda_065.png)

**Rounds 66-70**

[![](imagenes/rondas/ronda_066.png)](imagenes/rondas/ronda_066.png) [![](imagenes/rondas/ronda_067.png)](imagenes/rondas/ronda_067.png) [![](imagenes/rondas/ronda_068.png)](imagenes/rondas/ronda_068.png) [![](imagenes/rondas/ronda_069.png)](imagenes/rondas/ronda_069.png) [![](imagenes/rondas/ronda_070.png)](imagenes/rondas/ronda_070.png)

**Rounds 71-75**

[![](imagenes/rondas/ronda_071.png)](imagenes/rondas/ronda_071.png) [![](imagenes/rondas/ronda_072.png)](imagenes/rondas/ronda_072.png) [![](imagenes/rondas/ronda_073.png)](imagenes/rondas/ronda_073.png) [![](imagenes/rondas/ronda_074.png)](imagenes/rondas/ronda_074.png) [![](imagenes/rondas/ronda_075.png)](imagenes/rondas/ronda_075.png)

**Rounds 76-80**

[![](imagenes/rondas/ronda_076.png)](imagenes/rondas/ronda_076.png) [![](imagenes/rondas/ronda_077.png)](imagenes/rondas/ronda_077.png) [![](imagenes/rondas/ronda_078.png)](imagenes/rondas/ronda_078.png) [![](imagenes/rondas/ronda_079.png)](imagenes/rondas/ronda_079.png) [![](imagenes/rondas/ronda_080.png)](imagenes/rondas/ronda_080.png)

**Rounds 81-85**

[![](imagenes/rondas/ronda_081.png)](imagenes/rondas/ronda_081.png) [![](imagenes/rondas/ronda_082.png)](imagenes/rondas/ronda_082.png) [![](imagenes/rondas/ronda_083.png)](imagenes/rondas/ronda_083.png) [![](imagenes/rondas/ronda_084.png)](imagenes/rondas/ronda_084.png) [![](imagenes/rondas/ronda_085.png)](imagenes/rondas/ronda_085.png)

**Rounds 86-90**

[![](imagenes/rondas/ronda_086.png)](imagenes/rondas/ronda_086.png) [![](imagenes/rondas/ronda_087.png)](imagenes/rondas/ronda_087.png) [![](imagenes/rondas/ronda_088.png)](imagenes/rondas/ronda_088.png) [![](imagenes/rondas/ronda_089.png)](imagenes/rondas/ronda_089.png) [![](imagenes/rondas/ronda_090.png)](imagenes/rondas/ronda_090.png)

**Rounds 91-95**

[![](imagenes/rondas/ronda_091.png)](imagenes/rondas/ronda_091.png) [![](imagenes/rondas/ronda_092.png)](imagenes/rondas/ronda_092.png) [![](imagenes/rondas/ronda_093.png)](imagenes/rondas/ronda_093.png) [![](imagenes/rondas/ronda_094.png)](imagenes/rondas/ronda_094.png) [![](imagenes/rondas/ronda_095.png)](imagenes/rondas/ronda_095.png)

**Rounds 96-100**

[![](imagenes/rondas/ronda_096.png)](imagenes/rondas/ronda_096.png) [![](imagenes/rondas/ronda_097.png)](imagenes/rondas/ronda_097.png) [![](imagenes/rondas/ronda_098.png)](imagenes/rondas/ronda_098.png) [![](imagenes/rondas/ronda_099.png)](imagenes/rondas/ronda_099.png) [![](imagenes/rondas/ronda_100.png)](imagenes/rondas/ronda_100.png)

**Rounds 101-105**

[![](imagenes/rondas/ronda_101.png)](imagenes/rondas/ronda_101.png) [![](imagenes/rondas/ronda_102.png)](imagenes/rondas/ronda_102.png) [![](imagenes/rondas/ronda_103.png)](imagenes/rondas/ronda_103.png) [![](imagenes/rondas/ronda_104.png)](imagenes/rondas/ronda_104.png) [![](imagenes/rondas/ronda_105.png)](imagenes/rondas/ronda_105.png)


## The BONUS rooms

After round 5n comes BONUS room n (`0xC81C`). The table at 0x6D80 has only four pointers, for rooms 1-5, 6-10,
11-15 and 16-20, and the third and fourth point to the same rooms as the first two: there are 10 different rooms
and rooms 11-20 repeat 1-10.

**Rooms 1-5**

[![](imagenes/rondas/sala_bonus_01.png)](imagenes/rondas/sala_bonus_01.png) [![](imagenes/rondas/sala_bonus_02.png)](imagenes/rondas/sala_bonus_02.png) [![](imagenes/rondas/sala_bonus_03.png)](imagenes/rondas/sala_bonus_03.png) [![](imagenes/rondas/sala_bonus_04.png)](imagenes/rondas/sala_bonus_04.png) [![](imagenes/rondas/sala_bonus_05.png)](imagenes/rondas/sala_bonus_05.png)

**Rooms 6-10**

[![](imagenes/rondas/sala_bonus_06.png)](imagenes/rondas/sala_bonus_06.png) [![](imagenes/rondas/sala_bonus_07.png)](imagenes/rondas/sala_bonus_07.png) [![](imagenes/rondas/sala_bonus_08.png)](imagenes/rondas/sala_bonus_08.png) [![](imagenes/rondas/sala_bonus_09.png)](imagenes/rondas/sala_bonus_09.png) [![](imagenes/rondas/sala_bonus_10.png)](imagenes/rondas/sala_bonus_10.png)

