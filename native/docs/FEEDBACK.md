# User feedback ledger — Boogerman native port

Durable record of play-test reports between AI coding sessions. The user
plays the shipped builds and reports symptoms; agents own diagnosis and fix.
**Every report gets a stable F-ID here before coding starts**, and every
session that touches a report updates its status and links the session entry
in `SESSIONS.md`. ROADMAP Next Work references F-IDs instead of re-describing
symptoms.

## How to report (user)

1. Reproduce the problem, note **what happened, where (level/screen), and
   roughly when** (how long after start / after which action).
2. **Quit normally** (Esc / launcher QUIT — abrupt kills can lose the last
   ~100 ms of the recording).
3. Zip the four files next to the exe (Windows: beside `BoogermanEngine.exe`;
   Linux/Deck: in the game folder):
   - `logs/Boogerman-feedback.replay`
   - `logs/Boogerman-feedback.replay.sav`
   - `logs/Boogerman-feedback.replay.config.ini`
   - `logs/Boogerman-feedback.replay.mods.txt`
   The recorder keeps the current + 2 previous sessions (`.previous-1/2`);
   send the set matching the session where it happened. If the problem was in
   an earlier session, say so.
4. Optional extras that help: a save slot (`native_save_N.bin`) saved right
   before the problem, a screenshot/photo, and whether options like
   WIDESCREEN / HIGH REFRESH / HD REDRAW / CHEATS were ON.
5. Hybrid-bat players can instead run `BoogermanTrace-US.bat` and send
   `build/play-input.log` + `build/play-err.log` (the input log is itself a
   replayable route).

Nothing is uploaded automatically; reports stay local until you share them.
Keep ROMs out of report zips.

## How agents handle a report

1. Add an entry below with the next free F-ID, date, build/version, region,
   platform, and the user's symptom words. Status `new`.
2. Reproduce headless if possible (feedback replay via
   `segagenesisrecomp/tools/replay_diagnostic.py` — needs Python, available in
   WSL; or the `.input` route path). Mark `confirmed` with the repro, or
   `needs-info` with the exact question for the user.
3. Fix + regression battery + user re-test where the symptom is subjective
   (feel/audio/visual). Mark `fixed sNNN (vX.Y.Z)` only after the proof;
   `deferred` needs a reason and a roadmap slot.
4. Update ROADMAP Next Work + the session entry; commit together.

## Open

### F-032 — Co-op vertical teleport: P2 can die spawning between branches (mid-jump) — ACCEPTED limitation
- **Reported:** 2027-01-02 (user message), playable win64 s231 build, US, PC, Level 2 (vertical/branch area).
- **Symptoms (user words):** "P2 vertical teleport does everything correct but sometimes P2 can
  die if he spawns between branches (mid-jump teleport). Maybe death plane became too high because
  of some incorrect miscalculation. Maybe even game does it intentionaly. I don't know."
- **User decision (s232):** "I don't want to spend more effort on this item. It is just a safety
  measure, not a game mechanic. Just document the problem." => DOCUMENTED, NO fix planned. The
  far-distance teleport is an EXTRA safety guard (F-025), not a core mechanic; this residual edge
  case is accepted by the user.
- **Context:** the s231 teleport places obj2 BEHIND P1 (opposite P1 velX) at P1y-$20 and forces
  its coll box to P1's shape. Horizontal teleport + the common vertical case are USER-VERIFIED
  (F-029). The residual: when the guard fires while P1 is MID-JUMP between two branches, the
  forced drop position (P1y-$20) can land obj2 in the gap between branches => fall/contact death.
- **Hypothesis (UNVERIFIED — user speculation, NOT measured):** the death plane may sit too high
  (a miscalculation), or the guest may kill intentionally in that gap. NOT root-caused; no probe
  run (user declined further effort). Do NOT treat the death-plane theory as a measured fact.
- **Status:** DOCUMENTED s232 — accepted limitation, NO fix planned (user decision: safety guard
  only, not a game mechanic). Re-open only if the user later requests it.
- **Links:** F-029 (teleport placement, fixed s231 + user-verified s232), F-025 (far-distance
  guard), F-031 (air-walk, fixed s231 + user-verified s232), ROADMAP 3f f6, SESSIONS s232.

### F-031 — Co-op teleport air-walk: P2 walks on an invisible line (collision/ground desync)
- **Reported:** 2027-01-02 (user message), playable win64 s230 build, US, PC, Level 2.
- **Symptoms (user words):** "When I reached Level 2 I decided to test vertical teleport and
  on 2nd or 3rd attempt P2 spawned above branch and when I started walking left and right P2
  did it on invisible line parallel to branch below."
- **Evidence:** playable/boogerman-engine-win64/logs_teleport_P2_air_walk_bug.zip (from-boot,
  .sav 0 B, complete; current .replay 2354867 B). Confidential/local-only, NOT committed.
- **Mechanism (s231, INFERRED from RE — to confirm by probe):** the position-only teleport
  desyncs obj2's world Y (ctx+$18, rendered) from its collision box Y (ctx+$24/$26, used by
  the ground clamp $00453E and contact queries). obj2 is rendered above the upper branch but
  collides/grounds at the OLD coll-box height (the branch below) => walks an invisible line
  parallel to the lower branch. Same root cause as F-029 (death): integration $002752 never
  recomputes the coll box from world pos, so a world-pos poke leaves the coll box stale. The
  s168 legacy companion had this exact "invisible floor" symptom (fixed there by running the
  guest ground clamp against a synced ctx every frame).
- **FIX direction:** sync the coll box (ctx+$20..$26) with the teleported world pos; ensure
  obj2 re-settles onto the actual surface. Shared fix with F-029. Verify on a platform/branch
  (L2) scenario + coll-sync assertion.
- **FIX (s231, host, with F-029):** the teleport now FORCES obj2's collision box to P1's
  shape at the new position (obj2 coll X0/X1/Y0/Y1 = P1 FF1A2E/30/32/34 + the teleport
  delta). P1's coll is synced to P1 world, so copying its offsets guarantees obj2
  coll/world sync even if obj2 was desynced before. CONFIRMED by probe: teleport marker
  y1 (coll feet) = to-wy + $18 = 00E0 for BOTH horizontal and vertical teleports (was
  desynced 0x38 offset pre-fix).
- **Status:** FIXED s231 + **USER-VERIFIED s232** (2027-01-02 play receipt: "No air-walk
  observed"). The f5 play gate for air-walk is CLOSED. Harness-proven coll-sync (teleport probe
  y1=00E0 both dims); mechanism confirmed by probe (s168 pattern).
- **Links:** F-029 (teleport death, shared coll-desync cause, fixed together), F-025 (guard),
  ROADMAP 3f f6, SESSIONS s231, RAM_MAP s168 (invisible floor) / s126 (coll offsets) / s230/s231.

### F-030 — Co-op P2 does not spawn at Level 2 (and later levels): gameplay-mode gate too narrow
- **Reported:** 2027-01-01 (user message), playable win64 s228 build, US, PC.
- **Symptoms (user words):** "P2 does not spawn at Level 2. I tried to move further to
  trigger teleport but no luck." ALSO positive: "P2 correctly exits level 1 and proper
  cutscene triggers" (the level-exit family works; P2 triggers the L1->L2 transition).
- **Evidence:** playable/boogerman-engine-win64/logs_till_early_level2.zip (from-boot,
  .sav 0 B, complete; .replay 2206280 B). Confidential/local-only (gitignored), NOT committed.
- **ROOT CAUSE (PINNED s229 from s96 RE + s188/s228 code, no new run needed):** the coop2
  stub (`s188-coop2-cave.asm` entry) and the host frame hook (`boogerman_coop2_frame`) only
  treat mode **$10** (Level 1 field) and **$24** (sewers) as gameplay. Level 2 gameplay is
  mode **$11** (RAM_MAP s96: "level-2 gameplay 0x11 @10980"; L2 load mode $14). At L2 the
  stub's mode gate (`cmpi #$10` / `#$24`) never passes => obj2 is NOT re-created after the
  L1->L2 transition arena wipe; the host hook's `gameplay = (mode==0x10 || mode==0x24)` is
  also false => no spawn-tracking / teleport. The teleport guard CANNOT recover a MISSING
  obj2 (it repositions an existing ctx; "move further to trigger teleport" = no obj2 to
  teleport). Distinct from F-025 (which fixed the spawn POSITION; this is spawn ABSENCE in
  non-$10/$24 levels).
- **FIX (s230, host + stub):** the host now computes `gameplay` from the FULL field-mode
  set `s_field_modes[26]` (password-table 005EC4 census, s152/s158: 25 resume points +
  sewers $24) via boogerman_coop2_field_mode(), and publishes a field-mode flag word
  COOP2_FIELD_FLAG ($034204) every frame at the $000776 hook (before the stub scan). The
  stub entry now `TST.W $034204 ; BEQ run_dispatch` (no hardcoded $10/$24). Stub entry
  26B->10B => stub 348->332B, main-stub PCs -16 (health write 034118->034108; battery
  anchor updated). FF1A5C create gate + site table (250) unchanged. OFF-safe (co-op OFF =>
  stub never patched).
- **PROOF (s230):** staged L2 exit probe (s230-coop2-l2.input, dest FF0A98=1011): mode
  commit pc030984 FF0244=1011 -> ctx LOST -> REFOUND ctx=FF1ABE **wx=0D10** (P1 0CF8+$18)
  -> obj2 WALKS at L2 (0D10->0E67). No HALT/DUP. RUN_DONE 9201 30cebe053a5172af. Battery
  +7/platform (Win 169, Linux 155). Return probe unchanged (1ccf4f89beb0865c).
- **Status:** FIXED s230 + **USER-VERIFIED s231** ("Tested and confirm P2 correct spawn at
  level 2") + **RE-VERIFIED s232** (2027-01-02 play receipt: reached Level 3 naturally, selected
  a normal level AND a boss level via LEVEL SELECT — "In all 3 cases P2 spawned correctly").
  The f5 play gate for all-level spawn (natural progression + level-select + boss) is CLOSED.
  Root cause pinned s229 from s96 RE.
- **Links:** F-025 (transition spawn position, fixed s228), F-024 (level exit), F-029
  (teleport cannot recover a missing obj2), ROADMAP 3f f6, SESSIONS s229/s230/s231, RAM_MAP
  s96 (mode $11) / s188 (stub gate) / s228 / s230, ANCHORS "f6 (s230)".

### F-029 — Co-op teleport safety guard places P2 under the ground / kills him (teleport ABOVE P1)
- **Reported:** 2027-01-01 (user message), playable win64 s228 build, US, PC.
- **Symptoms (user words):** "Teleport works but spawns P2 lower and he appears under the
  ground or even dies ... Better to always teleport P2 above P1."
- **Evidence:** playable/boogerman-engine-win64/logs_teleport_P2_death.zip (from-boot,
  .sav 0 B, complete; current .replay 225027 B). Confidential/local-only, NOT committed.
- **Mechanism (PINNED s229 from s228 code):** the guard repositions obj2 to (P1 wx + $18,
  P1 wy) — the SAME ground row as P1. The +$18 X offset can land obj2 on higher terrain
  (embedded => "under the ground") or over a pit/hazard (fall/contact death); placing at
  P1's exact wy does not let the guest ground clamp re-settle him onto the surface.
- **FIX (s230, host, user prescription):** teleport P2 ABOVE P1 — ny = P1 wy - $20 (the
  install spawn Y offset) so obj2 DROPS and the guest ground clamp settles him onto the
  surface (install spawn proven safe: ground settle wy=00E8). X stays P1+$18 (install
  offset). Position-only / preserve state words unchanged (s228 diag: zeroing motion/state
  words stalled idle->walk). Marker [COOP2-TELEPORT] to=(nx,ny).
- **PROOF (s230):** teleport probe re-anchored: horizontal from=02B0,00E8 to=0098,**00C8**
  dx=560; vertical from=0098,0268 to=0098,**00C8** dy=384; obj2 WALKS after (XMOVE
  from=0098 to=0177). RUN_DONE 4901b98cea6bc9c7. OFF contrast unchanged (no teleport).
