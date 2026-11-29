#!/usr/bin/env bash
# s129: Linux/Steam Deck prebuilt packaging. LOCAL artifact only: the exes
# embed ROM-derived recompiled game code — never commit or publish the tarball.
# Symbol floor verified s129: GLIBC_2.34 / GLIBCXX_3.4 / CXXABI_1.3.9, so the
# WSL-built binaries run on SteamOS (system SDL2/X11/Wayland/Pulse provided).
set -euo pipefail
cd "$(dirname "$0")"

pkg=build/package
stage=$pkg/boogerman-pc-linux64
rm -rf "$stage"
mkdir -p "$stage"

for f in BoogermanRecomp_us BoogermanRecomp_eu; do
    [ -f "build-linux/$f" ] || { echo "missing build-linux/$f - run ./build-linux.sh first"; exit 1; }
    cp "build-linux/$f" "$stage/"
    chmod +x "$stage/$f"
done

cat > "$stage/PLAY.txt" <<'EOF'
BoogermanRecomp - native Linux/Steam Deck port (US/EU) of
Boogerman: A Pick and Flick Adventure
================================================================================

YOUR ROM IS NOT INCLUDED. Place your owned dumps next to the binaries:
  Boogerman (U) [!].gen   (US/NTSC)
  Boogerman (E) [!].gen   (EU/PAL)
Then run ./Play-US.sh or ./Play-EU.sh (or pass the ROM path to the binary).

Steam Deck: copy this folder to your home dir or a microSD card (any ext4 /
exFAT location that keeps the exec bit; on exFAT run "bash Play-US.sh").
Desktop Mode: just run the script. Game Mode: add Play-US.sh (or the binary
with the ROM argument) as a non-Steam game; it runs under gamescope.
Fullscreen on any Linux: gamescope -f -- ./BoogermanRecomp_us "ROM path".

Controls (same as Windows): arrows = d-pad, Z = A (flick), X = B (jump),
C = C (burp), Enter = Start; Tab = turbo. Gamepad plug-and-play: LB quicksave
slot 1, hold RB quickload, Back+R3 rewind browser, Back+RB save-slot browser.
Shift+F1..F9 save slots; hold F1..F9 ~1.5 s to load; F7/F8 browsers;
F11 fullscreen; Esc quit. Saves + settings.ini live next to the binary.

Requirements: x86_64 Linux, glibc >= 2.34, libstdc++ (GLIBCXX_3.4), system
SDL2 (SteamOS ships it). No install, no root needed.

License: framework + adapter PolyForm Noncommercial 1.0.0. The ROM and the
compiled game code inside these binaries are Interplay property - this
tarball is for your personal use; do not redistribute or upload it.
EOF

cat > "$stage/Play-US.sh" <<'EOF'
#!/usr/bin/env bash
cd "$(dirname "$0")"
export GENESIS_Z80_NO_BUS_HALT=1
export GENESIS_WATCHDOG_INSN=400000000
export GENESIS_WATCHDOG_BUS=100000000
export GENESIS_LOCKSTEP=boot
export GENESIS_Z80_FULL_SYNC=1
exec ./BoogermanRecomp_us "./Boogerman (U) [!].gen"
EOF

cat > "$stage/Play-EU.sh" <<'EOF'
#!/usr/bin/env bash
cd "$(dirname "$0")"
export GENESIS_Z80_NO_BUS_HALT=1
export GENESIS_WATCHDOG_INSN=400000000
export GENESIS_WATCHDOG_BUS=100000000
export GENESIS_LOCKSTEP=1
export GENESIS_Z80_FULL_SYNC=1
exec ./BoogermanRecomp_eu "./Boogerman (E) [!].gen"
EOF
chmod +x "$stage/Play-US.sh" "$stage/Play-EU.sh"

tar -czf "$pkg/boogerman-pc-linux64.tar.gz" -C "$pkg" boogerman-pc-linux64
if tar -tzf "$pkg/boogerman-pc-linux64.tar.gz" | grep -Eq '\.gen$|\.wav$|\.bin$|captures|\.input$'; then
    echo "forbidden artifact in tarball"; exit 1
fi
echo "tarball: $pkg/boogerman-pc-linux64.tar.gz"
tar -tzf "$pkg/boogerman-pc-linux64.tar.gz"
