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

# s159: the framework is vendored in-tree (segagenesisrecomp/ = trimmed snapshot
# of the public upstream bases with all Boogerman engine work applied). No
# submodule init or patch steps; edit the vendored sources directly.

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
