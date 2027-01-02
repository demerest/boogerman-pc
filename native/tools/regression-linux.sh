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

# --- s222: legacy host companion (boogerman_coop.c, s161-s180 suite) RETIRED.
# coop2 (guest-native) is THE co-op mode; its checks are the s188+ sections below.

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
# s223: scan_type insertion shifted main-stub PCs +18 (034106 -> 034118)
# s230 F-030: flag-based entry shrank the stub 16B (034118 -> 034108)
grep -q 'pc=034108 a=FF1B9E v=000005' "$CAP/s221health.log"; check coop2-health-obj2-health $?
grep -q 'pc=0344C0 a=FF1A3E v=000000' "$CAP/s221health.log"; check coop2-health-fatal-pool $?
grep -q 'pc=0344C8 a=FF0266 v=000001' "$CAP/s221health.log"; check coop2-health-fatal-flinch $?
grep -q 'pc=0035DC a=FF022E' "$CAP/s221health.log"; check coop2-health-lives-dec $?
grep -q 'pc=007FD8 a=FF1A3E v=000004' "$CAP/s221health.log"; check coop2-health-respawn-start4 $?
if grep -q 'HALT st=' "$CAP/s221health.log"; then nh=1; else nh=0; fi
check coop2-health-nohalt $nh
grep -q 'RUN_DONE frames=' "$CAP/s221health.log"; check coop2-health-done $?

# s222: coop2 must arm from the launcher CO-OP menu ([coop] mode=1) with NO
# GENESIS_COOP2 env — the user-facing path (legacy companion retired). Same
# deterministic fatal probe; digest must match the env-armed run above.
echo '== s222: coop2 arms from CO-OP menu (mode=1, no env) =='
printf '[coop]\nmode = 1\n' > "$INI"
# s228: config-armed co-op arms the far-distance teleport guard; the fatal-hazard
# staging places obj2 560px from P1 on purpose => isolate the guard (this probe
# tests shared health, not teleport). Env-armed probes are inert by default.
GENESIS_COOP2_TELEPORT=0 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1A3E,0266,1B9E,022E \
  "$E" "$U" --input-script "$R/native/tools/s221-coop2-health.input" --capture-out "$CAP/s222menu" --capture-to 8500 --capture-every 8500 > "$CAP/s222menu.log" 2>&1
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s222menu.log"; check coop2-menu-spawned $?
grep -q 'pc=0344C0 a=FF1A3E v=000000' "$CAP/s222menu.log"; check coop2-menu-fatal-pool $?
grep -q 'pc=007FD8 a=FF1A3E v=000004' "$CAP/s222menu.log"; check coop2-menu-respawn-start4 $?
if grep -q 'HALT st=' "$CAP/s222menu.log"; then nh=1; else nh=0; fi
check coop2-menu-nohalt $nh
rm -f "$INI"

# --- s223 F-023: door/nose warp family restored + no duplicate obj2 (mirrors Win) ---
# 00845A move.l #CD4E (nose entry anim) was CONT_IDLE => the 00847A wait loop
# (+4C=-1) never exited => obj2 frozen on UP at the nose. s223 restores the
# original object-generic handlers at 008340/00837C/0083E2/00845A/0084B4
# (CF70/CEF8/D202/CD4E/CD7E); level EXIT family 0087F8/008848 was left idle in
# s223 as a conservative default — s224 F-024 RESTORES it (the toilet IS a level
# exit, see the s224 block below).
# Stub scan_type fallback (type 5 + idx $50) stops the invisible-duplicate spawn
# when obj2 runs original ROM handlers; host hook emits [COOP2-DUP] if ever >1.
echo '== s223 F-023: coop2 door warp: static site guards =='
grep -q '0x008340, 2, 4, {0x00,0x00,0xcf,0x70}, COOP2_CLS_CONT_OVERRIDE' "$R/native/engine/boogerman_coop2_sites.h"; check coop2-door-site-8340 $?
grep -q '0x00837c, 2, 4, {0x00,0x00,0xce,0xf8}, COOP2_CLS_CONT_OVERRIDE' "$R/native/engine/boogerman_coop2_sites.h"; check coop2-door-site-837c $?
grep -q '0x0083e2, 2, 4, {0x00,0x00,0xd2,0x02}, COOP2_CLS_CONT_OVERRIDE' "$R/native/engine/boogerman_coop2_sites.h"; check coop2-door-site-83e2 $?
grep -q '0x00845a, 2, 4, {0x00,0x00,0xcd,0x4e}, COOP2_CLS_CONT_OVERRIDE' "$R/native/engine/boogerman_coop2_sites.h"; check coop2-door-site-845a $?
grep -q '0x0084b4, 2, 4, {0x00,0x00,0xcd,0x7e}, COOP2_CLS_CONT_OVERRIDE' "$R/native/engine/boogerman_coop2_sites.h"; check coop2-door-site-84b4 $?
grep -q 'scan_type' "$R/native/tools/s188-coop2-cave.asm" && grep -q '(20,A4)' "$R/native/tools/s188-coop2-cave.asm"; check coop2-door-stub-scan-fallback $?

