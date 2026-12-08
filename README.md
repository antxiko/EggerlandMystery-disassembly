# Eggerland Mystery - commented disassembly

*(También [en castellano](README.es.md).)*

The commented disassembly of **Eggerland Mystery** (HAL Laboratory, 1985) for MSX: a 32 KB cartridge without mapper, header at 0x4000.

- **100%** of the binary explained: 17,215 bytes of code and 15,553 of named data, not one byte unassigned.
- **40.5%** of the listing commented, 1,087 routines and labels, none below 10% comments.
- The listing rebuilds the 32 KB dump **byte for byte** (`make verify`).
- Every picture comes from running the cartridge on a Z80 written in Python (`make imagenes`): the 105 rounds and the 10 BONUS rooms as the cartridge draws them, the screens and the demo checked against openMSX, and the six tunes against its PSG.
- Rounds 101 to 105 behind a ten-icon special word, handed out one icon at a time by the BONUS rooms cleared of enemies.

The site: <https://antxiko.github.io/EggerlandMystery-disassembly/>
(in Spanish: <https://antxiko.github.io/EggerlandMystery-disassembly/es/>).

## Rebuilding it

The ROM image is not distributed. Put yours in the root as `eggerland.rom` (GoodMSX's `[!]` dump, sha1 `e49f66e8...`) and run `make`. Details in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to HAL Laboratory and its rights holders. The `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
