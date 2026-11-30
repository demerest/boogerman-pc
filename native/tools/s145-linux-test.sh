#!/bin/bash
# s145 Linux verification (headless dummy => HD GPU unavailable, native kept):
# default-off census, HD=2 census/route/EU anchors EXACT + f13000 hash vs the
# cross-platform s138 baseline + RUN_DONE, launcher HD row persistence,
# settings-only arming. GPU qualification runs on Win (s145-win-gl.ps1).
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
L=build-linux/BoogermanEngine
ROM_U="/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"
ROM_E="/mnt/s/home/dev/boogerman-pc/Boogerman (E) [!].gen"
CAP=captures-us

echo "== engine f100 fresh (no settings): HD off, no HD receipt =="
rm -f build-linux/settings.ini
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --capture-out /tmp/s145c0 --capture-to 99 --capture-every 99 >"$CAP/s145lc0.log" 2>&1
grep -E "CYC-STATS|HD_GPU" "$CAP/s145lc0.log"
echo "== engine f100 HD=2 via settings.ini (dummy => native fallback) =="
printf '[video]\ninternal_scale = 2\n' > build-linux/settings.ini
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --capture-out /tmp/s145c1 --capture-to 99 --capture-every 99 >"$CAP/s145lc1.log" 2>&1
grep -E "CYC-STATS|HD_GPU" "$CAP/s145lc1.log"
echo "== engine route HD=2 full: markers + RUN_DONE + hash =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s145r0 --capture-to 13000 --capture-every 13000 >"$CAP/s145lr0.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s145lr0.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep -E "RUN_DONE" "$CAP/s145lr0.log"
sha256sum /tmp/s145r0/frame_000001.png
echo "expect 85be2764c27d4739171ce46a0036363f074d34dc4c8bc03b041aee5a3227978c"
echo "== engine f100 HD=2 + WS=1 (adapter owns rows => HD gate skips) =="
GENESIS_CYCLE_STATS=1 GENESIS_WIDESCREEN=1 \
  $L "$ROM_U" --capture-out /tmp/s145c2 --capture-to 99 --capture-every 99 >"$CAP/s145lc2.log" 2>&1
grep -E "CYC-STATS|BOOGERMAN-VIDEO|HD_GPU" "$CAP/s145lc2.log"
rm -f build-linux/settings.ini

echo "== EU f2024 HD=2 =="
printf '[video]\ninternal_scale = 2\n' > build-linux/settings.ini
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 \
  $L "$ROM_E" --capture-out /tmp/s145e0 --capture-to 2024 --capture-every 2024 >"$CAP/s145le0.log" 2>&1
grep -E "f=2024|HD_GPU" "$CAP/s145le0.log"
rm -f build-linux/settings.ini

echo "== launcher UI: HD row right => 2X, persist =="
GENESIS_LAUNCHER_START_DIR=/mnt/s/home/dev/boogerman-pc \
GENESIS_LAUNCHER_EVENTS='down,down,down,a,down,down,down,down,down,down,right,b,down,a' \
  $L >"$CAP/s145lui.log" 2>&1
grep -E "internal_scale" build-linux/settings.ini
echo "== settings-only HD=2 (paced): census EXACT + native fallback =="
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --no-launcher --max-frames 100 >"$CAP/s145ls0.log" 2>&1
grep -E "CYC-STATS|HD_GPU" "$CAP/s145ls0.log"
rm -f build-linux/settings.ini
echo "== s145 linux done =="