echo '== s223 F-023: coop2 door warp: staged entry completes + responsive =='
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1BB8,1BBA,1B84,1B72,1B74 \
  "$E" "$U" --input-script "$R/native/tools/s223-coop2-door.input" --capture-out "$CAP/s223door" --capture-to 8600 --capture-every 8600 > "$CAP/s223door.log" 2>&1
grep -E 'COOP2' "$CAP/s223door.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s223door.log"; check coop2-door-spawned $?
grep -q 'a=FF1BB8 v=00CD6A' "$CAP/s223door.log"; check coop2-door-entry-anim $?
# warp write = wait-loop completion proof (00847A exits only on +4C=-1)
grep -q 'pc=03067E a=FF1B84' "$CAP/s223door.log"; check coop2-door-warp $?
grep -q 'a=FF1BB8 v=00CD7E' "$CAP/s223door.log"; check coop2-door-exit-anim $?
grep -q '\[COOP2-XMOVE\] dir=+1' "$CAP/s223door.log"; check coop2-door-responsive $?
if grep -q 'HALT st=' "$CAP/s223door.log"; then nh=1; else nh=0; fi
check coop2-door-nohalt $nh
if grep -q '\[COOP2-DUP\]' "$CAP/s223door.log"; then nd=1; else nd=0; fi
check coop2-door-nodup $nd
grep -q 'RUN_DONE frames=' "$CAP/s223door.log"; check coop2-door-done-run $?

# s224 F-024: toilet / level-EXIT family (mirrors Win). P2 DOWN at the toilet runs
# 0087F8 move.l #CA8C; s223 left it CONT_IDLE => the 008806 wait loop (+4C=-1, only
# CA8C's $49AA tail) never exited => obj2 frozen (replay f14575). s224 restores the
# original object-generic exit handlers 0087F8->CA8C / 008848->CAD0. DESIGN REVERSAL
# of s223: the toilet IS a level exit => obj2 completes it, the 00882A mode commit
# advances BOTH players, and the arena-reset hardening re-creates obj2 (ctx REFOUND).
echo '== s224 F-024: coop2 toilet/level exit: static site guards =='
grep -q '0x0087f8, 2, 4, {0x00,0x00,0xca,0x8c}, COOP2_CLS_CONT_OVERRIDE' "$R/native/engine/boogerman_coop2_sites.h"; check coop2-exit-site-87f8 $?
grep -q '0x008848, 2, 4, {0x00,0x00,0xca,0xd0}, COOP2_CLS_CONT_OVERRIDE' "$R/native/engine/boogerman_coop2_sites.h"; check coop2-exit-site-8848 $?

echo '== s224 F-024: coop2 toilet/level exit: staged flush completes + transition + responsive =='
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1BB8,1BBA,1B84,0244,0258,0284 \
  "$E" "$U" --input-script "$R/native/tools/s224-coop2-exit.input" --capture-out "$CAP/s224exit" --capture-to 8600 --capture-every 8600 > "$CAP/s224exit.log" 2>&1
