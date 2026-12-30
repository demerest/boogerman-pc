#!/bin/bash
# Canonical Linux regression battery (s149; promoted from s148-linux-test.sh).
# Run in WSL: bash native/tools/regression-linux.sh
# Docs: native/docs/HARNESS.md  Constants: native/tests/ANCHORS.md
# Requires: native/build-linux/{BoogermanEngine,BoogermanRecomp_us,BoogermanRecomp_eu}
#           (build-linux.sh), owned dumps at repo root, tools/replay-best.input.
# Prints CHECK <name> : PASS/FAIL and a summary; exit 1 on any FAIL.
# Root is derived from the script location (portable). Logs/captures on the
# 9P mount are slow: keep capture-mode (turbo) and bounded OBJ-TL addr lists.
R="$(cd "$(dirname "$0")/../.." && pwd)"
E=$R/native/build-linux/BoogermanEngine
U="$R/Boogerman (U) [!].gen"
V="$R/Boogerman (E) [!].gen"
CAP=$R/native/captures-us
INP=$R/native/tools/replay-best.input
INI=$R/native/build-linux/settings.ini
SLOT=$R/native/build-linux/native_save_1.bin
export SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy

for p in "$E" "$U" "$V" "$INP"; do
  [ -e "$p" ] || { echo "MISSING prerequisite: $p"; exit 1; }
done

# --- anchors (keep in sync with native/tests/ANCHORS.md) ---
BASE_HASH=85be2764c27d4739171ce46a0036363f074d34dc4c8bc03b041aee5a3227978c
CENSUS_ENG='insns=1194153 chunk_yields=61816 v0288=81 v0286=11'
MARKERS="1820 2353 2829 2859 10409 10439 12707 12737"
PASSN=0; FAILN=0; FAILED=""
check() { # name, status — SHELL convention: 0 = pass (grep/test exit codes)
  if [ "$2" = "0" ]; then echo "CHECK $1 : PASS"; PASSN=$((PASSN+1));
  else echo "CHECK $1 : FAIL"; FAILN=$((FAILN+1)); FAILED="$FAILED $1"; fi
}
markers_ok() { # logfile
  for f in $MARKERS; do grep -q "f=$f " "$1" || return 1; done; return 0
}
ram_byte() { # bin, hex-offset -> decimal byte (-1 if missing)
  [ -e "$1" ] || { echo -1; return; }
  od -An -tu1 -j "$((16#$2))" -N 1 "$1" | tr -d ' \n'
}
ram_word() { # bin, hex-offset -> 4-digit big-endian hex (-1 if missing)
  [ -e "$1" ] || { echo -1; return; }
  od -An -tx1 -j "$((16#$2))" -N 2 "$1" | tr -d ' \n'
}
rm -f "$INI" "$SLOT"

echo '== engine f100 OFF census =='
GENESIS_CYCLE_STATS=1 "$E" "$U" --capture-out "$CAP/s149l0" --capture-to 99 --capture-every 99 > "$CAP/s149l0.log" 2>&1
grep -E 'CYC-STATS' "$CAP/s149l0.log"
grep -q "$CENSUS_ENG" "$CAP/s149l0.log"; check engine-census-off $?

echo '== engine route OFF: markers + RUN_DONE + sha =='
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s149lr0" --capture-to 13000 --capture-every 13000 > "$CAP/s149lr0.log" 2>&1
markers_ok "$CAP/s149lr0.log"; check engine-route-off-markers $?
grep -q 'RUN_DONE frames=13001' "$CAP/s149lr0.log"; check engine-route-off-done $?
H=$(sha256sum "$CAP/s149lr0/frame_000001.png" | cut -d' ' -f1)
echo "hash=$H"
[ "$H" = "$BASE_HASH" ]; check engine-off-byte-identical $?

echo '== cheats seam inert off (no f0/f1 pin writes; guest first writes f2) =='
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=22E,23C,23E,1A3E \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s149lci" --capture-to 3200 --capture-every 3200 > "$CAP/s149lci.log" 2>&1
N=$(grep -c '^\[OBJ-TL\] f=[01] ' "$CAP/s149lci.log")
echo "seam-writes-off=$N (expect 0)"
[ "$N" = "0" ]; check cheats-off-inert $?

echo '== cheats ON per-frame throw+burp byte pins + survives =='
printf '[cheats]\nlives = 1\nhealth = 1\nammo = 1\nburps = 1\n' > "$INI"
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=22E,23C,23E,1A3E GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s149lch" --capture-to 13000 --capture-every 13000 > "$CAP/s149lch.log" 2>&1
grep 'a=FF023C v=000020 s=1' "$CAP/s149lch.log" | head -2
N=$(grep -c 'a=FF023C v=000020 s=1' "$CAP/s149lch.log")
echo "throw-restore-writes-on=$N (expect ~13000)"
[ "$N" -gt 1000 ]; check cheats-on-pins $?
NB=$(grep -c 'a=FF023E v=000020 s=1' "$CAP/s149lch.log")
echo "burp-restore-writes-on=$NB (expect ~13000)"
[ "$NB" -gt 1000 ]; check cheats-on-burp-pins $?
grep -q 'RUN_DONE frames=13001' "$CAP/s149lch.log"; check cheats-on-route-done $?
rm -f "$INI"

