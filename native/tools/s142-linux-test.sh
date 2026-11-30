#!/bin/bash
# s142 Linux verification: census off/on, EU anchor off/on, full US route
# off/on (8 markers) with DEFAULT-ON BG synthesis; OFF route framebuffer hash
# for cross-check vs the Win s142r0 baseline; BV self-check receipt on the ON
# route; ON visuals f6500/f10400/f13000; hybrid US ON; launcher persistence.
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
L=build-linux/BoogermanEngine
HU=build-linux/BoogermanRecomp_us
ROM_U="/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"
ROM_E="/mnt/s/home/dev/boogerman-pc/Boogerman (E) [!].gen"
CAP=captures-us

echo "== engine f100 census OFF =="
rm -f build-linux/settings.ini
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --capture-out /tmp/s142c0 --capture-to 99 --capture-every 99 >"$CAP/s142lc0.log" 2>&1
grep -E "CYC-STATS|v0286" "$CAP/s142lc0.log"
echo "== engine f100 census ON (default synthesis) =="
GENESIS_CYCLE_STATS=1 GENESIS_WIDESCREEN=1 \
  $L "$ROM_U" --capture-out /tmp/s142c1 --capture-to 99 --capture-every 99 >"$CAP/s142lc1.log" 2>&1
grep -E "CYC-STATS|v0286|BOOGERMAN-VIDEO" "$CAP/s142lc1.log"

echo "== EU f2024 OFF =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 \
  $L "$ROM_E" --capture-out /tmp/s142e0 --capture-to 2024 --capture-every 2024 >"$CAP/s142le0.log" 2>&1
grep "f=2024" "$CAP/s142le0.log"
echo "== EU f2024 ON =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 GENESIS_WIDESCREEN=1 \
  $L "$ROM_E" --capture-out /tmp/s142e1 --capture-to 2024 --capture-every 2024 >"$CAP/s142le1.log" 2>&1
grep "f=2024" "$CAP/s142le1.log"

echo "== full US route OFF =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s142r0 --capture-to 13000 --capture-every 13000 >"$CAP/s142lr0.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s142lr0.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep DONE "$CAP/s142lr0.log"
sha256sum /tmp/s142r0/frame_000001.png
echo "== full US route ON (default synthesis) + mid-level self-check =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_WIDESCREEN=1 GENESIS_BV_DEBUG=1 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s142r1 --capture-to 13000 --capture-every 1300 >"$CAP/s142lr1.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s142lr1.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep DONE "$CAP/s142lr1.log"
grep "BV-DBG" "$CAP/s142lr1.log"
echo "== ON right-bound self-check (BV_DEBUG=2) =="
GENESIS_WIDESCREEN=1 GENESIS_BV_DEBUG=2 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s142r3 --capture-to 13000 --capture-every 13000 >"$CAP/s142lr3.log" 2>&1
grep "BV-DBG" "$CAP/s142lr3.log"
grep DONE "$CAP/s142lr3.log"

echo "== hybrid US route ON (bat env) =="
GENESIS_Z80_NO_BUS_HALT=1 GENESIS_WATCHDOG_INSN=400000000 GENESIS_WATCHDOG_BUS=100000000 \
GENESIS_Z80_FULL_SYNC=1 GENESIS_LOCKSTEP=boot GENESIS_WIDESCREEN=1 \
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 \
  $HU "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s142r2 --capture-to 13000 --capture-every 1300 >"$CAP/s142lr2.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s142lr2.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep DONE "$CAP/s142lr2.log"

echo "== launcher UI persistence (mods.widescreen) + settings-only ON =="
rm -f build-linux/settings.ini
# launcher gate: no positional ROM, no automation flags (s138 recipe);
# the sequence ends on the quit item, which saves settings.ini and exits.
GENESIS_LAUNCHER_START_DIR=/mnt/s/home/dev/boogerman-pc \
GENESIS_LAUNCHER_SHOT=/tmp/s142ui \
GENESIS_LAUNCHER_EVENTS='down,a,down,down,down,down,a,down,down,down,a,right,right,down,a,down,down,down,a,down,down,left,left,down,a,b,down,a' \
  $L >"$CAP/s142lui.log" 2>&1
grep -A1 "mods.widescreen" build-linux/settings.ini
grep "BOOGERMAN-VIDEO" "$CAP/s142lui.log"
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --capture-out /tmp/s142s1 --capture-to 99 --capture-every 99 >"$CAP/s142ls1.log" 2>&1
grep -E "BOOGERMAN-VIDEO|CYC-STATS|v0286" "$CAP/s142ls1.log"
rm -f build-linux/settings.ini
echo "== s142 linux done =="
