# Notices and attribution — boogerman-pc

This project is licensed under the **PolyForm Noncommercial License 1.0.0**
(see `LICENSE`). Noncommercial hobby/personal use only; commercial use of the
vendored framework requires a separate license from its author
(https://1379.tech).

## Vendored framework (s159, 2026-12-02)

`native/segagenesisrecomp/` is a trimmed in-tree snapshot of the public
upstream repositories below, with the Boogerman per-game engine work applied.
It was previously carried as git submodules + carrier diffs; since s159 it is
ordinary tracked source. The upstream LICENSE files travel with the code.

| Component | Upstream | Snapshot base | Author / copyright | License |
|---|---|---|---|---|
| segagenesisrecomp (engine/runner/recompiler) | github.com/mstan/segagenesisrecomp | `9907e77f40` | Copyright (c) 2026 Matthew Stan | PolyForm Noncommercial 1.0.0 (`LICENSE.md`, `LICENSE-recompiler`) |
| m68k-recomp-core | github.com/mstan/m68k-recomp-core | `6f705f2` | Copyright (c) 2026 Matthew Stan | PolyForm Noncommercial 1.0.0 (`LICENSE`) |
| z80-recomp-core | github.com/mstan/z80-recomp-core | `4dfc5fc` | Copyright (c) 2026 Matthew Stan | PolyForm Noncommercial 1.0.0 (`LICENSE`) |
| rbengine (local rewind) | github.com/RetroPortingToolKit/rbengine | `b29bdde` | retcomm-rbengine contributors | MIT (`LICENSE`) |

Excluded from the snapshot (not redistributed here): other-game material
(`sonicthehedgehog/` incl. the Sonic 1 disassembly, `puyo/`, `rka/`), upstream
`docs/`, `tests/`, `.github/`, `release/`, `scratch/`, `ghidra/`,
`external/recomp-net/` (netplay option OFF), upstream `tools/` except
`replay_diagnostic.py`, SDL2 x86 libs and the redundant SDL2-VC.zip.

## Third-party components inside the vendored tree

Permissive components retain their own license files in place; the full
inventory is `native/segagenesisrecomp/THIRD-PARTY-LICENSES.md`:

- **SDL2 2.28.5** — zlib (`runner/external/SDL2/SDL2-2.28.5/COPYING.txt`)
- **ymfm** — BSD-3-Clause (`runner/external/ymfm/LICENSE`)
- **superzazu/z80** — MIT (`runner/external/superzazu/LICENSE`)
- **clowncommon** — ISC (`runner/external/clowncommon/LICENCE.txt`)
- **minicoro** — Unlicense OR MIT-0, embedded LuaCoco MIT notice (`runner/external/minicoro/LICENSE`)
- **xxHash v0.8.3** — BSD-2-Clause (`runner/external/xxhash/`)
- **tomlc99** — MIT (notice embedded in `recompiler/src/toml.{c,h}`)
- **ares Mega-CD device algorithms** — ISC (`runner/cd/ARES-LICENSE.txt`)
- **ShadowVerifier / color-science core** — MIT OR Apache-2.0 (see THIRD-PARTY-LICENSES.md)

## Game material

Boogerman: A Pick and Flick Adventure is (c) Interplay. The cartridge dumps,
statically recompiled game C, captures and save states are **local-only** and
are never committed or redistributed by this repository (see `.gitignore`
and `QWEN.md`). No project license grants any rights to third-party game
code or artwork.