# s150 (F-005): poke+dump semantics proof (mirrors regression-win.ps1).
# cheats-verify.input pokes the cheat fields at field spawn and dumps WRAM
# (exe-relative bins, raw bus order). ON: lives byte 0->2, cape word 1->2,
# ammo byte 0->0x20; higher values kept (3/5). OFF: poked values persist.
CVINP=$R/native/tools/cheats-verify.input
CVB1=$R/native/build-linux/cheats-verify-1.bin
CVB2=$R/native/build-linux/cheats-verify-2.bin
echo '== cheats ON semantics: floor lives/cape/throws/burps, keep higher =='
printf '[cheats]\nlives = 1\nhealth = 1\nammo = 1\nburps = 1\n' > "$INI"
rm -f "$CVB1" "$CVB2"
"$E" "$U" --input-script "$CVINP" --capture-out "$CAP/s150lcv1" --capture-to 9000 --capture-every 9000 > "$CAP/s150lcv1.log" 2>&1
echo "on: cape1=$(ram_word "$CVB1" 1A3E) lives1=$(ram_byte "$CVB1" 022E) ammo1=$(ram_byte "$CVB1" 023C) burp1=$(ram_byte "$CVB1" 023E) cape2=$(ram_word "$CVB2" 1A3E) lives2=$(ram_byte "$CVB2" 022E)"
[ "$(ram_byte "$CVB1" 022E)" = "2" ]; check cheats-on-lives-floor $?
[ "$(ram_word "$CVB1" 1A3E)" = "0002" ]; check cheats-on-cape-floor $?
[ "$(ram_byte "$CVB1" 023C)" = "32" ]; check cheats-on-ammo-refill $?
[ "$(ram_byte "$CVB1" 023E)" = "32" ]; check cheats-on-burp-refill $?
[ "$(ram_word "$CVB2" 1A3E)" = "0003" ]; check cheats-on-cape-keep3 $?
[ "$(ram_byte "$CVB2" 022E)" = "5" ]; check cheats-on-lives-keep5 $?
rm -f "$INI"

echo '== cheats OFF semantics: poked values persist (no pins) =='
rm -f "$CVB1" "$CVB2"
"$E" "$U" --input-script "$CVINP" --capture-out "$CAP/s150lcv0" --capture-to 9000 --capture-every 9000 > "$CAP/s150lcv0.log" 2>&1
echo "off: cape1=$(ram_word "$CVB1" 1A3E) lives1=$(ram_byte "$CVB1" 022E) ammo1=$(ram_byte "$CVB1" 023C) burp1=$(ram_byte "$CVB1" 023E)"
[ "$(ram_word "$CVB1" 1A3E)" = "0001" ]; check cheats-off-cape-untouched $?
[ "$(ram_byte "$CVB1" 022E)" = "0" ]; check cheats-off-lives-untouched $?
[ "$(ram_byte "$CVB1" 023C)" = "0" ]; check cheats-off-ammo-untouched $?
[ "$(ram_byte "$CVB1" 023E)" = "0" ]; check cheats-off-burp-untouched $?
rm -f "$CVB1" "$CVB2"

echo '== level select ON: title injection loads mode 10 (no pokes) =='
# s152 M7c: GENESIS_LEVEL_SELECT arms the one-shot title injection; the guest
# never enters field mode 0x10 without START, so reaching it proves the load.
LVINP=$R/native/tools/level-verify.input
LVB=$R/native/build-linux/level-verify.bin
rm -f "$LVB"
GENESIS_LEVEL_SELECT=10 "$E" "$U" --input-script "$LVINP" --capture-out "$CAP/s152llv" --capture-to 6000 --capture-every 6000 > "$CAP/s152llv.log" 2>&1
grep 'BOOGERMAN-LEVEL' "$CAP/s152llv.log" | head -3
grep -q '\[BOOGERMAN-LEVEL\] injected mode=10' "$CAP/s152llv.log"; check level-select-injected $?
[ "$(ram_word "$LVB" 0244)" = "0010" ]; check level-select-mode10 $?
[ "$(ram_byte "$LVB" 022E)" = "2" ]; check level-select-lives2 $?
rm -f "$LVB"

echo '== level select loads during BOOT, not at the ~34s title (s156 F-007) =='
LEINP=$R/native/tools/level-early.input
LEB=$R/native/build-linux/level-early.bin
rm -f "$LEB"
GENESIS_LEVEL_SELECT=10 "$E" "$U" --input-script "$LEINP" --capture-out "$CAP/s156lle" --capture-to 1000 --capture-every 1000 > "$CAP/s156lle.log" 2>&1
[ "$(ram_word "$LEB" 0244)" = "0010" ]; check level-select-early-mode10 $?
rm -f "$LEB"

echo '== level select: no reload loop (s157 F-007) =='
# Mode 1B: zero mode-word writes after f400 (bounded re-assert, idle no input).
GENESIS_LEVEL_SELECT=1B GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244 "$E" "$U" --capture-out "$CAP/s157llp" --capture-to 2500 --capture-every 2500 > "$CAP/s157llp.log" 2>&1
late=$(grep 'a=FF0244' "$CAP/s157llp.log" | awk '{for(i=1;i<=NF;i++) if($i ~ /^f=/){split($i,a,"="); if(a[2]+0>400) c++}} END{print c+0}')
[ "$late" = "0" ]; check level-select-no-reload-loop $?

echo '== level select START-at-title race: chosen mode still loads (s154 F-007) =='
# level-race.input presses START at f2100; the s154 fix must keep mode 10.
LRINP=$R/native/tools/level-race.input
LRB=$R/native/build-linux/level-race.bin
rm -f "$LRB"
GENESIS_LEVEL_SELECT=10 "$E" "$U" --input-script "$LRINP" --capture-out "$CAP/s154llr" --capture-to 4200 --capture-every 4200 > "$CAP/s154llr.log" 2>&1
[ "$(ram_word "$LRB" 0244)" = "0010" ]; check level-select-start-race-mode10 $?
rm -f "$LRB"

echo '== level select OFF: seam inert (no injection log) =='
"$E" "$U" --input-script "$INP" --capture-out "$CAP/s152llv0" --capture-to 3200 --capture-every 3200 > "$CAP/s152llv0.log" 2>&1
grep -q 'BOOGERMAN-LEVEL' "$CAP/s152llv0.log"; [ $? -ne 0 ]; check level-select-off-inert $?