grep -E 'COOP2' "$CAP/s224exit.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s224exit.log"; check coop2-exit-spawned $?
# mode commit = wait-loop completion proof (00881E exits only on +4C=-1)
grep -q 'pc=03097C a=FF0258 v=000001' "$CAP/s224exit.log"; check coop2-exit-commit $?
grep -q 'pc=030984 a=FF0244 v=001024' "$CAP/s224exit.log"; check coop2-exit-mode $?
grep -q '\[COOP2\] ctx REFOUND' "$CAP/s224exit.log"; check coop2-exit-refound $?
grep -q '\[COOP2-XMOVE\] dir=+1' "$CAP/s224exit.log"; check coop2-exit-responsive $?
if grep -q 'HALT st=' "$CAP/s224exit.log"; then nh=1; else nh=0; fi
check coop2-exit-nohalt $nh
if grep -q '\[COOP2-DUP\]' "$CAP/s224exit.log"; then nd=1; else nd=0; fi
check coop2-exit-nodup $nd
grep -q 'RUN_DONE frames=' "$CAP/s224exit.log"; check coop2-exit-done-run $?

# s228 F-025: RETURN-transition obj2 spawn tracks P1 (mirrors Win). Pre-s228 the
# stub re-created obj2 at the FROZEN install spawn words (level default) after a
# transition wipe => a RETURN left obj2 ~4832px off-screen while P1 spawned at the
# return point (s225). s228 tracks P1's live position into $034200/02 every gameplay
# frame at the $000776 hook (before the stub scan; FF1A5C!=0 = the stub create gate).
# Probe stages return-to-L1 (dest FF0A98=1010) + return point FF0A58=1378 => P1 at
# 1378, obj2 REFOUND wx=1390 (P1+$18) beside P1, walks.
echo '== s228 F-025: coop2 return-transition spawn tracks P1 =='
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=0A58,1A24,1B84,0244,0258,0284 \
  "$E" "$U" --input-script "$R/native/tools/s228-coop2-return.input" --capture-out "$CAP/s228return" --capture-to 8600 --capture-every 8600 > "$CAP/s228return.log" 2>&1
grep -E 'COOP2' "$CAP/s228return.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s228return.log"; check coop2-return-spawned $?
grep -q 'pc=03097C a=FF0258 v=000001' "$CAP/s228return.log"; check coop2-return-commit $?
grep -q 'pc=030984 a=FF0244 v=001010' "$CAP/s228return.log"; check coop2-return-mode $?
grep -q '\[COOP2\] ctx REFOUND.*wx=1390' "$CAP/s228return.log"; check coop2-return-refound-near-p1 $?
grep -q '\[COOP2-XMOVE\] dir=+1 from=1390' "$CAP/s228return.log"; check coop2-return-responsive $?
if grep -q 'HALT st=' "$CAP/s228return.log"; then nh=1; else nh=0; fi
check coop2-return-nohalt $nh
if grep -q '\[COOP2-DUP\]' "$CAP/s228return.log"; then nd=1; else nd=0; fi
check coop2-return-nodup $nd
grep -q 'RUN_DONE frames=8601 state=1ccf4f89beb0865c' "$CAP/s228return.log"; check coop2-return-done-run $?

# s228 F-025 EXTRA safety guard (NOT the spawn fix): far-distance P2->P1 teleport,
# BOTH dims (1.5x visible WIDTH 320=480 horiz OR 1.5x HEIGHT 224=336 vert; s227).
# One-shot reposition; armed via GENESIS_COOP2_TELEPORT=1 (env-armed inert default;
# launcher co-op arms via [coop] mode=1). Position-only (state words preserved =>
# responsive). OFF contrast: TELEPORT=0 => no teleport marker.
echo '== s228 F-025: coop2 far-distance teleport guard (ON, both dims) =='
GENESIS_COOP2=1 GENESIS_COOP2_TELEPORT=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1B84,1B86,1A24,1A26 \
  "$E" "$U" --input-script "$R/native/tools/s228-coop2-teleport.input" --capture-out "$CAP/s228tp" --capture-to 8600 --capture-every 8600 > "$CAP/s228tp.log" 2>&1
