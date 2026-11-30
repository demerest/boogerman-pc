#!/bin/bash
# s146 release v0.4.0 Linux battery: extracted public tarball (fresh default
# census, HD=2 fallback, OFF route hash) + fresh-clone-built Linux census.
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
A=../.qwen/tmp/s146assets-linux
mkdir -p "$A"
tar -xzf build/package-public/boogerman-engine-linux64.tar.gz -C "$A"
L=$A/boogerman-engine-linux64/BoogermanEngine
ROM_U="/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"
CAP=captures-us
rm -f "$A/boogerman-engine-linux64/settings.ini"

echo "== extracted tarball f100 fresh: census EXACT, no WS/HD receipts =="
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --capture-out /tmp/s146c0 --capture-to 99 --capture-every 99 >"$CAP/s146l0.log" 2>&1
grep -E "CYC-STATS|HD_GPU|BOOGERMAN-VIDEO" "$CAP/s146l0.log"
echo "== extracted tarball f100 HD=2 (dummy => native fallback) =="
printf '[video]\ninternal_scale = 2\n' > "$A/boogerman-engine-linux64/settings.ini"
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --capture-out /tmp/s146c1 --capture-to 99 --capture-every 99 >"$CAP/s146l1.log" 2>&1
grep -E "CYC-STATS|HD_GPU" "$CAP/s146l1.log"
rm -f "$A/boogerman-engine-linux64/settings.ini"
echo "== extracted tarball route OFF full: markers + RUN_DONE + hash =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s146r0 --capture-to 13000 --capture-every 13000 >"$CAP/s146lr0.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s146lr0.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep -E "RUN_DONE" "$CAP/s146lr0.log"
sha256sum /tmp/s146r0/frame_000001.png
echo "expect 85be2764c27d4739171ce46a0036363f074d34dc4c8bc03b041aee5a3227978c"
echo "== fresh-clone-built linux f100 fresh census =="
CL=../.qwen/tmp/s146clone/native/build-linux/BoogermanEngine
GENESIS_CYCLE_STATS=1 \
  $CL "$ROM_U" --capture-out /tmp/s146cl --capture-to 99 --capture-every 99 >"$CAP/s146lcl.log" 2>&1
grep -E "CYC-STATS|HD_GPU|BOOGERMAN-VIDEO" "$CAP/s146lcl.log"
echo "== s146 linux battery done =="