# --- s161 M7d d1: co-op P2 liveness (host-side only, NO guest mod) ----------
# logical_players=2 opens both pad slots; [coop] mode gates the P2 device. The
# guest already polls port B every VBlank, so ON-with-no-P2-input keeps the
# census + f13000 hash. A P2-only .input then proves the edges land. (Launcher
# CO-OP / CONTROLS-P2 UI persist checks are Windows-only, like the other UI tests.)
echo '== co-op ON (no P2 input): census + route + sha unchanged =='
printf '[coop]\nmode = 1\n' > "$INI"
GENESIS_CYCLE_STATS=1 "$E" "$U" --capture-out "$CAP/s161lcc" --capture-to 99 --capture-every 99 > "$CAP/s161lcc.log" 2>&1
grep -E 'CYC-STATS' "$CAP/s161lcc.log"
grep -q "$CENSUS_ENG" "$CAP/s161lcc.log"; check engine-coop-on-census $?
# --- s163 M7d d2: co-op ON in gameplay is a MOD (companion guest object); the
# s161 full-route ON hash-identity anchor is RETIRED. Single settled level proof
# (no transitions; those are d3/d4): object spawns, P2 drives world X, no halt.
echo '== s163 d2: co-op ON single-level companion proof (P2 moves guest object) =='
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1B84,504 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/coop-companion-stable.input" --capture-out "$CAP/s163lcp" --capture-to 6900 --capture-every 6900 > "$CAP/s163lcp.log" 2>&1
grep -E 'RUN_DONE' "$CAP/s163lcp.log"
grep -q '\[COOP\] companion ctx=' "$CAP/s163lcp.log"; check engine-coop-companion-spawned $?
if grep -q 'HALT' "$CAP/s163lcp.log"; then nh=1; else nh=0; fi
check engine-coop-companion-nohalt $nh
WXV=$(grep -oE 'f=6[2-8][0-9][0-9] pc=00279C a=FF1B84 v=[0-9A-Fa-f]{6}' "$CAP/s163lcp.log" \
      | grep -oE 'v=[0-9A-Fa-f]{6}' | cut -d= -f2 | sort)