grep -E 'COOP2-TELEPORT|COOP2-XMOVE' "$CAP/s228tp.log" | head -4
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s228tp.log"; check coop2-teleport-spawned $?
grep -q '\[COOP2-TELEPORT\] from=02B0,00E8 to=0080,00C8 dx=560 dy=0 y1=00E0' "$CAP/s228tp.log"; check coop2-teleport-horizontal $?
grep -q '\[COOP2-TELEPORT\] from=0080,0268 to=0080,00C8 dx=0 dy=384 y1=00E0' "$CAP/s228tp.log"; check coop2-teleport-vertical $?
grep -q '\[COOP2-XMOVE\] dir=+1 from=0080' "$CAP/s228tp.log"; check coop2-teleport-responsive $?
if grep -q 'HALT st=' "$CAP/s228tp.log"; then nh=1; else nh=0; fi
check coop2-teleport-nohalt $nh
if grep -q '\[COOP2-DUP\]' "$CAP/s228tp.log"; then nd=1; else nd=0; fi
check coop2-teleport-nodup $nd
grep -q 'RUN_DONE frames=8601 state=050b340dd585cf22' "$CAP/s228tp.log"; check coop2-teleport-done-run $?

echo '== s228 F-025: coop2 teleport guard OFF (env-armed inert) =='
GENESIS_COOP2=1 GENESIS_COOP2_TELEPORT=0 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1B84,1B86 \
  "$E" "$U" --input-script "$R/native/tools/s228-coop2-teleport.input" --capture-out "$CAP/s228tpoff" --capture-to 8600 --capture-every 8600 > "$CAP/s228tpoff.log" 2>&1
if grep -q '\[COOP2-TELEPORT\]' "$CAP/s228tpoff.log"; then ti=1; else ti=0; fi
check coop2-teleport-off-inert $ti
if grep -q 'HALT st=' "$CAP/s228tpoff.log"; then nh=1; else nh=0; fi
check coop2-teleport-off-nohalt $nh
grep -q 'RUN_DONE frames=8601 state=88a5e5891b5a3d84' "$CAP/s228tpoff.log"; check coop2-teleport-off-done-run $?

# s230 F-030: obj2 spawns at Level 2 (gameplay mode $11); mirrors Win. Pre-s230 the
# stub + host gate was $10/$24 only => obj2 absent at L2+ (user s229). s230 publishes
# a field-mode flag ($034204) for the full password-table mode set + sewers; the stub
# TSTs it. Probe stages a level exit to L2 (dest FF0A98=1011): obj2 REFOUND beside P1
# (wx=0D10, P1=0CF8) and walks.
echo '== s230 F-030: coop2 spawns at Level 2 (mode $11) =='
GENESIS_COOP2=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1A24,1B84,0244,0258,0284 \
  "$E" "$U" --input-script "$R/native/tools/s230-coop2-l2.input" --capture-out "$CAP/s230l2" --capture-to 9200 --capture-every 9200 > "$CAP/s230l2.log" 2>&1
grep -E 'COOP2' "$CAP/s230l2.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s230l2.log"; check coop2-l2-spawned $?
grep -q 'pc=030984 a=FF0244 v=001011' "$CAP/s230l2.log"; check coop2-l2-mode $?
grep -q '\[COOP2\] ctx REFOUND.*wx=0D10' "$CAP/s230l2.log"; check coop2-l2-refound $?
grep -q '\[COOP2-XMOVE\] dir=+1 from=0D10' "$CAP/s230l2.log"; check coop2-l2-responsive $?
if grep -q 'HALT st=' "$CAP/s230l2.log"; then nh=1; else nh=0; fi
check coop2-l2-nohalt $nh
if grep -q '\[COOP2-DUP\]' "$CAP/s230l2.log"; then nd=1; else nd=0; fi
check coop2-l2-nodup $nd
grep -q 'RUN_DONE frames=9201 state=30cebe053a5172af' "$CAP/s230l2.log"; check coop2-l2-done-run $?

