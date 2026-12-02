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

State as of session 159 (2026-12-02). Per-session evidence lives in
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
  battery-proven, off byte-identical). d/e local/online co-op research-heavy. F-001 WS end-of-map fix deferred until M7 complete
  (Next Work item 6). Hybrid codegen drift found s152 is PRE-EXISTING
  (Next Work item 8), not caused by level select.

## Next Work

Anticipated, in order. Closed items kept as one-line history.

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
playable/ refreshed).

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
   d. Local co-op mod — second player object via guest-code injection
      (object create 011104, pad-2 pipeline); research-heavy.
   e. Online co-op mod — netplay/rollback over the runner's rollback
      digests; after local co-op; research-heavy.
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
