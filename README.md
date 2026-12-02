# boogerman-pc

Two ports of the owned Boogerman cartridge dumps (`Boogerman (U) [!].gen`
US/NTSC + `Boogerman (E) [!].gen` EU/PAL, local-only):

| Directory | What | Status |
|---|---|---|
| [`web/`](web/README.md) | Browser port framework: Genesis Plus GX WASM core + enhancement shell (shaders, mods, cheats, states, RAM workbench). Double-click `web/index.html`. | Complete, 53/53 tests pass |
| [`native/`](native/README.md) | **Native PC / Steam Deck port** via static recompilation (segagenesisrecomp): 68000 → C → native executable, clean-room hardware runtime. | Playable (US/EU); public engine-only v0.6.0 with launcher, saves, cheats, level select, opt-in widescreen/HD/high-refresh. Plan: `native/docs/ROADMAP.md`; agent rules: `QWEN.md` |

The web port doubles as the validation oracle for the native port.

## Credits & licenses

The native port is built on **[segagenesisrecomp](https://github.com/mstan/segagenesisrecomp)
by Matthew Stan** — the Genesis static-recompilation framework (68000→C
recompiler, clean-room VDP/YM2612/PSG/Z80 runtime, SDL2 runner). Since s159 a
trimmed snapshot of the framework and its cores is **vendored in-tree** at
`native/segagenesisrecomp/` (upstream bases `9907e77f40` / m68k-recomp-core
`6f705f2`), with the Boogerman per-game work applied; the upstream LICENSE
files travel with the code. Local rewind uses
**[rbengine](https://github.com/RetroPortingToolKit/rbengine)** (MIT,
retcomm-rbengine contributors). Further permissive components (SDL2 zlib,
ymfm BSD-3, superzazu/z80 MIT, clowncommon ISC, minicoro, xxHash BSD-2,
tomlc99 MIT) are inventoried in
[`native/segagenesisrecomp/THIRD-PARTY-LICENSES.md`](native/segagenesisrecomp/THIRD-PARTY-LICENSES.md).
Full attribution: [`NOTICE.md`](NOTICE.md).

**Legal:** this project is **PolyForm Noncommercial 1.0.0** ([`LICENSE`](LICENSE))
— personal/hobby, non-commercial use only; commercial use of the framework
needs a separate license from its author (https://1379.tech). Personal use of
your own dump only; the game is © Interplay. Never redistribute ROMs or
generated game code. See also `web/LICENSES.md` and `native/README.md`.
