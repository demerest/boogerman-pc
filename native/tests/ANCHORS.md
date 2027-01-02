# Regression anchors — single source of truth

The constants every parity/regression run is checked against. Used by
`native/tools/regression-win.ps1` and `regression-linux.sh`; documented in
`native/docs/HARNESS.md`. **Change an anchor only when a session proves a new
fixed point** (guest-driven, user-visible justification), and record old → new
plus the session number here and in the session log. Never silently retune a
check to make a run pass.

All anchors hold on **Windows AND Linux** (WSL gcc) unless noted, on both the
engine build (`BoogermanEngine`, clean-room interpreter) and the hybrid
recomp builds (`BoogermanRecomp_us/_eu`, bat env) unless noted.

## f100 boot census (US, `--capture-to 99`, GENESIS_CYCLE_STATS=1)

Log line: `[CYC-STATS] frame=100 audio_cycles=0 insns=... chunk_yields=... v0288=... v0286=...`

| Build / env | insns | chunk_yields | v0288 | v0286 | Since |
|---|---|---|---|---|---|
| engine, OFF and WS-on | 1194153 | 61816 | 81 | 11 | s138 (re-verified s139–s148) |
| hybrid US, bat env (lockstep=boot) | 1194159 | 61816 | 81 | 11 | s123 re-baseline (no-assist) |

Widescreen/HD/high-refresh are present-time only: census must be UNCHANGED
with them on.

## US full route (`tools/replay-best.input`, 13001 frames)

Taps: `GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=244,284,1506 GENESIS_RUN_DONE=1`.
All 8 markers must appear at these exact frames (OFF and WS-on):

| Frame | Meaning |
|---|---|
| 1820 | attract demo commit (0244=34) |
| 2353 | Start commit (0244=1) |
| 2829 | lab→field commit; level counter 0258=0 |
| 2859 | commit-tail staging (+30f) |
| 10409 | sewers commit; 0258=1 |
| 10439 | commit-tail staging (+30f) |
| 12707 | return-to-level-1 commit; 0258=2 |
| 12737 | commit-tail staging (+30f) |

End marker: `RUN_DONE frames=13001 state=<digest>` (s110 retimed tail; s123).

## f13000 framebuffer hash (byte-identity baseline)

SHA-256 of `frame_000001.png` from the route run above with **all options OFF**
(capture index 1 = frame 13000):

```
85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C
```

Baseline = pre-s138 v0.2.0 engine output; every session s138–s148 re-verified
byte-identity against it (Win engine + hybrid, Linux engine). This is the
"options off ⇒ untouched guest" guarantee. The hash is the durable baseline —
do NOT compare against old local capture directories (gitignored, not portable).

## EU attract commit (PAL)

`GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=286`, `--capture-to 2024`:
`[OBJ-TL] f=2024 pc=005158 a=FF0286 ...` — exact frame AND PC (s122/s123).
Hybrid EU needs `GENESIS_LOCKSTEP=1` (bat env); engine EU uses its defaults.

## Widescreen-on receipts (s147 true 16:9)

- `[BOOGERMAN-VIDEO] ON (400px canvas, BG margin synthesis ON)`
- BG self-check (`GENESIS_BV_DEBUG=1`, full route): a line containing
  `om=0 cp=0 rp=0 sw=0` with `A=0/320` and `B=0/320` (0 mismatches both planes).
- Census/route/EU anchors above unchanged.

## Cheats (s148 seam; s150/F-005 pin fix; s151/F-006 throw/burp split)

Taps `GENESIS_OBJ_TL_ADDRS=22E,23C,23E,1A3E`. Pins apply per-frame at the
frame-prep seam (`boogerman_cheats_frame` via `renderer_enabled`; no mode
gate — the mode-gated variant and the fixed-004DF0 hook were intermediate
s148 iterations). **s150 correction:** the s148 pins were WORD writes into
BYTE fields (big-endian store zeroed the field byte: lives HUD x0 while the
game-over check `CMPI.W #0,(FF022E)` saw 0x0002; ammo byte 0 ⇒ cannot flick),
and "health" FF023E is the burp meter, not the life counter. **s151 split
(F-006):** the FF023C pin is the THROW/flick (A) ammo — relabelled INFINITE
THROWS (ini key `ammo` kept); the real burp (C) charge meter FF023E is a
separate INFINITE BURPS knob (ini `burps`). Four knobs:
- lives FF022E: BCD **byte** floored at 2 (1-ups kept);
- health: cape hit counter **word FF1A3E** (player ctx+0x30; 2=red, 1=yellow,
  3=flickering extra cape, 0=death/respawn) — floor 1→2, keep 3, skipped while
  fade byte FF024A is FE or word FFFF (death fade reuses the word; FF00 is the
  normal field steady state);
- throws FF023C: **byte** held 0x20 (flick gate >0, dec 00F0AE);
- burps FF023E: **byte** held 0x20 (charge gate >=4 009830/009AB2; holding C
  drains 1/tick 009C5A; FF023F bit7 charge-cadence flag NOT pinned).

Checks:
- ALL OFF ⇒ **zero** tap lines at f0/f1 (the seam would write there; the
  guest's own first writes to these addresses land at f2).
- ON (`[cheats] lives/health/ammo/burps = 1` in settings.ini) full route ⇒
  throw byte pin `a=FF023C v=000020 s=1` AND burp byte pin
  `a=FF023E v=000020 s=1`, each ~13000×, AND `RUN_DONE frames=13001`.
- ON/OFF semantics (`tools/cheats-verify.input`: measurement pokes at field
  spawn + `DUMP_RAM`; bins exe-relative, raw bus-order WRAM; s150/s151):

  | Dump field | ON | OFF |
  |---|---|---|
  | phase1 byte [022E] | 02 (floored from poke 00) | 00 (persisted) |
  | phase1 word [1A3E] | 0002 (floored from poke 0001) | 0001 (persisted) |
  | phase1 byte [023C] | 20 (refilled from poke 00) | 00 (persisted) |
  | phase1 byte [023E] | 20 (refilled from poke 00) | 00 (persisted) |
  | phase2 word [1A3E] | 0003 (kept) | 0003 (kept) |
  | phase2 byte [022E] | 05 (kept) | 05 (kept) |

- Launcher CHEATS screen = 4 rows (LIVES/HEALTH/THROWS/BURPS); the persist
  autotest toggles row0 (lives) AND row3 (burps) and checks both ini keys.
- The old `pc=004DF0` count check is INVALID for the seam: OBJ-TL reports
  the current guest PC, which is only 004DF0 during attract.

## Level select (s152 M7c)

Title injection armed by `GENESIS_LEVEL_SELECT=<mode word hex>` (launcher
LEVEL SELECT row putenv handoff, like GENESIS_BOOT_STATE; never persisted to
settings.ini). s156: the engine replicates the guest password-match success
writes (015EC4-015F24) during BOOT (~f300, main loop up), NOT at the
interactive title: 0244=mode, 022E=2,
0230/0236/0240/0241/0232/0234=0, 0258=0, 0242=0, 0284=(0284&2)|5. The level
then loads through the normal commit chain (005062 -> 00515A config
decompress) by ~f335, skipping boot/title/intro. (s152-s155 waited for the
title window 0244=0034 && 1506=0160, ~f2050 = ~34s; players saw boot+title and
quit before the level loaded — F-007 "always opens title".) Mode words are the game's password table (ROM 005EC4, 10-byte
entries: 4 icon words + mode word) = 25 resume points; the mode word IS the
level identity (006EFE[mode*2] -> 09CBC4[N*4] -> config FF0A50). US only
(EU password table untested; injection gated off for PAL).

s154 (F-007) corrected two defects that made the feature boot to the title:
1. The launcher LEVEL SELECT screen ignored START (only A played), so a player
   confirming with START — the menu and game-title confirm button — never fired
   the handoff. START now confirms too (`A/START PLAY LEVEL` footer).
2. The old +300-frame injection delay let a START press at the title commit
   level 1 (005AAC) first. The injection RE-ASSERTS only the mode word + 0284
   commit bits for a BOUNDED window (~60f) after injection, then stops for good
   (the lives/score zeroing runs once, never per frame).
3. s156: even armed+correct, waiting for the title meant the level only appeared
   ~34s in; players saw boot+title and quit first ("always opens title"). The
   injection now runs during BOOT (~f300) so the level loads by ~f335.
4. s157: s156's stop condition (1506 enters 00D1..00E8) never matched for most
   modes, so the re-assert ran forever and re-forced the commit bits in-level =>
   the level re-committed (reloaded) every ~217f ("keep reloading after title").
   Bounding the re-assert to ~60f (guest consumes the commit by ~+30f) fixes all
   modes. Residual spaced re-commits for 06/07/08/09/0A when IDLE are guest
   death-respawn (lives 2->1), not the injection.

Checks (Win + Linux):
- ON (`GENESIS_LEVEL_SELECT=10`, `tools/level-verify.input`, NO measurement
  pokes): log `[BOOGERMAN-LEVEL] injected mode=10`; dump word [0244]=0010
  and byte [022E]=02. Reaching field mode 0x10 without START proves the
  injection committed (the attract cycle is 34-37, never 0x10).
- Early load (`GENESIS_LEVEL_SELECT=10`, `tools/level-early.input`, dump at
  f1000, NO pokes): word [0244]=0010 — the level is loaded during boot, well
  before the ~f2050 title (s156).
- No reload loop (`GENESIS_LEVEL_SELECT=1B`, OBJ-TL 244, idle to f2500, NO
  pokes): ZERO mode-word writes after f400 — the bounded re-assert leaves the
  guest alone after the first commit (s157; 1B never touches the 1506 load
  countdown, so it exposes an unbounded re-assert).
- START-at-title race (`GENESIS_LEVEL_SELECT=10`, `tools/level-race.input`,
  presses START at f2100, NO pokes): dump word [0244]=0010 — the chosen mode
  loads even though START was pressed at the interactive title (s154).
- OFF (env unset): no `BOOGERMAN-LEVEL` log line at all; the f13000
  byte-identity anchor above remains the off ⇒ untouched-guest guarantee.
- Launcher (Win only): menu idx6 LEVEL SELECT, `a` opens, `a` plays row0 ⇒
  `[BOOGERMAN-LEVEL] armed mode=1B`; `a` opens then `start` confirms row0 ⇒
  same armed line (s154); `start` on the menu opens the highlighted row and a
  second `start` plays row0 ⇒ same armed line (s155: menu START activates the
  row like A, it no longer always plays). Menu is now 9 rows (s161 inserted
  CO-OP at idx7, QUIT moved 7→8); the cheats-persist / SAVES-delete event
  scripts gained one extra `down` (s152 and again s161).

Password loads skip the level intro card, so rows are labelled by
password-table stage index + mode word; human-readable world names are a
follow-up (captures in captures-us/s152cards).

## Co-op P2 liveness (s161 M7d d1 — host-side only, NO guest mod)

> **RETIRED s222.** The legacy host companion (`boogerman_coop.c`, s161–s180
> suite) was REMOVED; coop2 (guest-native) is THE co-op mode, armed by the
> launcher CO-OP toggle (`[coop] mode=1`). The companion checks below are no
> longer in the battery — kept here as historical record only. The P2-device
> master gate (`[coop] mode`) now arms coop2; the live co-op anchors are the
> coop2 f6 sections (s188+) and the s222 menu-wiring check. The s161 "co-op ON
> no-P2-input census/hash unchanged" premise is INVALID for coop2 (a guest mod).