WMIN=$(echo "$WXV" | head -1); WMAX=$(echo "$WXV" | tail -1)
if [ -n "$WMIN" ] && [ -n "$WMAX" ]; then
  range=$(( 16#$WMAX - 16#$WMIN ))
  echo "companion-worldX-range=$range (expect >= 32)"
  [ "$range" -ge 32 ]; check engine-coop-companion-moves $?
else
  check engine-coop-companion-moves 1
fi
grep -q 'RUN_DONE frames=' "$CAP/s163lcp.log"; check engine-coop-companion-done $?
rm -f "$INI"

# --- s166 M7d d3b: co-op companion host-side damage reaction (Option A) ----
# Guest hit system is P1-addressed end to end (gate $3A2E hardcodes FF1A0E;
# hit routines take the victim from FF225A[type*4]) => the host replicates the
# contact test (boogerman_coop.c). Probe: stable prefix (no walk), spawn gate,
# worldX sweep, health poke to 1 forcing KO -> respawn. Gated: positive damage,
# KO/respawn, no halt, done.
echo '== s166 d3b: co-op companion damage reaction (host-side, Option A) =='
printf '[coop]\nmode = 1\n' > "$INI"
GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s166-d3b-damage.input" --capture-out "$CAP/s166dmg" --capture-to 7200 --capture-every 7200 > "$CAP/s166dmg.log" 2>&1
grep -E 'RUN_DONE' "$CAP/s166dmg.log"
grep -q '\[COOP\] companion hit' "$CAP/s166dmg.log"; check engine-coop-damage-hit $?
grep -q 'KO -> respawn' "$CAP/s166dmg.log"; check engine-coop-damage-ko-respawn $?
if grep -q 'HALT st=' "$CAP/s166dmg.log"; then nh=1; else nh=0; fi
check engine-coop-damage-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s166dmg.log"; check engine-coop-damage-done $?
rm -f "$INI"

# --- s168 M7d d4(1): co-op companion tile collision (F-009) ----------------
# Cave yield_cont JSRs the guest ground clamp $00453E (a4 = companion ctx);
# host pokes dy=0 ($4744 safe-skip), refreshes y1=wy+$18, jump gated on the
# clamp-zeroed vy. Probe input: settle on flat ground row 16, walk, jump,
# walk, then walk the slope staircase (map cols 36-43) onto the row-12
# platform (cols 44-65). s170: PHASE 3 walks P1 in sync (the leash window
# follows the camera; a P2-only walk is clamped at the spawn edge). Gated via
# wy taps (FF1B86, field frames 6400-8399):
# rest $E8 = surface $100 - feet $18 (d2 invisible floor was $E0), apex <
# $E0 (measured $B3), platform rest $A8 >= 8 (the climb; surface $C0 - $18),
# no fall-through (max <= $F0), no halt, done.
echo '== s168 d4: co-op companion tile collision (guest clamp $453E) =='
printf '[coop]\nmode = 1\n' > "$INI"
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1B84,1B86 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s168-coop-collision.input" --capture-out "$CAP/s168lcol" --capture-to 8300 --capture-every 8300 > "$CAP/s168lcol.log" 2>&1
grep -E 'RUN_DONE' "$CAP/s168lcol.log"
grep -q '\[COOP\] companion ctx=' "$CAP/s168lcol.log"; check engine-coop-collision-spawned $?
WYV=$(grep -oE 'f=(6[4-9][0-9][0-9]|7[0-9][0-9][0-9]|8[0-3][0-9][0-9]) pc=[0-9A-Fa-f]{6} a=FF1B86 v=[0-9A-Fa-f]{6}' "$CAP/s168lcol.log" \
      | grep -oE 'v=[0-9A-Fa-f]{6}' | cut -d= -f2 | sort)
WMIN=$(echo "$WYV" | head -1); WMAX=$(echo "$WYV" | tail -1)
REST=$(echo "$WYV" | grep -c '0000E8')
RESTA8=$(echo "$WYV" | grep -c '0000A8')
if [ -n "$WMIN" ] && [ -n "$WMAX" ]; then
  echo "companion-wy min=$WMIN max=$WMAX rest-e8=$REST rest-a8=$RESTA8 (expect min<E0, max<=F0, rest>=8, a8>=8)"
  [ $((16#$WMIN)) -lt $((16#E0)) ]; check engine-coop-collision-jumps $?
  [ $((16#$WMAX)) -le $((16#F0)) ]; check engine-coop-collision-nofall $?
  [ "$REST" -ge 8 ]; check engine-coop-collision-settles $?
  [ "$RESTA8" -ge 8 ]; check engine-coop-collision-climbs $?
else
  check engine-coop-collision-jumps 1
  check engine-coop-collision-nofall 1
  check engine-coop-collision-settles 1
  check engine-coop-collision-climbs 1
fi
if grep -q 'HALT st=' "$CAP/s168lcol.log"; then nh=1; else nh=0; fi
check engine-coop-collision-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s168lcol.log"; check engine-coop-collision-done $?
rm -f "$INI"

# --- s169 M7d d4(2): co-op companion dedicated art (F-008) ----------------
# Clone of the player's live SAT entries (21-28 pose subset; RE s169) into the
# unused slots 76-79, translated by the companion-player world delta; replaces
# the s163 placeholder that borrowed the first live entry (a HUD tile). The
# GENESIS_COOP_ART_CHECK gate line is a one-shot read-back self-check.
# s169-coop-art.input: stable prefix + one P1 jump.
echo '== s169 d4: co-op companion art = clone of the player SAT entries =='
printf '[coop]\nmode = 1\n' > "$INI"
GENESIS_COOP_ART_CHECK=1 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s169-coop-art.input" --capture-out "$CAP/s169lart" --capture-to 6900 --capture-every 6900 > "$CAP/s169lart.log" 2>&1
grep -E 'COOP-ART' "$CAP/s169lart.log"
grep -qE '\[COOP-ART\] n=[2-9] src=[2-9] match=1' "$CAP/s169lart.log"; check engine-coop-art-clones $?
if grep -q 'HALT st=' "$CAP/s169lart.log"; then nh=1; else nh=0; fi
check engine-coop-art-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s169lart.log"; check engine-coop-art-done $?
rm -f "$INI"

# --- s170 M7d d4(3): co-op companion camera-window leash --------------------
# The single camera ($FF0698) keeps following P1; the s165 cull-pin keeps a
# lagging companion ALIVE off-view. RE s170 (captures-us/s170/cal-a):
# screenX = worldX - camX + $74 (player tile 21 and companion clone tile 76
# agree exactly). The leash clamps the companion's worldX into
# [camX-$74+16, camX-$74+320-16] every frame. Probe: P1 sprints right (lag =>
# left-edge clamps), P2 catches up, P1 walks left (right-edge tracking); HP
# pokes keep both alive (P1 death => arena churn wipes the companion = d4(4)
# hazard; companion KO => respawn confounds the window). Gated: clamps >= 8
# && viol == 0 (the +-8px tolerance absorbs the ~3px camera scroll phase),
# no halt, done.
echo '== s170 d4: co-op companion camera-window leash (G=$74) =='
printf '[coop]\nmode = 1\n' > "$INI"
GENESIS_COOP_LEASH_CHECK=1 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s170-coop-leash.input" --capture-out "$CAP/s170lsh" --capture-to 7800 --capture-every 7800 > "$CAP/s170lsh.log" 2>&1
grep -E 'COOP-LEASH' "$CAP/s170lsh.log"
grep -q '\[COOP\] companion ctx=' "$CAP/s170lsh.log"; check engine-coop-leash-spawned $?
LAST=$(grep -oE '\[COOP-LEASH\] fc=[0-9]+ f=[0-9]+ frames=[0-9]+ clamps=[0-9]+ viol=[0-9]+' "$CAP/s170lsh.log" | tail -1)
CL=$(echo "$LAST" | grep -oE 'clamps=[0-9]+' | cut -d= -f2)
VI=$(echo "$LAST" | grep -oE 'viol=[0-9]+' | cut -d= -f2)
echo "leash: ${LAST:-NONE} (expect clamps>=8, viol=0)"
[ "${CL:-0}" -ge 8 ]; check engine-coop-leash-fired $?
[ "${VI:-1}" -eq 0 ]; check engine-coop-leash-clean $?
if grep -q 'HALT st=' "$CAP/s170lsh.log"; then nh=1; else nh=0; fi
check engine-coop-leash-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s170lsh.log"; check engine-coop-leash-done $?
rm -f "$INI"

# --- s172 M7d d4(4): companion-driven animation (F-010) ---------------------
# RE s172: the guest keeps NO animation state for the companion — poses are
# materialised by the guest into the player's SAT entries only, per (state,
# facing) (05xx right / 0Dxx left families). The host learns those renders
# into per-(state,facing) rings and drives the companion from ITS OWN motion
# state. Probe: PHASE A teaches all 8 keys (P1 sweep), PHASE B companion
# jumps while P1 stands (6x PRESS B — the jump gate is a 1-guest-frame pulse,
# a single press is probabilistic). Gates: INDEP present, SUMMARY keys >= 5,
# COOP-ART match=1, no halt, done. HP pokes keep P1 alive (P1 death => arena
# churn wipes the companion = d4(5) hazard) and the companion out of KO.
echo '== s172 d4: companion-driven animation (learned pose rings) =='
printf '[coop]\nmode = 1\n' > "$INI"
GENESIS_COOP_ART_CHECK=1 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s172-coop-anim.input" --capture-out "$CAP/s172lanim" --capture-to 7600 --capture-every 7600 > "$CAP/s172lanim.log" 2>&1
grep -E 'COOP-ANIM' "$CAP/s172lanim.log"
grep -q '\[COOP\] companion ctx=' "$CAP/s172lanim.log"; check engine-coop-anim-spawned $?
grep -q '\[COOP-ANIM\] INDEP ' "$CAP/s172lanim.log"; check engine-coop-anim-indep $?
LAST=$(grep -oE '\[COOP-ANIM\] SUMMARY f=[0-9]+ keys=[0-9]+ indep=[0-9]+' "$CAP/s172lanim.log" | tail -1)
KY=$(echo "$LAST" | grep -oE 'keys=[0-9]+' | cut -d= -f2)
echo "anim-summary: ${LAST:-NONE} (expect keys>=5)"
[ "${KY:-0}" -ge 5 ]; check engine-coop-anim-keys $?
grep -qE '\[COOP-ART\] n=[2-9] src=[2-9] match=1' "$CAP/s172lanim.log"; check engine-coop-anim-art $?
# s174 F-011 shatter-catchers: walk frames store+insert UNCLIPPED (5-7 tiles)
# and every insert matches its source (a torn/mixed pose reads as match=0).
grep -qE '\[COOP-ART\] n=[5-7] src=[5-7] match=1' "$CAP/s172lanim.log"; check engine-coop-anim-art-src5-7 $?
if grep -q 'match=0' "$CAP/s172lanim.log"; then nm=1; else nm=0; fi
check engine-coop-anim-art-no-miss $nm
if grep -q 'HALT st=' "$CAP/s172lanim.log"; then nh=1; else nh=0; fi
check engine-coop-anim-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s172lanim.log"; check engine-coop-anim-done $?
rm -f "$INI"

# --- s180 M7d d4: chaotic-input ring acceptance (F-011/F-012 reopen fix) ----
# s179 root cause: the freeze budget counted REJECTED learn attempts and the
# s174 multiset-equality gate cannot learn a cycle whose art advances between
# the hook's ~2-frame samples => rings froze EMPTY under chaotic input =>
# permanent live-mirror. s180: episode-skip learn gate (skip the first 3
# in-range attempts of each (state,face) episode = the builder's torn frames
# at episode starts), acceptance-based freeze (never freeze n<2), CROUCH key
# (P1 DOWN bit tags learn, P2 DOWN grounded+still picks; crouch pose = 2
# tiles => per-state floor). Probe: chaotic P1 from spawn (both facings
# taught for every state, HP pokes), then discrete P2 actions facing LEFT
# (the facing the chaos taught). Gates mirror the Win section.
echo '== s180 d4: chaotic-input ring acceptance (episode-skip + crouch key) =='
printf '[coop]\nmode = 1\n' > "$INI"
GENESIS_COOP_ART_CHECK=1 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s180-coop-chaos.input" --capture-out "$CAP/s180lchaos" --capture-to 7600 --capture-every 7600 > "$CAP/s180lchaos.log" 2>&1
grep -E 'COOP-ANIM' "$CAP/s180lchaos.log"
grep -q '\[COOP\] companion ctx=' "$CAP/s180lchaos.log"; check engine-coop-chaos-spawned $?
grep -qE '\[COOP-ANIM\] f=[0-9]+ st=walk face=-1 src=learned' "$CAP/s180lchaos.log"; check engine-coop-chaos-walk $?
grep -qE '\[COOP-ANIM\] f=[0-9]+ st=crouch face=-1 src=learned' "$CAP/s180lchaos.log"; check engine-coop-chaos-crouch $?
grep -q '\[COOP-ANIM\] INDEP ' "$CAP/s180lchaos.log"; check engine-coop-chaos-indep $?
# s182: pick-time shatter catcher must stay silent (a torn ring snapshot
# replaying every 8 frames IS the user-visible F-011 symptom).
if grep -q '\[COOP-TEAR\]' "$CAP/s180lchaos.log"; then nt=1; else nt=0; fi
check engine-coop-chaos-no-tear $nt
LAST=$(grep -oE '\[COOP-ANIM\] SUMMARY f=[0-9]+ keys=[0-9]+ indep=[0-9]+' "$CAP/s180lchaos.log" | tail -1)
KY=$(echo "$LAST" | grep -oE 'keys=[0-9]+' | cut -d= -f2)
echo "chaos-summary: ${LAST:-NONE} (expect keys>=5)"
[ "${KY:-0}" -ge 5 ]; check engine-coop-chaos-keys $?
if grep -q 'match=0' "$CAP/s180lchaos.log"; then nm=1; else nm=0; fi
check engine-coop-chaos-art-no-miss $nm
if grep -q 'HALT st=' "$CAP/s180lchaos.log"; then nh=1; else nh=0; fi
check engine-coop-chaos-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s180lchaos.log"; check engine-coop-chaos-done $?
rm -f "$INI"

# --- s188 f2: guest-native object 2 (coop2) physics markers -----------------
# Mirrors the Win section (same probe input, same anchors): the player
# coroutine cut [0080AE,00B300) copied to the cave $030200 + the 264-site
# table; the stub at $034000 spawns obj2 (create $002CDA, type 5, resume =
# the copy) so the guest dispatcher runs the COPY against obj2's ctx: real
# guest physics. GENESIS_COOP2 (inert default) + legacy coop OFF (no ini).
# The apex needs REAL guest input on PLAYER 2 (the PAD class points the
# copy's pad reads at FF0504/FF050E); a host vy kick cannot accumulate.
echo '== s188 f2: coop2 ground spawn: guest settle + jump apex =='
rm -f "$INI"
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s188-coop2-probe.input" --capture-out "$CAP/s188lcg" --capture-to 8300 --capture-every 8300 > "$CAP/s188lcg.log" 2>&1
grep -E 'COOP2' "$CAP/s188lcg.log" | head -6
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s188lcg.log"; check coop2-ground-spawned $?
grep -q '\[COOP2-SETTLE\] wy=00E8' "$CAP/s188lcg.log"; check coop2-ground-settle $?
grep -q '\[COOP2-APEX\] wy=00B4' "$CAP/s188lcg.log"; check coop2-ground-apex $?
if grep -q 'HALT st=' "$CAP/s188lcg.log"; then nh=1; else nh=0; fi
check coop2-ground-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s188lcg.log"; check coop2-ground-done $?

echo '== s188 f2: coop2 platform spawn: settle + stair + apex =='
GENESIS_COOP2=1 GENESIS_COOP2_SPAWN_X=300 GENESIS_COOP2_SPAWN_Y=90 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s188-coop2-probe.input" --capture-out "$CAP/s188lcp" --capture-to 8300 --capture-every 8300 > "$CAP/s188lcp.log" 2>&1
grep -E 'COOP2' "$CAP/s188lcp.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s188lcp.log"; check coop2-platform-spawned $?
grep -q '\[COOP2-SETTLE\] wy=00A8' "$CAP/s188lcp.log"; check coop2-platform-settle $?
grep -q '\[COOP2-STAIR\] wy=00A8' "$CAP/s188lcp.log"; check coop2-platform-stair $?
grep -q '\[COOP2-APEX\] wy=0074' "$CAP/s188lcp.log"; check coop2-platform-apex $?
if grep -q 'HALT st=' "$CAP/s188lcp.log"; then nh=1; else nh=0; fi
check coop2-platform-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s188lcp.log"; check coop2-platform-done $?

# --- s189 f3: coop2 locomotion — P2 pad drives obj2 walk/crouch/jump ---------
# Mirrors the Win section (same probe, same anchors). s189: the generator's
# combo-quirk swap (FF050E->FF050C) is REMOVED — obj2's combo reads its OWN
# change mask, so P1 presses can no longer enter obj2's combo state. Markers:
# XMOVE episodes on worldX ctx+0x16, CROUCH (+0x18 on ctx+0x24), APEX
# (guest-state anchors $E8/$B4), INDEP1 (P1 frozen during XMOVEs), INDEP2
# (P1 moves while obj2 frozen). FF027A/7C = effect-spawn staging, NOT camera.
echo '== s189 f3: coop2 locomotion: P2 walk/crouch/jump + INDEP =='
rm -f "$INI"
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s189-coop2-loco.input" --capture-out "$CAP/s189loco" --capture-to 8300 --capture-every 8300 > "$CAP/s189loco.log" 2>&1
grep -E 'COOP2' "$CAP/s189loco.log" | head -14
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s189loco.log"; check coop2-loco-spawned $?
grep -q '\[COOP2-SETTLE\] wy=00E8' "$CAP/s189loco.log"; check coop2-loco-settle $?
grep -q '\[COOP2-XMOVE\] dir=+1 from=0098' "$CAP/s189loco.log"; check coop2-loco-walk-right $?
grep -q '\[COOP2-XMOVE\] dir=-1' "$CAP/s189loco.log"; check coop2-loco-walk-left $?
grep -q '\[COOP2-CROUCH\]' "$CAP/s189loco.log"; check coop2-loco-crouch $?
grep -q '\[COOP2-APEX\] wy=00B4' "$CAP/s189loco.log"; check coop2-loco-apex $?
XM=$(grep -c '\[COOP2-XMOVE\]' "$CAP/s189loco.log")
echo "xmove-count=$XM (expect 3)"
[ "$XM" = "3" ]; check coop2-loco-xmove-count $?
P1X=$(grep -oE 'p1x=[0-9A-F]{4}' "$CAP/s189loco.log" | sort -u | wc -l)
I1=$(grep -c '\[COOP2-INDEP1\]' "$CAP/s189loco.log")
echo "indep1-p1x-unique=$P1X indep1-count=$I1 (expect 1 and 3)"
[ "$P1X" = "1" ] && [ "$I1" = "3" ]; check coop2-loco-indep1 $?
grep -q '\[COOP2-INDEP2\]' "$CAP/s189loco.log"; check coop2-loco-indep2 $?
if grep -q 'HALT st=' "$CAP/s189loco.log"; then nh=1; else nh=0; fi
check coop2-loco-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s189loco.log"; check coop2-loco-done $?
# s191 F-014 symptom 1: coop2 install arms the P2 device (legacy mode=0 forces
# it NONE via the s161 gate); guard the arm so P2 input cannot regress to dead.
grep -q 'p2dev=3' "$CAP/s189loco.log"; check coop2-loco-p2dev-armed $?

# --- s190 f4: coop2 animation parity — bank-accumulator poke flips obj2 -----
# Mirrors the Win section (same probe, same anchors): the pattern producers
# read ctx+$3E (P1=0x0131, copy started 0 => 04xx background family, OBJ-TL
# tap FF18EC=0400 @ $004BE4); boogerman_coop2_frame pokes it from P1's live
# word + mirrors P1's size words @$196E (tail $49FC call sites outside the
# cut). [COOP2-POSE] anchors: player family 05xx present (s210: obj2 reserves its own
# bank, exact pattern bank-dependent), >=4 poses, no 0Dxx.
echo '== s190 f4: coop2 animation parity: pose-family trace =='
rm -f "$INI"
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 \
  "$E" "$U" --input-script "$R/native/tools/s190-anim-seq.input" --capture-out "$CAP/s190anim" --capture-to 7000 --capture-every 7000 > "$CAP/s190anim.log" 2>&1
grep -E 'COOP2-POSE' "$CAP/s190anim.log" | head -3
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s190anim.log"; check coop2-anim-spawned $?
grep -qE '\[COOP2-POSE\].* 05[0-9A-F][0-9A-F]' "$CAP/s190anim.log"; check coop2-anim-family $?
PZ=$(grep -c '\[COOP2-POSE\]' "$CAP/s190anim.log")
echo "pose-traces=$PZ (expect >=4)"
[ "$PZ" -ge 4 ]; check coop2-anim-progress $?
if grep -q '\[COOP2-POSE\].* 0D' "$CAP/s190anim.log"; then nh=1; else nh=0; fi
check coop2-anim-no-left-family $nh
if grep -q 'HALT st=' "$CAP/s190anim.log"; then nh=1; else nh=0; fi
check coop2-anim-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s190anim.log"; check coop2-anim-done $?

# --- s212 f6: coop2 actions — crouch/burp/throw complete + responsive -------
# Mirrors the Win section (F-015): the minimal cut idle-redirected the action-
# completion handler 00B37E (only writer of ctx+0x56=-1 the action loops wait on)
# => throw stuck after one use, crouch/burp no-op, 1-frame burp tap HALT off the
# cut end. s212 extended the cut B300->B38E + CONT_OVERRIDE sites (crouch stubs
# C0/C1, burp/throw -> in-cut chains). KEY: obj2 WALKS after 3 throws (pre-fix
# froze after one). Ammo FF023C 0x20->0x1D (00F0AC), burp meter drains (00F2C6).
echo '== s212 f6: coop2 actions: crouch/burp/throw complete + responsive =='
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=23C,23E \
  "$E" "$U" --input-script "$R/native/tools/s212-coop2-actions.input" --capture-out "$CAP/s212act" --capture-to 8600 --capture-every 8600 > "$CAP/s212act.log" 2>&1
grep -E 'COOP2' "$CAP/s212act.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s212act.log"; check coop2-actions-spawned $?
grep -q '\[COOP2-CROUCH\]' "$CAP/s212act.log"; check coop2-actions-crouch $?
grep -qE '\[COOP2-POSE\].*res=0320B0' "$CAP/s212act.log"; check coop2-actions-throw-pose $?
grep -q '\[COOP2-XMOVE\] dir=+1 from=0098' "$CAP/s212act.log"; check coop2-actions-throw-responsive $?
grep -q 'a=FF023C v=00001D' "$CAP/s212act.log"; check coop2-actions-ammo-3throws $?
grep -q 'pc=00F2C6 a=FF023E' "$CAP/s212act.log"; check coop2-actions-burp-drain $?
if grep -q 'HALT st=' "$CAP/s212act.log"; then nh=1; else nh=0; fi
check coop2-actions-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s212act.log"; check coop2-actions-done $?

# --- s218 F-016: coop2 action variants (mirrors Win) -----------------------
# crouch-throw pose / idle sway / strong burp / fart / strong fart. s218 restores
# the original object-generic handlers (C93E/C87E crouch-flick, B38E burp charge,
# B588 fart charge, C6B4 idle fidget via 034270 trampoline) + cave stubs S3/S4/S5
# for the release handlers reading P1-scoped FF0241 (stubs read obj2 FF0243).
# KEY: ctx+48 low word (FF1BB8) = C93E / C6CA / 004280 S3 / 0042E0 S4 / 004320 S5;
# FF067A=2 strong-release scroll marker (S3/S5). Feel judged by f5 user play gate.
echo '== s218 F-016: coop2 action variants: crouch-throw/idle/strong-burp/fart/strong-fart =='
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1BB8,067A,23C \
  "$E" "$U" --input-script "$R/native/tools/s218-coop2-f016.input" --capture-out "$CAP/s218f016" --capture-to 9400 --capture-every 9400 > "$CAP/s218f016.log" 2>&1
grep -E 'COOP2' "$CAP/s218f016.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s218f016.log"; check coop2-f016-spawned $?
grep -q 'a=FF1BB8 v=00C93E' "$CAP/s218f016.log"; check coop2-f016-crouch-throw $?
grep -q 'a=FF023C v=00001F' "$CAP/s218f016.log"; check coop2-f016-crouch-throw-ammo $?
grep -q 'a=FF1BB8 v=00C6CA' "$CAP/s218f016.log"; check coop2-f016-idle-fidget $?
grep -q 'a=FF1BB8 v=004280' "$CAP/s218f016.log"; check coop2-f016-strong-burp $?
grep -q 'a=FF1BB8 v=0042E0' "$CAP/s218f016.log"; check coop2-f016-fart $?
grep -q 'a=FF1BB8 v=004320' "$CAP/s218f016.log"; check coop2-f016-strong-fart $?
grep -qE 'pc=034(2A0|32A) a=FF067A v=000002' "$CAP/s218f016.log"; check coop2-f016-strong-scroll $?
if grep -q 'HALT st=' "$CAP/s218f016.log"; then nh=1; else nh=0; fi
check coop2-f016-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s218f016.log"; check coop2-f016-done $?

# --- s220 F-017: shared abilities (pepper) + fart-fly (mirrors Win) ----------
# obj2 reads shared FF0241 (un-privatized); S3/S4/S5 stubs compare FF0241 (flaming).
# Fart-fly gate 009418 (airborne): jump+hold-C => flight BA92/BA20, meter drain
# 009C5A (copy 031DAC), meter-empty fall CC16 (00916E restored). FF0241=1 staged.
echo '== s220 F-017: coop2 shared abilities (pepper) + fart-fly =='
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1BB8,0241,023E,067A,23C \
  "$E" "$U" --input-script "$R/native/tools/s220-coop2-f017.input" --capture-out "$CAP/s220f017" --capture-to 9000 --capture-every 9000 > "$CAP/s220f017.log" 2>&1
grep -E 'COOP2' "$CAP/s220f017.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s220f017.log"; check coop2-f017-spawned $?
grep -q 'WRITE_RAM8.*FF0241' "$CAP/s220f017.log"; check coop2-f017-pepper-shared $?
grep -q 'a=FF1BB8 v=00BA92' "$CAP/s220f017.log"; check coop2-f017-fart-fly $?
grep -q 'pc=031DAC a=FF023E' "$CAP/s220f017.log"; check coop2-f017-fart-fly-drain $?
grep -q 'a=FF1BB8 v=00CC16' "$CAP/s220f017.log"; check coop2-f017-fall-pose $?
grep -q 'a=FF1BB8 v=004280' "$CAP/s220f017.log"; check coop2-f017-strong-burp $?
grep -q 'a=FF1BB8 v=0042E0' "$CAP/s220f017.log"; check coop2-f017-fart $?
grep -q 'a=FF1BB8 v=004320' "$CAP/s220f017.log"; check coop2-f017-strong-fart $?
if grep -q 'HALT st=' "$CAP/s220f017.log"; then nh=1; else nh=0; fi
check coop2-f017-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s220f017.log"; check coop2-f017-done $?

# --- s221 F-017B: shared health (P1 avatar) fatal -> death/respawn (mirrors Win) ---
# obj2 hittable; damage redirects to shared P1 pool FF1A3E (hit stubs h1/h2/h3 +
# in-cut hurt/death guards hz_a024/hzd_fatal). P1 flinches/dies/respawns (single-player
# path); obj2 own pool FF1B9E stays 5. Bigger co-op start reinit 007FD8 2->4. Probe:
# deterministic fatal-hazard teleport => hzd_fatal 0344C0 empties pool + 0344C8 flinch
# => P1 death => lives dec 0035DC => respawn reinit 007FD8 writes 4.
echo '== s221 F-017B: coop2 shared health (P1 avatar) fatal -> death/respawn =='
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1A3E,0266,1B9E,022E \
  "$E" "$U" --input-script "$R/native/tools/s221-coop2-health.input" --capture-out "$CAP/s221health" --capture-to 8500 --capture-every 8500 > "$CAP/s221health.log" 2>&1
grep -E 'COOP2' "$CAP/s221health.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s221health.log"; check coop2-health-spawned $?
grep -q 'pc=034106 a=FF1B9E v=000005' "$CAP/s221health.log"; check coop2-health-obj2-health $?
grep -q 'pc=0344C0 a=FF1A3E v=000000' "$CAP/s221health.log"; check coop2-health-fatal-pool $?
grep -q 'pc=0344C8 a=FF0266 v=000001' "$CAP/s221health.log"; check coop2-health-fatal-flinch $?
grep -q 'pc=0035DC a=FF022E' "$CAP/s221health.log"; check coop2-health-lives-dec $?
grep -q 'pc=007FD8 a=FF1A3E v=000004' "$CAP/s221health.log"; check coop2-health-respawn-start4 $?
if grep -q 'HALT st=' "$CAP/s221health.log"; then nh=1; else nh=0; fi
check coop2-health-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s221health.log"; check coop2-health-done $?

echo '== co-op ON + P2-only route: P2 edges land in the guest joy block =='
printf '[coop]\nmode = 1\n' > "$INI"
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=504,50A,50E \
  "$E" "$U" --input-script "$R/native/tools/coop-p2.input" --capture-out "$CAP/s161lp2" --capture-to 3100 --capture-every 3100 > "$CAP/s161lp2.log" 2>&1
held=0
for v in 000008 000010 000020 000002 000001; do
  grep -q "a=FF0504 v=$v " "$CAP/s161lp2.log" && held=$((held+1))
done
echo "p2-held-masks=$held/5"
edge=$(grep -cE 'a=FF050E v=0000(08|10|20|02|01) ' "$CAP/s161lp2.log")
echo "p2-change-pulses=$edge (expect 5)"
[ "$held" = "5" ]; check coop-p2-held $?
[ "$edge" -ge 5 ]; check coop-p2-change $?
grep -q 'a=FF050A v=000008 ' "$CAP/s161lp2.log"; check coop-p2-prev $?
rm -f "$INI"

echo '== WS on census + receipt + route + dbg1 =='
GENESIS_CYCLE_STATS=1 GENESIS_WIDESCREEN=1 "$E" "$U" --capture-out "$CAP/s149lc1" --capture-to 99 --capture-every 99 > "$CAP/s149lc1.log" 2>&1
grep -E 'CYC-STATS|BOOGERMAN-VIDEO' "$CAP/s149lc1.log"
grep -q "$CENSUS_ENG" "$CAP/s149lc1.log"; check engine-census-ws-on $?
grep -q 'BOOGERMAN-VIDEO] ON (400px canvas' "$CAP/s149lc1.log"; check ws-400px-receipt $?
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1 GENESIS_WIDESCREEN=1 \
  "$E" "$U" --input-script "$INP" --capture-out "$CAP/s149lr1" --capture-to 13000 --capture-every 13000 > "$CAP/s149lr1.log" 2>&1
markers_ok "$CAP/s149lr1.log"; check engine-route-ws-markers $?
grep -q 'RUN_DONE frames=13001' "$CAP/s149lr1.log"; check engine-route-ws-done $?
GENESIS_BV_DEBUG=1 GENESIS_WIDESCREEN=1 "$E" "$U" --input-script "$INP" --capture-out "$CAP/s149lbv" --capture-to 13000 --capture-every 13000 > "$CAP/s149lbv.log" 2>&1
grep 'om=0 cp=0 rp=0 sw=0' "$CAP/s149lbv.log" | head -2
grep -q 'om=0 cp=0 rp=0 sw=0.*A=0/320.*B=0/320' "$CAP/s149lbv.log"; check ws-bv-selfcheck-0-320 $?

echo '== EU f2024 WS on =='
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286 GENESIS_WIDESCREEN=1 "$E" "$V" --capture-out "$CAP/s149le1" --capture-to 2024 --capture-every 2024 > "$CAP/s149le1.log" 2>&1
grep 'f=2024' "$CAP/s149le1.log" | head -2
grep -q 'f=2024 pc=005158' "$CAP/s149le1.log"; check eu-f2024-ws-pc005158 $?

echo '== boot-state env load (runner hunk; TCP save needs python3 in WSL) =='
# The cmd server starts ONLY if debug.ini exists next to the exe (--port
# merely selects the port). Manage it explicitly; restore any prior file.
DBG=$R/native/build-linux/debug.ini
[ -e "$DBG" ] && cp "$DBG" "$DBG.s149bak"
printf 'port=4400\n' > "$DBG"
# capture-to 10000: gameplay mode 0010 starts ~f6033 (after the intro
# cutscene); a 6000-frame run exits BEFORE gameplay and the save never lands.
"$E" "$U" --port 4400 --input-script "$INP" --capture-out "$CAP/s149lsv" --capture-to 10000 --capture-every 10000 > "$CAP/s149lsv.log" 2>&1 &
SV=$!
python3 - <<'EOF' 2>/dev/null || echo 'tcp save helper failed (python3 missing or connect failed)'
import socket, time, json, sys
for _ in range(60):
    time.sleep(0.3)
    try:
        s = socket.create_connection(('127.0.0.1', 4400), timeout=4)
        f = s.makefile('rw')
        for _ in range(200):
            f.write('{"id":1,"cmd":"read_memory","addr":"FF0244","size":2}\n'); f.flush()
            m = f.readline()
            if '"hex":"0010"' in m:
                f.write('{"id":2,"cmd":"save_state","path":"native_save_1.bin"}\n'); f.flush()
                print('tcp:', f.readline().strip())
                s.close(); sys.exit(0)
            time.sleep(0.1)
        s.close()
    except OSError:
        pass
sys.exit(1)
EOF
wait $SV
if [ -e "$DBG.s149bak" ]; then mv "$DBG.s149bak" "$DBG"; else rm -f "$DBG"; fi
if [ -e "$SLOT" ]; then
  check tcp-save-slot-created 0
  GENESIS_BOOT_STATE="$SLOT" GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244 \
    "$E" "$U" --capture-out "$CAP/s149lld" --capture-to 200 --capture-every 200 > "$CAP/s149lld.log" 2>&1
  grep -E 'boot state|OBJ-TL' "$CAP/s149lld.log" | head -4
  # boot-state load resumes mid-level; proof = boot-state line + resumed
  # frame counter (f>=6000), not a mode-word write (s149 Win finding).
  grep -q 'boot state' "$CAP/s149lld.log" && grep -qE 'f=6[0-9]{3} ' "$CAP/s149lld.log"
  check boot-state-load-gameplay $?
  rm -f "$SLOT"
else
  check tcp-save-slot-created 1
  check boot-state-load-gameplay 1
fi

echo '== regression summary =='
echo "TOTAL $((PASSN+FAILN)) checks, $PASSN PASS, $FAILN FAIL"
if [ "$FAILN" -gt 0 ]; then echo "FAILED:$FAILED"; exit 1; fi
echo 'regression-linux: ALL PASS'
exit 0