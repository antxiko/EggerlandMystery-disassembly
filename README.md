# Eggerland Mystery - commented disassembly

*(También [en castellano](README.es.md).)*

The commented disassembly of **Eggerland Mystery** (HAL Laboratory, 1985) for MSX: a 32 KB cartridge without mapper, header at 0x4000.

- **100%** of the binary explained: 17,215 bytes of code and 15,553 of named data, not one byte unassigned.
- **40.5%** of the listing commented, 1,087 routines and labels, none below 10% comments.
- The listing rebuilds the 32 KB dump **byte for byte** (`make verify`).
- The 105 rounds and the 10 BONUS rooms are drawn from the ROM with the game's own steps (`tools/pinta_ronda.py`), and come out identical, tile and pixel, to the running cartridge (`make coteja-rondas`).
- The other eleven screens (title, menu, passwords, GAME OVER, the editor) are also drawn from the ROM (`tools/pinta_pantallas.py`) and checked against the cartridge running on a Z80 written in Python and against openMSX: 0 different pixels. The demo GIF is played by the game's routines turned into Python (`tools/motor_demo.py`) and checked against the cartridge and openMSX; the characters' sprite colours are read from the code (`tools/sprites_rom.py`); the six tunes are checked against openMSX's PSG.
- Rounds 101 to 105 behind a ten-icon special word, handed out one icon at a time by the BONUS rooms cleared of enemies.

The site: <https://antxiko.github.io/EggerlandMystery-disassembly/>
(in Spanish: <https://antxiko.github.io/EggerlandMystery-disassembly/es/>).

## Rebuilding it

The ROM image is not distributed. Put yours in the root as `eggerland.rom` (GoodMSX's `[!]` dump, sha1 `e49f66e8...`) and run `make`. Details in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to HAL Laboratory and its rights holders. The `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