`logical_players = 2` in the engine adapter opens both host pad slots; the
`[coop]` section in settings.ini (`mode = 0` OFF / `1` COMPANION) is the master
gate for the P2 device. `app_config_load` forces P2 device NONE when OFF, and
keyboard+gamepad when COMPANION with no device saved. The guest already polls
port B every VBlank, so co-op OFF and ON-with-no-P2-input are guest-identical.
The hybrid profiles keep `logical_players = 1` (unchanged); EU is out of scope
until the US companion is proven. The companion CHARACTER is a later stage
(d2+); d1 only makes P2 input live (both pads drive the menus).

Parity (Win + Linux, engine):
- ON (`[coop] mode = 1`, no P2 input) at BOOT: f100 census == CENSUS_ENG
  (the companion needs 120 consecutive gameplay frames to spawn, so boot is
  untouched). OFF parity is the existing engine-off checks (which now run
  with `logical_players = 2`, coop default OFF).
- s163 RETIRED the s161 full-route ON hash-identity anchor: with d2 the
  companion is a real guest object in gameplay, so co-op ON in-level is a MOD
  and legitimately diverges from BASE_HASH. Level-transition robustness is
  d3/d4; d2 proves a SINGLE settled level.

s163 M7d d2 companion proof (`tools/coop-companion-stable.input`, `[coop]
mode = 1`, `GENESIS_OBJ_TL_ADDRS=1B84,504`, `--capture-to 6900`): normal
boot→title→START→DOWN→crawl→field, then P1 idles and P2 drives the companion.
- `engine-coop-companion-spawned`: log has `[COOP] companion ctx=` (the guest
  object is created via `$002CDA` into a settled arena; ctx=$FF1B6E on this route).
- `engine-coop-companion-nohalt`: no `HALT` (the s163 stack-leak + arena-churn
  crashes are fixed: cave entry RTSes, install gated on 120 settled frames).
- `engine-coop-companion-moves`: companion world X (`FF1B84` = ctx+$16, written
  by guest integration `pc=00279C`) range over f6200-6899 >= 32 (P2 LEFT walks
  it ~1.5 px/frame; RIGHT is clamp-limited at the spawn bound in d2).
- `engine-coop-companion-done`: `RUN_DONE frames=` present.
- Render: the companion draws via SAT mirror entry 76 (`$FF16CE`), inserted into
  the VDP sprite link chain at the `$000782` seam (after the guest sprite
  builder, before the V-int DMA). Appearance is a self-calibrated placeholder
  (first live guest sprite pattern); dedicated companion art is a later stage.

s168 M7d d4(1) companion tile collision (`tools/s168-coop-collision.input`,
`[coop] mode = 1`, `GENESIS_OBJ_TL_ADDRS=1B84,1B86`, `--capture-to 8300`):
the cave's yield_cont JSRs the guest ground clamp `$00453E` (dispatcher runs
it with a4 = companion ctx); the host pokes dy=0 ($4744 safe-skip path),
refreshes y1=wy+$18 each hook, and gates the jump on the clamp-zeroed vy.
Input phases: settle, walk+jump+walk on flat ground, then walk right onto
the slope staircase (map cols 36-43, solid rows 15->12) and across the
row-12 platform (cols 44-65, X $2C0-$41F); HP pokes bracket the enemy band.
s170 update: PHASE 3 walks P1 right IN SYNC (the s170 leash clamps a P2-only
walk at the spawn window's right edge — rest-a8 measured 0 with P1 idle
post-s170); the wy anchors are terrain-based and unchanged.
Field-phase wy taps (FF1B86, f6400-8399 only):
- `engine-coop-collision-spawned`: `[COOP] companion ctx=` present.
- `engine-coop-collision-settles`: wy == $00E8 (ground row 16 surface $100 -
  feet offset $18) >= 8 samples. d2's invisible floor was $E0 (feet $F8,
  8px high); the standing churn $E8/$E9 is the guest-native 1px sink+restore.
- `engine-coop-collision-jumps`: wy min < $E0 (measured apex $B3 = 53px rise
  with vy0 -$500, gravity +$40 per 2-frame hook, fall cap $600).
- `engine-coop-collision-climbs`: wy == $00A8 (row-12 platform surface $C0 -
  $18) >= 8 samples — the staircase climb ramps $E8->$A8 starting at col 36
  (X $240, the CD9B row-15 step; measured f7571+) and the companion walks
  the platform to X $2E1+ (wx taps).
