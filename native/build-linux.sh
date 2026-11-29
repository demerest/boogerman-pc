#!/usr/bin/env bash
# s127: Linux / Steam Deck build recipe (gcc + Ninja + system SDL2).
# Deps (Debian/Ubuntu/SteamOS): build-essential ninja-build cmake git libsdl2-dev
# ROMs stay local: place the owned dumps at the repo root (never committed).
set -euo pipefail
cd "$(dirname "$0")"

for t in gcc g++ ninja cmake git; do
    command -v "$t" >/dev/null 2>&1 || { echo "missing $t (apt: build-essential ninja-build cmake git libsdl2-dev)"; exit 1; }
done
pkg-config --exists sdl2 || { echo "missing SDL2 (apt: libsdl2-dev)"; exit 1; }

# s137: owned dumps enable the ROM-derived profiles; without them CMake
# defaults BOOGERMAN_BUILD_PROFILES=OFF and builds the public-safe engine.
if [ -f "../Boogerman (U) [!].gen" ] && [ -f "../Boogerman (E) [!].gen" ]; then
    echo "owned dumps found - building recomp profiles + engine"
else
    echo "no owned dumps at repo root - engine-only public build (profiles off)"
fi

# Fresh clones initialize submodules here. A shared checkout (Windows via
# /mnt/s) already has them plus the engine patches; resetting it to the base
# gitlink would abort on CRLF worktree "local changes" under Linux git.
if [ ! -f segagenesisrecomp/runner/glue.c ] ||
   [ ! -f segagenesisrecomp/external/rbengine/CMakeLists.txt ] ||
   [ ! -f segagenesisrecomp/external/m68k-recomp-core/CMakeLists.txt ]; then
    git submodule update --init --recursive
fi

# Idempotent engine patches (same semantics as apply-engine-patch.ps1).
# --ignore-whitespace: Windows checkouts are CRLF, the carried diffs LF.
if ! git -C segagenesisrecomp apply --ignore-whitespace --reverse --check "$(pwd)/segagenesisrecomp.diff" 2>/dev/null; then
    git -C segagenesisrecomp apply --ignore-whitespace --check "$(pwd)/segagenesisrecomp.diff"
    git -C segagenesisrecomp apply --ignore-whitespace "$(pwd)/segagenesisrecomp.diff"
    echo "engine patch applied"
fi
core=segagenesisrecomp/external/m68k-recomp-core
if ! git -C "$core" apply --ignore-whitespace --reverse --check "$(pwd)/m68k-recomp-core-pea-rts.diff" 2>/dev/null; then
    git -C "$core" apply --ignore-whitespace --check "$(pwd)/m68k-recomp-core-pea-rts.diff"
    git -C "$core" apply --ignore-whitespace "$(pwd)/m68k-recomp-core-pea-rts.diff"
    echo "core codegen patch applied"
fi

cmake -S . -B build-linux -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build-linux --parallel "$(nproc)"

echo
if [ -f build-linux/BoogermanRecomp_us ]; then
    echo "Built: build-linux/BoogermanRecomp_us build-linux/BoogermanRecomp_eu"
    echo "Deck fullscreen: gamescope -f -- ./build-linux/BoogermanRecomp_us"
fi
echo "Built: build-linux/BoogermanEngine (public-safe; pick your own ROM in the launcher)"
echo "Deck fullscreen: gamescope -f -- ./build-linux/BoogermanEngine"
echo "Headless smoke:  SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy ./build-linux/BoogermanEngine"
