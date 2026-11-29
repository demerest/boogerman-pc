#!/bin/bash
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
C=captures-us
L=build-linux/BoogermanEngine
ROM_U="/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"

echo "== UI full sequence =="
GENESIS_LAUNCHER_START_DIR=$PWD/.. \
GENESIS_LAUNCHER_SHOT=$PWD/$C/s136lui \
GENESIS_LAUNCHER_EVENTS=down,a,down,down,down,down,a,down,down,a,down,down,down,down,down,down,a,key:28,b,down,a,right,right,down,a,b,b \
  $L > $C/s136lui.log 2>&1
echo "UI-EXIT=$?"
grep -E "window_scale|fullscreen|key.A = " build-linux/settings.ini | head -4

echo "== launcher Start (paced, bounded 15s) =="
GENESIS_STDERR_LOG=$PWD/$C/s136lplay.log GENESIS_LAUNCHER_TEST_ROM="$ROM_U" GENESIS_LAUNCHER_EVENTS=start \
  timeout 15s $L > $C/s136lplay-out.log 2>&1
echo "PLAY-EXIT=$? (124=timeout expected)"
grep -E "launcher|region" $C/s136lplay.log

echo "== engine f100 census (positional, no env) =="
GENESIS_CYCLE_STATS=1 $L "$ROM_U" --capture-out $PWD/$C/s136lc --capture-to 99 --capture-every 99 > $C/s136lc.log 2>&1
echo "CENSUS-EXIT=$?"
grep -E "CYC-STATS|region" $C/s136lc.log

echo "== full US route =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out $PWD/$C/s136lr --capture-to 13000 --capture-every 13000 > $C/s136lr.log 2>&1
echo "ROUTE-EXIT=$?"
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " $C/s136lr.log | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep DONE $C/s136lr.log
