#!/bin/bash
# s148 M7a/b Linux mirror (WSL): OFF byte-identical, WS-on census/route/EU,
# dbg1 0/320, cheats hook inert off + pins on, boot-state env load.
cd /mnt/s/home/dev/boogerman-pc || exit 1
R=$PWD
E=$R/native/build-linux/BoogermanEngine
U="$R/Boogerman (U) [!].gen"
V="$R/Boogerman (E) [!].gen"
CAP=$R/native/captures-us
INP=$R/native/tools/replay-best.input
INI=$R/native/build-linux/settings.ini
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
rm -f "$INI" "$R/native/build-linux/native_save_1.bin"

echo '== engine f100 OFF census =='
GENESIS_CYCLE_STATS=1 "$E" "$U" --capture-out "$CAP/s148l0" --capture-to 99 --capture-every 99 > "$CAP/s148l0.log" 2>&1
grep -E 'CYC-STATS|v0286=' "$CAP/s148l0.log"
echo '== engine route OFF: markers + RUN_DONE + sha =='
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s148lr0" --capture-to 13000 --capture-every 13000 > "$CAP/s148lr0.log" 2>&1
grep -E 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' "$CAP/s148lr0.log"
grep RUN_DONE "$CAP/s148lr0.log"
sha256sum "$CAP/s148lr0/frame_000001.png"
echo 'expect 85be2764c27d4739171ce46a0036363f074d34dc4c8bc03b041aee5a3227978c'

echo '== cheats hook inert off =='
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=22E,23E,23C \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s148lci" --capture-to 3200 --capture-every 3200 > "$CAP/s148lci.log" 2>&1
echo "hook-writes-off=$(grep -c 'pc=004DF0' "$CAP/s148lci.log") (expect 0)"

echo '== cheats ON pins + survives =='
printf '[cheats]\nlives = 1\nhealth = 1\nammo = 1\n' > "$INI"
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=22E,23E,23C GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s148lch" --capture-to 13000 --capture-every 13000 > "$CAP/s148lch.log" 2>&1
grep 'pc=004DF0' "$CAP/s148lch.log" | head -4
grep 'pc=004DF0' "$CAP/s148lch.log" | tail -4
grep RUN_DONE "$CAP/s148lch.log"
rm -f "$INI"

echo '== WS on census + route + dbg1 =='
GENESIS_CYCLE_STATS=1 GENESIS_WIDESCREEN=1 "$E" "$U" --capture-out "$CAP/s148lc1" --capture-to 99 --capture-every 99 > "$CAP/s148lc1.log" 2>&1
grep -E 'CYC-STATS|v0286=|BOOGERMAN-VIDEO' "$CAP/s148lc1.log"
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1 GENESIS_WIDESCREEN=1 \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s148lr1" --capture-to 13000 --capture-every 13000 > "$CAP/s148lr1.log" 2>&1
grep -E 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' "$CAP/s148lr1.log"
grep RUN_DONE "$CAP/s148lr1.log"
GENESIS_BV_DEBUG=1 GENESIS_WIDESCREEN=1 "$E" "$U" --input-script "$INP" --capture-out "$CAP/s148lbv" --capture-to 13000 --capture-every 13000 > "$CAP/s148lbv.log" 2>&1
grep 'om=0 cp=0 rp=0 sw=0' "$CAP/s148lbv.log"
echo '== EU f2024 WS on =='
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 GENESIS_WIDESCREEN=1 "$E" "$V" --capture-out "$CAP/s148le1" --capture-to 2024 --capture-every 2024 > "$CAP/s148le1.log" 2>&1
grep 'f=2024' "$CAP/s148le1.log"

echo '== boot-state env load (runner hunk) =='
# create a gameplay slot via TCP, then boot straight from it via env
"$E" "$U" --port 4400 --input-script "$INP" --capture-out "$CAP/s148lsv" --capture-to 4000 --capture-every 4000 > "$CAP/s148lsv.log" 2>&1 &
SV=$!
python3 - <<'EOF' 2>/dev/null || echo 'python3 unavailable - skip tcp save'
import socket, time, json, sys
for _ in range(120):
    time.sleep(0.25)
    try:
        s = socket.create_connection(('127.0.0.1', 4400), timeout=3)
        f = s.makefile('rw')
        f.write('{"id":1,"cmd":"read_memory","addr":"FF0244","size":2}\n'); f.flush()
        m = f.readline()
        if '"hex":"0010"' in m:
            f.write('{"id":2,"cmd":"save_state","path":"native_save_1.bin"}\n'); f.flush()
            print('tcp:', f.readline().strip())
            s.close(); sys.exit(0)
        s.close()
    except OSError:
        pass
sys.exit(1)
EOF
wait $SV
ls -la "$R/native/build-linux/native_save_1.bin" 2>/dev/null || echo 'slot missing'
GENESIS_BOOT_STATE="$R/native/build-linux/native_save_1.bin" GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244 \
  "$E" "$U" --capture-out "$CAP/s148lld" --capture-to 200 --capture-every 200 > "$CAP/s148lld.log" 2>&1
grep -E 'boot state|OBJ-TL' "$CAP/s148lld.log" | head -6
rm -f "$R/native/build-linux/native_save_1.bin"
echo '== s148 linux battery done =='