- `engine-coop-collision-nofall`: wy max <= $F0 (a fall-through companion
  exceeds it within frames; the probe's field max was $ED).
- `engine-coop-collision-nohalt` / `-done`: no `HALT st=`; `RUN_DONE frames=`.
Supersedes the d2 note "RIGHT is clamp-limited at the spawn bound" (the floor
is now the per-X guest clamp, not the config spawn Y; RIGHT walks freely).
Residuals: the 53px jump cannot reach the row-10/11 branch tops (~80px up —
guest-player jump parity is not RE'd; branch landings need a stronger jump
decision), and walking off a ledge now falls (real physics) with no
bottom-kill handling yet.

s169 M7d d4(2) companion dedicated art (`tools/s169-coop-art.input`,
`[coop] mode = 1`, `GENESIS_COOP_ART_CHECK=1`, `--capture-to 6900`):
the render hook clones the PLAYER's own live SAT entries into the unused
slots 76-79 instead of borrowing the first live entry (s163 placeholder = a
HUD/lives tile, the F-008 icon). RE (`captures-us/s169` dump-diff,
`sat-idle/jump/walk.bin`): the player uploader writes SAT entries 21-28; the
LIVE subset is the current pose (stand/walk/jump on the probe = 21-24, patterns
0531-0555; 25-28 parked pose reserves at Y=$0180); the walk dump shifts 21-24
together with the camera (+51) = the screen-anchored player cluster. Clone
translation = companion-player WORLD delta (screen = world - cam + bias is
translation-invariant), so no per-sprite offsets; word1/word2 copied verbatim
(size + flip + pose tiles follow).
- `engine-coop-art-clones`: `[COOP-ART] n=[2-9] match=1` (one-shot read-back
  self-check: >= 2 live tiles cloned and the pokes landed in the mirror).
- `engine-coop-art-nohalt` / `-done`: no `HALT st=`; `RUN_DONE frames=`.
Visual proof: the s169 tail PNG (`captures-us/s169/frame_000001.png`) shows
two Boogermans side by side (companion mirrors P1's current animation frame).
Residuals: the 21-28 range is proven on the level-1 field only (single-level
d-stage scope); the companion mirrors P1's frame rather than driving its own
animation state (per-state animation is a later stage); damage-feel tuning
stays deferred by the user until model+animations are re-tested.

s170 M7d d4(3) companion camera-window leash (`tools/s170-coop-leash.input`,
`[coop] mode = 1`, `GENESIS_COOP_LEASH_CHECK=1`, `--capture-to 7800`):
the single camera (`$FF0698`, clamps `0017A0`/`00175E`) keeps following P1
and the s165 cull-pin keeps a lagging companion ALIVE off-view — without a
leash it walks off-screen and stays invisible. RE (`captures-us/s170/cal-a`
dump-diff): screenX = worldX - camX + G, G = $74 — the player pose tile (SAT
21) and the companion clone tile (SAT 76) give the IDENTICAL constant (the
s169 clone identity), so the companion's rendered position is exactly
worldX - camX + G and the clamp is exact. The leash clamps the companion's
worldX into [camX-$74+16, camX-$74+320-16] every frame (widescreen widens
symmetrically by g_ws_margin). Input phases: P1 sprints right 240f (lag =>
clamped at the left window edge; the camera moves ~3px/f against the clamp),
P2 walks right to catch up, P1 walks left (right-edge tracking). HP pokes
every 60f keep P1 alive (a P1 death => guest arena churn wipes the companion
ctx = the d4(4) hazard, observed at fc=438 unpoked) and the companion out of
KO (a respawn beside P1 confounds the window).
- `engine-coop-leash-spawned`: `[COOP] companion ctx=` present.
- `engine-coop-leash-fired`: last `[COOP-LEASH]` summary clamps >= 8
  (measured 96 over 600 hook frames; the hook fires ~0.5x per guest frame —
  fc=601 <-> f=7665 — the summary's f= field records the mapping).
- `engine-coop-leash-clean`: viol == 0 for the whole run (the +-8px
  tolerance absorbs the structural ~3px camera scroll phase: the hook reads
  camX BEFORE the guest scroll, so the clamped companion trails the window
  by one scroll step; measured viol=0 over 600 frames, all three phases).
- `engine-coop-leash-nohalt` / `-done`: no `HALT st=`; `RUN_DONE frames=`.
Residuals: X-only leash (Y stays with the guest: ground clamp s168; pit
falls have no bottom-kill); hard window clamp = the companion is dragged at
the window edge when P1 runs (chosen semantics; a shared/average camera is a
separate later decision); the level-1 field range only (d-stage scope).

s172 M7d d4(4) companion-driven animation (`tools/s172-coop-anim.input`,
`[coop] mode = 1`, `GENESIS_COOP_ART_CHECK=1`, `--capture-to 7600`):
RE (`captures-us/s172/re-probe`): the guest keeps NO animation state for the
companion — the ctx words are position/box/free-timer/velocity only, and the
poses are materialised by the guest into the PLAYER's SAT entries per
(state, facing): 05xx family = right, 0Dxx = left (tile families, not a flip
bit); every pose animates (stand ~5 variants, walk ~12 frames, rise/fall
air); walk frames use 5-6 entries (the clone cap is 4 — clipped, residual);
7-8-entry frames = hit scatter. So the host LEARNS the renders at the render
seam: snapshots tagged by P1's state (vy != 0 => rise/fall, worldX delta =>
walk, else stand; facing = delta sign / last) go into per-(state,facing) LRU
rings (8 slots, dedupe by w2) and the companion picks `(g_frame_count>>3) %
rn` from ITS OWN motion state; camera-corrected translation
cx = s.x + (wx - s.capWx) - (camX_now - s.capCamX). Empty ring => the s169
live-mirror fallback. Air state from the poked velocity: ground residuals
<= $0100, jump $-0500 / fall >= $0200; the jump arc is deterministic (apex
~12-17 hooks, landing ~30-34), so the first 24 hooks are apex-protected
(rise while vy<0, then fall — the guest flips rise->fall at the apex with no
blip) and only after hook 24 does a clamp-zeroed vy0 ($0000 = ground
contact) clear air; KO respawn resets the state. (First-cut apex stand blip
fixed by this timer; measured arc rise f7489 -> fall f7529 -> stand f7577.)
- `engine-coop-anim-spawned`: `[COOP] companion ctx=` present.
- `engine-coop-anim-indep`: `[COOP-ANIM] INDEP ` present — a companion
  airborne snapshot whose w2 set differs from P1's current one rendered while
  P1 stood (measured f=7489: cmp-st=rise cmp-w2=0531 vs p1-st=stand
  p1-w2=0D31). The jump gate `vy0==0 && rising edge` is a 1-guest-frame
  pulse and the frame hook fires ~0.4-0.5x/frame => the probe presses B 6x
  spaced 12f to make the hit near-certain.
- `engine-coop-anim-keys`: last `[COOP-ANIM] SUMMARY` keys >= 5 (measured 8 =
  all state x facing combinations).
- `engine-coop-anim-art`: `[COOP-ART] n=[2-9] match=1` (s169 read-back on
  the ring-sourced clone).
- `engine-coop-anim-nohalt` / `-done`: no `HALT st=`; `RUN_DONE frames=`.
Residuals: walk frames use 5-6 entries but COOP_CLONE_MAX is 4 — the walk
pose tail clips; rings learn only from P1's renders (P1 must perform each
(state,facing) at least once before the companion can use it — fresh spawn
falls back to the live mirror until taught); edge-fall (walk-off) air
trigger ~8 hooks late; level-1 field range only (d-stage scope).

s180 M7d d4 chaotic-input ring acceptance (`tools/s180-coop-chaos.input`,
`[coop] mode = 1`, `GENESIS_COOP_ART_CHECK=1`, `--capture-to 7600`):
s179 root cause, measured: the s177 freeze budget counted REJECTED learn
attempts, and the s174 multiset-equality stability gate structurally cannot
learn a cycle whose art advances between the render hook's ~2-frame samples
(the chaos probe recorded 37 walk-R attempts with all-distinct w2 multisets,
0 window matches; the s172/s174 clean-hold probes learned walk only by
sampling-phase aliasing, which chaos breaks) => walk/rise/fall/crouch froze
EMPTY => permanent live-mirror (the s178 play-pattern observation). Fixes:
EPISODE-SKIP learn gate — skip the first `COOP_ANIM_EPI_SKIP=3` in-range
attempts of each (state,face) episode (the host classification flips exactly
where the builder's torn mid-update frames sit; builder lag ~1 guest frame,
s174; filtered attempts do not advance the episode), learn the rest of the
cycle whole; freeze counts ACCEPTED snapshots only and never freezes a ring
with n<2; CROUCH state 4 (10 keys = 5 states x 2 faces) — learn tag = P1's
DOWN pad bit ($FF0502 & 0x02) while grounded+still (idle sway h=0x21 vs
crouch h=0x20 are 1px apart, height cannot separate them), pick = P2 DOWN
while grounded+still (`vy < $0200 && !air` — a strict `vy0==0` test flapped
because the ground clamp does not zero the gravity poke every hook); the
crouch pose is **2 tiles** (measured) => per-state floor 2 (crouch only;
stand/walk/rise/fall keep 3), geo-gated + episode-skipped so tears stay out.
Probe: chaotic P1 from spawn (face flips + direction changes + jumps +
crouch-dodges; every state taught in BOTH facings — the rings are
per-(state,facing) and the guest poses are tile families 05xx/0Dxx; HP pokes
keep both actors alive), then discrete P2 actions facing LEFT — the facing
the chaos taught (chaos jumps that would teach rise-R were hit-contaminated
n=7-8, correctly rejected by the s174 LEARN_MAX=6 scatter filter). Measured
(Win): walk pick `st=walk face=-1 src=learned n=4` f7187, rise/fall learned
picks f7289/f7319, INDEP f7289 (cmp rise 0D31 vs p1 stand 0531), crouch pick
`st=crouch face=-1 src=learned n=2` f7445, SUMMARY keys=8 indep=64, 568 ART
lines all match=1, zero match=0, RUN_DONE clean.
- `engine-coop-chaos-spawned`: `[COOP] companion ctx=` present.
- `engine-coop-chaos-walk`: `[COOP-ANIM] st=walk face=-1 src=learned` —
  the companion's own walk renders a learned ring under a chaotic P1
  pattern (the s178 failure mode: walk was live-mirror).
- `engine-coop-chaos-crouch`: `[COOP-ANIM] st=crouch face=-1 src=learned` —
  the crouch key learns (n=2 pose) and the P2 crouch picks it.
- `engine-coop-chaos-indep`: `[COOP-ANIM] INDEP ` present (learned airborne
  pose != P1's current stand — F-012 independence marker).
- `engine-coop-chaos-keys`: last SUMMARY keys >= 5 (measured 8).
- `engine-coop-chaos-art-no-miss`: no `match=0` (shatter catcher, s174).
- `engine-coop-chaos-nohalt` / `-done`: no `HALT st=`; `RUN_DONE frames=`.
Residuals: untaught facings stay live-mirror (per-(state,facing) rings are
inherent to the learn-from-P1-renders architecture — the guest keeps no
companion pose state, s172/s179 ctx diff); hurt/knockback frames that pass
the n+geo filters can enter a ring (the old multiset gate accepted knockback
repeats too); freeze latency = 240 accepted snapshots per key (before the
freeze, P1's recent renders can still update the ring — the documented
F-012 residual, now bounded); level-1 field range only (d-stage scope).
RETRACTED 2026-12-21 (s181): play re-test of the s180 build still shows
F-011/F-012 (pixel distortion; pattern looks different from earlier re-
tests) — the constants/checks above remain valid battery facts, but the
s180 fix claim does NOT hold at play level (markers passed while play
refuted; third s132/s178-gap recurrence). The residuals above (ungated
hurt/knockback frames, mid-episode tears, 2-tile crouch floor) are the
prime suspects for the next research session; the user's replay is
preserved at playable/boogerman-engine-win64/logs/Boogerman-feedback.replay*.

## Co-op guest-native object 2 (s188 f2 — coop2)

Slice f2 of the guest-native 2P initiative: the player coroutine cut
[0080AE,00B300) is copied to the cave at $030200 (delta $28152) with the
264-site generated rewrite table (`boogerman_coop2_sites.h`); a stub at
$034000 spawns obj2 via the guest create $002CDA — **type 5** (the $4970
animation-handler gate `cmpi.w #$4,(2,A4)` skips type <4: type 2 gets an
impulse with no handler lift), resume = the copy entry, frame-table pointer
(4E,A4) = FF1A5C ($4B8C, called by the $AA9A handler, reads (4E,a4); create
leaves 0 => garbage fetches), cull-pin bit6, hit gate (2C,A4)=0 (design said
1 — the FF0266 producer's object-generality is unverified; hittability
returns with f6), health 5 — so the guest dispatcher $0031B2 runs the COPY
against obj2's own ctx: real guest physics, no host emulation. Gate:
`GENESIS_COOP2` env (inert default; OFF = zero writes — the f13000
byte-identity anchor above is the OFF parity proof) + US + legacy coop OFF
(the both-on chain at the shared $000776 site is f5). Spawn X/Y come from
cave data words $034200/$034202 (engine-poked at install; default = P1
config FF0A58+$18 / FF0A5A-$20; env `GENESIS_COOP2_SPAWN_X/Y` hex override).

Physics model (s188 RE, $26D4/$2752): ctx+$38 = Y IMPULSE (consumed by
$26D4: clamped ±ctx+$3C, sign-flipped by ctx+8 bit12, added to velocity);
ctx+$34 = Y VELOCITY (8.8; the $2752 sweep folds the integer part into wy
ctx+$18 and zeroes the impulse). Settle = impulse==0 for 8 frames. A
host-side vy/impulse kick CANNOT accumulate: the jump state $00902A's
per-iteration `subi #$900,(38,A4)` cancels $26D4's FF0A52 gravity add
exactly — the apex marker is driven by REAL guest input (the PAD class
points the copy's pad reads at the P2 words FF0504 held / FF050E change, so
the probe's PLAYER 2 window walks + jumps obj2 through the guest's own
state machine).

Probe `tools/s188-coop2-probe.input` (`GENESIS_COOP2=1`, `GENESIS_RUN_DONE=1`,
`--capture-to 8300`; both runs, same script):
- ground (default spawn X=0098/Y=00C0):
  - `coop2-ground-spawned`: `[COOP2] obj2 ctx=` (ctx=$FF1B6E resume=$0312BA).
  - `coop2-ground-settle`: `[COOP2-SETTLE] wy=00E8` (flat row 16, surface
    $100 − feet $18 — the s168 rest row).
  - `coop2-ground-apex`: `[COOP2-APEX] wy=00B4` (52px rise, guest jump).
- platform (`GENESIS_COOP2_SPAWN_X=300 GENESIS_COOP2_SPAWN_Y=90`):
  - `coop2-platform-settle` + `coop2-platform-stair`: `[COOP2-SETTLE] wy=00A8`
    and `[COOP2-STAIR] wy=00A8` (row-12 platform surface $C0 − $18; stair =
    settle above $C0).
  - `coop2-platform-apex`: `[COOP2-APEX] wy=0074`.
- Both runs: `*-nohalt` (no `HALT st=`) and `*-done` (`RUN_DONE frames=`).

P2 edge proof (`tools/coop-p2.input`, `[coop] mode = 1`,
`GENESIS_OBJ_TL=1 GENESIS_OBJ_TL_ADDRS=504,50A,50E`, `--capture-to 3100`):
P2-only presses RIGHT@400, B@2200, C@2400, DOWN@2600, UP@2800 (GPAD bits
08/10/20/02/01). OBJ-TL values are 6 hex digits (`v=000008`). Taps show:
- `FF0504` (P2 held, ReadJoypads `pc=006DB0`) = each pressed mask (5/5);
- `FF050A` (P2 prev, `pc=0058DE`) tracks the held value;
- `FF050E` (P2 change, `pc=0058E8`) = rising-edge pulses (>=5), one per press.

`FF050E`/`FF050C` are `(prev^held)&held` = the PRESS edge only (s161 correction
of the s160 "XOR, pulse on press AND release" note — see RAM_MAP). P1's `FF0502`
is NOT a clean idle indicator on this route: the attract demo drives P1 from
~f1820, so the proof taps P2's block only.

s182 F-011/F-012 torn-snapshot fix — coherence-gate constants + acceptance:
- Caps are MEASURED, not guessed (trace.log + chaos.log [COOP-LEARN]
  histograms): torn sets xspan 48-64 / stand yspan 44-56 vs clean max
  x40 stand / x44 walk / y64 rise / y5 crouch. Gate: XCAP 44 all states,
  YCAP {stand 42, walk 40, rise 72, fall 72, crouch 12} + tile-family
  uniformity (05=R / 0D=L, equal to the key's facing). Never retune silently.
- `engine-coop-chaos-no-tear` (both batteries): zero `[COOP-TEAR]` lines -
  the pick-time catcher; a tear reaching a pick IS the user-visible symptom.
- Facing key = the snapshot set's own tile-family majority; s_p1_face is
  deleted (stale-face source: fam=0D stored under face=+1, x1706 measured).
- s182 battery: Win 91 checks 87 PASS + 4 pre-existing hybrid drift; Linux
  77/77 ALL PASS; chaos keys=8; OFF f13000 hash 85BE2764...3227978C EXACT
  both. Pixel proof: chaos-probe captures f6500-7500 (cap-smoke3/) show the
  companion whole/coherent; TEAR=0; rings stay full (14750 learned vs 7
  live picks in the RE_TRACE smoke).
- Capture-window facts: gameplay starts ~f6465 (attract loop); --capture-to
  ends the run only with --capture-out; RE_TRACE I/O starves turbo.
RETRACTED 2026-12-22 (s183): play re-test of the s182 build still shows
F-011/F-012 ("same behavior; no distinct animations for P2, P1 animations
still mirror on P2") - fourth marker-vs-play gap. The constants/checks above
remain valid battery facts (the coherence gate does stop torn picks), but
the s182 fix claim does NOT hold at play level: the companion's pose content
(P1-derived ring), global cycle clock and empty-ring live-mirror make it a
phase-locked clone of P1 regardless of gate quality. Rework options (host-
owned animation identity vs guest-native 2P) in ROADMAP Next Work; user
decision pending.

s184 host-owned companion animation clock (user-chosen rework):
- Pick index = ((s_cmp_anim_tick>>3) + ckey*3) % rn; s_cmp_anim_tick resets
  on every companion cstate change (companion-owned, NOT g_frame_count).
  The old global (g_frame_count>>3)%rn cycle was phase-locked to the
  guest's art cadence = the "mirrors P1" perception (s183).
- [COOP-PICK] trace carries own=%u (own tick at pick). Smoke facts: own
  resets at walk entry (chaos probe f7187 own=0, slot=6=(0+2*3)%8) and at
  the crouch entry while P1 still walks (bothwalk probe f7067 own=0);
  TEAR=0 both probes.
- s184 battery: Win 91 checks 87 PASS + 4 pre-existing hybrid drift; Linux
  77/77; no-tear PASS both; keys=8; OFF f13000 EXACT both.
- Both-walk pixel note: same-key-same-spawn probes OVERLAP the two actors
  (identical velocity) - cadence desync is user-visible in real play only;
  do not read overlap as a regression.

Launcher (Win only): menu idx7 CO-OP toggles OFF/COMPANION (A/START/LEFT/RIGHT);
QUIT is idx8. COMPANION persists `[coop] mode = 1` + `[input.p2] device = 3`;
OFF persists `mode = 0` + `device = 0`. CONTROLS row0 PLAYER (LEFT/RIGHT)
switches the P1/P2 page; a P2 key rebind persists to `[input.p2]` (checked via
the section body, never P1's identical keys).

## Co-op guest-native object 2 f3 (s189 — locomotion)

Slice f3: the P2 pad drives obj2's walk/crouch/jump through the duplicated
input path. Generator fix: the s188 symmetric pad swap (`FF050E->FF050C`) at
the combo-test sites 008156/00831E made obj2's combo read P1's change mask
(input bleed); removed — obj2 reads its OWN FF050E, mirroring the guest
quirk (F-012 gate holds: P1 presses cannot enter obj2's combo state).
Sites header regenerated: **262 sites** (was 264); FF050e at 008156/00831e
logged KEEP shared-abs.

RE facts (s189, s70 decimal ea): worldX = ctx+0x16 ((22,A4) — the effect-
spawn staging reads it next to (24,A4)=worldY), velX = ctx+0x36, impulse =
ctx+0x38, crouch-slide word = ctx+0x24 (00865E `ADDI #0018`). P1 worldX =
0xFF1A24 (FF1A0E+0x16). FF027A/7C are effect-spawn staging words consumed
atomically by 0034E0 (a create wrapper, JSR 002CDA) — NOT camera words
(camera = FF0698/FF069A via helper 003550; the cut has zero camera writes,
no privatization needed). FF0266 (hit flag) producer is external (only a
clear at 00A040 hurt path) — obj2's FF0270 stays inert, hit gate 0
maintained for f6.

Markers (host, cap `COOP2_EMIT_MAX` 64): XMOVE episode on worldX
(|x-base|>=3 starts; 12 samples with <2 change end; dir/from/to/p1x),
INDEP1 (XMOVE while P1 worldX frozen), INDEP2 (P1 episode while obj2
frozen; once), CROUCH (+0x18 delta on ctx+0x24). Probe
`tools/s189-coop2-loco.input` (`GENESIS_COOP2=1`, deterministic — two
identical runs, logs captures-us/s189p1/p2.log):
- `coop2-loco-settle`: `[COOP2-SETTLE] wy=00E8`; walk right:
  `[COOP2-XMOVE] dir=+1 from=0098` (to=01EF); walk left: `dir=-1`
  (to=00A4); `coop2-loco-crouch`: `[COOP2-CROUCH]`; `coop2-loco-apex`:
  `[COOP2-APEX] wy=00B4` (guest jump, f2 anchor).
- `coop2-loco-xmove-count`: exactly 3 XMOVE lines (the 3rd is the jump
  arc + residual walk while RIGHT is held; P1's phase adds none);
  `coop2-loco-indep1`: 3 INDEP1 lines, unique p1x = 1; `coop2-loco-indep2`:
  `[COOP2-INDEP2] p1=0083->01D7 objx=0321` present.
- Win/Linux battery mirrors: 12 checks each; OFF-hash contract unchanged.

## Co-op guest-native object 2 f4 (s190 — animation parity, partial)

Bank-accumulator poke: the pattern producers (`$49CC` P1-tail variant,
`$4BD4` generic writer — OBJ-TL tap PC `$004BE4`) compute
`stack + ctx+$3E | ctx+$46 + $FF05CE`; P1 carries 0x0131, the copy started
0x0000 (04xx background family, tap FF18EC=0400). `boogerman_coop2_frame`
pokes obj2's ctx+$3E from P1's live word (COOP2_ARENA+$3E) and mirrors P1's
size words @$196E (byte @$196F read by tile writer `$00495C`; the 94 `$49FC`
call sites sit outside the cut). Probe `tools/s190-anim-seq.input` (engine
exe, `GENESIS_COOP2=1`, `--capture-out` REQUIRED for max_frames to bind,
capture-to 7000); `[COOP2-POSE]` = obj2 visible-tile pattern trace:
- `coop2-anim-spawned`: `[COOP2] obj2 ctx=` (ctx=$FF1B6E).
- `coop2-anim-family`: a POSE line containing ` 0531` (character family;
  the spawn-frame line before the poke is `0400 0410 0418` — expected).
- `coop2-anim-progress`: >= 4 POSE lines (sway episodes).
- `coop2-anim-no-left-family`: no POSE line with ` 0Dxx` (obj2 facing
  right; P1's 0Dxx phases must NOT bleed into obj2).
- Pixel proof (not in battery): `tools/s190-pose-proof2.input` shots
  a-idle/c-p1walk show two whole sprites; shot b-walkstop garbles by the
  index-parity size-mirror limit (obj2 sway set != P1 set) — f4 remainder.
- Win/Linux battery mirrors: 6 checks each; OFF-hash contract unchanged.

## Co-op guest-native object 2 f6 (s212 — actions: crouch/burp/throw)

F-015 root cause: the minimal cut [0080AE,00B300) idle-redirected every
continuation/branch targeting >= B300, including the action-completion handler
00B37E (`move.w #$ffff,$56(a4); jsr $49aa; bra self`) — the ONLY writer of the
ctx+0x56=-1 (and ctx+0x4c=-1 via $49AA) that the throw/crouch/burp state loops
wait on. Throw: 00B09A `bra B37E` was BRANCH_IDLE => obj2 stuck in the 009F7A
`tst $56; bpl` wait loop after one use. Crouch: pose handlers B9EE/B848/BA04/
B85E + stand-up BA12 above cut => idle pose; release-compare 008778 `cmpi.l
#BA12,$48; bge` always taken (idle handler 0x0325E4 > BA12) so DOWN-release never
stood up. Burp: held-C 0098E4 `#B38E` above cut => idle; a 1-frame tap ran the
B2A6 spawn then fell off the cut end B300 -> PC 0x033452 op FFFF => HALT.

Fix (guest-native; P1 bytes untouched; OFF installs nothing):
- Cut extended to [0080AE,00B38E) (copy 13024 B; COOP2_COPY_END 0x0334E0). The
  B300-B38E tail = shared completion handler + burp sound/spawn staging. The 4
  escape branches (00B09A/00B120/00A572 -> B37E, 00B2BE -> B30C) are now in-cut
  (contiguous copy keeps their original displacement).
- Site table CONT_OVERRIDE (tools/s188-gen-sites.mjs): burp held-C 0098E4 ->
  B264 copy 0x0333B6; crouch 008664/008682/008612/008630 -> C0 stub 0x034220,
  008796 + NEW release-compare 008778 -> C1 stub 0x034250; from-crouch 0099CA ->
  B264, 009F9C -> ACBE 0x032E10, 009FAE -> AC86 0x032DD8. 262 -> 259 sites.
- Crouch stubs (tools/s212-crouch-stubs.asm): C0 = frames $32/$33 -> in-cut A96A
  hold (0x032ABC); C1 = frame $32 -> in-cut B37E completion (0x0334D0).

Probe `tools/s212-coop2-actions.input` (GENESIS_COOP2=1, OBJ-TL 23C,23E,
capture-to 8600 --capture-every 8600; P1 idle): crouch / burp x2 / throw x3 /
walk. Deterministic (RUN_DONE state 5613a0974c3072e3):
- `coop2-actions-spawned`: `[COOP2] obj2 ctx=` (ctx=$FF1B6E).
- `coop2-actions-crouch`: `[COOP2-CROUCH]` (ctx+0x24 slide).
- `coop2-actions-throw-pose`: a POSE line `res=0320B0` (throw state animates).
- `coop2-actions-throw-responsive`: `[COOP2-XMOVE] dir=+1 from=0098` — obj2 WALKS
  after the 3 throws (the F-015(c) regression gate; pre-fix it froze after one).
- `coop2-actions-ammo-3throws`: OBJ-TL `a=FF023C v=00001D` (ammo 0x20->1F->1E->1D;
  projectile routine 00F0AC; 3 throws).
- `coop2-actions-burp-drain`: OBJ-TL `pc=00F2C6 a=FF023E` (burp meter drains via
  the type-0x0A routine; 0x20->1F->1E for 2 burps).
- `coop2-actions-nohalt`: no `HALT st=` (pre-fix 1-frame burp tap HALT at 033452).
- `coop2-actions-done`: `RUN_DONE frames=`.
Completion evidence (OBJ-TL FF1BC4): pc=0334D0 (B37E copy) writes v=00FFFF x6
(crouch stand-up + 2 burps + 3 throws). Crouch/burp pose VISUALS are judged by the
f5 user play gate (s132: markers alone don't prove feel). Win/Linux battery
mirrors: 8 checks each; OFF-hash contract unchanged.

## Co-op guest-native object 2 f6 (s214 — F-018 rope-slide freeze)

Root cause: the rope-exit branches `009BFC`/`009EA4 bne.w $80A8` target BELOW the cut
start; the s188 below-cut BRANCH_SHIFT 16-bit displacement cannot span copy->original
(~$28000 > ±$8000) and wrapped to `$0380A8` (op $FF00) => interpreter HALT at the rope
tip (~f5933), both players frozen. Fix: cave trampoline `$034260` = `jsr $3a14` (yield)
+ `jmp $030200` (obj2 head); generator rule (d) below-cut redirects to it (guard
T==$80A8). Site disps: `009BFC`=$2510, `009EA4`=$2268 (both land $034260). Trampoline
bytes `4eb900003a144ef900030200` (assembler-verified). No new battery check (the repro
is the user's confidential replay, not reproducible from the repo); acceptance = the
s214 fingerprint-matched replay proof (matches to execution 5933, diverges there with
NO HALT, obj2 resume=$034266 trampoline+6) + the f5 user play gate. OFF-hash unchanged.

## Co-op guest-native object 2 f6 (s216 — F-018 multi-rope P2-only + F-019 fast-slide)

Root cause: the on-rope hang/climb loop `009CD4` exits only when its handler sets
ctx+4C=-1; the generator idle-redirected 10 rope handler sets (CONT_IDLE->0x0325E4) and
the idle hub never does => obj2 froze on the rope (f9933 trigger 009D86 climb $BC8E).
Fix: site CONT_OVERRIDE RESTORES ORIGINAL object-generic handler pointers (NOT cave —
the state machine compares ctx+48 numerically vs kept constants 009D68/009DCA/009E02):
009ACE/009B26=$BA92, 009B08=$BA20, 009CAA/009E06=$C45C, 009CC6=$BB04, 009D56/009DB8=$C55C,
009D86/009DE8=$BC8E, 009E42=$C580, 009E7C=$C608 (F-019). COOP2_SITE_COUNT 259 -> **261**,
generator 0 errors. No new battery check (repro = user's confidential replay/route, not
repo-reproducible); acceptance = s216 headless proof (f9933 ctx+48=$BC8E, completion
ctx+4C=FFFF x92, X climbs 0x0A03->0x0F37, transitions to ground, no HALT) + f5 user gate.
OFF-hash unchanged. s214 trampoline + s212 crouch/burp/throw rows untouched.

## Co-op guest-native object 2 f6 (s218 — F-016 action repertoire)

F-016 (5 play-confirmed obj2 action variants) = the same idle-redirect pathology as
s212/s216 at the action-variant handlers. Fix (guest-native; P1 untouched; OFF installs
nothing), site CONT_OVERRIDE + 4 cave stubs (tools/s218-f016-stubs.py generates the stub
bytes from the ROM prefix verbatim, self-checked branch-free + P1-flag-free):
- Crouch-throw POSE: 009F9C -> ORIGINAL $C93E, 009FAE -> $C87E (crouch-flick scripts;
  were s212 ACBE/AC86 copies = the STANDING flick chains). C93E/C87E object-generic
  (only shared FF027A/7C staging); no numeric compare targets them; chain ends in the
  A96A hold (< C1) so DOWN-release still stands up.
- Idle sway: 00A558 `bra.w $C6B4` (idle fidget tail) is a 16-bit branch that cannot
  reach C6B4 from the copy (s214 hazard) -> 2-byte disp override $1BC4 to cave
  trampoline $034270 = `jmp $C6B4`. C6B4..C87A + CB0A..CC12 object-generic (A4-relative
  + PRNG $5882; the 00FFxxxx byte-scan hits there are branch displacements, not refs).
- Strong burp: 0098E4 -> ORIGINAL $B38E charge (was s212 B264 copy = basic burp on
  press); release 0099B8 -> stub S3 $034280. B38E..B43E object-generic; the 0098F2
  #B43E / 009910 #B47E compares are kept-original. B47E reads P1-scoped FF0241 => stub.
- Fart: 0099CA -> ORIGINAL $B588 charge (was s212 B264 copy = regular burp); weak
  release 009A9E -> stub S4 $0342E0. B588..B638 object-generic; 0099E2 #B638 /
  009A00 #B678 kept-original. B76C reads FF0241 => stub. Must land WITH 009ABC.
- Strong fart: 009ABC -> stub S5 $034320. B678 reads FF0241 => stub.
Stubs S3/S4/S5 copy the handler's branch-free prefix verbatim, replace the FF0241
compare with obj2-private FF0243, then JMP.L into the ORIGINAL object-generic branch
bodies (spawn type A/B). FF067A=2 is written only by the strong releases (S3/S5).
COOP2_SITE_COUNT stays **261** (4 auto sites re-classed to OVERRIDE, 4 rows edited);
generator 0 errors. Stub layout: idle tramp $034270 (6 B), S3 $034280 (94 B),
S4 $0342E0 (48 B), S5 $034320 (72 B) — free cave after the s214 rope tramp $03426C.

Probe `tools/s218-coop2-f016.input` (GENESIS_COOP2=1, OBJ-TL 1BB8,067A,23C, capture-to
9400 --capture-every 9400; P1 idle): S1 crouch-throw / S2 idle / S3 strong burp / S4 fart
tap / S5 strong fart. Charge holds must outlast the charge anims into the loop (S3 HOLD
C 90f — the B38E anims run ~6f x8 = ~48f to the B43E loop head; releasing at the #B43E
BGT boundary takes the early/basic path). Deterministic (RUN_DONE state 94eff2f6b7e3c2ea):
- `coop2-f016-spawned`: `[COOP2] obj2 ctx=` (ctx=$FF1B6E).
- `coop2-f016-crouch-throw`: OBJ-TL `a=FF1BB8 v=00C93E` (ctx+48 low word = crouch-flick).
- `coop2-f016-crouch-throw-ammo`: `a=FF023C v=00001F` (one crouch-throw drains ammo).
- `coop2-f016-idle-fidget`: `a=FF1BB8 v=00C6CA` (idle fidget C6B4 script runs).
- `coop2-f016-strong-burp`: `a=FF1BB8 v=004280` (S3 stub).
- `coop2-f016-fart`: `a=FF1BB8 v=0042E0` (S4 stub).
- `coop2-f016-strong-fart`: `a=FF1BB8 v=004320` (S5 stub).
- `coop2-f016-strong-scroll`: `pc=034(2A0|32A) a=FF067A v=000002` (strong-release scroll).
- `coop2-f016-nohalt`: no `HALT st=`; `coop2-f016-done`: `RUN_DONE frames=`.
Action-variant VISUALS are judged by the f5 user play gate (s132). Win/Linux battery
mirrors: 10 checks each; OFF-hash contract unchanged. s212 basic crouch/burp/throw +
s214/s216 rope rows untouched.

## Co-op guest-native object 2 f6 (s220 — F-017 shared abilities + F-020 fart-fly)

USER DESIGN s219: SHARED ABILITIES (any pickup powers both) + SHARED HEALTH POOL.
s220 implements the SHARED-ABILITIES half + F-020 fart-fly (shared-health is the next
sub-step). FF0241 is the SINGLE pepper/flaming flag (measured): pickup grant
`00F036 move.b #1,FF0241` (pepper item type 7, coroutine 00EF64; second granter
01CB50 prize container); it gates all 4 projectile-type selects (00B2B6 basic burp,
00B4C6/00B6AA/00B786 releases) AND the fart-fly gate 009418 AND the FF150E DMA slot
(0064C6). FF0240 is a separate item-2 power-up (grant 00EF12; alternate poses).
FIX (guest-native; P1 untouched; OFF installs nothing):
- generator FLAGS: REMOVE 0x0241:0x0243 and 0x0240:0x0275 => obj2 reads the SHARED
  FF0241/FF0240 (15 FLAG rows drop). COOP2_SITE_COUNT 261 -> **246** (5 FF0241 rows
  009418/00A050/00A110/00A176/00B2B6 + 10 FF0240 rows 008EE0/008F10/009214/009244/
  009EC2/009EF2/009F90/00A048/00A108/00A16E removed; 00916E re-classed).
- s218 release stubs S3/S4/S5: compare operand flipped FF0243 -> FF0241 (one byte
  each: s3[0x4D], s4[0x1F], s5[0x37]); tools/s218-f016-stubs.py tail() emits FF0241.
  Stub PCs/addresses UNCHANGED (004280/0042E0/004320) so s218 battery checks hold.
- boogerman_coop2.c residual scan: FF0240/FF0241 removed (now legitimately shared).
- Fart-fly fall pose: CONT_OVERRIDE 00916E -> word4($CC16) (was CONT_IDLE; CC16
  object-generic; kept-original compare 009440 #CC16 needs the original value).
Fart-fly path (measured): gate 009418 is in the AIRBORNE state (0092A0 gravity /
ctx+0x38 Y-vel), NOT walk — JUMP (B) then hold C in mid-air with FF0241=1 + meter>0
=> flight loop 009ACE (in-cut), poses BA92/BA20 (original, restored s216), meter
drains 009C5A (copy 031DAC) / parity 009C4E, exit AACE (in-cut), landing via the
s214 below-cut trampoline; meter-empty => 009168 fall pose CC16.
Hurt implication (shared FF0241/FF0240): a hurt to EITHER player clears the shared
flag (copy clears 00A050/00A110/00A176 + 00A048/00A108/00A16E now write shared) =>
lose pepper for both on any hurt (single-player semantics applied to the shared pool).

Probe `tools/s220-coop2-f017.input` (GENESIS_COOP2=1, OBJ-TL 1BB8,0241,023E,067A,23C,
capture-to 9000 --capture-every 9000; P1 idle): WRITE_RAM8 FF0241=1 after settle, then
regression crouch-throw/strong-burp/fart/strong-fart, then JUMP+hold-C fart-fly.
Deterministic (RUN_DONE state f34d6b31fad0b28f):
- `coop2-f017-spawned`: `[COOP2] obj2 ctx=`; `coop2-f017-pepper-shared`: `WRITE_RAM8.*FF0241`.
- `coop2-f017-fart-fly`: `a=FF1BB8 v=00BA92` (flight pose, pc=031C20=009ACE copy).
- `coop2-f017-fart-fly-drain`: `pc=031DAC a=FF023E` (meter drain 009C5A copy).
- `coop2-f017-fall-pose`: `a=FF1BB8 v=00CC16` (meter-empty fall).
- `coop2-f017-strong-burp/fart/strong-fart`: `a=FF1BB8 v=004280/0042E0/004320` (regression).
- `coop2-f017-nohalt`: no `HALT st=`; `coop2-f017-done`: `RUN_DONE frames=`.
Flaming projectile VISUALS + fart-fly feel = f5 user play gate (s132). Win/Linux
battery mirrors: 10 checks each; OFF-hash contract unchanged. s218 action checks hold
(stub PCs unchanged; FF0241=0 in the s218 probe => green types, same PCs).

## Co-op guest-native object 2 f6 (s221 — F-017B shared health, P1 = health avatar)

USER DESIGN s219/s220: SHARED HEALTH POOL — damage to EITHER player drains one pool =
P1 ctx+0x30 (FF1A3E); P1 flinches/dies/respawns via the EXISTING single-player path;
obj2 keeps acting (never its own hurt/death). Bigger co-op start. Sub-step A (shared
abilities) + F-020 were USER-VERIFIED s221 (play receipt: P2 fart-fly + flaming/charged
fart/burp work). FIX (guest-native; P1 untouched; OFF installs nothing):
- obj2 hittable: spawn stub hit-gate ctx+0x2C 0->1 (s_coop2_stub[0x115]; [0x103]
  pre-s223 — the s223 scan_type insertion shifted main-stub PCs/indices +18); the copy's
  states maintain it exactly as P1's (writes #1 vulnerable at 008286/0083A8/00841E/
  0084E0, #0 invuln/death). Hit slot is DYNAMIC first-fit (measured obj2=0x08, P1=0);
  FF22AA=$1A0E is the dispatcher A6 source (obj2 ctx+0x14=0x50), NOT a hit slot — KEEP.
- Hit-redirect stubs h1/h2/h3 (tools/s221-coop2-health.asm, org 034368, 366 B block,
  capstone-verified): 6-byte JMP replaces the `lea $FF225A,a0` at 0036BA/0036F4/003744
  (install writes). JMP not JSR (the routine reloads the target from the slot table
  right after the lea; only the caller's return addr must stay on the stack). Stub
  resolves target, discriminates obj2 by resume PC ctx+4 in [030200,0334E0), flips
  damage + P1 invuln/flinch (FF0248/FF0266) to P1 (FF1A0E); geometry stays on the
  contacted object; std path byte-faithful (slot-0 gate h1, #$1A0E gate h2/h3, clamp 0).
- In-cut hurt/death guards (site-table CONT_OVERRIDE BRA.W, +4 rows): 00A024/00A03A ->
  hz_a024 034480 (fatal-class query $42F6, drain shared pool SUBI + P1 flinch, jmp obj2
  head); 00A0EA/00A156 -> hzd_fatal 0344C0 (empty pool + flinch, no invuln gate). P1
  keeps the ROM originals. COOP2_SITE_COUNT 246 -> **250**.
- Bigger co-op start (install-time immediates, co-op-only): 007FDA 2->4, 007FEC 3->5,
  extra-cape 00368A 2->4 / 003696 2->4 / 0036A2 3->5; PLUS install glue_poke16 FF1A3E=4
  seed (the level-load reinit 007FD8 precedes install). Cape/HUD has no distinct tier
  above the 3-hit visual (4th/5th hit functional, not separately drawn).
Probe `tools/s221-coop2-health.input` (GENESIS_COOP2=1, OBJ-TL 1A3E,0266,1B9E,022E,
capture-to 8500 --capture-every 8500; P1 idle): deterministic fatal-hazard teleport
(obj2 worldX 02B0 / worldY 00E8) => hzd_fatal empties shared pool + P1 flinch => P1
death => lives dec => respawn reinit writes 4. Deterministic (RUN_DONE state
4e5fd90f1c155f06):
- `coop2-health-spawned`: `[COOP2] obj2 ctx=`; `coop2-health-obj2-health`:
  `pc=034118 a=FF1B9E v=000005` (obj2 own pool 5, untouched by damage; 034106 pre-s223).
- `coop2-health-fatal-pool`: `pc=0344C0 a=FF1A3E v=000000`; `coop2-health-fatal-flinch`:
  `pc=0344C8 a=FF0266 v=000001`.
- `coop2-health-lives-dec`: `pc=0035DC a=FF022E`; `coop2-health-respawn-start4`:
  `pc=007FD8 a=FF1A3E v=000004`.
- `coop2-health-nohalt`: no `HALT st=`; `coop2-health-done`: `RUN_DONE frames=`.
Win/Linux battery mirrors: 8 checks each; OFF-hash contract unchanged. s212/s214/s216/
s218/s220 coop2 checks hold. NOTE: enemy-contact hit stubs h1/h2/h3 + hz_a024 were not
runtime-fired by the s221 probe (tile thorns/falls use the fatal guard, not the hit
routines), but **s222 USER-VERIFIED in play**: P2 takes enemy damage, 4 hits to die,
P2 picks up items, P2 respawns correctly. Fatal-hazard death/respawn IS probe-proven.

s222 menu-wiring + legacy retirement: coop2 is THE co-op mode, armed by the launcher
CO-OP toggle (`[coop] mode=1`) OR the GENESIS_COOP2 env override. The legacy host
companion (boogerman_coop.c, s161-s180 suite) was REMOVED. Probe s221-coop2-health.input
run with `[coop] mode=1` + NO env => same deterministic RUN_DONE 4e5fd90f1c155f06 as the
env path. Battery `coop2-menu-spawned` / `-fatal-pool` / `-respawn-start4` / `-nohalt`
(Win+Linux, 4 checks each). Trimmed battery: Win 119 checks 115 PASS + 4 hybrid-drift;
Linux 105/105. OFF-hash contract unchanged.

## Co-op guest-native object 2 f6 (s223 — F-023 door/nose warp + no duplicate obj2)

User play-test of the s222 build (2026-12-31): P2 UP at the big nose freezes P2 controls
(P1 still moves). Faithful replay (logs_nose_gate_P2_hang.zip, from-boot, 15198 exec,
[coop] mode=1 + [cheats] lives=1) matched ALL executions on the saved exe; obj2 frozen
from f13765 (resume 0305C6/0305CC = copy of the 00847A wait loop, wx stuck 0F38).
ROOT CAUSE: (1) site 00845A `move.l #$CD4E,$48` (nose entry-anim handler) was CONT_IDLE
=> the 00847A `tst +4C; bmi` wait loop never exited (idle hub never writes +4C=-1).
(2) The stub's cave-only resume scan missed obj2 while it ran ORIGINAL ROM handlers
(s216 rope) or yielded at the rope trampoline $034266 => spawned an INVISIBLE DUPLICATE
(f9025, ctx FF1C76) that answered P2 input off-screen, masking the freeze.
FIX (guest-native; P1 untouched; OFF installs nothing):
- 5 CONT_OVERRIDE rows restore the ORIGINAL above-cut door handlers (object-generic;
  NO numeric cmpi targets them anywhere in the ROM — s223 compare-scan):
  008340->CF70 (landing), 00837C->CEF8 (getup), 0083E2->D202 (variant A completion),
  00845A->CD4E (entry anim), 0084B4->CD7E (exit anim). CD4E/CD7E = pure ctx+54 anim +
  $4B8C/$49B0/$49AA; D202 = $4AF2 park + $49AA done; CF70/CEF8 = anim + $6F82 sound
  (inline params in the ORIGINAL ROM => correct at the original address); $84F0 warp
  reads ctx+0A door type + door-set destination globals FF0A9A-FF0AA8 (object-generic).
  The level EXIT family 0087F8/008848 was left idle-redirected in s223 as a conservative
  default (00882A writes mode FF0244 + commit FF0284) — REVERSED by s224 F-024 (the
  toilet IS a level exit; see the s224 block below).
- Stub scan_type fallback (s188-coop2-cave.asm, 348 B, ends $03415C < $034160 knob slot):
  resume-in-cave OR (type==5 && ctx+0x14==$50) — stub-set at create, obj2-unique (guest
  objects can be type 5, never idx $50 — measured). Host hook mirrors the fallback and
  emits `[COOP2-DUP] count=N` if >1 obj2 ever exists. COOP2_SITE_COUNT stays **250**
  (5 CONT_IDLE->CONT_OVERRIDE in place; CONT_OVERRIDE 31->36).
Replay proof (fixed exe, converted .input route — confidential, NOT committed): only 2
stub creates (f1857/f5299), NO duplicate at f9025; UP f13765 -> handler 00CD4E -> entry
anim -> $49AA done -> warp pc=03067E wx 0F38->0F98 (FF0A9A) -> exit 00CD7E -> second UP
f13867 warps back (pc=0306B2, FF0A9E) -> obj2 walks away under P2 control to session end.
No HALT; P1 progression matches the recording. Full nose feel = f5 user play re-gate.
Probe `tools/s223-coop2-door.input` (GENESIS_COOP2=1, OBJ-TL 1BB8,1BBA,1B84,1B72,1B74,
capture-to 8600; P1 idle): stages obj2 into the entry wait loop (resume 0305BA = copy of
008468, handler CD4E, door type 0, ground wy + zero vel/imp) => the restored chain runs
to completion. Deterministic (RUN_DONE state 9546227a8c633386):
- `coop2-door-spawned`: `[COOP2] obj2 ctx=`; `coop2-door-entry-anim`: `a=FF1BB8 v=00CD6A`.
- `coop2-door-warp`: `pc=03067E a=FF1B84` (the warp write IS the wait-loop completion
  proof: 00847A exits only on +4C=-1; a direct +4C tap is slot-fragile under arena churn).
- `coop2-door-exit-anim`: `a=FF1BB8 v=00CD7E`; `coop2-door-responsive`: `[COOP2-XMOVE] dir=+1`.
- `coop2-door-nohalt` / `coop2-door-nodup` (no `[COOP2-DUP]`) / `coop2-door-done-run`.
Static guards (Win+Linux): `coop2-door-site-8340/837c/83e2/845a/84b4` (the 5 override rows
in boogerman_coop2_sites.h) + `coop2-door-stub-scan-fallback` (scan_type + (20,A4) in the
asm). `coop2-nodup-all-probes`: no `[COOP2-DUP]` in ANY coop2 probe log (s188-s223).
Battery +15 checks/platform (Win 119->134, Linux 105->120). The s223 scan_type insertion
shifted main-stub PCs +18: the s221 `coop2-health-obj2-health` check updated 034106->034118
(health write), hit-gate index [0x103]->[0x115], idx write 0340F2->034104. OFF-hash contract
unchanged (install inert without coop2).

## Co-op guest-native object 2 f6 (s224 — F-024 toilet/level exit + obj2 transition survival)

User play-test of the s223 build (2027-01-01): nose warp CONFIRMED working (F-023 closed);
P2 DOWN at the toilet (flush) freezes P2 controls. Faithful replay
(logs_toilet_warp_P2_hang.zip, from-boot, 15254 exec, [coop] mode=1 + [cheats] lives=1)
matched ALL executions on the saved s223 exe (BUILD fd670a18); obj2 frozen from f14575
(resume 030964/030970 = copy of the 008812/00881E exit wait loop, wx stuck 11A8).
ROOT CAUSE: the toilet flush routes obj2 into the LEVEL-EXIT family s223 left CONT_IDLE.
Site 0087F8 `move.l #$CA8C,$48` (exit anim) idle-redirected => the 008806-008826 wait loop
(jsr $4970 runs the handler; `tst +4C; bmi $882A`) never exited (idle hub never writes
+4C=-1; only CA8C's $49AA tail does). Same s216 rope / s223 nose pathology.
FIX (guest-native; P1 untouched; OFF installs nothing) — DESIGN REVERSAL of s223:
- 2 CONT_OVERRIDE rows restore the ORIGINAL above-cut exit handlers (object-generic; NO
  numeric cmpi targets CA8C/CAD0 anywhere — s224 compare-scan): 0087F8->CA8C (toilet/level
  exit anim), 008848->CAD0 (exit variant). CA8C = ctx+54 anim + $4B8C/$49B0/$4AF2/$49AA +
  $6F82 sound (inline params in ORIGINAL ROM); CAD0 -> AA90 ($49AA done-loop). The toilet
  IS a level exit, so obj2 completes it => the 00882A mode commit (FF0258++, FF0244:=FF0A98,
  FF0284|=5) advances BOTH players (natural co-op: either partner triggers the exit). The
  s209/s210 arena-reset hardening re-creates obj2 in the new level. COOP2_SITE_COUNT stays
  **250** (2 CONT_IDLE->CONT_OVERRIDE in place; CONT_IDLE 13->11, CONT_OVERRIDE 36->38).
- Host hook emits `[COOP2] ctx REFOUND ctx=... resume=...` when obj2 is re-detected after a
  transition wipe (ctx LOST), proving transition survival.
Replay proof (fixed exe, converted .input route — confidential, NOT committed): flush f14575
-> handler CA8C -> $49AA done -> mode commit f14653 (pc 03097C FF0258 0->1, 030984 FF0244:=1024,
03098E FF0284|=5) -> mode 0x24 -> ctx LOST -> REFOUND ctx=FF1C1E -> obj2 walks on P2 LEFT/RIGHT
(121 distinct wx). No HALT, no DUP. Full toilet feel = f5 user play re-gate.
Probe `tools/s224-coop2-exit.input` (GENESIS_COOP2=1, OBJ-TL 1BB8,1BBA,1B84,0244,0258,0284,
capture-to 8600; P1 idle): stages obj2 into the exit wait loop (resume 030958 = copy of 008806,
handler CA8C, destination FF0A98=1024, ground wy + zero vel/imp) => the restored exit runs to
completion + transition + obj2 re-create + responsive. Deterministic (RUN_DONE state 8bd48530472cc890):
- `coop2-exit-spawned`: `[COOP2] obj2 ctx=`.
- `coop2-exit-commit`: `pc=03097C a=FF0258 v=000001` (the mode commit IS the wait-loop
  completion proof: 00881E exits only on +4C=-1). `coop2-exit-mode`: `pc=030984 a=FF0244 v=001024`.
- `coop2-exit-refound`: `[COOP2] ctx REFOUND`; `coop2-exit-responsive`: `[COOP2-XMOVE] dir=+1`.
- `coop2-exit-nohalt` / `coop2-exit-nodup` / `coop2-exit-done-run`.
Static guards (Win+Linux): `coop2-exit-site-87f8/8848` (the 2 override rows in
boogerman_coop2_sites.h). `coop2-nodup-all-probes` now includes s224exit.log (s188-s224).
Battery +10 checks/platform (Win 134->144, Linux 120->130). No stub PC shift (site overrides
only + host C marker); the s221/s223 stub anchors unchanged. OFF-hash contract unchanged.

## Co-op guest-native object 2 f6 (s228 — F-025 return-transition spawn + far-distance teleport guard)

User play-test of the s224 build (2027-01-01): forward flush to sewers works (both appear),
but flushing BACK to Level 1 leaves P2 invisible. Faithful replay
(logs_back_from_sewers_P2_not_spawns.zip, 29551 exec) matched ALL on the saved s224 exe
(BUILD 7b56b114); ROOT CAUSE proven s225: obj2 IS re-created after the return (ctx LOST ->
REFOUND FF1ABE) but the stub used the FROZEN install-time spawn words ($034200/02, poked
once at install = P1 config FF0A58+$18 / FF0A5A-$20) => obj2 at the level DEFAULT start
wx=0098 while P1 re-spawns at the transition RETURN POINT wx=1378 (~4832px off-screen left;
camera follows P1). Forward flushes masked it (spawn point == level start).
FIX (host-side; P1 untouched; OFF installs nothing):
- boogerman_coop2_frame tracks P1's LIVE worldX/worldY (FF1A24/FF1A26) into the stub spawn
  words $034200/02 (= P1+$18 / P1-$20) EVERY gameplay frame, gated on FF1A5C!=0 (the stub's
  own create gate => P1 wx/wy valid). The $000776 instruction hook runs immediately BEFORE
  the stub's spawn scan, so the words are fresh before every re-create (race-free). Runs
  even when obj2 is LOST. Env GENESIS_COOP2_SPAWN_X/Y overrides skip tracking (staged-probe
  geometry preserved). No stub/site change (COOP2_SITE_COUNT stays 250; no stub PC shift).
  REFOUND marker now carries wx/wy.
- EXTRA safety guard (NOT the spawn fix): one-shot teleport of obj2 to P1+$18 when
  |dx| > 1.5x visible WIDTH (320+2*g_ws_margin => 480/600) OR |dy| > 1.5x visible HEIGHT
  (224 => 336) — BOTH dims (s227 user: vertical levels). Signed 16-bit deltas (world coords
  wrap). Position-only reposition (state words preserved => obj2 stays responsive; s228
  diag: zeroing +38/+3A stalled idle->walk). Armed for launcher co-op ([coop] mode=1);
  env-armed probes inert unless GENESIS_COOP2_TELEPORT=1; =0 forces off (s222 menu
  fatal-hazard isolation). Marker [COOP2-TELEPORT] from/to/dx/dy (cap 64).
Probe `tools/s228-coop2-return.input` (GENESIS_COOP2=1, OBJ-TL 0A58,1A24,1B84,0244,0258,0284,
capture-to 8600; P1 idle): stages return-to-L1 exit (resume 030958, handler CA8C, dest
FF0A98=1010) + return point FF0A58=1378/FF0A5A=0108. P1 re-spawns at 1378 (guest create reads
FF0A58/5A; the poke SURVIVES the L1 load), obj2 REFOUND wx=1390 beside P1, walks.
Deterministic (RUN_DONE state 1ccf4f89beb0865c):
- `coop2-return-spawned` / `-commit` (pc=03097C FF0258=1) / `-mode` (pc=030984 FF0244=1010).
- `coop2-return-refound-near-p1`: `[COOP2] ctx REFOUND ... wx=1390` (KEY fix proof; pre-fix 0098).
- `coop2-return-responsive`: `[COOP2-XMOVE] dir=+1 from=1390`; `-nohalt` / `-nodup` / `-done-run`.
Probe `tools/s228-coop2-teleport.input` (GENESIS_COOP2=1 + GENESIS_COOP2_TELEPORT=1, OBJ-TL
1B84,1B86,1A24,1A26, capture-to 8600; P1 idle at 0080/00E8): stage obj2 wx=02B0 (dx=560>480)
then wy=0268 (dy=384>336); position-only pokes (NO state zeroing). RUN_DONE f0a7fbb44c910e58:
- `coop2-teleport-horizontal`: `[COOP2-TELEPORT] from=02B0,00E8 to=0098,00E8 dx=560 dy=0`.
- `coop2-teleport-vertical`: `[COOP2-TELEPORT] from=0098,0268 to=0098,00E8 dx=24 dy=384`.
- `coop2-teleport-responsive`: `[COOP2-XMOVE] dir=+1 from=0098` (walks after teleport);
  `-spawned` / `-nohalt` / `-nodup` / `-done-run`.
OFF contrast (GENESIS_COOP2_TELEPORT=0, same probe): `coop2-teleport-off-inert` (NO teleport
marker), `-off-nohalt`, `-off-done-run` (RUN_DONE 88a5e5891b5a3d84). s222 menu probe sets
GENESIS_COOP2_TELEPORT=0 (config-armed isolation; fatal staging places obj2 560px from P1).
`coop2-nodup-all-probes` now includes s228return/s228tp/s228tpoff (s188-s228).
Battery +18 checks/platform (Win 144->162, Linux 130->148). No stub PC shift; s221/s223/s224
stub anchors unchanged. OFF-hash contract unchanged (co-op OFF => install never runs).
Full return-transition feel = f5 user play re-gate (flush to sewers AND back, P2 visible both ways).

## Co-op guest-native object 2 f6 (s230 — F-030 full-level spawn gate + F-029 teleport above P1)

s229 play receipt of the s228 build: F-025 RETURN fix USER-VERIFIED; two new bugs.
F-030: P2 absent at Level 2+ — the stub entry (cmpi #$10/#$24) + host gameplay gate
(mode==0x10||0x24) excluded L2 gameplay mode $11 (s96 RE). F-029: the teleport placed
obj2 at P1's exact wy (same row) => embedded in terrain / fell to death.
FIX F-030 (host + stub):
- Host boogerman_coop2_field_mode(mode) checks s_field_modes[26] = the password-table
  005EC4 census (s152/s158, 25 resume points) + sewers $24:
  {06,07,08,09,0A,0B,0C,0D,0E,10,11,12,13,15,16,18,19,1B,1C,1D,1E,20,21,22,23,24}.
  `gameplay = boogerman_coop2_field_mode(mode)` (was mode==0x10||0x24).
- Host publishes COOP2_FIELD_FLAG ($034204, free gap before crouch C0 $034220) = 1 if
  field else 0, EVERY frame post-install at the $000776 hook (before the stub scan).
- Stub entry (s188-coop2-cave.asm) now `TST.W $034204.L ; BEQ.W run_dispatch` (was the
  two CMPI mode checks). Assembled via s163-asm68k.py (no indexed EA needed). Entry
  26B->10B => stub 348->332B; ALL main-stub internal PCs shift -16 (spawn 03402E->03401E,
  done 03415A->03414A; health write 034118->034108). FF1A5C create gate unchanged.
FIX F-029 (host): teleport ny = P1 wy - $20 (ABOVE P1, the install spawn offset) instead
of P1 wy; obj2 drops and the guest ground clamp settles him (install-proven safe). Marker
[COOP2-TELEPORT] to=(nx,ny). Position-only / state-preserving unchanged (s228 diag).
Probe tools/s230-coop2-l2.input (GENESIS_COOP2=1, OBJ-TL 1A24,1B84,0244,0258,0284,
capture-to 9200; P1 idle): stages level exit to L2 (dest FF0A98=1011, handler CA8C,
resume 030958). Mode commit f6813 pc030984 FF0244=1011 -> ctx LOST -> REFOUND ctx=FF1ABE
wx=0D10 (P1 0CF8 + $18) -> obj2 walks at L2. RUN_DONE frames=9201 state=30cebe053a5172af:
- coop2-l2-spawned / -mode (pc=030984 FF0244=1011) / -refound (REFOUND wx=0D10) /
  -responsive (XMOVE dir=+1 from=0D10) / -nohalt / -nodup / -done-run.
Teleport probe (s228-coop2-teleport.input) re-anchored for above-P1: horizontal
[COOP2-TELEPORT] from=02B0,00E8 to=0098,00C8 dx=560 dy=0; vertical from=0098,0268
to=0098,00C8 dx=24 dy=384; XMOVE from=0098 (responsive). RUN_DONE 4901b98cea6bc9c7
(was f0a7fbb44c910e58). OFF contrast unchanged (88a5e5891b5a3d84, no teleport).
Return probe UNCHANGED (REFOUND wx=1390, RUN_DONE 1ccf4f89beb0865c — the stub entry
change does not alter guest RAM state at $10). coop2-health-obj2-health pc 034118->034108
(Win+Linux). coop2-nodup-all-probes += s230l2 (s188-s230). Battery +7/platform
(Win 162->169, Linux 148->155). OFF-hash contract unchanged. Feel = f5 user re-gate
(P2 appears at Level 2+; teleport lands safely above P1).

## Co-op guest-native object 2 f6 (s231 — F-029/F-031 teleport robustness: coll sync + behind P1)

s230 play receipt: teleport still kills P2 (walk-away) + air-walk at L2. TWO confirmed causes:
(1) coll-box desync (integration $002752 never recomputes coll from world pos; ground clamp
$00453E reads coll Y1 => air-walk, s168 invisible-floor pattern); (2) hazard destination (obj2
at P1's current X lands on a hazard P1 is passing through; obj2 stays => repeated self-dmg
drains pool). FIX (host-only, no stub/site change): teleport obj2 BEHIND P1 (opposite P1 velX
FF1A44: vx>0 -> P1x-$18, vx<0 -> P1x+$18, vx==0 -> P1x), ny=P1y-$20; FORCE obj2 coll box to
P1's shape (obj2 ctx+$20/$22/$24/$26 = P1 FF1A2E/30/32/34 + delta). Marker adds y1=coll feet.
Probe tools/s231-coop2-walkaway.input (GENESIS_COOP2=1 + TELEPORT=1, OBJ-TL 1B84,1B86,1A24,
0271,0270, capture-to 7800; P1 walks RIGHT 220f, P2 STAYS): teleport to=0266,00A8 dx=486 dy=32
y1=00C0; obj2 NO damage (obj2 invuln FF0271 never nonzero — the pool drain is P1's FF0248/
FF0266 on the thorn route, NOT obj2); obj2 ctx never LOST. RUN_DONE 7801 b8805d336665d7f5:
- coop2-walkaway-spawned / -teleport (to=0266,00A8 dx=486 y1=00C0) / -obj2-nohurt (no
  `a=FF0271 v=0000[1-9A-F]`) / -nohalt / -nodup / -done-run.
Teleport probe (s228-coop2-teleport.input) re-anchored for behind-P1 (P1 idle vx=0 => nx=P1x):
horizontal from=02B0,00E8 to=0080,00C8 dx=560 dy=0 y1=00E0; vertical from=0080,0268 to=0080,
00C8 dx=0 dy=384 y1=00E0 (coll SYNCED both dims); XMOVE from=0080. RUN_DONE 050b340dd585cf22
(was 4901b98cea6bc9c7). OFF contrast unchanged (88a5e5891b5a3d84). Return/L2 probes unchanged
(teleport inert there). coop2-nodup-all-probes += s231walk (s188-s231). Battery +6/platform
(Win 169->175, Linux 155->161). OFF-hash contract unchanged. Feel = f5 user re-gate (teleport
lands P2 safely behind/above P1, no death / air-walk).

## Co-op guest-native object 2 f6 (s233 — F-026 dig + C2/F-027/F-028 stomp/bounce/pad)

Worker RE (paid) + capstone verify. F-026 DIG: the crouch entry scans floor tile class $4E
(diggable garbage heap) via 008672/008620 jsr $0042F6 and ON the heap sets dig continuations
008682 #B848 (dig entry) / 008630 #B85E (dig loop head). s212 mis-overrode BOTH to C0 ($034220
plain crouch) => obj2 crouched on heaps but never dug. RESTORE 008682->B848 / 008630->B85E
(object-generic: ctx anim + $4B8C/$49B0 + shared FF027A/7C dirt staging via $34E0 inline params
+ 00B9C6 jsr $3A2E mask $200 + 00B9D8 jsr $36BA releases the buried item; no P1 absolutes).
C2 JUMP-PAD / F-027 STOMP-BREAKABLE / F-028 STOMP-ENEMY are ONE mechanism: airborne query 009374
move.w #2,d0 jsr $3A2E (gate-class-2 = enemies/breakables/pads, 35 objects) when falling (00936A
velY>=0) -> guard 009382 cmpi.l #$CC72,$48 bgt 93A4 -> 009396 move.l #CCCA,$48 (stomp/bounce
handler: 00CCCA velY:=$F700 bounce, 00CD06 jsr $36BA d0=1 damages the gate-2 target via ctx+$A
slot). 009396 was CONT_IDLE; the kept-original guard ALWAYS diverted obj2 (cave fall resumes
$032ACC/$032C20 > $CC72). FIX: 009396->CCCA (CONT_OVERRIDE) + 009382 BRA.W (CONT_OVERRIDE
byteOff 0, {60,00,30,2a}) to a NORMALIZING guard stub $034500 (tools/s233-coop2-stomp.asm,
s_coop2_stomp_guard[50] in boogerman_coop2.c): if ctx+$48 in [$030200,$0334E0) subtract $28152
then cmpi #$CC72, else cmpi direct; preserves D0 (009394 bclr D0,(a4) needs the query result);
tail-JMP $0314E0 (continue=00938E+delta) / $0314F6 (skip=0093A4+delta). A plain threshold shift
to $034DC4 is UNSAFE (restored-original handlers CD4E/CD7E/CEF8/CF70/D202 > CC72 but < 034DC4
would wrongly pass). Site count 250->251 (CONT_SHIFT 44, CONT_OVERRIDE 40, CONT_IDLE 10).
Static guards: coop2-dig-site-8630 (B85E) / -8682 (B848) / coop2-stomp-site-9396 (CCCA) /
-9382 (BRA 302A) / coop2-site-count-251 / coop2-stomp-guard-normalize (asm SUBI $28152 + CMPI
$CC72 + JMP $0314E0/$0314F6).
Dig staged probe tools/s233-coop2-dig.input (GENESIS_COOP2=1 + TELEPORT=0 + RUN_DONE=1, OBJ-TL
1BB8,1B84,1B86, capture-to 8000; P1 idle): poke obj2 onto the level-1 heap tile wx=0121 wy=00E8
(coll synced) + P2 DOWN 90f => pc=0307D4 (008682 copy) writes B848 (pre-fix wrote 034220 C0),
dig loop B85E + anims B92A/B940/B956/B96C cycle. RUN_DONE 8001 343d1d9575abe493:
- coop2-dig-spawned / -entry (pc=0307D4 a=FF1BB8 v=00B848) / -loop (B85E) / -anim (B92A) /
  -nohalt / -nodup / -done-run.
coop2-nodup-all-probes += s233dig (s188-s233). Battery +13/platform (Win 175->188, Linux
161->174). OFF-hash contract unchanged. ALSO replay-proven (confidential): the user dig replay
route on the fixed exe shows obj2 resume B848/B85E + anims at f2833/f2923. Stomp/bounce/pad
TRIGGER feel = f5 user play gate (mechanism + capstone + sites verified; a clean headless
trigger repro is blocked by guest state-machine/object-lifecycle staging precision — fake
targets HALT the chain, real-enemy resume pokes fight the jump/fall state machine, converted
replay routes drift off small targets; obj2 locomotion intact, no HALT/DUP in all probes).
C3 checkpoint remains (needs runtime capture).

## Co-op guest-native object 2 f6 (s235 — stomp CCR + airborne re-assign fix)

The s233 stomp fix FAILED in play (s234): TWO stacked bugs. (1) the s233 normalizing guard
stub ($034500) restored D0 via move.l (a7)+,d0 BETWEEN cmpi.l #CC72 and bgt.s, disturbing
the branch flags (recomp lazy-CCR) => bgt wrongly skipped every query hit. (2) 009310
cmpi.l #A97A (s218 CONT_SHIFT'd $032ACC) mis-compared the ORIGINAL CCCA ($0000CCCA <
$032ACC) and overwrote it with A97A/AACE before it ran. RETRACTED s234 "query D0=0 / no
overlap" (misread grep; the query DID hit gate-2 slots, pc=003A98 a=FF1B78).
FIX: (1) stomp guard D1 scratch, cmpi immediately before bgt, no push/pop (s233-coop2-
stomp.asm rewritten, 46 B, sg_cmp=$03451A sg_skip=$034528). (2) 009310 CONT_OVERRIDE BRA.W
{60,00,30,dc} -> normalizing stub $034540 (s235-coop2-airborne.asm, 46 B, ag_cmp=$03455A
ag_skip=$034568; cmpi #A97A,D1; tail-JMP $03146E/$03149E). Site count 251 (CONT_SHIFT 43,
CONT_OVERRIDE 41, CONT_IDLE 10).
Static guards added: coop2-airborne-site-9310 (BRA 30DC) / coop2-airborne-guard-normalize
(asm SUBI $28152 + CMPI $A97A,D1 + JMP $03146E/$03149E) / coop2-stomp-guard-d1-ccr (asm
MOVE.L (0x48,A4),D1 + CMPI $CC72,D1 + BGT.S). Battery +3/platform (Win 188->191, Linux
174->177). Dig probe unchanged (RUN_DONE 8001 343d1d9575abe493). OFF-hash contract unchanged.
ANCHOR RETUNE (justified): coop2-walkaway-done-run digest b8805d336665d7f5 ->
ef0e9db1f0acf9fb — the 009310 airborne re-assign guard changed obj2's jump trajectory in
the walkaway probe; the behavior checks (spawned/teleport from=0098,00E8 to=0266,00A8
dx=486/obj2-nohurt/nohalt/nodup) are UNCHANGED and still pass. Not a silent retune.
PROOF (confidential converted user route): obj2 query hit -> pc=0314E8 CCCA -> pc=00CCCA
bounce velY F700 -> pc=00CCE6 yield at f2825/3725/5005; no HALT/DUP. Stomp TRIGGER feel =
f5 user play re-gate (a repo-reproducible staged stomp probe is blocked: a frozen target
above obj2 acts as a ceiling and blocks the jump). RULE: never put a flag-disturbing
instruction between a cmpi and its conditional branch in a recomp stub. INSN_TL is
interpreter-side only (does not trace emitted/recomp PCs).

## F-014 diagnosis + P2 device arm (s191)

User play-test of the s190 build (2026-12-25): P2 unresponsive, P1 anim
mirrors to obj2, ~4px junk across the background. Exact-session headless
repro of the preserved feedback replay (`playable/.../logs/Boogerman-feedback.replay`,
BUILD c5cc1dfd) on the saved playable exe:
- With `GENESIS_COOP2=1` + the user's live settings.ini: **all 7874 recorded
  executions matched**. With coop2 OFF: diverges at execution 2219 (the
  attract-phase install). => the user's session had coop2 ON, legacy OFF.
- Recorded pad masks: `pad1 nonzero=0` over all 7874 frames (human_mask=1).
  P2 keys never reached FF0504. Root cause: the s161 master gate
  (app_config.c) forces `g_input_map.p[1].device=NONE` when `[coop] mode=0`,
  which is exactly the mode coop2 requires (legacy OFF). Structural deadlock.
- Fix: `boogerman_coop2_install` arms `g_input_map.p[1].device =
  KEYBOARD|GAMEPAD` when NONE (host-side; the input sampler reads device live
  each frame; no settings.ini / launcher-UI write). Battery invariant
  `coop2-loco-p2dev-armed`: install log contains `p2dev=3` (Win + Linux).
- Junk background (symptom 3) is coop2-EXECUTION-caused, not the cave ROM
  overwrite: route A/B at f7000 — coop2 OFF clean forest; coop2 ON plane-B
  nametable replaced by a repeating junk-tile grid; coop2 ON +
  `GENESIS_COOP2_NOPATCH=1` (cave written, $000776 unpatched, obj2 never
  spawns/runs) = clean forest identical to OFF. Bisect knobs
  `GENESIS_COOP2_NOPATCH` / `GENESIS_COOP2_NOPOKE` (inert default) shipped for
  the f4/f6 follow-up. Mechanism (spawn/dispatch vs descriptor overlap) open.
- Mirror perception (symptom 2): the f4 host pokes copy P1's LIVE bank
  (ctx+$3E) + size words (@$196E) into obj2 every frame, and the stub shares
  P1's frame-table pointer (FF1A5C) — obj2's footprint/bank track P1's
  actions. Proper fix = f4 remainder (guest-native pose/size production).
- OFF-hash contract unchanged (install/knobs inert without GENESIS_COOP2).

## HD redraw (s145, Windows OpenGL only)

`[video] internal_scale = 2` (or 4/8), `GENESIS_HD_VERIFY_AT=10000`:
`[HD_VERIFY] ... mismatches=0`. Linux headless uses the exact-native fallback
(no GL) — parity there is the f13000 hash, not HD_VERIFY.

## Launcher autotest (s136–s148)

`GENESIS_LAUNCHER_TEST_ROM` + `GENESIS_LAUNCHER_EVENTS` + `GENESIS_LAUNCHER_SHOT`
drive the SDL launcher headless **without capture flags** (capture flags skip
the launcher — see HARNESS.md pitfalls). UI persistence checked via
settings.ini after the event script quits.

SAVES load+play: the slot must first exist (TCP `save_state` at gameplay —
needs a run past ~f6033). Proof of the handoff = `[launcher] boot state` +
`[LOAD] loaded` lines + sustained paced execution (POLL-DIAG ≥600 frames).
A resumed mid-level state does NOT rewrite the mode word — checking for a
`v=0010` write is wrong (s149). Delete check must assert the slot existed
before, else it passes vacuously.