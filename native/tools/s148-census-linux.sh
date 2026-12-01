#!/bin/bash
# s148 release census (Linux): extracted public tarball + fresh-clone-built binary.
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
export GENESIS_CYCLE_STATS=1
U="../Boogerman (U) [!].gen"
echo "== extracted public linux64 tarball =="
../.qwen/tmp/pubassets148-linux/boogerman-engine-linux64/BoogermanEngine "$U" \
  --capture-out /tmp/s148al --capture-to 99 --capture-every 99 >captures-us/s148al.log 2>&1
grep -E "CYC-STATS|BOOGERMAN-VIDEO|error|Error" captures-us/s148al.log
echo "== fresh-clone-built linux (no dumps at clone root) =="
../.qwen/tmp/pubclone148/native/build-linux/BoogermanEngine "$U" \
  --capture-out /tmp/s148cl --capture-to 99 --capture-every 99 >captures-us/s148cl.log 2>&1
grep -E "CYC-STATS|BOOGERMAN-VIDEO|error|Error" captures-us/s148cl.log
echo "== s148 linux census done =="