- **Status:** FIXED s230, REOPENED s231 ("P2 still dies ... P1 walks forward and P2 stays"),
  **FIXED AGAIN s231 + USER-VERIFIED s232** (2027-01-02 play receipt: "P2 Horizontal teleport
  works fine"; vertical "does everything correct" except a residual mid-jump edge case). The f5
  play gate for the core teleport fix is CLOSED. Residual: vertical teleport firing while P1 is
  mid-jump between branches can still kill P2 — split to **F-032**, DOCUMENTED + ACCEPTED by the
  user (no fix planned; the teleport is a safety guard, not a game mechanic). Evidence
  logs_teleport_P2_death2.zip (.replay 540380 B).
- **ROOT CAUSE (s231, CONFIRMED by probe — TWO parts):**
  (1) COLL DESYNC (=> F-031 air-walk): position-only teleport pokes world X/Y (ctx+$16/$18)
  but NOT the collision box (ctx+$20/$22/$24/$26). Integration $002752 adds impulse to world
  pos AND coll box but never recomputes coll from world pos, so a position poke DESYNCS them
  (MEASURED: obj2 wy=00C8 vs coll Y1=0100, offset 0x38 vs normal 0x18). Ground clamp $00453E
  reads coll Y1 => settles obj2 against the stale box => air-walk (s168 invisible-floor pattern).
  (2) HAZARD DESTINATION (=> death): placing obj2 at P1's current X (or +$18) lands it on a
  hazard P1 is only PASSING THROUGH (P1 moving/invuln); obj2 STAYS there and repeated hazard
  self-dmg drains the shared pool. MEASURED: obj2 at 027E near the 02B0 thorn band.
- **FIX (s231, host):** teleport obj2 to just BEHIND P1 (opposite P1 velX FF1A44: vx>0 ->
  P1x-$18, vx<0 -> P1x+$18, vx==0 -> P1x) = traversed safe ground, 32px above (P1y-$20) so it
  drops + ground-clamp settles; FORCE obj2 coll box to P1's shape at the new position
  (guarantees coll/world sync). Position-only / preserve state words (s228 diag).
- **PROOF (s231):** walk-away probe (s231-coop2-walkaway.input, P1 walks, P2 STAYS): teleport
  to=0266,00A8 (behind P1), obj2 takes NO damage (obj2 invuln FF0271 never nonzero; the pool
  drain was P1's FF0248/FF0266 on the thorn route, NOT obj2), obj2 ctx never LOST. RUN_DONE
  7801 b8805d336665d7f5. Teleport probe coll-sync y1=00E0 both dims. Battery +6/platform.
- **Links:** F-025 (s228 far-distance guard), F-030 (teleport needs an existing obj2), F-031
  (air-walk, shared coll-desync cause, fixed together), ROADMAP 3f f6, SESSIONS
  s228/s229/s230/s231, RAM_MAP s168 (invisible floor / ground clamp) / s228 / s230 / s231,
  ANCHORS "f6 (s231)".

### F-026 — Co-op P2 can't dig garbage piles (hold DOWN on a garbage heap)
- **Reported:** 2027-01-01 (user message), playable win64 s224 build, US, PC.
- **Expected (user words):** "By holding DOWN while standing on garbage heap player should
  start digging until item found and picked." P2 can't; P1 can (each replay shows P2 fail
  then P1 succeed).
- **Evidence:** playable/boogerman-engine-win64/logs_dig_garbage_pile.zip (from-boot, 3615
  exec, complete). Faithful replay on the saved s224 exe (BUILD 7b56b114) matched ALL 3615
  executions; obj2 alive (no HALT/freeze/DUP, ctx FF1B6E), moves through walk/jump/idle but
  the dig never starts / produces an item.
- **ROOT CAUSE (s233, worker RE + capstone VERIFIED):** PLAYER-side, not a world object.
  The crouch entry 008642 sets plain crouch 008664 #B9EE (-> C0 stub), then scans the floor
  tile class **0x4E** (diggable garbage heap) via 008672 jsr $0042F6; ON the heap it sets the
  DIG continuation **008682 #B848** (dig entry). The sibling crouch sub-state does the same
  at 008620 -> **008630 #B85E** (dig loop head). s212 mis-classified BOTH 008682/008630 as
  plain crouch and overrode them to C0 ($034220), so obj2 crouched on the heap but never ran
  the dig handler. B848..B9EE is object-generic (ctx anims 32/1E7/1E8.. + $4B8C/$49B0 +
  shared FF027A/7C dirt-effect staging via $34E0 inline params + 00B9C6 jsr $3A2E mask 0x200
  + 00B9D8 jsr $36BA d0=1 releases the buried item; NO FF1A0E/FF0502/FF1A44 reads).
- **FIX (s233, guest-native, P1 untouched, OFF installs nothing):** generator OVERRIDES
  restore 008682->B848 + 008630->B85E (CONT_OVERRIDE; the s216 restore-object-generic
  pattern). They run at their ORIGINAL addresses (bra.w A96A/B85E in original space => no
  branch-range hazard; $34E0 inline params correct in original ROM). The heap/buried-item
  target is a guest object => the s221 h1 hit-stub takes its byte-faithful std path. Plain
  crouch (008664 B9EE / 008612 BA04 -> C0) unchanged. Site count stays 251.
- **PROOF (s233):** staged probe tools/s233-coop2-dig.input (obj2 poked onto the level-1 heap
  tile wx=0121 wy=00E8, coll synced + P2 DOWN): pc=0307D4 (008682 copy) writes **B848**
  (pre-fix wrote 034220 C0), dig loop B85E + anims B92A/B940/B956/B96C cycle; RUN_DONE 8001
  343d1d9575abe493, no HALT/DUP. ALSO the user dig replay route on the fixed exe shows obj2
  resume B848/B85E + anims at f2833/f2923 (confidential). Battery +dig checks/platform.
- **Status:** FIXED s233, **USER-VERIFIED s234** ("P2 garbage digging works fine"; faithful
  replay-diagnostic of logs_s233_testing.zip on the saved s233 exe: all 12114 executions
  matched, obj2 resume B848/B85E at f2375). Dig feel/item pickup confirmed in play.
- **Links:** F-017 (world interaction), F-016 (actions), F-027/F-028 (stomp, same session),
  ROADMAP 3f f6, SESSIONS s226/s233/s234, RAM_MAP s233, ANCHORS "f6 (s233)".

### F-027 — Co-op P2 can't destroy breakable objects by jumping on them
- **Reported:** 2027-01-01 (user message), playable win64 s224 build, US, PC.
- **Expected (user words):** "Player should destroy some objects by jumping on them." P2
  can't; P1 can.
- **Evidence:** playable/boogerman-engine-win64/logs_jump_on_breakable_obj.zip (from-boot,
  3774 exec, complete). Faithful replay matched ALL 3774; obj2 alive (no HALT/freeze/DUP),
  jumps/lands but the breakable object is not destroyed.
- **ROOT CAUSE (s233, worker RE + capstone VERIFIED — SAME mechanism as F-028 AND C2
  jump-pad):** PLAYER-side landing/stomp path, NOT a world-object P1-hardcode. The airborne
  handler queries gate-class-2 objects (009374 move.w #2,d0 jsr $3A2E mask 2; "stompable/
  bounceable" = enemies + breakables + jump-pads, 35 guest objects set move.w #2,(2C,a4))
  when falling (00936A velY>=0). On a hit: guard 009382 cmpi.l #$CC72,$48 bgt 93A4, then
  009396 move.l #CCCA,$48 = the stomp/bounce handler CCCA (00CCCA velY:=$F700 bounce;
  00CD06 jsr $36BA d0=1 damages the gate-2 target via ctx+$A slot => breakable hp->0
  destroys). TWO stacked blockers for obj2: (1) 009396 was CONT_IDLE ($0325E4); (2) the
  kept-original guard 009382 ALWAYS diverted obj2 (its cave fall resumes $032ACC/$032C20
  are numerically > $CC72) => obj2 never reached 009396 (no freeze, no break). Projectile
  damage already works for obj2 because it runs from the SPAWNED projectile object, not
  this landing handler.
- **FIX (s233, guest-native, shared with F-028/C2):** 009396->CCCA (CONT_OVERRIDE) + 009382
  BRA.W to a NORMALIZING guard stub $034500 (subtract delta for cave-copy resumes then
  cmpi #$CC72, else cmpi direct; preserves D0; tail-JMP continue/skip). A plain threshold
  shift to $034DC4 is UNSAFE (restored-original handlers CD4E/CD7E/CEF8/CF70/D202 > CC72
  but < 034DC4 would wrongly pass). CCCA object-generic; target is a guest object => s221
  h1 hit-stub std path. Site count 250->251.
- **Status:** s233 fix (guard stub + CCCA restore) **FAILED in play — USER REPORT s234**
  ("Jumps on breakables/enemies/jumppad/checkpoint don't work"; logs_s233_testing.zip).
  **RETRACTED the s234 initial "airborne bypass / never reaches 009374" claim** — it was a
  LOG-DECODING ERROR (OBJ-TL logs the LOW WORD of ctx+48 printed %06X: `v=002ACC` IS
  `0x032ACC`=A97A, not address 0x002ACC; `res=` in COOP2-POSE is ctx+4, not ctx+48; and
  pc=0314C6/0314D4 write no tapped address so their absence proves nothing). Worker RE +
  main-thread verification on the faithful replay (all 12114 execs matched, obj2 FF1B6E):
  obj2 runs the SAME airborne state machine as P1, sets A97A (032ACC x35) / AACE (032C20
  x20), reaches 00936A and EXECUTES the query 009374 every descending frame (POSE res=
  0093DE/0094A8 are only reachable past the query). The query 003A2E is object-generic
  (querier box from $20/22/24/26(a4), a4-relative — capstone-verified, NOT P1-absolute).
  P1 stomps in this replay (f3511 pc=009396->CCCA, f3513 pc=00CCCA bounce F700; again
  f5355). **RETRACTED the s234 "query returns D0=0 / no overlap / positioning" claim** —
  it was WRONG: obj2's query slot (ctx+$A = FF1B78) IS written at pc=003A98 (the 3A2E hit
  path) with gate-2 target slots 2/4/6/$C at f2825/3725/5005/5701/8423... => the query
  HITS. (The s234 grep `v=0000` also matched `v=000002`, misread as zeros.)
  **TRUE ROOT CAUSE (s235, two stacked bugs in the s233 fix, isolated via a stub marker +
  branch-NOP isolation):**
  (1) GUARD CCR BUG: the s233 normalizing guard stub restored D0 via `move.l (a7)+,d0`
  BETWEEN `cmpi.l #CC72,d0` and `bgt.s`, which disturbed the condition codes the branch
  reads (recomp lazy-CCR), so bgt was wrongly TAKEN (skip) even for normalized resumes
  < CC72. Marker proved the stub ran + normalized to AB3C/AA2A (< CC72) yet obj2 skipped;
  NOP-ing the bgt made obj2 write CCCA at every hit => the branch was the bug.
  (2) AIRBORNE RE-ASSIGN HAZARD: after the guard let CCCA through, 009310 cmpi.l #A97A
  (s218 CONT_SHIFT'd to $032ACC) mis-compared the ORIGINAL CCCA ($0000CCCA < $032ACC) and
  fell through to the A97A/AACE re-assign (009326/00933E), OVERWRITING CCCA before the
  dispatcher ran it (measured pc=031478/031490 rewrite 032ACC/032C20 over CCCA every frame).
- **FIX (s235, guest-native, P1 untouched, OFF installs nothing):** (1) rewrote the stomp
  guard stub to use D1 scratch (no push/pop; D0 query result preserved for 009394 bclr)
  with CMPI immediately before BGT (tools/s233-coop2-stomp.asm, 46 B). (2) added a second
  normalizing stub at $034540 for 009310 (tools/s235-coop2-airborne.asm, 46 B; site
  CONT_OVERRIDE BRA.W {60,00,30,dc}); normalizes cave resumes then cmpi #A97A, tail-JMP
  03146E (00931C re-assign) / 03149E (00934C skip). Site count stays 251.
- **PROOF (s235):** converted user route on the fixed exe: obj2 query hit -> pc=0314E8
  CCCA -> pc=00CCCA bounce velY F700 -> pc=00CCE6 yield, at f2825/3725/5005... (the FULL
  stomp now runs). No HALT/DUP. Dig still passes (RUN_DONE 343d1d9575abe493 unchanged).
  Battery: static guards (dig 8630/8682, stomp 9396/9382, airborne 9310, D1/CCR, both stub
  normalize checks, count 251) + dig behavioral probe. Stomp trigger feel = f5 user play
  re-gate (a repo-reproducible staged stomp probe is blocked: a frozen target above obj2
  acts as a ceiling and blocks the jump; the converted user route is the behavioral proof).
- **Status:** FIXED s235 + **USER-VERIFIED s236** (2027-01-03 play receipt: "P2 Jump on
  breakables work"). The f5 play gate for stomp-breakable is CLOSED. Evidence
  logs_s235_testing.zip (from-boot, .sav 0 B, 11270 exec; BUILD f9ae44fc = the s235 playable
  exe). NOTE: the SAME receipt shows the jump-pad (C2) still FAILS => the s233/s235 "C2 =
  same stomp mechanism" inference was WRONG for the jump-pad (see F-017 C2, REOPENED s236).
- **Links:** F-028 (stomp enemies, SAME mechanism), F-017 C2 (jump-pad, REOPENED s236 —
  NOT the stomp mechanism), F-026 (dig, same session), ROADMAP 3f f6, SESSIONS
  s226/s233/s234/s235/s236, RAM_MAP s233/s234/s235, ANCHORS "f6 (s233)" / "f6 (s235)".

### F-028 — Co-op P2 can't hurt/kill enemies by jumping on them (stomp)
- **Reported:** 2027-01-01 (user message), playable win64 s224 build, US, PC.
- **Expected (user words):** "Player should hurt / kill enemies when jumping on them." P2
  can't; P1 can. NOTE: distinct from burp/throw projectile damage, which IS confirmed
  working for P2 (F-017 s222 receipt) — this is the stomp/landing mechanic.
- **Evidence:** playable/boogerman-engine-win64/logs_jump_on_enemies.zip (from-boot, 4127
  exec, complete). Faithful replay matched ALL 4127; obj2 alive (no HALT/freeze/DUP),
  jumps/lands on enemies but they are not hurt/killed.
- **ROOT CAUSE (s233, worker RE + capstone VERIFIED — IDENTICAL to F-027 and C2 jump-pad):**
  one landing/stomp path. The airborne query 009374 jsr $3A2E mask 2 finds gate-class-2
  objects (enemies type 5 e.g. 00D79C set move.w #2,(2C,a4)); on a hit while falling the
  guard 009382 cmpi.l #$CC72,$48 then 009396 move.l #CCCA,$48 runs the stomp/bounce handler
  CCCA (bounce velY $F700 + 00CD06 jsr $36BA d0=1 damages the enemy => hp 1->0 -> destroy
  tail 00DEAA, score 0037C0). obj2 was blocked by the SAME two issues: 009396 CONT_IDLE +
  the kept-original guard always diverting obj2 (cave fall resumes > CC72). NOT an enemy
  P1-hardcode (FF1A0E abs scan = 26 hits all in engine core, zero in handler space; FF0502
  outside the cut only in menus/title/level-2).
- **FIX (s233, shared with F-027/C2):** 009396->CCCA + 009382 normalizing guard stub $034500
  (see F-027). Site count 250->251.
- **Status:** s233 fix **FAILED in play — USER REPORT s234**; **FIXED s235** (same as
  F-027; one mechanism). RETRACTED both s234 claims ("airborne bypass" = log-decoding
  error; "query D0=0 / no overlap" = misread grep). The query HITS gate-2 targets; the
  s233 guard stub had a CCR bug (move.l between cmpi/bgt => bgt wrongly skipped) AND the
  009310 airborne re-assign overwrote the original CCCA. s235 fixed both (D1-scratch guard
  + 009310 normalizing stub $034540). PROOF: converted user route shows obj2 query hit ->
  CCCA -> bounce F700 (pc=00CCCA) at f2825/3725/5005. **USER-VERIFIED s236** (2027-01-03
  play receipt: "P2 Jump on enemies work"; logs_s235_testing.zip). The f5 play gate for
  stomp-enemy is CLOSED. See F-027 for the full root cause + evidence.
- **Links:** F-027 (stomp breakable, SAME mechanism), F-017 C2 (jump-pad, REOPENED s236 —
  NOT the stomp mechanism), F-017 (burp/throw damage confirmed), F-026 (dig, same session),
  ROADMAP 3f f6, SESSIONS s226/s233/s234/s235/s236, RAM_MAP s233/s235, ANCHORS
  "f6 (s233)" / "f6 (s235)".

### F-025 — Co-op P2 off-screen after RETURN level transition (sewers -> Level 1 flush)
- **Reported:** 2027-01-01 (user message), playable win64 s224 build, US, PC.
- **Symptoms (user words):** "Now P2 successfully flushes and both appear in the sewers. I
  was able to finish sewers and flush back (by P2) to Level 1 BUT only P1 appeared on
  Level 1. P1 [sic: P2] was not there, either he did not spawn or spawn invisible or spawn
  at wrong place off screen - I don't know." => F-024 FORWARD flush USER-VERIFIED (both
  appear in sewers); the RETURN direction exposes a new spawn-position bug.
- **Evidence:** playable/boogerman-engine-win64/logs_back_from_sewers_P2_not_spawns.zip
  (from-boot, 29551 exec, complete; [coop] mode=1 + [cheats] lives=1). Faithful replay on
  the saved s224 exe (BUILD 7b56b114) matched ALL 29551 executions.
- **ROOT CAUSE (s225, PROVEN via faithful replay + OBJ-TL):** obj2 IS re-created after the
  return (ctx LOST -> REFOUND FF1ABE) — NOT a spawn failure. But the stub re-spawns obj2 at
  the level's DEFAULT start (wx=0098 @f27717, pc 002D80) while P1 re-spawns at the
  transition's RETURN POINT (wx=1378 @f27702, pc 002D80). ~4832 px apart; camera follows P1
  => obj2 far OFF-SCREEN left. obj2 is alive + responsive (walks 0098->0063 on P2 input),
  just invisible to the user. Forward flushes (Level 1 -> sewers) work only because the
  spawn point there EQUALS the level start (both at wx=0098). Transition sequence measured:
  f11333 L1->sewers (mode 24), f12683 death/respawn->L1, f20283 ->sewers, f27621 return
  flush->L1 (mode 10, the bug). The stub's post-transition obj2 re-creation uses a fixed
  spawn instead of tracking P1's actual spawn position.
- **FIX (s228, host-side, P1 untouched, OFF installs nothing):** boogerman_coop2_frame now
  tracks P1's LIVE worldX/worldY (FF1A24/FF1A26) into the stub's spawn words $034200/02
  (= P1+$18 / P1-$20) EVERY gameplay frame, gated on FF1A5C!=0 (the stub's own create gate
  => P1 position valid). The frame hook fires at the $000776 instruction hook immediately
  BEFORE the stub's spawn scan, so the words are fresh before every re-create (race-free);
  it runs even while obj2 is LOST. So after ANY transition (return, forward, death/respawn)
  obj2 re-creates BESIDE P1, on-screen. Env GENESIS_COOP2_SPAWN_X/Y overrides still skip
  tracking (staged-probe geometry preserved). No stub/site-table change (count stays 250);
  the [COOP2] ctx REFOUND marker now carries wx/wy.
- **PROOF (s228):** staged return-transition probe (s228-coop2-return.input): return point
  FF0A58=1378 survives the L1 load => P1 re-spawns at wx=1378, obj2 REFOUND ctx=FF1ABE
  **wx=1390** (P1+$18) beside P1, then walks on P2 RIGHT (1390->14E9). Mode commit
  pc03097C FF0258=1 / pc030984 FF0244=1010; no HALT, no DUP; RUN_DONE 1ccf4f89beb0865c.
  Pre-fix obj2 re-created at the frozen 0098 (~4832px off-screen). Battery +18/platform
  (return + teleport ON/OFF). The full return feel = f5 user play re-gate (flush to sewers
  AND back, P2 visible both ways).
- **Status:** FIXED s228 + **USER-VERIFIED s229** (2027-01-01 play receipt: "Toilet warp
  back to Level 1 works"). The f5 play gate for the RETURN transition is CLOSED. The
  teleport safety-guard placement refinement is split to **F-029**; the Level-2
  missing-spawn (gameplay-mode gate too narrow) to **F-030**. Root cause proven s225.
- **Companion safety request (s226, user; dimensions clarified s227) — IMPLEMENTED s228:**
  ALSO added a far-distance safety net — teleport P2 to P1 when P2 is more than 1.5x the
  visible-area WIDTH away horizontally OR more than 1.5x the visible-area HEIGHT away
  vertically. BOTH dimensions count (s227 user: "There are some levels that are too vertical.
  1.5 x both dimensions should be considered."). This is an EXTRA guard against P2 getting
  lost off-screen, **NOT the F-025 fix** (the spawn-position remedy above is the correct/
  intended one; the teleport does not substitute for it). Distinct from the rejected
  continuous leash (s219 camera-follows-P1 accepted): a one-shot reposition only when P2 is
  very far (distance clears after => not a constant tether). Implementation: signed 16-bit
  deltas; thresholds 1.5x(320+2*g_ws_margin)=480/600 horiz, 1.5x224=336 vert; POSITION-ONLY
  reposition to P1+$18 (state words preserved => obj2 stays responsive; s228 diag found
  zeroing motion/state words stalled idle->walk). Armed for launcher co-op play ([coop]
  mode=1); env-armed probes inert unless GENESIS_COOP2_TELEPORT=1 (=0 forces off, used to
  isolate the s222 menu fatal-hazard probe). Marker [COOP2-TELEPORT]. Probe
  s228-coop2-teleport.input: ON fires dx=560 (horizontal) + dy=384 (vertical), obj2 walks
  after; OFF (same probe) no teleport. OFF-safe (co-op OFF => never runs). **s229 play
  receipt: the guard fires but places P2 under the ground / kills him => placement
  refinement split to F-029 (teleport ABOVE P1, wy-$20, so the ground clamp settles him).**
- **Links:** F-024 (toilet/level exit, forward user-verified), F-017 (world interaction),
  ROADMAP 3f f6, SESSIONS s225/s226/s227/s228, RAM_MAP s228, ANCHORS "f6 (s228)".

### F-024 — Co-op P2 controls stop after toilet warp / flush (s223 build play-test)
- **Reported:** 2027-01-01 (user message), playable win64 refreshed at s223, US, PC.
- **Symptoms (user words):** "Tested and confirming that nose warp is working. Found one
  more case where P2 controls stop working - P2 attempt to toilet warp (flush)."
  => F-023 nose fix USER-VERIFIED; the toilet flush is the next world-interaction gate.
- **Evidence:** playable/boogerman-engine-win64/logs_toilet_warp_P2_hang.zip (feedback
  replay set; from-boot, .sav 0 B, 15254 exec, complete session). Live settings at play:
  [coop] mode=1, [cheats] lives=1, rewind enabled=1 (2543 periodic snapshots, 0 restores).
- **ROOT CAUSE (s224, PROVEN via faithful replay — all 15254 recorded executions matched
  on the saved s223 playable exe BUILD fd670a18, no global HALT, no duplicate obj2):**
  the toilet flush routes obj2 into the LEVEL-EXIT handler family that s223 left
  CONT_IDLE on purpose. P2 walks to wx=11A8, UP at f14549 enters the toilet state
  (00959C handler AA5A entry anim, completes f14553), then the flush at f14575 runs
  site 0087F8 `move.l #$CA8C,$48` — CONT_IDLE => idle hub 0325E4. The exit wait loop
  008806-008826 (jsr $4970/$31E0/$453E, yield $3A14, `tst +4C; bmi $882A`) never exits
  because the idle hub never sets +4C=-1 (only the CA8C handler's $49AA tail does).
  obj2 resume oscillates 030964/030970 (=008812/00881E) to session end; wx stuck 11A8.
  Mode FF0244 stayed 10 (the 00882A commit `FF0244:=FF0A98; FF0284|=5` never ran).
  EXACT s216 rope / s223 nose pathology, in the exit family (0087F8 CA8C / 008848 CAD0).
- **FIX (s224, guest-native, P1 untouched, OFF installs nothing):** site CONT_OVERRIDE
  restores the ORIGINAL above-cut exit handlers 0087F8->CA8C + 008848->CAD0 (object-generic
  VERIFIED: CA8C = ctx+54 anim + $4B8C/$49B0/$4AF2/$49AA + $6F82 sound whose inline params
  live in the ORIGINAL ROM; CAD0 -> AA90 $49AA done-loop; NO numeric cmpi targets
  CA8C/CAD0 anywhere in the ROM — compare-scan). **DESIGN REVERSAL of s223** ("exit family
  stays idle"): the toilet IS a level exit, so obj2 must complete it — the 00882A mode
  commit (FF0258++, FF0244:=FF0A98, FF0284|=5) advances BOTH players (natural co-op: either
  partner can trigger the exit); the s209/s210 arena-reset hardening re-creates obj2 in the
  new level. Host hook adds [COOP2] ctx REFOUND (re-detection after the transition wipe).
  Site count stays 250 (2 CONT_IDLE->CONT_OVERRIDE in place; CONT_IDLE 13->11,
  CONT_OVERRIDE 36->38).
- **PROOF (s224):** converted replay route on the fixed exe: flush f14575 -> handler CA8C ->
  $49AA done -> mode commit f14653 (pc 03097C FF0258 0->1, 030984 FF0244:=1024, 03098E
  FF0284|=5) -> mode 0x24 -> ctx LOST -> REFOUND ctx=FF1C1E -> obj2 WALKS on P2 LEFT/RIGHT
  in the new level (121 distinct wx). No HALT, no DUP. Staged probe s224-coop2-exit.input
  (exit wait loop resume 030958 + handler CA8C + dest FF0A98=1024): commit/mode/refound/
  responsive/nohalt/nodup/done-run (RUN_DONE 8bd48530472cc890). Battery +10/platform. The
  full toilet feel = f5 user play re-gate.
- **Status:** FIXED s224 + FORWARD USER-VERIFIED s225 (2027-01-01 receipt: "P2 successfully
  flushes and both appear in the sewers"). The RETURN direction (sewers -> Level 1) exposes
  a separate spawn-position bug, split to **F-025** (obj2 re-spawns off-screen at the level
  start while P1 spawns at the return point). Replay zips confidential/local-only
  (gitignored), NOT committed.
- **Links:** F-023 (nose, same family, USER-VERIFIED), F-025 (return-transition spawn),
  F-017 (world interaction), ROADMAP 3f f6, SESSIONS s224/s225, RAM_MAP s224, ANCHORS "f6 (s224)".

### F-023 — Co-op P2 controls stop after UP at the big-nose gate (s222 build play-test)
- **Reported:** 2026-12-31 (user message), playable win64 refreshed at s222, US, PC.
- **Symptoms (user words):** "during latest playtest I went further into the level
  till big nose (up key moves character to different place). P2 attempt to interract
  with nose using up key stops P2 controls (P1 still moves)."
- **Evidence:** playable/boogerman-engine-win64/logs_nose_gate_P2_hang.zip (feedback
  replay set; from-boot, .sav 0 B). User note: the controller was DISCONNECTED before
  closing the game => expect an input-device anomaly at the replay tail (not the bug).
  Live settings at play: [coop] mode=1, [cheats] lives=1 (infinite lives ON),
  rewind enabled=1, P2 keyboard (IJKL) + gamepad.
- **Context:** P2-only stall (P1 keeps moving) = the F-018 multi-rope / F-015 family
  (obj2-local wait loop / idle-redirected or above-cut handler), at a world-interaction
  gate: the big nose is an UP-to-enter warp/transition ("moves character to different
  place"). F-017 world-interaction residual territory (C2/C3 class).
- **ROOT CAUSE (s223, PROVEN via faithful replay — all 15198 recorded executions
  matched on the saved playable exe, no global HALT):** TWO bugs.
  (1) The nose UP path: P2 UP at f13765 runs the guest door-entry path 00842E-0084EC;
  site `00845A move.l #$CD4E,$48` (entry-anim handler) was CONT_IDLE (-> 0325E4), so
  the `00847A tst +4C; bmi` wait loop never exited (the idle hub never writes +4C=-1;
  only the handler's $49AA tail does) => obj2 frozen forever (resume 0305C6/0305CC,
  wx stuck 0F38). Same pathology as s216 rope.
  (2) INVISIBLE DUPLICATE: the stub's cave-only resume scan ([030200,0334E0)) misses
  obj2 while it runs ORIGINAL ROM handlers (s216-restored rope handlers) or yields at
  the rope trampoline $034266 (above COPY_END) => the stub thinks obj2 is lost and
  spawns a second obj2 (f9025 in this replay, ctx FF1C76, spawn X=0098 off-screen).
  The duplicate ANSWERS P2 input off-screen, masking the visible freeze.
- **FIX (s223, guest-native, P1 untouched, OFF installs nothing):**
  (1) site CONT_OVERRIDE restores the ORIGINAL above-cut door handlers (object-generic
  VERIFIED: CD4E/CD7E pure ctx+54 anim + $4B8C/$49B0/$49AA; D202 = $4AF2 park + $49AA;
  CF70/CEF8 anim + $6F82 sound whose inline params live in the original ROM; $84F0 warp
  reads ctx+0A door type + door-set destination globals FF0A9A-FF0AA8; NO numeric cmpi
  targets these constants anywhere in the ROM): 008340->CF70 (landing), 00837C->CEF8
  (getup), 0083E2->D202 (variant A completion), 00845A->CD4E (entry), 0084B4->CD7E
  (exit). The level EXIT family 0087F8/008848 stays idle-redirected ON PURPOSE (00882A
  writes mode FF0244 + commit FF0284 — obj2 must not trigger a global level transition).
  (2) stub scan_type fallback: type==5 && dispatch idx==$50 (stub-set at create,
  obj2-unique — guest objects can be type 5 but never idx $50); host hook mirrors the
  fallback + emits [COOP2-DUP] if >1 obj2 ever exists. Site count stays 250 (5
  CONT_IDLE->CONT_OVERRIDE in place; CONT_OVERRIDE 31->36).
- **PROOF (s223):** converted replay route on the fixed exe: only 2 stub creates
  (f1857/f5299), NO duplicate at f9025; UP at f13765 -> handler 00CD4E -> entry anim ->
  $49AA done -> warp write pc=03067E wx 0F38->0F98 (FF0A9A) -> exit anim 00CD7E ->
  second UP f13867 warps back (pc=0306B2, FF0A9E) -> obj2 WALKS away under P2 control
  (responsive to session end f14827+). No HALT; P1 progression matches the recording.
  Battery +15 checks/platform (5 static site guards + stub-scan guard + staged door
  probe s223-coop2-door.input: entry anim/warp/exit anim/responsive/nohalt/nodup/done +
  no-DUP across all coop2 probes). The full nose feel = f5 user play re-gate.
- **Status:** FIXED s223 + **USER-VERIFIED s224** (2027-01-01 play receipt: "Tested and
  confirming that nose warp is working"). The f5 play gate for the nose is CLOSED.
  Replay zip confidential/local-only (gitignored), NOT committed.
- **Links:** F-017 (world interaction), F-018 (same P2-only stall class), F-024 (toilet,
  same exit-family class), ROADMAP 3f f6, SESSIONS s223/s224, RAM_MAP s223, ANCHORS "f6 (s223)".

### F-022 — Co-op P2 should look a bit different from P1 (LOW-PRIORITY polish, user s222)
- **Requested:** 2026-12-31 (s222 receipt), US, PC. User words: "Make P2 a bit
  different-looking from P1. Example: darker skin color. Anything that's easy to
  implement. If not possible without breaking animations — then skip this item."
- **Scope:** a palette/tint distinction for obj2 only (P1 untouched). Must NOT break
  obj2's animation (the guest-native copy shares P1's tile art; a palette-row remap or
  per-object palette swap is the candidate). If it risks the animation parity, SKIP.
- **Status:** new — LOW-PRIORITY later work (after C2/C3 + co-op ships). Not started.
- **Links:** F-017 (coop2), ROADMAP low-priority polish.

### F-021 — Cape color should reflect hits-to-die (LOW-PRIORITY polish, user s222)
- **Requested:** 2026-12-31 (s222 receipt), US, PC. User words: "Make cape colors
  distinct to number of hits to die. Any colors work. Example: blinking, purple, red,
  orange, yellow."
- **Context:** the s221 bigger co-op start (4/5 hits) has no distinct cape visual above
  the 3-hit tier (the cape/HUD only draws up to 3). This asks for a per-health-level
  cape color so the shared pool's remaining hits are readable.
- **Status:** new — LOW-PRIORITY later work (after C2/C3 + co-op ships). Not started.
- **Links:** F-017 sub-step B (bigger start caveat), ROADMAP low-priority polish.

### F-020 — Co-op P2 fart-fly (pepper power-up) does not work (s216 build play-test)
- **Reported:** 2026-12-29 (s217 play receipt), playable win64 refreshed at s216,
  US, PC.
- **Symptoms (user words):** fart-fly does not work; it needs the pepper item picked
  up first.
- **Context / likely cause:** P2 cannot pick up items at all (F-017), so P2 cannot
  obtain the pepper that enables fart-fly. **s219 CONFIRMED the gate:** P1 picked
  pepper => P1 fart-fly became an ability (single-player path intact); P2 fart-fly
  did NOT work and P2 attacks stayed green — because obj2 reads a PRIVATIZED copy of
  the power-up flag (FF0241->FF0243) that P1's pepper never sets.
- **RESOLUTION PATH (user design s219 = SHARED ABILITIES):** once obj2 reads the same
  shared power-up flag P1 uses, P1's pepper pickup grants fart-fly to BOTH — no P2
  pickup needed. REMAINING QUESTION for the F-017 slice: with the flag shared, does
  obj2's fart-fly ACTION path work (fart-boost states 009168/009180 are in-cut, but the
  flight handler may be another above-cut idle-redirect, F-016 family)? Verify after
  the shared-flag carry-over.
- **FIX (s220, guest-native, P1 untouched, OFF installs nothing):** un-privatized the
  pepper flag FF0241 (generator FLAGS removed 0x0241:0x0243) so obj2 reads the SAME
  shared flag P1 uses — any player's pepper pickup grants fart-fly to BOTH. Fart-fly
  path is in-cut (flight loop 009ACE, poses BA92/BA20 restored s216); restored the
  meter-empty fall pose CC16 (00916E CONT_OVERRIDE). Gate 009418 is in the AIRBORNE
  state: JUMP (B) + hold C in mid-air (pepper + meter>0) => fly, meter drains, fall when
  empty. Headless proof (s220-coop2-f017.input, FF0241=1 staged): flight BA92/BA20 +
  meter drain + fall CC16, no HALT, deterministic. Battery +10 coop2-f017 checks/platform.
- **Status:** FIXED s220 + **USER-VERIFIED s221** (2026-12-30 play receipt: "P2
  fart-fly ... working"). Battery Win 144/148+4-drift Linux 134/134 OFF EXACT. The
  f5 play gate for fart-fly is CLOSED.
- **Links:** F-017 (shared-ability design, sub-step A done s220 + user-verified s221),
  F-016 (action repertoire, fixed s218), ROADMAP f6, SESSIONS s217/s219/s220/s221,
  ANCHORS "f6 (s220)".

### F-019 — Co-op P2 rope fast-slide (DOWN) plays the wrong animation (s214 build play-test)
- **Reported:** 2026-12-29 (s215 play receipt), playable win64 refreshed at s214,
  US, PC.
- **Symptoms (user words):** pressing DOWN while on the slimy rope to increase
  sliding speed plays an INCORRECT animation, but the speed still increases
  correctly.
- **ROOT CAUSE (s216, PROVEN):** the DOWN fast-slide handler set `009E7C move.l
  #$C608,$48(a4)` was idle-redirected (CONT_IDLE -> 0x0325E4), so obj2 played the
  idle pose instead of the fast-slide pose; the speed still worked because
  `009E8A` sets ctx+38=$500 independently of the handler. Same rope-handler family
  as F-018.
- **FIX (s216):** site `009E7C` CONT_OVERRIDE restores the original object-generic
  fast-slide handler `$C608` (with the other rope handlers). Headless proof:
  pc=031FCE (=009E7C) now writes ctx+48=0x00C608 (was 0x0325E4).
- **Status:** FIXED s216 + USER-VERIFIED s217 (2026-12-29 play receipt: DOWN on a
  rope to fast-slide now plays the CORRECT animation).
- **Links:** F-018 (rope), F-016 (action repertoire), ROADMAP f6, SESSIONS s215/s216/s217.

### F-018 — Co-op rope slide FREEZES the game (s212 build play-test) — GAME-BREAKER
- **Reported:** 2026-12-28 (s213 play receipt), playable win64 refreshed at s212,
  US, PC.
- **Symptoms (user words):** P2 can slide down the green slimy rope with the
  CORRECT animation, BUT when he reaches the rope tip the game FREEZES FOR BOTH
  PLAYERS. In the later multiple-ropes sequence (player moves tip to tip), if P2
  jumps there then ONLY P2 controls freeze while P1 can still move.
- **ROOT CAUSE (s214, PROVEN via faithful replay + disasm):** the rope-exit branch
  `009EA4 bne.w $80A8` (and `009BFC`) targets `$80A8` = yield + re-enter coroutine
  head, which is BELOW the cut start `0080AE`. The s188 generator's below-cut
  BRANCH_SHIFT "shrink disp by delta" is broken: a 16-bit branch from the copy
  (`$031FF6`) cannot reach `$0080A8` (~`$28000` away, beyond the ±32KB range), so the
  displacement wraps and obj2 lands at `$0380A8` (garbage `FF00`) => interpreter HALT
  => BOTH players freeze. Fires exactly at the rope tip (the `$453e` query returns
  nonzero). Replay on the saved exe matched all 6292 executions and HALTed at
  `$0380A8` at ~f5933. **RETRACTED (s215):** the earlier guess that the P2-only
  multi-rope variant was the same below-cut branch class is DISPROVEN — it still
  freezes after the s214 branch fix, so it is a DISTINCT obj2-local stall (needs
  its own RE; repro logs_multiple_slimy_ropes.zip, s215).
- **FIX (s214):** cave trampoline `$034260` = `jsr $3a14` (yield) + `jmp $030200`
  (obj2 head copy), replicating `$80A8` for obj2; both below-cut rope-exit branches
  redirected to it (within 16-bit range). Headless proof: fingerprint-matched replay
  on the fixed exe matches to execution 5933 exactly, then diverges there with NO
  HALT; obj2 resume PC = trampoline+6 (`$034266`) => re-enters head, responsive.
- **ROOT CAUSE (s216, multi-rope P2-only, PROVEN via replay + taps):** the on-rope
  hang/climb state loop `009CD4` exits ONLY when its handler sets ctx+4C=-1
  (`jsr $49AA`). The generator idle-redirected 10 rope handler sets (CONT_IDLE ->
  0x0325E4); the idle hub never sets ctx+4C=-1, so obj2 froze. Trigger at f9933:
  P2 RIGHT-held climb `009D86 move.l #$BC8E,$48` -> idle hub. (The hang worked only
  by accident: the s70 disasm desync at 009CAA/009E42 left those un-site'd, keeping
  the original $C45C/$C580 pointers.) The $42F6-type28 "contact" is the HURT check
  (red herring); B-jump escapes but direction-held re-sticks on the next rope.
- **FIX (s216):** site-table CONT_OVERRIDE restores the ORIGINAL above-cut rope
  handler pointers (NOT cave-copied — they are object-generic, pure (a4) ctx, and
  the state machine compares ctx+48 numerically vs the kept original constants
  009D68/009DCA/009E02, so a cave 0x03xxxx address would break the ordering):
  009ACE/009B26->$BA92, 009B08->$BA20, 009CAA/009E06->$C45C, 009CC6->$BB04,
  009D56/009DB8->$C55C, 009D86/009DE8->$BC8E, 009E42->$C580, 009E7C->$C608 (F-019).
  259 -> 261 sites. Headless proof: f9933 writes ctx+48=$BC8E; completion ctx+4C=FFFF
  x92; obj2 X climbs 0x0A03->0x0F37 (+3/frame) and transitions to ground
  (resume copy-of-008EA4); no HALT, no re-freeze; P1 unaffected.
- **Status:** FULLY FIXED + USER-VERIFIED — single-rope both-player HALT s214
  (user-verified s215) + multi-rope P2-only s216 (USER-VERIFIED s217: tip-to-tip no
  P2 crash, animation correct). Repro logs_multiple_slimy_ropes.zip (from-boot,
  empty .sav, 10727 exec). Milestone = full partner in one go.
- **Links:** F-015 (same family, fixed), F-019 (rope fast-slide anim, fixed+verified),
  ROADMAP f6, SESSIONS s212-s217, RAM_MAP s214/s216, ANCHORS rope.

### F-017 — Co-op P2 world interaction missing: hurt / items / jump pad / checkpoint (s212 play-test)
- **Reported:** 2026-12-28 (s213 play receipt), playable win64 s212, US, PC.
- **Symptoms (user words):** P2 can't be hurt by enemies; P2 can't pick up items;
  P2 can't jump on a jump pad; P2 can't activate a checkpoint (by jumping on it).
- **Context:** obj2 hit gate ctx+2C=0 is the f2 by-design keep (obj2 unhittable
  until the damage/invuln carry-over slice). Items / jump-pad / checkpoint are
  world-object interaction handlers the minimal copy does not carry. NOTE the
  same receipt CONFIRMS P2's burp/throw DO damage and kill enemies (the shared
  projectile pipeline works outbound). Camera follows P1 and the user explicitly
  ACCEPTS that ("absolutely correct behavior to me") — no camera leash wanted.
- **s219 play observation (2026-12-30, logs_flaming_burp_fart.zip):** P1 picked up
  the pepper => P1's burp / strong burp / fart / strong fart became FLAMING and
  fart-fly became an ability. ALL P2 burp/fart attacks stayed GREEN and P2 fart-fly
  did not work. This is EXPECTED (F-017 untouched): the flaming power-up is governed
  by the projectile-type flag FF0241, which obj2 reads a PRIVATIZED copy of (FF0243,
  zeroed at spawn) — so P1's pepper never reaches P2. Strong candidate for the
  flaming/fart-fly gate (F-017 RE to confirm semantics; s218 flagged FF0241 unresolved).
- **DESIGN DECISION (user s219, 2026-12-30):** (1) **SHARED ABILITIES** — pepper and
  other picked abilities apply to BOTH players once EITHER picks them up (obj2 reads
  the same shared power-up flag P1 uses; no per-P2 pickup/inventory logic). (2)
  **SHARED HEALTH POOL** — damage to EITHER character reduces one shared pool; start
  co-op with a bit MORE health than single-player. Rationale: lives + the visible bar
  (FF023E) are already shared; only the hits-to-die cape counter (ctx+0x30) is
  per-object — sharing it reuses single-player death/respawn instead of a second
  independent death system. Both fit the companion scope (camera follows P1). The
  open "P2 death" question resolves to: shared pool depletion => shared death/respawn.
- **PROGRESS (s220):** RE done (paid worker, verified). **Sub-step A SHARED ABILITIES
  DONE s220 + USER-VERIFIED s221** (2026-12-30 play receipt: "P2 fart-fly, flaming
  fart/burp, charged flaming fart/burp are working") — FF0241 (pepper/flaming) + FF0240
  (item-2) un-privatized; obj2 reads the shared flags (any pickup powers both); F-020
  fart-fly FIXED + user-verified (see F-020). Site count 261->246. **Sub-step B SHARED
  HEALTH + hurt DONE s221** (probe+battery; pool = P1 ctx+0x30 FF1A3E; obj2 hittable +
  damage redirected to P1 pool + bigger co-op start + reuse single-player death/respawn;
  DESIGN CONFIRMED user s220: **P1 IS THE HEALTH AVATAR** — P1 flinches/dies/respawns for
  either player's hit, P2 keeps acting; fatal death/respawn probe-proven; site count
  246->250). **C1 items DONE** (side effect of the hit-gate, as predicted). **C2 jump-pad
  REOPENED s236** — the s233/s235 "C2 = same stomp mechanism (gate-2 CCCA)" inference is
  DISPROVEN at play: the s235 stomp fix USER-VERIFIED for breakables/enemies (F-027/F-028)
  but the jump-pad STILL FAILS (s236 receipt "P2 Jump on jumppad does not work"). So the
  jump-pad launch is NOT the generic CCCA stomp/bounce — it is a distinct handler/mechanism
  the obj2 copy does not carry (RE in progress s236). **REMAINING: C2 jump-pad + C3
  checkpoint** (both "jump on object" interactions; handlers unresolved, runtime capture +
  RE s236).
- **s222 play receipt (2026-12-31):** user CONFIRMS sub-step B + C1 items: "P2 can take
  damage from enemies"; "Number of hits to die is 4 which is correct"; "P2 can pick up
  items ... everything at early level 1 was picked up correctly"; "After death P2 spawns
  correctly". => the enemy-contact hit-redirect (the s221 open item) WORKS in play.
- **s232 play observation (2027-01-02):** user found the item that REPLACES throw with spit —
  "Animation and projectile work correctly for P2." Confirms the item-driven attack swap (C1
  items + the shared-ability pipeline) works for obj2 in play.
- **s236 play receipt (2027-01-03, logs_s235_testing.zip, BUILD f9ae44fc = s235 playable
  exe, from-boot 11270 exec):** "+ P2 Jump on breakables work / + P2 Jump on enemies work /
  - P2 Jump on jumppad does not work / - P2 Jump on checkpoint (wooden toilet) does not
  work". => F-027/F-028 stomp USER-VERIFIED (CCCA mechanism correct for enemies/breakables).
  **C2 jump-pad REOPENED**: the s235 "C2 = same stomp mechanism" claim is SUPERSEDED — the
  jump-pad does NOT use the generic CCCA stomp/bounce (it still fails while enemies/breakables
  work). **C3 checkpoint** (the wooden outhouse you jump on to set a respawn point — distinct
  from the F-024/F-025 level-exit flush toilet) re-confirmed failing. Both are "jump on object"
  interactions with handlers the obj2 copy does not carry; RE + runtime capture s236.
- **Status:** sub-step A shared abilities + F-020 DONE s220 + USER-VERIFIED s221;
  sub-step B shared-health/hurt DONE s221 + **USER-VERIFIED s222**; C1 items DONE +
  **USER-VERIFIED s222**. **C2 jump-pad REOPENED s236** (s235 stomp fix verified for
  enemies/breakables but NOT the jump-pad — distinct mechanism, RE in progress).
  REMAINING: **C2 jump-pad + C3 checkpoint** — s236 replay evidence
  (logs_s235_testing.zip 11270 exec on the s235 exe; earlier logs_jump_on_checkpoint.zip
  8565 exec on the s224 build); handlers unresolved, runtime capture + RE s236.
  Low-priority polish split to F-021 (cape colors per health) + F-022 (P2 distinct look).
- **Links:** F-015, F-016 (fixed s218), F-020 (fart-fly, fixed s220 + verified s221),
  F-026/F-027/F-028 (dig + stomp, fixed s233/s235 + verified s234/s236), F-021/F-022
  (polish), ROADMAP f6 (damage/invuln d3 equiv), SESSIONS
  s213/s219/s220/s221/s222/s233/s235/s236, RAM_MAP s218/s219/s220/s221/s233/s235,
  ANCHORS "f6 (s221)" / "f6 (s233)" / "f6 (s235)".

### F-016 — Co-op P2 action repertoire incomplete: crouch-throw / idle / strong burp / fart (s212 play-test)
- **Reported:** 2026-12-28 (s213 play receipt), playable win64 s212, US, PC.
- **Symptoms (user words):** P2 crouch+throw gives a STANDING throw instead of a
  crouching throw; P2 has NO idle animation (P1 does); P2 has NO strong burp
  (hold burp then release) — the general burp plays at the moment of button press
  instead; P2 has NO fart (crouch + burp); P2 has NO strong fart (crouch + burp).
- **Confirmed working in the same receipt:** basic crouch / burp / throw, mid-air
  throw (during jump), and damaging/killing enemies with burp + throw.
- **ROOT CAUSE (s218, PROVEN via ROM byte-scan + capstone + OBJ-TL taps):** the same
  idle-redirect pathology as s212/s216, at the action-VARIANT handlers. (1) crouch-throw:
  s212 pointed 009F9C/009FAE at the STANDING flick chains (ACBE/AC86 copies) instead of
  the crouch-flick scripts C93E/C87E. (2) idle sway: the idle fidget tail 00A558
  `bra.w C6B4` was BRANCH_IDLE'd (the C6B4 fidget never ran). (3) strong burp: s212
  pointed held-C 0098E4 at the basic-burp B264 copy, so the B38E charge / hold-release
  path never ran (basic burp on press); release 0099B8 idle-redirected. (4) fart: s212
  pointed crouch-burp 0099CA at the regular-burp B264 copy (no fart); weak release 009A9E
  idle-redirected. (5) strong fart: 009ABC idle-redirected. The release handlers
  B47E/B76C/B678 read P1-scoped FF0241 (projectile-type select) => NOT object-generic.
- **FIX (s218, guest-native, P1 untouched, OFF installs nothing):** site CONT_OVERRIDE
  restores the original object-generic handlers (009F9C->C93E, 009FAE->C87E, 0098E4->B38E,
  0099CA->B588) + idle trampoline 034270 (jmp C6B4, 00A558 disp override) + cave stubs
  S3 034280 / S4 0342E0 / S5 034320 for the FF0241-reading releases (stub copies the ROM
  prefix verbatim, reads obj2-private FF0243, jmps the original branch bodies). Stubs
  generated by tools/s218-f016-stubs.py (byte-identical to ROM, self-checked). Site count
  stays 261. Headless proof (s218-coop2-f016.input): ctx+48 = C93E crouch-flick / C6CA
  idle fidget / 004280 S3 / 0042E0 S4 / 004320 S5; FF067A=2 strong-release scroll; ammo
  drains; no HALT; RUN_DONE deterministic. Battery +10 checks/platform (coop2-f016-*).
- **Status:** FIXED s218 + **USER-VERIFIED s219** (2026-12-30 play receipt): P2
  crouch-throw, strong burp, fart, strong fart ALL work; strong burp/fart AND simple
  fart/crouch-throw projectiles hurt and kill enemies. Idle sway probe-proven (not
  separately named in the receipt). Receipt replay:
  playable/boogerman-engine-win64/logs_flaming_burp_fart.zip (confidential, gitignored).
- **Links:** F-015 (parent, fixed), F-018/F-019 (same family, fixed), F-017/F-020
  (pepper/flaming + fart-fly, next), ROADMAP f6, SESSIONS s212/s213/s218/s219,
  ANCHORS "f6 (s218)", RAM_MAP s218.

### F-015 — Co-op play-test (s210 build): P2 crouch/burp dead; throw works once then P2 stops
- **Reported:** 2026-12-28, playable win64 build refreshed at s210, US, PC.
  User words: "P2 now has pefect distinct animations for walk and jump. Jump and
  walk speed feels the same as P1. Jump on branches work fine. Crouch (down on
  d-pad) doesn't work. P2 burp attack does nothing. Throw attack works exactly 1
  time and then all P2 stop working - confirmed the same behavior with 2nd
  attempt. Backround is clean." Recorded on instruction: **no diagnosis/work
  started this turn**; this entry + plan only.
- **Status:** FIXED s212 + USER-VERIFIED s213 (2026-12-28 play receipt): P2
  crouch, burp, throw all work; throw works MULTIPLE times with no control loss;
  mid-air throw works; burp/throw damage and kill enemies. The three original
  symptoms are closed. Remaining action VARIANTS (crouch-throw pose, idle sway,
  strong burp, fart, strong fart) split to **F-016**; world interaction to
  **F-017**; the rope freeze to **F-018**. Root cause was the minimal-cut
  escape-redirect (below), NOT a shared-global smash or ctx smash.
- **CONFIRMED FIXED (user-verified):** f4 BG clean (no junk grid); P2 walk/jump
  animations DISTINCT from P1 (independence, closes the F-010/F-012 mirror family
  for locomotion); jump/walk speed parity with P1; branch/platform collision works.
- **Open symptoms (this entry):**
  (a) Crouch (P2 DOWN) does nothing.
  (b) Burp attack does nothing.
  (c) Throw attack works exactly ONCE, then ALL P2 control/animation stops
      (reproduced on a 2nd attempt). CONFIRMED (s211 follow-up): P2 sprite stays
      visible but FROZEN; P1 keeps playing normally => obj2-LOCAL stall (not a
      destroy, not a global crash). Narrows to a throw handler/state that never
      completes (e.g. waits on a projectile/flag that never returns) or a stuck
      resume PC — not the s209 arena-smash class.
- **Button mapping (confirmed s212 RE):** throw = A (ammo FF023C), burp = C
  (charge meter FF023E), crouch = DOWN. The feedback replay zip is no longer
  required — s212 reproduced all three headless from the action probe.
- **ROOT CAUSE (s212, verified via disasm + runtime taps):** the coop2 minimal
  cut [0080AE,00B300) idle-redirects every continuation/branch targeting >= B300.
  The action-completion handler 00B37E (`move.w #$ffff,$56(a4); jsr $49aa`) sits
  just ABOVE the cut and is the ONLY writer of the ctx+0x56=-1 done-flag the
  throw/crouch/burp state loops wait on. (c) Throw: 00B09A `bra B37E` was
  idle-redirected => obj2 stuck forever in the 009F7A `tst $56; bpl` wait loop
  after the first throw (a wait loop, NOT a stuck resume PC / arena smash).
  (a) Crouch: pose handlers B9EE/B848/BA04/B85E + stand-up BA12 above cut =>
  idle pose; ALSO the release-compare 008778 `cmpi.l #BA12,$48; bge` always taken
  (idle handler 0x0325E4 > BA12) so releasing DOWN never stood up. (b) Burp:
  held-C 0098E4 `#B38E` above cut => idle; a 1-frame tap ran the B2A6 spawn then
  fell off the cut end B300 -> PC 0x033452 op FFFF => interpreter HALT.
- **FIX (s212, guest-native, P1 untouched, OFF installs nothing):** extended the
  cut to [0080AE,00B38E) (captures the completion tail); site-table CONT_OVERRIDE
  points burp held-C / from-crouch actions at in-cut chains and crouch at new
  cave stubs C0 (pose frames $32/$33 -> A96A hold) / C1 (stand-up -> B37E); the
  008778 release-compare now tests against C1. 262 -> 259 sites.
- **PROBE PROOF (s212, tools/s212-coop2-actions.input):** crouch pose changes +
  stands up on release; burp x2 animates + drains FF023E (0x20->1E); throw x3
  animates + drains FF023C (0x20->1D) + obj2 WALKS afterward (XMOVE 0098->01EF);
  B37E-copy writes ctx+0x56=FFFF x6; no HALT; deterministic RUN_DONE. Battery
  +8 checks/platform (coop2-actions-*). Crouch/burp VISUAL feel awaits the f5
  user play re-gate (s132: markers alone don't prove feel).
- **Links:** F-014 (parent co-op report), F-012 (independence), ROADMAP f6/f7,
  SESSIONS s212, ANCHORS "f6 (s212)", RAM_MAP s212.

### F-014 — Play-test of the s190 guest-native build: P2 unresponsive, P1 animation mirrors to obj2, junk sprites across the background
- **Reported:** 2026-12-25, playable win64 build refreshed at s190, US, PC.
  User words: "P2 does not react to controlls. P1 animation mirrors to P2.
  There are junk sprite (~4 pixels) all over the level background." Recorded
  on instruction: **no diagnosis/work started this turn**; this entry only.
- **Missing info (needs-info):** which launch path (play-coop2.bat with
  GENESIS_COOP2=1 vs plain exe), whether the launcher CO-OP row / settings.ini
  `[coop]` was flipped OFF (legacy companion drives the SAME obj2 ctx FF1B6E
  and the both-routes combo is untested), and the feedback replay zip.
- **Context, unverified:** (1) "mirrors to P2" matches the open legacy-
  companion family F-010/F-011/F-012 — expected behavior IF the legacy route
  was still on; the bat sets the env only and does not touch the ini.
  (2) P2 input DID move obj2 in headless probes at s190 (proof2: P2 window
  walk moved obj2 wx 0x98->0xF3), so play-mode P2-key -> FF050E wiring is the
  suspect for symptom 1, not the guest-native pad read (f3). (3) "~4 px junk
  all over the background" is new and larger than the known f4 size-mirror
  garble (stray tiles confined to obj2's sprite bbox); candidates: stale/
  un-parked SAT entries or legacy-companion tiles.
- **Status:** diagnosed s191; symptom 1 FIXED (P2 device arm) + **USER-
  CONFIRMED 2026-12-25 (post-s191): "P2 controls are working."** Symptoms 2/3
  root-caused but unfixed (user re-confirmed still present); f5 user play-gate
  re-test still BLOCKED (BG corruption + mirror remain); f4 size-parity
  remainder carried.
  **s191 diagnosis (exact-session headless repro, 7874/7874 executions matched
  on the saved playable exe with GENESIS_COOP2=1 + the user's live
  settings.ini; coop2 OFF diverges at exec 2219):**
  (1) P2 unresponsive = the s161 master gate forces `p[1].device=NONE` when
  `[coop] mode=0`, the exact mode coop2 requires; recorded pad1=0 for all
  7874 frames. FIXED: coop2 install arms the P2 device (host-side, live-read
  sampler); battery invariant `coop2-loco-p2dev-armed` (p2dev=3) Win+Linux.
  (2) P1-anim-mirrors = the f4 host pokes copy P1's LIVE bank (ctx+$3E) + size
  words (@$196E) into obj2 each frame and the stub shares P1's frame-table
  pointer (FF1A5C) => obj2 footprint/bank track P1's actions. Proper fix = f4
  remainder (guest-native pose/size production), not the host mirror.
  (3) ~4px junk across background = plane-B nametable replaced by a repeating
  junk-tile grid, PROVEN coop2-execution-caused (route A/B f7000: OFF clean,
  ON grid, ON+NOPATCH clean). Not the cave ROM overwrite. **s192 4-way bisect
  localized it to COPY EXECUTION: ON+NOPOKE still grid (host mirror innocent);
  ON+NODISPATCH (obj2 spawns + builder renders, but copy entry = RTS so no
  player logic/uploader runs) = CLEAN.** => the copied player coroutine's
  art-upload tail runs with obj2's UNINITIALIZED art state (per-pose setup
  outside the cut) and DMAs garbage into plane B. Same root cause as the f4
  remainder; a proper f4 fix should clear it. Bisect knobs
  GENESIS_COOP2_NOPATCH / _NOPOKE / _NODISPATCH shipped (inert default).
  Recorder-fidelity gap found: the synthesized .config.ini sidecar DROPS
  [cheats]/[coop]/[input]; a cheats-ON session only reproduces with the live
  settings.ini restored (the lives pin writes FF022E from boot, no mode gate).
  **s206: the f4 private-bank fix (CLEARHOOK) had a spawn-frame FREEZE that
  blocked it; root-caused to a CLEARHOOK stub stack bug (displaced MOVEM read
  the JSR return addr on top of the saved regs, clobbering A1 => create link-
  template 0 => obj2 arena link stride 0 => P1 contact-scan infinite loop) and
  FIXED (drop JSR ra before the MOVEM). With the fix: obj2 settles + renders
  (two whole Boogermans f6600), P1 progresses independently; BG clean at spawn
  f6400 but the grid RETURNS by f6600 (symptom 3 NOT durably fixed = f4
  remainder). s205 queue-
  saturation + s202 stale-cache claims RETRACTED (tap artifact / no interp
  cache). REMAINING: ~f10500 transition HALT (obj2 ctx arena-churn, f6) and the
  pose/size mirror (f4 remainder) — f5 play gate still BLOCKED. CLEARHOOK inert.**
  **s209/s210: f6 transition HALT FIXED (deferred re-create + static frame-table +
  host guard) and f4 BG-grid FIXED guest-native (stub reserves a private art bank via
  the guest $003274 allocator; host bank/size mirror now opt-in). Co-op verified: real
  P2 physics, P2 controls, P1/P2 independence, no freeze, BG clean whole route,
  survives level transitions. Battery Win 116/120+4-drift, Linux 106/106, OFF EXACT.
  f5 user play gate is the remaining step (please re-test co-op).**
  **s211 (2026-12-28) f5 play gate RESULT: user CONFIRMS BG clean + P2 distinct
  walk/jump + speed parity + branch jumps (F-014 symptoms 1/2/3 resolved for
  locomotion/rendering). Remaining action bugs (crouch/burp dead, throw-once-then-
  stop) tracked separately as F-015. F-014 core => resolved-pending-F-015.**

### F-012 — Companion animation must be independent of P1 input ("by design" withdrawn)
- **Reported:** 2026-12-20 (post-s174), playable build, US, PC. User:
  "Companion still repeats animations from main character on P1 buttons
  press. Don't call it 'by design'. I did not agree with that. I want clean
  distinct animations both characters." Clarified same day: distinct =
  INDEPENDENT OF P1 INPUTS (companion runs its own cycle/timing; P1 button
  presses must never change what the companion does or shows); the same
  Boogerman sprite is acceptable.
- **Status:** new. Mechanism violates it by construction: the rings learn
  ONLY from P1's renders, so P1 actions teach/change the frames the
  companion cycles through. Needs a companion-owned pose source (freeze
  each ring after warm-up and/or a companion-private snapshot library);
  acceptance test: P1 input while the companion acts must not change the
  companion's replay (trace + pixels), and the pose pick stays on the
  companion's OWN motion state. Supersedes the F-011 "by-design" reading
  (2), which is withdrawn.
  **Fix landed s177, pending user re-test:** per-key learn freeze
  (COOP_ANIM_FREEZE_SEEN=240 learn attempts; the ring cap already holds the
  full cycle, so post-freeze frames can only add noise). After the freeze
  each ring is companion-owned data; the pose pick still follows the
  companion's OWN motion state. Residual (documented, not fixed): a key
  never learned by freeze time falls back to the live mirror until learned.
  Battery Win 78/82 (baseline) + Linux 68/68 ALL PASS with the freeze active.
  **REOPENED 2026-12-20 (s178 re-test):** user reports P1 animations still
  apply to the companion; clarifying answers: companion pose changes
  SAME-MOMENT with P1 including P1's idle sway, and non-stand poses appear
  only when P1 does them => in play-pattern the ring path is dead and the
  live-mirror fallback carries every key (the s177 residual became the
  observed behavior; the freeze only caps P1's influence, it cannot create
  companion-owned poses). Acceptance test (P1 input must not change the
  companion's replay; pick on the companion's OWN motion state) still
  unmet. No fix claimed until a play-pattern probe separates learn-gate
  rejection from pick-fallback and the guest object-2 sprite question is
  RE'd (ROADMAP Next Work 5e, research-first).
  **Root cause found s179:** the 240-freeze budget counts REJECTED learn
  attempts (the increment precedes the stability/geo gates), so chaotic
  human-like input (face flips, direction changes) starves the walk/rise/fall
  keys, which freeze EMPTY early and cannot re-learn => permanent
  live-mirror fallback. probe4 (chaotic input from spawn) reproduces every
  s178 observation; probe1/probe3 clean-hold controls show healthy rings
  (keys=6, src=learned on P2 actions). Fix = acceptance-based freeze +
  chaos-tolerant learn (s180).
  **Fix landed s180, pending user re-test:** episode-skip learn gate
  (first 3 attempts per (state,facing) episode skipped — torn frames sit
  at episode starts; the multiset window is retired: it structurally
  cannot learn cycles whose art advances between samples) + acceptance-
  based freeze (budget counts ACCEPTED snapshots only, never freezes n<2)
  + crouch ring key. Chaos-tolerant by construction. Probe (chaotic P1
  from spawn, then P2 actions with P1 idle): walk/jump/crouch all render
  src=learned from the companion's OWN motion state, INDEP f=7289
  (companion rise 0D31 vs P1 stand 0531), SUMMARY keys=8 indep=64, zero
  ART misses. Battery Win 86/90 (4 pre-existing drift) + Linux 76/76 ALL
  PASS, OFF hash EXACT both.
  **REOPENED 2026-12-21 (s180 re-test):** user: "F-011/F-012 are not fixed.
  Both are still reproduced; pixel distortion pattern seems to be different
  but nothing is fixed." The s180 "fix landed" claim is RETRACTED at play
  level — the battery/probe markers passed on the s180 build while play
  still shows distortion (the s132/s178 verification gap, third recurrence;
  play truth supersedes markers). Direction: document only (s181), no fix
  this session. Evidence preserved: the re-test left a feedback replay at
  `playable/boogerman-engine-win64/logs/Boogerman-feedback.replay*`
  (838,650 B @ 2026-12-21 21:49 local; widescreen OFF, no mods,
  skip_launcher=1) — next session reproduces headless from it first (WSL
  replay_diagnostic.py or the .input route). Hypothesis (INFERENCE,
  unverified): the "different" pattern is consistent with rings now
  learning under s180 (s178 was complete live-mirrored poses) but storing
  torn/contaminated snapshots — hurt/knockback frames and mid-episode
  builder updates pass the s180 gates (episode-skip only drops the first 3
  attempts per key change; see the ANCHORS s180 residuals).
  **s182: hypothesis RESOLVED — torn sets are P1's tiles PLUS scene/enemy
  intruder tiles the guest parked in P1's SAT slots 21-28 that frame (the
  headless PNG shatter shows plank tiles inside the set; the ring replays
  each tear every 8 frames = the persistent jigsaw). Hurt/knockback variant
  DISPROVEN (P1 health word constant over the whole session, 0 drops).
  Stale-facing confirmed as a second defect (left-family poses stored under
  right-facing keys). Fix landed: structural coherence gate at learn
  (family uniformity + per-state bbox envelope, caps measured) + facing key
  from the set's own tile family + pick-time [COOP-TEAR] catcher (battery
  asserts zero, both platforms). Headless pixel proof: companion whole and
  coherent across stand/walk/crouch. User re-test pending.**
  **REOPENED 2026-12-22 (s182 re-test):** user: "F-011/F-012 same behavior.
  don't see improvements. no distinct animations for P2, P1 animations stil
  mirror on P2." The s182 fix claim is RETRACTED at play level (fourth
  marker-vs-play gap: s132/s178/s181 before this). s183 read-the-code facts
  that explain the perception: the companion's PICK state does follow P2's
  pad (ix/held from FF0504/FF050E), but the pose CONTENT is P1's renders
  (ring learned from P1's SAT entries), the cycle clock is GLOBAL
  ((g_frame_count>>3)%rn), and an empty key's ring falls back to a
  live-mirror of P1's CURRENT entries - so the companion reads as a
  phase-locked clone of P1, never as its own character. User asks whether
  the whole P2 display/animation approach should be reworked; options +
  recommendation live in ROADMAP Next Work (user decision pending).**
  **s184: user chose the host-owned-identity option; landed - the ring pick
  cycle now runs on the companion's OWN clock (reset at every companion
  state entry) plus a per-key phase offset, so P2's cadence is no longer
  phase-locked to P1's; [COOP-PICK] traces carry own=. Smoke: own= resets
  verified at walk/crouch entries, TEAR=0; battery Win 87/91 (4 drift) +
  Linux 77/77, no-tear PASS, keys=8, OFF hash EXACT both. Poses remain
  P1-derived art (chosen scope); empty-key live-mirror residual unchanged.
  User re-test pending.**
  **REOPENED 2026-12-23 (s184 re-test): user: "still as mirroring in play
  and fix didn't seem change anything, at least what I observe." The s184
  claim is RETRACTED at play level (fifth marker-vs-play gap: s132, s178,
  s181, s182 re-test, this). USER DECISION (s185): the host-side
  companion-mirror architecture - rings learned from P1's SAT renders in
  any clock/gate variant - is ABANDONED; no further fixes on this route.
  Chosen path: guest-native 2P (option (c) of the s183 rework list) - the
  guest player routine duplicated for object 2, so P2 physics and
  animation become guest-owned. F-011/F-012 stay open against that
  initiative; NEXT = a planning session (scope + small value-bearing
  sessions), docs-only here.**

### F-013 — P2 companion always semi-transparent / blinking
- **Reported:** 2026-12-20 (post-s174), playable build, US, PC. User:
  "P2 is a bit transparent and slightly blinking... always, even idle."
  Clarified same day: constant, idle included; lower priority than F-011/
  F-012 per the user, but a fix is required before the animation trio
  closes.
- **Status:** CLOSED 2026-12-20 — user s178 re-test confirms the fix:
  "Companion model appears not transparent like it was before." (fixed
  s177, user-confirmed). History below.
  Root cause PROVEN s177.
  Mechanism (OBJ-TL probe2 tap + emitted C): the guest object sweep
  func_004882 (park loop $0048CE-$0048DA, JSR $000796/$0007D6 — AFTER the
  $000782 render seam) re-parks every unused SAT entry's Y word to $0180
  every frame, clone slots included; the render hook hits ~0.5x/frame =>
  ~50% duty cycle = the constant blink. Fix: $0048D6 instruction hook
  (park loop's per-entry advance, A1 = $FF0000+slot*8) restores the clone
  Y at the park site itself (boogerman_coop_unpark), plus a $0048DE
  sweep-tail chain re-link (boogerman_coop_relink). Proof: probe7 idle
  PNGs (captures-us/s177/verify frame_000000/000001/000010) show the
  companion on-screen, opaque, whole, pose-cycling on consecutive frames;
  SAT dump shows clone Y live + subchain intact at the park site. Battery
  Win 78/82 (baseline) + Linux 68/68 ALL PASS with the unpark hook active.
- **Status (history):** new. Diagnose-first hypotheses: SAT word bits on the cloned
  entries (priority/paint/flip vs P1's own), chain/park flicker (entries
  parked mid-upload, or overflow pool slots 36-75 re-chosen per insert
  colliding with guest use between the poke and the VDP upload), or
  layering from the clone's position/size words. Probe: SAT mirror dump
  while idle, word-for-word vs P1's entries + capture PNG.

### F-011 — Companion animation breaks into pieces on P2 actions; P1 controls still affect the companion
- **Reported:** 2026-12-19 (post-s172), playable build, US, PC. User:
  "Companion animation is broken: every P2 action breaks its character model
  into pieces like jigsaw puzzle. Also P1 controls still affect companion
  animation along with main character one."
- **Status:** REOPENED 2026-12-20 — user re-test of the s174 build still
  sees missing/scattered companion parts on jump/move/crouch (user
  clarification: "dock" = the crouch dodge pose, press-down bend-knees);
  sprite slightly less fractured than the s172 build but NOT fixed. The
  s174 stability gate removed part of the tearing; residual cause open =
  ROADMAP Next Work (5b). Prior s174 status kept as history below.
  **s177 diagnosis + fix landed, pending user re-test:** the renderer
  classifies crouch as stand (vy=0, dx=0), so held-crouch frames pass the
  w2-multiset stability gate and enter the stand ring (open-field crouch
  probe probe3: crouch = st0 n3 bbox-h 0x20 vs stand cycle n4 h 0x18);
  plus 2-tile h=5 tear fragments (74 learn samples). Fix: LEARN_MIN 2->3
  (fragments out) + stand-key-only bbox-height continuity gate 0x07 vs
  last accepted height (rejects crouch 0x20 and tears 0x28, keeps sway
  0x21; walk/rise/fall ungated). The "missing parts on jump/move"
  component is largely the F-013 blink (half-visible companion), fixed
  with it. SAT dump during crouch hold shows the stand ring's clone set =
  4-tile stand family (crouch set absent). Battery Win 78/82 (baseline) +
  Linux 68/68 ALL PASS with the gate active.
  **REOPENED 2026-12-20 (s178 re-test):** user reports NO companion
  animation on P2 actions (crouch/move/jump; jump translates the model
  without pose change) and P1 animations still applying to the companion;
  clarifying answers: companion mirrors P1 same-moment for every pose,
  idle included, and shows non-stand poses only when P1 does => the
  companion is a live mirror of P1 in play-pattern (same observation as
  the F-012 reopen). The s177 stand-ring-clean gate addressed only the
  crouch-scatter component. Next: research-first (ROADMAP 5e).
  **s179 root cause (shared with F-012):** the freeze budget counts rejected
  attempts => chaotic-input rings freeze empty => live-mirror for every key
  P1 didn't exercise early. Additionally NO crouch ring key exists (rings
  are 4 states x 2 faces), so P2 crouch can never animate as-is — s180
  decides crouch pose sourcing (P1-crouch-sourced ring vs documented
  limitation).
  **Fix landed s180, pending user re-test:** episode-skip gate (torn learn
  captures skipped per episode; replaces the multiset window that
  structurally failed on advancing cycles) + acceptance freeze (s179 root
  cause) + crouch ring key added (KEYS 10; learn tag = P1 DOWN pad bit,
  pick = P2 DOWN grounded+still) — crouch pose sourcing DECIDED:
  P1-crouch-sourced ring, learned and frozen like the rest. Probe: whole
  poses on P2 walk/jump/crouch, 568 [COOP-ART] read-backs all match=1
  (shatter-catcher silent). Battery Win 86/90 (4 pre-existing drift) +
  Linux 76/76 ALL PASS, OFF hash EXACT both.
  **REOPENED 2026-12-21 (s180 re-test):** same re-test as F-012 — companion
  animation still broken (pixel distortion on P2 actions; the user notes the
  distortion pattern LOOKS DIFFERENT from earlier re-tests) and nothing is
  fixed. The s180 "fix landed" claim is RETRACTED at play level; see F-012
  for the shared status, the preserved replay evidence, and the unverified
  torn-snapshot hypothesis. Docs-only session s181.
  **s182: companion-owned animation restored at the data level — facing key
  now comes from the snapshot set's own tile family (the stale s_p1_face
  stored left-facing poses under right-facing keys, x1706 measured), and
  torn captures are rejected by the coherence gate, so rings hold whole
  poses only; pick follows the companion's OWN motion state as before.
  User re-test pending.**
  **REOPENED 2026-12-22 (s182 re-test): see F-012 — same re-test, same
  retraction, same rework question (shared status line there).**
  **REOPENED 2026-12-23 (s184 re-test): see F-012 — same re-test, same
  retraction; the companion-mirror route is retired by user decision and
  guest-native 2P is the path forward (planning next, s185).**
- **Status (s174 history):** fixed s174 — pending user play re-test. Root cause
  (diagnosed s174, probe-proven): the ring learn captured P1's SAT slots at
  POSE-CHANGE frames, where the guest builder had only partially written the
  new pose (old tiles not yet parked + new tiles half written); the mixed
  set was stored faithfully and replayed by the ring every 8 frames =
  persistent jigsaw. A/B (GENESIS_COOP_NO_RING=1) isolated the ring path;
  [COOP-LEARN] traces showed the torn sets at phase boundaries. Fix:
  learn-time pose-stability gate (store a snapshot only when its w2
  multiset equals the previous frame's for the same key), clone pool 4->8 so
  5-7-tile walk frames store/insert UNCLIPPED, and the [COOP-ART] read-back
  self-check made per-frame (was one-shot) as the shatter-catcher. Probe:
  repro f7375/f7400/f7525 render whole poses (== no-ring A/B control), 118
  unclipped `n=5-7 src=5-7 match=1` ART lines, zero match=0, RUN_DONE clean;
  battery +2 shatter-catcher checks/platform.
- **Diagnosed vs hypotheses:** (1) "torn reads at the render seam"
  CONFIRMED with the mechanism above (builder mid-update at pose change);
  clone-slot residue and ring-index jumps NOT factors (pool 8 + chain
  relink; rn constant per key). (2) "P1 controls still affect companion
  animation" = reading (a), BY DESIGN: the rings learn ONLY from P1's
  renders (the guest keeps no companion anim state), so P1 actions teach
  frames the companion cycles through; the companion's own pose pick follows
  ITS motion state (walk/jump/stand/air), not P1's input. **USER REJECTS
  the by-design label 2026-12-20 — see F-012; the label is withdrawn.**
- **Fix directions (hypotheses, NOT yet diagnosed — verify before fixing):**
  1. Shatter-on-every-P2-action => suspect the ring/clone write path: torn
     reads at the render seam (P1's SAT entries captured mid-update, mixing
     frames), clone slots 76-79 not fully cleared between poses with
     different entry counts (n=3..6, cap 4 — stale tiles from the previous
     pose survive), or per-entry offsets inconsistent when the ring index
     `(g_frame_count>>3) % rn` jumps between snapshots with different rn.
  2. "P1 controls still affect companion animation" => two readings to
     distinguish: (a) by-design bleed — the rings learn ONLY from P1's
     renders, so P1 actions teach new frames and change what the companion
     cycles through; (b) real bug — the pose pick reads P1 state somewhere.
     Test: freeze P1 idle, act with P2 only, watch whether the companion's
     frames still change with P1's actions.
- **Evidence:** user play-test only (no replay bundle yet — record-first per
  user direction). Repro context: post-s172 playable build, co-op
  (`[coop] mode = 1`), P2 actions (walk/jump) with P1 moving or idle.

### F-010 — Companion mirrors P1's animation (both characters animate identically)
- **Reported:** 2026-12-18 (post-s169), playable build, US, PC. User: "Assuming
  animations are not implemented properly yet - they apply from P1 controlls to
  both character models."
- **Status:** fixed s172 (probe-proven) — **user re-test 2026-12-19 found
  the companion render broken in play** (shatters into pieces on P2 actions;
  P1 controls still affect its animation) => split out as **F-011** (the
  next work item). The s172 markers passed; play-test truth supersedes
  (s132 pattern). The s169 mirror was an intentional placeholder; s172 makes
  the companion animation-driven: RE showed the guest keeps NO animation state
  for the companion (poses are materialised into P1's SAT entries per
  (state,facing), 05xx right / 0Dxx left families), so the host learns P1's
  renders into per-(state,facing) rings and drives the companion from ITS OWN
  motion state — a companion jumping while P1 stands renders the learned rise
  pose, not P1's stand (probe `s172-coop-anim.input`: INDEP f=7489 cmp-rise
  0531 vs p1-stand 0D31, SUMMARY keys=8, ART match=1, clean rise->fall->stand
  arc; ANCHORS s172 block). Residuals: walk frames clip 5-6 entries to the
  cap of 4; rings learn only from P1's renders (fresh spawn falls back to the
  live mirror until taught); edge-fall air trigger ~8 hooks late. Companion
  POSITION was already P2-driven (d2, proven). **Clarified 2026-12-19:**
  the user explicitly did NOT observe P1 input MOVING the companion — no
  input bleed; the "apply from P1 controlls" wording meant the shared pose
  only. The d1/d2/s168 position evidence stands; no replay bundle needed.

### F-009 — Companion does not collide with level geometry (walks through platforms/branches)
- **Reported:** 2026-12-17 (post-s166), playable build, US, PC. User: "Collisions
  for companion are not working (jump on the branch at the very beginning of the
  level). As far as I know it is not implemented yet, right?"
- **Status:** fixed s168 — harness-proven; **USER-CONFIRMED 2026-12-18**
  (playable build, US, PC): "Collisions are seem to be working." The cave's
  yield_cont now JSRs the guest ground clamp `$00453E`
  (real per-X surface; the d2 `FF0A5A` invisible-floor clamp removed, host
  pokes dy=0 + refreshes y1 each hook). Probe `s168-coop-collision.input`:
  settle $E0->$E8, staircase climb onto the row-12 platform ($E8->$A8), jump
  apex $B3, platform walk (ANCHORS s168 block; Win 66/62 + Linux 52/52, OFF
  hash EXACT). Residuals: the 53px jump cannot reach branch tops (~80px up),
  ledge falls have no bottom-kill.

### F-008 — Companion looks like a small icon near the lives counter, not Boogerman
- **Reported:** 2026-12-17 (post-s166), playable build, US, PC. User: "Companion
  character model looks the same as an icon near number of lives, and not like main
  character model. Is it intentional temporary placeholder or a bug?"
- **Status:** confirmed — INTENTIONAL PLACEHOLDER, not a bug (s163 documented
  "placeholder sprite art (self-calibrated)"): the render hook borrows the size +
  pattern of the first live guest sprite, so the companion draws as that borrowed
  small tile (user reads it as the lives icon); no animation, no dedicated art.
  Fix = dedicated companion art, ROADMAP 3d d4 (after collision). User re-test
  after fix. **Fix landed s169 and USER-CONFIRMED 2026-12-18** (playable
  build, US, PC): "character model for companion is the same as main
  character." Residual — the companion's pose mirrors P1's animation (no
  independent animation state yet) — tracked as F-010.
- **Update 2026-12-18 (post-s168 play-test):** collisions confirmed working
  (F-009) and "I see damage blinking effect" — the s166 d3b invuln flicker is
  field-visible. Damage-feel verdict EXPLICITLY DEFERRED by the user until a
  "proper character model and animations" exist => d4(2) art is the gate for
  the v1 damage-feel tuning items (invuln ~2.1s, friendly-fire, 28px).

### F-007 — LEVEL SELECT boots to the title, then START goes to level 1 as usual
- **Reported:** 2026-12-01 (post-s153), v0.5.3, US, PC. User: "Level Select
  just loads game title for me instead and I proceed to level 1 as usual
  mode. Feature seems to not working properly." Logs in `tmp/logs`
  (feedback replay + sidecars).
- **Status:** fixed s157 (s156 loaded levels during boot but its unbounded
  re-assert re-committed most levels every ~217f = "keep reloading"; s157 bounds
  the re-assert so all 25 modes load once and stay). Harness-proven; user
  re-test pending — clean playable build refreshed in `playable/`.
- **Replay evidence (tmp/logs/Boogerman-feedback.replay):** US ROM
  (CRC 1A7A2BEC), published v0.5.3 build (Dec 1 22:47). The reported session
  has NO pad input until a single START press at f2871 (released f2882),
  then idle to f5936 — i.e. the user waited at the title, pressed START, and
  got level 1. The one-shot title injection (s152) did not load the chosen
  mode before that START.
- **Root cause (s154, two defects):**
  1. The launcher LEVEL SELECT screen handled only A; **START was ignored**.
     START is the confirm button on the main menu and the game title, so a
     player who highlighted a stage and pressed START never fired the
     GENESIS_LEVEL_SELECT handoff → normal title boot (the user's replay).
  2. Even when armed, the s152 **+300-frame injection delay** let a START press
     at the interactive title commit level 1 (005AAC) first; the injection only
     caught a later attract title window.
  3. (s155) **Main-menu START was hardcoded to PLAY.** Highlighting LEVEL
     SELECT and pressing START to confirm booted straight to the title (env
     cleared), so the handoff never fired.
  4. (s156, the true root cause of "always opens title") **The level only
     loaded at the ~34s interactive title.** Even with the handoff fired, the
     player watched boot+title for ~34s and quit before the level appeared
     (replays end at ~25-32s). PLAY.txt promised "skip the title and intro"
     but the implementation waited for the title.
  5. (s157, "keep reloading after title appears") **s156's re-assert never
     stopped for most modes** (its stop condition watched a load countdown
     those modes never touch), so it re-forced the commit bits in-level and the
     level re-committed every ~217f.
- **Fix (s154..s157):** LEVEL SELECT plays on A **or START**; main-menu START
  activates the highlighted row like A (s155); the engine injects the
  password-match state during **BOOT (~f300)** so the level loads by ~f335
  (~5s), skipping boot/title/intro (s156); the mode/commit re-assert is
  **bounded to ~60f** after injection then stops, so every mode loads once and
  stays (s157). Proof: level-early.input (mode at f1000), a 25-mode stability
  sweep, level-select-no-reload-loop + level-race + launcher START-handoff and
  menu-START-opens-level checks in the canonical battery; off byte-identical
  unchanged.

### F-006 — INFINITE BURPS actually makes the THROW attack infinite; burp still finite
- **Reported:** 2026-12-01 (post-s150), v0.5.1, US, PC. User re-test: lives
  and health cheats are good. INFINITE BURPS makes the throw (flick, A)
  attack infinite — useful, but wanted as a SEPARATE option; the burp (C)
  attack is still finite.
- **Status:** fixed s151, shipped **v0.5.2** (harness-proven on the published
  assets; user re-test pending).
- **Cause:** the s148/s150 "ammo" pin targets FF023C = throw/flick ammo
  (s81: A=flick gated 023C>0, dec 00F0AE). The burp (C) charge runs on
  FF023E (gate >=4, 009830/009AB2) — the meter s75 mislabeled "health" and
  s150 identified as the burp meter.
- **Fix (s151):** CHEATS screen now 4 rows — INFINITE LIVES / HEALTH /
  THROWS / BURPS. The FF023C pin is relabelled INFINITE THROWS (ini key
  `ammo` kept for settings continuity); new INFINITE BURPS pins FF023E
  byte 0x20 (charge gate always passes; the per-tick drain 009C5A is
  restored each frame; FF023F charge-cadence flag deliberately untouched).
  Proof: battery poke+dump arms cover 023E ON/OFF, per-frame burp pin count
  on the full route, and the launcher burps-toggle persist (Win+Linux).

### F-005 — Cheats: only infinite lives works (HUD shows 0); health inert; ammo zeroed
- **Reported:** 2026-12-01 (post-s149), v0.5.0, US, PC. Manual play with the
  s148 CHEATS: INFINITE LIVES never game-overs but the HUD shows **x0**;
  INFINITE HEALTH does nothing — still 2 hits to die (3 after an extra-cape
  pickup); INFINITE BURPS sets ammo to **0** and attacks are impossible.
- **User gameplay truth (cape = health state):** cape color encodes hits
  left: red = 2 hits to die, yellow = 1 hit, flickering = 3 hits. Start red;
  the extra-cape item (always red) upgrades red -> flickering.
- **Status:** fixed s150, shipped **v0.5.1** (harness-proven on the published
  assets; user re-test pending).
- **Root cause (s150, tap + disasm + whole-ROM abs-operand scan proven):**
  1. The s148 pins were `m68k_write16` (WORD) writes into BYTE fields.
     Big-endian word stores put 0x00 in the field byte and the value in
     field+1: lives byte FF022E=0 (HUD x0) while the game-over check
     `CMPI.W #0,(FF022E)` (00A234) sees 0x0002 => never game-over; ammo
     byte FF023C=0 => cannot flick. FF022F/FF023D are unused by guest code.
  2. "Health" FF023E is the BURP METER, not the life counter. The true
     health is the cape hit counter WORD at FF1A3E (player ctx+0x30):
     2=red, 1=yellow, 3=flickering (extra cape), 0=death/respawn — exactly
     the user's cape model. Contact hits `SUB.W D0,(48,A0)` clamp 0
     (0036E4/003734/003780); reinit 007FD8 restores 2. The s148 pin never
     touched it => inert.
- **Fix (s150):** lives byte floored at 2 (1-ups kept); cape word floored
  1→2 (keep 3; skipped during death fade 024A=FE / respawn 024A word FFFF;
  NB 024A=FF00 is the normal field steady state); ammo byte held 0x20.
  Conditions use side-effect-free glue_peek. Proof: canonical battery
  cheats-verify.input poke+dump ON/OFF arms (ANCHORS.md) + full route ON
  survives; OFF byte-identical baseline unchanged. RAM_MAP current-truth
  table corrected (s75 "health"/score mislabels, s77 0037C0/003790
  mislabels).

### F-001 — Widescreen: flicker/shake at the far end of level maps
- **Reported:** 2026-12-01 (s148), v0.5.0, US, PC. WIDESCREEN ON; near the
  far end of a level (sewers) the picture flickers/shakes; per user the
  sewers are unfinishable with WS on. Mid-level/backtrack unaffected.
- **Status:** confirmed (s148) — DEFERRED by user decision until M7 complete
  (ROADMAP Next Work item 6).
- **Mechanism (s148 diagnosis):** `boogerman_video.c` `at_right` / 3-probe
  `switched` vote have no hysteresis; during exit preload the map RAM
  re-decompresses progressively, `switched` flips frame-to-frame, margins
  alternate edge-repeat vs foreign-map synthesis. Candidate fix: latch
  `switched` until level commit + `at_right` hysteresis.
- **Evidence:** `captures-us/s148ws` (f12600–13000) + BV-DBG3 tails; refreshed
  each battery run as `captures-us/s149ws` (echo-only section).
- **Workaround:** WIDESCREEN OFF (authentic 4:3, pixel-identical). Documented
  in PLAY.txt.

## Fixed / closed (one-line history)

- **F-002** EU black screen on Deck + PC (audio only) — reported s132
  (v0.1.0); root cause s51 V-int stub seeds 8 bytes early; fixed s132,
  shipped v0.1.2. User-verified s133.
- **F-003** EU audio periodically interrupted (PC + Deck) — reported s132/
  s133; root cause fixed-NTSC audio drain under PAL; fixed s133 (region-aware
  drain), user confirmed gone s134 (v0.1.2).
- **F-004** Widescreen labelled 16:9 but 2:1 stretch; margins looked wrong
  when backtracking — reported s144 (v0.3.0); fixed s147 (true 16:9 400x224
  canvas; "miscontinue" retracted = stretch + level-bounds edge repeat),
  shipped v0.5.0. Residual end-of-map behavior split out as F-001.