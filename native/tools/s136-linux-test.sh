#!/bin/bash
# s136 Linux verification: launcher UI autotest, launcher-boot census,
# EU anchor, full US route. Headless (dummy SDL), turbo via capture flags.
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
L=build-linux/BoogermanEngine
ROM_U="/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"
ROM_E="/mnt/s/home/dev/boogerman-pc/Boogerman (E) [!].gen"

echo "== UI autotest =="
GENESIS_LAUNCHER_SHOT=/tmp/s136lui \
GENESIS_LAUNCHER_EVENTS=down,a,a,a,down,down,down,down,a,down,down,a,down,down,down,down,down,down,a,key:28,b,down,a,right,right,down,a,b,b \
  $L >/tmp/s136lui.log 2>&1
grep -E "window_scale|key.A = " build-linux/settings.ini | head -3

echo "== launcher-boot US f100 census (no env) =="
GENESIS_CYCLE_STATS=1 GENESIS_LAUNCHER_TEST_ROM="$ROM_U" GENESIS_LAUNCHER_EVENTS=start \
  $L --capture-out /tmp/s136lc --capture-to 99 --capture-every 99 >/tmp/s136lc.log 2>&1
grep "CYC-STATS" /tmp/s136lc.log

echo "== EU f2024 anchor =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 \
  $L "$ROM_E" --capture-out /tmp/s136le --capture-to 2024 --capture-every 2024 >/tmp/s136le.log 2>&1
grep "f=2024" /tmp/s136le.log

echo "== full US route 8 markers =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s136lr --capture-to 13000 >/tmp/s136lr.log 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " /tmp/s136lr.log | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep DONE /tmp/s136lr.log
