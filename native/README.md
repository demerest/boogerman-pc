# BoogermanRecomp — native PC / Steam Deck port (static recompilation)

Native port of **Boogerman: A Pick and Flick Adventure** (Mega Drive, EU) built
on [segagenesisrecomp](https://github.com/mstan/segagenesisrecomp): the game's
68000 code is **statically recompiled to C** and compiled into a native
executable against a clean-room Genesis runtime (VDP, YM2612, PSG, Z80,
scheduler, SDL2). **No emulator core in the hot path.**

The web port in `../web/` is kept as a reference oracle for validation.

## Status: playable native port (US/EU boot + validated sewers route); M5 platforms in progress

Current state and session log: `docs/ROADMAP.md` (M3 RAM map closed s126,
audio fidelity closed s124/s125). The M2 measurements below are historical.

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
- **Native build + boot:** `build/Release/BoogermanRecomp.exe` runs headless
  and renders the authentic PAL boot screen (`captures/frame_000000.png`);
  a 7200-frame session logged **0 dispatch misses / 0 interpreter-floor
  entries**. The guest then dies in an exception loop at PC=0: the boot
  register-save area (`$FF16F8`, A6 pointer) is never established, the movem
  restore at `$294` loads zeros, and a write through `(A1=0)` bus-errors.
  Divergence window: `$244-$294` (decoder/movem semantics suspect; the
  interpreter shares the decoder and crashes identically). Engine fixes so
  far (bus-ack latency, boot trace, rewind-size guards) are saved in
  `patches/segagenesisrecomp/`. Evidence + next experiments:
  `docs/ROADMAP.md` (M2 blocker), `docs/RAM_MAP.md`.

## Layout

```
native/
├── game.toml               game config (ram_layout placeholders pending RE)
├── .recomp.json            recomp.fyi project metadata (status: exploring)
├── generated/              emitted C (regenerate; never hand-edit)
├── segagenesisrecomp/      framework clone w/ submodules (pinned; see below)
├── reference-top-gear-2/   shipped per-game recomp used as build-layout reference
├── tools/recompiler/       prebuilt GenesisRecomp v0.1.3 (SHA256-verified)
└── docs/ROADMAP.md         feasibility findings + milestones
```

Framework pin: clone of `mstan/segagenesisrecomp` @ HEAD on 2026-11-24
(submodules: m68k-recomp-core `6f705f2`, rbengine `b29bdde`, recomp-net
`2103d5e`, z80-recomp-core `4dfc5fc`, s1disasm `d343882`). Record the exact
commit before shipping; convert to a submodule pin like the reference repo.

## Engine patches (per-game work, kept in THIS repo)

The submodule gitlink stays at the **public upstream base** so a fresh clone
fetches cleanly. The Boogerman engine work (boot-assist, 68K/Z80 lockstep,
immediate bus-ack, `[BOOT-TL]`/`[JOY-TL]`/Z80 traces) is carried as
`segagenesisrecomp.diff` and applied to the submodule with:

```
powershell -File native\apply-engine-patch.ps1
```

Idempotent (skips if already applied). These patches are **never pushed to the
upstream `mstan/segagenesisrecomp` repo** — only this repo is published.

## Regenerate the C

```
native\tools\recompiler\GenesisRecomp.exe "..\Boogerman (E) [!].gen" ^
  --game game.toml --output-dir generated
```

(Or build the recompiler from `segagenesisrecomp/recompiler` with CMake once
the C++ toolchain is installed — see ROADMAP M2.)

## Next milestone (M2) — in progress

Build the runner: VS2022 Build Tools installed (C++ workload; Windows SDK
being added via `--includeRecommended` modify install), SDL2 2.28.5 VC devel
in `external/SDL2-2.28.5/`, minimal `game/boogerman_spec.c` adapter +
`CMakeLists.txt` modeled on `reference-top-gear-2/`. RE findings for the
adapter (vectors, VBlank counter `$FF0288`, routine index `$FF0516`, stack
`$FF0200`, ROM CRC32 `DBC4340C`) are in `docs/RAM_MAP.md`.

Configure + build:

```
cmake -S native -B native/build -G "Visual Studio 17 2022" -A x64 ^
  -DGENESIS_RECOMPILER_EXE=native\tools\recompiler\GenesisRecomp.exe
cmake --build native/build --config Release --parallel
```

Then headless capture and compare boot frames against the web port:

```
native\build\Release\BoogermanRecomp.exe "..\Boogerman (E) [!].gen" ^
  --input-script native\tests\boot-route.txt --capture-out native\captures ^
  --capture-from 500 --capture-to 2400 --capture-every 100 --exit-at-frame 2500
```

Details and the full milestone plan: `docs/ROADMAP.md`.

## Linux / Steam Deck build (s127)

```
sudo apt install build-essential ninja-build cmake git libsdl2-dev
cd native && ./build-linux.sh
gamescope -f -- ./build-linux/BoogermanRecomp_us
```

The engine is cross-platform (POSIX fibers/sockets, SDL2 + optional OpenGL
video); on non-Windows the CMake finds system SDL2 instead of the vendored
VC tree. `build-linux.sh` initializes submodules, applies both engine diffs
idempotently (same semantics as `apply-engine-patch.ps1`), and configures a
separate `build-linux/` Ninja tree so the Windows `build/` tree is untouched.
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
exposure cannot be undone. A public-safe "engine-only" variant (runtime
interpreter build, dump required at play time) is the possible future path
to public releases.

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

Framework + reference: **PolyForm Noncommercial 1.0.0**. Our adapter/config:
same intent (personal, non-commercial). The ROM, generated game code and
Interplay artwork are **not** covered by any project license — keep them local,
never commit or redistribute them.