# s231 F-029/F-031: walk-away survival — P1 walks forward, P2 STAYS (user's death test).
# Guard teleports obj2 just BEHIND P1 (opposite P1 velX = traversed ground), 32px above,
# coll box forced to P1's shape. obj2 must take NO damage (obj2 invuln FF0271 never set
# nonzero). P1 may take damage on this route (thorn band) — drains the shared pool but is
# NOT obj2 dying; assertion is obj2-specific (s231 diag: drain was P1 FF0248/FF0266).
echo '== s231 F-029: coop2 walk-away teleport survival (P2 stays) =='
GENESIS_COOP2=1 GENESIS_COOP2_TELEPORT=1 GENESIS_RUN_DONE=1 GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1B84,1B86,1A24,0271,0270 \
  "$E" "$U" --input-script "$R/native/tools/s231-coop2-walkaway.input" --capture-out "$CAP/s231walk" --capture-to 7800 --capture-every 7800 > "$CAP/s231walk.log" 2>&1
grep -E 'COOP2-TELEPORT' "$CAP/s231walk.log" | head -2
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s231walk.log"; check coop2-walkaway-spawned $?
grep -q '\[COOP2-TELEPORT\] from=0098,00E8 to=0266,00A8 dx=486 dy=32 y1=00C0' "$CAP/s231walk.log"; check coop2-walkaway-teleport $?
if grep -qE 'a=FF0271 v=0000[1-9A-F]' "$CAP/s231walk.log"; then oh=1; else oh=0; fi
check coop2-walkaway-obj2-nohurt $oh
if grep -q 'HALT st=' "$CAP/s231walk.log"; then nh=1; else nh=0; fi
check coop2-walkaway-nohalt $nh
if grep -q '\[COOP2-DUP\]' "$CAP/s231walk.log"; then nd=1; else nd=0; fi
check coop2-walkaway-nodup $nd
# s235: digest retuned b8805d336665d7f5 -> ef0e9db1f0acf9fb (009310 airborne re-assign
# guard changed obj2's jump trajectory; teleport/nohurt/nohalt/nodup unchanged).
grep -q 'RUN_DONE frames=7801 state=ef0e9db1f0acf9fb' "$CAP/s231walk.log"; check coop2-walkaway-done-run $?

