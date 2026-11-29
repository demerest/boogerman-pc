#!/bin/bash
# s138 Linux verification: launcher widescreen toggle, census off/on,
# EU anchor off/on, full US route off/on (8 markers). Headless dummy SDL.
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
L=build-linux/BoogermanEngine
ROM_U="/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"
ROM_E="/mnt/s/home/dev/boogerman-pc/Boogerman (E) [!].gen"
CAP=captures-us

echo "== UI autotest (widescreen toggle) =="
rm -f build-linux/settings.ini
GENESIS_LAUNCHER_START_DIR="$PWD/.." \
GENESIS_LAUNCHER_EVENTS=down,a,down,down,down,down,a,down,down,down,a,right,right,down,a,down,down,down,a,down,down,left,left,down,a,b,down,a \
  $L >"$CAP/s138lui.log" 2>&1
grep -E "window_scale|fullscreen|widescreen|frequency|skip_launcher" build-linux/settings.ini | head -6
# reset: the UI test leaves widescreen=1, which would arm the gate in the
# "OFF" runs below (settings.ini arms without the env).
rm -f build-linux/settings.ini

echo "== engine f100 census OFF (tap 286) =="
GENESIS_CYCLE_STATS=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 \
  $L "$ROM_U" --capture-out /tmp/s138c0 --capture-to 99 --capture-every 99 >"$CAP/s138lc0.log" 2>&1
grep "CYC-STATS" "$CAP/s138lc0.log"
echo "== engine f100 census ON =="
GENESIS_CYCLE_STATS=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 GENESIS_WIDESCREEN=1 \
  $L "$ROM_U" --capture-out /tmp/s138c1 --capture-to 99 --capture-every 99 >"$CAP/s138lc1.log" 2>&1
grep -E "CYC-STATS|VIDEO-WIDESCREEN" "$CAP/s138lc1.log"

echo "== EU f2024 OFF =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 \
  $L "$ROM_E" --capture-out /tmp/s138e0 --capture-to 2024 --capture-every 2024 >"$CAP/s138le0.log" 2>&1
grep "f=2024" "$CAP/s138le0.log"
echo "== EU f2024 ON =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 GENESIS_WIDESCREEN=1 \
  $L "$ROM_E" --capture-out /tmp/s138e1 --capture-to 2024 --capture-every 2024 >"$CAP/s138le1.log" 2>&1
grep "f=2024" "$CAP/s138le1.log"

echo "== full US route OFF =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s138r0 --capture-to 13000 --capture-every 13000 >"$CAP/s138lr0.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s138lr0.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep DONE "$CAP/s138lr0.log"
echo "== full US route ON =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_WIDESCREEN=1 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s138r1 --capture-to 13000 --capture-every 13000 >"$CAP/s138lr1.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s138lr1.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep DONE "$CAP/s138lr1.log"
echo "== s138 linux done =="