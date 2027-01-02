# Feasibility & roadmap — Boogerman native recomp

Continuation entry point: current state + the ordered plan (Next Work).
Companion docs: `SESSIONS.md` (numbered evidence log, indexed — grep it),
`HARNESS.md` (build/run/measure rules + pitfalls), `FEEDBACK.md` (user
reports, F-IDs), `RAM_MAP.md` (guest addresses), `../tests/ANCHORS.md`
(regression constants). Agent process rules: root `QWEN.md`.

## The question, answered with evidence

"Is it really that hard to reverse/recompile a Mega Drive ROM? People port
PS2/PS3 games now."

Correct intuition, with one correction: those PS2/PS3-era ports (and the N64
recomp wave) are mostly **static recompilation or large team decompilations**,
not magic. What changed since my first assessment is that **Genesis now has a
public static-recompilation framework**: `mstan/segagenesisrecomp` (C11
68000→C + clean-room VDP/YM2612/PSG/Z80 runtime, SDL2, fibers scheduler,
headless capture, interpreter fallback for dynamic dispatch). Proof it works
end-to-end: Sonic 1 playable (Green Hill complete), and
`vittau/top-gear-2-genesis-pc` — a shipped, widescreen, 60 fps native recomp
**tested on Steam Deck**, built from a user-supplied dump, 495 commits of
per-game work (disclosed as AI-assisted under maintainer review).

Measured on *our* ROM with zero manual RE (first pass, 2026-11-24):
245 native C functions, 394 callgraph edges, 23/28 dispatch sites fully
static, 5 unsupported-instruction events in one suspect data region,
6 register-indirect dispatch sites for the runtime fallback.
**The code-translation half of the port is already largely automatic.**

What remains hard (and is the real cost):
1. **Runtime integration & validation** — per-game RAM layout, VBlank/IRQ
   shape, Z80 sound driver behavior, DMA/timing quirks; proving behavior
   matches the original across routes (TG2 needed a validation ledger over
   all 16 tracks + soak runs).
2. **Dynamic dispatch coverage** — RAM-pointer dispatch and data-driven
   tables need runtime evidence (`dispatch_misses.toml`) or manual entries.
3. **Z80** — static Z80 recomp is experimental in the framework; the sound
   driver may need the runtime Z80 backend or manual work.
4. **Enhancements** (widescreen/60 fps) are per-injection-site RE work, like
   Sonic's `[[widescreen_site]]` list — optional, after baseline parity.

So: not "impossible in a session" anymore for the *pipeline*, but a **serious
multi-milestone project** for a *validated playable port*. TG2's 495 commits
is the honest order-of-magnitude for polish; incremental milestones are
verifiable much sooner.

## Milestones

State as of session 169 (2026-12-18). Per-session evidence lives in
SESSIONS.md (indexed); the ordered open plan lives in Next Work below.
s149 restructure: session history split out of this file; harness rules
consolidated in HARNESS.md; user reports tracked in FEEDBACK.md; regression
constants in ../tests/ANCHORS.md.

- **M0 ✓** Web reference port (`../web/`) — measurement oracle only
  (frame captures + input scripts); not a play alternative.
- **M1 ✓** Framework setup + first codegen (245 native C functions,
  394 callgraph edges; prebuilt recompiler v0.1.3 SHA256-verified).
- **M2 ✓** Native boot — EU and US reach the authentic interactive title
  (s16/s31); BOOT_ASSIST retired s123, handshake guest-driven.
- **M3 ✓** RE pass — RAM map complete s126 (player_object FF1A0E,
  level_modes 0244→006EFE→09CBC4→FF0A50, plc_pending FF0254); audio
  fidelity s124/s125, EU delivery s133; clean-room nominal cost model
  (s122 user decision).
- **M4 ✓** Playable baseline — US 13001-frame route 8 markers and EU
  f2024 commit frame-exact vs oracle (s78–s123); user manual play to
  level 3 (s95); Deck + PC user-verified (s132–s134).
- **M5 ✓** Platforms & public package — Linux/Steam Deck verified
  s128–s134 (WSL gcc, GLIBC_2.34 floor, gamescope); GUI launcher +
  engine-only public-safe build s135–s137; public releases v0.2.0 (s137),
  v0.3.0 (s143), v0.4.0 (s146), v0.5.0 (s148, M7 saves+cheats),
  v0.5.1 (s150, F-005 cheat fix), v0.5.2 (s151, F-006 throw/burp split),
  v0.5.3 (s153, M7c level select), v0.6.0 (s158, F-007 level-select fix +
  world labels).
- **M6 ✓** Enhancements — all stages complete s147, each behind the
  fidelity guarantee (options off ⇒ byte-identical output):
  stage 1 host canvas + toggle (s138); 2a actor draw-cull widening (s139);
  2b camera-bound clamps (s140); 2c host GameVideo adapter + meta-tile RE
  (s141); 2d BG upload phase + DEFAULT-ON margin synthesis (s142);
  2e high-refresh presentation (s144); 2f internal-res HD redraws (s145);
  2g true 16:9 400x224 polish + margin-continuity root cause (s147).
  (Stage letters are unique here; the s145/s147 session entries reused the
  2c/2d labels.) Widescreen opt-in OFF; F-001 end-of-map residual open.
- **M7 — launcher extensions (IN PROGRESS, user request 2026-11-30).**
  a saves management + b cheats DONE s148 (launcher SAVES/CHEATS screens;
  in-game hotkeys documented in PLAY.txt); cheat pin semantics corrected
  s150 (F-005: byte-vs-word clobber + true cape counter FF1A3E); s151
  split throws/burps (F-006: 4 knobs LIVES/HEALTH/THROWS/BURPS). c level
  select DONE s152 (launcher LEVEL SELECT over the 25 password-table resume
  points; engine title injection = the guest password-match state); F-007
  fix s154 (LEVEL SELECT ignored START so the handoff never fired for
  START-confirmers, and the +300f injection delay let a START-at-title press
  commit level 1 first — now START confirms and the injection re-asserts the
  mode/commit bits until the load countdown begins; engine Win+Linux
  battery-proven, off byte-identical). d/e local/online co-op RESEARCHED s160
  (user decisions: M7d = companion object, the shared-input variant rejected;
  M7e = LAN/direct-IP only) — staged plans in Next Work 3d/3e. d1 P2 liveness
  DONE s161 (host-side only: logical_players=2 + [coop] gate + launcher CO-OP
  row / CONTROLS P2 page; P2 edges proven in guest RAM, off byte-identical).
  d2 companion prototype DONE s163 (real guest object via injected 68K + P2
  movement + SAT-chain render). d3 damage interaction DONE s164–s166: field
  inits (96bbc72), contact-destroy attributed + cull-pin fixed (s165),
  host-side damage reaction (Option A) s166 — contact threat scan on the
  guest's own cat/hp signals, health −1 + invuln flicker, KO→respawn;
  probe-proven (natural hit hp 5→4 + KO/respawn +90 exact). The guest hit
  system is P1-addressed end-to-end, so guest-code resume is closed.
  User co-op PLAY-TEST 2026-12-17 (F-008/F-009): the icon-like companion =
  the s163 placeholder art (intentional), missing platform collision =
  unimplemented d2 floor clamp (confirmed) ⇒ d4 restaged: companion tile
  collision + dedicated art first, then camera leash + transition lifecycle.
  d4(1) TILE COLLISION DONE s168 (F-009): cave yield_cont JSRs the guest
  ground clamp $00453E (host pokes dy=0 + refreshes y1; FF0A5A clamp
  removed); probe-proven settle/staircase/platform/jump; Win 66/62 + Linux
  52/52, OFF hash EXACT; USER-CONFIRMED 2026-12-18. d4(2) DEDICATED ART
  DONE s169 (F-008): the render hook clones the player's own live SAT
  entries (uploader range 21-28, live subset = pose) into slots 76-79,
  translated by the companion-player world delta — the companion now draws
  as Boogerman with P1's current animation frame (tail PNG: two Boogermans);
  battery +3 checks/platform; USER-CONFIRMED 2026-12-18 ("character model
  for companion is the same as main character" — F-008 closed; the pose-
  mirrors-P1 observation filed as F-010, confirmed intentional s169 design).
  d4(3) CAMERA LEASH + RESOURCE POLICY DONE s170: RE (cal-a dump-diff)
  screenX = worldX - camX($FF0698) + $74 (player tile 21 and companion clone
  tile 76 agree exactly); the host clamps the companion's worldX into the
  visible window every frame (+/- g_ws_margin), X-only; lives/throws/burps/
  score already global (no code change), health per-object; policy documented
  in PLAY.txt. Battery +5 checks/platform (clamps>=8, viol=0 over 600 hook
  frames, all 3 phases); the probe also caught the lifecycle hazard live: a
  P1 death mid-sprint => guest arena churn wipes the companion ctx (item
  (6) after the 2026-12-19 reorder + F-011 insert). d4(4) COMPANION-DRIVEN ANIMATION
  DONE s172 (F-010): RE — the guest keeps NO companion animation state
  (poses materialise per (state,facing) in P1's SAT entries, families 05xx
  right / 0Dxx left); the host learns P1's renders into per-(state,facing)
  rings and drives the companion from its OWN motion state — a companion
  jumping while P1 stands renders the learned rise pose (INDEP-proven; the
  24-hook air timer kills the apex stand blip). Battery +6 checks/platform
  Win 80/76 PASS (4 pre-existing hybrid drift) + Linux 66/66 ALL PASS; OFF
  f13000 hash EXACT both. USER PLAY-TEST 2026-12-19: the companion renders
  BROKEN in play (model shatters into pieces on every P2 action; P1 controls
  still affect its animation) => F-011 filed (record-first per user
  direction); the s172 markers passed but play-test truth supersedes (s132
  pattern) — d4(4) stays probe-proven only. d4(5) F-011 fix DONE s174:
  root cause = ring learn captured P1's SAT slots mid-builder-update at
  pose-change frames (mixed old/new pose tiles) replayed every 8 frames,
  compounded by the s172 clip-to-4 pool; fix = learn-time pose-stability
  gate + clone pool 8 (unclipped 5-7-tile frames) + per-frame [COOP-ART]
  shatter-catcher. Probe f7375/7400/7525 whole poses == no-ring control;
  battery Win 78/82 (4 pre-existing hybrid drift) + Linux 68/68 ALL PASS;
  OFF f13000 hash EXACT both. Symptom 2 (P1 bleed) documented by-design.
  User play re-test REOPENED s178 (companion = live mirror in
  play-pattern; the s177 trio closed F-013 only); s179 root cause
  (freeze counts REJECTED attempts => chaotic input starves rings empty;
  guest keeps no pose bytes on object 2); d4(5e) ring fix DONE s180
  (episode-skip gate + acceptance freeze + crouch key, KEYS 10;
  chaotic-input checks +8/platform): Win 86/90 (4 pre-existing drift) +
  Linux 76/76 ALL PASS, OFF hash EXACT both, probe src=learned on all P2
  actions + INDEP + keys=8; user re-test 2026-12-21 FAILED (still
  reproduced; s180 claim retracted at play level, s181 docs-only; replay
  evidence preserved; research-first repro next). **s182: torn-snapshot
  root cause measured (intruder tiles parked in P1's SAT slots 21-28,
  ring-persisted; hurt variant disproven; stale-facing measured) + coherence
  gate + family-majority facing + [COOP-TEAR] catcher; headless pixel proof
  companion whole/coherent, TEAR=0; Win 87/91 (4 pre-existing drift) +
  Linux 77/77 ALL PASS, OFF hash EXACT both; user re-test pending).**
  **s183 re-test FAILED again (fourth marker-vs-play gap): "same behavior,
  don't see improvements; no distinct animations for P2, P1 animations
  still mirror on P2" - s182 claim retracted at play level; docs-only
  session; rework options below (user decision pending).**
  **s184: user chose host-owned identity; companion-owned animation clock +
  per-key phase offset landed (pick = ((own_tick>>3)+ckey*3)%rn, own resets
  at each companion state entry); smoke own= resets verified, TEAR=0; Win
  87/91 (4 drift) + Linux 77/77, no-tear PASS, OFF hash EXACT both; user
  re-test pending.**
  **s184 re-test FAILED 2026-12-23 (fifth marker-vs-play gap): companion
  still mirrors P1 in play, fix produced no observable change; claim
  retracted. USER DECISION (s185): host-side companion-mirror route
  abandoned; guest-native 2P chosen for F-011/F-012. Docs-only; planning
  session next.**
  **s186: guest-native 2P planning session DONE (Next Work 3f, slices
  f1-f7); docs only, no code.**
  **s187: guest-native 2P f1 RE inventory DONE (docs only): dispatcher
  head 0080AE-009300 fully inventoried (54 absolute pad reads, 25
  per-object flag sites, 41 continuation-PC immediates, ZERO ctx
  immediates — A4-relative; cluster ~0080AE-00D2xx ≈ 20.8KB fits the
  32,710B cave); builder pinned by OBJ-TL taps (sweep $004882 -> tile
  writer $0048E0, SAT write site $004956, slots 21-28 rewritten every
  frame, per-tile descriptor pattern word @ A0+$18CE = the animation
  state; FF06D0 ticker NOT the driver); all callees object-generic;
  STRATEGY = cave copy with rewritten immediates (Option A, evidence +
  open items in RAM_MAP s187). NEXT = f2.**
  **s188: guest-native 2P f2 DONE — cave copy [0080AE,00B300) → 0x030200
  (264 sites, 0 residual), stub $034000 (type 5 — the $4970 cmpi.w #$4 gate
  skips type<4 handlers; frame-table ptr (4E,A4)=FF1A5C; hit gate 0 — f6;
  spawn words = cave data $034200/02 + env override), engine markers;
  s168-style probe markers PROVEN on both spawn variants (ground settle
  $E8 + apex $B4; platform settle+stair $A8 + apex $74; PLAYER 2 drives
  the copy via the PAD class — a host kick cannot accumulate); battery
  GREEN: Win 102 checks 98 PASS + only the 4 pre-existing hybrid-drift
  FAILs, Linux 88/88, OFF hash EXACT both; coop2 11/11 both. NEXT = f3.**
  **s189: guest-native 2P f3 DONE — combo-quirk pad swap REMOVED (obj2's
  combo reads its OWN FF050E — F-012 gate; 262 sites, was 264); locomotion
  markers XMOVE/INDEP1/INDEP2/CROUCH on worldX ctx+0x16 (crouch word
  ctx+0x24); camera census NO ACTION (FF027A/7C = effect staging; camera =
  FF0698/9A via 003550; zero writes in the cut); FF0266 producer external
  (hit gate 0 kept); probe deterministic (walk +/-, crouch, jump apex $B4,
  INDEP both ways); battery GREEN: Win 113 checks 109 PASS + only the 4
  pre-existing drift FAILs, Linux 99/99, OFF hash EXACT both; coop2-loco
  11/11 both. NEXT = f4.**
  **s190: guest-native 2P f4 PARTIAL — RE pinned the art-bank defect (pattern
  producers add ctx+$3E; P1=0x0131, copy=0 => 04xx family, OBJ-TL tap
  FF18EC=0400 @ $004BE4); host pokes acc from P1 + mirrors P1's size words
  @$196E; [COOP2-POSE] trace flips 0400 -> 0531 in-run; obj2 stays 05xx
  through P1's 0Dxx phases (P2-independent at RAM level); pixel proof v2:
  whole sprites in idle + P1-walk shots, sway-set-mismatch garble in the
  walk-stop shot (index-parity size mirror limit) => size parity carried.
  NEXT = f4 remainder.**
  Next after the gate: d4(6) transition lifecycle, then d5 (ship).
  F-001 WS end-of-map fix deferred until M7 complete
  (Next Work item 6). Hybrid codegen drift found s152 is PRE-EXISTING
  (Next Work item 8), not caused by level select.

