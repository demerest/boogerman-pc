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

## Cheats (s148 final seam; check corrected s149)

Taps `GENESIS_OBJ_TL_ADDRS=22E,23E,23C`. The FINAL s148 implementation is
**unconditional per-frame write16 pins at the frame-prep seam** (no mode
gate — the mode-gated variant and the fixed-004DF0 hook were intermediate
iterations; the s148 session entry's "gated on mode word nonzero" phrase
describes an intermediate state, and the boogerman_video.c comment still
carries that stale claim — flagged s149, engine untouched):
- ALL OFF ⇒ **zero** tap lines at f0/f1 (the seam would write there; the
  guest's own first writes to these addresses land at f2).
- ON (`[cheats] lives/health/ammo = 1` in settings.ini) ⇒ per-frame restore
  writes (`a=FF023C v=000020` ~13000× over the route; lives floored 2,
  health 0x20) AND the route still reaches `RUN_DONE frames=13001`.
- The old `pc=004DF0` count check is INVALID for the final seam: OBJ-TL
  reports the current guest PC, which is only 004DF0 during attract.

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