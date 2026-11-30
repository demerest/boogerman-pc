#!/bin/bash
# s144 Linux verification: default-off receipt, census anchors with the new
# high-refresh presentation (PR via settings.ini, PACED --no-launcher --max-frames runs
# because capture mode forces turbo and disables high_refresh), OFF route
# hash vs the cross-platform s138 baseline + RUN_DONE fingerprint, PR+WS
# route markers + [presentation] stats + BV self-check + matching RUN_DONE,
# launcher PR persistence + settings-only arming.
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
L=build-linux/BoogermanEngine
ROM_U="/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"
ROM_E="/mnt/s/home/dev/boogerman-pc/Boogerman (E) [!].gen"
CAP=captures-us

echo "== engine f100 fresh (no settings, no env): widescreen must be OFF =="
rm -f build-linux/settings.ini
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --capture-out /tmp/s144c0 --capture-to 99 --capture-every 99 >"$CAP/s144lc0.log" 2>&1
grep -E "CYC-STATS|BOOGERMAN-VIDEO" "$CAP/s144lc0.log"
echo "== engine f100 PR=120 via settings.ini (ws off, paced) =="
printf '[video]\npresentation_rate = 120\n' > build-linux/settings.ini
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --no-launcher --max-frames 100 >"$CAP/s144lc2.log" 2>&1
grep -E "CYC-STATS|BOOGERMAN-VIDEO|\[presentation\]" "$CAP/s144lc2.log"
echo "== engine f100 PR=120 + WS=1 (paced) =="
GENESIS_CYCLE_STATS=1 GENESIS_WIDESCREEN=1 \
  $L "$ROM_U" --no-launcher --max-frames 100 >"$CAP/s144lc3.log" 2>&1
grep -E "CYC-STATS|BOOGERMAN-VIDEO|\[presentation\]" "$CAP/s144lc3.log"
rm -f build-linux/settings.ini

echo "== EU f2024 PR=120 (paced) =="
printf '[video]\npresentation_rate = 120\n' > build-linux/settings.ini
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 \
  $L "$ROM_E" --no-launcher --max-frames 2025 >"$CAP/s144le1.log" 2>&1
grep -E "f=2024|\[presentation\]" "$CAP/s144le1.log"
rm -f build-linux/settings.ini

echo "== full US route OFF (default, capture mode) + hash + RUN_DONE =="
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1 \
  $L "$ROM_U" --input-script tools/replay-best.input --capture-out /tmp/s144r0 --capture-to 13000 --capture-every 13000 >"$CAP/s144lr0.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s144lr0.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep -E "DONE|RUN_DONE" "$CAP/s144lr0.log"
sha256sum /tmp/s144r0/frame_000001.png
echo "expect 85be2764c27d4739171ce46a0036363f074d34dc4c8bc03b041aee5a3227978c"

echo "== full US route PR=120 + WS=1 (paced) + BV self-check + snap + RUN_DONE =="
printf '[video]\npresentation_rate = 120\n' > build-linux/settings.ini
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_WIDESCREEN=1 GENESIS_BV_DEBUG=1 \
GENESIS_RUN_DONE=1 GENESIS_PRESENT_SNAP=/tmp/s144r2-snap.png GENESIS_PRESENT_SNAP_FRAME=20801 \
  $L "$ROM_U" --input-script tools/replay-best.input --no-launcher --max-frames 13001 >"$CAP/s144lr2.log" 2>&1
grep -E "f=(1820|2353|2829|2859|10409|10439|12707|12737) " "$CAP/s144lr2.log" | \
  grep -E "pc=01562E|pc=005AAC|pc=01560E|pc=0069CE|pc=00883C|pc=00508E|pc=008832"
grep -E "loop ended|BOOGERMAN-VIDEO|\[presentation\]|RUN_DONE" "$CAP/s144lr2.log"
grep "BV-DBG" "$CAP/s144lr2.log"
rm -f build-linux/settings.ini

echo "== launcher UI: WS experimental default OFF, PR row to 120, persist =="
rm -f build-linux/settings.ini
GENESIS_LAUNCHER_START_DIR=/mnt/s/home/dev/boogerman-pc \
GENESIS_LAUNCHER_EVENTS='down,down,down,a,down,down,down,down,right,right,down,right,b,down,a' \
  $L >"$CAP/s144lui.log" 2>&1
grep -E "presentation_rate" build-linux/settings.ini
grep -A1 "mods.widescreen" build-linux/settings.ini
echo "== settings-only PR (no env, paced) =="
GENESIS_CYCLE_STATS=1 \
  $L "$ROM_U" --no-launcher --max-frames 100 >"$CAP/s144ls1.log" 2>&1
grep -E "BOOGERMAN-VIDEO|CYC-STATS|\[presentation\]" "$CAP/s144ls1.log"
rm -f build-linux/settings.ini
echo "== s144 linux done =="