## Next Work

Anticipated, in order. Closed items kept as one-line history.

**CURRENT (s236, 2027-01-03):** the active initiative is guest-native 2P co-op
(3f). **s236 play receipt: F-027/F-028 STOMP USER-VERIFIED ("P2 Jump on breakables work",
"P2 Jump on enemies work") — the s235 CCCA stomp fix is correct for enemies/breakables;
those f5 play gates CLOSE. BUT C2 JUMP-PAD REOPENED + C3 CHECKPOINT still fail ("P2 Jump on
jumppad does not work", "P2 Jump on checkpoint (wooden toilet) does not work";
logs_s235_testing.zip 11270 exec on the s235 exe f9ae44fc). The s233/s235 "C2 = same stomp
mechanism (gate-2 CCCA)" inference is SUPERSEDED — the jump-pad launch is NOT the generic
CCCA stomp/bounce (it fails while enemies/breakables work). C2 jump-pad + C3 checkpoint are
distinct "jump on object" handlers the obj2 copy does not carry. NEXT = RE + runtime capture
of the jump-pad launch handler + checkpoint activation handler (paid worker, background),
verify via harness, fix => F-017 C2/C3 close => co-op ships (f7).**
**s235 STOMP FIXED (F-027/F-028; C2 claim SUPERSEDED s236): the s233 stomp fix had TWO stacked bugs, found
via stub-marker + branch-NOP isolation on the faithful user replay. (1) GUARD CCR BUG — the
s233 normalizing guard restored D0 via move.l (a7)+,d0 BETWEEN cmpi.l #CC72 and bgt.s, which
disturbed the branch flags (recomp lazy-CCR) so bgt wrongly SKIPPED every query hit (the
query DID hit gate-2 targets — slot writes pc=003A98; the s234 "no overlap" claim was a
misread grep, RETRACTED). (2) AIRBORNE RE-ASSIGN HAZARD — 009310 cmpi.l #A97A (s218
CONT_SHIFT'd to $032ACC) mis-compared the ORIGINAL CCCA ($0000CCCA < $032ACC) and overwrote
it with A97A/AACE before it ran. FIX: D1-scratch guard (cmpi immediately before bgt, no
push/pop) + a second normalizing stub $034540 for 009310. Site count 251. PROOF: converted
user route obj2 query hit -> CCCA -> bounce F700 (pc=00CCCA) at f2825/3725/5005; dig still
passes (343d1d9575abe493). Battery +airborne/D1-CCR static guards. NEXT = f5 USER PLAY
RE-GATE (stomp/breakable/enemy/jump-pad) + C3 checkpoint (runtime capture) => F-017 closes
=> co-op ships (f7).**
**s234 play receipt: F-026 DIG USER-VERIFIED ("P2 garbage digging works fine"). BUT the
s233 stomp fix FAILED in play — "Jumps on breakables/enemies/jumppad/checkpoint don't work"
(logs_s233_testing.zip). RETRACTED the s234 initial "airborne bypass / never reaches 009374"
claim — it was a LOG-DECODING ERROR (OBJ-TL logs the LOW WORD of ctx+48: v=002ACC IS 032ACC=
A97A; res= in POSE is ctx+4 not ctx+48; query PCs write no tapped address). Worker RE +
main-thread verification on the faithful replay (ALL 12114 execs matched, obj2 FF1B6E): obj2
runs the SAME airborne state machine as P1, sets A97A/AACE, reaches + EXECUTES the query
009374 every descending frame; the query 003A2E is object-generic (a4-relative box, capstone-
verified). P1 stomps (f3511 pc=009396->CCCA, f3513 bounce F700; f5355). obj2 NEVER writes CCCA
=> query returns D0=0 every frame: NO gate-2 target box overlaps obj2's box (box shape obj2==
P1 ±9/±0x18; enemy gate=2 confirmed; measured near-miss f5699 obj2 lands ~39px short). The
s233 guard stub + CCCA restore are CORRECT and on the path (worker proved query-hit => CCCA
always). [SUPERSEDED by s235: the "query D0=0 / no overlap / positioning" conclusion was
WRONG — a misread grep (`v=0000` also matched `v=000002`). The query DID hit; the s233 guard
stub's bgt wrongly skipped (CCR bug from move.l between cmpi/bgt) AND 009310 overwrote the
original CCCA. s235 fixed both; obj2 now stomps (CCCA bounce) in the converted user route.]**
**s233 s226 interaction backlog (worker RE + capstone + harness): F-026 DIG —
the crouch entry's heap-tile (class $4E) dig continuations 008682 #B848 / 008630 #B85E were
mis-overridden to C0 (plain crouch) in s212 => obj2 crouched on garbage heaps but never dug;
restored the object-generic dig handlers. HARNESS-PROVEN (staged probe obj2-on-heap+DOWN =>
resume B848/B85E + anims, RUN_DONE 343d1d9575abe493; ALSO the user dig replay route). C2
JUMP-PAD / F-027 STOMP-BREAKABLE / F-028 STOMP-ENEMY are ONE mechanism (worker pinned): the
airborne query 009374 jsr $3A2E mask 2 (gate-class-2 = enemies/breakables/pads) -> guard 009382
cmpi.l #$CC72,$48 -> 009396 #CCCA stomp/bounce handler (bounce velY $F700 + 00CD06 jsr $36BA
damages the target). 009396 was CONT_IDLE + the kept-original guard always diverted obj2 (cave
fall resumes > CC72). FIX: 009396->CCCA + 009382 BRA.W to a NORMALIZING guard stub $034500
(subtract delta for cave-copy resumes; a plain threshold shift would wrongly pass restored
handlers CD4E/CD7E/etc). Mechanism + capstone guard stub + sites + object-generic CCCA verified;
obj2 locomotion intact (no HALT/DUP). Site count 250->251. Battery +13/platform. Stomp TRIGGER
feel = f5 user play re-gate (clean headless trigger repro blocked by staging precision — fake
targets HALT the chain, resume pokes fight the jump/fall state machine, converted replays drift
off small targets; s221 precedent). NEXT = f5 user play re-gate (dig + stomp/breakable/enemy/
jump-pad) + F-017 C3 checkpoint (runtime capture) => F-017 closes => co-op ships (f7).**
**s232 play receipt (docs-only): F-029/F-031 teleport USER-VERIFIED — "P2 Horizontal
teleport works fine", "No air-walk observed"; vertical teleport "does everything correct"
except a residual mid-jump edge case (P2 can die spawning between branches) => filed F-032,
DOCUMENTED + ACCEPTED by the user (no fix planned: the teleport is a safety guard, not a game
mechanic). F-030 all-level spawn RE-VERIFIED (Level 3 natural + LEVEL SELECT normal + boss —
"In all 3 cases P2 spawned correctly"). ALSO confirmed in play: the spit item (throw->spit
replacement) animates + fires correctly for P2; Quick Save / Quick Load preserves P2's position
and controls. The f5 teleport play gate is CLOSED (core fix verified; edge case accepted).**
**s231 F-029/F-031 teleport robustness FIXED (harness-proven; USER-VERIFIED s232):
F-030 Level-2 spawn USER-VERIFIED ("P2 correct spawn at level 2"). Teleport had TWO
confirmed bugs — coll-box desync (air-walk: integration never recomputes coll from world pos,
ground clamp reads stale coll Y1) and hazard destination (obj2 at P1's current X lands on a
hazard P1 is passing through, stays, drains pool). FIX: teleport obj2 BEHIND P1 (opposite P1
velX = traversed safe ground), 32px above, and FORCE its coll box to P1's shape (guaranteed
sync). Walk-away probe: obj2 takes NO damage (the pool drain was P1 on the thorn route, not
obj2); teleport probe coll y1=00E0 synced both dims. Host-only (no stub/site change). Battery
+6/platform (Win 175, Linux 161).**
**s230 F-030 + F-029 FIXED (harness-proven): F-030 P2
now spawns at ALL field levels (Level 2+ included) — the host computes `gameplay` from the
full password-table mode set (25 levels + sewers $24) and publishes a field-mode flag
($034204) the stub tests, replacing the hardcoded $10/$24 gate; staged L2 probe REFOUND
wx=0D10 beside P1 (0CF8), walks. F-029 teleport now drops P2 in from ABOVE P1 (wy-$20, the
install offset) so the ground clamp settles him safely (no under-ground/death); probe
to=(0098,00C8) both dims, walks after. Stub entry shrank 16B (main-stub PCs -16, health
anchor 034118->034108); site count stays 250. Battery +7/platform (Win 169, Linux 155).**
**s229 play receipt (docs-only batch): F-025 RETURN-transition fix USER-VERIFIED
("Toilet warp back to Level 1 works") + P2 correctly exits Level 1 with the proper
cutscene. Two NEW items filed: F-029 the teleport guard places P2 under the ground / kills
him (user fix = always teleport P2 ABOVE P1, wy-$20, so the ground clamp settles him) and
F-030 P2 does NOT spawn at Level 2+ (root cause PINNED from s96 RE: the stub + host
gameplay-mode gate is only $10/$24, but Level 2 gameplay = mode $11; the teleport cannot
recover a MISSING obj2). NEXT = fix F-030 (widen the gameplay-mode gate to the full
field-mode set) + F-029 (teleport above P1), then the s226 interaction backlog.**
**s228 F-025 RETURN-transition P2 off-screen FIXED (host-side, harness-proven;
USER-VERIFIED s229) + the far-distance teleport safety guard IMPLEMENTED:**
boogerman_coop2_frame now tracks P1's LIVE worldX/worldY (FF1A24/FF1A26) into the stub
spawn words $034200/02 (= P1+$18 / P1-$20) EVERY gameplay frame at the $000776 hook
(immediately before the stub scan; FF1A5C!=0 = the stub's create gate), so obj2 re-creates
BESIDE P1 after ANY transition (return/forward/death-respawn). Staged return probe: P1
re-spawns at the return point wx=1378 (FF0A58 poke survives the L1 load), obj2 REFOUND
wx=1390 (P1+$18), walks; no HALT/DUP. EXTRA guard (NOT the fix): one-shot teleport P2->P1
when >1.5x visible WIDTH (480/600) OR HEIGHT (336) apart — BOTH dims (s227 vertical
levels); position-only (state words preserved => responsive; zeroing +38/+3A stalled
idle->walk); armed for launcher co-op ([coop] mode=1), env GENESIS_COOP2_TELEPORT=1/0 for
probes; ON fires dx=560 + dy=384 and obj2 walks after, OFF inert. Battery +18/platform;
site count stays 250 (no stub/site change). **s226 feedback batch filed (docs-only):**
F-026 dig garbage pile, F-027 stomp-breakable, F-028 stomp-enemies (all: faithful replay
matched, obj2 alive but the interaction has no effect; mechanism to pin at fix time) +
fresh C2/C3 replay evidence. **F-025 root cause (PROVEN s225):** after the sewers->Level 1
return flush obj2 IS re-created (ctx REFOUND) but the stub re-spawned it at the level
DEFAULT start (wx=0098, the FROZEN install-time spawn words) while P1 spawns at the
transition RETURN POINT (wx=1378) => obj2 ~4832px OFF-SCREEN left (camera follows P1);
alive + responsive, just invisible. Forward flushes masked it (spawn point == level start). **F-024 toilet-warp freeze
FIXED s224 + FORWARD USER-VERIFIED s225** ("P2 successfully flushes and both appear in the
sewers"); the return-direction spawn bug is split to F-025. The toilet flush (P2 DOWN)
routes obj2 into the LEVEL-EXIT family s223 left
CONT_IDLE; 0087F8 #CA8C idle-redirected => obj2 stuck in the 008806 +4C wait loop; restored
the 2 object-generic exit handlers (0087F8->CA8C, 008848->CAD0). DESIGN REVERSAL of s223:
the toilet IS a level exit, so obj2 completes it => the 00882A mode commit advances BOTH
players (natural co-op); the s209/s210 arena-reset hardening re-creates obj2 in the new
level ([COOP2] ctx REFOUND marker added). Site count stays 250 (CONT_IDLE 13->11,
CONT_OVERRIDE 36->38). Battery +10/platform. **F-023 nose-gate USER-VERIFIED FIXED s223**
(2026-12-31 play receipt: "nose warp is working"): the door-entry handler 00845A #CD4E was
CONT_IDLE => obj2 stuck in the 00847A +4C wait loop on UP at the nose; restored the 5
object-generic door handlers (008340/00837C/0083E2/00845A/0084B4 -> CF70/CEF8/D202/CD4E/CD7E).
ALSO fixed the
invisible-duplicate obj2: the stub's cave-only resume scan missed obj2 running original
ROM handlers (rope/door) / trampoline yield => scan_type fallback type5+idx$50 + host
[COOP2-DUP] marker. Site count stays 250 (CONT_OVERRIDE 31->36). Battery +15/platform.
F-015 core USER-VERIFIED FIXED (s212/s213). **F-018 rope FREEZE fully FIXED +
USER-VERIFIED** (single-rope s214/s215; multi-rope P2-only s216/s217). **F-019
fast-slide FIXED + USER-VERIFIED s217.** **F-016 action repertoire FIXED s218 +
USER-VERIFIED s219.** **F-017 sub-step A SHARED ABILITIES DONE s220 + USER-VERIFIED
s221 + F-020 fart-fly FIXED s220 + USER-VERIFIED s221** (2026-12-30 play receipt: "P2
fart-fly, flaming fart/burp, charged flaming fart/burp are working" — f5 play gate for
sub-step A CLOSED): FF0241 (pepper/flaming) + FF0240 (item-2) UN-privatized — obj2 reads
the SAME shared flags P1 uses, so any player's pickup powers both; fart-fly works for P2
(jump + hold C in air; gate 009418 airborne; flight BA92/BA20, fall CC16 restored). Site
count 261->246. **USER DESIGN DECISION (s219): (1) SHARED ABILITIES (DONE s220 + verified
s221); (2) SHARED HEALTH POOL — damage to either reduces one pool, bigger co-op start,
reuse single-player death/respawn (DONE s221 — sub-step B).** DONE s221 + USER-VERIFIED
s222: **F-017 sub-step B SHARED HEALTH + hurt** (pool = P1 ctx+0x30 FF1A3E; obj2 hittable +
damage redirected to P1 pool + bigger start; P1 IS THE HEALTH AVATAR — flinches/dies/respawns
for either player's hit, P2 keeps acting; hit stubs h1/h2/h3 034368/0343BC/034420, hazard
guards hz_a024 034480 / hzd_fatal 0344C0, site count 246->250). **s222 play receipt: P2 takes
enemy damage, 4 hits to die, P2 picks up items, P2 respawns correctly => the enemy-contact
redirect + C1 items CONFIRMED in play.** C1 items DONE (side effect of the hit-gate). Then
**C2 jump-pad / C3 checkpoint** (checkpoint handler needs a runtime capture). Each slice:
RE -> harness verify -> guest-native fix -> battery Win+Linux -> f5 user play gate.
Camera-leash CLOSED (user accepts P1-follow). **USER DECISION (s213): FULL PARTNER IN ONE
GO — all fixed before co-op ships.** **s222 MAINTENANCE: legacy host companion RETIRED
(boogerman_coop.c removed, adapter hooks + battery suite + fixtures removed); coop2 is THE
co-op mode, armed by the launcher CO-OP toggle ([coop] mode=1); ~70GB historical captures
cleaned (site-generator inputs kept). LOW-PRIORITY polish queued: F-021 cape colors per
health, F-022 P2 distinct look.** **NEXT after s235: (1) f5 USER PLAY RE-GATE for the s235 stomp fix
(F-027 stomp-breakable, F-028 stomp-enemies, C2 jump-pad — obj2 now query-hit -> CCCA ->
bounce F700 in the converted user route; the s233 guard CCR bug + 009310 airborne re-assign
hazard are fixed). (2) F-017 remainder C3 checkpoint (handler unresolved, needs runtime
capture; logs_jump_on_checkpoint.zip 8565 exec). Then F-017 closes and co-op ships (f7).
(3) LOW-PRIORITY polish: F-021 cape colors, F-022 P2 distinct look. F-026 dig USER-VERIFIED
s234. The f5 teleport re-gate is CLOSED (USER-VERIFIED s232; F-032 edge case ACCEPTED).
F-030 all-level spawn USER-VERIFIED s231/s232. s235: F-027/F-028/C2 stomp FIXED (two stacked
s233 bugs: guard CCR + airborne re-assign); site count 251.** See
FEEDBACK F-016/017/018/019/020/021/022/023/024/025/026/027/028/029/030/031/032 + 3f f6 + SESSIONS s213-s235.

**USER GATE (2026-12-20):** all companion ANIMATION issues are fixed before
anything else proceeds — F-011 reopen residual (missing/scattered parts on
jump/move/crouch), F-012 companion-owned animation (independent of P1
input; the "by design" label is WITHDRAWN), F-013 always-on P2
transparency/blink. d4(6) lifecycle and d5 ship stay queued behind them.
**s178 re-test: F-013 CLOSED (user-confirmed: no more transparency/blink).
F-011/F-012 REOPENED: the companion is a same-moment live mirror of P1
(idle sway included), no pose change on P2 actions. s179 research DONE:
root cause reproduced = the 240-freeze budget counts REJECTED learn
attempts, so chaotic human-like input freezes walk/rise/fall rings EMPTY
=> permanent live-mirror fallback; guest keeps no pose bytes on object 2
(ring path stays the pose source). Gate holds; **s180 FIX LANDED:
episode-skip learn gate (the s174 multiset window structurally cannot
learn advancing cycles — 37 walk-R attempts, all-distinct multisets, 0
matches) + acceptance-based freeze (never freezes n<2) + crouch ring key
(KEYS 8->10); chaotic-input acceptance checks +8/platform; probe: P2
walk/jump/crouch all src=learned + INDEP + keys=8; Win 86/90 (4
pre-existing drift) + Linux 76/76 ALL PASS, OFF hash EXACT both.
**RE-TEST 2026-12-21: FAILED — F-011/F-012 still reproduced (pixel
distortion; pattern looks different from earlier re-tests); the s180
play-level claim is RETRACTED (third marker-vs-play verification gap,
s132/s178); s181 docs-only; the re-test's feedback replay is preserved in
playable/boogerman-engine-win64/logs/ (not committed). NEXT = research-
first headless repro from that replay -> torn-snapshot source -> fix +
play-pattern acceptance; gate holds until user-confirmed.**
**s182 research DONE + FIX LANDED: exact-session headless repro (9649/9649
executions matched) reproduced the shatter in PNGs; torn sets = P1's tiles
+ scene/enemy intruder tiles the guest parked in SAT slots 21-28 that frame
(plank fragments visible in the set), ring-replayed every 8 frames = the
persistent jigsaw; hurt/knockback variant DISPROVEN (health word constant,
0 drops over the session); stale-facing measured (fam=0D stored under
face=+1, x1706). Fix: coop_set_coherent (family uniformity + per-state bbox
envelope; caps MEASURED from two sessions' learn histograms, XCAP 44 /
YCAP {42,40,72,72,12}) at learn + pick-time [COOP-TEAR] catcher (battery
asserts zero, both platforms); facing key = the set's own tile-family
majority (s_p1_face deleted). Pixel proof: chaos-probe captures 6500-7500
show the companion whole/coherent in stand/walk/crouch; TEAR=0; rings stay
full (14750 learned picks vs 7 live). NEXT = user re-test; gate holds until
user-confirmed.**
**RE-TEST 2026-12-22: FAILED AGAIN (fourth marker-vs-play gap) - "F-011/
F-012 same behavior. don't see improvements. no distinct animations for P2,
P1 animations stil mirror on P2." s182 claim retracted at play level; s183
docs-only. READ-THE-CODE mechanism for the perception (s183): the companion's
pick STATE follows P2's pad (FF0504/FF050E), but pose CONTENT is P1's
renders (ring learned from P1's SAT entries), the cycle clock is GLOBAL
((g_frame_count>>3)%rn), and an empty key falls back to live-mirroring P1's
CURRENT entries => the companion reads as a phase-locked clone of P1, never
its own character; the tear/coherence work fixed fragmentation, not
independence. USER ASKS: re-work the whole P2 display/animation approach?
Options (decision pending, gate holds): (a) HOST-OWNED ANIMATION IDENTITY -
companion-owned cycle clock (phase per companion state entry, not global
frame) + visual identity (palette/tile remap or distinct idle cadence);
engine-only, small, keeps the ring as pose source. (b) (a) + host-side pose
timeline (per-state entry ticks drive pick index). (c) GUEST-NATIVE 2P -
duplicate the guest player routine for object 2 (real guest physics +
animation); the guest keeps no pose bytes on object 2 (measured s172/s179),
so this is cave-scale work touching boot/anchor-sensitive code - milestone-
sized. RECOMMENDATION: (b) first (cheap, measurable: phase-diff marker +
palette pixels + existing INDEP), (c) only if the user wants guest-authentic
P2 and accepts the risk. NEXT = user decision; gate holds.**
**s184: user chose host-owned identity; implemented as recommended (b):
pick index = ((companion own tick>>3) + ckey*3) % rn, own tick resets at
every companion state entry; [COOP-PICK] traces carry own=. Smoke: own=
resets verified at walk/crouch entries (P1 still walking during the crouch
entry), TEAR=0; battery Win 87/91 (4 pre-existing drift) + Linux 77/77,
no-tear PASS both, keys=8, OFF hash EXACT both. Residuals: poses remain
P1-derived art; empty-key live-mirror unchanged.
**RE-TEST 2026-12-23 FAILED (fifth marker-vs-play gap): "still as mirroring
in play and fix didn't seem change anything." s184 claim retracted at play
level. USER DECISION (s185): proceed with guest-native 2P (option (c)) -
duplicate the guest player routine for object 2 so the guest owns P2
physics + animation natively; the host-side companion-mirror architecture
is retired, no further fixes on this route. Gate redefined: F-011/F-012
close via the initiative; d4(6) lifecycle + d5 ship stay queued behind it.
NEXT = planning session for guest-native 2P: scope the guest-side work,
split it into small sessions each carrying measurable value, define
per-session acceptance; docs-only here, user deferred planning to a
dedicated session ("just document the decision and stop").**
**s186: PLANNING SESSION DONE (docs only). Guest-native 2P staged as Next
Work 3f, slices f1-f7, each one small session with its own acceptance;
legacy host companion path stays live until f6 parity, retired at f7;
engine-only first (hybrid deferred); f5 = user play gate closing F-011/
F-012. NEXT = execute f1 (RE inventory, docs-only output).**

Closed: s134 EU audio interruptions gone (user PC+Deck re-test of
v0.1.2); s137 public-safe package PUBLISHED as v0.2.0 (user-approved;
private v0.1.2 stays current for the ROM-derived hybrid profiles);
s143 public-safe v0.3.0 PUBLISHED (M6 widescreen; user-approved);
s146 public-safe v0.4.0 PUBLISHED (HD redraw + high refresh; user-approved);
s147 deferred widescreen polish DONE (true 16:9 400x224 + margin-continuity
root cause; M6 complete); s148 M7 easy items (SAVES management + CHEATS)
DONE + public-safe v0.5.0 PUBLISHED (user-approved; WS end-of-map
flicker/shake documented, fix deferred until M7 complete);
s149 docs/harness restructure DONE (ROADMAP split: plan here, evidence in
SESSIONS.md; HARNESS.md + canonical regression battery + ANCHORS.md;
FEEDBACK.md user-report ledger + PLAY.txt reporting instructions; QWEN.md
agent rules; RAM_MAP current-truth table; READMEs refreshed; .qwen/
gitignored; s148 census scripts committed);
s150 F-005 cheat pin fix DONE + public v0.5.1 PUBLISHED (user-approved;
s148 word pins zeroed the lives/ammo BYTES; true health = cape hit counter
FF1A3E, floored 1→2 keeping 3; byte pins + glue_peek conditions; poke+dump
ON/OFF semantics in the canonical battery; Win 30/30 + Linux 23/23, off
byte-identical; fresh-clone census EXACT Win+Linux on extracted assets +
cheats semantics on the published Win binary; Next Work 7 comment fix
closed);
s151 F-006 throw/burp split DONE + public v0.5.2 PUBLISHED (user-approved;
user re-test of v0.5.1: "burps" was the throw ammo; 4-knob CHEATS
LIVES/HEALTH/THROWS/BURPS, new FF023E burp pin; carrier diff regenerated
for app_config.[ch]; battery extended both platforms Win 34/34 + Linux
26/26; fresh-clone census EXACT Win+Linux on extracted assets + 4-knob
cheats semantics on the published Win binary);
s153 M7c level select DONE (s152) + public v0.5.3 PUBLISHED (user-approved;
launcher LEVEL SELECT over the 25 password-table resume points, engine
one-shot title injection = guest password-match state; fresh no-dumps clone
pubclone153 @ 4d0c90b builds Win+Linux engine-only, census EXACT
1194153/61816/81/11; extracted published zip/tarball receipts: WS 400px +
level-select mode 10/lives 2 + 4-knob cheats semantics on the published Win
binary, census on the published Linux binary);
s154 F-007 LEVEL SELECT fix DONE (launcher LEVEL SELECT ignored START so the
handoff never fired for START-confirmers; the +300f injection delay also let a
START-at-title press commit level 1 first — now START confirms and the
injection re-asserts the mode/commit bits until the load countdown begins;
engine Win 37/37 + Linux 31/31, off byte-identical; battery gains
level-race.input + START-race / START-handoff checks; clean playable build
standing rule: native/make-playable.ps1 → playable/ after each session);
s155 F-007 residual DONE (main-menu START was hardcoded to PLAY, so highlight
LEVEL SELECT + START booted to the title and the handoff never fired; menu
START now activates the highlighted row like A — supersedes the s154 "fixed"
claim; battery gains launcher-menu-start-opens-level; playable/ refreshed);
s156 F-007 true root cause DONE (the level only loaded at the ~34s interactive
title, so players saw boot+title and quit first — "always opens title" for both
A and START; injection moved to BOOT ~f300, level loads ~f335 skipping
boot/title/intro; battery gains level-early.input + level-select-early-mode10;
supersedes s154/s155 fixed claims; playable/ refreshed);
s157 F-007 reload loop DONE (s156's unbounded re-assert re-committed most levels
every ~217f because its stop condition watched a load countdown those modes
never touch; re-assert bounded to ~60f after injection, all 25 modes load once
and stay; battery gains level-select-no-reload-loop; playable/ refreshed);
s158 M7c level labels DONE + public v0.6.0 PUBLISHED (world+level names from the
ROM intro-card text table, rows in progression order; extracted published
zip/tarball census EXACT 1194153/61816/81/11 Win+Linux + level-early mode 10;
engine Win 40/40 + Linux 33/33; playable/ refreshed);
s159 framework VENDORED in-tree (user-approved: submodules + carrier diffs
retired; trimmed snapshot at public bases 9907e77f40/6f705f2 with all engine
work applied, keep-set verified byte-identical to base+diffs before conversion;
root LICENSE PolyForm NC + NOTICE.md attribution; fresh clone builds with no
submodule steps; engine Win 40/40 + Linux 33/33, off byte-identical;
playable/ refreshed);
s160 M7 d/e co-op RESEARCH RECEIPT (docs only, no code, no battery run — the
guest already polls BOTH pads every VBlank: US 004DF0→006D60 writes 0502/0504
held + 0508/050A prev + 050C/050E change masks, so the RAM_MAP joy block is
corrected; host P2 plumbing is complete and only gated off (logical_players=1
⇒ gamepad.c never opens a second pad, p2 device NONE, launcher CONTROLS
P1-only); 32,710 B free ROM at 03003A for injected 68K; hybrid cannot use
instruction_hook (interp-only) ⇒ ROM mods need a patched-ROM profile; netplay
facade vendored but recomp-net (MIT) + the lobby backend are absent and the
adapter has no rb_state_save/load. USER DECISIONS: M7d = companion object
only, shared-input merge rejected; M7e = LAN/direct-IP only. Next Work 3d/3e
restaged d0-d5 / e1-e4).

1. CLOSED s138: M6 stage 1 widescreen presentation — [widescreen] config
   in both profiles + engine adapter (M3 ram_layout refresh), launcher
   Settings toggle. Fidelity proven: off ⇒ f13000 framebuffer SHA-256
   byte-identical to the pre-s138 v0.2.0 engine; on ⇒ census/route/EU
   anchor EXACT (present-time only). Known stage-1 limit: actors cull at
   the authentic 320 edge (guest logic), HUD keeps guest positions, BG
   planes wrap-sample the margins.
2. M6 stage 2 (COMPLETE s147; history): s139 DONE actor draw-cull widening; s140 DONE
   camera-bound clamps; s141 DONE host-side GameVideo adapter + meta-tile
   RE + BV self-check harness (decision: guest-side widening rejected for
   pacing drift + 64-cell plane ring; off hash-identical, on census/route
   EXACT); s142 DONE upload-phase close + DEFAULT-ON BG synthesis (even
   grid + row-major words + hscroll delta; self-check 0/320 both planes;
   right-bound map switch => screen-edge repeat; escape hatch
   GENESIS_WS_BGSYN=0). Remaining, in order:
   b. DONE s144: 60 fps / high-refresh presentation — adapter
      presentation_configure/capture/interpolate/reset implemented
      (host-only snapshots + fixed-point phase blend, static pixels exact;
      runner present loop unchanged; launcher HIGH REFRESH row OFF/120/144/
      DISPLAY). Headless proof needs PACED runs (--exit-at-frame
      --no-launcher): capture mode forces turbo and disables high_refresh.
   c. DONE s145: internal-res redraws — launcher HD REDRAW row
      OFF/2X/4X/8X over the framework raster-job GPU re-raster
      (internal_scale, read at video init after the launcher => applies on
      PLAY); native 4:3 only (widescreen canvas owns its rows); OpenGL with
      exact-native fallback; off byte-identical, on guest-exact +
      HD_VERIFY 0 mismatches 2/4/8x (Win GL); Linux headless fallback EXACT.
   d. DONE s147 (deferred user-feedback fixes): (1) aspect — canvas now
      400x224 (~true 16:9), runner logical size follows the game-owned
      canvas (full-bleed, <1% stretch), camera clamps/cull follow
      g_ws_margin=40; (2) margin continuity — root-caused with
      GENESIS_BV_DEBUG=3/4: map RAM complete both scroll directions, no
      mid-level filler; phase-matched backtrack self-check 0 mismatches
      both planes in swamps AND sewers; residuals = animated tiles (live
      global animation frame, authentic) + level-bounds edge repeat
      (guest clamp semantics). s144 "miscontinue" retracted (2:1 stretch
      + bounds, not tile-window residency). EXPERIMENTAL label dropped;
      widescreen stays opt-in OFF. M6 complete.
3. M7 launcher extensions (user request 2026-11-30), in feasibility
   order:
   a. DONE s148: saves management — launcher SAVES screen over the
      runner's local_states slot files (native_save_N.bin + GTHUMB1
      .thumb beside settings.ini): nine rows with mtime + 128x90 preview,
      A = load+play (in-process GENESIS_BOOT_STATE putenv handoff, runner
      loads it like --load-state with normal-boot fallback), X/Delete
      twice = delete. In-game saving unchanged (Shift+F1-F9 save, hold
      F1-F9 load, LB/RB pad, BACK+RB browser, BACK+R3 rewind) and now
      documented in PLAY.txt. Score-cheat variant not needed for a/b.
   b. DONE s148, pin semantics CORRECTED s150 (F-005): cheats — launcher
      CHEATS screen (INFINITE LIVES / HEALTH / BURPS) persisted as
      [cheats] in settings.ini; engine adapter boogerman_cheats_frame()
      pins at the frame-prep seam (boogerman_video renderer_enabled,
      sampled unconditionally by game_video_prepare_frame before
      machine_run_frame, every mode/target); all off ⇒ zero writes,
      untouched guest. s150: the s148 pins were WORD writes into BYTE
      fields (lives HUD x0 / ammo 0) and "health" FF023E is the burp
      meter, not the life counter. Corrected: lives FF022E BCD byte
      floored at 2 (1-ups kept); health = cape hit counter WORD FF1A3E
      (2 red / 1 yellow / 3 flicker / 0 death) floored 1→2, keep 3,
      skipped during death fade (024A FE) / respawn (024A word FFFF);
      ammo FF023C byte held 0x20. Conditions use side-effect-free
      glue_peek (NOT m68k_read* — bus/scheduler side effects at the
      seam). Proof: tools/cheats-verify.input poke+dump ON/OFF arms in
      the canonical battery + ANCHORS. First attempt (fixed V-int-entry
      PC 004DF0 hook) REFUTED s148: gameplay delivers a different entry;
      the frame-prep seam is mode-independent. Launcher ships only in
      the engine build. s151 (F-006): the FF023C pin is the THROW (A)
      ammo — relabelled INFINITE THROWS (ini `ammo` kept); added real
      INFINITE BURPS pinning the C-attack charge meter FF023E byte 0x20
      (drain 009C5A restored per frame; FF023F cadence flag untouched).
      CHEATS screen = 4 rows; battery covers 023E poke+dump ON/OFF +
      burp pin count + launcher burps persist.
   c. DONE s152, F-007 fix s154: level select — launcher LEVEL SELECT lists
      the 25 password-table mode words (ROM 005EC4, 10-byte entries: 4 icon
      words + mode word); A or START hands off GENESIS_LEVEL_SELECT and the
      engine replicates the guest password-match success state (015EC4-015F24)
      at the title window, loading through the normal commit chain. s154: the
      screen ignored START (only A played) so START-confirmers never fired the
      handoff, and the +300f delay let a START-at-title press commit level 1
      first; now START confirms and the injection re-asserts the mode/commit
      bits until the load countdown begins. s155: main-menu START also activates
      the highlighted row (was hardcoded to PLAY), so START alone reaches and
      plays a stage. s156: injection runs during BOOT (~f300), level loads ~f335
      skipping boot/title/intro (the ~34s title wait made players quit first).
      s157: the mode/commit re-assert is bounded to ~60f then stops (unbounded
      re-assert re-committed most levels every ~217f). Engine Win+Linux
      battery-proven (level-verify / level-race / level-early .input +
      no-reload-loop, no pokes), off byte-identical.
      Password loads skip the level card, so world names come from the ROM
      intro-card text table (~007495+); s158 labels rows "<world> <level>" in
      progression order (Boogerville..Pus Palace) + mode word.
   d. Local co-op mod — RESEARCHED s160, design chosen by the user:
      **ROUTE RETIRED AT PLAY LEVEL s185/s186: the host-side companion-
      mirror animation (d4(4)+ rings/clone) is superseded by the
      guest-native 2P initiative in (f); the d0-d3 host facts and guest
      RE below remain its foundation.**
      **COMPANION OBJECT** (the cheap "OR P2's pad into P1" shared-character
      variant was offered and REJECTED; making the player object itself
      generic — 154 absolute P1-pad reads + 26 `#FF1A0E` immediates + camera
      + shared resources — is rejected as ≈ a game rewrite). Key facts: the
      guest ALREADY polls both ports every VBlank (US ReadJoypads 006D60,
      called by the V-int handler 004DF0: `$FF0502`=P1 held, `$FF0504`=P2
      held, `$FF0508/050A`=prev, `$FF050C/050E`=change masks — RAM_MAP
      corrected s160), the host P2 plumbing is complete and only gated off
      (`.logical_players = 1` ⇒ `gamepad.c` never opens a second pad;
      `p2->device = INPUT_DEV_NONE`; launcher CONTROLS is P1-only), and there
      are 32,710 B of free ROM at `$03003A` for injected 68K. Stages:
      d0. DONE s160: research receipt + RAM_MAP joy-block correction (docs
          only; no build/battery — nothing changed).
      d1. DONE s161: P2 liveness, NO guest mod — engine `.logical_players = 2`
          (hybrid profiles stay 1) + a `[coop]` section in settings.ini
          (`mode` 0 OFF / 1 COMPANION) that gates the P2 device (OFF forces
          NONE, COMPANION enables keyboard+gamepad); launcher CONTROLS gains a
          P1/P2 page (row0 PLAYER) and the main menu a CO-OP row (idx7,
          OFF/COMPANION; QUIT moved to idx8). Proof: `tools/coop-p2.input`
          (P2-only presses) + OBJ-TL taps on FF0504/FF050A/FF050E show the held
          mask, prev and rising-edge change pulses landing in guest RAM;
          census + f13000 hash unchanged with co-op OFF and ON-with-no-P2-input
          (Win + Linux). s160 "change mask = XOR, press AND release" note
          SUPERSEDED: FF050C/050E = (prev^held)&held = press edge only.
      d2. DONE s163 (single-level COMPANION prototype; engine Win 51/55 [4
          pre-existing hybrid FAILs] + Linux 41/41, OFF byte-identical; see
          SESSIONS s163). The s160 RE premises were
          CORRECTED by s163 (RAM_MAP s163 section): `$FF0AAA` is the level SPAWN
          table (not render); sprites = SAT mirror `$FF146E` (80x8, VDP link
          chain); ctx allocator `$002E30` (arena), create `$002CDA` (not
          `$011104`); dispatcher `$0031B2` (not `$000BEC`); `$FF02BC` is a
          VRAM-tile bitmap (not a ctx free list). Implementation: injected 68K
          cave `$03003C` (tools/s163-asm68k.py + s163-coop-cave.asm) patched over
          `$000776` (JSR+NOP, entry RTSes); spawn via guest `$002CDA` gated on
          120 settled gameplay frames (avoids the level-commit arena-wipe crash);
          companion = real chain object (priority 2, resume = cave yield stub);
          P2 → impulse host-side at the `$000776` hook, guest `$002752` integrates;
          render at the `$000782` hook inserts SAT entry 76 into the sprite link
          chain (after the guest builder, before V-int DMA). Proof:
          coop-companion-stable.input (P1 idles, P2 walks/jumps) + OBJ-TL world X
          + captures; OFF ⇒ byte-identical (no patch). Placeholder sprite art
          (self-calibrated); flick/attack, collision, level-transition re-spawn
          and dedicated art are d3/d4. Hybrid still needs a patched-ROM profile.
      d3. Interaction — DONE s164–s166 (history: d3a field inits ctx+$2C=1 /
          ctx+$30=5 committed 96bbc72; s165 attributed the "contact destroy"
          to the camera-cull def-resume reload and pinned the companion
          (ctx+$8 bit6); s166 RE showed the guest hit system is P1-addressed
          end-to-end — gate `$3A2E` hardcodes `$FF1A0E`, victims come from
          `FF225A[type*4]`, 122 gate callers = enemy attack sites — so
          Option A (user-approved) implemented: host-side damage reaction in
          the coop frame hook. Threat scan (live block, ≠P1/companion,
          cat≠0, hp>0, center Chebyshev ≤28px), health −1 ctx+$30, 64-call
          invuln + render flicker, KO→90→respawn beside player, no life cost.
          Probe `s166-d3b-damage.input`: natural hit hp 5→4 (threat $FF1A66
          type 004E), KO→respawn +90 exact, guest taps confirm the host is
          the sole writer of FF1B9E. Battery +4 checks/platform PASS. Known
          v1 feel items for user play-test: invuln counts hook calls (~2.1s
          vs guest ~1.07s), P1 projectiles count as threats (friendly fire),
          28px range.)
      d4. Companion world fidelity + lifecycle — RESTAGED s167 by the user
          co-op play-test (F-008/F-009). IN ORDER:
          (1) DONE s168: TILE COLLISION (F-009). RE CORRECTION: the real
          ground clamp is `$00453E` (map base `$FF0A38`, row width
          `$FF06C4`, rows `$FF0A7A`; solid=(tile&$FC00)>=$4000, scans rows
          r0-1..r0) — not the `0045F4`/`004600` candidates; `$004744` is the
          ride pre-check (dy==0 → safe-skip). Cave yield_cont now JSRs the
          guest clamp with a4=companion ctx (dispatcher tail-JMP + clamp both
          preserve a4); host pokes dy=0, refreshes y1=wy+$18 per hook, gates
          jump on the clamp-zeroed vy; the `FF0A5A` fixed-floor clamp is
          REMOVED. Probe `s168-coop-collision.input`: settle wy $E0→$E8 (true
          per-X surface), staircase climb to the row-12 platform (wy $E8→
          $A8, platform walk to X $2E1+), jump apex $B3. Battery +7
          checks/platform; Win 66/62 (4 pre-existing hybrid drift, Next Work
          8) + Linux 52/52 ALL PASS; OFF hash EXACT. Residuals: 53px jump
          cannot reach branch tops (~80px up — guest jump parity not RE'd),
          ledge falls have no bottom-kill, h-table mystery (SESSIONS s168)
          open but moot by design (the cave calls $00453E itself).
          (2) DONE s169: DEDICATED ART (F-008) — replace the self-calibrated
          placeholder (first live guest sprite pattern = a HUD/lives tile, the
          icon look) with the player's own art: the render hook clones the
          player uploader's LIVE SAT entries (RE s169: range 21-28, live
          subset = current pose; dump-diff proof captures-us/s169) into the
          unused slots 76-79 translated by the companion-player world delta
          (translation-invariant screen mapping; word1/word2 verbatim so size
          + flip + pose tiles follow). Tail PNG: two Boogermans; companion
          mirrors P1's animation frame (per-companion-state animation = later
          stage); range proven on the level-1 field only. Damage-feel tuning
          stays deferred by the user until model+animations are re-tested.
          (3) DONE s170: camera leash + resource policy — RE (`captures-us/
          s170/cal-a` dump-diff): screenX = worldX - camX(`$FF0698`) + $74,
          measured from the SAT mirror (player pose tile 21 and companion
          clone tile 76 give the IDENTICAL constant — the s169 clone
          identity); the host clamps the companion's worldX into
          [camX-$74+16, camX-$74+320-16] every frame (+/- `g_ws_margin`
          widescreen widening), X-only (Y stays with the guest: ground
          clamp s168; pit falls keep their no-bottom-kill residual); a
          shared/average camera remains a separate later decision. F-008
          USER-CONFIRMED 2026-12-18; the pose-mirrors-P1 observation is
          F-010 (confirmed intentional s169 design — companion-driven
          animation = later stage). Resources: lives/throws/burps/score
          already GLOBAL (no code change), health per-object (`ctx+$30` =
          `$FF1A3E`); policy documented in PLAY.txt. Battery +5
          checks/platform (`tools/s170-coop-leash.input`, clamps>=8 + viol=0
          over 600 hook frames, all three phases; hook fires ~0.5x/guest
          frame — fc=601 <-> f=7665). Probe bonus: caught the lifecycle
          hazard live — a P1 death mid-sprint (unpoked) => guest arena churn
          wipes the companion ctx (fc=438 chain dump; item (6) after the
          2026-12-19 reorder + F-011 insert).
          (4) DONE s172: COMPANION-DRIVEN ANIMATION (F-010; user decision
          2026-12-19: animation BEFORE lifecycle). RE answer
          (`captures-us/s172/re-probe`): the guest keeps NO animation state
          for the companion — ctx words are position/box/free-timer/
          velocity only and the guest materialises no companion poses at
          all; the player's poses live in SAT entries 21-28 per (state,
          facing), facing = tile families 05xx right / 0Dxx left; every
          pose animates (stand ~5 variants, walk ~12 frames using 5-6
          entries — clipped to the 4-clone cap, 7-8 entries = hit scatter).
          So the host LEARNS P1's renders at the render seam into
          per-(state,facing) LRU rings (8 slots, dedupe by w2,
          camera-corrected translation) and the companion picks
          `(g_frame_count>>3) % rn` from ITS OWN motion state (host-tracked
          vy/dx in the frame hook; air = poked vy with a 24-hook apex
          guard + clamp-zeroed vy0 landing signal; KO respawn resets).
          Empty ring => the s169 live-mirror fallback; rings clear on
          gameplay-mode exit. Probe `s172-coop-anim.input` (PHASE A teaches
          all 8 keys; PHASE B companion jumps while P1 stands; 6x PRESS B
          spaced 12f — the jump gate is a 1-guest-frame pulse and the hook
          fires ~0.4-0.5x/frame): INDEP f=7489 (cmp rise 0531 vs p1 stand
          0D31), SUMMARY keys=8, ART match=1, clean rise->fall->stand arc
          (first-cut apex stand blip fixed by the air timer). Battery +6
          checks/platform (Win 80/76 + Linux 66/66, OFF hash EXACT both).
          Residuals: walk tail clips (5-6 -> 4), rings
          learn only from P1's renders (fresh spawn falls back to the live
          mirror until taught), edge-fall air trigger ~8 hooks late.
          (5) FIX F-011 companion render — DONE s174 (user play-test
          2026-12-19, record-first per user): torn pose-change learn
          captures (ring replayed mixed old/new pose tiles every 8 frames)
          + s172 clip-to-4 pool => stability-gated ring learn + clone pool
          8 unclipped + per-frame [COOP-ART] shatter-catcher; +2
          shatter-catcher checks/platform; Win 78/82 (4 pre-existing
          drift) + Linux 68/68 ALL PASS; probe whole poses == no-ring
          control; user play re-test pending (FEEDBACK F-011). P1-bleed
          symptom = by-design ring learning, documented.
          **REOPENED 2026-12-20:** user re-test still sees missing/
          scattered parts on jump/move/crouch (crouch = press-down dodge
          pose); sprite slightly less fractured than s172 but NOT fixed.
          (5b/5c/5d) **LANDED s177; s178 re-test: F-013 CLOSED user-
          confirmed, F-011/F-012 REOPENED (companion = same-moment live
          mirror of P1)**: F-011 residual = crouch misclassified as
          stand (vy=0, dx=0) letting held-crouch frames into the stand ring
          + 2-tile h=5 tear fragments => LEARN_MIN 2->3 + stand-key-only
          bbox-height continuity gate 0x07 vs last accepted height (probe3
          open-field crouch histogram: stand 0x18, crouch 0x20, sway 0x21,
          tears 0x28). F-012 = per-key learn freeze (240 attempts; s172
          probe teaches below it) so rings become companion-owned data.
          F-013 root cause PROVEN (OBJ-TL probe2): the guest object sweep
          func_004882 (JSR $000796/$0007D6, AFTER the $000782 render seam)
          re-parks clone-slot Y to $0180 every frame => ~50% duty blink;
          fix = $0048D6 unpark hook (restore Y at the park site, A1 =
          $FF0000+slot*8) + $0048DE sweep-tail chain relink; probe7 PNGs
          (verify/frame_000000/1/10) show the companion on-screen, opaque,
          whole, pose-cycling on consecutive frames.
          (5e) **RESEARCH-FIRST (s178, gate) — DONE s179: root cause
          reproduced (probe4 chaotic input; freeze counts REJECTED attempts);
          5e-b answered by RAM ctx diff (no guest pose bytes on object 2);
          REA trial NOT taken (decisive evidence was runtime, not static RE):**
          (a) play-pattern probe (P1 constant activity + discrete P2
          actions): SUMMARY keys + src=learned/live lines + INDEP to
          separate learn-gate rejection from pick-fallback (s178 re-test:
          companion = same-moment live mirror of P1 => ring path dead in
          play); (b) RE the guest object-2 sprite path (object table
          FF0AAA / player ctx FF1A0E): does the guest build+animate SAT
          entries for the companion object with its own pose logic? If yes,
          drive the companion from it and retire the ring (companion-owned
          + P2-driven by construction); (c) add paired acceptance checks to
          the battery (P2 action => pose change; P1 action => companion
          replay unchanged) per HARNESS §3 s178 rule. REA MCP trial scoped
          here: host Ghidra provider loads PE/DOS MZ only (raw .gen load
          unverified); engine-PE decompile + frida/rizin runtime sessions
          are in scope; WSL objdump + rdb remain the approved baseline.
          (5e-fix) **RING FIX DONE s180 (gate):** episode-skip learn gate
          (COOP_ANIM_EPI_SKIP=3 in-range attempts per (state,facing)
          episode; the s174 multiset window retired — it structurally
          cannot learn advancing cycles: 37 walk-R attempts, all-distinct
          multisets, 0 matches) + acceptance-based freeze (counts ACCEPTED
          only, never freezes n<2) + crouch ring key (KEYS 8->10; learn
          tag = P1 DOWN pad bit FF0502&0x02, pick = P2 DOWN grounded+still
          with vy<0x0200 && !air, crouch floor n>=2 — the pose measures 2
          tiles); chaotic-input acceptance checks +8/platform
          (tools/s180-coop-chaos.input: chaotic P1 teaches every state in
          BOTH facings from spawn, then discrete P2 actions facing LEFT).
          Win 86/90 (4 pre-existing drift) + Linux 76/76 ALL PASS, OFF
          hash EXACT both; probe: walk f7187 / rise f7289 + INDEP (0D31 vs
          P1 stand 0531) / fall f7319 / crouch f7445 all src=learned,
          keys=8 indep=64, 568 ART match=1. **RE-TEST 2026-12-21: still
          reproduced (pixel distortion, pattern looks different); s180
          claim RETRACTED at play level; s181 docs-only; replay evidence
          preserved in playable logs; research-first repro next.**
          Residuals in ANCHORS.md.
          (6) Companion lifecycle across level transitions (was (4) before
          the 2026-12-19 reorder, (5) before the F-011 insert) — the
          guest's arena churn (field-entry
          double-wipe pattern f6064/f6241, `$2F4A`) wipes the companion
          ctx on re-init; re-spawn policy needed (s166: single-level runs
          survive to capture end, no unexplained mid-run loss).
      d5. Ship: canonical battery additions (Win+Linux) + ANCHORS entries,
          PLAY.txt, EU parity decision (EU PCs differ by ~`$36`; EU stays out
          of scope until the US companion is proven), public v0.7.0
          (engine-only, co-op default OFF), `make-playable.ps1` refresh.
   e. Online co-op mod — RESEARCHED s160; scope decided by the user:
      **LAN / direct-IP only** (no ICE/libjuice, no lobby or relay server we
      would have to run). The netplay facade is ALREADY vendored and complete
      (`runner/netplay/genesis_netplay*.c` + `genesis_host_lobby.c`: N-seat
      1..6, rollback default or delay-sync, transports lan/hub/relay/ice,
      published-input discipline, 4-byte pad blob with 2 game-defined sync
      bytes, desync fork reporting, `netplay_config_image`/`adopt` mod seal),
      and every `main.c` call site exists behind `#if GENESIS_HAS_RECOMP_NET`.
      Missing: `external/recomp-net/` (excluded from the s159 snapshot; **MIT**
      per THIRD-PARTY-LICENSES ⇒ re-vendoring is license-compatible) and
      recomp-ui's `recomp_target_launcher_netplay()` lobby backend, without
      which `cmake/GenesisRecompNetplay.cmake` FATAL_ERRORs. rbengine +
      `rb_state.c` partitioned digests are already linked (local rewind).
      Stages:
      e1. Vendor `external/recomp-net` in-tree (same treatment as s159:
          NOTICE.md + THIRD-PARTY-LICENSES + vendored README provenance),
          make the lobby requirement OPTIONAL in `GenesisRecompNetplay.cmake`
          (or bind a minimal clean-room host lobby for the already-vendored
          `genesis_host_lobby.c`), build both targets with
          `-DGENESISRECOMP_NETPLAY=ON` on Win + WSL.
      e2. Determinism + loopback proof: two processes on one machine, LAN
          transport, rollback ON — digest-partition equality ledger over N
          ticks (`GENESIS_RB_PROBE`, `genesis_netplay_input_desync`), plus a
          tick-cost measurement. RISK: rollback replays N ticks per frame and
          the engine build is interpreter-only, so it may not hold 60 fps;
          `GENESIS_NET_MODE=delay` (delay-sync) is the fallback.
      e3. Co-op over net: implement `GameSpec.rb_state_save/load` (the adapter
          has none today — host-side co-op state would not survive a rollback
          or rewind), seal the mod set through `netplay_config_image` /
          `netplay_config_adopt` and refuse mismatched peers (a runtime
          `g_rom` patch is invisible to `main.c:3510`'s raw-dump identity
          hash, so the seal is the only guard), keep saves/rewind/turbo/pause
          disabled online (the framework already gates them).
      e4. Ship LAN/direct-IP: launcher CO-OP → HOST / JOIN (IP:port) rows or
          env-only `GENESIS_NET_*` for the first cut, battery coverage on both
          platforms, PLAY.txt (port-forwarding reality documented), release.
   f. GUEST-NATIVE 2P initiative — PLANNED s186 (user decision s185 after
      the fifth marker-vs-play gap retired the host companion-mirror
      route). Duplicate the guest player routine for object 2 in injected
      68K so P2 physics + animation are guest-owned natively (s183
      option (c)). Scale facts (measured, not guessed): guest keeps NO
      pose bytes on object 2 (s172/s179 ctx diff) — pose state must be
      duplicated too; player field logic = interpreter state machine
      0080AE-0092xx with A4=FF1A0E (RAM_MAP); 26 × #FF1A0E immediates AND
      a partial-indirection pointer variable $FF0260 (3 readers) already
      exist; object arena FF1A0E..FF220E stride $58, allocator $002E30,
      create $002CDA; ground clamp $00453E + dispatcher $0031B2 preserve
      a4 (s168); cave $03003C is engine-only zero-fill (32,710 B), in-file
      free space $01E1F0 (7,696 B) is the hybrid route; instruction_hook
      is interp-only. Slices — each ONE session, small, with its own
      acceptance; battery (Win+Linux, OFF hash EXACT) every slice;
      play-level re-test gates every user-visible slice (s132 lesson:
      play truth decides):
      f1. DONE s187: RE inventory + strategy (docs only; the full tables
          live in RAM_MAP s187). Dispatcher head 0080AE-009300: 54 pad
          reads (FF0502 x31 / FF050C x21 / FF050E x2 combo quirk), 25
          per-object flag sites (FF0266 x11, FF0248 x8, FF0240 x4,
          FF0268 x2), 41 continuation-PC immediates -> (72,A4), ZERO ctx
          immediates (A4-relative) + zero camera reads; the cluster spans
          ~0080AE-00D2xx ≈ 20.8KB, fits the 32,710B cave. [RETRACTED s188:
          tail scan shows continuations live at 012396→01240C, span ≥41.8KB
          and unconverged — full contiguous copy impossible; f2 = minimal
          copy, RAM_MAP s188.] Builder pinned
          by OBJ-TL taps: sweep $004882 -> tile writer $0048E0, write
          site $004956, slots 21-28 rewritten EVERY frame, per-tile
          descriptor pattern word @ A0+$18CE = the animation state
          (producer PC = f4 RE); FF06D0 ticker NOT the driver. All
          callees verified object-generic. STRATEGY = Option A: cave copy
          with rewritten immediates (P1 bytes untouched; rewrite map
          machine-verifiable); Option B (in-place generalisation)
          rejected — no ON-path P1-identity anchor coverage.
      f2. Spawn + settle parity: object 2 exists and falls/settles/climbs
          with real guest physics. Acceptance: s168-style collision probe
          markers (settle/staircase/apex) + battery. DONE s188: minimal
          copy [0080AE,00B300) → 0x030200 (delta 0x28152; 264-site table,
          0 residual), stub $034000 (create $002CDA type 5 — the $4970
          cmpi.w #$4 gate skips type<4 handler chains; frame-table ptr
          (4E,A4)=FF1A5C; hit gate 0 — f6; spawn words = cave data
          $034200/$034202, env GENESIS_COOP2_SPAWN_X/Y), coop2 engine
          markers (SETTLE imp==0 x8 / STAIR wy<$C0 / APEX vy sign flip);
          probe PROVEN both spawns (ground $E8/$B4; platform $A8/$74;
          PLAYER 2 drives the copy via the PAD class FF0504/FF050E — a
          host kick cannot accumulate); battery GREEN (Win 98/102 + 4
          known drift, Linux 88/88, OFF hash EXACT; coop2 11/11 both).
          Evidence: RAM_MAP s188 + SESSIONS s188 + ANCHORS coop2 block.
      f3. Locomotion: P2 pad (FF0504/050A/050E) drives object 2
          walk/jump/crouch through the duplicated input path.
          Acceptance: displacement traces per action + INDEP marker +
          battery. DONE s189: combo-quirk swap removed (obj2's combo
          reads its OWN FF050E — F-012 gate; 262 sites), XMOVE/INDEP1/
          INDEP2/CROUCH markers on worldX ctx+0x16 (crouch word
          ctx+0x24, 00865E slide); camera census NO ACTION (FF027A/7C =
          effect staging consumed by 0034E0; camera = FF0698/9A via
          003550; zero writes in the cut); FF0266 producer external
          (hit gate 0 kept for f6); probe deterministic — walk +/-
          ($98->$1EF->$A4), crouch, jump apex $B4, INDEP1 x3 + INDEP2;
          battery GREEN (Win 109/113 + 4 known drift, Linux 99/99, OFF
          hash EXACT; coop2-loco 11/11 both). Evidence: RAM_MAP s189 +
          SESSIONS s189 + ANCHORS f3 block.
      f4. Animation parity: duplicated render builder writes object 2's
          OWN pose into free SAT slots from object 2's own animation
          state. Acceptance: pose-family trace + headless pixel proof of
          whole, P2-independent poses + battery.
      f5. USER PLAY GATE: re-test of the f4 build; F-011/F-012 close only
          on user confirmation (the gate that failed 5x on markers).
          s211 RESULT (2026-12-28, s210 build): locomotion/rendering PASS
          (P2 distinct walk/jump, speed parity, branch jumps, BG clean) but
          actions FAIL => F-015. Gate stays OPEN until F-015 is fixed.
      f6. Interaction carry-over for object 2: damage/invuln (d3 equiv),
          camera leash (d4(3) equiv), transition respawn (the s170
          arena-churn hazard). Transition respawn DONE s209. F-015 actions
          (crouch/burp no-op, throw-once-then-stop) ROOT-CAUSED + FIX LANDED
          s212 (paid DeepSeek RE, verified via harness): the minimal cut
          idle-redirected the action-completion handler 00B37E (only writer of
          the ctx+0x56=-1 done-flag the action loops wait on) => throw stuck in
          its wait loop, crouch/burp idle; a 1-frame burp tap HALTed off the cut
          end. Fix = extend cut B300->B38E + CONT_OVERRIDE sites (crouch stubs
          C0/C1, burp/throw -> in-cut chains) + release-compare 008778 -> C1.
          Probe-proven (crouch/burp/throw complete + obj2 responsive after 3
          throws, ammo/meter drain, no HALT); battery +8 checks/platform.
          s213 USER PLAY RECEIPT: F-015 core VERIFIED FIXED (crouch/burp/throw,
          repeat throw no control loss, mid-air throw, burp/throw kill enemies).
          Camera-follows-P1 ACCEPTED by user ("absolutely correct behavior to
          me") => camera-leash sub-item CLOSED (not wanted). NEW open items:
          F-018 rope-slide FREEZE (game-breaker, TOP PRIORITY); F-016 action
          repertoire (crouch-throw pose, idle sway, strong burp, fart, strong
          fart); F-017 world interaction (hurt / items / jump pad / checkpoint;
          hit gate ctx+2C=0 kept until the damage slice; P2 lives/health/death
          design open). All are the same minimal-cut residual family.
      f7. Retire + ship: retire the host companion ring/render-clone path
          (boogerman_coop.c ring machinery) ONCE f6 parity holds (legacy
          stays live until then so co-op never regresses), battery
          extension, EU decision, playable refresh, version bump.
      Out of scope for v1: hybrid patched-ROM profile (engine-only first,
      d2 precedent); M7e online (unchanged). RISK register: boot/anchor
      sensitivity (OFF must stay byte-identical), level-commit arena wipe
      (s163 120-frame rule), SAT slot budget (P1 uploader 21-28; clone
      pool 76-79 precedent), interp-only hook (engine patches g_rom).
      f4 remainder: size parity completion. s190 shipped the bank-
      accumulator poke (ctx+$3E from P1 => 05xx family in-run) + index-
      parity size mirror + [COOP2-POSE] trace; the mirror garbles when
      obj2's sway tile set differs from P1's (proof2 shot b). Cheap
      stopgap: pattern-keyed size mirror; proper fix: duplicate the tail's
      pose->(pattern,size,wx,wy) production into the cave copy. Carried:
      hit gate 0 (f6); f5 USER PLAY GATE re-test of the f4 build.
      **F-014 (2026-12-25 play-test, s190 build): P2 unresponsive in play,
      P1 animation mirrors to obj2, ~4px junk sprites across the level
      background. DIAGNOSED s191 (exact-session replay repro 7874/7874 on the
      saved exe): (1) P2 dead = the s161 gate forces p[1].device NONE at
      [coop] mode=0 (the mode coop2 requires); recorded pad1=0 all frames;
      FIXED s191 (coop2 install arms P2 device; battery p2dev=3 invariant).
      (2) mirror = f4 host pokes copy P1 live bank+size into obj2 + shared
      frame-table ptr; fix = f4 remainder. (3) junk BG = plane-B nametable
      grid, PROVEN coop2-execution-caused (OFF clean / ON grid / ON+NOPATCH
      clean), mechanism open (f4/f6). Bisect knobs GENESIS_COOP2_NOPATCH /
      _NOPOKE shipped inert. Recorder sidecar drops [cheats]/[coop]/[input] —
      reproduce with the live settings.ini. f5 gate STILL blocked (2/3 open).**
      **s191: F-014 diagnosis + P2-device fix (code + battery invariant);
      symptom 1 USER-CONFIRMED 2026-12-25 ("P2 controls are working").**
      **s192: symptom 3 LOCALIZED to COPY EXECUTION (4-way bisect: OFF clean /
      ON grid / NOPATCH clean / NOPOKE grid / NODISPATCH clean). obj2 spawn +
      builder are innocent; running the copied player coroutine DMAs garbage
      into plane B because its art-upload tail runs with obj2's UNINITIALIZED
      art state (per-pose setup jsr sites outside the cut). SAME root cause as
      the f4 remainder => a proper f4 fix (obj2 guest-native pose/size/upload
      production, or gating the P1 upload path in the copy until obj2 art
      state is initialized) is expected to clear symptom 3 too. Knob
      GENESIS_COOP2_NODISPATCH shipped inert.**
      **s193: f4 RE RECEIPT (docs/RE only, capstone m68k): trigger = copy's 26
      `$4970` calls -> ctx+$48 pose-handler chain ($D358/... self-chaining,
      producers $49B6/$49FC at $D328-$FDxx). `$4B8C` reads the frame table via
      ctx+$4E (obj2 = P1's live FF1A5C => mirror) at index d0; `$4B4C-$4B8A`
      flushes the GLOBAL upload queue ($FF045E/$FF045A/$FF3852) via $4F86/$4FD0
      => garbage DMA into plane B with obj2 uninitialized art state. f4 PLAN
      (s194): obj2 own frame-table ptr + frame index at ctx+$4E, own bank
      ctx+$3E (drop P1 mirror), valid/private upload-queue dest; acceptance BG
      clean + obj2 pose INDEP + battery + f5.**
      **s194: f4 RE ctx-comparison (docs/RE): obj2 ctx+$4E = SAME static ROM
      frame table $00112EC2 as P1 (stub copies the VALUE; s193 "live ptr"
      claim CORRECTED — mirror is from host bank/size mirror + frame index).
      obj2 ctx+$48 handler = cave $32694 (copied chain) vs P1 $A4EA. obj2
      UNINITIALIZED +0x52=0 (P1 $A620) / +0x54=0 => candidate upload-dest
      source, unproven. No speculative fix (research-first).**
      **s195: upload DEST SOURCE PROVEN = ctx+$52 (enqueue $4C80 `move.w
      $52(a4),d3` -> queue $FF045A/$FF3852 -> $4F86/$4FD0 DMA). obj2 +52=0 =>
      DMA to VRAM $0 = plane B = symptom 3. One-time INIT_ART knob (copy P1
      +52/+54) REFUTED as a fix: grid pattern changed but still corrupt (dest
      re-zeroed / more state uninitialized); copying P1's $A620 would clobber
      P1's art bank anyway. Correct fix = PRIVATE obj2 VRAM bank at +52 with
      matching pattern indices + own frame index = full f4 production.
      Knob GENESIS_COOP2_INIT_ART shipped inert.**
      **s196: private-bank experiment (knob GENESIS_COOP2_PRIVBANK, per-frame
      obj2 +3E=bank & +52=(bank+$FF05CE)*32, skip P1 size mirror). bank=1B1:
      f6400 BG CLEAN (mechanism CONFIRMED: one base drives pattern indices +
      upload dest; P1 $131+$400=$531 -> $A620) BUT f7000 BG CORRUPT again =>
      NOT durable (guest re-inits obj2 art/bank later; host per-frame poke at
      $000776 mis-timed/insufficient). Knob kept inert.**
      **s197: durability blocker LOCATED (OBJ-TL): generic object-ctx clear loop
      $002E9C (`clr.w -(a4);dbra`) zeroes +3E/+52 at every spawn/state-reset;
      P1 then gets a real bank from its tail init (outside cut), obj2 never =>
      stays 0 => host poke not durable. Durable fix (s198): (a) guest patch at
      enqueue $4C80 -> cave stub substituting private bank for obj2, or (b) hook
      clear rts $002EA2 to assign obj2 bank right after the clear. Keep P1
      untouched; prove BG-clean whole route + pose INDEP; then battery + f5.**
      **s198: option (a) enqueue-trampoline implemented behind inert knob
      GENESIS_COOP2_ENQFIX (JSR @004C80 -> cave stub @03FBB4; obj2 iff ctx+$48 in
      cave => +3E=$1B1/d3=$B620 private, P1 passthrough). A/B: f6400+f8600 BG
      CLEAN but f10800+f13000 BLACK + FORCE_INTERP HALT garbage PCs => CRASHED
      mid-route; NOT enabled. Cause unproven (cave-slot ownership / trampoline
      bug / private-bank VRAM clobber). Durable fix STILL OPEN (s199): verify
      cave-slot ownership vs ALL engine caves, or option (b) hook $002EA2
      clear-return, or extend copy with guest bank-assign tail.**
      **s199: option (b) clear-return hook (s199-clearhook.asm @03FBB4, knob
      GENESIS_COOP2_CLEARHOOK inert; patch $002EA2 MOVEM+RTS -> JSR). v1 crashed
      (displaced RTS returned to next ROM routine); fixed via ADDQ.L #4,A7 before
      RTS (v2 no HALT). v2 FROZE P1: at clear RETURN a4=cleared BLOCK START not
      ctx base, so the ctx+$48 discriminator misfires on P1 and writes the
      private bank into P1 => frozen (f6400..f13000 identical, score 0). Kept
      inert.**
      **s200: bank ALLOCATOR fully mapped (OBJ-TL P1 +3E/+52 writers $32D2/$322A;
      disasm $3200-$32E0): guest object-generic allocator $3208 = frame-table
      $13AC -> +4E; bsr $3274 (free-slot table $FF02BC, mark used, idx d2);
      +3E=d2+$131; +52=(+3E+$FF05CE)*32. P1 slot0=$131/$A620. CLEAN DURABLE FIX
      (s201): invoke guest $3208 for obj2 when obj2+3E==0 (post-spawn/clear) =>
      allocates NEXT free slot (slot1=$132/$A640) = PRIVATE bank, object-generic,
      no discriminator guessing; replaces ALL host bank/size pokes + mirror.**
      **s201: enqueue-alloc implemented (s201-enqalloc.asm @034140, knob
      GENESIS_COOP2_ENQALLOC inert; patch $004C80; obj2 & +3E==0 -> JSR guest
      $3208). NO HALT + TWO Boogermans render + forest mostly clean, BUT junk
      band top rows + f8600==f13000 score 0 => FROZE. Causes: $32CE +3E=slot+
      $131 => obj2 bank only 1 tile from P1 (not separated; $3244 uses *$58);
      $3208 $13AC/slot-table side-effects freeze P1. Kept inert. ALL guest-side
      attempts failed verification (s198/s199/s201). DECISION POINT (user):
      (a) deeper RE; (b) ship coop2 with known cosmetic limits behind flag;
      (c) defer co-op cosmetics. USER CHOSE (a).**
      **s202 (deeper RE): VRAM map => free private region $0B000-$0B800 (bank
      $1B1/dest $B620). enq-const crash ROOT-CAUSED: isolations (safe slot
      $034140, CMPI.L, NOP +3E, PURE passthrough) ALL still crashed => the
      JSR-at-$004C80 patch mechanism is unreliable in FORCE_INTERP (stale
      pre-decoded block cache), not the stub. $002EA2 clear-return patch is
      mechanically fine => viable hook.**
      **s203: clear-return hook v3 (s203-clearhook.asm @03FBB4, knob CLEARHOOK
      inert; patch $002EA2; recover ctx from block start via (a4+$0A)/(a4+$48);
      obj2 => private bank $1B1/$B620). NO HALT + BG CLEAN (plane-B DMA stopped
      durably => BG mechanism SOLVED) BUT game FREEZES (f8600==f13000 score 0,
      P1 idle). Kept inert. Freeze = separate shared-state issue, unproven.
      DECISION REQUIRED: (b) ship-with-limits; (c) defer; (a-continue) root-cause
      freeze. USER CHOSE A.**
      **s204 (A): freeze localized = P1 MID-LEVEL STALL (worldX $FF1A24 -> $01F5
      ~f1042 then constant; P1 bank assigned normally). Earlier "mode never 10"
      was a tap artifact (mode = byte write $FF0245). Hypothesis: obj2's active
      uploads saturate/disturb the SHARED upload queue $FF045E/$FF3852 => P1
      starved => stall; BG clean.**
      **s205: freeze ROOT-CAUSE CONFIRMED — shared upload-queue head $FF045A
      pinned $FF (FULL) from f78 with CLEARHOOK on; obj2's active uploads
      saturate the queue, P1 starves => mid-level stall. s206: gate obj2 enqueue
      to pose-change only OR private queue (patch enqueue $4C80 + flush $4B4C
      globals for obj2; try BOOT-time patch to avoid the s202 stale-cache
      issue). Acceptance: BG-clean + P1 progresses + no HALT + pose INDEP;
      battery + f5.**
      **s206: freeze ROOT-CAUSE CORRECTED + FIXED. s205 queue-saturation was a
      TAP ARTIFACT ($FF045A is a LONG write-ptr; OBJ-TL splits long writes into
      two word taps, so $FF045A reads the always-$00FF HIGH word; the queue was
      EMPTY at the freeze). s202 stale-block-cache also retracted (the interp
      decodes every instruction live from g_rom, no cache). REAL cause: the
      CLEARHOOK stub's displaced MOVEM.L (A7)+ read the WRONG stack offset — the
      patching JSR pushed its return addr ON TOP of the saved regs, so the
      restore loaded shifted garbage into D0-D7/A0-A3, clobbering A1 => create
      $002D38 read link-template 0 => obj2 arena link $0000 (stride 0, active)
      => P1 contact-scan $0042F6 + allocator $002E30 infinite-loop (the freeze),
      and corrupted returns => garbage-PC HALT. FIX: drop the JSR return addr
      (ADDQ #4,A7) BEFORE the displaced MOVEM (s203-clearhook.asm / clearhook[]).
      PROVEN: create tmpl=$0058 (A1 intact), obj2 SETTLE wy=$E8, INDEP2
      p1=$0083->$0637 (P1 progresses), TWO whole Boogermans render (f6600), no
      install freeze. BG clean at the spawn frame f6400 BUT the junk grid
      RETURNS by f6600 => s203 "BG durably solved" RETRACTED: the private bank
      is not durable (host bank mirror + CLEARHOOK discriminator interaction)
      = f4 durability remainder.
      REMAINING (f6, NOT s206): ~f10500 HALT = obj2 ctx wiped at a level
      transition (s170 arena-churn), descriptor base ctx+$40 garbage => wx
      producer $004C0E writes the queue ptr $FF045C => V-int $004DF0 jsr (a0)
      garbage. CLEARHOOK stays inert until f6 transition lifecycle. NEXT = f6.**
      **s207: CLEARHOOK discriminator hardened to the resume PC (ctx+4, always
      cave) — the +48 handler self-chains to original ROM and missed clears.
      BG-junk NARROWED: not +52==0, not a plane-B DMA, not direct nametable writes
      (traces); leading hypothesis = obj2's hardcoded $B620 bank collides with BG
      PATTERN tiles the guest streams into $0B000-$0B800 while scrolling (s202
      free-map only valid at spawn). Fix = guest-native bank reservation / truly-
      free region (deeper allocation change). f4 BG + f6 transition remain hard
      multi-session problems => DECISION POINT: continue-deep-debug vs
      ship-experimental-with-limits vs pause-coop2. Battery OFF exact both.**
      **s209: f6 transition HALT FIXED (user chose keep-fixing; deep RE delegated to
      paid DeepSeek worker). Cause = mode-commit arena reset $002F38 wipes obj2; the
      stub re-create copies P1's frame-table ptr before P1 sets it (1-frame race) =>
      +4E=0 => runaway pose producer smashes arena => V-int HALT. Fix = defer create
      until P1 art ready + static $00112EC2 fallback + host guard (ctx+4E/ctx+40).
      Verified full 13001 route, no HALT, P1 -> $13A0. f4 BG = reserve a private art
      bank (worker confirmed grid = enqueue dest ctx+52; free-region RE running).**
      **s210: f4 BG-grid FIXED guest-native. Worker corrected the authority: the
      $FF02BC ownership bitmap (not VRAM bytes) governs the object-art pool
      $A620-$BFFF; no BG pattern streamer exists (all pattern art via $003274). Stub
      now reserves a private bank at create (D0=45, JSR $003274; level-1 $172/$AE40,
      P1-bank fallback); host bank/size mirror now opt-in (GENESIS_COOP2_MIRROR).
      Verified BG clean f6400/f7600, +3E=$172/+52=$AE40, no HALT, INDEP2. Co-op is now
      BG-clean + transition-safe => f5 user play gate next.**
      **s211 (2026-12-28): f5 PLAY-TEST RECEIPT (docs only, no code). User confirms
      P2 distinct walk/jump + speed parity + branch jumps + BG clean (f4/independence
      PASS). OPEN => F-015: crouch (P2 DOWN) no-op; burp no-op; throw works once then
      ALL P2 stops (2x). NEXT = f6 interaction RE (F-015), delegate paid DeepSeek:
      map crouch/burp/throw handlers + P2 input->action mapping in the copy; root-cause
      throw-once-then-stop; guest-native fix; battery; f5 re-gate. See FEEDBACK F-015.**
      **s212 (2026-12-28): F-015 ROOT-CAUSED + FIX LANDED (paid DeepSeek RE worker,
      background; main thread verified via disasm + runtime taps before integrating).
      Cause = minimal-cut escape-redirect of the action-completion handler 00B37E
      (ctx+0x56=-1 done-flag) => throw wait-loop stall, crouch/burp idle, burp-tap
      HALT off the cut end. Fix = cut B300->B38E + site CONT_OVERRIDE (crouch stubs
      C0/C1 @034220/034250, burp/throw -> in-cut chains, release-compare 008778->C1);
      262->259 sites; stub scan bound 033452->0334E0. Probe-proven: crouch/burp/throw
      complete + obj2 walks after 3 throws (ammo 0x20->1D, meter 0x20->1E, B37E-copy
      $56=FFFF x6, no HALT, deterministic). Battery +8 coop2-actions checks/platform.
      NEXT = battery receipt + f5 user play re-gate. See SESSIONS s212 / ANCHORS f6.**
      **s213 (2026-12-28): f5 PLAY RECEIPT (docs only, no code). F-015 core
      USER-VERIFIED FIXED (crouch/burp/throw + repeat-throw responsive + mid-air
      throw + enemy damage). Camera-follows-P1 ACCEPTED => leash closed. NEW:
      F-018 rope-slide FREEZE (game-breaker, top priority); F-016 action repertoire
      (crouch-throw/idle/strong-burp/fart/strong-fart); F-017 world interaction
      (hurt/items/jump-pad/checkpoint). NEXT = F-018 freeze RE+fix first, then F-016
      action repertoire, then F-017 interaction (each: paid DeepSeek RE -> harness
      verify -> battery -> f5 play gate). See FEEDBACK F-016/017/018 + SESSIONS s213.**
4. Optional fidelity residuals (s134 1b): exact V-int movem-range model
   (native 0288 title-idle freeze), EU envelope cosim, attract-phase
   cosmetic offsets.
5. Optional: user Deck play-test of boogerman-engine-linux64.tar.gz
   (same verified runner/SDL stack as the s129 Deck-prebuilt path).
6. DEFERRED — F-001 (user s148, fix only after M7 complete): WS-on flicker
   + screen "shake" at the far end of level maps (sewers unfinishable per
   user). Mechanism (boogerman_video.c): at_right / 3-probe `switched`
   vote have no hysteresis; during exit preload the map RAM
   re-decompresses progressively so `switched` flips frame-to-frame and
   margins alternate edge-repeat vs foreign-map synthesis => flicker/
   shake. Candidate fix: latch `switched` until level commit + at_right
   hysteresis. Evidence: captures-us/s148ws (f12600-13000) + dbg3 tails.
   Mid-level/backtrack unaffected (s147 0-mismatch probes).
7. CLOSED s150: housekeeping (s149 finding) — boogerman_video.c's stale
   mode-word-gate comment corrected together with the F-005 pin fix;
   the "read16 byte-lane-swapped" claim also retracted (the bus reads are
   correct big-endian; the seam hazard is m68k_read* scheduler side
   effects — use glue_peek).
8. OPEN (discovered s152; PRE-EXISTING before any s152 edit): hybrid
   census/EU anchors drift — US f100 insns=1193038 chunk_yields=61808 (vs
   anchor 1194159/61816), EU f2024 pc=000079 (vs 005158) — while the SAME
   hybrid with GENESIS_FORCE_INTERP=1 matches the engine census EXACTLY
   (1194153/61816). So runtime/glue/audio are correct and the drift is
   isolated to the emitted-C / m68k-recomp-core codegen path. Present in the
   session-start build before s152; clean-first rebuild + idempotent patch
   re-apply did not cure it. The vendored core (s159) carries the s140
   submem/abs.L work (formerly local checkpoint 030ffdd over public base
   6f705f2); recompiler v0.1.3 skips the 'submem' widescreen site. Do NOT
   retune the anchors; bisect core/recompiler/game.toml separately. The
   engine (public-safe) build and the s152 level select are unaffected.
9. OPEN (s159 observation, harness/fidelity residual): Win real-device
   f13000 raster-phase host-state sensitivity — guest-identical evening runs
   (vendored-clone AND working-tree exes) landed on alternate phase
   EC84E552… (780 dither-band px, y824-959) while the morning canonical
   battery and the dummy-headless path (Win s159dummy + Linux battery) match
   85BE2764… exactly. Capture is synchronous per-scanline, so mid-frame
   palette phase follows host scheduling/load. Do NOT retune the anchor;
   re-run the canonical battery at idle to confirm; candidate hardening:
   battery parity hashes on the dummy headless path and/or deterministic
   raster-job scheduling. Evidence: SESSIONS s159 receipt.
10. DEFERRED battery maintenance (assessed s195-prep 2026-12-26; battery is
    CURRENT, no dead checks; user OK keeping as-is). Two optional trims, NOT
    done yet: (a) retire the legacy-companion suite (s161-s180, 8 runs/platform,
    ~15-18 min/platform) ONLY AFTER guest-native coop2 clears the f5 user play
    gate and legacy [coop] mode=1 is retired — it is still a shipped, passing
    mode today, so trimming now would drop live coverage; (b) reclassify the 4
    always-FAIL hybrid-census drift checks (item 8) as EXPECTED-DRIFT so a green
    battery means "no NEW regression" (a policy/classification change, NOT an
    anchor retune — item 8 anchors stay untouched). Revisit after f5.

## Toolchain notes (this machine)

Full machine facts + PowerShell 5.1 pitfalls: root `QWEN.md` and
`HARNESS.md` §10. Historical notes:

- No compiler existed; VS2022 Build Tools install started via winget
  (system-level, documented framework path; uninstallable via VS Installer).
- Prebuilt recompiler avoids needing MSVC for codegen itself.
- No Python: `.recomp.json` hand-written to the recomp.fyi v1 schema; avoid
  TG2-style Python build steps (icon embedding) in our adapter.
- Steam Deck target = Linux x86_64, glibc ≥ 2.35 floor for releases; develop
  builds can run on newer hosts.

## Validation strategy

Web port = trusted-enough oracle for pixels/input (itself verified 53/53
against the core). Framework cosim (recomp vs its own interpreter) plus
headless frame captures on both sides give repeatable regression checks.
Audio: capture WAV from the runner (`--capture-wav`) and compare against web
port audio dumps qualitatively first, spectrally later.

Since s149 the executable form of this strategy is the canonical battery:
`tools/regression-win.ps1` + `tools/regression-linux.sh`, checked against
`tests/ANCHORS.md` (f100 census, 8 route markers, f13000 byte-identity hash,
EU f2024, WS/cheats/HD receipts). Rules, run modes, env knobs, input-script
format, oracle phase-matching, and the pitfalls checklist: `HARNESS.md`.
User play reports are ground truth for feel/visuals/audio (markers alone
don't prove playability — s132); tracked in `FEEDBACK.md`.

## Licenses

PolyForm Noncommercial 1.0.0 (framework, reference, our code) — explicit in
root `LICENSE` since s159; attribution + component inventory in root
`NOTICE.md`. Framework vendored in-tree s159 (upstream LICENSE files travel
with the code; engine/cores © Matthew Stan, rbengine MIT). ROM/generated
code/artwork: © Interplay, local-only, never redistributed.
