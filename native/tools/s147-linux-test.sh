#!/bin/bash
# s147 deferred-2d Linux battery (working-tree build-linux binaries):
# OFF census + route hash byte-identical, WS-on 400px census/route guest-exact,
# BV dbg1 center self-check 0/320, EU anchor WS on.
set -u
R=/mnt/s/home/dev/boogerman-pc
E=$R/native/build-linux/BoogermanEngine
U="$R/Boogerman (U) [!].gen"
V="$R/Boogerman (E) [!].gen"
CAP=$R/native/captures-us
INP=$R/native/tools/replay-best.input
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
cd "$R/native" || exit 1

echo "== linux f100 fresh OFF census =="
GENESIS_CYCLE_STATS=1 "$E" "$U" --capture-out "$CAP/s147lc0" --capture-to 99 --capture-every 99 > "$CAP/s147lc0.log" 2>&1
grep -E 'CYC-STATS|v0286=|BOOGERMAN-VIDEO' "$CAP/s147lc0.log"

echo "== linux route OFF: markers + RUN_DONE + f13000 sha =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s147lr0" --capture-to 13000 --capture-every 13000 > "$CAP/s147lr0.log" 2>&1
grep -E 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' "$CAP/s147lr0.log"
grep 'RUN_DONE' "$CAP/s147lr0.log"
sha256sum "$CAP/s147lr0/frame_000001.png"
echo "expect 85be2764c27d4739171ce46a0036363f074d34dc4c8bc03b041aee5a3227978c"

echo "== linux f100 WS on: 400px receipt + census =="
GENESIS_WIDESCREEN=1 GENESIS_CYCLE_STATS=1 "$E" "$U" --capture-out "$CAP/s147lc1" --capture-to 99 --capture-every 99 > "$CAP/s147lc1.log" 2>&1
grep -E 'CYC-STATS|v0286=|BOOGERMAN-VIDEO' "$CAP/s147lc1.log"

echo "== linux route WS on: markers + RUN_DONE =="
GENESIS_WIDESCREEN=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s147lr1" --capture-to 13000 --capture-every 13000 > "$CAP/s147lr1.log" 2>&1
grep -E 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' "$CAP/s147lr1.log"
grep 'RUN_DONE' "$CAP/s147lr1.log"

echo "== linux WS on dbg1 self-check =="
GENESIS_WIDESCREEN=1 GENESIS_BV_DEBUG=1 "$E" "$U" --input-script "$INP" --capture-out "$CAP/s147lbv" --capture-to 13000 --capture-every 13000 > "$CAP/s147lbv.log" 2>&1
grep 'om=0 cp=0 rp=0 sw=0' "$CAP/s147lbv.log"

echo "== linux EU f2024 WS on =="
GENESIS_WIDESCREEN=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 \
  "$E" "$V" --capture-out "$CAP/s147le1" --capture-to 2024 --capture-every 2024 > "$CAP/s147le1.log" 2>&1
grep 'f=2024' "$CAP/s147le1.log"
echo "== s147 linux battery done =="
