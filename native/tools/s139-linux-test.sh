#!/bin/bash
# s139 Linux verification: census off/on, EU anchor off/on, full US route
# off/on (8 markers) with the 8 cull sites live; OFF route framebuffer hash
# printed for cross-check vs the Win s139r0 baseline. Headless dummy SDL.
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
L=build-linux/BoogermanEngine
ROM_U="/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"
ROM_E="/mnt/s/home/dev/boogerman-pc/Boogerman (E) [!].gen"
CAP=captures-us

echo "== engine f100 census OFF =="
rm -f build-linux/settings.ini
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --capture-out /tmp/s139c0 --capture-to 99 --capture-every 99 >"$CAP/s139lc0.log" 2>&1
grep -E "CYC-STATS|v0286" "$CAP/s139lc0.log"
echo "== engine f100 census ON =="
GENESIS_CYCLE_STATS=1 GENESIS_WIDESCREEN=1 \
  $L "$ROM_U" --capture-out /tmp/s139c1 --capture-to 99 --capture-every 99 >"$CAP/s139lc1.log" 2>&1
grep -E "CYC-STATS|v0286" "$CAP/s139lc1.log"

echo "== EU f2024 OFF =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 \
  $L "$ROM_E" --capture-out /tmp/s139e0 --capture-to 2024 --capture-every 2024 >"$CAP/s139le0.log" 2>&1
grep "f=2024" "$CAP/s139le0.log"
echo "== EU f2024 ON =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 GENESIS_WIDESCREEN=1 \
  $L "$ROM_E" --capture-out /tmp/s139e1 --capture-to 2024 --capture-every 2024 >"$CAP/s139le1.log" 2>&1
grep "f=2024" "$CAP/s139le1.log"

echo "== full US route OFF =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s139r0 --capture-to 13000 --capture-every 13000 >"$CAP/s139lr0.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s139lr0.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep DONE "$CAP/s139lr0.log"
sha256sum /tmp/s139r0/frame_000001.png
echo "== full US route ON =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_WIDESCREEN=1 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s139r1 --capture-to 13000 --capture-every 2600 >"$CAP/s139lr1.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s139lr1.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep DONE "$CAP/s139lr1.log"
echo "== s139 linux done =="