# s233 F-026 DIG + F-017 C2 / F-027 STOMP-BREAKABLE / F-028 STOMP-ENEMY (mirrors Win).
# F-026: restore the heap-tile dig continuations 008630->B85E / 008682->B848 (s212 had
# mis-overridden both to C0 plain crouch). C2/F-027/F-028 one mechanism: 009396->CCCA
# stomp/bounce/pad handler + 009382 guard BRA.W to the normalizing stub 034500.
echo '== s233 F-026/C2/F-027/F-028: coop2 dig + stomp static site guards =='
ST="$(cat "$R/native/engine/boogerman_coop2_sites.h")"
echo "$ST" | grep -q '0x008630, 2, 4, {0x00,0x00,0xb8,0x5e}, COOP2_CLS_CONT_OVERRIDE'; check coop2-dig-site-8630 $?
echo "$ST" | grep -q '0x008682, 2, 4, {0x00,0x00,0xb8,0x48}, COOP2_CLS_CONT_OVERRIDE'; check coop2-dig-site-8682 $?
echo "$ST" | grep -q '0x009396, 2, 4, {0x00,0x00,0xcc,0xca}, COOP2_CLS_CONT_OVERRIDE'; check coop2-stomp-site-9396 $?
echo "$ST" | grep -q '0x009382, 0, 4, {0x60,0x00,0x30,0x2a}, COOP2_CLS_CONT_OVERRIDE'; check coop2-stomp-site-9382 $?
echo "$ST" | grep -q '#define COOP2_SITE_COUNT 251'; check coop2-site-count-251 $?
SG="$(cat "$R/native/tools/s233-coop2-stomp.asm")"
if echo "$SG" | grep -q 'SUBI.L' && echo "$SG" | grep -q '00028152' && echo "$SG" | grep -q '0000CC72' && echo "$SG" | grep -q '0314E0' && echo "$SG" | grep -q '0314F6'; then sg=0; else sg=1; fi
check coop2-stomp-guard-normalize $sg
# s235: stomp guard scratch D1 + CMPI immediately before BGT (CCR fix).
if echo "$SG" | grep -q '(0x48,A4),D1' && echo "$SG" | grep -q '0000CC72,D1' && echo "$SG" | grep -q 'BGT.S'; then sgd=0; else sgd=1; fi
check coop2-stomp-guard-d1-ccr $sgd
# s235: 009310 airborne handler-reassign normalizing guard.
echo "$ST" | grep -q '0x009310, 0, 4, {0x60,0x00,0x30,0xdc}, COOP2_CLS_CONT_OVERRIDE'; check coop2-airborne-site-9310 $?
AG="$(cat "$R/native/tools/s235-coop2-airborne.asm")"
if echo "$AG" | grep -q 'SUBI.L' && echo "$AG" | grep -q '00028152' && echo "$AG" | grep -q '0000A97A,D1' && echo "$AG" | grep -q '03146E' && echo "$AG" | grep -q '03149E'; then ag=0; else ag=1; fi
check coop2-airborne-guard-normalize $ag

echo '== s233 F-026: coop2 dig staged probe (obj2 on heap tile + DOWN -> dig handler) =='
GENESIS_COOP2=1 GENESIS_COOP2_TELEPORT=0 GENESIS_RUN_DONE=1 \
GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=1BB8,1B84,1B86 \
  "$E" "$U" --input-script "$R/native/tools/s233-coop2-dig.input" --capture-out "$CAP/s233ldig" --capture-to 8000 --capture-every 8000 > "$CAP/s233ldig.log" 2>&1
grep -E 'COOP2' "$CAP/s233ldig.log" | head -8
grep -q '\[COOP2\] obj2 ctx=' "$CAP/s233ldig.log"; check coop2-dig-spawned $?
grep -q 'pc=0307D4 a=FF1BB8 v=00B848' "$CAP/s233ldig.log"; check coop2-dig-entry $?
grep -q 'a=FF1BB8 v=00B85E' "$CAP/s233ldig.log"; check coop2-dig-loop $?
grep -q 'a=FF1BB8 v=00B92A' "$CAP/s233ldig.log"; check coop2-dig-anim $?
if grep -q 'HALT st=' "$CAP/s233ldig.log"; then nh=1; else nh=0; fi
check coop2-dig-nohalt $nh
if grep -q '\[COOP2-DUP\]' "$CAP/s233ldig.log"; then nd=1; else nd=0; fi
check coop2-dig-nodup $nd
grep -q 'RUN_DONE frames=8001 state=343d1d9575abe493' "$CAP/s233ldig.log"; check coop2-dig-done-run $?

echo '== s223 F-023: no duplicate obj2 in any coop2 probe =='
dup=0
for lg in "$CAP/s188lcg.log" "$CAP/s188lcp.log" "$CAP/s189loco.log" "$CAP/s190anim.log" "$CAP/s212act.log" "$CAP/s218f016.log" "$CAP/s220f017.log" "$CAP/s221health.log" "$CAP/s222menu.log" "$CAP/s223door.log" "$CAP/s224exit.log" "$CAP/s228return.log" "$CAP/s228tp.log" "$CAP/s228tpoff.log" "$CAP/s230l2.log" "$CAP/s231walk.log" "$CAP/s233ldig.log"; do
  grep -q '\[COOP2-DUP\]' "$lg" && dup=1
done
[ "$dup" = "0" ]; check coop2-nodup-all-probes $?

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
