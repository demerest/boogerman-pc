# BoogermanRecomp — native PC / Steam Deck port (static recompilation)

Native port of **Boogerman: A Pick and Flick Adventure** (Mega Drive, EU) built
on [segagenesisrecomp](https://github.com/mstan/segagenesisrecomp): the game's
68000 code is **statically recompiled to C** and compiled into a native
executable against a clean-room Genesis runtime (VDP, YM2612, PSG, Z80,
scheduler, SDL2). **No emulator core in the hot path.**

The web port in `../web/` is kept as a reference oracle for validation.

## Status

Playable native port: US/EU boot + validated 13001-frame route; M6
enhancements complete (widescreen / high refresh / HD redraw — all opt-in,
OFF = pixel-identical); M7 launcher extensions in progress (saves + cheats
done s148, level select s152–s158). Public engine-only release v0.6.0.

Docs: `docs/ROADMAP.md` (current plan, Next Work), `docs/SESSIONS.md`
(numbered evidence log), `docs/HARNESS.md` (build/run/measure rules),
`docs/FEEDBACK.md` (user reports), `docs/RAM_MAP.md` (guest addresses),
`tests/ANCHORS.md` (regression constants). The first-pass measurements
below are historical (s1).

Measured on our dump (`Boogerman (E) [!].gen`, SHA-1
`4fd33eeaf1e804d005793a6e1185122fd7e9a751`, header checksum `DFAE` verified):

- **203 functions discovered statically → 245 after boundary splitting**
- 394 native callgraph edges; emitted as 32 C parts + dispatch + layout +
  cycles TUs (38 files, ~2.86 MB of C) in `generated/`
- 28 dispatch sites: 23 static, 1 hybrid, 4 dynamic-register (runtime
  Tier-3 interpreter fallback covers misses)
- 1 PC-indexed jump table auto-enumerated (25 targets); 6 register-indirect
  JMP sites logged in `generated/boogerman.unresolved_jumptables.log`
- Only **5 unsupported-instruction events**, all from one odd-address
  auto-discovery artifact (`$010001`, now blacklisted)
- **Zero manual reverse-engineering was needed for this pass**
- **Native build + boot (historical — resolved s16/s31/s123):** first
  headless runs rendered the authentic PAL boot screen with **0 dispatch
  misses / 0 interpreter-floor entries**; the boot exception-loop blocker
  was eventually resolved guest-driven by the mature scheduler
  (BOOT_ASSIST retired s123). Evidence: `docs/SESSIONS.md` (M2 boot log),
  `docs/RAM_MAP.md`.

## Layout

```
native/
├── profiles/{us,eu}/       game.toml + spec.c per region (RE-complete)
├── engine/                 Boogerman adapter: video/launcher/cheats + PLAY-public.txt
├── generated/              emitted hybrid C (regenerate; never hand-edit; gitignored)
├── segagenesisrecomp/      framework vendored in-tree (s159; see below)
├── reference-top-gear-2/   shipped per-game recomp used as build-layout reference
├── tools/                  harness: regression batteries, probes, diffs, recompiler/
├── tests/                  ANCHORS.md (regression constants) + boot-route.txt
├── docs/                   ROADMAP / SESSIONS / HARNESS / FEEDBACK / RAM_MAP
└── .recomp.json            recomp.fyi project metadata
```

## Vendored framework (s159)

`segagenesisrecomp/` is a **trimmed in-tree snapshot** of the public upstream
bases — `mstan/segagenesisrecomp` `9907e77f40`, m68k-recomp-core `6f705f2`,
z80-recomp-core `4dfc5fc`, rbengine `b29bdde` — with all Boogerman per-game
engine work (68K/Z80 lockstep, bus-ack, scheduler, traces, level-select
injection, widescreen/HD presentation) already applied. Since s159 it is
ordinary tracked source: **no submodules, no carrier diffs, no patch step**;
a fresh clone builds directly. Edit the vendored code in place and commit it
with the rest of the project.

Upstream is credited in the root `README.md` / `NOTICE.md`; the upstream
LICENSE files travel with the code (PolyForm Noncommercial 1.0.0 for the
engine/cores, MIT for rbengine). **Never push to the upstream repositories** —
only this repo is published. Other-game material (Sonic/Puyo/RKA), upstream
docs/tests/CI and the optional netplay stack were excluded from the snapshot;
the pre-vendoring delta vs upstream is preserved in git history (the retired
`segagenesisrecomp.diff` / `m68k-recomp-core-pea-rts.diff` carriers).

## Regenerate the C

```
native\tools\recompiler\GenesisRecomp.exe "..\Boogerman (E) [!].gen" ^
  --game profiles\eu\game.toml --output-dir generated
```

(Or build the recompiler from `segagenesisrecomp/recompiler` with CMake.
The CMake build regenerates the profiles' C automatically via
`GENESIS_RECOMPILER_EXE`; manual regeneration is rarely needed.)

## Build & run (Windows)

VS2022 Build Tools (C++ workload + Windows SDK); SDL2 2.28.5 VC devel is
vendored by the framework. Targets: `BoogermanEngine` (public-safe
interpreter + launcher, no ROM needed at build time) and
`BoogermanRecomp_us/_eu` (hybrid recomp profiles, auto-enabled when both
owned dumps sit at the repo root). Run modes, env knobs, and pitfalls:
`docs/HARNESS.md`.

Configure + build:

```
cmake -S native -B native/build -G "Visual Studio 17 2022" -A x64 ^
  -DGENESIS_RECOMPILER_EXE=native\tools\recompiler\GenesisRecomp.exe
cmake --build native/build --config Release --parallel
```

Regression battery (parity anchors, ~5-10 min; constants in `tests/ANCHORS.md`):

```
powershell -NoProfile -ExecutionPolicy Bypass -File native\tools\regression-win.ps1
```

Play: `BoogermanRecomp-US.bat` (hybrid), `BoogermanReplay-US.bat` (proven
route auto-play), or `build\Release\BoogermanEngine.exe` (launcher).
Current plan: `docs/ROADMAP.md`.

## Linux / Steam Deck build (s127)

```
sudo apt install build-essential ninja-build cmake git libsdl2-dev
cd native && ./build-linux.sh
gamescope -f -- ./build-linux/BoogermanRecomp_us
```

The engine is cross-platform (POSIX fibers/sockets, SDL2 + optional OpenGL
video); on non-Windows the CMake finds system SDL2 instead of the vendored
VC tree. `build-linux.sh` configures a separate `build-linux/` Ninja tree so
the Windows `build/` tree is untouched (the framework is vendored in-tree
since s159 — no submodule or patch steps).
ROMs and generated C stay local (gitignored) — a remote CI cannot build the
game without them. Headless parity runs use
`SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy`
(the dummy video driver has no render driver of its own). Verified s128 on
WSL2 Ubuntu (gcc 15): US f100 census and EU f2024 commit marker byte-identical
to the Windows build.

Prebuilt Deck test (s129): `bash ./package-release-linux.sh` (in WSL) stages
`build/package/boogerman-pc-linux64.tar.gz` — both binaries, Play-US/EU.sh,
PLAY.txt. The WSL binaries' symbol floor is GLIBC_2.34 / GLIBCXX_3.4 /
CXXABI_1.3.9 (`readelf -V`), below SteamOS's libraries, and SteamOS ships the
needed SDL2/X11/Wayland/Pulse — so the tarball runs on the Deck without an
on-device build. Copy it plus your owned ROMs to the Deck (home or microSD),
extract, `./Play-US.sh`; in Game Mode add the script as a non-Steam game.
Local artifact only — never publish.

## Controls, save states, release packaging (s128)

Audited against the engine runner (`input_map.c`, `gamepad.c`,
`local_states.c`, `main.c`); all of it is wired into our build already.

- **Keyboard P1:** arrows = d-pad, `Z` = A (flick), `X` = B (jump), `C` = C
  (burp), `Enter` = Start; 6-button extras `A/S/D/Backspace` = X/Y/Z/Mode;
  `Tab` = turbo. P2 is opt-in (right-hand I/K/J/L set) via `settings.ini`.
- **Gamepad:** plug-and-play, layered OR on top of the keyboard (Xbox /
  PlayStation / Switch Pro via SDL's controller DB). D-pad + face buttons
  (Genesis B on face-bottom, A on face-right); `LB` quicksave slot 1, hold
  `RB` quickload, `Back+R3` rewind browser, `Back+RB` save-slot browser,
  `Back/View` turbo. Bindings, deadzone and 3/6-button mode are rebindable
  per player in `settings.ini` next to the exe.
- **Save states:** `Shift+F1..F9` save slots 1..9; hold `F1..F9` ~1.5 s to
  load; `F7` save-slot browser, `F8` rewind browser (arrows/Enter, Esc
  cancels). Saves (`native_save_N.bin`) and `settings.ini` live next to the
  exe. `F11`/`Alt+Enter` fullscreen; `Esc` quits (this build has no launcher
  UI); `F12` dumps the dev sound/chip trace rings.
- **Windows release zip:** `powershell -File native\package-release.ps1`
  stages `build/package/boogerman-pc-win64.zip` (both exes, SDL2.dll,
  Play-US/EU.bat, PLAY.txt; bsdtar so entries use forward slashes). The zip
  embeds ROM-derived compiled game code: **local personal use only — never
  commit, upload or redistribute it.**

## Releases (s130)

Prebuilt packages are published as release assets of the **private** repo
`demerest/boogerman-pc-releases` (v0.1.0 = s129 builds): sign in as demerest
on any device and download from its Releases page. Private by decision: the
binaries embed ROM-derived compiled game code, so public redistribution is
off the table (the bloodborne_pc precedent distributes an engine that loads
the dump at runtime; ours bakes the translated code in). Assets can be
re-uploaded to a public repo later if the decision changes; prior public
exposure cannot be undone. Since s137 the public-safe **engine-only** build
(`BoogermanEngine`, runtime interpreter + launcher, dump required at play
time) IS published: public repo releases v0.2.0 (s137), v0.3.0 (s143),
v0.4.0 (s146), v0.5.0 (s148). Package it with `package-public.ps1` /
`package-public-linux.sh` (forbidden-artifact gate enforced).

s132: user Deck test found US perfect but EU black-screened (audio only).
Root cause: the s51 EU V-int service-stub discovery seeds were 8 bytes early,
leaving the per-vblank palette/sprite DMA as interior-label no-ops. Corrected
seeds (`profiles/eu/game.toml`) restore the service; EU now renders the
attract mode. A background-plane art-load residual remains
(`docs/ROADMAP.md` s132). US anchors + full route re-verified exact on
Windows and Linux.

s133: user re-test confirmed EU visual/playability correct (PC + Deck,
Level 1 → sewers → Level 1 → Level 2) but audio still interrupted periodically.
Root cause: the per-tick audio drain advanced a fixed NTSC wall-frame of chip
cycles even on PAL, so each ~20.1 ms PAL frame carried only ~16.7 ms of audio;
the DRC bridge's ±0.5% servo cannot absorb that deficit and stall-concealment
looped recent audio (the heard stutter). The drain is now region-aware
(`sim_step.c`, PAL = master/49.7015), giving 4501 PSG samples/frame on EU and
a healthy delivery ring; US unchanged. Anchors + full US route re-verified
exact on Windows and Linux (`docs/ROADMAP.md` s133).

## License

Whole project: **PolyForm Noncommercial 1.0.0** (root `LICENSE`), matching the
vendored framework's license; attribution and the component inventory live in
the root `NOTICE.md` (framework/cores (c) Matthew Stan, rbengine MIT, SDL2
zlib, ymfm BSD-3, superzazu MIT, clowncommon ISC, minicoro Unlicense/MIT-0,
xxHash BSD-2, tomlc99 MIT). The ROM, generated game code and Interplay artwork
are **not** covered by any project license — keep them local, never commit or
redistribute them.
