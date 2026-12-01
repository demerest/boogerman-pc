# boogerman-pc

Two ports of the owned Boogerman cartridge dumps (`Boogerman (U) [!].gen`
US/NTSC + `Boogerman (E) [!].gen` EU/PAL, local-only):

| Directory | What | Status |
|---|---|---|
| [`web/`](web/README.md) | Browser port framework: Genesis Plus GX WASM core + enhancement shell (shaders, mods, cheats, states, RAM workbench). Double-click `web/index.html`. | Complete, 53/53 tests pass |
| [`native/`](native/README.md) | **Native PC / Steam Deck port** via static recompilation (segagenesisrecomp): 68000 → C → native executable, clean-room hardware runtime. | Playable (US/EU); public engine-only v0.5.0 with launcher, saves, cheats, opt-in widescreen/HD/high-refresh. Plan: `native/docs/ROADMAP.md`; agent rules: `QWEN.md` |

The web port doubles as the validation oracle for the native port.

**Legal:** personal use of your own dump only. Core/framework licenses are
non-commercial; the game is © Interplay. Never redistribute ROMs or generated
game code. See `web/LICENSES.md` and `native/README.md`.
