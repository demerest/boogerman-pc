#!/bin/bash
# s143 release census (Linux): extracted public tarball + fresh-clone-built binary.
cd "$(dirname "$0")/.." || exit 1
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy
export GENESIS_CYCLE_STATS=1
U="../Boogerman (U) [!].gen"
echo "== extracted public linux64 tarball =="
../.qwen/tmp/pubassets-linux/boogerman-engine-linux64/BoogermanEngine "$U" \
  --capture-out /tmp/s143al --capture-to 99 --capture-every 99 >captures-us/s143al.log 2>&1
grep -E "CYC-STATS|BOOGERMAN-VIDEO|error|Error" captures-us/s143al.log
echo "== fresh-clone-built linux (no dumps at clone root) =="
../.qwen/tmp/pubclone/native/build-linux/BoogermanEngine "$U" \
  --capture-out /tmp/s143cl --capture-to 99 --capture-every 99 >captures-us/s143cl.log 2>&1
grep -E "CYC-STATS|BOOGERMAN-VIDEO|error|Error" captures-us/s143cl.log
echo "== s143 linux census done =="
