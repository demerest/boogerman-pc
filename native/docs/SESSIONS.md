# Session log — Boogerman native recomp

Verbatim numbered session entries (chronological), split out of ROADMAP.md
in s149. The plan lives in ROADMAP.md (Next Work); this file is the evidence
archive. Grep by session number, address, or symptom; do not read whole.
Entries are never silently edited — corrections are new entries or explicit
RETRACTED/SUPERSEDED markers.

## Index

- M2 boot log (s1-s16, 2026-11-25): both EU and US reach the authentic title natively
- s3 (2026-11-25): corrections and new evidence
- s4 (2026-11-25): corrections
- s5 (2026-11-25): corrections
- s6 (2026-11-25): US profile wired; new failure subsystem.
- s7 (2026-11-25): Z80 concurrency model fixed; US boot 20→110.
- s8 (2026-11-25): watchdog headroom removes the abort; boot completes but display never enables (M3 sound-driver RE confirmed).
- s9 (2026-11-25): mailbox protocol decoded; 68K boot wait is the divergence (not Z80 concurrency).
- s10 (2026-11-25): EU region-check FIXED via region-aware $A10001.
- s11 (2026-11-25): started-flag localized to the $0FAD handshake.
- s12 (2026-11-25): boot sound-init timeout-retry protocol fully mapped; ack never written by Z80.
- s13 (2026-11-25): NO_BUS_HALT cures Z80 starvation; boot-assist knob added; boot still loops before title (user chose...
- s14 (2026-11-25): boot stall = raster-timing detect mismatch.
- s15 (2026-11-25): oracle diff pins root cause — atomic V-int handler starves H-int counters.
- s16 (2026-11-25): M2 DONE — both EU and US reach the title.
- s17 (2026-11-25): M3 RAM-map re-verified; route validation blocked on interactive-state fidelity.
- s18 (2026-11-25): boot-timing fidelity — handler de-giantized; remaining slowness is distributed, not one giant handler.
- s19 (2026-11-25): per-stage cosim timelines captured.
- s20 (2026-11-25): main-loop cosim — WaitForVBlank NOT detected.
- s21 (2026-11-25): yield-hook mechanism confirmed; target non-idiomatic.
- s22 (2026-11-25): histogram pins a 68K↔Z80 protocol deadlock.
- s23 (2026-11-25): BOOT_ASSIST window extended (16–4000) — no effect.
- s24 (2026-11-25): key-PC tally — DAC-start/tick/ack never execute.
- s25 (2026-11-25): `$0FE4` write scan — no post-init ack exists.
- s26 (2026-11-25): path (a) reference cosim — superzazu is CORRECT.
- s27 (2026-11-25): path-(b) assists insufficient; framework interleave needed.
- s28 (2026-11-25): full-sync + overclock also insufficient.
- s30 (2026-11-25): LOCKSTEP rework implemented (`GENESIS_LOCKSTEP`).
- s31 (2026-11-25): TITLE REACHED in interactive mode (M2 complete).
- s32 (2026-11-25): mode 0→4→8 is automatic boot staging; Start→game is a separate transition.
- s33 (2026-11-26): Start gate localized to $FF05B4 + joy-bit tests.
- s34 (2026-11-26): Start-bit7 tests located in sound routine ($98666/ $9868A), not the title.
- s35 (2026-11-26): title reads processed joy $FF050C/0E (empty), not raw $FF0502/04.
- s36 (2026-11-26): reverted 5B4/mirror assists (ineffective; kept 0FAD/0FC2).
- s37 (2026-11-26): Start-guard hypothesis — main-loop Start poll parked.
- s38 (2026-11-26): title histogram confirms main loop stuck in sound-init.
- s39 (2026-11-26): sound-service ack traced; real blocker = boot wait-for-mode.
- s40 (2026-11-26): corrected wait polarity; main loop parked, only V-int runs.
- s41 (2026-11-26): V-int DOES clear mode; real gate = title dispatcher init flags + edge ordering.
- s42 (2026-11-26): full gate chain mapped; input-frame ordering is the last blocker.
- s43 (2026-11-26): dispatcher-drive attempt; edge lags press ~2 frames — scheduler input alignment needed.
- s44 (2026-11-26): edge is a 1-frame pulse; 40-frame hold + drive + flags still seen=8.
- s45 (2026-11-26): post-V-int co-scheduled drive also seen=8 — assist/drive approach exhausted.
- s46 (2026-11-26): genuine --input-script held Start also fails ⇒ root cause is stalled boot main loop, not input.
- s47 (2026-11-26): reference-game-guided effort — Sonic1 on_post_reset sound seed applied; still stalls.
- s48 (2026-11-26): mode-clear handoff + genuine input also fails; title init never runs.
- s49 (2026-11-26): boot-loop trace — staging runs; title warm-up (5D4→0xF) never completes.
- s50 (2026-11-26): oracle-grounded title assist + pad pipeline fixed; edge forms; dispatcher cadence is the last gap.
- s51 (2026-11-26): ROOT CAUSE — V-int mode-service stubs never recompiled (data-table-only reachability); promoted via...
- s52 (2026-11-26): object-handler promotion TESTED and RULED OUT; built interpreter-coverage diff pipeline; real stall = second...
- s53 (2026-11-26): bus-tap found the REAL root cause — PEA+RTS computed-jump idiom compiled as plain return; engine codegen fix;...
- s54 (2026-11-26): splash object-thread system decoded; splash COMPLETES natively; post-splash spawn seeds a camera object...
- s55 (2026-11-26): spawn chain fully decoded; s54 death-tail misdecode corrected; oracle region truth (web=EU); blocker moved...
- s56 (2026-11-26): VM-stall hypothesis REFUTED; Start gate chain decoded (correct polarities); TITLE_ASSIST fixed; Start...
- s57 (2026-11-26): Start→load route decoded end-to-end; V-int table mapping corrected; dispatcher-retirement assist fix;...
- s58 (2026-11-26): attract/demo state machine decoded; pad-pipeline root cause found and assist-fed; attract-skip reaches the...
- s59 (2026-11-26): cadence determinism PROVEN (s58 starvation claims were measurement artifacts); menu climb+confirm verified...
- s60 (2026-11-26): tap-cap blindness found+fixed (OBJ_TL_ADDRS); US V-int dispatch decoded (flush = pure VDP DMA, NOT head-work...
- s61 (2026-11-27): s60's "mode freeze at 8" was a grep artifact (s60f's own log alternates 4/8 every frame). Real root = the...
- s62 (2026-11-27): gameplay validation. Native reaches mode-10 (menu route) and Start-commit + level staging (Start route), but...
- s63 (2026-11-27): level-load RE. CORRECTS s62: the 142C/13E8 LZ decompressor and the 0A50 header deposit are CORRECT natively;...
- s64 (2026-11-27): US web oracle + level-load RESOLVED. The native port LOADS and PLAYS the level world. Full 134-byte level...
- s65 (2026-11-27): Gameplay-fidelity diagnosis. Native PLAYS the level on the new build (s65l PNG @4500: jump pose, enemy, score...
- s66 (2026-11-27): s65's two headline gaps DISPROVEN as measurement artifacts. Native is playable end-to-end on the wide tap; no...
- s67 (2026-11-27): Phase-locked input scripting + pause validation. Pause freezes gameplay RAM natively; first spawn span aligns...
- s68 (2026-11-27): ROOT CAUSE of the s67 hybrid = TITLE_ASSIST itself. With it OFF, phase-anchored entry is deterministic...
- s69 (2026-11-27): s68's "deterministic entry / gameplay" was a FALSE COMMIT (released START before staging). Corrected entry +...
- s70 (2026-11-27): built a minimal 68k disassembler over the US ROM and decoded the attract/title state machines + all mode...
- s71 (2026-11-27): ISOLATED the minimal play-confirm (START + one DOWN tap) and mirrored it natively (deterministic mode-3 @2854...
- s72 (2026-11-27): s71 mode-3 "play" CORRECTED — 0244=3 is the lab story-crawl (fixed ~3200f, auto-advance, NO button skip);...
- s73 (2026-11-27): s72 blocker RESOLVED as input-script syntax — native horizontal play VALIDATED byte-identical to web-US. The...
- s74 (2026-11-27): gameplay-validation boundaries mapped. Native input/scroll/jump confirmed (s73); progression past the first...
- s75 (2026-11-27): health/lives PINNED via HUD + BCD/death RE; native object-logic divergence discovered (FF0100-01FF empty vs...
- s76 (2026-11-27): object-logic divergence LOCALIZED to the interp-only level-object SPAWN (upstream of dispatcher); gate...
- s77 (2026-11-27): damage routine + object-create PINNED (interp-only); spawn still never invoked natively; no general...
- s78 (2026-11-27): s75/s76 "object-logic divergence" RETRACTED (FF0100-01FF is the 68K stack, not a table); native port...
- s79 (2026-11-27): death/respawn chain PINNED via write-tap writer PCs (no engine change); s75 lives inc/dec labels corrected;...
- s80 (2026-11-27): end-card = death/respawn (NOT exit); forward block at cam 0575; full route still open.
- s81 (2026-11-27): attack buttons RE'd (A=flick/C=burp/DOWN-air=fart boost); blocks 1-2 solved; route to cam 0CAB; second-54FC...
- s82 (2026-11-27): obstacle map + cam-locked probing method; thorn cluster is the true first blocker; death-fade locks input....
- s83 (2026-11-27): WAIT_RAM16_GE opcode; thorns survivable run-through; hurt input-ignore windows + knockback break cam-locked...
- s84 (2026-11-27): slope staircase mapped (wall1 0527 / wall2 0587); s83 "safe block / gap" RETRACTED (it was a death-freeze);...
- s85 (2026-11-27): plat2 enemy cluster CROSSED (flick enemy3 + boost-stomp crested); native route advanced 065F→~0B2x into...
- s86 (2026-11-28): water/bridge CROSSED and level-1 EXIT/scroll-limit (cam 0CAE) REACHED natively; bridge red walker ~0C78...
- s87 (2026-11-28): s86 "level-1 exit / level-complete" RETRACTED — reaching cam 0CAE was a DEATH (bridge red-walker contact),...
- s88 (2026-11-28): s87 cam-wait "anomaly" ROOT-CAUSED (script ordering, NOT an engine bug); bridge red walker KILLED natively...
- s89 (2026-11-28): wall-3-right hazard IDENTIFIED (static red leech trap, world ~1094) and BYPASSED alive (lunge-whiff); trunk-4...
- s90 (2026-11-28): club step + canopy crossed ALIVE (score 1250, both club-walkers flick-killed); stop-and-flick cadence reached...
- s91 (2026-11-28): genuine level-1 exit trigger IDENTIFIED and REPRODUCED natively (HOLD DOWN >=~30f grounded on the FIRST...
- s92 (2026-11-28): flush stall RE: the Z80/SMPS handshake is EXONERATED (with the s91 assist it returns every frame; Z80 SMPS...
- s93 (2026-11-28): SEWERS LOAD + GAMEPLAY VERIFIED. The s92 "demo branch" was an artifact of the assist's own handoff: 0154FC...
- s94 (2026-11-28): SEWERS HUD RESTORED + ROUTE MAP CORRECTED + REPLAY AUTO-PLAY HARDENED. * HUD ROOT CAUSE CORRECTED (s93...
- s95 (2026-11-28): PLAY-INPUT RECORDER + TRACE BAT SHIPPED; SEWERS HUD GATE ROOT CAUSE = 0212 NEVER CLEARS; s94 "HUD ICONS"...
- s96 (2026-11-28): SEWERS CROSSING SOLVED FROM THE USER'S RECORDING AND PROMOTED TO replay-best; HUD BOTTOM-BAR ABSENCE =...
- s97 (2026-11-28): STUCK ATTACK SFX ROOT-CAUSED AND FIXED — THE BOOT_ASSIST DAC-REQUEST RE-SEED RESTARTED PLAYING PCM SAMPLES...
- s98 (2026-11-28): LOAD-WINDOW ASSIST FULLY RETIRED — THE GUEST COMPLETES THE FLUSH LOAD NATIVELY POST-S97; SEWERS HUD-BAR...
- s99 (2026-11-28): A65 = DECOMPRESSED LEVEL-HEADER BYTE (NO LOGIC SETTER); TITLE-INIT VRAM UPLOAD IS 005AE2 GATED BY A65 BIT0;...
- s100 (2026-11-28): EU ATTRACT SELECTOR FULLY RE'd — EARLY-EXIT = DEMO-PLAYER EXIT-TRIGGER COLLISION (0042F6) → 00A070 END-PHASE...
- s101 (2026-11-28): PER-TICK COSIM LOCALIZES THE EU DEMO GAP TO A ~2x PLAYER-INTEGRATION RATE PER V-INT (moving entries idx...
- s102 (2026-11-28): CORRECTS s101 — THE 0286 ENTRY TIMER RATE IS IDENTICAL NATIVE/WEB; THE MISPLAY IS A 2x HORIZONTAL INTEGRATION...
- s103 (2026-11-28): FIRST DIVERGENCE = c286=0x18 (web runs an EXTRA object-coroutine tick native misses); RENDER BLACK CORRECTED...
- s104 (2026-11-28): COROUTINE ARCHITECTURE FULLY MAPPED; MISPLAY = NATIVE ACCEL-LOOP UNDERRUN (1.33 vs web 2 passes/iter) →...
- s105 (2026-11-28): s104's "ACCEL UNDERRUN" RETRACTED — NO PASS-RATE GAP (both sides 1 accel pass/iter, +0020/iter to 0600 cap)....
- s106 (2026-11-28): s105 HYBRID-ATTRACT-PACING SUSPECT RETRACTED — POST-BOOT ITERATION RATES ARE IDENTICAL; THE DIVERGENCE IS A...
- s107 (2026-11-28): s106 Z80-BUS-ARBITRATION ROOT RETRACTED — THE Z80 IS EXONERATED FOR BOOT LENGTH; THE +3/+7 OFFSET IS 68K-SIDE...
- s108 (2026-11-29): boot exact-cycle accounting — +3 localized to VDP data-write pacing (W=6 closes boot to oracle f20 exactly);...
- s109 (2026-11-29): W=6 ADOPTED as US default boot pacing — s108 "adoption blocked" CORRECTED (census artifact + absolute-tail...
- s110 (2026-11-29): boot-only lockstep ADOPTED as US default scheduler (0286 span 79-80 vs full-64 75-76, web 83; boot f20 kept);...
- s111 (2026-11-29): EU residual RE-LOCALIZED under s110 defaults — mid-demo STALL (+13 iters), not early-exit; slip census shows...
- s112 (2026-11-29): raster DMA-freeze debt absorption REWORK built + measured — closes ~4/13 EU lead iters, NOT the slip...
- s113 (2026-11-29): phase-match PROVEN (demo schedule idx identical in 0286; wall delta = boot jitter + web slips); per-tick gap...
- s114 (2026-11-29): force-interp stall ROOT-CAUSED + FIXED (handler ROM-only guard vs RAM helper); tier promotion EXONERATED; PRM...
- s115 (2026-11-29): EU tail census — phase-match extends to 0286=0231, then Δ1 decel seed → walk misphase → early-exit; excursion...
- s116 (2026-11-29): Δ1 seed root-caused to a MISSED demo brake pass @iter 0018 (attract interp timing, NOT a dispatch gap);...
- s117 (2026-11-29): single-policy interp fallback (nominal model for untabled PCs) adopted, regression-free; REFUTES s116...
- s118 (2026-11-29): the 0286 cadence jitter IS the 014AF0 interp excursion (seeding steadies it to web's 2 frames/iter); but...
- s119 (2026-11-29): declared coroutine-resume aliases implemented and trialed — the whole 014AF0 coroutine emits (0 true-miss,...
- s120 (2026-11-29): drain-level loose-return re-dispatch implemented (g_loose_return) — regression-free but the alias trial STILL...
- s121 (2026-11-29): split-carry PEA+RTS root cause FOUND + FIXED — the 84-pair alias trial is now strict-clean and the coroutine...
- s122 (2026-11-29): cost-model DECISION (user) — keep the clean-room nominal model, web = PHASE-matched oracle; GPGX...
- s123 (2026-11-29): BOOT_ASSIST RETIRED as default — the s26 circular 68K↔Z80 startup handshake is resolved GUEST-DRIVEN by the...
- s124 (2026-11-29): M3 audio fidelity pipeline live; FM idle DC root-caused (ymfm ladder bias) and AC-coupled out; boot-aligned...
- s125 (2026-11-29): TITLE_ASSIST dead code DELETED; spectral cosim live (bandCorr 0.967–0.996, peaks ±2 Hz); attack residual...
- s126 (2026-11-29): M3 RAM map COMPLETE — player_object / level_modes / plc_pending pinned from gameplay-phase RAM diffs; config...
- s127 (2026-11-29): M5 kickoff — Linux/Steam Deck portability audit + recipe; WSL Ubuntu installed (activation pending user...
- s128 (2026-11-29): M5 Linux build VERIFIED end-to-end (WSL2 Ubuntu, gcc 15) — headless parity EXACT both regions;...
- s129 (2026-11-29): Deck PREBUILT path — WSL binaries' symbol floor verified below SteamOS; Deck-ready tarball packaged.
- s130 (2026-11-29): releases hosted PRIVATE (user decision); bloodborne_pc precedent analyzed; interpreter build = public-safe...
- s131 (2026-11-29): GUI launcher PLANNED alongside engine-only build (user directive) — public-safe playable package.
- s132 (2026-11-29): USER Deck test — US perfect; EU black-screen root-caused to s51 V-int stub seeds 8 bytes early; corrected (EU...
- s133 (2026-11-29): USER re-test — EU visual/playability VERIFIED (PC + Deck: Level 1 → sewers → Level 1 → Level 2); EU audio...
- s134 (2026-11-29): USER confirms EU audio fix (v0.1.2, PC + Deck) — item 1 CLOSED. Item 1b attract "black background" RESOLVED...
- s135 (2026-11-29): item 2 first step — PUBLIC-SAFE ENGINE-ONLY INTERPRETER BUILD (BoogermanEngine) implemented + VERIFIED Win +...
- s136 (2026-11-29): item 2 GUI launcher DONE — clean-room SDL2 launcher UI in the engine-only build, VERIFIED Win + Linux; engine...
- s137 (2026-11-29): item 2 public packaging DONE — public-safe package built + verified; a fresh PUBLIC clone builds and plays...
- s138 (2026-11-30): ROADMAP restructure (Milestones / Sessions / Next Work) + M6 stage-1 widescreen — off byte-identical, on...
- s139 (2026-11-30): M6 stage 2a — guest-side actor draw-cull widening via [[widescreen_site]] (hybrid) + interpreter...
- s140 (2026-11-30): M6 stage 2b (camera-bound half) — scroll-camera clamp widening via addimm/subreg + new submem core kind; off...
- s141 (2026-11-30): M6 stage 2c (BG half) — host-side GameVideo adapter + full meta-tile RE + probe self-check harness; margin...
- s142 (2026-11-30): M6 stage 2d — BG upload phase CLOSED, margin synthesis DEFAULT ON; off byte-identical, on guest-exact,...
- s143 (2026-11-30): public release v0.3.0 (user-approved) — public-safe engine + launcher with M6 widescreen (s138–s142).
- s144 (2026-11-30): M6 stage 2e — high-refresh presentation adapter; widescreen kept opt-in + labelled EXPERIMENTAL after user...
- s145 (2026-11-30): M6 stage 2c — internal-res HD redraws exposed (launcher HD REDRAW row); framework raster-job GPU path...
- s146 (2026-12-01): public release v0.4.0 (user-approved) — public-safe engine + launcher with HD REDRAW (s145), high-refresh...
- s147 (2026-12-01): M6 stage 2d deferred widescreen polish — true 16:9 canvas + margin-continuity root cause; EXPERIMENTAL...
- s148 (2026-12-01): M7 easy items — launcher SAVES management + CHEATS; WS end-of-map flicker/shake documented and DEFERRED...
- s149 (2026-12-01): docs/harness/report-protocol restructure — ROADMAP split, canonical battery + ANCHORS, HARNESS/FEEDBACK/QWEN...
- s150 (2026-12-01): F-005 cheat fix — s148 word pins zeroed byte fields (lives HUD x0 / ammo 0); true health = cape counter FF1A3E; v0.5.1 PUBLISHED...
- s151 (2026-12-01): F-006 throw/burp split — 4-knob CHEATS (LIVES/HEALTH/THROWS/BURPS); real burp pin = C-attack charge meter FF023E; v0.5.2 PUBLISHED...
- s152 (2026-12-01): M7c LEVEL SELECT — launcher over the 25 password-table resume points; engine title injection = guest password-match state; hybrid codegen drift found PRE-EXISTING.
- s153 (2026-12-01): public v0.5.3 PUBLISHED — M7c level select assets; fresh no-dumps clone census EXACT Win+Linux.
- s154 (2026-12-01): F-007 LEVEL SELECT fix — START confirms the launcher row; injection re-asserts mode/commit bits to win the START-at-title race; clean playable build standing rule (playable/).
- s155 (2026-12-02): F-007 residual — main-menu START was hardcoded to PLAY (highlight LEVEL SELECT + START = normal boot); menu START now activates the row like A; supersedes s154 "fixed".
- s156 (2026-12-02): F-007 true root cause — level only loaded at the ~34s title so players quit first; injection moved to boot (~f300), level loads ~f335 skipping boot/title/intro; supersedes s154/s155 "fixed".
- s157 (2026-12-02): F-007 reload loop — s156 unbounded re-assert re-committed most levels every ~217f; bounded to ~60f, all 25 modes stable; battery level-select-no-reload-loop.
- s158 (2026-12-02): M7c level labels (world+level from ROM intro-card table) in progression order; public v0.6.0 released (extracted-asset census EXACT Win+Linux).
- s159 (2026-12-02): framework VENDORED in-tree — submodules + carrier diffs retired; trimmed snapshot at public bases, PolyForm NC LICENSE + NOTICE.md attribution; keep-set verified == base+diffs before conversion; Win 40/40 + Linux 33/33, off byte-identical both platforms.
- s160 (2026-12-04): M7 d/e co-op RESEARCH RECEIPT (docs only, no code) — the guest already polls BOTH pads every VBlank (US 004DF0→006D60: 0502=P1/0504=P2 held, 0508/050A prev, 050C/050E change masks; RAM_MAP joy block corrected), host P2 plumbing is complete but gated off (logical_players=1 ⇒ no second gamepad; p2->device=NONE; launcher CONTROLS P1-only), 32,710 B free ROM at 03003A, hybrid cannot use instruction_hook (interp-only) ⇒ ROM mods need a patched-ROM profile; netplay facade vendored, recomp-net (MIT) + lobby backend absent, adapter has no rb_state_save/load. User decision: M7d = COMPANION OBJECT only (shared-input merge rejected), M7e = LAN/direct-IP only. Next Work 3d/3e restaged.
- s161 (2026-12-04): M7d d1 P2 liveness (host-side, NO guest mod) — engine logical_players=2 + [coop] mode gate (OFF forces P2 device NONE, COMPANION enables it); launcher CO-OP row (menu idx7, QUIT→8) + CONTROLS P1/P2 page; coop-p2.input proves P2 edges land in FF0504/050A/050E (rising-edge change mask, s160 "XOR press+release" note SUPERSEDED); co-op OFF and ON-with-no-P2-input census+f13000 hash unchanged Win+Linux; hybrid profiles untouched (logical_players=1).
- s162 (2026-12-04): standing harness workflow (DOCS ONLY, no code/build/battery) — run the regression battery as a background shell + END THE TURN (notification-driven), never sleep-poll; HARNESS §3 + QWEN.md quick-ref pointer. Token cost is the polling, not the harness; cheaper-subagent delegation judged marginal (privacy override ⇒ paid only, drift verdict needs judgment, keep CHECK lines/hash in main transcript).
- s163 (2026-12-04): M7d d2 COMPANION prototype (engine, US) — injected 68K cave $03003C (new self-tested assembler tools/s163-asm68k.py) patched over $000776; companion = real guest chain object via create $002CDA gated on 120 settled gameplay frames; P2→impulse host hook $000776 + guest integration $002752; render hook $000782 inserts SAT entry 76 into the VDP sprite link chain. RE CORRECTIONS: $FF0AAA=spawn table (not render), sprites=SAT mirror $FF146E, allocator $002E30/create $002CDA/dispatcher $0031B2, $FF02BC=VRAM-tile bitmap, coll X/Y swapped in s126. Fixed: cave JMP→RTS stack leak, arena-churn spawn crash, SAT self-loop crash, case-insensitive nohalt check. Win 55/51 PASS (4 pre-existing hybrid FAILs) + Linux 41/41 ALL PASS; OFF f13000 hash 85BE2764… EXACT both; s161 full-route ON hash anchor RETIRED (coop ON in-level is a mod).
- s164 (2026-12-09): M7d d3a companion field inits (cave spawn sets hit-category ctx+$2C=1 + health ctx+$30=5, gate verified) + contact-destroy findings (contact = instant destroy via $32D8/$32F6 zero-fill; damage pipeline $3744 never fires — victim table P1-addressed); probes s164-d3-hit.input + v5 discriminator.
- s165 (2026-12-16): M7d d3 contact-destroy ATTRIBUTED+FIXED — camera-cull sweep $305E reloads off-view companion resume from the def table via garbage ctx+$E -> stray control -> destroy tail $A486 -> arena zero-fill -> HALT PC=0; cave pins ctx+$8 bit6 (guest cull-skip); probe CLEAN 9001f; s164 blemish corrections; Win 51/55 + Linux 41/41.
- s166 (2026-12-17): M7d d3b host-side damage reaction (Option A, user-approved) — threat scan (live chain, cat!=0, hp>0, Chebyshev<=28px), hp−1 + 64-call invuln flicker, KO->90->respawn beside player; guest hit system P1-addressed end-to-end => guest-code resume CLOSED; probe-proven (natural hit 5→4 threat FF1A66, KO/respawn +90 exact); +4 checks/platform; Win 55/59 + Linux 45/45.
- s167 (2026-12-17): co-op play-test feedback triage (DOCS ONLY, no code/build/battery) — icon-like companion = intentional s163 placeholder art (F-008); no platform collision = unimplemented d2 floor clamp at FF0A5A (F-009); d4 restaged: tile collision + dedicated art first, then camera leash + transition lifecycle; index lines backfilled s164–s166.

## Log

- **M2 — native boot. DONE (2026-11-25, session 16): BOTH EU and US reach the
  authentic title screen natively** (with the boot accommodations below).
  VS2022 Build Tools + Windows 10 SDK 22621 installed (winget; the VS
  `setup.exe modify` path failed with 5007, standalone SDK winget package
  worked). SDL2 2.28.5 VC devel is **vendored by the framework** at
  `segagenesisrecomp/runner/external/SDL2/SDL2-2.28.5/` (no download needed).
  `native/CMakeLists.txt` + `game/boogerman_spec.c` build
  `native/build/Release/BoogermanRecomp.exe` (MSVC, 32 generated shards).
  Headless capture run exits 0 and writes real frames:
  `native/captures/frame_000000.png` = the authentic PAL/SECAM warning screen
  rendered by the clean-room VDP from recompiled C.
  Evidence files after a 7200-frame session: **0 dispatch misses, 0 tier-3
  floor entries** — all executed code was statically materialized.
  **Blocker (localized 2026-11-25):** guest halts at `$000436` (`60FE` =
  `bra.s *`) with `imask=7`; VBlank counter `$FF0288` never increments.
  Evidence gathered with the framework's own debug server (`debug.ini` next
  to the exe enables it; port 4400):
  - `rdb_insn_break`/`rdb_step_insn` park at exact PCs; `rdb_dump` bus ring
    (with `rdb_range` filters) shows the last guest accesses are the JSR
    pushes of the region-string routine (`$3DC-$434`), then nothing: the
    halt loop makes no bus accesses.
  - `GENESIS_FORCE_INTERP=1` (full Tier-3 interpreter, same runtime) stalls
    identically ⇒ **not a native-codegen bug**; runtime/environment or
    boot-path divergence.
  - `GENESIS_STRICT_JSR_STACK=1` clean ⇒ no return-address corruption.
  - Dispatch misses / tier-3 floor entries: 0 ⇒ all dispatches materialized.
  - ROM immediates verified (`46FC 2700` at `$298/$310`) ⇒ decoder correct.
  - The interrupt unmask is `ANDI #$F8FF,SR` at **`$000702`**, inside a
    post-boot init block (`$6xx`) that also clears `$FF0516` and programs
    VDP regs. Our boot never executes that block: it goes reset →
    region-string routine → halt. Working hypothesis: `$436` is a deliberate
    main-thread halt (VBlank-driven state machine takes over), and the boot
    is supposed to pass the `$6xx` init (which unmasks) FIRST; a wrong branch
    in `$210-$3DC` (TMSS/IO reads `$A10008/$A1000C/$A1000D` are the prime
    suspects) skips it.
  - **Z80 state at halt (2026-11-25): `z80_state` → `reset_held:1`,
    `bus_requested:0`, PC=12** — the Z80 driver IS uploaded to `$A00000`
    (bytes verified) but the Z80 never leaves reset, so the sound-driver
    handshake never completes. Web oracle at frame 3 is still inside the
    bus-grant/upload phase (`A0=$A00026` cursor, `A1=$A11100`), i.e. native
    races through boot waits that web honors. Framework reset polarity is
    correct (`$A11200` bit8=1 → running, genesis_bus.c:501); the release
    write simply never happens with the right value on the native path.
    Register-save area `$FFFF16F8` is zero in BOTH at f3 (ruled out).
- **Session 3 (2026-11-25) corrections and new evidence:**
  * Silent build failure found: adding fields to `GenesisBus` tripped
    `rb_state.c` `_Static_assert` size guards, so every build after the
    bus-ack patch FAILED and probes were talking to a stale exe. Asserts
    updated (24688 / 90600); engine changes saved as
    `patches/segagenesisrecomp/0001-boogerman-bus-ack-boot-trace.patch`.
    **Always verify the link line, not just exit code of a piped build.**
  * `GEN_DEV_TRACE=1` + `SND_TRACE_START_FRAME 0` + `snd_dump` cmd give a
    boot bus/reset ring: with the ack patch the `$25A` grant wait now
    spins ~70k cycles as designed, upload proceeds, second reset pulse
    happens — then `RESET_OFF=0` forever and **zero Z80 writes**.
  * Tier-4 insn breaks need the generated C regenerated with
    `--reverse-debug` (build helper caches; touch game.toml to force).
    `rdb_get_state` is the rich probe (parked PC/SR/D/A/stack).
  * **True crash mechanism: guest PC is literally 0** — an exception loop
    executing the vector table (imask 7, no bus activity). Not a halt at
    `$436`. Register evidence: native `A6=0` vs web `A6=$FFFF16F8`;
    save area `$FF16F8` zero; the movem restore at `$294` loads zeros,
    later writes through `(A1=0)` bus-error into the PC-0 loop.
  * ROM `$240-$244` genuinely sets A6=0/USP=0 (`moveq #0,d0; move.l d0,a6;
    move.l a6,usp`), so A6 must be re-established by a later lea before
    the movem save at `$250`; the divergence lives in the `$244-$294`
    save/restore window (decoder or movem semantics suspect; interpreter
    shares the decoder, which is why it crashes identically).
- **Session 4 (2026-11-25) corrections:**
  * PAL timing engine patch landed: header region byte ($1F0) selects
    312-line raster + 49.7015 Hz pacer + PAL VBlank threshold
    (`g_genesis_pal`, genesis_machine.c/h, main.c). Verified live:
    `[region] header=E -> PAL timing`, pacer 49.7015.
  * **The "PC=0 exception loop" theory was WRONG**: `get_registers`/
    `rdb_get_state` PC is untracked in native builds; `crash_trail` shows
    656k blocks all at **$000436** — the guest halts in the region-check
    failure path (`bra.s *`), exactly as first concluded.
  * **Tier-4 `rdb_insn_break`/`rdb_step_insn` park the ORACLE only**, not
    native execution — all "break never fired ⇒ code never executes"
    conclusions were artifacts. Use `rdb_dump` bus ring + `crash_trail`
    for native truth.
  * Bus ring at halt: last writes are JSR pushes from `$3DC`/`$420` into
    func_000438 (conversion) ⇒ region routine DOES execute; but the
    message buffer at `$FF0484` is all zero at halt ⇒ the conversion
    wrote elsewhere ⇒ **A2 (destination) diverges inside the region
    routine**. Web at frame 3 hasn't reached the routine yet (buffers
    zero there too) — phase-matched comparison still needed.
- **Session 5 (2026-11-25) corrections:**
  * The "$FF0484 message buffer empty ⇒ conversion wrote elsewhere"
    hypothesis was WRONG for both sides: the boot fill-loop
    (`dbra d6`, d6=$3FFF → 16384 longs = one full 64 KB work-RAM wrap)
    zeroes ALL work RAM in web AND native; empty buffers at $472-$4B2
    are expected at every web frame scanned (6/10/16/24/40).
  * Web f3/f6 register snapshots are POST-boot (web boot completes in
    ~1 frame; native boot with the ack patch takes ~3): web f3
    PC=$26C-readings and f6 PC=$E3E are gameplay-init phases, not the
    boot movem moment. Phase-matched comparison needs web frames 1-2.
  * `GENESIS_BUS_ACK_CYCLES=0` (stock immediate grant) + PAL timing
    STILL halts at $436 ⇒ the ack patch is not the cause; the divergence
    is in the region-routine translation or bus/VDP modeling,
    independent of bus-grant timing.
- **Session 6 (2026-11-25): US profile wired; new failure subsystem.**
  * User supplied `Boogerman (U) [!].gen` (verified: checksum 8BD9,
    CRC32 1A7A2BEC, SHA-1 bb1d23ca…, region U, IRQ4=$6BDE). Two profiles
    now build side by side: `profiles/eu`, `profiles/us`, targets
    `BoogermanRecomp_eu.exe` / `_us.exe`, launchers `-EU.bat` / `-US.bat`.
  * **Entry/IRQ must use `recomp_call_addr()`** (owns a dispatch frame);
    direct `func_XXXXXX()` calls abort exit 2 on any recompiled tail call.
    Both specs fixed.
  * US boots PAST the region check (EU's $436 halt is region-specific).
    US dies at frame ~20 in the **Z80 sound-driver handshake**: 68K polls
    `$A00FAC` while `busreq=1, reset_off=1`, Z80 halted (`$0D60`/`$10A5`);
    no-progress fallback answers $00; then V-int handler runs ~9 frames
    → IRQ-DEBT crash probe. With ack=0 (stock grant) it AVs (0xC0000005)
    even earlier; with ack=70000 non-service-aware it spun ~659 frames.
  * Ack patch made **service-aware** (grant immediately inside
    `g_native_register_budget.in_vblank_service`, latency only in
    scheduled chunks) — removed the infinite service spin.
- **Session 7 (2026-11-25): Z80 concurrency model fixed; US boot 20→110.**
  * Root cause of the frame-20 IRQ-DEBT: the scheduler slices the Z80 per
    scanline and (inside atomic V-int service) only advanced it on
    Z80-domain bus accesses, so a boot sound-init handler that polls a Z80
    flag starved the Z80. Fixes (engine patch `0001-…patch`):
    - bus-request edge syncs the Z80 across the release window
      (`genesis_bus.c`); `GENESIS_Z80_BUS_QUANTUM` models the
      finish-current-instruction latency (default 0).
    - `machine_z80_sync_to` asserts EVERY periodic Z80 vblank IRQ the
      requested time crosses (multi-frame atomic handler), replacing the
      one-frame cap (`s_z80_irq_frame`).
    - `z80_sync_for_68k_access` (glue.c) advances the Z80 on EVERY 68K bus
      access during service (true CPU parallelism), not just Z80-domain.
    - bus-ack default window 70000→1500 master (real HW grant is a few µs;
      70000 inflated every poll and starved the Z80).
  * Verified the uploaded Z80 driver image is byte-identical to ROM
    `$98D54..+$1400` (only runtime data differs) — upload is NOT corrupt.
    The driver is fully polling-driven (iff1 stays 0; the only `ei` is the
    `$0038` stub), so interrupts are not the blocker.
  * With these, US boot passes the early handshakes and reaches ~frame 110
    (was 20). Remaining blocker: a later command-ack loop (`$98D2A` waits
    `$A00FE4`==0) that no timing config completes — a superzazu-vs-driver
    interaction in the FM-init/DAC loop (`$0D2F-$0D7F`, `$174C`), i.e.
    genuine per-game Z80 RE (M3), not starvation.
  * Debug tooling: `tools/run-us-trace.ps1` (frames/quantum/interleave/
    sync-trace knobs), `tools/probe-us-z80.ps1` (live `z80_state` /
    `read_z80_ram` / `snd_dump`). Env-gated `[Z80-TRACE]` ring kept (off by
    default); unconditional probes stripped.
- **Session 8 (2026-11-25): watchdog headroom removes the abort; boot
  completes but display never enables (M3 sound-driver RE confirmed).**
  * The exit-2 was the *instruction watchdog* (20M native insns without
    yield), not a true deadlock. Made both watchdogs env-tunable
    (`GENESIS_WATCHDOG_INSN` / `GENESIS_WATCHDOG_BUS`, glue.c). With
    headroom (400M/100M) and quantum 0, a 900-frame run exits 0 — the boot
    sound-init handler now runs to completion instead of being aborted.
  * Added env-gated `[Z80-INSN]` instruction ring (pc/opcode/A/F/BC/HL,
    dumped at exit) — it shows the Z80 *is* progressing: consuming command
    01, running `$11BE`/`$1230` channel init and draining the `$174C` DAC
    (BC decrementing). So superzazu executes the driver; it is not stuck on
    a bad instruction.
  * BUT `[VBLA] cvblank_fires=0` and 667 no-progress fallbacks: the 68K
    never leaves boot sound-init (`$98D2A`→`$98D52`→`$981F0`), so the
    display stays black and the title is never reached. The Z80 command-ack
    (`$A00FE4`) / DAC-drain handshake still doesn't complete in step with
    the 68K. This is per-game 68K↔Z80 sound-driver protocol RE (M3).
- **Session 9 (2026-11-25): mailbox protocol decoded; 68K boot wait is the
  divergence (not Z80 concurrency).**
  * Added env-gated `[MBOX]` trace (every 68K/Z80 write to `$0FAC/$0FAD/
    $0FE4/$0FE5/$0FC2/$0FAF`) and `GENESIS_Z80_NO_BUS_HALT` test knob.
  * Protocol: the 68K builds its wait pointer `$FF051A` = `$A00000 +
    (z80[$0005]<<8 | z80[$0004])` (`$98134-$98148`); with the driver image
    that is `$A00FAC`. `func_098D24` waits `(A6)==0`. The Z80 DOES clear
    `$0FAC` after every deposit (mailbox trace), so that wait completes.
  * But the Z80 NEVER writes the "started/ack" flag (`$0FE4`), and `$0FAD`
    never receives `$FE` (68K writes 0), so the boot sound-init loop repeats
    forever and `cvblank_fires=0` → display stays black. `NO_BUS_HALT` does
    not help ⇒ the divergence is in the 68K boot's awaited value / the
    Z80's started-flag path, i.e. 68K-side boot RE (M3), not CPU scheduling.
- **Session 10 (2026-11-25): EU region-check FIXED via region-aware $A10001.**
  * The bus returned a fixed version `0x80` (overseas NTSC). EU (PAL) games
    read `$A10001` and halt at `$436` when bit6 (PAL) is clear. Now
    `io_read` returns `0xC0` (PAL) when `g_genesis_pal` (genesis_bus.c).
  * EU now boots PAST the region screen into the SAME sound-init handshake
    as US (trail `$98D2A…$981F0`, no `$436` halt). Both profiles converge on
    the single remaining blocker: the sound-driver "started" flag.
- **Session 11 (2026-11-25): started-flag localized to the $0FAD handshake.**
  * The Z80 writes `$0FAD=$FE` at `$0C95`, but ONLY under the guard
    `c==4` AND `($0FAD)!=0` (`ld a,($0FAD); or a; jr z,$0CC0`). The 68K
    initializes `$0FAD=0`, so the Z80 never sets `$FE` and the boot's
    "started" condition never holds. This is a 68K↔Z80 command-path
    handshake (the `$0FAD` seed value / `c==4` command), not vblank timing.
  * Boot loop after the `$0FAC` ack: `$98D52→$98AC6→$98ACA→$98AE0→$98AF4→
    $98A30→$983CE→$981F0` (re-send command). The awaited "started" flag is
    downstream of the `$0FAD` seed.
- **Session 12 (2026-11-25): boot sound-init timeout-retry protocol fully
  mapped; ack never written by Z80.**
  * `$98AC6`: 68K deposits cmd `01` to `(A6)`=`$A00FAC`. `$98ACA`: reads ack
    at `(A6+56)`=`$A00FE4` → `$FF05BE`. `$98AD4`: reads `$A10001` bit6 (PAL);
    US (NTSC) increments timeout counter D0, EU skips. `$98AE0`: D0 vs
    `$FF0520` (timeout) → `$98AF4` release/retry. `$98ABA`: `$FF054C` nonzero
    → re-deposit. So the boot waits for the Z80 to clear `$A00FE4`.
  * The Z80 NEVER writes `$A00FE4` (=IY`$0F3C`+`$A8`); no `(iy+$A8)` opcode
    exists and no `ei` anywhere (polling-driven). Channel init `$1230`
    terminates (no YM-busy spin). The music-start/ack path simply never
    completes in superzazu. This is the hard M3 core.
- **Session 13 (2026-11-25): NO_BUS_HALT cures Z80 starvation; boot-assist
  knob added; boot still loops before title (user chose boot-assist path).**
  * `GENESIS_Z80_NO_BUS_HALT` (z80_ready ignores busreq) raises Z80 throughput
    ~6× (265k→1.6M cycles/900f) and drops no-progress fallbacks 667→0: the
    cmd-01/DAC handshake now completes cleanly. This is the correct model for
    a polling-driven Z80 during brief arbitration.
  * Added `GENESIS_BOOT_ASSIST` (68K reads of `$0FAC`/`$0FE4` report clear in
    boot window) — had NO effect (the stuck poll isn't those reads); kept as
    a documented knob but the effective lever is NO_BUS_HALT.
  * With NO_BUS_HALT the boot passes sound-init and reaches the checksum
    stage `$1A9A` (frame ~65) but oscillates back to `$98A30` by frame ~158;
    display stays black, `cvblank_fires=0`. A deeper boot-state loop remains.
  * Probe tooling now also dumps `rdb_get_state` + `$FF0500` RAM
    (`tools/probe-us-z80.ps1 -NoBusHalt`).
- **Session 14 (2026-11-25): boot stall = raster-timing detect mismatch.**
  * The `$1A36/$1A9A` loop is a timing/region detect: it writes measured
    D1/D2 to `$FF0216/$FF0218` and compares against expected `$FF0A78/$FF0A7A`.
    Live (NO_BUS_HALT, frame ~68): measured = 21/14, expected = 40/32 → never
    converges → boot loops (oscillates with sound-init) and never enables the
    display. So the remaining M2 blocker is V-int/raster TIMING fidelity, not
    the Z80 mailbox (which NO_BUS_HALT already fixed).
  * Probe `read_memory` needs `addr` as a hex STRING and returns `hex` (fixed
    `tools/probe-us-z80.ps1`); now dumps `$FF0500/$FF0A70/$FF0210`.
- **Session 15 (2026-11-25): oracle diff pins root cause — atomic V-int
  handler starves H-int counters.**
  * Added `tools/web-ram-probe.ps1` (headless-Chrome web 68K RAM dump; NOTE
    web `ram()` is LITTLE-endian, regex must skip `<title>RAMDUMP DONE`).
  * Web (oracle) by frame 120: `vint_routine=8` (game running), `$FF0218=32`
    (detect converged), counters `$FF06D2≈36`, `$FF069A≈288`. Native at the
    same phase: `$FF0216/18=21/14` (not converged), counters ~half.
  * `$FF06D2/$FF069A` are incremented by the game's H-int/V-int handlers. The
    native boot V-int handler runs ATOMICALLY (giant, Z80-bound), so level-4
    H-ints never fire during it and the counters stay low → detect fails.
    VDP H-int counter model (reg10) itself is correct.
  * => The engine must not starve H-ints/main-loop during a long boot V-int
    handler: interleave long V-int service (deliver H-ints between chunks)
    instead of running it atomically. `GENESIS_INTERLEAVE_IRQ` currently only
    applies when parked at WaitForVBlank, not to the boot poll-loop handler.
- **Session 16 (2026-11-25): M2 DONE — both EU and US reach the title.**
  * The session-15 "counters ~half" was a PHASE mismatch (native frame 96 vs
    web frame 120). Normalized per-frame, native V-int/H-int counters advance
    at the SAME rate as the oracle — the boot is just SLOWER, not broken.
  * A 3000-frame run with `GENESIS_Z80_NO_BUS_HALT=1` + watchdog headroom
    (400M/100M) renders the authentic title screen on BOTH profiles
    (`captures-us/long/frame_000003.png`, `captures/long/frame_000003.png`):
    "BOOGERMAN — A PICK AND FLICK ADVENTURE", START, ©1994 Interplay/Sega.
  * The earlier 900-frame runs were simply too short; the detect converges
    slowly (~2000+ frames) because the Z80/handshake runs below hardware rate
    during the atomic boot handler. NO_BUS_HALT lets the polling Z80 finish.
  * Launchers (`BoogermanRecomp-US.bat` / `-EU.bat`) now set NO_BUS_HALT +
    watchdog headroom so a double-click reaches the title. Added knobs:
    `GENESIS_VINT_YIELD`, `GENESIS_Z80_OVERCLOCK` (tested; not required).
  * Remaining for M3/M4: boot is ~40 s to title (timing fidelity — interleave
    the long boot V-int handler / raise Z80 share so it matches the oracle's
    ~100-frame boot), audio correctness, then route validation & Deck build.
- **Session 17 (2026-11-25): M3 RAM-map re-verified; route validation blocked
  on interactive-state fidelity.**
  * US `[ram_layout]` confirmed to inherit EU: `$FF0288` vint_runcount
    (`$004E14`), `$FF0516` vint_routine/game_mode (mode index 0/4/8/10/12…).
    `game_mode` set to `$FF0516` in both game.toml; RAM_MAP.md gained a US
    section. `player_object`/`plc_pending`/`level_modes` still TODO (need
    post-Start gameplay RAM diffs).
  * Route validation (`--script-start 3600 --script-right 3700`, 6000 frames)
    still shows the title: the rendered title is a boot-stage frame, not yet
    the live interactive title loop, so Start is ignored. Interactive
    playability (M4) needs the boot to reach the real title state-machine —
    same timing-fidelity root as boot speed.
  * Added service-sync Z80 overclock scaling (GENESIS_Z80_OVERCLOCK now also
    scales the in-handler sync); tested — does not by itself fix boot rate.
- **Session 18 (2026-11-25): boot-timing fidelity — handler de-giantized;
  remaining slowness is distributed, not one giant handler.**
  * With NO_BUS_HALT the boot V-int handler no longer exceeds one frame (no
    `[IRQ-DEBT]` lines at 300 frames) — the atomic-handler starvation is
    fixed. H-int/V-int counters ($FF06D2/$FF069A) advance at ~oracle rate.
  * Yet boot still ~2000 frames: the detect converges ~200 but later boot
    stages add ~1800 more. `GENESIS_FORCE_INTERP` is SLOWER (black at 950),
    so the recompiled path + NO_BUS_HALT is the better base.
  * => Boot-speed fidelity is a multi-stage cycle-alignment task (cosim vs
    oracle per stage), not a single knob. M2 render-title + M3 RAM map stand;
    interactive title (M4) still gated on reaching the live title state.
- **Session 19 (2026-11-25): per-stage cosim timelines captured.**
  * Added env-gated `[BOOT-TL]` (per V-int: frame, vint_count, pre-handler
    mode `$FF0516`, handler cycles). NOTE: read mode BEFORE the handler
    (it clears `$FF0516`); headless runs need `--capture-out` to advance.
  * Native (internal V-ints): mode0@~18 → mode4@~700 → mode8@~1400, then
    stays 8. Web (gx frames): mode0@vc43 → mode8@vc83. So native needs ~17×
    more V-ints to reach the title mode; each stage ~10× slower.
  * Handler cycles are small (~5.7k) and H-int counters ($FF069A) advance at
    ~oracle rate, so the lag is in the MAIN-LOOP boot state advancement per
    V-int (the detect `$FF0216/18` accrues ~1.7× slower and mode transitions
    ~10× slower), not the V-int handler nor H-int rate.
  * => Next: cosim the main-loop boot routine (the `$1A36/$1A9A` detect and
    the mode-transition code) cycle-by-cycle vs the oracle to find why it
    accrues less per V-int (likely a wait-on-flag that the native scheduler
    satisfies less often).
- **Session 20 (2026-11-25): main-loop cosim — WaitForVBlank NOT detected.**
  * `GENESIS_YIELD_LOG=1` produced an EMPTY yield log over the boot: the
    game fiber never calls `glue_yield_for_vblank`, i.e. the codegen's
    WaitForVBla pattern (Sonic-style poll of vint_runcount) does not match
    Boogerman. So the fiber never parks; the park/interleave/pacing machinery
    that gives oracle cadence never engages, and boot runs on budget-yields
    alone → ~17× slow main-loop advancement.
  * Candidate vblank-wait: `$00616E` reads `$FF0288` but tests bit4 (`&$10`),
    not a counter-change, so it isn't auto-detected. A per-game
    WaitForVBlank/main-loop hook (spec `resume_main_loop_pc` /
    `dispatch_main_loop_pc` or a codegen pattern) is the concrete fix.
- **Session 21 (2026-11-25): yield-hook mechanism confirmed; target non-idiomatic.**
  * The codegen supports `[game] vblank_yield_addr = <func>` (game_config.c:385,
    genesis code_generator.c:5282) to emit `glue_yield_for_vblank` for a chosen
    function; auto-detection only matches the 4-insn idiom
    (move#sr; tst.b; bne self; rts), which Boogerman lacks.
  * Inspected candidates: `$616E` (bit4 poll, mode-dispatch), `func_0062E4/AE/B4/BA`
    (VDP DMA cmd writes), `func_00169C` (OR-flag into `$FF0684`) — none is the
    WaitForVBlank. The boot main loop is a mode-dispatch chain with tail calls
    (`func_0018FC…`), so the wait is embedded, not a standalone idiom.
  * => Wiring the hook requires locating Boogerman's embedded vblank wait
    (e.g. a function/PC histogram at the live title state), a focused RE task.
    Until then M4 interactivity remains gated; M2 render-title + M3 RAM map stand.
- **Session 22 (2026-11-25): histogram pins a 68K↔Z80 protocol deadlock.**
  * Added `tools/probe-func-histogram.ps1` (samples rdb func at title). Peak =
    `$098A30`/`$0981FC` (sound-init bus handshake), NOT a title main loop — the
    rendered title is a boot-stage background; the game never leaves sound-init.
  * Overclock 64 does NOT move the peak ⇒ not Z80-speed-bound. Live Z80 state:
    PC=$101A (main loop idle, waiting for a command at `$0FAC`), reset_held=0,
    bus_requested=1. So the Z80 consumed cmd-01 and returned to idle, but the
    68K still waits for the `$0FE4` ack ⇒ deadlock.
  * The ack is written only by the DAC-stop routine (`$1788`) when the DAC
    drains; that tick never runs because the Z80 is idle and iff1=0 (no IRQ
    tick). => The cmd-01 handler must write the ack itself; focused sound-
    driver RE (why `$11BE/$1230` doesn't reach the ack) is the next step.
- **Session 23 (2026-11-25): BOOT_ASSIST window extended (16–4000) — no effect.**
  * Overriding 68K reads of `$0FE4`/`$0FAC` to 0 across the whole boot does NOT
    move the histogram off `$098A30` ⇒ the spin is an OUTER retry on a 68K RAM
    flag (e.g. `$FF054C`), whose success depends on the Z80 reaching the ack
    via a path that never executes — not a simple Z80-RAM poll.
  * => Next: cycle-accurate Z80 trace of cmd-01 (`$10A7→$11BE→$1230`) to the
    ack (`$1788`), and of the 68K outer retry condition, to find the exact
    missing write. This is a dedicated sound-driver RE effort.
- **Session 24 (2026-11-25): key-PC tally — DAC-start/tick/ack never execute.**
  * Added `[Z80-KEY]` PC tally to the insn trace. Over 300 frames:
    `$1017`(cmd poll)×119857, `$10A7`/`$11BE`(cmd01)×227, `$1230`(chan init)×1362,
    `$174C`(DAC phase)×62690, but `$16E0`(DAC start)×0, `$10B4`(vblank tick)×0,
    `$1788`(ack)×0, `$0C95`×0, `$0038`(IRQ)×1.
  * `$174C` is a fractional DAC drain (`add a,e; ret nc` — only carries decrement
    BC); with the DAC never started (`$16E0`×0) the phase never carries, BC never
    reaches 0, `$1788` never writes the `$0FE4` ack ⇒ 68K waits forever.
  * cmd-01 initializes channels but never produces the ack; the DAC-start trigger
    (`$0FC2`/`$16E0`) and the vblank tick (`$10B4`, needs `$0FAD=$FE`) never fire.
    => Find what starts the DAC on real HW (the 68K's next command after init, or
    the Z80 init's ack path) — the missing link in the boot handshake.
- **Session 25 (2026-11-25): `$0FE4` write scan — no post-init ack exists.**
  * Scanned the driver for `ld ($0FE4),a`: only `$16E0` (set `$FF`, DAC start) and
    `$1788` (clear, DAC stop). There is NO "ack after cmd-01 init" write. So the
    68K's boot wait cannot be satisfied by init alone; it expects the DAC/music
    tick to run (which needs `$0FC2`/`$0FAD` set), and those triggers never fire
    natively. `$0FC2` is only CLEARED by the Z80 (`$1740`); it is SET by the 68K
    (via `$A00FC2`), which never happens because the 68K is stuck earlier.
  * => The boot is a circular 68K↔Z80 startup that resolves on real HW via correct
    concurrent timing; native scheduling breaks the cycle. Two viable paths:
    (a) reference-Z80 cosim to find the exact divergent step, or (b) a documented
    per-game boot accommodation that breaks the cycle (skip the boot sound wait).
- **Session 26 (2026-11-25): path (a) reference cosim — superzazu is CORRECT.**
  * Added `tools/z80_ref_test.c` (runs the uploaded driver in superzazu with a
    faithful bus stub + correct 68K stimuli). With `$0FC2=1`/`$0FAD=$FE` issued
    after cmd-01, superzazu runs `$16E0`(DAC start)×1, `$10B4`(tick)×1 and CLEARS
    the ack `$0FE4=0` (at `$178D`). ⇒ the Z80 core executes the driver correctly.
  * => The defect is on the NATIVE 68K side: it never issues the post-init
    DAC-start (`$0FC2`) / vblank (`$0FAD=$FE`, via cmd-04 `$0C95`) stimuli because
    it stalls in the sound-init wait first. The boot wait-pointer (`$FF051A` from
    z80[$0004/5]) / sequence differs from real HW.
  * Path (b) (documented boot accommodation) remains the backup to reach the
    interactive title without full 68K sequence fidelity.
- **Session 27 (2026-11-25): path-(b) assists insufficient; framework interleave needed.**
  * Implemented path-(b) accommodations (env `GENESIS_BOOT_ASSIST`): supply
    `$0FC2=1`/`$0FAD=$FE` on cmd-consume; lengthen `$FF0520` timeout; clear
    `$FF054C` retry. NONE moves the histogram off `$098A30` (inner bus-arbitration
    wait on the DAC ack). The Z80 DAC drain is too slow under the native
    per-line/per-bus-access scheduler, so the ack never lands within the wait.
  * => Per-game knobs are exhausted. Interactive native boot requires a
    FRAMEWORK-level cycle-accurate 68K/Z80 interleave (run the Z80 concurrently
    per 68K instruction during the boot handler), a dedicated engine effort.
    Path (b) remains documented; the web port is the playable deliverable meanwhile.
- **Session 28 (2026-11-25): full-sync + overclock also insufficient.**
  * Added `GENESIS_Z80_FULL_SYNC` (sync Z80 on every 68K bus access in the main
    loop too) and tested with overclock 64. Histogram still pinned at
    `$098A30`/`$0981FC`. Live Z80: idle main loop, shadow BC=0 (DAC never started),
    bus_requested=1. Wait pointer `$FF051A`=`$A00FAC`.
  * => No Z80 scheduling knob resolves it; the 68K sound-init state machine and
    the Z80 handshake require a cycle-accurate concurrent scheduler (per-instruction
    interleave), a dedicated engine rework. M2 render-title + M3 RAM map stand.
  * Also tested `--pacing=accurate` (CYCLE_ACCURATE wall-frame V-int guarantee) +
    full-sync: still pinned at `$098A30`. The 68K deposits cmd-01 under busreq and
    waits `$0FAC==0`; the Z80 (halted under busreq) never consumes within the wait.
    The release/consume window ordering is the crux — a per-instruction lockstep of
    the two CPUs during the handshake is the required engine change.
- **Session 30 (2026-11-25): LOCKSTEP rework implemented (`GENESIS_LOCKSTEP`).**
  * machine_run_frame_ex now interleaves 64-cycle 68K sub-chunks with a Z80 sync
    after each (env-gated), giving true concurrency inside tight handshake loops.
  * Verified under lockstep+full-sync: Z80 runs concurrently, mailboxes clear
    (`$0FAC=0`,`$0FE4=0`), Z80 idle at `$1009`. BUT the 68K still spins at
    `$098A30`/`$981FC` = the bus-ACK wait (`$981F0` reads `$A11100` bit0). So the
    remaining stall is the busreq/ack semantics under NO_BUS_HALT, not Z80 speed.
  * => Next: reconcile z80_busreq_word (ack) with NO_BUS_HALT so the 68K's
    request/ack/release handshake completes; the ack window / busreq reporting is
    the last mismatch. M2 render-title + M3 RAM map stand; web remains playable.
- **Session 31 (2026-11-25): TITLE REACHED in interactive mode (M2 complete).**
  * The missing link was the Z80 vblank flag `$0FAD=$FE` + DAC request `$0FC2`,
    which the stalled 68K never issues. BOOT_ASSIST now supplies them each V-int
    (glue.c), breaking the circular handshake. Combined with LOCKSTEP + FULL_SYNC
    + NO_BUS_HALT + immediate-ack, the boot advances mode 0→4→8 and renders the
    authentic BOOGERMAN title (logo/START/©1994 Interplay/Sega) by ~1500-1750f.
  * Launchers (US/EU .bat) now set the full working combo. Evidence:
    `captures-us/adv2/frame_000001.png`, `captures-us/play/frame_000001.png`.
  * Remaining for full playability: Start@1900 did not yet leave the title
    (input/title-transition gap) — next step. Boot is ~1500f (~25s); speed later.
- **Session 32 (2026-11-25): mode 0→4→8 is automatic boot staging; Start→game
  is a separate transition.**
  * The `$FF0516=4` ($79E) and `=8` ($7DE) writes are unconditional within their
    handlers (after JSRs), so the title (mode 8) is reached without Start. Start
    must trigger a further mode change in the mode-8 routine; held Start via TCP
    (`tools/probe-start.ps1`) still left the title ⇒ the mode-8 Start detection /
    joy-RAM update is the next RE gap.
- **Session 33 (2026-11-26): Start gate localized to $FF05B4 + joy-bit tests.**
  * Joy RAM = $FF0502 (held) / $FF0504 (pressed); under held Start $FF0502=0x0080
    (Start sampled correctly). Title mode stays 8. `tools/probe-joy.ps1` added.
  * Title Start accept requires 0 < $FF05B4 < 0x66 (attract timer); it stalls at 0
    natively. BOOT_ASSIST now holds $FF05B4=0x30 (glue.c) to open the gate; held
    Start still left the title ⇒ the joy-bit7 → game-init ($6424, mode=$10) branch
    is the remaining trace. The $61xx branch is a level-select (bits0/1), not Start.
- **Session 34 (2026-11-26): Start-bit7 tests located in sound routine ($98666/
  $9868A), not the title.** The title→game transition is the mode=$10 write at
  $6424 (part08), guarded by the joy Start edge ($FF0504 bit7). Held Start sets
  $FF0502 bit7 but the pressed-edge/title branch still doesn't fire ⇒ next: trace
  the title routine's $FF0504 bit7 read → $6424 call, and the pad pressed-edge
  computation (part02:1801 / part21:231).
- **Session 35 (2026-11-26): title reads processed joy $FF050C/0E (empty), not raw
  $FF0502/04.** Title Start branch = $628E read $FF050C|$FF050E, &$90, → func_0063DE
  (game-init). Raw P1 joy $FF0502=0x80 under Start but $FF050C/0E=0 ⇒ the processed-joy
  routine (part11:233/291, func_0058xx) isn't populating them. BOOT_ASSIST mirrors raw
  into $FF050C/0E + holds $FF05B4=0x30; still no transition (part11 likely overwrites
  back to 0). Next: make the part11 joy-processing routine read the correct raw pad /
  run each frame, so $FF050C/0E carry Start.
- **Session 36 (2026-11-26): reverted 5B4/mirror assists (ineffective; kept 0FAD/0FC2).**
  * Start@1600 (title up, natural mode-8 staging) still shows title ⇒ the title's
    Start branch ($628E read $FF050C|$FF050E &$90 → func_0063DE) is not firing even
    with raw joy present. The pressed-edge ($FF050C) is 0 except on the press frame;
    the title must sample it that frame. Remaining: verify the part11 edge computation
    runs on the press frame and the title samples $FF050C in mode 8 (ordering/gate).
  * M2 (native renders authentic title) stands; boot ~1500f. Start→game is the last gap.
- **Session 37 (2026-11-26): Start-guard hypothesis — main-loop Start poll parked.**
  * Title renders via the mode-8 V-int routine, but the Start poll is in the MAIN
    loop, which parks at WaitForVBlank. Spec resume/dispatch_main_loop_pc=0, so the
    main-loop resume may not run at the title ⇒ Start never polled. Joy mirrors/edge
    assists don't help because the poll itself isn't executing. Next: wire the
    Boogerman main-loop/WaitForVBlank resume (spec or codegen vblank_yield_addr) so the
    title main loop runs and samples Start each frame.
- **Session 38 (2026-11-26): title histogram confirms main loop stuck in sound-init.**
  * At ~26s (title rendered) the func histogram peaks at $00203C (36) / $0030E2 (24) —
    the sound-init bus handshake, NOT the title Start routine ($628E). So the V-int
    draws the title but the MAIN loop is blocked in func_0030E2's Z80 handshake and
    never reaches the Start poll. The Start→game gap IS the sound-init handshake.
  * => The remaining blocker is the main-loop Z80 sound-init ack ($0030E2→$98xxx).
    BOOT_ASSIST (0FAD/0FC2) lets the V-int stage/render but not the main-loop ack.
    Next: resolve the main-loop sound-init Z80 response (the $00203C wait condition).
- **Session 39 (2026-11-26): sound-service ack traced; real blocker = boot wait-for-mode.**
  * $98A10/$98A1A/$98A30 (bus request/ack/release) is immediate-ack under
    NO_BUS_HALT (read $A11100=0) ⇒ NOT a spin. func_0030E2 is a bounded
    channel-list walk (terminator at $31AC) ⇒ not a spin either.
  * Added env-gated [JOY-TL] (GENESIS_JOY_TL) per-frame joy/mode trace; use
    --measure-runtime N (uncapped, exits) — --exit-at-frame only works in capture
    mode, --runtime-uncapped needs --measure-runtime. With --script-start 1600:
    raw $FF0502=0080 and processed edge $FF050C=0080 at f1601-1602 ⇒ pad+edge
    pipeline WORKS. But $FF0516 stays 0 ⇒ the title Start branch never runs.
  * Localized: main boot parks at label_000786 (and schedulers label_0059D2 /
    label_005CD2) waiting $FF0516!=0; the 4/8/0C writes are all LATER main code, so
    the FIRST non-zero must come from the V-int boot/title handler, which never
    writes it ⇒ circular wait. Holding mode=8 via assist let schedulers pass but
    consumed the Start edge and still no $10 ⇒ reverted (ineffective).
  * => Next: find the V-int handler that first sets $FF0516 non-zero and its gate
    (likely a Z80 sound-started flag, e.g. $0FE4), or fix 68K/V-int ordering so the
    main loop reads the mode before it is cleared.
- **Session 40 (2026-11-26): corrected wait polarity; main loop parked, only V-int runs.**
  * The mode waits (label_000786/0059D2/005CD2) loop while $FF0516 NON-zero and
    proceed at 0 (s39 had the polarity backwards). The V-int CLEARS $FF0516, so
    post-handler reads of 0 are expected (matches oracle memory), not a blocker.
  * Dispatcher re-read: at title, A (0x10) calls func_006060 (accepts Start-or-A via
    &0x90 -> func_0063DE); Start alone calls func_006F82. Pressing A at frame 1600
    (--script-start 900) still left the title.
  * Func histogram at title (120 samples): ONLY 00203C (64) / 0030E2 (56) — the V-int
    and its sound service. The MAIN loop is parked in a glue_yield_for_interrupt_poll
    wait and never executes boot staging / title dispatcher.
  * crash_trail at title: last 64 blocks ALL 000786 (total 1.39M) ⇒ main parked at
    label_000786 waiting $FF0516==0. Main wrote mode=4/8; the title V-int renders but
    does NOT clear $FF0516 to 0, so the wait never completes. THE handoff bug.
  * => Next: make the V-int clear $FF0516 after servicing (find where routine 8 should
    write 0), or assist the main/V-int mode handoff, so main resumes to the title
    dispatcher and Start/A -> func_0063DE (mode=$10).
- **Session 41 (2026-11-26): V-int DOES clear mode; real gate = title dispatcher init flags + edge ordering.**
  * func_004DF0 (V-int) reads $FF0516, calls the routine via table at $20002, then
    WRITES $FF0516=0 at $4E00 ⇒ the handoff works; the 000786 spin is the normal
    per-frame wait, not a park. s40's "V-int doesn't clear" was wrong.
  * Added seen-mask (rdb_on_block: 1=006060,2=0063DE,4=006F82,8=005960) + a65 to
    [JOY-TL]. At title seen=8 only: dispatcher func_005960 runs but returns early.
  * func_005960 gates: $FF05D4==0xF, $FF0A65 bit0, $FF02BA!=0, $FF0284&9, then reads
    pressed edge at $598E BEFORE func_005898 computes it at $59DA ⇒ stale-edge return.
    All init flags 0 natively (title init never ran). Assisting 5D4/A65/2BA/284 opened
    the title (attract timer runs) but the edge-ordering gate still blocks Start/A.
    Flag-assist chain reverted (ineffective); seen-mask/JOY-TL kept.
  * => Next: make the processed joy edge fresh before func_005960's $598E gate (run
    func_005898 / edge compute at frame start), and set the title-init flags via the
    real init path, so Start/A reaches func_0063DE (mode=$10).
- **Session 42 (2026-11-26): full gate chain mapped; input-frame ordering is the last blocker.**
  * func_005960 gate order: $FF05D4==0xF → $FF0A65 bit0 → $FF02BA!=0 → $FF0284&9 →
    $598E edge&0x80 (Start) → $599A wait mode==0 → func_006F82; A-path via $59E8 &0x10
    → func_006060 → &0x90 → func_0063DE. Start accept also needs 0<$FF05B4<0x66.
  * Tried: frame-start func_005898 (fresh edge) + flag assist (5D4/A65/2BA/284) +
    attract-timer hold 0x30. Attract timer runs and flags open, but seen stays 8:
    the frame-start joy samples the pad one frame early (input frame counter updates
    at V-int), so $598E still sees a stale edge. Raw A=0x40 also ≠ processed A mask 0x10.
  * => The remaining gap is input/scheduler frame ordering (pad sample vs main-loop
    read), not a RAM value. All assist chains reverted; known-good title build restored.
    Next: align s_current_frame_for_input / pad sampling so the pressed edge is present
    when func_005960 reads it, or drive the title dispatcher directly once at title.
- **Session 43 (2026-11-26): dispatcher-drive attempt; edge lags press ~2 frames — scheduler input alignment needed.**
  * Drove func_005898+func_005960 each frame at title (+flag/timer assist). Processed
    edge appears ~2 frames AFTER the scripted press (edge=0080 at 1602 for a 1600-1601
    press), so the dispatcher never sees a coincident press; seen stays 8.
  * => The pad-sample / frame-counter / main-loop read ordering is the true last blocker.
    It is a scheduler/input-timing fix (dedicated effort), not a RAM assist. All
    assist/drive chains reverted; known-good title build restored. M2 (native authentic
    title, EU+US) stands; Start→game remains open.
- **Session 44 (2026-11-26): edge is a 1-frame pulse; 40-frame hold + drive + flags still seen=8.**
  * func_005898 transfers a V-int pad sample from $FF04DE then computes edge=(prev^cur)&cur;
    with a sustained hold prev==cur so edge is a single pulse at the press transition.
  * Lengthened scripted Start hold to 40 frames (kept, harness). Combined with frame-start
    drive (5898+5960) + flag/timer assist: still seen=8 — the dispatcher never sees the
    pulse, i.e. the pad-sample→04DE write and the dispatcher read are not co-scheduled.
  * => Confirms a genuine scheduler/input-pipeline ordering defect. Needs dedicated work:
    make the V-int pad sample, the 04DE→0502 transfer, and func_005960's $598E read occur
    in one frame in the right order (or run the title loop as the resident main loop).
    Drive/flag assists reverted; 40-frame hold kept. M2 stands; Start→game open.
- **Session 45 (2026-11-26): post-V-int co-scheduled drive also seen=8 — assist/drive approach exhausted.**
  * Placed func_005898+func_005960 AFTER the V-int pad sample (so $04DE fresh) + flag/timer
    assist + 40f hold: still seen=8 (no 006F82/006060/0063DE). The dispatcher never reaches
    the Start/A call under any assist/drive placement.
  * => The blocker is architectural: the recompiled boot main loop does not run the title
    state machine as a resident loop, and injected recomp_call_addr dispatches do not
    reproduce the game's frame ordering. Next dedicated effort: rework the fiber scheduler
    so the guest's own main loop runs the title routine each frame (fix the boot-loop
    re-entry / mode handoff at the scheduler level), not via injected calls or RAM assists.
    All drives reverted; known-good title build restored. M2 stands; Start→game open.
- **Session 46 (2026-11-26): genuine --input-script held Start also fails ⇒ root cause is stalled boot main loop, not input.**
  * Used the framework's intended frame-indexed --input-script (tools/start-hold.txt,
    P1:START 1600-1700) on the known-good build: seen stays 8. Input pipeline is fine;
    the title-init flags ($FF05D4/A65/2BA/284) are 0 because the boot MAIN loop never
    completes title init (it stalls in boot sound-init / mode handoff). Title renders via
    V-int independently.
  * => Root cause confirmed upstream of input: make the boot main loop complete title init.
    Dedicated next step: wire Boogerman spec.wait_for_vblank to its actual vblank-wait
    routine (reference games set it; Boogerman=0) so the fiber parks correctly and the boot
    main loop completes, OR fix the boot sound-init completion at the scheduler level.
    Compare Sonic1/RKA main-loop/WaitForVBlank wiring. M2 stands; Start→game open.
- **Session 47 (2026-11-26): reference-game-guided effort — Sonic1 on_post_reset sound seed applied; still stalls.**
  * Studied sonic1_spec.c: on_post_reset seeds Z80-stub sound RAM ($FFF009=$80) so UpdateMusic
    exits cleanly; resume/dispatch_main_loop_pc are save-resume fields (not per-frame).
  * Added Boogerman US on_post_reset seeding Z80 $0FAD=$FE/$0FC2=1 at reset (mirrors Sonic).
    Genuine --input-script Start hold still seen=8 ⇒ boot sound-init/title-init stall is on
    the 68K side, not fixed by Z80 seeding at reset.
  * => Precise remaining RE step: trace the boot main-loop sound-init call chain
    (func_0039EC/func_000AD2/func_0030E2) to find the 68K-side ready flag that never sets and
    why title init (5D4/A65/2BA/284) never runs; compare a working reference boot. on_post_reset
    kept (harmless, mirrors Sonic). M2 stands; Start→game open.
- **Session 48 (2026-11-26): mode-clear handoff + genuine input also fails; title init never runs.**
  * Tested post-handler $FF0516=0 (completes the V-int→main handoff if the sub-routine RTEs
    early) combined with genuine --input-script Start hold: title still renders, seen stays 8,
    title-init flags remain 0 ⇒ the boot MAIN loop never executes title init regardless of the
    mode handoff. Mode-clear reverted; on_post_reset kept.
  * => The stall is inside the boot main loop BEFORE title init (boot sound-init / staging),
    not the V-int handoff nor input. Dedicated next step: single-step the boot main loop
    (func_0007xx) from reset to find the exact wait that never completes and the 68K/Z80 flag
    it polls; seed/fix that flag. This is the last RE gap to a playable native port.
- **Session 49 (2026-11-26): boot-loop trace — staging runs; title warm-up (5D4→0xF) never completes.**
  * [BOOT-TL] shows mode=4/8 alternating from f73 ⇒ boot main loop runs staging each frame
    (NOT stalled at 000786). func_006A00 counts $FF05D4 up to 0xF via $FF05D6 countdown with
    reload $FF05D8; natively 5D8=0 so 5D4 stays 0 ⇒ title never "active" (dispatcher gate).
  * Start at f4000 (after would-be warm-up) via genuine --input-script: still title.
  * => Last RE gap: the title/sound init that seeds $FF05D8 (and a65/2BA/284) never runs; find
    its gate (likely the Z80 sound-started flag) and make it run, or seed 5D8 so warm-up
    completes. Combined with the earlier edge-ordering gate, both must be resolved for Start→game.
- **Session 50 (2026-11-26): oracle-grounded title assist + pad pipeline fixed; edge forms; dispatcher cadence is the last gap.**
  * Web-oracle flag dump (web/test/flag-dump.html, f2400, byte-swapped per little-endian-word):
    interactive title has 5D4=0F, a65=03, 2BA=0001, 25A=0001, 25E=0004, 276=0080, 278=0090,
    and **5D8=0000 even on web** ⇒ s49's "5D8=0 blocks warm-up" was wrong: with reload 0 the
    warm-up ticks every frame once 284&2 holds. The native gap is the init FLAGS, not 5D8.
  * GENESIS_TITLE_ASSIST (glue.c, env-gated, f>=200) holds the gates open with those oracle
    values (284|=9, a65|=3, 2BA=1, 25A=1, 5D4=0F). Bus-tap (PAD-TL) then exposed the pad gap:
    V-int 6DE0 writes raw pad to 502, but main 5A36 overwrites 502 from $FF02B8 (pad-history
    table $FFFE00+2B6, never filled natively; 2B6 doesn't wrap) ⇒ pressed edge never formed.
    Assist mirrors 502→2B8 and holds 2B4=1 so 5A36's signed compare takes the 2B8→502 path.
  * Edge then formed (edge=0080) but 5960 runs only on mode-8 frames while 5898 recomputes a
    1-frame pulse each frame ⇒ press on a mode-4 frame lost. Assist forces prev 508/50A=0 so
    the edge is level-triggered (held button reads pressed every frame); edge now persists.
  * Still title: with gates open and edge held, 5960 early-returns mid-main because the attract
    routine 6A00 (runs before 5960) mutates 284/5D4 between the V-int assist and the dispatcher,
    and the boot-main mode-4/8 alternation skips the 5960 tail on half the frames (flow mask).
    => This is a scheduler/cadence artifact, not flags or input. Dedicated next step: make the
    guest main loop run 5960 every frame with stable gates (fix mode alternation / RTE-pending
    bails at the scheduler level, reference-game guided), then Start→func_0063DE (mode=$10).
  * TITLE_ASSIST kept (env-gated, off by default); on_post_reset kept; known-good title build.
- **Session 51 (2026-11-26): ROOT CAUSE — V-int mode-service stubs never recompiled (data-table-only reachability); promoted via [functions] extra. Warm-up + pad now run natively.**
  * [SCHED-TL] (new env-gated gate dump at 6A00/5960/579E entry, reverse_debug.c/.h) showed the
    dispatcher gates and the 6A00 attract mutation per frame. Tracing the V-int dispatch
    (func_004DF0 reads $FF0516, JSR via long-pointer table) revealed the table base is ROM $4E22
    (the C literal `20002` is DECIMAL), mode 0/4/8/C/10 → 4E36/4E38/4E4A/4E5C/4E66.
  * Those 5 stubs are reached ONLY via the data table, so static discovery never emitted them;
    recomp_dispatch_once logged "interior-label miss" and silently no-opped each frame ⇒ the
    guest's own per-mode title init / pad-history / counter seeding never ran. THIS is the
    upstream stall behind s46–s50 (not input, not the V-int handoff).
  * Fix: profiles/{us,eu}/game.toml [functions] extra = [4E36,4E38,4E4A,4E5C,4E66]. Regeneration
    emitted 5/5 (217→259 funcs). Now 5D4 warm-up reaches 0F and the pad history fills natively
    (pressed edge forms without assist); the 4E38/4E4A dispatch misses are gone.
  * Added 5D6=1 hold to TITLE_ASSIST: 6A00's $6AC0 decrements 5D6; at 0 it wraps negative and
    $6ACC decrements 5D4→0E right before 5960 (gate1 fail). Holding 5D6=1 skips that decrement.
  * Still not playable: with assist the gates read stable (5D4=0F,a65=3,2BA=1,284&9,edge=80) but
    5960 still early-returns before 599A/6F82; the title OBJECT-handler state machine (attract bit
    284.2 set by 5CCA) is driven by init behind the 4 unresolved indirect JMPs (0031D8/003A12/
    000A5E/0070B8 = object-handler dispatch via RAM pointers). No-assist boot still stops at the
    Interplay splash (title-object init needs a65/284). => Next: promote the object-handler
    targets (read spawn constants / bus-tap the object table) so the guest's own title init runs.
  * game.toml comment corrected: vint_routine ptr table at ROM $4E22 (decimal 20002).
- **Session 52 (2026-11-26): object-handler promotion TESTED and RULED OUT; built interpreter-coverage
  diff pipeline; real stall = second func_0030E2 display-list walk (mode 4→8), object spawn/init stride.**
  * Implemented MOVEP in runner/m68k_interp.c (exec case; cycle entry already existed). Boogerman uses
    MOVEP at $4F6A (op $0388) which previously HALTed GENESIS_FORCE_INTERP; now the clean-room
    interpreter drives the whole boot. Added GENESIS_STATE_TL (glue.c) per-120-frame PC+gate+Z80 dump.
  * New pipeline: run with GENESIS_FORCE_INTERP=1 + --exec-coverage-out, then tools/diff-coverage.ps1
    subtracts the emitted rdb_on_insn PC set from the interpreter's executed-PC set → unemitted runs.
    (PS 5.1 pipeline/ToArray quirks forced an imperative List-based implementation.)
  * RESULT: the unemitted executed set is only 138 PCs in 114 tiny runs (max 5 insns) = jump-table /
    interior fragments, NOT whole missing functions. Identical with/without TITLE_ASSIST and Start.
    Promoting these would split emitted parents (invalid extra seeds). => object-handler promotion via
    [functions] extra is NOT the lever; game.toml left unchanged.
  * STATE-TL + probe-objtable.ps1: object table $FF1A0E IS initialized (status $8058, stride $58); mode
    oscillates 0↔4 (splash runs). func_0006DA writes mode 4 at $79E then mode 8 at $7DE SEQUENTIALLY;
    native stalls in the SECOND func_0030E2 walk ($7BE) between those writes on a spawned splash object
    with a malformed/zero stride. FORCE_INTERP stalls at the same mode-4 point. So the blocker is the
    object spawn/init stride/handler seeding at splash — upstream of the title dispatcher, common to
    native+interp, not a recompiler coverage gap.
  * => Next: bus-tap object-table ($FF1A0E+) writes during the mode-4 splash to identify the spawn/init
    routine that sets strides/handlers; promote THAT real function entry; re-test mode 4→8 and Start.
- **Session 53 (2026-11-26): bus-tap found the REAL root cause — PEA+RTS computed-jump idiom compiled as
  plain return; engine codegen fix; native now runs the object sweep; both modes converge on the splash
  +10 wait.**
  * New taps/tools: GENESIS_OBJ_TL in glue.c (object table first, then full WRAM $FF0000..$FF2212; writer
    PC real under FORCE_INTERP); GENESIS_CALL_TL watch-list entry trace (CALLT) + indirect-source trace
    (CALLSRC) + ROM→RAM flight catcher (RAMJMP) in reverse_debug.c/h and m68k_interp.c;
    tools/diff-writes.ps1 (ordered), tools/diff-writes-byaddr.ps1 (per-address, V-int-jitter immune),
    tools/probe-objchain.ps1 (stride-chain walk).
  * s52 zero-stride hypothesis DISPROVEN: stride chain healthy ($8058→$87A8→$FF220E end). Ordered
    write-diff first divergence = V-int timing jitter only; per-address diff of 8201 addresses clean ⇒
    native/interp divergence was control-flow, not data.
  * CALLT diff: after the common first spawn, interp runs the object sweep func_0029D0 (entered from
    $2900), native skipped it. Root: func_0028BE = `PEA $29D0; …; RTS` (computed jump via stack).
    code_generator MN_RTS emitted plain `return;` (the split-SP model only handles net POPS) ⇒ native
    silently skipped the sweep and stalled downstream.
  * FIX in external/m68k-recomp-core/profiles/genesis/code_generator.c MN_RTS: when path-local
    _sp_popped == -4 (one unmatched push), pop the pushed target and recomp_call_addr it
    (guest-stack-neutral), then return; 41 RTS sites carry the runtime guard. Carried as
    native/m68k-recomp-core-pea-rts.diff (nested submodule gitlink stays public); apply-engine-patch.ps1
    applies both patches. Rebuilt GenesisRecomp (build-recomp) + regenerated US.
  * Verified: native sweep entries now match interp (29D0→2A2A→2CDA…); per-address write sequences
    identical; title gate flags 5D4=0F / A65=03 / 2BA=1 set WITHOUT TITLE_ASSIST; mode oscillates 4/8.
  * Remaining blocker (BOTH modes): splash object +10 ($FF1A18) stays 0 and scroll accumulators
    $FF0A90/$FF0A92 stay 0; main fiber waits in the $14C30 loop (`cmpi #1,$A(A4)`); the V-int mode-8
    long branch func_006D60→6DE0→098000 script VM runs every frame but never completes. TITLE_ASSIST+Start
    regressed (5960 no longer reached): the assist path now blocks in the same splash wait — assist and
    authentic paths converge on one blocker.
  * => Next: find the healthy-boot writer of $FF1A18=1 / $FF0A90/92 (suspect: 098000 script VM / mode-8
    6D60 chain, gated on a Z80 SMPS ack for the splash jingle); satisfy that handshake (runner fix or
    documented SPLASH assist); re-test interactive title and Start→func_0063DE.
- **Session 54 (2026-11-26): splash object-thread system decoded; splash COMPLETES natively;
  post-splash spawn seeds a camera object instead of the title script — the new lever.**
  * New tools: tools/dump-rom.ps1 (big-endian ROM word dump for unemitted regions; PS 5.1 `-shl`
    on [byte] truncates — cast to [int] first), tools/web-obj-probe.ps1 (oracle object-chain walk;
    ram-dump buffer is little-endian per word), run-us-misses.ps1 -SplashAssist.
  * Object system = cooperative threads: entry +4 long = continuation PC, +10 = done flag,
    +16 = countdown, w0 bit15 = inactive. Splash controller $FF1A0E (w2=5): 14ABA spawn children →
    14AF4 wait +16==0 → 14B02 stage2 → 14C30 loop (bsr 14C54 Start-skip, jsr 4970/31E0/3A14) wait
    +10==1 → 14C80 jsr 32D8 + jmp 3450 = NORMAL death (ori #8000,(A4) at 348E; 28A subi is
    bookkeeping, NOT a timeout kill — s53's kill-timeout theory corrected). obj2 (1AB08 tree) final
    gate = camera-Y $FF069A==0 at 1AB80; obj3 (15238) scroll-in drains camera 2/frame via $184A;
    obj3 completion writes controller +10 from $153E0.
  * Native completes the splash UNASSISTED: +10=1 @f552 (pc 153E0), death @554, next-stage spawn
    @747. But the respawned controller runs the camera routine (cont oscillates 54F6/54FC =
    func_005466 interior) while web's title controller runs the 15xxx script (cont 15532 @f1200).
    Title init flags only partial (a65=03/284=0002 oscillate), mode never written (md=0 at every
    V-int), 5960/6F82/63DE never entered ⇒ Start dead.
  * Sound service decoded (M3 core): func_0981FC tick body gated on 0548==0/0524==0; completion
    984D0 clears 054C after 0542 reaches 0x40; 98AA0/98D24 retry loop RE-DEPOSITS the command each
    iteration (mailbox seeding useless); Z80 stuck iff1=0 with sticky periodic IRQ in the
    $171F-$1745 poll whose per-frame flag comes from the $0038 V-int handler ⇒ genuine per-game
    Z80 RE, not scheduler starvation (per-line Z80 budget is full hardware rate).
  * GENESIS_SPLASH_ASSIST added (glue.c, env-gated, off by default): hold 28A=7FFF while controller
    cont in [14A00,14C80); seed z80 0FAC/0FE4=0; force 054C/0524/0548 idle; z80 iff1=1. Insufficient
    alone — the post-death spawn-parameter divergence is the lever, not the handshake.
  * Interp side-quest: post-splash flight to pc=FF0202 (executing data; stack/continuation
    corruption on the death/spawn path) — needs a targeted trace, separate from the native path.
  * => Next: trace the f747 respawn (3450 death tail → $6C3C branch → 2CDA spawn params) against
    web's title-controller seed; find the flag selecting camera-object vs title-script; fix or
    assist; re-test 5960/Start→63DE; restore assist-path regression coverage.
- **Session 55 (2026-11-26): spawn chain fully decoded; s54 death-tail misdecode corrected;
  oracle region truth (web=EU); blocker moved INTO the title bytecode VM (6F82) yield/ack.**
  * Oracle region: web/rom/boogerman.gen.js sha1 = 4fd33ee… = the EU dump. All prior web-vs-native
    comparisons were cross-region (native US). run-us-misses.ps1 gained -Rom eu; EU native vs web
    EU is the clean same-ROM pair. EU native behaves like US native post-splash (camera stall),
    so the blocker is engine-side, not region-side.
  * Death tail CORRECTED: $3450-$34AE is a sprite-release loop — andi.b #$FE,($FF16EE,D2.W);
    move.w #$180,($FF182E,D6.W); addi #2,d6; dbra d2 — NOT a bra $6C3C (s54 misread the andi
    extension word 6000 + move opcode 37BC as bra.w). +40/+42 = sprite base/count (template[-8]/
    [-6]); +64/+66 = script words; ALL identical native vs web at spawn (s54's "+40/+42 diverge"
    was reading +64/+66).
  * Spawn chain: 2C0E (d0/d1/d3 ← 0A58/5A/5C, d7=FFFF) → 2CDA (template ptr = ROM[$3848+d3*4];
    w0=a1[-2], w2=a1[-4]; tst d7 selects template vs RAM 027E/0280 for +40/+42) → 2E30 free-object
    stride walk / 2E0C free-sprite scan. $34E0 = inline-param spawn helper (jsr; d4/d5/d3 read
    from the return-address stream); $49B0 = yield (pops resume PC into object+48).
  * obj2 tail: 1AB80 camera-Y gate → 1AB98 jsr 34E0 with inline type 0x2E (camera) in US — authentic
    US stage order; EU inline type 5. EU native spawns the title controller (type 5) correctly
    @f735, but its thread never leaves the camera-handler yield oscillation (cont 54BA/54C0 EU,
    54F6/54FC US); web EU reaches the attract loop (cont 154C0) by f760.
  * Title script 15740: jsr 6F82 = INLINE BYTECODE VM (consumes bytes from the stack stream,
    deposits sound cmd at 0518, tail-dispatches 9816C/98194), then +54 countdown to 0x127. The
    stall is the VM's script-pointer/ack yield interaction — same stack-idiom family as s53
    PEA+RTS — not spawn parameters. That is the s56 lever.
  * Pacing sensitivity: WITHOUT OBJ_TL (fast host run) the object sweep dies @f65; WITH OBJ_TL the
    splash completes deterministically (s55a/s55e logs line-identical). Boot completion depends on
    host pacing (audio-queue yield suspected) — needs a deterministic-pacing fix.
  * Trace truth: the hybrid interp path bypasses rdb_watch_note (CALLT blind there); OBJ-TL writer
    PC is the reliable trace for unemitted code. CALLT watch extended with death-tail + 34E0/28C4/31F2.
  * Assist regression restored: US -TitleAssist -SplashAssist + Start@1700 completes splash (@552)
    but 5960/6060/63DE/6F82 never entered ⇒ init-flag assists insufficient; the gate is inside the
    VM/camera stage. SPLASH_ASSIST remains documented, off by default.
  * => Next: EU-pair trace of the 6F82 VM byte consumption + 49B0 yield/resume stack cells
    (FF01F0-FA, object+48) vs web phase-matched; find the stuck opcode/ack; fix the codegen stack
    idiom or add a documented VM assist; re-test Start→63DE; deterministic pacing for OBJ_TL-off runs.
- **Session 56 (2026-11-26): VM-stall hypothesis REFUTED; Start gate chain decoded (correct
  polarities); TITLE_ASSIST fixed; Start accepted (mode 0C); native EU title screen renders.**
  * Script tracks the oracle: EU native obj1 cont phases 14B2A→14C7C (intro) → 154C0/154EE
    (camera, f737-925 — the s55 "oscillation" was the authentic camera phase) → 15532 (attract
    wait). Web handler values match phase-for-phase (f760=154C0, f900=154EE, f1500=15532).
    15532 loop reads pad direction bits directly; Start goes through main-loop dispatcher 5968
    (called at 7FE every mode-8 frame; its body is read-only until the gates pass, which is why
    entry traces looked "dead").
  * Gate chain (EU 5968, correct polarities — s41 had two inverted): 5D4==0F && A65 bit0 &&
    2BA==0 && (284&9)==0 && 050C&80. 2BA=1 is the attract-DEMO marker (55CE sets it when A65
    bit1); 284 bit2 is the warm-up tick 6A36 consumes (6A94/6AAE: bit2 set + 5D4==0F → clear
    bits1+2, keep 5D4; bit2 clear → 6AB8 DECREMENTS 5D4 → gate1 sees 0E). Native pad/sound
    service never sets bit2 (2B6 history never wraps) and A65 stays 0 until a late indirect
    byte-copy (143C-1444, sound-status block; web A65=0E early) ⇒ the gate flags are an M3
    sound-init dependency, not a codegen bug.
  * TITLE_ASSIST fixed: 284 | 4 ONLY (bit2 tick; bits0/3 must stay clear for gate4), 2BA held 0
    (old assist forced 1 and blocked Start itself), A65|3, 5D4/5D6 holds unchanged. With assist,
    Start@1000 (interactive window shifts to f928-1145) is accepted: 59B2 284|10 @f1004,
    59D2 mode=0C; capture shows the native EU title (logo/START/toilet/copyright) — first
    native title visual. Right-half scroll garble during the Start loop is cosmetic at this stage.
  * Next blocker (s57): mode-C V-int handler (table 4E22 idx6 = 6054) runs every frame
    (649A-64E8 push chain, staging write FF1506=0160) but never completes to mode 10; Start
    (level-triggered by assist) re-commits mode C every 5 frames. Attract-demo path
    (countdown→1557A→+48=15776) likewise parks after f1831 (black screen) while web runs the
    demo by f2400. Both are level-init/sound-completion dependencies.
  * Tooling: web-obj-probe gained +48/+4C, stack1EC, sound and gate cells; l() needed a [long]
    cast (PS 5.1 int*int overflow promotes to Double → X6 format error). web/test/ram-shot.html:
    frame-exact web screenshots via 2D dump of BP.core.lastVideo (headless-safe). Verified
    chain-trace method: OBJ-TL JSR-push attribution (stack write v=return-addr, pc=jsr site) —
    e.g. pc=7FE v=802 proves the 5968 call. CALLT misses inlined/hybrid callees; the new
    GENESIS_INSN_TL insn-watch never fired (attribution mystery, LTCG suspect) — experimental.
  * Pacing: OBJ_TL-off runs still never leave boot (s56g); keep OBJ_TL on for regression runs.
    Deterministic-pacing fix remains open.
  * => Next: mode-C level-init completion (6054→64xx staging consumer / completion flag) native
    vs web; then Start→level-1 route; deterministic pacing; M3 sound RE to retire the assists.
- **Session 57 (2026-11-26): Start→load route decoded end-to-end; V-int table mapping
  corrected; dispatcher-retirement assist fix; intro/teardown gap localized to the
  demo-controller tail.**
  * V-int truth: 4DF0 dispatches via LONG at 4E22+mode (byte offset = mode; the emitted C's
    "20002" is decimal 0x4E22). mode C→4E64 (flush FF3822/FF3832 blocks via 4FD8, which
    arbitrates the Z80 bus and calls RAM stub FF0202 = move.w d0,(a0); rts), 10→4E6E (4E8C
    scroll), 18→6054. s56's idx=mode>>1 was wrong; the 649A/FF1506 staging is main-loop
    7B4→6482 (gated A65 bit0 && 0246), not V-int.
  * Interactive chain: 5968 gates → 59D2 0516=0C + ack spin → 59E6 A65 bit0 → 59F0 pad bit4
    (B) → 608E load: 670C stages FF146E-150E=0180 (671C), 716C copies 71FA→FF369A, 631A sound
    blocks+VM, 62F6/6308 VDP cmds, 63AA commits 10 @63E6 + 8 scroll iters + 200× vblank wait
    (6994 = $C00004 bit3 = in_vblank in the runner), 6414 second scroll loop; then in-608E
    menu 6108-62E2 (Right/Left climb 025E, Up/Down 05B4/05B6; (A|C)&&d7==8 → 6160 confirm:
    0244=2, 0284|5, 050C|80). 5A16 Start-held fallthrough = VM 04 + 566E (sprite-table
    builder, NOT a load). s57a: B@1100 → 608E @1100, mode 10 @1102 — native runs the load.
  * Why title persisted: while the assist pins the gates, the 59D2 wait loop re-commits C
    every frame, overwriting the load. Web oracle (ram-shot press timeline + mode trace):
    stock web also has 5D4=F/A65=0 at attract (Start via 5968 only once A65 arrives ~f2400);
    its proven gameplay route is the attract demo: C@1861-1954 shows the "FLATULENT SWAMPS"
    intro with ALL object slots inactive, FF1506=0180, FF385x staged, 0245=34.
  * Phase-matched RAM diff (new tools/diff-ram.ps1 + DUMP_RAM/DUMP_VRAM script directives):
    native post-608E keeps title objects (obj0 cont 15532), FF3832 unstaged, 1506=0160 —
    6482 (enabled by our A65 bit0 hold) overwrites 670C's 0180; web keeps A65=0 so 6482 skips.
  * Assist fix (glue.c): drop A65 bit0 once 0244!=0 or md_pre==10 → gate2 fails → the 59D2
    loop retires (verified s57f: no re-commits) and 6482 skips. Necessary, not sufficient:
    the B path never runs the confirm/teardown; synthesized 0244=2 alone (s57h) also does
    not teardown. Menu climb attempts (s57e/g): 608E re-enters ~11f but 025E never persists
    — the menu pad edge plumbing (58A0/5A36, 2B4/286 signed compare) is itself broken natively.
  * Demo path (s57b): 15776 controller spawns types 1EF-1F3/3/4 @f777-1263 then parks at a
    49B0 yield whose resume never fires — before the intro stager (15978+ / FF3832 writer).
    That yield-resume ack (M3 sound family) is the s58 lever for both routes.
  * Tooling: run-us-misses -InputScript; s57-*.input timelines (frame-index lines and
    sequential directives share one op list); ram-shot.html gained a press timeline +
    mode/gate trace — web ramRead16 returns BYTE-SWAPPED words (ram() little-endian per
    word); diff-ram.ps1 swaps web pairs before diffing.
  * => Next: s58 demo-tail yield-resume + intro stager RE; menu pad plumbing; then route
    validation; deterministic pacing; M3 sound RE to retire the assists.
- **Session 58 (2026-11-26): attract/demo state machine decoded; pad-pipeline root cause
  found and assist-fed; attract-skip reaches the intro stager natively; V-int cadence
  starvation after mode commits is the remaining core blocker.**
  * Attract controller = obj0 (FF1A0E). 154C0-1576A state machine: phase-1 pump (154DC)
    resumes the demo script 157D6-158D6 (4B8C = per-controller sprite-template ATTACH via
    obj+4E table, title ptr 112EC2 — not a spawn); +4C = countdown ticked by 4970
    (subq/bpl; FFFF = next-pass; 49AA = yield-FFFF); demo idles at 15AC2 (jsr 49AA loop) —
    s57's "park" = intentional idle + countdown waits (6f/134f), not a stuck ack. Phase 2
    (15500, +10=0190≈800f) pumps 158DA/15900 loop; +10 expiry → 1557A demo restart (+A=1).
  * Intro stager 15978 (types BB-C7) seeded ONLY at 15678: attract wait 15532 polls pad
    &8/&4 (Right/Left) or obj0+8 bit11 (demo-completion, sound-ack dependent → never fires
    natively). Post-intro 156A4-15766 seeds 15A8C (C8-CA); level scroll-in init 15ADA→15F70
    (FF0690=1/FF0A90=80, seed 15F76) never seeded natively; C8-CA completion = s59 lever.
  * Pad truth: 6D96/6E16 sampler is DEAD CODE in EU (no callers). 58A0 (main 772) transfers
    04DE→0502 + edges 050C/050E; 5A3E (main 76E) overwrites 0502 from the 2B8 mirror when
    2BA==0. Native main loop stops completing 4/8 passes post-splash; mode freezes at 4 or
    8 per-run (pacing nondeterminism); frozen-8 runs form no pad sample at all → s57's
    "broken menu plumbing" was this. Engine pad phases: TH=0 carries Start/A (bits7/6),
    TH=1 carries CBRLDU; merge ~(((p0<<2)&C0)|(p1&3F)); TH drives a 6-button protocol
    counter (io_data/pad_th_count/pad_th_prev) that must be saved/restored around probes.
  * Assist s58 (glue.c, env-gated): pad feed on mode-8 V-ints (two-phase port read, correct
    merge, TH save/restore — first attempt inverted phases → 0x3F all-buttons storm);
    retirement ONLY on confirm 0244!=0 (s57's mode-10 retirement killed the 59D2→608E menu
    pump); hold 0246=0 while mode10-unconfirmed so 6482 skips without killing the pump.
  * Verified s58g: RIGHT@1000 → 0502=8 → 15678 seeds 15978 @1001 → stager + 15A8C C8-CA
    execute (f1001-1032). Intro card still NOT rendered (black @1300/2300). s58j: Start
    accepted (mode C @1004), B@1100 → 608E re-entered every 11f while held (pump alive),
    but V-int delivery dies ~f1020-1100 after the mode-10 commit → Right/A never sampled,
    025E never climbs. Post-load black + intro black + this starvation likely share one
    root: mode-10/C V-int handler cadence (s59).
  * Tooling truths: input-script frame-index lines accept BUTTONS ONLY; any directive on a
    numbered line (EXIT/DUMP_RAM/WRITE_RAM*) rejects the WHOLE script (s_active=0) ⇒
    s57-confirm/s57h mixed form never ran — s57h "0244=2 alone doesn't teardown" UNVERIFIED,
    retest with sequential form. OBJ-TL 600k cap hit ~f1148 on demo paths → added
    GENESIS_OBJ_TL_MAX env knob. Hybrid OBJ-TL pc is stale (last interp PC) — attribute by
    address/value, or use FORCE_INTERP (which has its own post-splash stack bug, s54).
  * => Next: s59 V-int/main-loop cadence determinism (elevated); intro render + C8-CA→15F70
    chain; valid-script confirm retest; then M3 sound RE to retire assists.
- **Session 59 (2026-11-26): cadence determinism PROVEN (s58 starvation claims were
  measurement artifacts); menu climb+confirm verified natively; web-oracle gameplay
  route decoded (Start post-attract → 0244=1 → level load); the single remaining root
  is the staged V-int RAM stub / intro-level script completion (s60).**
  * Determinism: s59c (OBJ_TL on) vs s59d (OBJ_TL off), same script/env otherwise —
    [BOOT-TL] per-V-int sequences byte-identical (2584 lines, diff=0); mode C @1005,
    mode 10 @1104 in both. The sim is sealed per tick (sim_step.c); presentation is
    output-only. s58's "V-int dies post-mode10 / 025E never climbs / frozen mode 4-8
    nondeterminism" were grep artifacts (patterns omitted the pc=/vc= fields between
    f= and a=/mode=) plus parser-rejected scripts: s58j DID climb 025E 4→6→8 @1117/1128.
    No engine cadence fix needed; item closed.
  * Menu route native: s59c/e (s59-menu2.input: Start@1000, B hold, Right×2 windows,
    wide A window 1230-1300) → 025E 4→6→8, confirm 6160 @1250 (0244=2, 284|5, 050C|80,
    025E=d7, bsr 6414). 6414 = scroll/DMA + mode-10 recommit + 200×6994 waits ×8.
    d7≠8 → 618C (6394 table → eori #1,(obj) + bsr 631A direct load); d7==8 → flag path.
    A 10f window can fall inside the ~11f 608E load-wait (no pad sampling) — widen it.
  * Post-confirm stall RE: 762 clears 0244 and 76A (5076: 5162/5AEA/55CE) run ONLY at
    cold entry — the main-loop loopback at $000802 is `bra 76E` (ROM). Per-frame head
    work therefore runs only via indirect dispatch (dispatch.c table) from the staged
    V-int RAM stub (FF0202/FF3832, mode-C handler 4E64→4FD8). Natively FF3832 is never
    staged post-boot (OBJ_TL_HI tap) ⇒ 0254 shadow/5AEA/55CE never run ⇒ both the
    menu-confirm flags and the Start flow die. Same root as s58 item 2 (intro black).
  * Web oracle (ram-shot.html gained wt=1 per-frame change timeline; s59web2, presses
    phase-matched to web's ~f2400 interactive title): Start@2450 with 2BA=1 →
    5A3E/5A48(Start held)/5A56(2B4==FFFF)/5AC0(bit2)/5ACE → 2BA=FFFF, 284|5,
    0244=[0A62]=1; ~30f later 284→0 (sound-service consumption) coincident with
    0254=1 + FF1506=0180 level staging; 05B4 countdown; level load. 5A3E full decode:
    2BA==0 → return (no mirror); 2BA!=0 + Start not held → 5A9E bit2 → 5AAC(0244=1);
    Start held + 2B4==FFFF → 5AC0; else pad-history mirror (2B6 wrap).
  * Assist s59 (glue.c, env-gated TITLE_ASSIST): OBJ_TL_HI knob (tap range, default
    2212; level objects FF36EE/FF3832 need 4000); attract-marker chain once obj0 cont
    >=15532: 2BA=1 + 2B4=FFFF (history-wrap emulation; s50's 2B4=1 hold blocked 5AC0)
    + 0A62=1 (55CE-tail value); flow-gated 284 (bit2 supply pre-transition, &~5 after
    0244/0254=1 = consumption emulation); confirm-consumption block (bit0 clear +
    Start feed while 0244==2, retire A65 only at 0244==1). s59i/j: marker engages
    @1740, Start edge forms @2202, but 0244=1 still never commits — 5A3E itself is
    head work (76E runs, but 5AC0 needs bit2 at the right instant AND the 5ACE→5AEA
    dispatch chain is stub-driven); the chain completes only once the staged V-int
    stub runs ⇒ s60.
  * Tooling: ram-shot.html wt=1 change timeline (web oracle); s59-menu2.input /
    s59-startlate.input; OBJ_TL_HI; grep discipline: OBJ-TL/BOOT-TL lines carry
    pc=/vc= fields between f= and a=/mode= — patterns must include them.
  * => Next: s60 staged V-int RAM stub / intro-level script completion (FF3832/FF0202,
    BB-C7 draw + C8-CA completion → 15ADA/15F70); then M3 sound RE to retire assists.
- **Session 60 (2026-11-26): tap-cap blindness found+fixed (OBJ_TL_ADDRS); US V-int
  dispatch decoded (flush = pure VDP DMA, NOT head-work dispatch — s59 stub model
  corrected); web phase model decoded (attract plays a demo level, 2BA=0 through
  demo, marker returns post-demo); native demo commit verified @1816; assist
  load-starvation (A65/6482 pinning FF1506) and dead pad-feed gate fixed; Start edge
  forms natively @2201. Remaining root = post-splash V-int mode freeze at 8 (s61).**
  * Tooling: OBJ-TL's default 600k line cap was silently exhausted at f=819 with
    HI=4000 (hot boot-RAM writes) — s60a/b were blind past f819 and part of s59's
    "never commits" evidence is unverified. New GENESIS_OBJ_TL_ADDRS env knob
    (comma-list of low-16 addresses) keeps whole-run logs small (s60c-f).
  * US ROM decode (EU is +8 bytes shifted from 4E64): 4DF0 = movem, movea.w FF0516,a1,
    movea.l (4E22,a1),a0, JSR (a0), then 4E00 FF0516=0, bsr 6D60, jsr 98000 (object
    pump EVERY V-int), 0288++, rte. Table offsets: 0→4E36 rts, 4→4E38, 8→4E4A,
    C→4E5C (flush FF3822+FF3832), 10→4E66 (scroll). Flush 4FD0 = bus-req + VDP ctrl
    longs from slot+0/+6/+10 + jsr FF0202 stub (move.w d0,(a1); rts, seeded from US
    505E) + DMA-busy wait. Slots are 16-byte VDP DMA command blocks (4F60 init fill
    pattern; boot 0D76→4F8E builds FF3832 from FF146E). The flush does NOT dispatch
    5076/5AEA/55CE — s59's "staged stub performs head work" model was wrong.
  * Web phase model (s60web, wt extended with 2B4/2BA/0A62/288/3832-38/202): attract
    PLAYS A DEMO LEVEL: 0244=34 @1811 (script 1562E) + 284=5; @1841 284→0 + 0254=34 +
    0A90=60 + 0A62=35; mode C 1861-1954 (demo play); demo end → 1506=160 @2030,
    2BA=1 @2036, A65=3 by 2399 (guest-set). 2BA=0 through attract AND demo; 2B4 is a
    running counter (never FFFF); Start@2450 commits via 5AAC (Start-not-held + bit2)
    → 0244=1+284=5; @2480 0254=1/284=0/1506=180/0A62=0; @2512 55CE clr 2B4/2BA.
    Mode alternates 4/8 EVERY frame through the title.
  * Native object threads DO run: demo commit 0244=34 @1816 pc=01562E (s60c). The
    post-commit stall was assist-induced: holding A65 bit0 kept 6482's gate open so
    FF1506 was re-pinned 0160 every 2f (pc 0064B2) forever, starving the load (web
    keeps A65 bit0=0 through load/demo).
  * Assist s60 phase model (glue.c TITLE_ASSIST): commit flag on 0244/0254!=0;
    load window (0254==0 or md_pre==C) clears A65 bit0 (menu-confirm window exempt);
    post_title (commit && 0244!=1 && 0254!=0 && 1506==160) restores A65=3 + 2BA=1 +
    0A62 + service tick (284&~1)|4; load consumes 284&~5; marker 2BA=0 during
    load/demo (s60d's early supply caused spurious 5ACE 0244=1 @1817); pre-commit
    attract keeps the s59 supply incl 2B4=FFFF — the history-wrap emulation gates
    the attract demo trigger (s60e lost the demo commit without it). Pad-feed gate
    fixed to md_pre==8 (the handler clears 0516 before the assist runs; the live
    read was always 0) → Start edge 050C=80 @2201 forms natively (s60f).
  * Remaining root (s61): V-int mode FREEZES at 8 post-splash (BOOT-TL mode=8
    constant @1816-2480; web alternates 4/8 every frame). Guest pad sampler skips
    mode-8 frames; the load/demo script's mode waits stall (0254 never taken, mode C
    never reached, demo never ends → post-demo interactive title never arrives →
    Start-late cannot commit: 2BA=0 during load, web-faithful). Native 6A00 family
    runs the byte-tick branch (5B4 +1 byte @6AA4) vs web word-tick (+100/2f) — the
    branch selector diverges post-splash. s58's "frozen mode" was REAL for the
    post-splash phase; s59's determinism proof covered OBJ_TL on/off, not web
    phase-match.
  * => Next: s61 mode-4/8 alternation freeze; then route validation; M3 sound RE.
- **Session 61 (2026-11-27): s60's "mode freeze at 8" was a grep artifact (s60f's
  own log alternates 4/8 every frame). Real root = the assist froze the guest's
  6A36 sound-service countdown; releasing it makes the demo play and Start-late
  commit natively (0244=1 @2452, 0254=1/1506=180 @2484 vs web 2480). Menu
  regression intact. Native port now reaches level-load staging from cold boot.**
  * Re-aggregated s60f/s61a BOOT-TL into mode ranges: full 4/8 alternation
    73-2599, no freeze anywhere. The real gap was 0254 never taken natively
    (no mode C, demo never played), not V-int cadence.
  * Load-chain decode (US ROM): demo script 1562E writes 0244=34 + 284|5 then
    bra 15560 wait loop (jsr 4970/31E0/3A14; tst (4C,a5); bmi exit). 4970 =
    coroutine yield: +4C countdown, +48 = resume PC, 49AA sets +4C=-1 when the
    continuation returns. The 15740 continuation = intro chunk loader
    ((54,a0) counts to 0x127); it completes natively @~1814 then idles at 579C
    re-arming +4C=1 (the 0/1 mailbox oscillation both ports show).
  * Guest consumption lives in 6A36 (main 7FA): bit2 set → 6AB8 5D4 countdown
    (decrement written via the 5D6 wrap); at 0 with bit0 set → 6B38 tail-calls
    506A→5076: 0252=0254, 0244&=FF, 0254=0244, then 5162/70B4/7040/5AEA/55CE.
    s59's "head work only via staged stub" model wrong again — 5076 is
    guest-driven once the countdown runs.
  * s60 assist load rules (284&~5 every frame + 5D4≥0F hold + 5D6=1 hold) froze
    exactly that countdown. s61 releases all three during the committed load →
    0254=34 @1846 (pc 005096), 1506=180 @1847, mode-C demo play @1852+, demo end
    ~2268 (web 2030; demo length rides the emulated pad-history counter).
  * US 5A3E polarity INVERTED vs the EU-derived decode: Start held (5A4A bne) →
    5A96; the 0244=1 commit (write @5AAC) needs Start held AND 284 bit2 CLEAR;
    bit2 set detours to 5A4E (2B4==FFFF → 5AB8 0244=[0A62], else mirror). The
    s60 post_title bit2 supply starved it. s61 post_title emulates the idle
    service (284 &= ~0xF; web post-demo 284=0) → Start@2450 (s61-startlate.input)
    commits @2452; guest 5076 stages 0254=1/1506=180 @2484 (web 2480).
  * Regression s61m: menu climb 025E 4→6→8 and confirm 0244=2 @1250 unchanged.
  * Tooling truths: the US build compiles
    native/build/generated/boogerman_us/boogerman_us_partNN.c (profile-prefixed,
    rdb-instrumented, staged from the ROM at build time); tools/manual-gen (EU)
    and native/generated are reference copies — edits there never reach the
    exe. 5A3E is interpreter-only in the US build; INSN_TL's fixed watch list
    only sees emitted code. Above 4E64 the US/EU shift makes EU-generated
    labels ≠ US PCs — verify against US ROM dumps before trusting EU decodes.
  * => Next: s62 gameplay validation past level load; M3 sound RE to retire assists.
- **Session 62 (2026-11-27): gameplay validation. Native reaches mode-10 (menu
  route) and Start-commit + level staging (Start route), but the level WORLD
  never loads: the spawn-param deposit copies a zeroed source, so obj0 respawns
  as camera (5418) instead of the level controller (5452). Web deposits
  b4/91/2e and runs a live level. Root = the sound-ack-gated level-header
  stager (s58 C8-CA family) never fills the copy source natively (M3).**
  * Routes: web's 5968 menu/Start dispatcher is UNREACHABLE stock — it needs
    2BA==0 AND A65 bit0, which never coincide (pre-demo A65=0, post-demo
    2BA=1; gate snapshots @1800 [f 0 0 0] vs @2399 [f 3 1 0]). Web playability
    is via Start→5A3E (2BA=1). Native menu2 works only because TITLE_ASSIST
    forces the gates. ⇒ the Start route is the correct cross-port entry.
  * US 5968 decoded verbatim: 5D4==F → A65 bit0 → 2BA==0 → 284&9==0 → 050C&80
    (Start edge) → 6F82 + mode-C/5D4=8; A→6060; confirms s56 polarities.
  * Start route phase-matched: native commit 0244=1 @2452, 5076 staging
    0254=1/1506=180 @2484 (web 2480). Then BOTH teardown objects (~2502/2508).
    Web obj0 → 5452→54C0→54EE→5532→5698/56D6/571C (level controller; ASCII
    video @3000 = live level scene). Native obj0 → 5418/541C then 5484/548A
    camera loop; PNG @2900 = TITLE screen. Scroll accums 0690/0A90 never
    seeded natively (menu route too).
  * ROOT: spawn params. Web @2480 writes 0A58=b4/0A5A=91/0A5C=2e (type 2E =
    level controller). Native @2484 the 143C byte-copy loop (move.b (a0)+,d1;
    move.b d1,(a1)+/(a1); dbra) writes 0A58/5A/5C=0 — the source buffer is
    zeroed because the level-header decompress/stager (sound-ack gated, s58
    intro-stager/C8-CA) never ran. Spawn template ROM[3848+d3*4] then picks
    camera (5418) not level (5452). 027E/0280=2d/10 match both ports.
  * Tooling: ram-shot.html gained a coarse 40x28 luminance VID map (dump-dom
    can "see" the screen) + object-cont (1A14/1A6A/1AC2/1B1A, stride 58) and
    spawn-param (A58/A5A/A5C/27E/280) wt addrs; native PNG capture confirms
    screen state. tools/s62-startgame.input / s62-gameplay.input added.
  * => Next: s63 find the 143C copy source buffer + its writer (jsr callers of
    142C), then fix the sound ack (M3) or env-gated assist-seed the header so
    obj0=5452 and the level loads; validate scroll/player vs web.
- **Session 63 (2026-11-27): level-load RE. CORRECTS s62: the 142C/13E8 LZ
  decompressor and the 0A50 header deposit are CORRECT natively; s62's
  "zeroed source" was a measurement artifact (read the even/zero high bytes).
  Also discovered web oracle = EU ROM while native = US, so raw obj-cont
  address comparison (5452 vs 5418) is region-shifted and unreliable. The
  level-world failure is DOWNSTREAM of the header (first level stager skips on
  0A7E=FF). An assist post_title discrimination edit regressed the Start commit
  and was reverted (net engine change zero).**
  * Decode: 13E8 = RAM LZ decompressor (window $FF3422, falls into 142C body);
    13C6 = wrapper (a0=dest from caller, d0=src asset idx via table $9CBC4,
    size=next-cur); 1496 = VDP-dest variant. 515A (US; EU 5162) = level stager:
    d0=0244, word table $6EFE[d0]→asset idx, dest $FF0A50, bsr 13C6. Level 1 =
    asset 5 = ROM $9F010 (size ~0x86). Literal path 143C writes (a2)+ window AND
    (a1)+ dest (single bytes, NOT duplicated); backref path 1454+.
  * Proof decompressor correct: s63a OBJ-TL byte writes @2484 = 0A59=B4,0A5B=91,
    0A5D=2E (spawn params live in ODD bytes); web wt words a58=b4/a5a=91/a5c=2e
    are the same bytes read as words (00B4/0091/002E). s62 read a=FF0A58 v=0 (the
    zero high byte) and wrongly concluded "zeroed source". Header matches web.
  * Region: web/rom/README.md confirms web embeds the EU dump (3,145,728 B,
    checksum DFAE); native runs US. US spawn table $3848 idx2E=5418 (camera);
    EU level ctrl 5452 has no US immediate/table twin ⇒ cross-port cont compare
    invalid. Need a US web oracle for apples-to-apples level validation.
  * Downstream gate: s63c @2484 header writes 0A7E=FF/0A80=FF; 5268 does
    move.w 0A7E,d0; bmi ⇒ first level tilemap stager SKIPS natively. Whether US
    backref output is wrong (codegen) or EU/US headers differ is undecidable
    without the US oracle. 0206 (dest end) logged 00FF, also suspect.
  * Assist experiment: restricting s60_post_title to 0254==0x22 regressed the
    Start commit (s63b no 0244/0254 writes) ⇒ reverted. Measured: 0254=34 through
    post-demo title, =1 at level; 1506=0x160 at title, =0x180 during load/level,
    so the EXISTING post_title (1506==0x160) already disables title-emulation in
    the level — it is NOT the revert-to-title cause.
  * Tooling: tools/s63-scan.ps1 (jsr/jmp/bsr.w/bsr.s/bra/lea/movea caller scan;
    PS5.1 [int16] cast throws >32767, use manual sign-extend). ram-shot wt addrs
    += 0A50/52/54/56/5E. OBJ-TL addresses are full 24-bit (a=FF0A58), grep accordingly.
  * => Next: s64 build a US web oracle; compare full 134-byte header + 0A7E; if
    native diverges, fix backref codegen; else trace the level-controller spawn gate.
- **Session 64 (2026-11-27): US web oracle + level-load RESOLVED. The native
  port LOADS and PLAYS the level world. Full 134-byte level header is
  byte-identical to the region-matched US oracle (0 diffs); 0A7E=FFFF is
  authentic US data (web identical — the 5268 bmi skip happens on web too);
  the controller state machine 541C→5484/548A→54B8→54FC tracks web with a
  constant ~350-frame offset; s62's "camera loop / level never loads" was a
  capture-timing artifact. Right/A probes @3950+ scroll (0698 AB→34A), jump,
  and score 000350 natively.**
  * Oracle: web/rom/boogerman_us.gen.js (gitignored) via embed-assets.ps1 US
    block; ram-shot.html ?rom=us (document.write rom loader) + wtFull=1 (whole
    0A50..0AD6) + 5D4/5D6/686/688 watches. web-US phases: demo commit @1825,
    post-demo title @2057/2065, Start@2100 → 0244=1, 0254=1/1506=180 @2131.
  * s64-headerdiff.ps1 (web WT words vs native OBJ-TL byte/word assembly):
    0 diffs across all 67 words incl. the backref tail 0A60..0AD6 ⇒ the 1454+
    backref codegen is CORRECT; no engine fix needed.
  * Service decode US 6A00-6B00: 284 bit1 + 5D4==F → 5B4 byte countdown (6A28);
    bit2 path increments (6AA4); 5D6 wrap → 5D4 phase. Native runs it
    identically (5B4 D→0 @2545 = web 2196 + 349).
  * Controller: obj base a4=1A0E; +4C=1A5A yield timer, +48=1A56 resume,
    1A14 cont (31E0 = move.l (sp)+,(4,a4) pops a return address; mid-block
    re-entry points 548A/54B2 are intentional ori.b-skip tricks). The 54B8
    wait releases on 1A5A=FFFF (49AA) at +148 frames on BOTH ports; the 157xx
    family is the level entity spawn loop (types 1EF..214 via 4B8C).
  * Gameplay: s64-play.input (Start@2450; RIGHT@3950, RIGHT+A@4250) → PNG @4400
    shows scrolled forest, jump pose, score 000350; web-US counterpart
    (3@2100:40,7@2600:300,8@2900:40) VID scrolls likewise. s62's probes
    @2600-3200 landed pre-level natively — that was the whole "failure".
  * Remaining: native level pipeline runs ~350-1000 frames behind web (offset
    grows after 54B8); quantify/align in s65; boot assists still active (M3).
  * Tooling: s64-webdump.ps1 (MODES/GATES/WT/VID parser), s64-abscan.ps1
    (abs-operand scan), s64-headerdiff.ps1. PS gotcha: a typed [string]$Web
    param constrains the case-insensitive $web local (rename locals).
    run-us-misses logs live in captures-us/<Tag>/err.log (per-tag dir).
  * => Next: s65 phase/timing alignment + transitions/death/pause validation;
    M3 sound RE to retire assists.
- **Session 65 (2026-11-27): Gameplay-fidelity diagnosis. Native PLAYS the
  level on the new build (s65l PNG @4500: jump pose, enemy, score 000400).
  The "growing offset" splits into (1) an intermittent whole-guest FREEZE
  and (2) a 3.3x spawn-window stretch; the pre-spawn pipeline is
  phase-aligned once the boot offset is removed.**
  * Freeze root cause: the 68K music driver takes the Z80 bus (98A30:
    move.b #0,(A11100)) and enters the service tick (981FC) which never
    completes under the cooperative 68K/Z80 interleave — a host-timing
    race. Live-catch evidence: SR=0x2009 (IPL 0), rdb func=098A30,
    crash_trail ends 98B52 cmd-copy -> 98A30 -> 983CE -> 981FA; no
    read-side parks, Z80 not halted. NOT recomp codegen (interp freezes
    too), NOT pacing mode (accurate freezes too).
  * Trace-volume coupling: the wide OBJ-TL HI=2400 tap (~600k fprintf
    lines during boot) slows the host enough to hit the race
    near-deterministically (s65a/b/c/g/h/j all froze ~f1000-1600); the
    narrow OBJ_TL_ADDRS tap is stable (s65k/s65l clean; s64d was clean).
    Measurement rule: use ADDRS lists, not wide HI, for gameplay runs.
  * Engine hardening (submodule 596b892, carried in segagenesisrecomp.diff):
    sound_ack_note() acks A00FE4/A00FAC + 0524/0548/054C the instant the
    guest sets them (SPLASH_ASSIST-gated). Necessary but not sufficient
    alone; the interleave starvation fix itself is s66/M3 engine work.
  * Phase table (s65k vs web-US, input-relative): commit +58 both ports;
    548A/54B8/54FC at +349 constant (= the boot/input offset); spawn
    window 54FC->5572 native 800f vs web 54FC->5662 240f ⇒ the growth is
    an object-cadence gap in the spawn loop. Main loop + V-int mode
    writes are FULL pace on both (0516 = 2 writes/frame); the half-pace
    seen in s64 was object-level only.
  * Boot pace is host-load dependent: identical pre-input configs
    diverged ~275f before the first press (s65k vs s65l) ⇒ fixed-frame
    transition probes cannot land reliably; s66 must phase-lock inputs
    to observed RAM phases. Web oracle also shows run-to-run input-phase
    variance under headless virtual time (webE vs web2/web3).
  * Pause/death/level-exit/damage/scroll-limit validation deferred to s66
    with phase-locked probes (s65l's pause press landed pre-control).
  * Tooling: s65-phases.ps1 (cont/timer/scroll/spawn parser for OBJ-TL and
    web WT), s65-probe.ps1 (live freeze catch + rdb func tally),
    run-us-misses -Accurate; ram-shot watches += 19DE/698/69A.
  * => Next: s66 engine interleave fix + spawn cadence + phase-locked
    transition validation; M3 sound RE to retire assists.
- **Session 66 (2026-11-27): s65's two headline gaps DISPROVEN as measurement
  artifacts. Native is playable end-to-end on the wide tap; no engine freeze
  exists. The real remaining work is phase-matched transition validation.**
  * Freeze disproven: a wide OBJ-TL HI=2400 run to --exit-at-frame 4600
    completes exit=0 with a live level PNG (s66wide). The s65 "freeze" was the
    probe's criterion (crash_trail lacks V-int 004DF0) false-positiving during
    the boot sound-upload: the last 64 blocks are all 98xxx while frames still
    advance. Live catch with the new sched_state cmd showed frame_count
    244->285 over 1.5s, cycle_accum climbing, in_vblank_service=0,
    irq_cycle_debt=0, yield_site=BUDGET — a healthy guest, not a park. The
    probe then killed a healthy run. s65's "host-timing race" was the wide tap
    slowing the host so the 4s poll landed inside the sound-upload window.
  * Engine debug addition (carried in segagenesisrecomp.diff): glue_sched_debug
    + TCP `sched_state` (yield site, in_vblank_service, irq_cycle_debt,
    interleave_active, spin/z80poll streaks, watchdog) — read-only snapshot.
  * Probe corrected: s66-probe.ps1 now uses a vblank_info frame_count delta
    over 1.5s as the liveness test (trail-lacks-V-int alone is NOT a freeze).
  * Spawn-cadence re-measure (s66narrow, clean ADDRS tap, new build): Start
    commits 5418@2509; first spawn span 54FC@2710 -> 5662@2952 = 242f, matching
    web-US 54FC@2360 -> 5662@2600 = 240f. The s65 "800f vs 240f" compared
    native's SECOND 54FC span (2986 -> 5572@3786) against web's FIRST
    (->5662): mismatched transitions, not a 3.3x cadence gap. The second-span
    difference needs a phase-matched re-compare (web capture ends in steady
    54FC), not an engine fix.
  * Boot-pace host-load variance (~275f pre-input) remains real but is a
    harness/pacing property, not a fidelity bug; phase-locked probes remove it.
  * => Next: s67 phase-matched transition validation (pause, death, level exit,
    collision damage, camera scroll limits) vs web-US using corrected probes;
    re-compare the second spawn span phase-matched; M3 sound RE to retire assists.
- **Session 67 (2026-11-27): Phase-locked input scripting + pause validation.
  Pause freezes gameplay RAM natively; first spawn span aligns 242f web==native.
  Camera/health vars and reliable auto-entry deferred to s68.**
  * Phase-locked inputs work with NO engine change: input_script already has
    WAIT_RAM8/16, PRESS/HOLD/RELEASE, DUMP_RAM, SCREENSHOT. Scripts anchor to RAM
    phases (hold-Start-until-WAIT_RAM16 0244=1) instead of fixed frames, removing
    boot-pace variance (pause run committed 0244=1 @2755, pc=005AAC).
  * Pause VALIDATED native: across a 120f pause the object table ($FF0100-01FF)
    and camera/HUD ($FF0600-06FF) are byte-identical (0 word diffs); only the
    level-controller yield timer ($FF1Axx) and audio/service counters
    (0286/0288/052C/052E/0544/0560/0562/056C/056E/0578) keep ticking — music
    continues during pause, gameplay halted. Web-US shows the same signature
    (06D0 anim ticker + 0632 intro countdown freeze, 0516 V-int continues).
  * Spawn span phase-matched: native first 54FC@2710->5662@2952 = 242f equals
    web-US W6 first 54FC@3559->5662@3801 = 242f. The s65/s66 "second span 800f"
    gap is an INPUT-PHASE mismatch (the pause press lands INSIDE native's 2nd
    span but BEFORE web's 2nd span), not an engine cadence bug; a phase-aligned
    input schedule is needed to compare it (s68).
  * Measurement traps corrected: (a) a gameplay script MUST include a title->game
    entry press or it stalls at title and the observed "gameplay" is the attract
    demo; (b) 0698 and 06A0 are NOT the gameplay camera (06A0/06A2 track the
    attract demo; 064E-0674 are background/water anim oscillators); (c) 5D4=0F is
    a boot stage (~f101), not title-ready, and A65=3 is post-commit, so neither
    anchors the entry.
  * Entry reliability finding: hold-Start-until-commit committed in the pause run
    but NOT in the scroll run (boot-variance / pressed-edge interaction) — auto-
    entry must be made deterministic (s68).
  * Tooling: s67-web.ps1 (US dump/shot + wtx custom watches), s67-diffram.ps1
    (full-RAM word diff), s67-scroll.ps1 (per-addr timelines/clamps), s67-native.ps1
    + s67-{pause,scroll,walk}.input; ram-dump.html gained ?rom=us&script=,
    ram-shot.html gained ?wtx=. RAM_MAP.md gained the s67 gameplay-phase table.
  * => Next: s68 deterministic auto-entry + gameplay camera/health/lives discovery,
    then scroll-limit / damage / death / level-exit validation and a phase-aligned
    second-span compare; M3 sound RE to retire assists.
- **Session 68 (2026-11-27): ROOT CAUSE of the s67 hybrid = TITLE_ASSIST itself.
  With it OFF, phase-anchored entry is deterministic (commits f2074 twice) and the
  level PLAYS; gameplay camera + player pos identified; scroll validated both
  directions. s67's "pause" was title-idle; a held START quits to title.**
  * s67 native runs (pause/scroll) had TITLE_ASSIST=1. Its per-V-int 284/A65/2BA
    writes keep the 15xx title supervisor alive AFTER the 5AAC commit, so the
    guest ran the level controller (5418@2811, 0254=1/1506=180) while the display
    stayed title and the gameplay camera/anim stayed dead (06D0=0) — a hybrid.
    The s67 "pause freeze" (01xx/06xx identical + audio ticking) was this hybrid /
    title-idle, NOT a gameplay pause; the "0698/06A0 not camera" dismissal was a
    hybrid artifact.
  * Clean config (TITLE_ASSIST OFF, keep BOOT/SPLASH assist + lockstep): entry =
    WAIT_RAM16 0244=34 → WAIT_RAM16 1506=160 → WAIT 30 → HOLD START →
    WAIT_RAM16 0244=1 → RELEASE. Commits at exactly f2074 (s68d == s68e). The
    guest's own service opens the title natively; TITLE_ASSIST is unnecessary and
    harmful for gameplay. (s68b 8f-PRESS gave the edge but the hold-from-boot s67
    recipe lacked a title-time edge; the assist, not the edge, was the real blocker.)
  * Gameplay camera X = 0698=06A0=06AC (idle 02E3→right 05AE, reverses on LEFT);
    Y = 069A=06A2=06AE; tertiary 069C=06A4=06B0. Player world pos 0222/0224 (X),
    0226/0228 (Y); screen/vel 0216/0218. right.png/left.png show scrolled forest.
  * START semantics: HELD Start (40f) in-level quits to title (s68f/g pause1.png =
    title); the "pause freeze set" is the title-idle set. True gameplay pause
    trigger/timing NOT yet validated → s69. Intro countdown 0632; START during
    intro aborts to title.
  * Tooling: s68-native.ps1 (-NoTitleAssist/-NoSplashAssist, -CaptureFrom/-Every),
    s68-diffbin.ps1 (native 64KB bin word reader/differ, big-endian per word),
    s68-{entry,walk,pause}.input. RAM_MAP s67 table superseded + s68 table added.
  * => Next: s69 true pause trigger + health/lives + damage/death/level-exit and
    scroll-limit validation vs web-US (clean config); phase-aligned second-span
    compare; M3 sound RE to retire remaining assists.
- **Session 69 (2026-11-27): s68's "deterministic entry / gameplay" was a FALSE
  COMMIT (released START before staging). Corrected entry + mode map established;
  the intro→play handoff and pause live in interp-only code → s70 disassembly.**
  * s68/s69a-h entry released START at commit+2 (before the +30f staging), so the
    guest never handed off; the "gameplay" camera/scroll seen in s68d/e was the
    attract demo / limbo, not a committed level. CORRECTED entry: WAIT 300 after
    post-demo title, HOLD START until WAIT_RAM16 0254=1 (staging at commit+30),
    then RELEASE. Verified native commit f2345 / staging f2375 (s69i).
  * Mode map (0244, mirrored 0254): 0=boot, 1=load/intro, 3=gameplay, 34/35=attract
    demos. 1506=160 title V-int / 180 level V-int. 0632=intro countdown (title stays
    on screen during it). 0516=4/8 game loop. Mode 3 with 0516=4 but frozen
    06D0/0222/0632 = PAUSED gameplay (reached only by the multi-press mash).
  * No-input after a true commit aborts to demo at ~staging+1100 (web f3589 ==
    native s69m). START tap/hold during intro = abort to title. Single B/C/A/UP/
    DOWN/RIGHT/LEFT taps or holds at +300/+600/+911/+1000 do NOT confirm play; only
    the cumulative mash (RIGHT,UP,B,DOWN,…) reached mode 3. Confirm is therefore a
    multi-press / interp state machine, not a single button.
  * 068C/068E are camera scratch (written from 06BC−0698 in the scroll routine,
    cleared by init 000AD2), NOT health/hearts. Discard as health candidates.
  * Tooling: s69-native.ps1 (clean default, -TitleAssist to repro), s69-web.ps1
    (web-US full-RAM → native-order bin), s69-{pause,confirm,title,death}-*.input.
  * => Next: s70 disassemble the interp intro/pause state machine (01562E caller,
    0632/0244 writers) to find the minimal play-confirm + pause trigger; then
    health/lives, damage/death/level-exit/scroll-limit validation vs web-US.
- **Session 70 (2026-11-27): built a minimal 68k disassembler over the US ROM and
  decoded the attract/title state machines + all mode writers. CORRECTS s69: 0632 is
  the TITLE attract timer (not an intro countdown) and 06D0 ticks at title idle. The
  post-Start "intro" is a limbo that aborts to demo; mode-3 is written only by the
  attract coroutine (15606), gated by obj0+10/+22/0254. Minimal play-confirm NOT yet
  isolated (blind mash bisect failed) → s71 live obj0 trace.**
  * Tooling: tools/s70-disasm.html + s70-disasm.ps1 (headless-Chrome 68k disassembler
    over web/rom/boogerman_us.gen.js; -Scan finds MOVE.W #imm,(addr) writers; else
    disassembles [start,end)). tools/s70-wt.ps1 parses ram-shot WT timelines.
    Decoder covers MOVE/MOVEA/MOVEM/LEA/PEA/imm-ops/bit-ops/shifts/branches/DBcc/Scc/
    JMP/JSR/LINK/etc; unknown → dc.w. Extension-word order src-before-dst verified.
  * Mode writers (US, -Scan): 0244=3 @015606, =2 @01561A/00612A/00A2CC/018B3E,
    =34 @01562E/008268, =1 @005AAC/014C6E/015E46, =0 @000762/005C8E/09BC22,
    =37 @005C6E, =10 @01AE4A. 1506=160 @0064B2 / =90 @0064BE. 0632/06D0 have NO
    immediate-absolute writers (register/other forms).
  * Attract coroutine (obj0=A4=FF1A0E), 154C4-15730: +10=phase, +16=attract countdown
    (init 190), +22=progress counter, +8=flags, +4C=yield, +48=resume. Phase-1 (154EA)
    polls pad B(bit1)→1554A, Right(bit3)/Left(bit2)→15642 (intro stager), +8 bit11
    (demo-done). +16 expiry→+10=1. Phase-2 (15560): +10==1→1562E demo(34); else
    0254==0 & +22<200 (or 0254!=0 & +22<C0)→155AC clears player vars + 15606 mode 3;
    +22>=threshold→1561A mode 2. So mode-3 needs the coroutine in phase-2 with +10!=1.
  * Title dispatcher 5960 (US): needs 05D4==0F AND A65 bit0 AND 2BA==0 AND 284&9==0,
    then Start-edge→6F82/menu; A-edge→6060. On US web 25E/5D4/A65/2BA never coincide
    stock ⇒ START/A/B at first title do NOTHING (s70wS1/A1/B1 identical to no-input).
  * Start-commit 5A36: needs 2BA!=0, Start-held(0502&80), 284&4==0 → ORI#5,0284 +
    0244=1 @5AAC. (2BA must be set by the pad-history mirror; wt under-reported it.)
  * CORRECTED semantics: 0632 cycles 5f→0→60 at TITLE idle (attract timer), 06D0 ticks
    there too; both keep cycling post-Start (limbo) until abort→demo @~staging+1100.
    So s69's "intro countdown ~950f" was the title timer continuing, not a level intro.
  * Web empirical: first-title START/A/B no-op; post-demo RIGHT/LEFT no-op; first-attract
    B-hold no-op, RIGHT-hold only restarts attract; post-Start+RIGHT-hold(300f) aborts to
    demo (s70wSR 244=34@3625); reconstructed 8-press mash did NOT reach 3 (s69 mash is
    timing-sensitive; exact frames not persisted).
  * => Next: s71 recover exact s69 mash + live-trace obj0+10/+22/0254 (and 2BA) to find
    the minimal mode-3 branch condition; mirror on native; then pause trigger; then
    health/lives + damage/death/level-exit/scroll-limit vs web-US.
- **Session 71 (2026-11-27): ISOLATED the minimal play-confirm (START + one DOWN tap)
  and mirrored it natively (deterministic mode-3 @2854 via 015606). Recovered the exact
  s69 mash from s69wmash2 WT and discovered the pre-staging "mash" was the game's own
  attract PLAYBACK (pad-history mirror), not user input. CORRECTED pad bits (&2=DOWN,
  MD B=0x10) and START-in-level semantics (= level RESTART, not pause/quit). No pause
  button exists among START/B/C/A/Mode/UP/DOWN; s69 "PAUSED" was the limbo/intro.**
  * Pad-history playback: while 2BA=1 (post-demo title f2065-2523) the 5A36 mirror
    overwrites 0502 from the FFFE00 history ring each frame; only a held START passes
    live (5A4A bne skips the mirror). So the s69/s70 pre-staging RIGHT/B/DOWN/C pattern
    is guest-generated attract playback, identical across runs — user taps there are
    invisible. This is why single-button pre-staging probes "did nothing".
  * CORRECTED s70 pad labels: 0502&2 = DOWN (not B); MD B=0x10, C=0x20, A=0x40,
    Start=0x80, Up=1, Left=4, Right=8 (web input.js LR.B=0→MD B=0x10). Phase-1 1550C
    &2→1554A is the DOWN join path; 15642 Right/Left = intro stager.
  * Minimal confirm (web s71wK): START hold @2450 (commit 2451/staging 2484) + DOWN tap
    @2900 (staging+416) → 0244=3 @2977, 0254=3 @3007, obj0 reinit level-ctrl @3053.
    RIGHT/UP/B post-staging alone do NOT confirm (s71wD/E/F); the s69 "multi-press mash"
    was playback + this one DOWN. DOWN window is late-staging (+416 ok, +116 fails
    s71wN); web has run-variance, native +400 is reliable.
  * Native mirror (s71n1, s71-entry.input): WAIT 0244=34→1506=160→WAIT300→HOLD START→
    WAIT 0254=1→RELEASE→WAIT400→PRESS DOWN4→WAIT 0244=3. Commit 2345/staging 2375/
    mode-3 2854 (pc 015606). Deterministic. Level opens with a LONG lab story-crawl
    cutscene (s71n2/n3/n4) before the swamp field; field+scroll validated s64/s68.
  * START in TRUE gameplay = level RESTART: tap or hold re-commits 0244=1 (web @3400)
    → re-staging 254=1/1506=180 @3432 → frozen limbo (needs DOWN again). NOT pause and
    NOT quit-to-title (s68 "hold quits" was the false-commit limbo). s71wP/R1.
  * Pause probe: B/C/A/Mode/UP/DOWN taps and START tap/hold in-level produce no
    mode-3+frozen-world pause; s69 "PAUSED (mode3+0516=4+frozen)" reinterpreted as the
    post-restart limbo / intro wait. True pause trigger absent or non-button (s72).
  * Tooling: tools/s71-wt.ps1 (windowed WT parser, -From/-To), s71-{entry,play,field,
    skip}.input. s70-wt.ps1 reused for full timelines.
  * => Next: s72 get past the lab cutscene reliably (find skip trigger or auto-advance),
    then health/lives vars + damage/death/level-exit/scroll-limit validation vs web-US
    in the true field; phase-aligned second-54FC-span compare; M3 sound RE.
- **Session 72 (2026-11-27): s71 mode-3 "play" CORRECTED — 0244=3 is the lab
  story-crawl (fixed ~3200f, auto-advance, NO button skip); 0244=10 ($01AE4A) is the
  TRUE gameplay mode (level card "FLATULENT SWAMPS LEVEL 1" then the swamp field).
  Native field reached deterministically; but native HORIZONTAL input is dead in the
  field (TH=1 pad phase), the remaining playability blocker.**
  * Mode map corrected: 3=crawl, 10=field. Native timeline (s72n2): demo 1815 (01562E)
    / START commit 2345 (005AAC) / mode3 2854 (015606) / mode10 6056 (01AE4A); crawl
    3202f ≈ web 3207 (web mode3 2977 → mode10 6184). Crawl auto-advances; B/C/A taps
    mid-crawl do NOT skip (web s72wB/C/D all 6184). s72-field.input reaches the field.
  * Crawl coroutine $01AE16-01AE4A: +38 countdown, pad poll 01AE70 (only buttons
    >=0x0F call 6F82; directions ignored), +4C yield expiry → 01AE4A mode10 + 0284|=5.
  * True-field vars confirmed vs web-US idle→RIGHT diff (s72wE/F): camera X
    0698=06A0=06AC (0→0527), player X 0222/0224 (0→0517/0677), screen 0216. The s68
    vars ARE valid in the field; they read 0 during the crawl / idle-at-left edge.
  * s72 "direction-input BLOCKER" SUPERSEDED by s73: it was a SCRIPT-SYNTAX error
    (HOLD takes no duration; "HOLD RIGHT 800" ignored the 800), NOT an engine bug.
  * Tooling: s72-web.ps1 (budget-param ram-shot; s69-web's fixed 60s budget starves
    >~3600f), s72-field.input, s72-right.input, s72-interp.ps1.
- **Session 73 (2026-11-27): s72 blocker RESOLVED as input-script syntax — native
  horizontal play VALIDATED byte-identical to web-US. The native port IS playable
  (scroll + jump); health/lives + damage/death/level-exit need hazard targeting (s74).**
  * Root cause: input_script HOLD takes NO duration (holds until RELEASE); PRESS btn N
    is the timed form. s72's "HOLD RIGHT 800" set the mask but advanced 0 frames, so
    DUMP/EXIT fired next frame and RIGHT never held. IO trace (env-gated, added then
    reverted) proved pad/TH model correct (START TH=0 ret=13, DOWN ret=31); pad=0008
    simply never asserted because the hold span was 0.
  * Corrected s72-right.input (HOLD RIGHT + WAIT 800 + RELEASE): native 0502=8 during
    hold, player X 0222/0224=0517/0677, camera 0698=0527 — EXACTLY web-US (s72wF).
    s73n2 r.png shows scrolled field. Native scroll/jump fidelity confirmed.
  * Scroll behavior: continuous RIGHT stops at the first pit (player X stays 0517);
    crossing requires jumps. RIGHT + repeated PRESS A hops platforms (s73n4) but did
    not die (lives stay x2) ⇒ health/lives not isolated yet.
  * Deferred to s74: health/lives vars, damage/death/level-exit/scroll-limit vs web-US
    (target hazards / force pit death), second-54FC phase compare, pause.
  * Tooling: s73-damage.input, s73-death.input, s73-webdump.ps1 (budget-param ram-dump).
    NO engine change (IO trace reverted); gitlinks stay 9907e77f40/6f705f2.
  * => Next: s74 health/lives + damage/death/level-exit/scroll-limit vs web-US with
    hazard targeting; second-54FC phase compare; pause; then M3 sound RE.
- **Session 74 (2026-11-27): gameplay-validation boundaries mapped. Native
  input/scroll/jump confirmed (s73); progression past the first screen is
  platforming-gated, and fall-out-of-bounds is a reposition (no life loss).
  health/lives + death/level-exit/scroll-limit need dedicated RE or a solved input
  route (s75); pause = no button pause (s71).**
  * Progression: continuous RIGHT stops at first pit (X=0517); RIGHT + periodic A
    hops (s74-exit.input, 20 hops) do NOT cross — player blocks at the first pit/wall
    (0222/0698 stay 0517/0527). Crossing needs precise platforming, not blind scripts.
  * Forced death attempt: WRITE_RAM16 player Y (0226/0228) below field (s74-kill.input)
    respawns player at start (0228→0148) WITHOUT lives decrement (stay x2) ⇒
    out-of-bounds Y is a reposition, not a death. Player world Y = 0226/0228 confirmed.
  * Enemy-contact damage (s74-hit.input) and pit-jump (s74-death.input) did not
    converge blind ⇒ health/lives vars still not isolated.
  * Pause: no button pause (s71 probes); restated, not a button.
  * second-54FC phase compare deferred (needs PC trace in mode-10) → s75.
  * Tooling: s74-{death,hit,exit,kill}.input. NO engine change; gitlinks stay
    9907e77f40/6f705f2.
  * => Next: s75 RE the death/respawn + HUD routines to pin health/lives addresses (or
    solve a rightward input route), then damage/death/level-exit/scroll-limit vs
    web-US + second-54FC; M3 sound RE.
- **Session 75 (2026-11-27): health/lives PINNED via HUD + BCD/death RE; native
  object-logic divergence discovered (FF0100-01FF empty vs web live) = root-cause
  lead for damage never converging; death requires the interp-only damage routine.**
  * HUD RE: func_00644C draws lives (022E) + score-mid (0232) BCD digits via
    0066A6/A8 (nibble → tile $86A8); func_006546 renders bars from 023C/023E via ROM
    tables $666A/$6674; gate A65 bit0 clear && 0246!=0.
  * health = 023E (max 0x20): forced 0x10 → half bar, 0 → empty + weakened pose
    (s75n3 m1/k3 PNGs). 023C = twin meter (pickup $003640), not the visible bar.
    lives = 022E BCD ("x2"); score = 0230/32/34.
  * Raw-ROM abs-operand scan (generated-C grep + OBJ-TL see emitted code only)
    located interp-only routines: lives dec $0035A2 / inc $0035C4; score inc
    0035E4/3600/361C; health pickup 003640/003660 (+8 clamp 20); death handler
    $003680 (obj+30=1A3E state 2/3, 024A=FE, 05E2|=1). Object table $FF0AAA stride
    0xE slot=obj+0xC (+0 X screen, +2 Y, +4/6 size, +8 flags).
  * Health=0 alone NEVER dies (web-US keeps forced value; weakened pose only) ⇒
    death only via damage routine (interp-only; candidates $00F2xx/$0123xx) → s76.
  * DIVERGENCE: native FF0100-01FF active-logic table EMPTY vs web live (handler
    ptrs 8D2E/8AF8/83CE; 01B2=1A0E); native player coroutine 1A5A/1A62 out of phase;
    native health write restored-then-zeroed while web retains ⇒ native object
    system diverges (enemy logic absent ⇒ blind damage never converges). s76 root-cause.
  * Web oracle wr= write-schedule hook added (ram-shot/ram-dump; guest byte g at
    buffer g^1 — first attempt hit 023F, fixed). Phase-matched dumps s75wA/B.
  * Tooling: s75-{kill,half,meter,hit2}.input; -Wr on s72-web/s73-webdump. NO engine
    change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s76 root-cause native object-logic divergence (FF0100 allocator gate;
    raw-scan 00FF0100/01B2 refs), then damage/death/respawn + level-exit/scroll-limit
    vs web-US + second-54FC; M3 sound RE.
- **Session 76 (2026-11-27): object-logic divergence LOCALIZED to the interp-only
  level-object SPAWN (upstream of dispatcher); gate hypotheses ruled out.**
  * Phase-aligned entry dumps (s76n1 e0-e3 vs s76w0 @6184): web mode-10 entry already
    has 22 objects (0180=0016) + handler/ctx entries; native 0180 stays 0 at +0/60/300/800.
    So the level-object spawn NEVER runs natively (not populated-then-cleared).
  * FF0100-01FF layout: (state,handler-ROM-ptr) pairs + long RAM ctx ptrs (FF1A0E player,
    FF220E/FF182E/FF2222 props) + 0180=count/0182; 01F6/01FA/01FE = system-coroutine resume
    PCs (web 0C3E/0BEC/07C2 vs nat 0C3E/48C4/079A at entry).
  * Dispatcher $000BEC gated by FF0A48-0A4E; at +800 0A48=0008 on BOTH yet web 0180=0013,
    nat 0 ⇒ dispatcher runs on both; native simply has NO objects ⇒ root cause is the
    SPAWN/allocator, NOT a dispatcher gate.
  * Ruled out: 0284 (nat =5 at entry decays 5→2→0 by +300; web =0; forcing 0 via
    s76-gate.input did NOT populate table). 0A48-0A4E equal at entry (0) and +800 (8).
  * Spawn is INTERP-ONLY: no emitted-C immediates for handlers 8D2E/8AF8/83CE/8674/81E4;
    no LEA/MOVEA.L #FF01xx base loads; OBJ-TL shows emitted boot writes to 0180/01B2 (=0)
    but never the field count/player-ctx. Raw-scan 00FF01xx = 224 hits (mostly data/HUD
    cursor bound FF01E0 @0072EC/007306 = text renderer, dead end).
  * Guest yield $004970: +4C countdown dec/scheduler-pass, +48 resume JMP; native resume
    chain diverged at boot ⇒ spawn coroutine never resumed. s77 = trace resume chain
    (01F6/01FA/01FE) boot→field + interpreter coverage to locate & promote the spawn block.
  * Tooling: s76-{entry,gate}.input; s76a/b/c-disasm; s76n1/n2, s76w0. NO engine change;
    gitlinks stay 9907e77f40/6f705f2.
  * => Next: s77 locate+promote interp-only level-spawn (trace coroutine resume chain),
    then damage/death/respawn + level-exit/scroll-limit vs web-US + second-54FC; M3 sound RE.
- **Session 77 (2026-11-27): damage routine + object-create PINNED (interp-only); spawn
  still never invoked natively; no general interp-trace knob exists ⇒ s78 add one.**
  * JSR-target scan of object accessors: object create/position = $011104 (calls 350A X +
    3520 Y, JMP 3450); death-handler callers = $01090E (enemy handler) + $01CB7C.
  * APPLY-DAMAGE = $0037C0 (D0=amount, e.g. 0x50 at 010900); health-setter $003790 (D0=0xBF
    at 01112C). Both + 011104 + 010880 ABSENT from emitted C ⇒ interp-only (confirms s75).
  * Enemy handler 010880: obj+16 type 40/20/01 selects resume D358/D380; on hit calls
    37C0→6F82→3680(death)→3538(deactivate). Damage/death chain now fully mapped.
  * Level-load "idles 579C" = completed VDP-DMA-setup RTS (5784 loads regs BC/BD), NOT a
    wait gate ⇒ parked-coroutine hypothesis not a sound-ack wait at 579C.
  * NO general interpreter trace: GENESIS_CALL_TL/INSN_TL are fixed-watch lists, emitted-only
    (reverse_debug.c). Locating the interp-only spawn caller needs an env-gated interp block
    trace (engine .diff) or static RE of the level-object parser ⇒ s78.
  * Tooling: s77a/b/c/d-disasm. NO engine change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s78 add env-gated interp block trace (or static RE level-object parser) to locate
    + promote the spawn; then damage/death via 0037C0 + level-exit/scroll-limit vs web-US +
    second-54FC; M3 sound RE.
- **Session 78 (2026-11-27): s75/s76 "object-logic divergence" RETRACTED (FF0100-01FF is the
  68K stack, not a table); native port confirmed PLAYABLE (move/jump/score/death/respawn).**
  * $FF0100-01FF = supervisor stack: only A7 imm load is 00031C LEA $FF0200,A7. The s75/s76
    "handler ptrs / 0180 count / 01B2 player ctx / spawn never runs" were stack words. The
    real object table $FF0AAA + player ctx $FF1A0E are byte-identical web vs native at
    phase-aligned field entry ⇒ objects spawn and run natively.
  * s76 compare was also phase-mismatched (web 0244=3 crawl vs nat 10 field). Correct
    field-phase web dumps (s78w1/w2/w3) match native e0/e2/e3 on all gameplay vars; +300
    full diff = 207 words, all stack/sound/scroll/sub-frame phase.
  * B = JUMP (isolated s78n1; A/C/UP inert). s74 "can't cross first pit" used A — scripting
    error, not a port bug. With B jumps (s78-route) native shows the full loop: progress,
    score, death→fade→respawn, lives 022E 02→01. Interp damage 0037C0 executes (coverage).
  * s77 003680/0035A2 NOT on the observed death path (register-indirect dec; refine s79);
    00A234 = lives==0 game-over check. Native/web route outcome differs by ~128f entry
    phase (native died, web survived) — mechanics shared.
  * Engine fix (segagenesisrecomp.diff): --exec-coverage-out now dumps on script-EXIT (was
    silently ignored); 7676 interp PCs for the route. Usable interp-visibility knob.
  * Tooling: s78-{jump,route}.input; s78a/b-disasm; s78n1/n2/n3, s78w1-w4; -ExecCov on
    s69-native.ps1. Gitlinks stay 9907e77f40/6f705f2.
  * => Next: s79 pin the register-indirect lives-dec + death/respawn handler on the observed
    path; solve a full level route to the exit/scroll-limit vs web-US; then M3 sound RE.
- **Session 79 (2026-11-27): death/respawn chain PINNED via write-tap writer PCs (no engine
  change); s75 lives inc/dec labels corrected; tighter jump cadence survives + crosses pit.**
  * Used existing tap GENESIS_OBJ_TL_ADDRS=22e,23e,24a,5e2,1a3e,244 on the s78 death route;
    interp writes go through m68k_write8/16/32 ⇒ real writer PCs. Lives DEC = $0035C4 (SBCD,
    store $0035DC) called by respawn-init $007FA6; lives INC = $0035A2 (s75 had them swapped).
  * Chain: enemy damage $00FA0A (SUBI.B #4,023E)→003790; player-hit handler $003744 (death
    branch $003780 obj+30=1, clear $003734); fade/respawn coroutine $00A0xx (00A062 024A=1,
    00A17E 024A=FFFF, →00A234 lives==0); respawn/reinit $007Fxx (007FA6 dec, 007FBC health=20,
    007FD8 state2). Confirms s77 003680/0035A2 NOT on the observed path.
  * Route (s79n2, B8/WAIT40): SURVIVES (lives2/health32), crosses first pit (cam 0698=0575),
    score increments; end reaches level-card boundary (0244=10,1506=232) = exit/restart
    transition, confirm vs web s80. s78 cadence B6/WAIT90 died on enemy contact ⇒ cadence is
    the survival lever. Full route to exit/scroll-limit + second-54FC still open.
  * Tooling: s79-{death,route}.input; s79a/b/c/d/e-disasm; s79n1/n2. NO engine change;
    gitlinks stay 9907e77f40/6f705f2.
  * => Next: s80 solve full route to exit/scroll-limit vs web-US + confirm end-card transition;
    phase-aligned second-54FC-span compare; then M3 sound RE.
- **Session 80 (2026-11-27): end-card = death/respawn (NOT exit); forward block at cam 0575;
  full route still open.**
  * Long route (32 jumps B8/WAIT40, s80n1) dumps every 8: g2 alive cam0575/lives2 → g3 respawned
    cam0010/lives1 ⇒ the s79 "end card" is the respawn card (a life is lost; an exit would not
    decrement lives). Web-US same route (s80w1) shows card @8820 then life drop @8933 ⇒ same
    semantics, later phase. Closes the s79 exit/restart question.
  * 1506 = level-card timer: field-entry ramp D1→E8 via 0072CC, hold E8 via 0072D4, re-ramped on
    respawn. 024A fade flag set=1 by 00A062, cleared=FF by 005832. s80n1: 00A062@7137→005832@7596
    →0035DC(lives2→1)@7787 (reconfirms DEC store).
  * Forward block at player X~0565/cam0575 (enemy cluster past first pit): B8 dies, B12 stuck then
    dies (s80n3), A attack inert (s80n2). Cadence alone does not solve the level ⇒ s81.
  * Tooling: s80-{long,atk,jump12}.input; s80n1/n2/n3; s80w1. NO engine change; gitlinks stay
    9907e77f40/6f705f2.
  * => Next: s81 identify the 0575 obstacle / correct attack or jump-on-enemy (or derive a working
    route from web-US) to reach exit/scroll-limit; phase-aligned second-54FC; then M3 sound RE.
- **Session 81 (2026-11-27): attack buttons RE'd (A=flick/C=burp/DOWN-air=fart boost); blocks 1-2
  solved; route to cam 0CAB; second-54FC span parity confirmed.**
  * Player action dispatcher = interp 0080AE-0092xx (ctx A4=FF1A0E). Idle 008156: A-edge→009EF2
    flick gated 023C>0 (ammo); C-edge→009806 burp charge gated 023E≥4; DOWN→008642; UP→00842E;
    A+B+C→0082AA. Walk 0089C6: A-edge→008F10 flick, no C. Jump: DOWN-air→009168/009180 fart
    boost (vel EF70); A-air→0091E4 flick. s80 "A inert" = A pressed mid-air (no A test there).
  * Block 1 (cam 0575) SOLVED: grounded flick (s81n3 ammo 20→1C, score 600, cam 062C; s81n5
    passes alive lives 2). Obstacle 2 = slope enemy ~065F (flick whiffs uphill): fart boost
    clears it (s81n6 cam 07AD). s81n9 (flick 3→boost) passes both: cam 0C78 @jump35 lives 1;
    dies at obstacle 3 ~0CAB ⇒ full route to exit open (s82). Stomp pinned 003744 (player
    above enemy ⇒ kill; else player death flag 0266=1).
  * Second-54FC span phase-aligned MATCH: native @6224 (mode10+168) bytes C7 C3 C3 03 C3 C0 C8
    00 = web @6354 (mode10+170) high bytes; writers 001440/001476. GOTCHA: OBJ_TL_HI default
    0x2212 filters taps >2212 — raise HI to tap 54FC.
  * Tooling: s81-{probe,atk2,long,stopC,boost,combo,burp,early}.input; s81n1-n9; s81w1;
    s81a-g-disasm. NO engine change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s82 complete the route to exit/scroll-limit (per-obstacle stomp/flick scripting
    using 003744 stomp condition; obstacle 3 at ~0CAB); then M3 sound RE.
- **Session 82 (2026-11-27): obstacle map + cam-locked probing method; thorn cluster is the
  true first blocker; death-fade locks input. Route to exit still open (s83).**
  * Cam-locked method: WAIT_RAM16 on cam 0698 (values on the 3-grid, cam steps 3/frame) makes
    each action fire at a stable WORLD position regardless of capture drift. Fixed-count
    cadences are NOT phase-stable: DUMP_RAM/SCREENSHOT consume guest frames, so the same
    script prefix lands at different cam across variants (s81n9 g4=0499 vs s82a m1=03D9).
  * Obstacle map (cam X): (1) THORN-BUSH cluster ~02AF-0350 (green+brown spikes, NOT a pit) —
    kills EVERY cadence at ~f7110 (deathflag 003778); single B8 jump and single boost both
    land in it (boost airtime ~85f covers ~0x100). (2) Slope WALL at 0527 (cannot walk up;
    cam freezes) with yellow slope enemy ~05A0-0780 — needs boost. (3) Bridge over water
    ~0C00-0CAB with red walker (obstacle 3, kills at 0C78). Max scroll reached 0CAB.
  * B=jump VERIFIED on flat (s82g: FF050C pulse→00903A flag 1A16=1→Y arc E8→AE→land). But once
    deathflag 0266=1 (death-fade) input is IGNORED and the corpse slides; cam-locked stages
    are consumed on respawn ⇒ route stalls at the wall. Fixed cadence survives respawn
    (keeps jumping). ⇒ cam-locked alone insufficient; must avoid the thorn contact outright.
  * Score BCD lives at 0237-0239 (written by 0037C0 add routine), NOT 0230-34. lives=0 respawn
    resets cam to 00D7 (level start; grinning tree = start decor), score cleared later.
  * Tooling: s82a-k.input; s82a/b/c/d/e/f/g/h/i/j/k captures. NO engine change; gitlinks stay
    9907e77f40/6f705f2.
  * => Next: s83 clear the thorn cluster (double-boost / stomp / flick-on-thorn test) then
    slope+bridge to exit/scroll-limit; then M3 sound RE.
- **Session 83 (2026-11-27): WAIT_RAM16_GE opcode; thorns survivable run-through; hurt
  input-ignore windows + knockback break cam-locked world offset; slope staircase/gap map;
  RELEASE-after-landing safe block; route to exit still open (s84).**
  * ENGINE TOOLING: input_script.c gained OP_WAIT_RAM16_GE (>= wait) because cam equality
    waits stall: thorn-hurt knockback makes cam step +1/+2 (f7153-7185) and SKIP grid values
    (032F→0331). GE is monotonic-safe while running right. Rebuilt BoogermanRecomp_us;
    engine work carried in native/segagenesisrecomp.diff (regen base→worktree).
  * s82 "thorn cluster kills every cadence" REFINED: run-through costs ONE hurt (0266 pulse
    003778, cleared 2f later by 00A040), lives stay 02, health bar full; flick kills one bush
    (+50 score 0239). s82 deaths were accumulated jump-landings in the cluster, not run-through.
  * HURT ⇒ ~20-30f INPUT-IGNORE window (ammo 023C taps prove swallowed flicks/B8) AND knockback
    displaces player screen-x ⇒ cam-locked ≠ world-locked after hurt (s83d-m identical guest
    traces despite different post-boost ops). Ammo 023C taps (00F0AC dec) decode flick fires;
    score 0239 taps (0037F2) decode kills.
  * Slope = STAIRCASE: platform 1 top cam 0527-0580 (~80px step; plain hop apex ~40px cannot
    climb; single boost 04E0 lands ON top ~0560), then GAP cam 0580-0630 (walk/hop-short =
    fall death ~7761), platform 2 + enemy 2 ~065F-0680 (higher ground; horizontal flick whiffs).
    Landing contact/projectile hurt at 7337 ⇒ ignore window swallows the gap hop ⇒ fall.
  * Re-boost ALLOWED (vel 1A46=EF70 twice, s83f) but anim-gated ~+64f after boost1 ⇒ tight
    double-boost impossible; double-boost from ≤0480 hits wall side (cam freezes 0527).
  * SAFE BLOCK (s83n): boost 04E0 + WAIT110 + RELEASE ⇒ player ALIVE standing at gap edge
    057C, no death. Walk/release/hop cycles (s83o) execute fully (p1-p4+end dumps) but plain
    hop reach ~0x5A < gap 0x50+edge ⇒ lands IN gap ⇒ death. Gaps need BOOST per crossing.
  * Tooling: s83a-o.input; s83a-o captures. Gitlinks stay 9907e77f40/6f705f2.
  * => Next: s84 cycles with BOOST (B8/W6/DOWN6) per gap/step instead of plain hop (or stomp
    platform-1 enemy then walk); then bridge walker + exit/scroll-limit; then M3 sound RE.
- **Session 84 (2026-11-27): slope staircase mapped (wall1 0527 / wall2 0587); s83 "safe block /
  gap" RETRACTED (it was a death-freeze); 00372C=death vs 003778=hurt; spitter killed by 3 flicks;
  jump/boost pad mechanics pinned; plat2 enemy cluster blocks route (s85).**
  * s83n "alive at gap edge 057C" was WRONG: 00A1F6 is the DEATH coroutine (zero vel, yield to
    fade, lives check 00A234); 002F4A 1A46=FFFF is the death object-table wipe. The 057C/0587
    "cam freezes" were death-freeze / wall-stop, not a safe ledge. There is NO fall-gap at
    0580-0630; past wall2 the slope is walkable until the plat2 enemy cluster.
  * HIT TYPES: 003778 store = survivable hurt (thorn, knockback 00A0AA, resume); 00372C store =
    FATAL contact → 00A1F6 death-freeze → object wipe → 0035DC lives dec (~+200f). Health 023E
    does NOT decrement on either (death is flag-driven, not HP). s82 "max scroll 0CAB" was wrong;
    no s82 run passed 065F (s82a-k last cam ≤065F). Bridge/exit still UNREACHED natively.
  * SLOPE = 2 walls then plat2: wall1 cam 0527 (boost1 @04E0 clears, lands ~0531); walk to wall2
    cam 0587 (freeze); boost2 at wall2 (after re-boost gate) clears, lands ~05A2; then plat2
    enemy cluster cam ~0620-0680 = enemy3 (small thorn-walker, same height) + crested walker
    (uphill, throws red spike projectiles). Walk contact = 00372C death.
  * SPITTER (slope-base bush ~0510-0530, bubbles arc onto plat1 landing zone) killed by grounded
    flicks at 0480/04A0/04C8 (3 presses; the killing shot fires ~7319 mid-boost1). With it dead,
    boost1 landing is safe and slope walkable. 2 flicks (drop 04C8) ⇒ death 7341.
  * JUMP/BOOST PAD MECHANICS (FF0502/050C taps): B1 (1-frame) is INVISIBLE to the edge register
    (no jump). B≥2 jumps; B-held-in-air OR DOWN-held-in-air ⇒ boost EF70 (009158/009194) at +2-4f.
    So B8/W6/DOWN6 = boost; a "plain hop" is NOT simply B2 (it auto-boosts). 009168 (DOWN-held-at-
    jump, anim CC16) is the no-boost variant but DOWN-held-in-air still boosts. Stomp cadence with
    plain hops not yet achieved; plat2 crossing deferred to s85.
  * Tooling: s84a-j.input; s84a-j captures; s84d1/d2 disasm (00A1C0-280, 002F00-90). NO engine
    change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s85 cross plat2 (measure flick range from stand; boost-from-distance to stomp crested
    walker; or web-oracle-guided cadence), then bridge walker + exit/scroll-limit; then M3 sound RE.
- **Session 85 (2026-11-27): plat2 enemy cluster CROSSED (flick enemy3 + boost-stomp crested);
  native route advanced 065F→~0B2x into water/bridge area; bridge walker + exit roll to s86.**
  * FLICK RANGE: grounded flick from stand 05C0 whiffs at ~0x7D; at ~0600 (gap ~0x40-0x50) kills
    enemy3 (+50). Flick travels at player height ⇒ misses the higher crested head; uphill enemies
    need BOOST-STOMP. Crested spikes fall short at 05C0 ⇒ standing there is safe.
  * CROSSING RECIPE (s85c/d, alive, score 300): s84 prefix + WAIT24 RELEASE + W10 + HOLD RIGHT W25
    + RELEASE + W4 + A6 (enemy3) + W6 + B8/W6/DOWN6 (boost-stomp crested) + W60 + W90 + HOLD RIGHT
    W60 + W60 ⇒ water/bridge platform cam ~0745. Then A6×2 + HOLD RIGHT W100×2 + boost ⇒ cam ~0A7x.
  * WATER/BRIDGE AREA cam ~0700-0B2x (not 0C00): lower platform over water + plank bridge + left
    spitter; higher right platform nest + spikes bush; fire-walker platform bottom-right. Wall at
    ~0A7x; boost up-right → ~0B2x but descent contacts fire-walker/spike ⇒ death 8455 (s85e).
    Bridge red walker ~0C78 + exit/scroll-limit STILL unreached natively.
  * Tooling: s85a-e.input; s85a-e captures. NO engine change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s86 water/bridge platforming (kill fire-walker, avoid higher-platform spikes) to
    bridge walker ~0C78 + exit/scroll-limit; then M3 sound RE.
- **Session 86 (2026-11-28): water/bridge CROSSED and level-1 EXIT/scroll-limit (cam 0CAE) REACHED
  natively; bridge red walker ~0C78 reached; level-complete transition fires. Trunk-wall + ledge
  double-boost cadence pinned; yellow slope-walker boost-stomped; fire-walker bypassed (optional).**
  * The "pit" right of the lower platform at cam 0A75 is a SOLID dark trunk column (screen x~203-244),
    NOT open air: RIGHT held ⇒ no movement and no vert-vel writes; grounded flicks whiff (fire-walker
    sits beyond it and LOWER). Route must go OVER it via the higher ledge, not walk off.
  * Higher ledge: left part = nest (safe landing); right part = green spikes bush = FATAL from above
    (s85e/s86d landing deaths 8455/8495). Double-boost drifts tuned: boost1 HOLD RIGHT W40 lands on
    nest (cam ~0B1x); boost2 (after ~+40f re-boost gate) HOLD RIGHT W50 clears spikes and lands ledge
    right / slope top (cam ~0B6x). W20/W40 too short (land back on lower / trunk); W100 overshoots
    onto spikes (death).
  * Yellow slope-walker (ledge right, patrols down-slope): flick whiffs (it is LOWER than player
    flick height); BOOST-STOMP with HOLD RIGHT W30 drift kills it (+50 @8539). Then walk down-slope.
  * Fire-walker (orange flame, small platform bottom-right at cam ~0A7x) BYPASSED via the ledge; never
    killed (optional objective, not required for the route).
  * BRIDGE reached natively cam ~0C7x-0C9x (plank bridge over water); red walker ~0C78 visible on it
    (not killed); score 750. Scroll-limit/EXIT cam 0CAE @8651 (matches s82 web ~0CAB); reaching it
    triggers level-complete → level-card transition (mode 10 @8869). Level-1 exit REACHED natively.
  * Tooling: s86a-f.input; s86a-f captures. NO engine change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s87 verify level-complete→level-2 load natively + optional red-walker kill / exit cadence
    polish; then M3 sound/Z80 RE to retire assists.
- **Session 87 (2026-11-28): s86 "level-1 exit / level-complete" RETRACTED — reaching cam 0CAE was a
  DEATH (bridge red-walker contact), not a level clear; the mode-10 card @8869 is the death→respawn
  re-showing the level-1 intro. Level-2 load still UNVERIFIED; the red walker is the true gate (s88).**
  * s87a extended s86f past the card: 00372C (FATAL) @8635 at cam ~0C6x-0C7x, 0035DC lives 02→01 @9059,
    00508E/005096 mode/0254=10 @8869 + 002F4A object-wipe @8870 = the DEATH coroutine. The
    "FLATULENT SWAMPS LEVEL 1" card is the respawn intro; post-card field (p7-p12) = level-1 START
    (grinning tree, cam reset) with the yellow slope-walker RESPAWNED ⇒ level REPLAY, not level 2.
    cam 0CAE is the corpse-slide / right scroll clamp, not a clear trigger.
  * Bridge geometry (zoom s86f p4): the red/white object at the bridge right is a "B" BONUS box, NOT
    an exit; the plank bridge ends over open water/bush. The red walker (~0C78) guards it; walk
    contact = 00372C fatal ⇒ killing/bypassing it is REQUIRED (s86 "optional" kill is mandatory).
  * TOOLING ANOMALY (s88 resolve): a cam-locked WAIT_RAM16_GE 0698 0x0C00/0x0C20 placed after the
    final bridge walks did NOT fire when cam first crossed it (~8591); the script only advanced on
    the post-respawn replay (~8736), so RELEASE/flick/boost landed in death-freeze and were ignored.
    s87a/b/c all died at the identical f8635. Post-bridge cam-locked stops unreliable until
    understood; use fixed cadence + an early RELEASE before the bridge instead.
  * Tooling: s87a-c.input; s87a-c captures. NO engine change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s88 resolve the post-bridge cam-wait/RELEASE anomaly, kill/bypass the red walker, reach
    a GENUINE level-1 clear and verify level-2 load; then M3 sound/Z80 RE to retire assists.
- **Session 88 (2026-11-28): s87 cam-wait "anomaly" ROOT-CAUSED (script ordering, NOT an engine bug);
  bridge red walker KILLED natively (+50 @8635) and bridge crossed alive; route extended over
  trunk-wall 2 to cam ~0EF0 (wall-3) and, blind-chained, to cam ~1005. Genuine level-1 clear /
  level-2 load STILL UNVERIFIED (s89).**
  * ANOMALY RESOLVED: s87c pad/cam reconstruction shows RIGHT held 8576-8735 (= the script's
    HOLD RIGHT W60 + W100); cam crossed 0C00 @8591 AND the red-walker contact death @8635 both
    happened INSIDE those fixed WAITs, before the script ever reached the WAIT_RAM16_GE op. Cam
    then stayed >= 0C00 (corpse stop 0CAE), so the GE fired at its FIRST evaluation @8736 — during
    death-freeze, hence RELEASE/flicks ignored (8736+20 = p1 dump @8756). GE/RELEASE semantics are
    correct; the fix is to place the cam-locked stop BEFORE the fatal walk. s88a did exactly that:
    stop fired ALIVE @8592 (p1 @8602). Also: 0CAE is NOT a scroll clamp — alive cam ran to 0CFA+.
  * RED WALKER KILLED: stand-stop at cam 0C00 + grounded flicks (00F0AC @8615/8643/8671/8731) ⇒
    0037F2 +50 @8635 (the exact frame s87 died). Bridge crossed alive (p5: "B" box reachable),
    score 750→850→1000 (+50 @8815); NO 00372C/003778/0035DC after the thorn hurt @7111 through
    cam 0EF0. The s87 "mandatory gate" is now a solved obstacle, not a death sentence.
  * ROUTE EXTENDED: grass past bridge holds a floating eye + crested walkers (adjacent contact did
    NOT kill here, s88b q1); trunk-wall 2 freezes cam at 0E87, trunk-wall 3 at ~0FAE; s88g chain
    reached cam ~1005 before dying @9621 (00372C; lives dec @10045) just right of wall-3.
  * WALL-CROSSING PATTERN (s88f): VERTICAL boost (B8/W6/DOWN6, no drift) + WAIT 20 + HOLD RIGHT W12
    lands over the trunk. The s86 ledge cadence (drift W40/W50) slams the trunk left face and slides
    down (s88d/e) — wall-2/3 have no left nest pocket.
  * RE-BOOST GATE: s88d B-edge registered @9175 (0058CC) but vert vel stayed 0 ⇒ jump ignored inside
    the post-landing anim gate; a WAIT 60 settle fixes it (s88e boost @9349). Rule: settle >= 60f
    after landing / cam-freeze before boosting.
  * WALK-FLICK INERT: s88c flick cover while HOLD RIGHT fired only once (@9137); stand-flicks are
    the reliable cadence (stop-flick-stop).
  * s88g blind 3-wall chain died @9621 ⇒ crossings must be observed per-wall (s89), not chained blind.
  * Tooling: s88a-g.input; s88a-g captures. NO engine change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s89 per-wall observed trunk crossings (settle 60 + vertical boost + W12), clear/avoid
    the wall-3-right hazard (death @9621 cam ~100x), reach a GENUINE level-1 clear and verify
    level-2 load; then M3 sound/Z80 RE to retire assists.
- **Session 89 (2026-11-28): wall-3-right hazard IDENTIFIED (static red leech trap, world ~1094)
  and BYPASSED alive (lunge-whiff); trunk-4 crossed; ledge-climb cadence solved (unpress + early
  drift); toilet exit ledge REACHED alive (score 1100). Genuine level-1 clear / level-2 load STILL
  UNVERIFIED: toilet contact/DOWN/jump-on do not trigger it; next step face blocks the push (s90).**
  * TRAP MECHANICS (s89a-j): the red flat blob right of wall-3 is STATIC (s89b z0/z2/z4 identical
    while cam frozen); apparent motion in s89a was cam catch-up. It LUNGES when the player moves
    within ~46px (telegraph 10-33f) or JUMPS within >=94px, and kills on ANY contact incl. stomp
    (s89c landed on it: trap died AND player died @9749). Grounded flick AND crouch-flick whiff
    (trap sits on the higher slope surface); burp C is INERT here (edges register @9581-9622 but no
    009806 dispatch, no cloud, no health cost). Standing at gap >=94 is safe indefinitely (s89e
    112f, s89h 240f, no death). After a lunge it RETRACTS (s89c/d z5 trap gone) => harmless window.
  * WORKING BYPASS (s89k/m/n, NO death): boost from w2 (X=100B, gap 137 = outside jump-aggro) with
    drift-from-jump; the lunge leaps at the AIRBORNE player and whiffs; trap retracts; walk/boost
    on while retracted. Air-flick (0091E4) fires during descent (ammo dec @9515) and scored +100
    (1000->1100) on a target beyond trunk-4; a second air-flick failed its vert-vel gate.
  * PLAYER WORLD COORDS: FF1A24 = world X (writer 00279C, 2f cadence), FF1A26 = Y. Cam freezes
    while standing => screen-x arithmetic is INVALID; use X taps. Route X: w2 face 100B; trap
    1094; trunk-4 face 10C2 (lunge reach 46 covers the whole "pocket" => no safe pocket exists);
    pit/ledge foot 1137; toilet ledge top ~117x; another step face right of the toilet.
  * PRESSED-EDGE JUMP GATE (s89l): B-edge registers (@9937) but NO Y write while pressed against a
    wall/step face => jump ignored regardless of settle. FIX (s89m): step LEFT W6 to unpress,
    settle 60, then boost. DRIFT TIMING: drift must start while ABOVE the target top (jump+10,
    W40); late drift (jump+32, s89l) is below the top => face block => slide back to foot.
  * EXIT LEDGE (s89m/n): climb lands beside the white TOILET alive; contact, PRESS DOWN and
    jump-on it produce NO 0244 setter / no clear; push right (W60+W100) blocked at the next step
    face (same pressed-edge gate) => s90 repeats the climb cadence per step and hunts the real
    exit trigger. No 0244 setter after @6086 in ANY s89 run.
  * Tooling: s89a-n.input; s89a-n captures. NO engine change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s90 repeat unpress+early-drift climbs past the toilet ledge, identify the genuine
    level-1 exit trigger, verify level-2 load; then M3 sound/Z80 RE to retire assists.
- **Session 90 (2026-11-28): club step + canopy crossed ALIVE (score 1250, both club-walkers
  flick-killed); stop-and-flick cadence reached a SECOND toilet alive; level named FLATULENT
  SWAMPS LEVEL 1. Genuine level-1 clear / level-2 load STILL UNVERIFIED (s91). NEW: windowed
  replay launcher (BoogermanReplay-US.bat + tools/replay-best.input) so the user can watch/play
  the best alive route between sessions.**
  * TOILET-TOP HOP (s90a/b): the toilet is a SOLID standable platform (top Y=0x81 vs ledge
    0xA1; span ~11A0-11C4). From ledge right of it: unpress RIGHT W6 + boost drift-LEFT W24
    lands LEFT of it (X=116E); drift-RIGHT W14 lands ON top; W30 overshoots (rides off the
    right edge back to ledge); from the top boost drift-RIGHT W20 lands on the club step
    (X=11E2). Drift speed ~3px/f ⇒ calibrate drift frames to target span, not to feel.
  * CANOPY IS THE ROUTE: the club step's right end holds a leech trap (X~128x; s90b blind push
    died @10561 at X=1283). ANY jump from the club step — plain B8 without DOWN boost too
    (s90f) — rises onto the canopy grass platform above it; landing amid its two patrolling
    club-walkers = contact death (s90c @10625, s90d @10585). Air-flicks whiff at descent
    height (only 1 kill +50); spending ammo on grounded flicks before the hop starves them.
  * CANOPY WALKERS KILLED ALIVE (s90g): short drift W20 lands on the canopy LEFT edge, left of
    the walkers; GROUNDED flicks at same height kill both as they approach (+50 @10543,
    +50 @10615 ⇒ score 1250). The bridge stop-flick recipe generalizes to canopy patrols.
  * STOP-AND-FLICK CADENCE (s90h, NO death): W30 push + stop + 2 flicks, repeated, carried past
    the canopy and down the slope to a SECOND toilet alive (h5/h7). Blind W100 pushes die
    (s90g @10903 on the next walker).
  * SECOND TOILET (s90i): standable top; DOWN beside / jump-on / DOWN-on-top produce NO 0244
    setter / no clear; push right died @11131; the respawn intro card names the level:
    FLATULENT SWAMPS LEVEL 1. No 0244 setter after @6086 in ANY s90 run ⇒ genuine clear /
    level-2 load STILL UNVERIFIED ⇒ s91.
  * USER REPLAY TOOLING: native/BoogermanReplay-US.bat runs the exe with --input-script
    tools/replay-best.input and NO --capture-out/--exit-at-frame ⇒ SDL window SHOWN and paced
    (main.c:3187), sound on; script pads MERGE with live keyboard (main.c:991-1010) so the
    user can grab controls mid-replay or after it ends (no EXIT op ⇒ window stays open).
    replay-best.input now carries the s90h alive route through the second toilet.
  * Tooling: s90a-i.input; s90a-i captures. NO engine change; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s91 continue the stop-and-flick cadence past the second toilet, identify the
    genuine level-1 exit trigger, verify level-2 load; then M3 sound/Z80 RE to retire assists.
- **Session 91 (2026-11-28): genuine level-1 exit trigger IDENTIFIED and REPRODUCED natively
  (HOLD DOWN >=~30f grounded on the FIRST toilet top => flush coroutine: 00882A increments
  FF0258 level counter, 008832 mode<-[FF0A98]=0x24, 00883C 284|=5, fade to black, mirror
  00508E/005096 @+30f). Confirms the user's manual clear; s90i's 6f press was below the
  hold threshold. Level-2 load STILL UNVERIFIED: clean-config stall root-caused to 3 links,
  2 fixed+verified, 3rd = Z80/SMPS ack handshake (M3). Second toilet is NOT an exit.
  NEW flush-window LOAD-WINDOW ASSIST (BOOT_ASSIST-gated, main-loop + V-int copies).**
  * TRIGGER (s91a): toilet-top u1 ~10275, HOLD DOWN from ~10365, commit @10395 (0258=1,
    0244=0x1024), mirror 0x24 @10425, loader DMA-list init 006704 @10475. 006704 is NOT a
    countdown wait: it writes 20 words of 0180 to FF146E-FF1506 (a DMA/command list whose
    TAIL is 1506 — the s60/s61 "1506 countdown" reading was a misread of this list).
  * STALL CHAIN (s91b/c/e, crash_trail @~20s wall): (a) head work 001440 leaves A65 bit0
    set and 0246=1 since f17 => 644C/6710 HUD staging gate (A65 bit0 && 0246) re-pins
    1506=0160 every 2f, corrupting the loader list tail — FIXED by flush-window A65 bit0
    clear (pinning gone, tap-verified). (b) 098AA0 service retry exit = 052C<2 && 054C==0
    (s91d7 disasm); the flush queues two never-acked commands so 052C stays >=2 — FIXED by
    forcing 052C/054C/0524/0548 idle (098AC6 left the trail, verified). (c) with the gate
    open the service still loops the Z80 cmd/ack handshake 098D24/098D2A/098A10/098D52
    forever; boot completes only because BOOT_ASSIST seeds Z80 $0FAD=$FE/$0FC2 while
    g_snd_frame<4000. Extending that seeding (+FE4/FAC, iff1) into the flush window did
    NOT ack the level-2 init queue => mode-3 commit 0155E4/015606 never fires => M3
    Z80/SMPS driver RE (Next 2). s90i/s91 "no clear" was this stall, not a missing trigger.
  * ASSIST PLACEMENT: the main-loop glue_service_vblank copy alone is inert while the
    service spin occupies frames; the V-int own_deliver_vint copy alone is inert before
    the spin; BOTH copies are needed (s91e trail proved V-int fires during the spin).
    s69 clean config (TITLE_ASSIST off since s68) and the play bat never run the s50-s61
    title assist, so all s88-s91 gameplay probes ran WITHOUT it. tassist post_title phase
    model now also excludes mode 24 (inert in clean config, correct for -TitleAssist).
  * SECOND TOILET (s91d): HOLD DOWN 90f on its top => NO 008832 / no mode 24 => decorative;
    the first toilet is the only exit found. s90h's alive route end stands.
  * TOOLING: s91a-e.input; s91d1-d7 disasm (0087C0/008642 flush gate, 006440 HUD gate,
    0066F4 list init, 015740 chunk loader, 005780, 098A90 retry). crash_trail sampling:
    debug.ini next to exe enables the cmd server (port 4400); s69 capture runs DO listen;
    16000f capture run ~= 25-30s wall, sample ~20s for the ~10.7kf stall window.
    replay-best.input UNCHANGED (s90h remains the best proven alive route; the flush ends
    in the stall). Engine change: glue.c s91 assist; diffs regen base->worktree;
    gitlinks stay 9907e77f40/6f705f2.
  * => Next: s92 = M3 Z80/SMPS ack RE for the flush-load window (098D24/098D52 handshake,
    level-2 init queue) so mode 3 commits natively; verify sewers load, map sewers route;
    audio fidelity in the same pass.
- **Session 92 (2026-11-28): flush stall RE: the Z80/SMPS handshake is EXONERATED (with the
  s91 assist it returns every frame; Z80 SMPS healthy and idle). Real stall = the mode-24
  handoff parks the MAIN coroutine (ctx FF1A0E, resume long FF1A12) in the fade-wait routine
  008238 (type-2E fade object via 0042F6 + FF0248 gate) forever; boot hands it 0154FC
  instead. NEW fade-wait skip in the LOAD-WINDOW ASSIST (both copies): after >120 parked
  frames, resume := 0154FC. Verified: flush coroutine spawns @10754 (01554A/0212=1) and the
  chunk loader runs — but completion takes the (10,A4)==1 branch @01562E => modes 34/35/36
  = ATTRACT DEMO, not level 2. Sewers load STILL UNVERIFIED; next gate = chunk-loader
  completion / (10,A4) clear (015784/49AA/4AF2) vs the demo branch (s93).**
  * HANDSHAKE DECODED (s92d1/d2, s92a probe): 098D24 = MOVEA (FF051A),A6 (=00A00FAC);
    bus-request 098A10 (poll A11100 bit0) / release 098A30; wait (A6)==0 = Z80 consumed the
    command. Z80 SMPS idle loop: 1009 LD A,(0FC2)/CALL NZ,16E0 (per-frame tick, clears
    0FC2); 1013 CALL NZ,174C (YM write + D+E delay loop); 1017 LD A,(0FAC)/JR Z,1009;
    101D consume+ack (XOR A; LD (0FAC),A); 1001 LD A,(0FAD)/CP FE/CALL Z,10B4 only when a
    command is pending. Mid-stall: iff1=1, irq_pending=0, V-int 0038 every frame (14847
    hits/15k frames), 0FAC=0 => Z80 idle because NO command ever stays queued, NOT stuck.
  * s91 CORRECTION: the "service spins 098D24 forever" trail was PRE-assist; with the s91
    assist the trail shows 098D24 RETURNING (098D52) each frame and the whole sound service
    completing per frame. The stall was always upstream of the handshake.
  * STALL LOCALIZED (s92b/c/e taps + s92d boot RAM diff): boot commit swaps main-ctx resume
    FF1A12 873A->0154FC (load head); flush commit swaps it to 008238 (fade-wait) and it
    never leaves: 008238 waits 0042F6(type 2E)==0 AND FF0248==0, else yields @008156.
    0212 tap: boot 01554A @1739/2778, flush NONE pre-assist. Object count 0624=FFFF during
    loads is NORMAL (plane setup 005666 gate 0A82==4A); free-list 02BC alloc is NOT the gate.
  * FADE-WAIT SKIP (s92f, env-gated BOOT_ASSIST, both assist copies): >120 frames with
    resume==00008238 => write resume 000154FC. Flush coroutine then spawns @10754, chunk
    loader runs, parent exits its yield loop @~10830 but (10,A4)==1 => 01562E writes mode
    34 (demo commit, same pc as boot attract @1816), then 35/36 @12731/14595 (005AD6).
    Captures show demo autoplay (score carries 1250->4025), NOT a sewers intro card.
    Boot level load took 015606 (mode 3) because the chunk-loader completion cleared
    (10,A4); at flush it never clears => s93 gate.
  * SUPPORT DECODED: mode head dispatch 00515A (word table 006EFE, index=mode*2) -> 0013C6
    DECOMPRESSOR into FF0A50 (the s91 "A65 bit0 setter 001440" is decompressed config data);
    0066F4-00695C = HUD DMA-list staging only (006710 gate A65 bit0 && 0246); 006D60 =
    ReadJoypads; 004E4A/4E78/4ECE = V-int scroll + staged-list DMA flush; scheduler 4970
    yield ((0,A4) BMI / (2,A4)<4 / (76,A4) countdown park; JMP (72,A4)), 49AA exit.
  * TOOLING: s92-probe.ps1 = CONNECT-ONLY cmd probe (z80_state, read_z80_ram dec addr,
    read_memory hex-string addr, crash_trail, rdb_get_state, objtable dumps) for an
    already-running runner; s92d.input = boot pre/post-commit DUMP_RAM diff to locate ctxs.
    crash_trail ring = EMITTED blocks only (interp bodies invisible) => absence != not
    executed; OBJ-TL long writes = hi word then lo word (FF1A12 hi / FF1A14 lo).
    s92a-f runs; s92d1-d20 disasm. Engine: glue.c fade-wait skip; diffs regen base->worktree;
    gitlinks stay 9907e77f40/6f705f2. replay-best.input UNCHANGED (flush still ends in demo).
  * => Next: s93 = chunk-loader completion gate: tap (84,A4)=FF1A62 chunk counter and
    (10,A4)=FF1A18 through the flush window; RE 015784/49AA/4AF2 completion vs 015790 idle
    park and the 01557E branch select; make the flush load take 015606 (mode 3) so the
    sewers intro + mode 10 commit; verify sewers gameplay, map its route; audio fidelity
    in the same M3 pass.
- **Session 93 (2026-11-28): SEWERS LOAD + GAMEPLAY VERIFIED. The s92 "demo branch" was an
  artifact of the assist's own handoff: 0154FC with (16,A4)=FF1A1E expired falls into
  015544, which sets the (10,A4)=FF1A18 demo flag; the genuine level-load entry is 01554A
  (DOWN pad gate). The genuine FLUSH chain never uses 0154FC at all: mode-24 head 008016
  (0258!=0) -> 008848 -> 00CAD0 loads the SEWERS chunks 1EF-213 NATIVELY (@10483-10600) ->
  00AA90 idle park -> 008274 -> 00A4A8 -> 00C6B4 -> main-loop fade-wait 008238 parked on
  FF0248!=0. The fade countdown 0248 (set 0x40, tick at 003724) is never ticked natively.
  NEW assist: after >120 parked frames CLEAR FF0248 (both copies); the guest's own mode-24
  head — which IS the sewers gameplay head — then runs the entry. s93g/h captures: sewers
  bricks/pipes/slime drains, player spawns on the toilet, walks/boosts right past the
  slime pool / grate / tipped bin / pipe walker, no death. The A65 bit0 clear + fade skip
  are now gated to the fade/load window (0248!=0 || 0212!=0) because mode 24 doubles as
  gameplay; the sound-idle seeds stay mode-24-wide (audio = M3).**
  * DEMO-FLAG MECHANISM: 015544 sets (10,A4)=1 => completion 01557E -> 01562E demo;
    01554A leaves 0 => 015588: 0254!=0 && (22,A4)>=0xC0 -> 01561A mode 2 (no stats reset)
    else 0155AC mode 3 + 0258=0. (22,A4)=FF1A24 is a per-frame scroll field (00279C):
    0x98 at flush / 0xB4 at boot, both <0xC0 => an EXTRA 01554A load always mode-3 and
    replays LEVEL 1 (s93c intro card). Hence the extra load was removed in favor of the
    0248 clear; the sewers geometry was already loaded by 00CAD0.
  * SUPPORT DECODED: 4AF2 only marks chunk rows valid (ORI #2,(5870,row)); 49AA FALLS
    THROUGH 49B0 (unwinds the buried return); 31E0/3A14 pop the return into (4,A4)=FF1A12
    (the slot the assist writes) while (72,A4)=FF1A56 is the scheduler resume; 6F82 =
    sound call with INLINE param bytes (the "garbled" 5034 = data 50 34); 00A32C =
    demo-end/title reset (zeroes 0258), type 2E = demo controller, object type at (46,A0);
    0013AC = ROM config table 09CBC4[D0*4]; 003208/3230/3244 = the only (78,A4) writers;
    00A024 = transition/respawn family (re-sets 0248=0x40, resume 00C622).
  * REMAINING (s94): sewers HUD ABSENT — the mode-24 config init never sets A65 bit0
    natively (per-frame config copy writes 0), so the HUD DMA gate 006710 (A65 bit0 &&
    0246) never opens; RE the mode-24 config/decompressor init or mirror the web-oracle
    post-entry A65/0246. Map the sewers route beyond the opening. Audio fidelity M3.
  * TOOLING: s93d1-d16 disasm; s93a/b/e/f write-taps; s93c/g/h runs; s93h.input = flush +
    sewers gameplay probe; replay-best.input UPDATED to the flush->sewers route (window
    stays open, no EXIT). Engine: glue.c 0248-clear + fade-window gate; diffs regen
    base->worktree; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s94 = sewers HUD/config-init (A65 bit0 / 0246 in mode 24) + sewers route map;
    then M3 retire assists / audio fidelity.
- **Session 94 (2026-11-28): SEWERS HUD RESTORED + ROUTE MAP CORRECTED + REPLAY AUTO-PLAY
  HARDENED.
  * HUD ROOT CAUSE CORRECTED (s93 premise wrong): the mode-24 config decompressor (0013E8
    family, stores 001440/001476) DOES write FF0A65 bit0=1 on its first pass (@10425,
    mode-24 mirror), then a SECOND pass +14f (@10439/10440) overwrites +0x15 with 0, and
    nothing writes A65 again during sewers gameplay (s93h taps: zero A65 writes after
    10440; the per-frame zeros during the fade were the assist's own clears logged at
    ambient guest PCs — OBJ-TL pc is block-granular for interp stores). Hence the HUD DMA
    gate 006710 (bit0 && 0246) never opened. s94 ASSIST: at the fade-skip moment
    (fwait>120, both glue copies) also SET A65 bit0=1 — restoring the bit the guest's own
    first pass wrote, once the load is committed. s94a captures: HUD icons (hand / chili
    / slime blob) render screen-fixed in sewers. M3: RE the second decompress pass source
    (suspect zero-filled DMA source) and retire the mirror.
  * ROUTE MAP CORRECTED — s93 "walks right past the slime pool, no death" RETRACTED: the
    pool right of the concrete ledge is a DEATH hazard. s94a @11700 = player sinking (no
    player on screen); s94b crossing attempt (boost-jump right 60 from the ledge) ends in
    the respawn transition 00A304 @11840 + level intro card @11900 (s87 pattern). PROVEN
    ALIVE STOP = the concrete ledge with the garbage pile (s94c final capture: player
    idle there, HUD on, lives 022E=2, no mode write after the flush). Opening layout:
    spawn toilet between two slime drains -> right walk ~120f -> boost-jump ~40f onto the
    ledge (garbage pile) -> slime pool with grate arch + tipped skull bin + pipe walker
    on the pipe above. Crossing unmapped (s95).
  * REPLAY AUTO-PLAY DIAGNOSIS (user: "no automatic inputs in BoogermanReplay-US.bat"):
    NO hotkey exists; the script runs from boot but the first press is ~35 s in (title
    Start) and every later op is condition-gated. A real-time paced probe (s94rt,
    --measure-runtime) auto-plays identically to turbo (title commit @2345, mode 3 @2854,
    mode 0x10 @6056) => the bat invocation is fine; playing manually FIRST desyncs the
    waits (HOLD START + WAIT 0254=1 parks forever with START stuck once a human committed
    the title). HARDENING: input_script_abort() + main-loop human-takeover (live
    keyboard/pad mask >20f cancels auto-play and releases holds); replay-best Start =
    bounded PRESS START 40; both bats set GENESIS_STDERR_LOG (build\replay-err.log /
    play-err.log) so detached launches leave evidence; bat/input headers document the
    timing + takeover.
  * TOOLING: s94rt.ps1 (real-time paced probe), s94b.input (stop-alive + crossing
    attempts), s94r0/rt/a/b/c runs; s94d1-d4 disasm (0013C6-0014B0 decompressor,
    0015A0-001620, 000C60-000CA0, 0048C0-0048F0). replay-best.input UPDATED: stops alive
    at the ledge, HUD + takeover notes. Engine: glue.c HUD mirror, main.c takeover +
    stderr log, input_script.c/h abort; diffs regen base->worktree; gitlinks stay
    9907e77f40/6f705f2.
  * => Next: s95 = sewers pool-crossing map (pipe above / bin platform / longer boost
    from the ledge edge) + RE the second config decompress pass (A65 zero root cause)
    for M3 mirror retirement; then M3 audio fidelity.
- **Session 95 (2026-11-28): PLAY-INPUT RECORDER + TRACE BAT SHIPPED; SEWERS HUD GATE
  ROOT CAUSE = 0212 NEVER CLEARS; s94 "HUD ICONS" CLAIM RETRACTED; DEATH IN SEWERS =
  LEVEL-1 REPLAY; USER REACHED LEVELS 2-3 MANUALLY.**
  * USER MILESTONE: manual play via BoogermanRecomp-US.bat cleared level 1 -> first
    toilet -> sewers -> exit toilet at the end -> back to level 1 (second toilet) ->
    level 1 end -> LEVEL 2 -> LEVEL 3. The whole progression chain works natively.
    User observations: HUD disappears in sewers; some attack audio effects stick (M3).
  * CAPTURE TOOLING (user: "can I capture my inputs/logs while playing?"): YES —
    GENESIS_INPUT_RECORD=<path> (main.c record_input_line) logs the sealed P1 pad mask
    on every change as frame-indexed script lines ("<frame> BUTTONS"), the parser's
    replace-at-frame form, so a manual session records a DIRECTLY REPLAYABLE .input.
    BoogermanRecomp-US.bat now writes build\play-input.log; NEW BoogermanTrace-US.bat
    adds GENESIS_OBJ_TL taps (244,248,212,258,22e,a65,246) -> build\trace-err.log +
    trace-input.log for bug reports. ROUND-TRIP VERIFIED: recorded replay-best run
    (150 change events) replayed verbatim as a script -> flush @10361 identical and
    @11400 capture pixel-identical (s95rec vs s95rt).
  * HUD GATE ROOT CAUSE (corrects s94): FF0212 is set 1 by 01554A at EVERY level load
    (f=1739, 2744) and never cleared natively; the flush chain bypasses 01554A, so
    0212=1 carries into the sewers and the fade gate (0248!=0 || 0212!=0) NEVER closes
    => the assist's per-frame A65 bit0 clear ran through ALL sewers gameplay (s95a
    taps: per-frame zeros between the mirror fires @11081/@11620). s95 FIX: clear 0212
    together with 0248 at the fade-skip (both glue copies) + restore bit0 after any
    later fade once committed (sewers flag, reset on mode exit). Verified: bit0 stable
    1 post-entry, per-frame clears gone (s95a2).
  * s94 "HUD ICONS RESTORED" RETRACTED: the top hand / chili / slime blob are WORLD
    objects (pipe-end hand, the walker's thrown chili projectile, wall slime splat) —
    pixel-identical pre/post fix, and the chili flies independently of the walker. The
    REAL HUD = the bottom status bar (lives / score / plunger), ABSENT in sewers even
    with the gate open (0246=1 since boot f=17) and the HUD DMA list FF146E-1506 fully
    populated (s95b DUMP_RAM level1 vs sewers: same 0001-0013 entry shape). => bar
    absence is downstream of gate+list: plane/scroll setup or a mode-gated HUD routine;
    needs a web-oracle phase-matched sewers comparison (s96).
  * DEATH IN SEWERS = LEVEL-1 REPLAY, not a sewers respawn: s95a pool death @~11800 ->
    respawn transition -> level 1 swamp @12500 with lives 2->1 and the guest's own
    level-1 config write A65=1 @11972 (pc=001440).
  * CROSSING: s95b pipe attempt (boost up-right 30 from the ledge + 3 flicks + walk
    right 140) DIED (intro card @12000). Crossing still unmapped; ground truth = the
    user's recorded manual sewers run now that the recorder ships (s96).
  * SECOND-PASS RE (partial): mode dispatch 00515A = ONE BSR 0013C6 per call (table
    006EFE[0244*2], buffer FF0A50); the mode-24 head 008848-0089C2 contains NO
    decompressor call => the +14f second pass is a SECOND dispatch call; caller
    identification = s96. Head decode: 00887E gameplay head; 0266/0268 gates; pad
    050C&10 -> 00902A, 0502&4/8 -> 003310/003304 with cam (54,A4)+=0280; type-28 check
    @0089A8 -> 00A024 when 0248==0.
  * TOOLING: s95a/s95a2/s95b/s95rec/s95rt runs; s95d1/d2 disasm; s95a.input /
    s95b.input (DUMP_RAM idioms). Engine: main.c recorder, glue.c 0212 clear +
    post-fade restore; diffs regen base->worktree; gitlinks stay 9907e77f40/6f705f2.
  * => Next: s96 = (a) map the sewers crossing from the user's recorded play-input.log
    (replay it, extend the alive route past the pool to the exit toilet); (b) HUD
    bottom-bar root cause via web-oracle phase-matched sewers RAM/capture diff
    (plane/scroll vs mode-gated HUD routine); (c) RE the second dispatch caller so the
    A65 mirror can retire; then M3 audio fidelity (stuck attack SFX).
- **Session 96 (2026-11-28): SEWERS CROSSING SOLVED FROM THE USER'S RECORDING AND
  PROMOTED TO replay-best; HUD BOTTOM-BAR ABSENCE = ORIGINAL DESIGN (NOT A BUG);
  CLEAN-ENV FADE GATE FIXED (ASSIST HANDS-OFF POST-COMMIT); DISPATCH CALL-SITE CENSUS.**
  * USER RECORDING REPLAYED VERBATIM (s96a, bat-matching env): flush #1 @6943, exit
    toilet flush @9225 (back to level 1), level-2 load @10110; ZERO life loss. The
    crossing = jump/boost cadence onto the UPPER PIPE platform, traverse right above
    the slime pool, drop to the exit toilet; short DOWN presses (12-25f) flush when
    grounded on the top (s91's >=30f threshold was position-confounded).
  * SPLICE PROVEN + PROMOTED: replay-best prefix + user ops 6849..9600 rebased +3482
    (s96-splice.ps1) ⇒ flush @10411, exit @12707, stop ALIVE at the level-1 second
    toilet (s96c/s96d). s96-promote.ps1 shipped it as replay-best.input ⇒
    BoogermanReplay-US.bat now auto-plays the whole crossing and returns alive.
  * HUD ROOT CAUSE (retracts s94/s95 "restore" framing): sprite table = VRAM F000;
    sewers RAM list + VRAM hold y=0180 (offscreen park) vs level-1 y=013C/014C. The
    park (00698E, 80 entries) runs at EVERY mode commit via 0050B8; the bar builder
    0071E6 (writes 146E/1470/1472/1474) is called ONLY by intro slide-in / menu
    routines (ROM-wide BSR/JSR census: 005B72/5B8E/5C1E/5C9A/5D78/5DFC) and is silent
    during gameplay. The sewers load path never calls it ⇒ the ORIGINAL game also
    hides the bottom bar in sewers. User observation = authentic behavior.
  * CLEAN-ENV GAP + FIX: clean boots never start the entry fade (0248 stays 0, no
    008238 park) ⇒ s95's fade-skip never fired in the bat env and 0212=1 from boot
    kept the assist gate open (per-frame A65 clear through sewers gameplay). s96:
    commit-detect bookkeeping (mode 24 && 0248==0 && 0258!=0 && >240f) clears 0212 +
    mirrors bit0 in both glue copies; restore made conditional ⇒ assist hands-off
    post-commit (s96z2: last host write @10651; next A65 write = guest @12738;
    flushes/lives/crossing intact).
  * SECOND-PASS CENSUS: only BSR 00515A = 0050A0 in commit tail 005062; 005062 has NO
    direct callers (indirect scheduler dispatch); s95a's double mirror fire = tail
    run twice ⇒ second pass = second 005062 invocation post fade-resume; exact
    indirect edge = M3. Direct 0013C6 sites census in RAM_MAP s96.
  * WEB ORACLE LIMITS: title-ready ~11900 (shift +9557); gpgx drift game-overs the
    tight script route by 19800; harness wr double-XORs addresses (pass odd for low
    byte); s69-web.ps1 gained -Budget/-Wr. Authenticity settled by code census.
  * TOOLING: s96-splice/promote/webtimeline/webshift/dumps/callscan.ps1; s96a-z2
    runs; s96d1-d11 disasm; s96w/v.input dumps; s96c.input probe. Engine: glue.c
    commit-detect + conditional restore; diffs regen base->worktree; gitlinks stay
    9907e77f40/6f705f2.
  * => Next: s97 = M3 audio fidelity (stuck attack SFX via trace-bat frame stamps) +
    assist retirement (Z80 cmd/ack 098D24/098D52, fade tick 003724, second-dispatch
    indirect edge).
- **Session 97 (2026-11-28): STUCK ATTACK SFX ROOT-CAUSED AND FIXED — THE BOOT_ASSIST
  DAC-REQUEST RE-SEED RESTARTED PLAYING PCM SAMPLES EVERY TICK; SEEDS NOW SELF-RETIRE
  (g_sound_guest_alive); MODE-24 SEEDS WINDOW-GATED; EU CLEAN MODE-34 STALL PROVEN
  PRE-EXISTING BY BISECT.**
  * USER REPRO (BoogermanTrace-US.bat): one burp C @1703-1713 after START@1259;
    trace-input.log replayed verbatim (s97a.input). Measurement chain =
    GENESIS_AUDIO_WRITEDUMP (full-run FM/PSG stream, frame + scanline + Z80 pcz) +
    s97-summarize.ps1 (per-frame $28 key events, non-$80 DAC bytes, PSG writes).
    [AUDIO-Q] psg_count/fm_count are PER-FAME render sample counts, NOT write totals.
  * ROOT CAUSE: BOOT_ASSIST forced z80_ram $0FAD=$FE + $0FC2=$01 (DAC request) every
    V-int frames 16-4000 (glue V-int copy) AND on every Z80 $0FAC=0 ack (genesis_bus
    gbus_z80_write path b). Re-setting the DAC request each tick made the DAC player
    (Z80 PC $1755/$175B) restart the playing sample every frame: burp onset @1716,
    identical ~113-byte window looped forever (s97a f=1716-2612). The music DAC track
    was likewise truncated to ~42 fragment bytes/frame instead of continuous PCM.
  * FIX (engine): g_sound_guest_alive (genesis_bus.c) set when the guest writes its
    own handshake cells (Z80 $0038 handler writes $0FAD; 68K service writes
    $0FAD/$0FC2); both boot seed paths gate on !alive ⇒ permanent retirement once the
    guest driver runs. Mode-24 glue copies (V-int + main loop): all sound seeds +
    iff1 moved inside the fade/load window (0248!=0 || 0212!=0) ⇒ sewers gameplay no
    longer re-seeds either. GENESIS_SOUND_SEED_LEGACY=1 bisect knob keeps the old
    window for attribution.
  * VERIFIED: s97c burp plays through ONCE (DAC bytes evolve f=1716-1732, then idle,
    music resumes; tail f=2560-2612 continuous varied music PCM, no loop); music DAC
    baseline restored (~265 nz bytes/frame). s97d replay-best crossing intact:
    flush→mode 24 @10441, exit flush via 008832 @12707, recommit @12738, alive stop
    at the second toilet with HUD, lives 02. s97e sanity on final binary: commit
    @1260, no game-over.
  * EU BISECT: EU exe was stale (Nov 26, pre --exit-at-frame ⇒ first probe ran
    real-time to timeout); rebuilt. EU clean boot stalls black at mode 0x34
    (cutscene) after fade completes @2569 in BOTH arms (s97eu4 retired vs s97eu5
    legacy window) ⇒ PRE-EXISTING EU clean-config gap, NOT a s97 regression; US
    remains the validated boot path. EU gap queued for s98.
  * TOOLING: s97-summarize.ps1; s97a.input; capture mode (--capture-*) implies
    turbo + no launcher + no audio device (main.c ~2811) — direct exe runs without
    it are real-time windowed; PS 5.1 `2>` redirection writes UTF-16 (read with
    Get-Content -Encoding Unicode).
  * => Next: s98 = assist retirement round 2 (fade tick 003724 RE for the 008238 park
    skip; second-dispatch indirect edge for the A65 mirror; Z80 cmd/ack 098D24/098D52
    RE for the flush-window idle seeds) + EU clean mode-34 cutscene stall.
- **Session 98 (2026-11-28): LOAD-WINDOW ASSIST FULLY RETIRED — THE GUEST COMPLETES
  THE FLUSH LOAD NATIVELY POST-S97; SEWERS HUD-BAR ABSENCE WAS AN ASSIST ARTIFACT
  (s96 "ORIGINAL DESIGN" RETRACTED); FADE TICK = 000980 (NOT 003724); SECOND
  COMMIT-TAIL EDGE = 006B02 (SOUND-SERVICE COMPLETION); EU STALL LOCALIZED TO THE
  MODE-34 HEAD NEVER REACHING THE 02BA TITLE-INIT.**
  * USER CONFIRMATION: burp stuck-SFX gone; SEGA-logo/menu noise gone. One-off
    <=1 s noise when the START/PASS menu loaded, never reproduced on later
    attempts — documented per user instruction, NOT hunted.
  * FADE TICK CORRECTED: true tick = SUBI.W #1,(FF0248) @ **000980** (identical in
    US+EU), single caller = V-int BSR @0007F6 (fade service 000964, palette writes
    FF2324/26). s93's "003724" was a TST gate inside object-kill routines
    0036F4/003744 (block-granular pc misattribution).
  * SECOND-DISPATCH EDGE: commit tail 005062 has NO long-immediate users anywhere
    in the ROM (s98-writers -Long); entries = BRA 005CBA/005E38 (menu) + **006B02**
    (s98-brascan) = sound-service completion, gate **05D4==1 && 0284&1** (006A82).
    The second decompress pass (A65 bit0 zero, s94) fires only while the flush SFX
    stays un-acked — the assist's own idle seeds caused that pre-s98.
  * RETIREMENT: GENESIS_LOAD_ASSIST_OFF bisect (s98c) ⇒ guest completes the sewers
    load with ZERO mode-24 assist: crossing frame-identical to assisted runs
    (flush 10411 / mode-24 10441 / exit 12707 / recommit 12738, lives 2). Both
    LOAD-WINDOW copies (V-int + main loop) DELETED: sound seeds, A65 bit0
    clear/mirror, 0248/0212 fade bookkeeping, 008238 park skip, commit-detect.
    Post-s97 the healthy guest Z80 driver acks the flush SFX ⇒ 098AA0 retry and
    098D24 handshake complete natively ⇒ the s91-s96 "stall" was assist-era.
  * HUD BAR RETRACTION (s96): native runs show the sewers BOTTOM BAR (lives/score/
    plunger) + all world sprites; assisted runs hid them. RAM list identical in
    both (146E=013C @10491 via 0067D8); divergence downstream in sprite VRAM
    upload, perturbed by the assist's per-frame seeds (mechanism detail = s99).
    User's s95 "HUD disappears in sewers" = assist artifact, not original behavior.
  * VERIFIED on final binary: s98j (probe env) + s98m (bat env, -NoSplashAssist)
    crossing + bar + lives 2; s98k burp plays once (DAC evolves f1716-1732, ends).
  * EU STALL LOCALIZED (s98eu6): EU exits mode 34 @3138 → mode 2 (00A302) then
    BLACK; **02BA never set**. 02BA=1 setter (US 0055EA / EU 0055F6, routine
    0055C6) is gated by **A65 bit1** and runs in US DURING mode 34 (@2049, A65=3);
    EU's mode-34 head never reaches it (cutscene re-fades @2766/3168 instead of
    completing); EU mode-2 commit decompress writes A65=0. EU fade-object
    lifecycle / mode-34 head gate = s99. Sound service itself healthy (05D4=0F @89).
  * TOOLING: s98-writers.ps1 (absolute-word writer / long-immediate ROM scan,
    US+EU), s98-brascan.ps1 (BRA.W/S + JMP.L census). PITFALL: s69 -InputScript
    needs the .input extension — a bare name logs "cannot open" and silently runs
    NO-INPUT (s98a/b first passes were attract-demo observations, invalidated).
  * => Next: s99 = EU cutscene completion (mode-34 head → 0055C6 02BA init;
    fade-object lifecycle) + sewers bar sprite-DMA mechanism detail + SPLASH
    s54/s65 probe-env retirement.
- **Session 99 (2026-11-28): A65 = DECOMPRESSED LEVEL-HEADER BYTE (NO LOGIC
  SETTER); TITLE-INIT VRAM UPLOAD IS 005AE2 GATED BY A65 BIT0; TITLE-DISPATCHER
  02BA/0284 GATE POLARITY CORRECTED (s98 BACKWARDS); EU DOES SET 02BA THEN THE
  MODE-2 COMMIT CLEARS IT; EU BLACK = BOOT-INTRO COROUTINE 00A302 COMMITS TITLE
  AFTER THE FIRST CUTSCENE (ATTRACT-LOOP SELECTOR DIVERGENCE) WITH HEADER BIT0=0
  ⇒ 005AE2 SKIPS VRAM INIT; SPLASH s54/s65 RETIRED (CROSSING FRAME-IDENTICAL).**
  * USER CONFIRMATION: sewers status bar present via BoogermanRecomp-US.bat —
    closes the s96 retraction loop on the final binary.
  * A65 SOURCE: FF0A65 = level-header byte 0x15 (header base FF0A50), written
    ONLY by the decompressor copy loop 001440 (MOVE.B D1,(A1)+). No logic
    setter exists — s98-writers "op=0001" hits were BTST #1 immediates.
    Decompressor VERIFIED correct: native-EU mode-34 header byte-identical to
    web-EU (0A62=0035 next-mode, 0A65=03; s99n vs s99w1).
  * COMMIT TAIL 005062 = mode-init dispatcher: 00515A decompresses the per-mode
    level header (table 006EFE) into FF0A50; @50AC BSR **005AE2** = load/title
    VRAM init GATED by A65 bit0 (MOVE.B (0A65),D0; ANDI #1; BEQ 005BAA skip).
    bit0=1 ⇒ pad setup + VRAM clear FF2322 + DMA 6C96 + tile decompress 1496 +
    mode re-assert 5B54. @5108 BSR 0055C6 (02BA init: clears 2B4/2B6/2BA, then
    02BA=1 iff A65 bit1).
  * TITLE DISPATCHER 005960 POLARITY CORRECTED: proceeds iff 05D4==0F AND A65
    bit0==1 AND **02BA==0** (TST; BNE→RTS) AND **0284&9==0** AND START edge
    (050C&80) ⇒ JSR 6F82. s98's "02BA!=0 gate" was inverted; 02BA=0 / 0284&9=0
    are the NORMAL interactive-title state.
  * EU CORRECTION (s98 wrong): EU sets 02BA=1 @2024 DURING mode 34 (0055F2),
    exactly like US @2049; mode-34 header byte=03 both. The mode-2 commit
    @3138-3186 then CLEARS 02BA (title header bit1=0) — correct, not the bug.
  * EU BLACK MECHANISM: boot-intro coroutine 00A2E2 yields (4970/31E0/3A14)
    until ctx+16==1, then **00A302 MOVE.W #2,(0244)** hardcoded title commit +
    0284|=5. Title header byte 0A65=0 ⇒ 005AE2 skips the VRAM init ⇒ black.
  * ATTRACT-LOOP SELECTOR DIVERGENCE: web-EU AND native-US no-input cycle
    cutscenes 34→35→36→37(→0) and never commit mode 2 without input; native-EU
    commits mode 2 after the FIRST cutscene (premature re-fade completes @2766
    → 00A302). Cutscene-end has two paths: 005AD6 MOVE (0A62),(0244) (next
    attract) vs 00A302 #2 (title). native-EU takes the title path early — the
    selector / fade-object lifecycle is the s100 fix.
  * SPLASH s54/s65 RETIRED (glue.c): 028A timeout hold, 0FE4/0FAC ack seeds,
    054C/0524/0548 idle force, iff1=1, sound_ack_note + both call sites deleted.
    Post-s97 the guest Z80 acks natively. Regression s99p: crossing
    frame-identical (flush 10411 / mode-24 10441 / exit 12707 / recommit 12738,
    lives 2) + sewers bar present; EU s99r stall unchanged. TITLE-ASSIST is now
    the ONLY env-gated boot accommodation (OFF by default since s68).
  * BAR VRAM MECHANISM: load/title VRAM init = 005AE2 (bit0-gated) → 6C96 DMA /
    1496 decompress + 0067D8 HUD staging; the assist's un-acked SFX triggered
    the 006B02 second decompress pass that perturbed the upload (RAM list
    identical native vs assisted; divergence downstream in VRAM).
  * TOOLING: s69-native.ps1 -Rom US|EU; s70-disasm.ps1/.html -Rom EU
    (web/rom/boogerman.gen.js); s99-web.ps1 (web-EU oracle dump + title flags);
    s99-noinput.input. PITFALL: web-EU no-input cycles attract indefinitely and
    the mode-2 title window is narrow/flaky under headless virtual time —
    phase-match by 0244/05D4, don't blind-sweep frames.
  * => Next: s100 = EU attract-loop selector / cutscene-end fade lifecycle (why
    native-EU takes the 00A302 title path after the first cutscene while
    web-EU/native-US cycle via 005AD6/0A62), then the title VRAM init.
- **Session 100 (2026-11-28): EU ATTRACT SELECTOR FULLY RE'd — EARLY-EXIT =
  DEMO-PLAYER EXIT-TRIGGER COLLISION (0042F6) → 00A070 END-PHASE → C658/C69A
  HANDLER → LIVES==0 FALLTHROUGH 00A280 TITLE COROUTINE → 00A302; NORMAL END =
  DEMO STREAM EXHAUSTION (02B4==FFFF) → 005AC0/005ADE NEXT-ATTRACT. NATIVE-EU
  BLACK = DEMO MISPLAYS THE RECORDING (per-tick fidelity gap, idx 0x20-0x40) AND
  WALKS INTO THE TRIGGER; NOT lockstep/Z80-sync/edge/lives. NO ENGINE CHANGE.**
  * SELECTOR: demo feed 005A3E plays a (time,pad) recording from FFFE00[02B6]
    against the 0286 V-int counter (02B4 = next-entry schedule; 02B8 = pad →
    0502 @005A92). Stream end 02B4==FFFF → 005AC0 (02BA=FFFF, 0284|=5, 0244=
    (0A62)) = next attract (native-US 35 @3842 via 005AD6; web-EU cycles).
    Early-exit: fade-idle + 0042F6 collision (player type 0x28 overlaps trigger)
    → 00A070 (0248=0x40 re-fade, 024A) → 00A0C4 C658 → 00A1C8 → 00A23E C69A →
    00A26A lives(022E): !=0 → 00A316 commit (0256); ==0 → 00A280 spawn (150f
    countdown) → 00A302 #2 + 0284|=5 @3138.
  * ROOT CAUSE: native-EU demo player deviates from web-EU between idx 0x20
    (X=0x331 @2319, equal) and idx 0x40 (native X=0x2A6 @2415 vs web X=0x284
    @2440 at the SAME idx and SAME 0286≈0xC6) → grounded player collides with
    the exit trigger @2440 → premature title over cutscene VRAM (header bit0=0
    skips 005AE2) → black. web-EU/native-US play the full recording → 005AC0.
  * REJECTED: lives branch (022E=0 in web-EU and native-US too); -NoLockstep
    (s100u) and -NoZ80Sync (s100v) reproduce the identical premature title;
    missed pad edge (050C forms B-edges @2329/2364/2415, s100x). The ~25f
    web-vs-native offset is boot-phase jitter; counters phase-match at equal
    idx. Residual = genuine per-tick demo-playback fidelity gap.
  * TITLE-VRAM: authentic EU mode-2 header bit0=0 too ⇒ 005AE2 skip is authentic;
    the rendered title comes from a title-tile upload path (intro-scroll commit
    015650 / title-object upload), not the post-cutscene 00A302 over cutscene
    VRAM. s101 to confirm which upload renders the web title and restore it.
  * TOOLING: s98-brascan.ps1 / s96-callscan.ps1 -Rom US|EU; s69-native.ps1
    -NoLockstep / -NoZ80Sync / -NoBootAssist bisect switches. s100a-x taps/disasm.
  * => Next: s101 = per-V-int pad/physics cosim of the EU demo idx 0x20-0x40
    window (cosim.c infra) to find the divergent action, then engine fix (A) or
    env-gated EU attract/title assist (B); confirm the authentic title upload.
- **Session 101 (2026-11-28): PER-TICK COSIM LOCALIZES THE EU DEMO GAP TO A ~2x
  PLAYER-INTEGRATION RATE PER V-INT (moving entries idx 0x20-0x40); SCHEDULE +
  PAD DATA BYTE-IDENTICAL. ENV-GATED BACKUP B (GENESIS_EU_ATTRACT_ASSIST, OFF
  DEFAULT) REDIRECTS THE PREMATURE 00A302 TITLE COMMIT TO NEXT-ATTRACT —
  RESTORES THE MODE CYCLE BUT NOT THE RENDERED IMAGE (early-exit teardown
  persists). US REGRESSION CLEAN.**
  * METHOD: web/test/ram-trace.html (per-frame guest-word sampler) + s101-web.ps1
    vs native OBJ-TL (s101a), aligned by stream idx (02B6) with s101-diff.ps1.
    X = word FF1A32 (1A34 = X+24 collision edge); Y = FF1A2E.
  * FINDING: 02B4-vs-0286 entry schedule and 02B8 pad identical native/web at
    every idx. But during MOVING entries native 0286 advances +1/tick while web
    +1/2 ticks (idle idx1c both +1/2) => native integrates player motion ~2x per
    V-int, overshooting to X=02a9 and stalling into the exit trigger (web stays
    0284/025e). Early-exit 00A070 then zeroes 0266/0240/0241 + re-fade 0248=40,
    tearing down cutscene state => black even when the commit is redirected.
  * BACKUP B (glue.c m68k_write16, env-gated OFF): PC==00A302 && addr==0244 &&
    val==2 && 02BA!=0 => val=(0A62). s101b: premature commit now writes 35, cycle
    34->35->..->37 via 005ADE; NO mode-2. But frames stay black (cutscene bit0=0
    skips 005AE2 VRAM init after teardown) => render fix still open.
  * US REGRESSION s101us (assist OFF): flush 10411 / mode-24 10441 / lives 2,
    sewers HUD bar present. No change to the playable path.
  * TOOLING: web/test/ram-trace.html; native/tools/s101-web.ps1, s101-diff.ps1;
    s69-native.ps1 -EuAttractAssist.
  * => Next: s102 = correct the ~2x demo-player per-V-int pacing (A) OR prevent
    the early-exit teardown so the EU attract cycle RENDERS (not just commits);
    confirm the authentic title-tile upload.
- **Session 102 (2026-11-28): CORRECTS s101 — THE 0286 ENTRY TIMER RATE IS
  IDENTICAL NATIVE/WEB; THE MISPLAY IS A 2x HORIZONTAL INTEGRATION (0027DC add +
  0045F0 adjust) PLUS A MISSED VELOCITY RESET. RENDER BLACK IS UPSTREAM CUTSCENE
  UPLOAD/DISPLAY (present MID-demo, pre-exit), NOT THE TEARDOWN — B+ TEARDOWN
  NO-OP TESTED AND REVERTED. NO NET ENGINE CHANGE. US REGRESSION CLEAN.**
  * METHOD: extended-word cosim (s102c native OBJ-TL + s102w web trace adding
    FF1A40/44/48/4A velocity words) + disasm 000760-000860 / 0026D4-002800.
  * CORRECTION: 0286 is ADDI #1 at 0007E6 inside the main loop, which completes
    once per TWO V-ints (two 0516 phase waits at 000786/0007C2). Its rate matches
    web (+1/2 V-int) everywhere; s101's "0286 +1/tick" was a t-column artifact.
  * FINDING: 002752 loops object ctxs; 0026D4 clamps X-vel (54)=FF1A44 by
    (58)=FF1A48 and feeds X-impulse (50)=FF1A40; 002752 ASR#8 adds to X
    (36)=FF1A32, then 0045F0 (collision/adjust) snaps X back. During idx08
    c286>=0x12 native nets -3/iteration vs web -1.5/iteration (2x horizontal);
    native also misses web's X-vel reset 0600->0480 at c286=0x18. Net: persistent
    ~7px Y offset + X path diff -> native stalls X=02a9 into the exit trigger at
    idx40 while web passes at 0284. Root = EU demo-player physics/adjust fidelity
    (0026D4/002752/0045F0 + object routine 008xxx), engine/recomp-side.
  * RENDER: s102f mid-demo frame (f2150, BEFORE early-exit) is BLACK => the attract
    scene never uploads/displays natively; black is upstream cutscene VRAM/VDP
    display, not the 00A070 teardown. s102e tested a B+ no-op of the teardown
    re-fade (00A0A0 MOVE #40,(0248)): ineffective, REVERTED. Backup B (cycle
    redirect) remains the only assist; glue.c net-unchanged from s101.
  * US REGRESSION s102us (assist OFF): flush 10411 / mode-24 10441 / exit 12707 /
    recommit 12738 / lives 2; sewers HUD bar present (score 001730).
  * => Next: s103 = (a) fix the 2x horizontal adjust + missed vel reset fidelity;
    (b) probe upstream cutscene upload / VDP display-enable (native DUMP_VRAM
    mid-demo) to make the EU attract scene render.
- **Session 103 (2026-11-28): FIRST DIVERGENCE = c286=0x18 (web runs an EXTRA
  object-coroutine tick native misses); RENDER BLACK CORRECTED AGAIN — VRAM TILES
  ARE PRESENT, DISPLAY-ENABLE + PLANES IDENTICAL, FADE=0; THE BLACK IS AN ALL-ZERO
  CRAM (PALETTE NEVER UPLOADED) WITH AN UNCOMPLETED EU DMA. ADDED DUMP_VDP
  MEASUREMENT OP. US REGRESSION CLEAN.**
  * METHOD: s103-ledger.ps1 (per-frame aligned X/Y/vel + native store-pc cadence,
    reusing s102c/s102w) + s103a OBJ-TL of countdown/resume words FF1A5A/56 +
    disasm 004900-004A00 / 00A6C0-00A7C0 + DUMP_VRAM/DUMP_VDP mid-demo EU vs US.
  * FIDELITY: native/web X/Y/vel identical through c286=0x17 (idx08). At 0x18 web
    executes an extra object tick on the ODD V-int (v44 0600->0480 = 003410 without
    008C04); native's object resume is rigid ~1/2 V-int and misses it, then stays
    pinned v44=0600 and stalls X=02c0 ~3 iterations early. Demo player is an
    unrolled yield sequence 00A6F4-00A896; scheduler 004970 resumes when
    countdown(76)==0, yield 0049B0 saves resume(72). Native step cadence ~1/2 V-int
    with slips; web shows extra ticks / phase slips (idx0c holds). Root =
    scheduler/V-int object-resume cadence, engine-side (not pad/timer/physics math).
  * RENDER: CORRECTS s102. Mid-demo EU VRAM banks 00000-09000 byte-identical to US
    (tiles uploaded); reg1=64 (display on) and planeA/B=C000/E000 identical; fade
    0248=0. But EU CRAM ALL-ZERO vs US fully populated => black = missing palette.
    EU DMA regs uncompleted (reg19/20=FFFF len, reg21/22/23=00/00/80) vs US
    completed (len 0040, src 7F91D1) => CRAM palette DMA never finishes natively.
  * TOOLING: DUMP_VDP input op (VDP reg file + CRAM text) mirroring DUMP_VRAM
    (input_script.c/.h, main.c runner_dump_vdp_file); s103-ledger.ps1; s103e/u.input.
  * US REGRESSION s103us (assist OFF): flush 10411 / mode-24 10441 / exit 12707 /
    recommit 12738 / lives 2; sewers HUD bar present. Additive op, no behavior change.
  * => Next: s104 = (a) match web's object-resume cadence (extra V-int tick) to fix
    the EU demo misplay; (b) fix the CRAM palette DMA so the attract scene renders.
- **Session 104 (2026-11-28): COROUTINE ARCHITECTURE FULLY MAPPED; MISPLAY =
  NATIVE ACCEL-LOOP UNDERRUN (1.33 vs web 2 passes/iter) → WALL-PROBE WAIT-LOOP
  SPIN (8250, 453E≠0, X pinned 02c0); RENDER BLACK = PALETTE DMA IS MODE-INIT-ONLY
  (0006DA→D60) AND DOWNSTREAM OF THE MISPLAY. US NATIVE PASSES BOTH LOOPS (engine
  conventions correct). PAD/0684 HYPOTHESES TESTED+REJECTED.**
  * METHOD: callscan/imm-scans (4970/33EA/169C/D60/C66, yield trampolines,
    FF0AAA/FF1A0E loads); disasm s104a–t (main loop, V-int 4DF0+table 20002,
    drivers, accel/wait loops, 453E, 33EA, palette chain, 4FD8 issuer);
    s104-cadence.ps1 (native OBJ-TL resume-steps vs web per-frame samples);
    runs s104m/n/s/u/v (EU+US) + web s104w/x.
  * ARCHITECTURE: TWO coroutine layers. Main player ctx FF1A0E resumed via
    (4,A4)=FF1A12/14 by drivers 0031B2/0039EC (main loop 000776/00077E, 2/iter,
    first half; state (20,A4) idx into FF225A); yields 0031E0/003A14 save return
    PC. Sub-actions via 004970 gate ((0,A4) BMI, (2,A4)=FF1A10>=4) resuming
    (72)=FF1A56/58, countdown (76)=FF1A5A (SUBI store pc=00498A), yield 0049B0,
    wait-set 0049AA; ticked by JSR 4970 INSIDE loops (8250/8C14). V-int 4DF0
    dispatches table[0516] @20002: phase4=4E40 (queue drain 4B4C FF045E/045A +
    scroll 1606 + flushes 4E80/4E74), phase8=4E52 (16A4 flag routines + 4ED6
    per-object VRAM DMA walker). INSN_TL is BLIND during attract (interp-executed
    blocks); OBJ-TL store truth is the measurement path.
  * MISPLAY: accel loop 8BFC(reset 0380)/8C04(+01A0)/8C0E→33EA(−0180) per pass;
    native ~1.33 passes/iter vs web 2/iter (web v44 ramp +0x40/iter to 0600 cap,
    brake step 9340→33EA −0140 at c1a = the s103 c18 extra decay). Native misses
    the brake, overruns into wait loop 8250 (453E wall probe ≠0 forever, X pinned
    02c0) and spins 60+ iters; web exits both loops in 1-2 iters (9198 path).
    US native (s104n) traverses the same loops cleanly ⇒ EU-specific data/timing,
    not a general codegen bug. Sub-action walk script A6F4–A896 cycles ~13 iters
    longer natively before reaching A9xx/brake.
  * RENDER: CRAM palette DMA enqueued ONLY at mode-init 0006DA→000D60 (D0=4,
    len 64, src FF23A2 staged by 000C66 copy FF2322→FF23A2 gated 05D4>1). EU last
    DMA = VRAM copy (reg23=80, len FFFF) ⇒ palette DMA never issued during attract
    because the stalled demo never reaches the mode commit ⇒ (b) downstream of
    (a). VDP DMA engine itself fine (tiles identical US; US palette DMA completes;
    4FD8 issues cmds + polls DMA-busy status).
  * REJECTED: 0502 dual-source (demo feed 005A92 sets / V-int chain clears each
    iter) is normal half-phase behavior; 0684 request bits = scroll/camera
    (1DA2/1E26/25C6/264A; setter 169C called from 1856 chain), not player ticks.
  * TOOLING: s104-cadence.ps1; INSN watch += 31B2/39EC/31D8/3A12/27FE/285A
    (env-gated measurement only; carried in segagenesisrecomp.diff).
  * US REGRESSION: s104n US attract demo completes (post-demo 1541C/1548A/154B8/
    154FC); engine change is measurement-only.
  * => Next: s105 = (a) single-step the sub-action walk→brake branch (A8xx→A9xx/
    9340) and its inputs at c14–c20; measure 4970 tick rate (1A5A pc=00498A
    stores/iter) native vs web 1a5a transitions; find why native accel pass rate
    is 1.33 vs 2/iter; (b) after the cadence fix re-run s103e to confirm CRAM
    fills (palette DMA downstream).
- **Session 105 (2026-11-28): s104's "ACCEL UNDERRUN" RETRACTED — NO PASS-RATE
  GAP (both sides 1 accel pass/iter, +0020/iter to 0600 cap). WALK CYCLE IS A
  PURE ANIM LOOP (no exit branch); walk→brake is MAIN-driven via (72) rewrite
  gated by 453E. REAL DIVERGENCE = NATIVE DEMO RUNS ~6 ITERS AHEAD OF WEB WITH
  INVERTED PAD HALF-PHASE (entry 0286-reset f2025 vs web ~2038-2050; 0502=8
  latched 2nd half native vs 1st half web). NATIVE DOES REACH BRAKE SCRIPTS
  (A970/A980/A9AC at c29). SIX CONTROLLED RUNS PROVE THE PHASE IS INVARIANT TO
  threshold / forced-fire / pacing / assist ⇒ ROOT NARROWED TO HYBRID CYCLE
  ACCOUNTING (V-int grid phase vs GPGX exact cycles). ENGINE LEFT AT PROVEN
  s104 STATE; US REGRESSION INTACT.**
  * METHOD: s105-tick.ps1 (native 1A5A pc=00498A stores + 1A56/1A44 events vs
    web per-frame transitions, per 0286); s105-pos.ps1 (aligned X/sub-PC/
    grounded/pad ledger, native carry vs web sample); disasm s105a–f (4970
    scheduler, accel head 8B68/tail 8C76–8DA4, exit+brake 9198–93C0, walk
    A6F4–A8A6, brake A8A6–A960); runs s105m/p/q/r/s (EU) + s105us (US) + web
    s105w (keys += 2b6,1a16,1a22,1a58,1a32,1a34,502,50c).
  * SUB-LAYER SEMANTICS (s105a): 4970 gate (0,A4) BMI / (2,A4)>=4; (76)=0 →
    resume (72) now; (76)=N>0 → SUBI #1 (store pc=00498A), wait while >=0;
    negative → clamp 0 + resume; 49AA sets FFFF = wake-next-tick; 49B0 yield.
    Walk script A6F4–A896 sets (76)=0 (step every tick); brake script A8A6+
    sets (76)=3 (4 ticks/step). Walk cycle A8A2 BRA A6EA = pure anim loop;
    exit ONLY via main rewriting (72): 9198→CC4C/A980, 8CDC→A8A6, 9256→AD80/
    ADC6, 935C→A9B0/AB04 — all reached off 453E==0 (wall probe on (38,A4)).
  * DIVERGENCE (s105m vs s105w): native 0286 reset pc=005158 @f2025, web
    ~2038-2050; at equal frame native X/sub-PC/grounded lead ~12 frames;
    pad 0502=8 end-of-odd-frame native vs end-of-even web (half-phase
    inverted); native X pin 02C0 spans c1C–c28 (13 iters) vs web c23–c30 (8);
    native brake scripts at c29, web c2F. s103's "missed brake c18" = the
    phase offset, not a missing decay pass.
  * CONTROLLED (all native-identical): PAL g_vblank_threshold 312*488 (INERT:
    own-backend V-int comes from scanline scheduler glue_own_interrupt, not
    the threshold); glue_yield_for_vblank forced-fire guarded by
    !s_interleave_active (inert in fiber mode: interleave=0; accurate ran
    clean, phase unchanged); --pacing accurate; EU_ATTRACT_ASSIST OFF.
    ⇒ not pacing, not threshold, not the assist.
  * ROOT NARROWED: glue.c hybrid cycle accounting (CYCLES_PER_BUS_ACCESS=10
    per bus access) advances the raster/V-int grid at an ESTIMATED rate vs
    GPGX exact per-instruction cycles → V-int grid lands at a different
    main-loop half-phase → pad latch inversion + boot entry lead. US demo
    tolerates the shift; EU brake window does not.
  * ENGINE: both experimental edits REVERTED (submodule back at 2a4017a,
    runner clean); diff unchanged. US REGRESSION s105us: flush 10411 /
    exit 12707 / lives 2 — playable route intact.
  * => Next: s106 = (a) measure native hybrid cycles per 0286 iteration
    (g_hybrid_cycle_counter/g_cycle_accumulator) vs GPGX exact cycles/frame,
    and/or compare native-US vs web-US pad phase to confirm the grid shift
    is general; (b) make the interp/hybrid cycle accounting exact (per-
    instruction cycle table) or re-phase the V-int grid to the raster line;
    (c) after phase alignment re-run s103e to confirm CRAM fills + render.
- **Session 106 (2026-11-28): s105 HYBRID-ATTRACT-PACING SUSPECT RETRACTED —
  POST-BOOT ITERATION RATES ARE IDENTICAL; THE DIVERGENCE IS A BOOT-ESTABLISHED
  ITERATION OFFSET, NOT ATTRACT PACING. US native main loop enters 10 wall
  frames (5 iters) EARLIER than the oracle (f73 vs f83), decomposed into +3
  (first V-int handler f17 vs f20, pre-unmask cycle estimate) and +7 (Z80
  sound-init ready wait). ROOT OF THE +7 = Z80 BUS-ARBITRATION STALLS UNMODELED
  (NO_BUS_HALT=1 default + FULL_SYNC forward-sync negates halt). PROVEN: with
  BOOT_ASSIST / FULL_SYNC / NO_BUS_HALT ALL OFF (hardware arbitration, real
  Z80) US main-loop entry aligns EXACTLY to oracle f84 and boot completes
  clean. BUT the clean config DEADLOCKS at the first gameplay Z80 sound
  handshake ($A00FAC mailbox + $A11100 BUSREQ poll, ~f2850, watchdog 7202) ⇒
  FULL_SYNC is load-bearing for gameplay ⇒ the boot assists CANNOT be retired
  globally yet. EU ATTRACT = SEPARATE RESIDUAL: demo commits ~6 iters early
  (growing +6→+8), pad parity still inverted, render still BLACK (s100
  attract-selector / palette-DMA downstream) — NOT fixed by boot-phase
  alignment. ENGINE LEFT AT PROVEN STATE (no edits; submodule 2a4017a, diff
  unchanged).**
  * METHOD: s106-rate.ps1 (cumulative 0286 vs wall frame, native OBJ-TL carry
    vs web per-frame sample; locates WHERE the lead accumulates). 0288 =
    per-V-int counter (handler ADDI #1,(FF0288) @004E14; table[0]=4E36 RTS so
    it ticks during init) decomposes first-handler frame vs ready-wait length.
    Disasm s106a (boot init 000210–000420: DBF delay loops + Z80 bus spin
    00025A + VDP status spin 00032C), s106b (V-int 004DF0–004E64). Runs
    s106us/u2 (US baseline + 0288), s106nb/nh/nz/ns (assist-invariance matrix),
    s106n2 (US hardware-arbitration clean), s106ec (EU clean), s106ur (US
    route clean, stalls); web s106wus0/wus2 (US boot 0286/0288 from f0).
  * US BOOT OFFSET: native 0286 starts f73, web f83; delta constant +5 iters
    from f100, both 2 frames/iter after ⇒ pure boot offset, not an attract
    rate gap. 0288: native first handler f17, web f20 (+3); native enters the
    main loop after ~57 V-ints, web after ~64 (−7) ⇒ the Z80 ready wait is 7
    ticks short because native's Z80 skips bus-arbitration stalls.
  * ASSIST INVARIANCE (US, all still +5): BOOT_ASSIST off; NO_BUS_HALT off
    (FULL_SYNC forward-sync negates halt); FULL_SYNC off (NO_BUS_HALT still
    on); SPLASH_ASSIST inert (removed from engine s65). ONLY all three off
    (hardware arbitration) aligns US boot to f84. The exact-cost table
    (g_game_insn_costs, ~600 entries) covers neither attract nor boot PCs ⇒
    that path cannot pace them (s105 table idea inert).
  * CLEAN-CONFIG LIMITS: US route reaches mode 3 / lives 2 then stalls f2850
    at the Z80 sound handshake (watchdog 7202) ⇒ FULL_SYNC needed for gameplay.
    EU clean: 0286 +6 at demo entry growing to +8, X lead ~15f, pad parity
    still inverted, attract f2400 BLACK ⇒ EU attract-selector residual (s100).
  * => Next: s107 = model Z80 bus-arbitration fidelity so boot init runs at the
    hardware rate (aligns phase) WITHOUT starving gameplay Z80 handshakes
    (FULL_SYNC must respect bus-halt debt); verify US route alive + US boot
    aligned; then the EU attract-selector residual (s100) + s103e CRAM/render.
- **Session 107 (2026-11-28): s106 Z80-BUS-ARBITRATION ROOT RETRACTED — THE Z80
  IS EXONERATED FOR BOOT LENGTH; THE +3/+7 OFFSET IS 68K-SIDE BOOT PACING.
  s106's assist-invariance matrix was PARTLY INVALID: s69's -NoBootAssist /
  -NoZ80Sync / -NoLockstep set the env to '0' but the engine parses all three
  with getenv()!=NULL ⇒ the switches were NO-OPS (fixed: Remove-Item, plus new
  -NoBusHalt). True matrix (400f, 0286/0288 ticks): baseline ≡ -NoBootAssist ≡
  -NoZ80Sync ≡ -NoBusHalt ≡ ack-window-always ≡ ARB-on = f17/f74; -NoLockstep
  (±FULL_SYNC) = f18/f78; s106 clean (all off) = f84. Z80 [KEY] $0038 handler
  count = 1 at f75 AND f85 (68K 0288 = 58/68) ⇒ the driver init is a FLAT
  cycle-count stream with IFF1 off, NOT IRQ-tick driven; boot wall length is
  68K-side pacing (lockstep sub-chunk granularity / cycle estimate / DMA),
  not Z80 rate. Implicit per-access halt debt (new GENESIS_Z80_ARB knob)
  charges only 0.1–0.5% of Z80 cycles during boot ⇒ inert; ack-window-always
  (new default, GENESIS_BUS_ACK_INSTANT=1 bisect) also inert for the offset.
  Boot wait located: 098D24–098D4C ack-cell poll (098A10/098A30 handshakes);
  boot DAC cmds 098B6C/098B84 single handshake; driver upload 098A40.
  KEPT (hardware-correct, offset-inert): ack window applies regardless of
  NO_BUS_HALT; optional ARB halt-debt model (+ARB_STALL/ARB_WAIT); stats
  arb_z80_cycles. US ROUTE VERIFIED ALIVE + FRAME-IDENTICAL under the new
  default: flush 10411 / mode24 10441 / exit 12707, lives 2 throughout,
  sewers bar present (f11000), fallbacks/irq_caps 0 (s107ur).**
  * METHOD: true knob matrix s107m1–m8 (fixed s69 switches); ARB calibration
    s107a/b/c (stall 70/140 master, wait 0/4); ack bisect s107m6/m7; Z80 IRQ
    census s107e1/e2 (--exit-at-frame 75/85 + GENESIS_Z80_INSN_TRACE);
    disasm s107d–j (boot 420–780, sound service 098000/098A10/098B6C/098D24);
    full route s107ur (replay-best, 13000f).
  * => Next: s108 = 68K boot exact-cycle accounting (DBF / VDP-DMA freeze /
    spin-yield granularity / lockstep sub-chunk pacing) to close the +3
    pre-unmask and +7 ready-wait gaps; then the EU attract-selector residual
    (s100) + s103e CRAM/render.
- **Session 108 (2026-11-29): boot exact-cycle accounting — +3 localized to
  VDP data-write pacing (W=6 closes boot to oracle f20 exactly); adoption
  blocked by the assist-tuned 68K/Z80 fixed point (default W=0); cycle
  probes + boot hot-loop map kept; US route frame-identical (s108ur3).**
  * TAP SEMANTICS: 0288 = per-V-int counter (first tick = boot length,
    native f17-18 / web f20); 0286 = title-service counter (f74 / web f83,
    re-zeroed ~f75). 0288 stores bypass OBJ-TL ⇒ exit peeks added
    (GENESIS_CYCLE_STATS → [CYC-STATS] v0288/v0286 + [CYC-PC] top-30 interp
    per-PC cycle histogram, m68k_interp_cycle_stats).
  * BOOT HOT LOOPS (s108c/d/e disasm + histogram): 000E3E work-RAM byte
    clear 65006 iters; 00026C stack clear 16384; 000ED6 + 006C78 VRAM clears
    = 65536 VDP data word writes pre-unmask, display OFF (reg1 0x24 until
    00070E). Shipping boot is EMITTED with the baked exact-cost table
    (boogerman_us_cycles.c, DBF=10); interp PRM fallback=12 ⇒ FORCE_INTERP
    probes overcharge ~1.5f (parity gap noted).
  * +3 = oracle per-word VDP data-write charge missing natively.
    GENESIS_VDP_WAIT_CYCLES=W (data writes only, boot-window gated at
    FF0288!=0): slope 0.51 f/W confirms 65536 accesses; W=6 ⇒ first 0288
    tick f20 = oracle (peeks s108b0a/b vs b6a/b). Ctrl/status charging
    distorted service install (s108w12) ⇒ excluded.
  * ADOPTION BLOCKED: W>0 full-run AND boot-gated both break attract commit
    (0244 silent, s108ur/ur2): Z80 keeps its per-line budget during 68K
    stalls ⇒ boot-end service phase shifts ⇒ assist-tuned fixed point
    breaks (cf. s106 FULL_SYNC). Default W=0; knob+gate kept for s109
    (re-tune boot assists / stall-consistent Z80 pacing, then adopt W=6).
    0286 span residual (74/76 vs 83) = post-unmask lockstep-granularity
    knob, also s109.
  * ROUTE VERIFIED s108ur3 (replay-best 13000f, W=0): level-init @2820,
    flush @10411, exit @12707 frame-identical; sewers f11000 PNG alive with
    HUD bar + lives 2; fallbacks/irq_caps 0. (0244/022E OBJ-TL silence in
    long runs = tap anomaly; gameplay markers + PNG are truth.)
  * METHOD: probes s108p1–p3; sweeps w12/w8/w16/c12, d6/d4/d8/w0; histograms
    h12/h0; peeks b0a/b0b/b6a/b6b; routes ur/ur2/ur3; disasm s108c/d/e.
  * => Next: s109 = adopt W=6 boot fidelity via assist re-tune /
    stall-consistent Z80 pacing + 0286 span knob; then EU attract-selector
    residual (s100) + s103e CRAM/render.
- **Session 109 (2026-11-29): W=6 ADOPTED as US default boot pacing — s108
  "adoption blocked" CORRECTED (census artifact + absolute-tail
  misalignment, not a broken fixed point); retimed route proven alive;
  Z80 stall-pause knob kept (measured inert); 0286 lockstep knob viable
  (lockstep-off route alive), adoption deferred; EU attract deferred.**
  * S108 CORRECTION: reliable grep census shows boot-gated W=6 commits
    attract 0244=0x34 @1816, Start 0x1 @2346, level-init 0258=0 @2821,
    flush @10410 normally (s109ur6). s108ur2's "0244 silent" was the broken
    PS Select-String census + OBJ-TL tap anomaly. Z80 phase at unmask was
    NOT the discriminator: W=6+pause ~= W=6 (insns 225221718 vs 225221590).
  * REAL RESIDUAL = input alignment: early markers +1 but flush -1 vs W=0
    (camera-gated WAIT_RAM16_GE absorbs drift non-uniformly); the
    absolute-frame sewers tail missed the exit hold. Tail retimed -1 ⇒
    exit 0258=2 @12706, lives 2, sewers f11000 PNG alive + HUD bar,
    fallbacks/irq_caps 0 (s109ur6r).
  * ADOPTED: vdp_wait_cycles default = g_genesis_pal ? 0 : 6 (boot-gated).
    US boot f20 = oracle (default peek s109adb f31 v0288=12). EU keeps 0
    pending its oracle boot length + attract re-verify (s110).
    replay-best.input = retimed route, proven under DEFAULT env (s109ad:
    2821/10410/12706, insns identical to ur6r); replay-w0.input preserves
    the W=0 route (pair GENESIS_VDP_WAIT_CYCLES=0; s109ur0 frame-identical
    2820/10411/12707). Bats pick up replay-best automatically.
  * KEPT KNOB GENESIS_Z80_VDP_PAUSE: machine_z80_sync_stamp() subtracts
    this frame's boot VDP stalls from the Z80 sync stamp + per-line top-up
    (withholds stall-derived Z80 time). Measured NOT load-bearing; off.
  * 0286 SPAN KNOB (b): -NoLockstep (FULL_SYNC on) route ALIVE (s109nl0:
    level-init 2830, flush 10410, exit 12707) ⇒ lockstep-granularity knob
    viable (s107: 0286 first tick 74 on / 78 off / 84 clean vs web 83).
    Adoption deferred s110: needs its own route retime + proof and keeps
    the boot-handshake margin question open.
  * PROBES: [CYC-PEEK] extended (v0244/v0258/v05D4/v02BA/v0A65/v1506).
  * METHOD: peeks a0/a6/a6p/b0/b6p; routes ur0/ur6/ur6p; retimed ur6r;
    lockstep-off nl0; adoption ad/adb. (d) EU attract-selector residual
    (s100) + s103e CRAM/render deferred to s110.
  * => Next: s110 = 0286 span knob adoption (boot-only lockstep / chunk
    granularity, route retime + proof); EU oracle boot measure + W=6 PAL
    adoption if it closes; EU attract-selector residual (s100) + s103e.
- **Session 110 (2026-11-29): boot-only lockstep ADOPTED as US default
  scheduler (0286 span 79-80 vs full-64 75-76, web 83; boot f20 kept);
  route proven alive with the UNCHANGED s109 tail; W=6 ADOPTED for PAL
  (EU oracle boot f17 = native W=6 f17; attract +1f inert);
  GENESIS_Z80_VDP_PAUSE RETIRED (inert twice).**
  * SCHEDULER KNOB: GENESIS_LOCKSTEP now value-parsed: 1 = full sub-chunk
    lockstep, boot = lockstep only until the boot gate (FF0288!=0, shared
    glue_boot_done()) then single chunk, 0/off = legacy. Unset = region
    default (US boot-only, PAL full). GENESIS_LOCKSTEP_CHUNK tunes the
    sub-chunk span (default 64). s69: -Lockstep <mode> forces, -NoLockstep
    = 0, unset = region default; US bats set LOCKSTEP=boot.
  * SPAN MATRIX (f100/f80 exit peeks, 0286 ticks every 2 frames): full-64
    first tick ~75-76; boot-only ~79-80; off ~79-81; chunk244 ~79-80;
    chunk32 ~69-70 AND boot f19 (rejected); chunk>=64 keeps boot f20.
    Web US re-verified f20/f83 (s110wus). Coarser saturates ~79-81 with
    FULL_SYNC on (clean 84 breaks gameplay, s107) => the remaining 3-4f
    to 83 is the s106 boot-established iteration offset, NOT granularity.
    boot-only chosen: best viable span + proven boot interleave + nl0-
    proven post-boot scheduler.
  * ROUTE PROVEN s110urB (13000f, plain default env, replay-best tail
    UNCHANGED): attract 0244=34 @1820, Start @2356, level-init 0258=0
    @2831 + lives 2, flush @10409, mode24 @10439, exit 0258=2 @12706
    (same exit as s109 — no retime needed); sewers f11000 PNG alive +
    HUD bar (score 1150); fallback_hits 0 through f12960.
  * EU: web oracle boot f17 (s110weu); native EU W=0 f16 / W=6 f17
    (s110e0/e6) => vdp_wait_cycles default 6 for BOTH regions. EU attract
    commit @1803 (W=0) vs @1804 (W=6), same pc 015664 => +1f inert; the
    s100 selector residual is untouched => s111.
  * RETIRED GENESIS_Z80_VDP_PAUSE: inert under boot-only too (s110p0s vs
    p1s: insns 45690932 vs 45691062, markers identical; cf. s109 ur6~=ur6p).
    machine_z80_sync_stamp = plain wall-frame stamp; g_vdp_pause_stalls
    and the per-line top-up subtraction removed. Post-retire sanity
    s110sanU/sanE insns IDENTICAL to the pre-retire proofs (1303668 /
    1796132).
  * replay-w0.input now pairs GENESIS_VDP_WAIT_CYCLES=0 AND
    GENESIS_LOCKSTEP=1 (its proof was under full lockstep).
  * METHOD: matrix mB/mF/mO/mF32/mF128/mF244 + mB80/mF80/mO80; web
    wus/weu; EU e0/e6 + eu0/eu6 (2800f attract); route urB; pause
    p0/p1/p0s/p1s; sanity sanU/sanE.
  * => Next: s111 = EU attract-selector residual (s100: demo commits ~6
    iters early, render BLACK) + s103e CRAM/render; 0286 span residual
    (79-80 vs 83) via the boot iteration-offset work (M3 sound/Z80 RE).
- **Session 111 (2026-11-29): EU residual RE-LOCALIZED under s110 defaults —
  mid-demo STALL (+13 iters), not early-exit; slip census shows web slips 14x
  (uncompensated) during cutscene uploads while native ~0 net; root = fixed
  per-line raster cannot absorb in-service V-int DMA freeze debt. Three
  measured knobs added (interp exact-cost / copy-fill freeze / full-run VDP
  wait), all default-off or inert; US route frame-identical. NO adoption.**
  * RE-BASELINE (s111e0 vs web s111w): EU no longer early-exits by f2800;
    demo STALLS (X pin 02D9, v44=0) with +13 iter lead (0286 387 vs 374;
    0288 965 vs 958); CRAM all-zero (s103e) => render black downstream.
  * SLIP CENSUS (tools/s111-slip.ps1, 0286 tick intervals): web = 359 gap2 +
    14 gap3 (uncompensated slips at 2154-2184/2422-2432/2518-2573/2771-2798 =
    cutscene VRAM uploads); native = 43 gap1 + 298 gap2 + 44 gap3 (paired
    boundary jitter, ~0 net). Lead = census difference. 0288 = exactly
    1/frame on BOTH (no double V-int delivery).
  * INTERP EXACT-COST knob GENESIS_INTERP_EXACT_COSTS (m68k_interp.c) + link
    game_cycles.c + per-game table TU (native/CMakeLists.txt): PRM port
    undercharges TST (xxx).L phase-wait spin 4 vs stamped 16; =1 makes spins
    16 but cadence/lead UNCHANGED (e1 0286 388, insns 39.9M vs 60.4M) ⇒ interp
    PRM NOT the lead cause. Kept OFF default (FORCE_INTERP parity tool).
  * COPY/FILL FREEZE (genesis_vdp.c dma_freeze_charge): VRAM copy/fill now
    charge the 68K freeze (hardware parity). e3 BIT-IDENTICAL to e0 ⇒ attract
    uploads use 68K->VDP DMA (already charged), not copy/fill ⇒ inert here.
  * FULL-RUN VDP WAIT knob GENESIS_VDP_WAIT_FULLRUN (glue.c): post-boot
    data-write wait states; e4 ~identical (−45k insns, same census) ⇒
    post-boot data writes negligible ⇒ NOT the lead cause.
  * ROOT (=> s112/M3): native raster is a FIXED per-line grid; the owed 68K
    DMA stall from in-service (V-int) transfers only advances the audio/Z80
    stamp (glue_charge_68k_stall), never stretches the raster / main-loop
    resume; web's cycle-accurate raster absorbs the freeze and slips 14x.
    Closing requires the raster grid to respect DMA freeze debt (scheduler
    rework, M3 scale) — same family as the 0286 span residual.
  * US REGRESSION s111ur (replay-best 13000f, default env): attract 1820 /
    Start 2356 / level-init 2831 lives 2 / flush 10409 / exit 12706,
    fallbacks 0 — frame-identical to s110urB. Boot insns identical: US
    1303668 (u2), EU 1796132 (e3b).
  * METHOD: e0/e1/e2/e3/e3b/e4 + web s111w; slip census; US u2/ur.
  * => Next: s112 = make the raster/main-loop schedule absorb in-service V-int
    DMA freeze debt so native slips like the oracle (closes EU demo lead +
    stall + CRAM/render); re-verify US route + boot anchors after.
- **Session 112 (2026-11-29): raster DMA-freeze debt absorption REWORK built +
  measured — closes ~4/13 EU lead iters, NOT the slip structure; breaks US
  route + boot anchors when on ⇒ NO adoption (all knobs default OFF).**
  * MECHANISM RE-READ: in-service handler cycles (incl. DMA freeze) ALREADY
    land in s_irq_cycle_debt (own_deliver_vint counter delta) and are paid at
    488/scanline. The unabsorbed path is MAIN-LOOP freeze: the chunk budget
    charges at most one scanline yield and drops the remainder at the next
    chunk's budget reset (fixed per-line grid).
  * KNOBS (glue.c / genesis_vdp.c, default OFF): GENESIS_RASTER_DMA_DEBT pays
    main-loop freeze as raster debt (s_irq_cycle_debt + s_main_dma_debt subset,
    budget baseline re-synced) and LATCHES crossing V-ints until the freeze
    drains (hardware cannot take IRQs mid-transfer); GENESIS_VDP_WAIT_ACTIVE
    charges post-boot DATA-port writes at the raster-gated per-word rate via
    new gvdp_data_write_charge (= dma_freeze_charge: ~27 cyc/word active,
    ~2.4 blanked — NOT the boot W=6). Probes GENESIS_DMA_DEBT_TRACE /
    GENESIS_VDP_WAIT_TRACE print charge site (svc/ilv/blanked) and volume.
  * CHARGE-SITE CENSUS (s112e2/e4): attract cutscene uploads are MAIN-LOOP
    single-word DATA-port writes (svc=0, blanked=0), 18423 in f2000-2099 —
    NOT 68K→VDP DMA, NOT copy/fill. They land ~150f EARLIER than web's slip
    windows (2154+) because native runs ahead ⇒ the s111 frame-matched "no
    charges in window" reading was a phase-mismatch artifact; s111's
    "in-service" wording corrected to main-loop data writes.
  * EFFECT (s112e4/e5 vs web s111w): lead +13 → +9 (0286 383 vs 374; 0288 961
    vs 958); census STILL paired 43 gap1 / 294 gap2 / 44 gap3 vs web 359 gap2 +
    14 uncompensated; stall persists (X pin 02D9 @2799). Native uploads are
    SPREAD (~0.7 write/line) so freeze debt never spans a vblank ⇒ the V-int
    latch barely fires (e5 vs e4 −1846 insns, identical census).
  * ADOPTION REFUTED: knobs ON change boot anchors (US f100 insns 1206312 vs
    1303668; EU 1700822 vs 1796132) and BREAK the US route (s112ur: attract /
    Start / level-init / flush / exit ALL missing, fallback_hits 109) ⇒ keep
    default OFF; US default route remains s111ur-identical.
  * => Next s113: phase-match native upload bursts to web slip windows by 0286
    iteration index (not wall frame); the residual slip structure tracks
    demo-playback phase (s100 per-tick fidelity gap), not raster pacing alone.
  * METHOD: e1/e2/e4/e5/e6 + u1/ur; charge-site + wait traces; slip census;
    boot-insn anchors; route markers.
- **Session 113 (2026-11-29): phase-match PROVEN (demo schedule idx identical
  in 0286; wall delta = boot jitter + web slips); per-tick gap refined to a
  resume-vs-physics phase ALTERNATION + hybrid tier excursion; uniform-tier
  test BLOCKED (force-interp stalls boot); no adoption.**
  * PHASE-MATCH (s113e1 vs s111w/s113w): every 02B6 demo-schedule index lands
    at the SAME 0286 value on both sides; wall-frame delta grows 11→24 =
    boot jitter 11 + web's 14 uncompensated slip frames. Wave-1 art-upload
    freeze phase-matched (native f1834–2026 vs web f1841–2037; 0286 reset
    @005158 both).
  * UPLOAD STRUCTURE: native art load STRADDLES the demo commit (post-reset
    wave idx01–25, ~15k words f2027–2099, no slips); web completes it
    pre-reset, and web's slip windows (idx3C–176) are later demo work native
    NEVER reaches: native demo player diverges (X Δ1 from idx10; v44 0800 vs
    web 0600 at idx3C), takes the early-exit teardown (00A0C4 @2441, 00A23E
    @2656) and pins X=02D9 ⇒ no post-idx3C uploads/CRAM ⇒ the s111
    slip-structure residual is downstream of the misplay, not raster pacing.
  * PER-TICK GAP FINEST FORM (s113e2/e4, PC-TL + INSN_TL): native
    player-coroutine resume ALTERNATES phase per iteration (accel→physics,
    then physics→accel); web is fixed accel→integrate. All native object
    work ctx=1 (main loop); handler 004DF0/4E00/4E14 emitted (774 entries
    post-reset) with ZERO object work inside handler. One-off EMITTED
    excursion f2374 (002752/0026FE/0039EC/003A12 emitted inside otherwise
    interp attract) ⇒ hybrid tier boundary reorders work. 0284 service bits
    MATCH web (same sequence modulo jitter) and player countdown ~0 both ⇒
    service-bit and countdown hypotheses REFUTED.
  * UNIFORM-TIER TEST BLOCKED: GENESIS_FORCE_INTERP=1 (s113e5) never leaves
    boot (v0286=0, v0288=48 @2800, 64.8M insns spin) ⇒ uniform-interp attract
    comparison needs post-boot-gated forcing or a tier-promotion fix (s114).
  * PROBES SHIPPED (default OFF): GENESIS_PC_TL(+_MAX) interp exec-PC trace
    (m68k_interp.c pc_tl_note) + glue_pc_tl_context(); INSN_TL watch list
    extended with 4DF0/4E00/4E14/4970/2752/931C/3410/26FE (reverse_debug.c).
  * REGRESSION: US f100 boot insns 1303668 = s111u2/s112 baseline (s113u1);
    default env untouched ⇒ US route s111ur-identical by construction.
  * => Next s114: census scheduler/driver pass counts per V-int phase on both
    sides; gate FORCE_INTERP post-boot (or fix tier promotion) to remove the
    resume-phase alternation; re-verify EU idx3C ledger + early-exit + upload
    phase, then US route + boot anchors.
  * METHOD: e1–e5 + u1; web s113w/w2/w3; phase-aligned ledgers (0286/0288);
    two-tier PC census; 0284/countdown refutations.
- **Session 114 (2026-11-29): force-interp stall ROOT-CAUSED + FIXED (handler
  ROM-only guard vs RAM helper); tier promotion EXONERATED; PRM undercharge
  = alternation root cause; GENESIS_INTERP_EXACT_COSTS ADOPTED default ON;
  EU demo phase-matches web through 0286=0184; US route alive, boot anchor
  re-baselined.**
  * FORCE-INTERP STALL: m68k_interp_run_handler's ROM-only guard HALTed
    (silently — own_deliver_vint ignores the status) at the RAM helper
    JSR $FF0202 inside the V-int mailbox routine 004FD8, reached via the
    phase-4 service (handler table at ROM $4E22: 0→4E3E, 4→4E40, 8→4E52;
    4E40 = BSR 4B4C/1606/4E80/4E74; 4E80→4FD8 = BUSREQ + BTST grant spin +
    mailbox copy + VDP DMA-busy spin). Handler aborted every frame after
    demo commit ⇒ 0516 never cleared ⇒ main spun at 0007C2 (s113e5
    v0288=48). FIX: pc_fetchable + live busview, same as the framed capsule
    (s114e1/e2 traces). Uniform-tier test UNBLOCKED (s114e3: boot completes,
    v0286=368 @800).
  * TIER PROMOTION EXONERATED: uniform-interp census has NO alternation but
    accel (931C/3410) NEVER runs ⇒ the resume pattern tracks the cycle-cost
    model, not the hybrid tier boundary (f2374 excursion was a symptom).
  * ROOT CAUSE = PRM UNDERCHARGE: hybrid + EXACT_COSTS=1 (s114e4) → fixed
    31B2→931C→3410→4970×4→2752→26FE×4→39EC EVERY iteration = web's
    accel→integrate. idx3C v44 0600 = web; X phase-matches web (0328@0088,
    02D0@0184; s113 "X pin 02D9" was the PRE-clamp value — the 0045F0 clamp
    now executes); NO 00A0C4/00A23E early-exit; 02B6=0074 at 0286=0176 =
    web ⇒ the late demo schedule/uploads (s113 "never reached") now run at
    matched phase.
  * ADOPTED default ON (env 0/off restores PRM). US route s114ur ALIVE:
    attract 1820, Start 2353 (−3), level-init 2829 (−2), flush 10409 /
    mode24 10439 / exit 12706 IDENTICAL; fallback_hits 0; lives 2 held.
    US f100 boot anchor re-baselined 1303668→1193853 (s114u1/u2); OFF
    reproduces 1303668 EXACTLY (s114u3 ⇒ run_handler fix inert in hybrid).
  * PITFALLS: OBJ-TL grep patterns must include the pc= field between f=
    and a= (two false "no stores" censuses); generated-C address literals
    are DECIMAL ("20002" = $4E22); .gen dumps are headerless (reset vec at
    file 4).
  * => Next s115: EU tail beyond 0286=0184 (web X 02E8 @01da) + upload/CRAM
    phase past idx176; re-census f2374-class emitted excursions under exact
    costs; then the 0286 span residual (boot-only 79-80 vs web 83) via M3
    sound/Z80 RE.
  * METHOD: e1–e4 + u1–u3 + ur; web s114w; ROM table read + s114d1/d2
    disasm; phase-aligned X/velocity/schedule ledgers; anchor both ways.
- **Session 115 (2026-11-29): EU tail census — phase-match extends to
  0286=0231, then Δ1 decel seed → walk misphase → early-exit; excursion
  root = interior-label dispatch miss 014AF0@098A30 (sound driver) ⇒
  framed fallback duplicated physics; upload/CRAM cadence phase-matched;
  boot-span iteration residual REFUTED under exact costs (both lockstep
  modes); US anchor 1193853 held. Measurement-only, no adoption.**
  * TAIL (e1 vs w f2900–4400): X/schedule/upload ledgers Δ0 through
    0286=0231 (idx≈00B0; two full walk cycles exact); Δ1 decel seed @0232
    (web 0283 / native 0284) grows to walk misphase by idx00C0 (X 0262 vs
    02d2 @0252), X pin 01D9 vs web 0320; early-exit 00A0C4 @f3678 (033B).
    Stream-exhaust 2b4=FFFF @0375 BOTH (native f3793 / web f3825); 5AC0/
    5ADE @3796; second demo (244=35) starts native @4011 / web @4050 and
    phase-matches again from its start ⇒ misplay specific to demo-34 tail.
  * EXCURSION RE-CENSUS: one-off emitted 2752/26FE×5/39EC/3A12 persists
    under exact costs at f3652 (PRM: f2374); root = [dispatch] interior-
    label miss $014AF0 inside func $098A30 (sound-driver region) ⇒ framed
    fallback runs a DUPLICATED physics pass (26FE×5 vs ×4). AFTER the Δ1
    seed ⇒ aggravator, not seed; tier promotion stays exonerated.
  * UPLOAD/CRAM: 1a58 pointer cadence + 02B6 idx align by 0286 within ±1
    web-slip jitter through the tail (b5d4/b6xx, a7xx, cd00, ad96, b0ba
    waves); palette staging FF23A2 active throughout (2169 stores). No
    structural upload divergence beyond the misplay.
  * BOOT SPAN (e2/e3/e4 vs w2/w3): 0286 IDENTICAL at every service
    milestone under default AND boot-only: round1 0→10; attract 244=34 @
    0368 (native f1804 / web f1811); 2ba=1/reset @0377 (f2023/f2036). Wall
    Δ 7→14f = web uncompensated slips. "79-80 vs 83" residual REFUTED
    under exact costs (PRM-era artifact).
  * REGRESSION: US f100 insns 1193853 (u1) = s114 baseline; no engine
    edits ⇒ US route s114ur-identical by construction.
  * => Next s116: root-cause Δ1 decel seed @0232 (X-writer PC census +
    physics-order PC-TL f3100–3200); emit interior label 014AF0 (098A30
    in-function switch) to remove the fallback excursion; then M3 sound/
    Z80 RE to retire assists.
  * METHOD: e1–e4 + u1; web w/w2/w3; per-frame-final OBJ-TL ledgers (X
    double-store pre/post sites); byte-swapped web word comparison;
    dispatch-miss grep; milestone span tables.
- **Session 116 (2026-11-29): Δ1 seed root-caused to a MISSED demo brake
  pass @iter 0018 (attract interp timing, NOT a dispatch gap); 014AF0
  reclassified as a coverage-gap function entry whose coroutine resume
  014CC2 needs an in-function switch — seeding it alone regresses boot,
  reverted. Measurement-only; US anchor 1193853 held.**
  * SEED ORIGIN (e2/e3 vs w2/w3/w4): first X divergence @iter 002F (nat
    0284 / web 0285), but the TRUE origin is iter 0018: web runs TWO
    physics passes (2nd executes the demo brake, vel 0600→0480) while
    native runs ONE (vel stays 0600, never brakes). Evidence TOMLs show
    NO dispatch/floor miss at that frame ⇒ resume-vs-physics alternation
    / per-tick gap (s113 class): attract-phase interp cycle costs are not
    exact (exact-cost table inert on attract PCs, s106). The missed brake
    seeds a +0x16 X-fraction (FF1A29) offset → Δ1 X @002F, transient @0208
    (absorbed by 02E0 clamp), re-emerges @0232 → walk misphase → early-exit.
  * X-CHAIN SEMANTICS (corrects s115): ctx base FF1A0E; X impulse input =
    (52,A4)=FF1A42; X fraction byte = FF1A29 (low byte of word 1A28); Y
    fraction = FF1A28; X add @27DC = (36)=FF1A32 += (impulse ASR8 + ADD.B
    carry); 1A34 = output accumulator (not the impulse).
  * 014AF0 (e5): TRUE function entry in coverage gap 010001→098000
    (is_interior_label misclassified it interior of func_010001). Trialed
    as [functions].extra seed: compiles (291 fn) and REMOVES the f3652
    duplicated-physics excursion (2752/39EC back to ×1/iter), BUT exposes
    its coroutine RESUME label 014CC2 (stored (72,A4)) as a true interior
    label; resume JSR declined UNSAFE no-op @934 stalls boot/title intro
    (244 never set). Seeding 014AF0 WITHOUT an in-function switch for
    014CC2 REGRESSES boot ⇒ REVERTED (e6 restores 244=34 @1804).
  * FLOOR: ENABLED by game-spec default (tier3_floor_default=1); only
    DECLINED misses log; handled ones run an interp capsule WITHOUT cycle
    accounting (a timing-desync source).
  * REGRESSION: US f100 insns 1193853 (u1) held; no engine edits; net
    game.toml change = comment only.
  * => Next s117: close the attract brake gap (exact costs on attract PCs
    or boot-safe uniform interp during attract); codegen in-function
    switch for coroutine-resume interior labels (014AF0+014CC2 together).
  * METHOD: e1–e6 + u1; web w–w4; per-iteration full X-chain diff; raw
    store-stream pass-count census; runtime-evidence TOMLs; seed trial +
    revert + rebuild + baseline/anchor re-verify.
- **Session 117 (2026-11-29): single-policy interp fallback (nominal model
  for untabled PCs) adopted, regression-free; REFUTES s116 PRM-undercharge
  seed; brake gap re-localized to a resume-vs-pad per-tick phase slip;
  lockstep/Z80 knob matrix exonerated. US anchor 1193853 + route held.**
  * ENGINE: interp_account_cycles now falls back to m68k_68000_nominal_cycles
    (the SAME clean-room model codegen stamps with) for PCs absent from the
    stamped table, replacing the legacy PRM port that keyed non-MOVE operand
    costs off dst_ea (decoder leaves it 0=Dn) and undercharged ~27% of insns.
    PRM port retained behind GENESIS_INTERP_EXACT_COSTS=off. m68k_timing.c
    added to the runner via native/CMakeLists.txt (s111 game_cycles precedent).
  * REGRESSION-FREE: US f100 insns 1193853 (u2) held; US replay-best route
    frame-identical alive (u3: attract 1820 / Start 2353 / level-init 2829 /
    flush 10409 / mode24 10439 / exit 12706+12737). EU iter0016–001A window
    byte-identical to s116e3.
  * REFUTATION: the nominal fallback did NOT close the iter0018 brake gap ⇒
    s116's "attract interp costs not exact (PRM undercharge)" is NOT the seed.
    The attract critical path (spins 000786/0007C2, title 005960, demo commit
    005AC0, physics 2752) is ALREADY in the stamped table (emitted); the
    untabled interp PCs are not on the brake critical path.
  * RE-LOCALIZATION: per-frame ledger from demo start — web accels +0x20/iter
    (0500→0600) then ONE −0x180 brake @2085 (iter0018 pass2); native runs the
    RIGHT-held accel+clamp (07A0→0620→0600) every iter, never brakes @0018.
    Disasm: 8BD8/8C04=ADDI #01A0 (RIGHT accel), 33EA/3410=SUB D0 (decel/clamp);
    brake = path with pad RIGHT RELEASED (both ADDIs skipped, −0180). Demo pad
    stream advances per V-int; web's iter0018 physics pass slips one V-int and
    reads the release entry, native's stays on the increment frame (hold).
    ⇒ resume-vs-pad per-tick phase slip (s113 class): static-nominal-vs-
    clown68000 dynamic-cost race at the V-int delivery point. Native's later
    brake @2351 aligns web's 2nd brake @2368 (boot offset) ⇒ only the early
    0018 release is skipped (one-tick slip, not a stream-index offset).
  * KNOB MATRIX exonerated: lockstep boot-only(2)/off(0)/Z80-sync-off (e3/e4/e5)
    all leave the 1/3-frame iteration bunching + missing 0018 brake unchanged.
  * => Next s118: clown68000-identical costs (re-stamp table from vendored
    clown68000 or runtime dynamic interp costs) to align the V-int delivery
    point; codegen alias/in-function dispatch for 014AF0+014CC2.
  * METHOD: e1–e5 + u2/u3; web w4 ledger; s70 disasm 33A0/8BC0/92E0; knob
    matrix; US route marker re-verify; submodule commit 8f2a3f1 (local).
- **Session 118 (2026-11-29): the 0286 cadence jitter IS the 014AF0 interp
  excursion (seeding steadies it to web's 2 frames/iter); but EVERY seeding
  variant stalls the boot-intro coroutine — receipt: resume 014CC2 declined
  UNSAFE @f934 (exit $0007CE main-loop wait != expected_ret $014B5C), i.e. a
  coroutine resume yields into the main loop and can never satisfy the framed
  capsule's A7-neutral return contract. Route-A premise refuted: web oracle =
  Genesis Plus GX wasm; no vendored clown68000 cycle model exists. EU baseline
  restored; inert GENESIS_DEMO_TIER preempt infrastructure kept. US anchor +
  route held.**
  * TRIALS (EU 2400f censuses e1–e5): e1 pair-seed 014AF0+014CC2 as hard
    boundaries ⇒ cadence d2=1167/d3=1/d1=0 (web-like steady 2; PROVES the
    1/3-frame bunching = the duplicated-physics excursion) BUT no demo commit
    (286 monotonic to 0x491; 02B4/02B6 never seeded; 206 X stores vs 1181).
    e2 pair + function_aliases=true ⇒ byte-identical behavior: 014CC2 is NOT
    alias-proven (resume edge indirect via (72,A4) RAM; CFG-disconnected from
    the host entry); the 2 proven aliases are 014B1A→014AF0 + one other.
    e3 selector census ⇒ 244/2BA/A65/5D4 never set after f1500 ⇒ the stall is
    the boot-intro coroutine, earlier than the demo commit. e4 single seed +
    GENESIS_DEMO_TIER phase-gate (capsule until the 0286 re-zero @005158,
    emitted after) ⇒ STILL stalls; [FLOOR][UNSAFE] miss $014CC2 @f934
    exit_pc=$0007CE expected_ret=$014B5C. Unseeded, the resume runs INSIDE the
    014AF0 interp capsule (interp-internal JSR never misses) ⇒ intro works.
    A declared-seed containment relaxation in build_entry_owners pass 2 was
    trialed and reverted (inert: the host CFG stops at the yield before
    014CC2, so containment fails too).
  * CONCLUSION: the excursion is load-bearing for the intro AND the source of
    the demo cadence jitter. Retiring it requires the resume suffix EMITTED
    inside the host with native fiber yields — declared coroutine-resume
    aliases (forced ownership + union host scan), not seed/capsule tricks.
  * ROUTE A REFUTED: web/js/core.js bridges the Genesis Plus GX WASM core
    (web/vendor/gpgx); clown68000 is retired from the native tree
    (THIRD-PARTY-LICENSES.md) and runner/external/clowncommon carries integer
    types only ⇒ "re-stamp from the vendored clown68000 model" has no source.
    Oracle cost-identity would mean adopting GPGX's GPL m68k timing model —
    a licensing + scope decision, deferred unless the slip survives s119.
  * ENGINE (kept, inert default): generated call_by_address gains a
    glue_dispatch_preempt(addr) hook (nested-core emit); runner implements it
    (GENESIS_DEMO_TIER knob; s_demo_committed set on the 0286==0 store @PC
    005158 in m68k_write16). EU game.toml restored to the 5-stub baseline.
    Submodule 7323a08 / nested 6c1a54f (local, never pushed); both diffs
    regenerated base→worktree.
  * REGRESSION-FREE: e5 == s117e1 exactly (commit 2024@005158, 1079 stores,
    cadence d1=24/d2=1027/d3=23, X-window 2041–2062 identical). US f100
    insns=1193853 chunk_yields=61778 v0288=81 v0286=11 (u1). US replay-best
    route frame-identical alive (u4: 1820/2353/2829/2859(1506=180)/10409/
    10439/12706(008832+00883C)/12737(00508E+0069CE)).
  * => Next s119: declared coroutine-resume aliases in build_entry_owners
    (cfg forced list; union host scan with alias roots so the suffix emits
    inside the host; skip the containment-proof loop for forced aliases) +
    EU seeds 014AF0+014CC2 + function_aliases; re-census brake/tail/early-exit
    and US route/anchors. GPGX cost-identity only if the slip survives.
  * METHOD: e1–e5 + u1/u2/u4; per-frame-final X ledger; 0286 cadence
    histograms; selector-flag ledger; floor_unsafe receipt; PNG-snapshot
    throughput diagnosis (-Every 1 = 1080p PNG/frame ⇒ use -Every 100000).
- **Session 119 (2026-11-29): declared coroutine-resume aliases implemented
  and trialed — the whole 014AF0 coroutine emits (0 true-miss, cadence steady
  2f/iter, excursion retired) BUT a silent guest-A7 desync kills it @f452:
  the emitted g_rte_pending skip-unwind lands one C level too high when the
  capture callee is entered across a tail-dispatch boundary. EU baseline
  restored (e4 == s117e1); US anchor + route held; engine feature kept inert.**
  * MECHANISM RE (disasm s119d1–d8): the yield helpers are stack-pop resume
    idioms — 0049B0 = MOVE.L (A7)+,(72,A4); RTS (saves the CALLER's return as
    the next resume PC, RTSes one level up); 0031E0/003A14 same into (4,A4);
    004970 = (76) countdown + tail JMP (72,A4); 0049AA = MOVE #FFFF,(76) then
    falls into 49B0. Hence resume dispatch lands on EVERY continuation after
    a pops-JSR (014B5C, 014CD8, …), not just the five phase heads 014AF0
    stores (014CC2/014D1E/014EDA/014FD0/015026). 84 resume PCs extracted
    mechanically (79 continuations + 5 heads; list kept in
    captures-us/s119-aliases.txt + s119-toml-snippet.txt). 0034E0 is an
    inline-arg callee that REWRITES the return slot (MOVE.L A1,(A7)) — not
    pops-return-proven; the normal JSR path's A7-aware pop handles it.
  * ENGINE (kept, inert without config): [game] resume_aliases flat
    [resume,host] pairs (game_config.c/h + game_config_is_resume_alias);
    build_entry_owners forces ownership after pass 2 and exempts forced pairs
    from the containment-proof loop; scan_resume_alias_roots unions the host
    CFG scan (discovery + emission) so each suffix emits inside the host with
    switch(_entry) cases + thin wrappers. EU trial config: 90 extra seeds,
    function_aliases=true, 84 pairs ⇒ 374 entries = 278 canonical + 96
    aliases (84 forced + 12 branch-proven).
  * TRIALS: e1 (2400f) — NO UNSAFE, 0 unique true-miss addrs (2391 hybrid
    calls all resolved), 5D4→0F @f90, 0286 cadence PERFECTLY steady (1172
    stores; tail f2388/2390/…/2398 = 2f/iter) ⇒ the interp excursion IS
    retired. BUT 244/2BA never set, no demo commit @005158, X-velocity dies
    @f452 ⇒ silent coroutine death, not a capsule stall. e3 slot census —
    (4,A4)=FF1A12 last store @f454 v=0, (72,A4)=FF1A56 @f452 v=1, (76,A4)=
    FF1A5A @f452: resume slots freeze with NON-code values ⇒ the guest stack
    is desynced (pops read data slots), while 0286 keeps ticking. e2
    --exec-coverage-out is INTERP-only (floor capsules) ⇒ empty for the
    coroutine; useless for emitted-code visibility.
  * ROOT CAUSE: native RTS never pops; the JSR wrapper's A7-aware normal pop
    consumes the return slot, and g_rte_pending skip+return models multi-slot
    skips/RTE. When 49B0 (proven capture ⇒ tail-transfer JSR site) is entered
    via 4970's tail JMP (A1) dispatch frame, recomp_drain_tailcalls'
    `if (g_rte_pending) break` leaves the pending to the host's JSR 4970
    wrapper, which skips the fallthrough to 014B5C — exactly the guest PC the
    capture-RTS landed on. The host's 014B5C JSR 31E0 continuation (which
    refreshes (4,A4)) never runs ⇒ driver re-dispatches a stale resume slot ⇒
    desync/death. Baseline masks this because the host runs INTERP (the
    capsule boundary resyncs A7/PC at the interp/emitted edge).
  * REGRESSION-FREE: e4 (baseline restored) == s117e1 exactly (commit
    2024@005158, 1079 stores, cadence d1=24/d2=1027/d3=23, X-window
    2012–2399 nx=285). u1 US f100 insns=1193853 chunk_yields=61778 v0288=81
    v0286=11. u4 US replay-best route frame-identical alive (1820/2353/2829/
    2859/10409/10439/12706/12737).
  * => Next s120: fix the emitted loose-stack unwind for capture-yields
    across tail-dispatch boundaries (drain-level re-dispatch of the popped
    return, or pending-level correction; preserve multi-slot-skip/RTE
    semantics), then re-apply the 84-pair EU config and re-census brake/tail
    vs web w4 + US route/anchors. GPGX cost-identity only if the slip survives.
  * METHOD: aligned disasm d1–d8; PS regex extraction of the resume set;
    resume-slot census (FF1A12/FF1A56/FF1A5A) as the desync discriminator;
    cadence histograms; s117e1 equivalence check.
- **Session 120 (2026-11-29): drain-level loose-return re-dispatch implemented
  (g_loose_return) — regression-free but the alias trial STILL dies @452; the
  strict-stack probe re-localizes the FIRST desync to f51, BEFORE the coroutine.**
  * ENGINE: added transient `g_loose_return` (1 = capturing RTS / stack-skip left
    the guest return on the stack at A7; 0 = RTE/RTR already popped). Set at the
    MN_RTS capture/skip paths + indirect-JSR _tail_k>=2; cleared at RTE/RTR, the
    capture-transfer JSR, the JSR skip-unwind and the TRAP RTE-consume.
    `recomp_drain_tailcalls` now, when g_rte_pending && g_loose_return, consumes
    one pending, pops A7 and re-dispatches the popped return (guest capture-RTS
    semantics) instead of `break`; RTE/RTR keep the legacy break-and-unwind.
    Declared in runner/include/genesis_runtime.h (dispatch.c doesn't include the
    per-prefix decls.h); defined in generated part00.
  * TRIAL e1 (84-pair config + fix): 374 entries (278+96), 0 UNSAFE, but resume
    slots FF1A12/FF1A56 STILL freeze with non-code 0/1 @f450–454; no commit,
    244/2BA/A65 never set ⇒ silent death unchanged. The drain fix did not help.
  * NEW ROOT (t1, GENESIS_STRICT_JSR_STACK=1): exit-3 at f51
    `JSR stack mismatch at $0050FC -> $0028BE: pre=FF01FC slot=FF01F8
    post=FF01F4` — the object-sweep PEA+RTS dispatcher (0028BE split into
    0028BE+0028C4) leaves A7 one slot LOW, ~400 frames BEFORE the coroutine.
    So the alias emission corrupts the sweep's stack accounting first; the s119
    root-cause (4970 tail boundary) was incomplete. Baseline masks it because
    014AF0 runs interp there.
  * REGRESSION-FREE (fix kept, inert for baseline): u1 US f100 insns=1193853
    chunk_yields=61778 v0288=81 v0286=11 (exact). e4 EU baseline 286-line hash
    == s117e1 (792524806; n286=1079 nX=1181). u4 US route markers identical
    (1820/2353/2829/10409/10439/12706). EU baseline (5 stubs) restored.
  * => Next s121: fix the object-sweep PEA+RTS loose-stack accounting under alias
    ownership (why does the 84-pair config change 0028BE/0028C4/0029D0 stack
    behavior at f51?), THEN re-apply the alias config and re-census brake/tail.
  * METHOD: GENESIS_STRICT_JSR_STACK=1 exit-3 receipt as the first-desync
    localizer; emitted-C inspection of func_0028BE (PEA + RECOMP_TAIL_NATIVE
    split); baseline equivalence hashes.
- **Session 121 (2026-11-29): split-carry PEA+RTS root cause FOUND + FIXED —
  the 84-pair alias trial is now strict-clean and the coroutine ALIVE (commit
  f2024 exact); emitted==interp timing byte-identical; the web phase slip
  survives ⇒ GPGX cost-model decision = s122.**
  * ROOT CAUSE: baseline func_0028BE holds PEA $29D0 + the popping RTS in ONE
    function (has_sp_adjust ⇒ the `_sp_popped == -4` computed-jump branch).
    Under the 84-pair config the union host scan promotes 0028C4 to an entry
    (boundary split), so the RTS-side tail has NO local SP adjust: the
    prologue never consumes the carried -4, the PEA branch (gated on
    has_sp_adjust) is not emitted, and the fallback only handles
    g_split_sp_popped >= 4 ⇒ RTS returns leaving the pushed 0029D0 on the
    stack (A7 = slot-4), the computed jump never runs, and the JSR wrapper
    silently discards the carry. s121a (baseline + GENESIS_STRICT_JSR_STACK=1,
    2400f, exit 0, no mismatch) proved the f51 trip alias-specific.
  * ENGINE FIX (nested code_generator.c MN_RTS): else-branch for
    !has_sp_adjust emits `if (g_split_sp_popped == -4) { pop A7;
    recomp_call_addr(popped target); return; }`. Inert for baseline (carry 0
    at real JSR boundaries); positive-carry splits keep the legacy >=4 path.
  * TRIAL e1 (84-pair + s120 drain + s121 fix, strict armed): exit 0 @2400f,
    0 UNSAFE, 0 true-miss. Coroutine ALIVE: commit @005158 = f2024 exact;
    244@1804, A65@1834, 2BA@2023, 05D4@62; resume slots FF1A12/FF1A56
    code-valued from f51. 0286+1A44 store sequence BYTE-IDENTICAL to baseline
    e4 (diff=0 over 2260 stores) ⇒ emitted coroutine timing == interp timing.
  * SLIP SURVIVES: no web brake 0600→0480 @iter0018 (~f2085) in e1 (velocity
    holds 0600 thru 2103, later accel/decel phases); e1==e4 ⇒ the residual
    demo-tail phase slip is NOT stack-related. Per plan, the GPGX GPL
    cost-identity decision is next (s122).
  * REGRESSION-FREE: e4' (baseline restored) == s120e4 diff=0 (2260 stores);
    u1 US f100 insns=1193853 chunk_yields=61778 v0288=81 v0286=11 exact; u4 US
    replay-best route all 8 markers identical (1820/2353/2829/2859/10409/
    10439/12706/12737). EU baseline (5 stubs) restored; engine fix kept.
  * METHOD: baseline-vs-alias strict A/B; emitted-C shape comparison
    (baseline part24 single func vs trial part12 split tail); store-sequence
    identity (frame:addr:value) instead of hashes; frame-bounded marker
    extraction for recurring values (1506=0x180 also written @1852 attract;
    0244=0x10 @00508E also @6063 death).
- **Session 122 (2026-11-29): cost-model DECISION (user) — keep the clean-room
  nominal model, web = PHASE-matched oracle; GPGX cost-identity REJECTED on
  licensing (m68k core NON-COMMERCIAL, not plain GPL); the 84-pair alias config
  ADOPTED as the EU default — s122e1 == s121e1 full store stream, strict-clean,
  commit f2024; US anchor + route held.**
  * DECISION: user chose "keep clean-room nominal". The residual EU attract
    brake 0600→0480 @iter0018 is CLOSED as a GPGX pad-sampling phase artifact
    (web samples the demo RIGHT-release one V-int late, s117), attract-only,
    proven NOT an emission bug (s121 e1==e4 byte-identical). Licensing fact
    checked in web/vendor/gpgx/LICENSE.txt: default license = NON-COMMERCIAL
    (no sale/commercial use; modified redistributions must include complete
    source); explicit exceptions only Nuked OPN2 (LGPL2.1) + TREMOR (BSD). The
    m68k core (cycle model) falls under the default ⇒ adopting it would make
    native a derivative and block future commercial/Steam distribution.
    Corrects the earlier "GPL" shorthand in s118–s121 entries.
  * ADOPTION: eu/game.toml [game] function_aliases=true + resume_aliases (84
    pairs); [functions] extra = 95 seeds (5 stubs + 014AF0 + 84 resumes + 5
    heads) ⇒ 374 entries = 278 canonical + 96 aliases (codegen receipt).
    Backup B (GENESIS_EU_ATTRACT_ASSIST boot accommodation) stays documented.
  * RECEIPTS: s122e1 (GENESIS_STRICT_JSR_STACK=1) exit 0 @2400f; FULL OBJ-TL
    store stream (all 9 watched addrs) == s121e1 diff=0 (5654 stores); commit
    @005158 = f2024 exact; 0 UNSAFE, 0 true-miss (6 MISS lines = 4 benign V-int
    interior-label notices + evidence notice + INTERP summary, identical to
    s121e1). u1 US f100 insns=1193853 chunk_yields=61778 v0288=81 v0286=11
    exact. u4 US replay-best route all 8 markers identical (1820/2353/2829/
    2859/10409/10439/12706/12737).
  * => Next: M3 sound/Z80 RE to retire assists (item 1 below).
  * METHOD: vendored-license read; user decision via question; full-stream
    store identity (all watched addrs, not just 0286+1A44); pc-gated +
    frame-lower-bounded marker extraction.
- **Session 123 (2026-11-29): BOOT_ASSIST RETIRED as default — the s26
  circular 68K↔Z80 startup handshake is resolved GUEST-DRIVEN by the mature
  scheduler; no-assist US/EU boot + US route frame-identical to assisted.**
  * FINDING: no-assist US cold boot is NOT stalled at sound-init (the s22–s31
    deadlock). With boot lockstep + FULL_SYNC + NO_BUS_HALT + the bus-ack
    window (s30/s31/s106/s110), the guest Z80 driver acks and the 68K service
    issues the $0FC2/$0FAD stimuli itself. Boot reaches the mode-4/8 main
    loop; attract commit 0244=34 @1820, A65=3 @1851 (guest's own 001440 copy),
    5D4=0F @106, 2BA=1 @2058; 0 true-miss, exit 0.
  * A/B: s123c (no-assist) vs s123d (assisted) US boot full-store-stream
    diff=336/6789 but ALL four state markers identical (1820/2058/1851/106);
    the diffs are a boot-phase offset in the free-running 0286/service
    counters only, not structural divergence.
  * EU: s123e no-assist commit @005158 = f2024 exact; 244@1804 / 2BA@2023 /
    A65@1834; full stream vs s122e1 diff=2/5654 (boot tick only).
  * ROUTE: s123f no-assist US replay-best exit 0; all 8 markers
    (1820/2353/2829/2859/10409/10439/12707/12737); sewers mode-24 alive.
  * ANCHOR re-baseline (no-assist): f100 insns=1194159 chunk_yields=61816
    v0288=81 v0286=11 (0288/0286 identical to assisted; +306 insns boot-phase).
  * RETIRE: s69 default BOOT_ASSIST OFF (-BootAssist opt-in bisect;
    -NoBootAssist kept inert); the 4 launcher bats drop GENESIS_BOOT_ASSIST=1;
    engine stimuli kept env-gated as a documented backup (glue.c /
    genesis_bus.c comments marked retired). Submodule local b8c2111 (never
    pushed); gitlink stays 9907e77f40. TITLE_ASSIST emulations (s59–s62) were
    already OFF by default since s68.
  * => Next: M3 audio fidelity + RAM map (items 1–2 below).
  * METHOD: --snd-dump-frame + z80_ram_dump + SND/MBOX/Z80-INSN rings;
    full-store-stream Compare-Object; pc-gated + frame-lower-bounded markers.
- **Session 124 (2026-11-29): M3 audio fidelity pipeline live; FM idle DC
  root-caused (ymfm ladder bias) and AC-coupled out; boot-aligned envelope
  cosim corr 0.948, SFX onsets frame-identical.**
  * PIPELINE: native [AUD-TL] f/n/rms/peak per video frame at the same
    pre-volume tap as the WAV (audio.c, env GENESIS_AUDIO_FRAME_TRACE; s69
    -AudioTrace + -Wav; turbo flush runs only while WAV active). Web:
    web/test/audio-trace.html subscribes BP.hooks.onAudio (44.1kHz stereo
    batches) + per-frame 0244 anchor; s124-web.ps1 decodes AUDIODUMP;
    s124-cmp.ps1 = normalized per-frame envelope cosim (per-side 90th-pct
    scale; different PSG/FM cores + mix scaling ⇒ compare structure/timing,
    not absolute gain), -BootAlign for absolute-frame alignment.
  * FINDING 1 (DC): native idled at L=R=+380 constant (WAV peek: LPF settling
    ramp 55→380); web idles at 0. Bisect --psg-vol-div 64 (s124b) unchanged ⇒
    FM side. Root cause: ymfm dac_discontinuity(0)=+4 per silent channel ×6 ⇒
    ~+380 after gain 195/256 + LPF (DC gain 1). Real console output is
    AC-coupled; FIX = one-pole ~15 Hz DC block after the FM LPF in
    ym2612_ymfm.cpp (state carried in save/rb/cosim-hash). PSG exonerated
    (clean-room SN76489 bipolar, idle 0).
  * FINDING 2 (alignment): commit-aligned cosim misleading — the Δ5
    boot-phase 0244 marker offset (native 1820 / web 1825) smears onsets
    (corr 0.485). Boot-aligned (absolute frames; boot lockstep) corr=0.948,
    meanAbsDiff=0.060, silenceMismatch=0; SFX onsets 2092/2107/2128 identical
    both sides. Web-only onset @1949 = native attack ramp 1-2f slower
    (event present, normalized amplitude matches) ⇒ attack-timing polish
    residual, not a missing event.
  * REGRESSION: f100 anchor insns=1194159 chunk_yields=61816 v0288=81
    v0286=11 exact (s124u1); EU commit @005158 f2024 exact, 0 true-miss
    (s124e); US replay-best route all 8 markers identical
    1820/2353/2829/2859/10409/10439/12707/12737 (s124f); s124a boot markers
    unchanged (attract 1820, 0 true-miss).
  * RUNS: s124a (US 4000f WAV+AUD-TL, pre/post fix), s124b (div-64 bisect),
    s124w (web US 4000f), s124u1/e/f. WAV 59,712,000 B = 4000×3732×4 exact.
  * => Next: spectral comparison + attack-timing polish; TITLE_ASSIST dead
    code deletion (items 1 below).
  * METHOD: WAV sample peek (DC vs square); psg-vol-div bisect; ymfm
    ymfm_opn.h dac_discontinuity read; boot-vs-commit alignment A/B.
- **Session 125 (2026-11-29): TITLE_ASSIST dead code DELETED; spectral cosim
  live (bandCorr 0.967–0.996, peaks ±2 Hz); attack residual localized to the
  FM core envelope curve — onset frame identical both sides.**
  * DELETION: glue.c TITLE-ASSIST block (s50–s62, ~180 lines: 284/A65/2BA/
    25A/5D4/5D6 holds, pad feed, pressed-edge force) removed;
    GENESIS_TITLE_ASSIST no longer parsed; s69 -TitleAssist removed
    (historical session scripts' knobs inert). BOOT_ASSIST (opt-in bisect)
    is now the only env-gated boot accommodation. md_pre kept (boot-timeline
    probe still uses it).
  * PIPELINE: web/test/audio-trace.html ?raw=lo-hi,lo-hi accumulates raw
    stereo Int16 batches of those frames and dumps RAWSPAN b64 windows;
    s125-web.ps1 decodes to raw-web-<lo>-<hi>.bin; s125-spec.ps1 mono-mixes
    and linear-resamples the native WAV to 44.1kHz, then headless Chrome
    FFT (32768, Hann) compares 1/3-octave band-energy dB vectors + spectral
    centroid + top peaks (no Node/Python on this machine).
  * FINDING 1 (spectral): title-music win 1500-1530 bandCorr 0.967; SFX
    attack win 1940-1990 0.996; SFX cluster 2090-2150 0.995. Peak freqs
    match within 1-2 Hz (110/39/71/149/118; 234/141/188/94; 175/106/141).
    Residual: native -6..-9 dB above 4 kHz (music centroid 169 vs 241 Hz) =
    native keeps the hardware FM output LPF (clownmdemu coeffs 9484/46568)
    while web GPGX emits unfiltered chip output ⇒ native is hardware-
    faithful, the oracle lacks the filter. KEEP the native filter.
  * FINDING 2 (attack): env GENESIS_FM_KEYON_TRACE ([FM-KO] reg-0x28 trace,
    frame = audio.c g_audio_wall_frame + 1, flush is post-step) shows
    key-on @1947; ramp table: BOTH sides first audible f=1948 (n=31/w=89)
    ⇒ onset timing identical. The s124 "1-2f slower attack" is the attack-
    curve SLOPE (web rms 500@1949 vs native 143; normalized 0.15 crossing
    1949 vs 1950/51) = ymfm vs GPGX OPN envelope-core difference, NOT
    pipeline latency. Accepted core-inherent residual; no engine change.
  * REGRESSION: f100 anchor insns=1194159 chunk_yields=61816 v0288=81
    v0286=11 exact (s125u1); EU commit @005158 f2024, 0 true-miss (s125e);
    US replay-best route all 8 markers identical
    1820/2353/2829/2859/10409/10439/12707/12737 (s125f); s125a attract
    1820 + 0 true-miss post-deletion.
  * RUNS: s125a (US 4000f WAV+AUD-TL+FM-KO), s125w (web 4000f + 3 RAWSPAN
    windows), s125spec (analysis.html + band/peak/ramp report), s125u1/e/f.
  * => Next: M3 RAM map (item 1 below); audio fidelity residuals documented
    (oracle FM-LPF gap + ymfm/GPGX attack curve), envelope+spectral cosim
    pipelines live for future M4 audio checks.
  * METHOD: RAWSPAN b64 windows; PS WAV mono resample + Chrome FFT band
    vectors; FM-KO stamp vs ramp first-rise frame; deletion verified by
    no-assist regression chain.
- **Session 126 (2026-11-29): M3 RAM map COMPLETE — player_object /
  level_modes / plc_pending pinned from gameplay-phase RAM diffs; config and
  object tables byte-identical to the web oracle.**
  * METHOD: replay-best + 10 drift-free DUMP_RAM snapshots
    (s126-route.input; frames 1821/2051/2830/6034/6834/10292/10673/11503/
    12640/12982); marker census exact (0258 0@2829/1@10409/2@12707) ⇒ script
    DUMP_RAM consumes no guest frames (corrects s82's drift note, which was
    about cmd-server/screenshot probes). Static disasm s126d1–d9;
    s126-map.ps1; oracle = existing web bins s78w2 (US field) / s99w1 (EU
    attract), no new web run.
  * player_object: logic chain head FF1A0E (= player, type 14); next =
    (0)&7FFF (active stride 0x58; bit15 = sub-layer scheduled); terminus
    FF220E; full ctx field map in RAM_MAP s126. Render slot ctx+0xC into
    FF0AAA stride 0xE (player = FFFF sentinel, own sprite uploader);
    hit-target table FF225A = WORDS of ctx offsets (+FF1A00 at 003756).
  * level_modes: 0244 → 006EFE[mode*2] = config index N → 09CBC4[N*4] =
    compressed cfg ROM ptr → 0013E8 → FF0A50. Cfg +08/+0A spawn X/Y, +12
    next-attract mode, +15 header flags, +44/+46 exit-return spawn, +48
    flush next-mode (008832; level-1 1024→24 sewers, sewers 0010→10
    level-1). Two decompress passes per load (load config at commit, field
    config ~6086).
  * plc_pending = FF0254 staged mode; commit tail 005076→0252 consumed,
    005088→0256 pre-mirror snapshot, 005096 re-mirror.
  * ORACLE: level-1 field config diffs=0 vs web-US; US cutscene config
    diffs=0 vs web-EU (region-shared); FF225A + FF0AAA render table diffs=0;
    player ctx diffs = 4 phase words only (frac / resume-lo / countdown /
    chunk counter).
  * PITFALL: PS `-shl` keeps the left operand type ([byte] -shl 8 = 0) —
    first analysis pass lost all high bytes; cast [int] before shifting.
  * RUNS: s126n, s126d1–d9. No engine change; gitlinks stay 9907e77f40.
  * => Next: M5 platforms (item 1 below). M3 closed.
- **Session 127 (2026-11-29): M5 kickoff — Linux/Steam Deck portability
  audit + recipe; WSL Ubuntu installed (activation pending user reboot);
  Windows regression exact.**
  * AUDIT: engine Linux-ready by design — POSIX fibers (fiber_compat
    ucontext path), POSIX sockets (cmd_server), SDL2+OpenGL video
    (APIENTRY defined by SDL_opengl.h on non-Windows); runner CMake has
    GNU/Clang -fcf-protection=none + -fstack-clash-protection checks,
    MSVC-only PGO default OFF, IPO graceful fallback; recompiler CMake
    MSVC flags guarded. NO engine edit needed.
  * OWNED FIXES: native/CMakeLists.txt SDL2 discovery split (WIN32 keeps
    vendored VC tree; else system SDL2 module-mode). native/build-linux.sh
    (deps check, submodule init, idempotent both-diff apply, separate
    build-linux/ Ninja tree; bash -n clean). .gitignore += build-linux/.
    README status refresh + Linux/Deck section.
  * ROM/CI CONSTRAINT: native/generated gitignored (ROM-derived) ⇒ remote
    CI can never build the playable binary without leaking the ROM; full
    Linux build must run where the ROM lives (WSL /mnt/s or the Deck).
  * WSL (user-approved): wsl --install -d Ubuntu --no-launch +
    --no-distribution repair enabled VirtualMachinePlatform+WSL (DISM);
    WSL_E_WSL_OPTIONAL_COMPONENT_REQUIRED until REBOOT — user-owned, not
    performed. Linux build + headless parity = first task post-reboot.
  * REGRESSION: US f100 no-assist anchor EXACT insns=1194159
    chunk_yields=61816 v0288=81 v0286=11 (s127w); EU commit 005158/0286
    clear @f2024 EXACT (s127e3); both exes relinked after CMake change.
  * RUNS: s127w/e/e2/e3. No engine change; gitlinks stay 9907e77f40.
  * => Next: post-reboot WSL Linux build + parity (item 1 below).
- **Session 128 (2026-11-29): M5 Linux build VERIFIED end-to-end (WSL2
  Ubuntu, gcc 15) — headless parity EXACT both regions; controller/save
  states audited + documented; Windows release packaging.**
  * WSL: user reboot completed component activation; the pre-reboot
    Ubuntu registration did not survive (WSL_E_DISTRO_NOT_FOUND) —
    re-registered Ubuntu (approved install scope), apt deps
    (gcc 15.2, SDL2 2.32.10, ninja, cmake, pkg-config).
  * ENGINE FIX (carried diff): m68k_interp.c includes game_cycles.h
    unconditionally — the s111 non-COSIM exact-cost path calls
    game_insn_cost but the include sat under #ifdef GENESIS_COSIM;
    gcc-15 errors on implicit decls (MSVC only warned). Declaration-only,
    regression-neutral: Windows relink + US f100 / EU f2024 EXACT
    (s128w/e).
  * OWNED FIXES: native/CMakeLists Linux SDL2 via pkg_check_modules
    IMPORTED_TARGET (find_package(SDL2) has no FindSDL2 module → CONFIG
    fallback picked the vendored Windows sdl2-config.cmake).
    build-linux.sh: submodule init only when checkout lacks submodule
    content (shared CRLF Windows checkout aborts `submodule update`);
    --ignore-whitespace on all patch checks/applies (CRLF worktree vs LF
    diffs); headless hint += SDL_RENDER_DRIVER=software (dummy video has
    no render driver — first Linux run parked at SDL_CreateRenderer).
  * LINUX PARITY: build-linux/ BoogermanRecomp_{us,eu} (gcc 15 + system
    SDL2, recompiler built from source, ROM-derived C regenerated in the
    Linux tree). Headless US f100 [CYC-STATS] EXACT insns=1194159
    chunk_yields=61816 v0288=81 v0286=11 (s128lw); EU 005158/0286 clear
    @f2024 EXACT (s128le). M5 Linux/Deck recipe proven where the ROM lives.
  * AUDIT controller/save states: engine stack complete and wired —
    input_map (12-button rebindable per player, settings.ini), gamepad
    (SDL controller plug-and-play OR keyboard), local_states (9 slots +
    rewind ring, F7/F8 browsers). Keys: Shift+F1..F9 save, hold F1..F9
    load, LB/RB pad quicksave/quickload, Back+R3/Back+RB browsers, Tab
    turbo, F11 fullscreen, Esc quit (RECOMP_LAUNCHER undefined here).
    No engine change needed; README Controls section added.
  * PACKAGING: native/package-release.ps1 → build/package/
    boogerman-pc-win64.zip (exes + SDL2.dll + Play bats + PLAY.txt;
    bsdtar forward-slash entries; exclusion-verified). LOCAL artifact
    only (ROM-derived compiled code) — never commit/publish.
  * RUNS: s128w/e (Windows regression), s128lw/le (Linux parity),
    s128lr (Linux full US route 13000f): all 8 crossing markers
    frame+value exact (1820/2353/2829/2859/10409/10439/12707/12737) —
    gameplay parity, not just boot. Submodule local commit for the
    prototype fix; gitlink stays 9907e77f40.
  * => Next: Deck on-device build (user hardware) + optional Linux route
    replay; M4/M6 polish (item 2).
- **Session 129 (2026-11-29): Deck PREBUILT path — WSL binaries' symbol
  floor verified below SteamOS; Deck-ready tarball packaged.**
  * QUESTION (user): test prebuilt on Steam Deck instead of building on
    device? YES: readelf -V floor GLIBC_2.34 / GLIBCXX_3.4 / CXXABI_1.3.9
    (at/below the 2.35 release floor); ldd deps (SDL2/X11/Wayland/Pulse/
    ...) all shipped by SteamOS; SDL2 ABI stable (newest used API
    SDL_GetTicks64 >= 2.0.18).
  * OWNED: native/package-release-linux.sh → build/package/
    boogerman-pc-linux64.tar.gz (exes + Play-US/EU.sh mirroring the bat
    env (US boot / EU full lockstep) + PLAY.txt with Deck Game-Mode /
    gamescope / exFAT-exec-bit notes; tar entries exclusion-verified).
    LOCAL artifact only (ROM-derived) — never commit/publish.
  * README Linux section: prebuilt Deck test instructions.
  * No engine/CMake change; gitlinks stay 9907e77f40.
  * => Next: user copies tarball + ROMs to Deck and reports; fallback =
    on-device build-linux.sh; then M4/M6 polish (item 2).
- **Session 130 (2026-11-29): releases hosted PRIVATE (user decision);
  bloodborne_pc precedent analyzed; interpreter build = public-safe path.**
  * USER QUESTION: publish releases via GitHub for per-device downloads?
    Precedent check (Supermedo/bloodborne_pc): their binaries are an
    engine that loads/patches the user's dump at RUNTIME (launcher
    "Check the game files", per-dump-version patches) ⇒ they publish
    their own code; our static-recomp exes BAKE the translated game code
    ⇒ a public release would redistribute Interplay-derived code. Not
    the same case.
  * DECISION (user): private releases repo. demerest/boogerman-pc-releases
    (PRIVATE verified) v0.1.0 = s129 builds: boogerman-pc-win64.zip
    (2.45 MB) + boogerman-pc-linux64.tar.gz (2.0 MB); no ROMs; gh
    release create/view verified. Move later = re-upload assets or flip
    visibility (public exposure irreversible once done).
  * FOLLOW-UP (user): move to "their model"? YES in principle: an
    engine-only build running the clean-room Tier-3 interpreter over the
    ROM at runtime (no generated C / cost table linked; nominal timing)
    contains no game code ⇒ public-safe. Effort: build variant ~1
    session; bulk = re-validate fidelity (anchors were hybrid-measured)
    + close interp coverage gaps across all game paths (force-interp
    history s113/s114) ≈ several sessions; perf plausible (web oracle
    runs a C interp at full speed). Deferred; private hosting solves
    convenience now.
  * README Releases section; no engine change; gitlinks stay 9907e77f40.
  * => Next: user Deck test of tarball; optional interpreter-build public
    path; M4/M6 polish (item 2).
- **Session 131 (2026-11-29): GUI launcher PLANNED alongside engine-only
  build (user directive) — public-safe playable package.**
  * USER: include a GUI launcher in the roadmap next to the engine-only
    build, to help with own-ROM inclusion, controller mapping, settings.
  * AUDIT: runner already has a cross-platform SDL runtime settings UI
    (recomp_runtime_ui; video/audio/states items; gamepad-navigable) but
    it is RECOMP_LAUNCHER-gated and our build defines it 0 (Esc quits).
    input_map/app_config provide the full rebindable per-player model +
    settings.ini persistence; gamepad overlay masks exist for modal nav.
    Upstream launcher module recomp-ui is NOT vendored (engine
    .gitmodules lacks it; tests reference a sibling checkout;
    app_config.c includes recomp_launcher.h under RECOMP_LAUNCHER) —
    audit license/fit before adopting; preferred path = extend the
    in-engine runtime UI (works on Deck/gamescope, no OS dialogs).
  * PLAN (Next item 2): (a) engine-only interpreter build per s130 (no
    generated C / cost table; nominal timing; ROM at runtime); (b)
    launcher pages: ROM inclusion (scan/validate owned dumps next to the
    exe — region header + known SHA-1/checksums, US/EU select, guided
    placement; never redistribute), controller mapping (per-player
    keyboard/pad capture over input_map, deadzone, 3/6-button), settings
    (existing runtime UI items + rewind depth/interval); decouple the
    RECOMP_LAUNCHER guards or shim recomp_launcher.h so the UI compiles
    without upstream recomp-ui.
  * EFFORT: engine-only ≈ several sessions (s130); launcher ≈ 2-3
    sessions (binding capture + ROM page + persistence + Deck nav);
    combined ⇒ public-safe release matching the bloodborne_pc model
    (engine + launcher public; user's ROM stays local).
  * No code change this session; gitlinks stay 9907e77f40.
  * => Next: item 2 public-safe package; user Deck test (item 1).
- **Session 132 (2026-11-29): USER Deck test — US perfect; EU black-screen
  root-caused to s51 V-int stub seeds 8 bytes early; corrected (EU now
  renders attract). US/EU anchors + full US route re-verified Win+Linux.**
  * USER Deck report (logs build/Release/logs/steamdeck): US plays
    perfectly; EU opens BLACK with audio + periodic interruptions, and the
    same on PC via BoogermanRecomp-EU.bat. So EU interactive was broken
    while headless RAM markers still matched (markers never exercised VDP).
  * DIAGNOSIS: VDP event ring (cmd vdp_events) showed EU issued ZERO
    68K->VDP DMA / CRAM writes (CRAM all zero, reg1 DMA-off) while US
    re-DMA'd palette (code 35 src FF23A2) + sprites every vblank. EU
    work-RAM matched web except the V-int register-save frame ⇒ the
    per-vblank service never ran. interior_label_misses.toml: 004E3E/40/
    52/64 were dispatch targets INSIDE func_004DF0 ⇒ silent no-op.
  * ROOT CAUSE: profiles/eu/game.toml s51 extra seeds were 0x4E36/38/4A/
    5C/66 — exactly 8 bytes BEFORE the real long-pointer-table entries
    (ROM $4E22 + mode*4 = 4E3E/40/52/64/6E/6022/6054). Wrong seeds left the
    real stubs as interior labels of the handler ⇒ per-vblank palette/
    sprite DMA upload chain (4E40→4B4C/1606→4E74/80→4FD8) never ran ⇒ black.
  * FIX: corrected EU extra seeds to the real entries (+6022/6054); regen
    EU C (383 fns, stubs + BSR closure emitted natively). EU now renders the
    attract scene (palette/sprites/platforms); f2024 commit marker exact.
    Added s132 INSN_TL watch PCs (region-check 33A..6C8 + art-load BDE/1816/
    1FE8/203C) to reverse_debug.c (env-gated, inert default) for bisect.
  * RESIDUAL (next): EU background-plane art (boot-intro decompress
    001FE8/00203C via main-loop 000782→000AD2→0017DA) still not uploaded ⇒
    background black vs web's lit pipes; a second, deeper art-load gap.
    Also re-check EU audio interruptions after the service fix.
  * REGRESSION: US f100 census EXACT (1194159/61816/81/11) Win+Linux; full
    US route 8 markers EXACT (1820/2353/2829/2859/10409/10439/12707/12737);
    EU f2024 @005158 EXACT Win+Linux. web ram-dump/ram-shot harness gained
    ?stop=<hex 0288> phase-match + correct LE-word reads (ramRead16 does
    NOT swap; prior s132 diffs were endianness-confounded, now corrected).
  * Carried diff regenerated (reverse_debug.c); submodule local 972b211
    (never pushed); gitlink stays 9907e77f40. Releases repackage pending.
  * => Next: EU background art-load + audio re-check; then item 2 package.
- **Session 133 (2026-11-29): USER re-test — EU visual/playability VERIFIED
  (PC + Deck: Level 1 → sewers → Level 1 → Level 2); EU audio interruptions
  root-caused to a fixed-NTSC audio drain under PAL and FIXED (region-aware
  wall-frame drain). Anchors + full route re-verified Win + Linux.**
  * USER: EU now looks/plays correct on PC and Deck; audio still interrupted
    periodically in both. So the s132 seed fix closed the video gap; the
    remaining EU defect is audio delivery, not guest logic.
  * DIAGNOSIS: headless AUD-TL showed EU psg_count=3732/frame — the NTSC
    count — while the pacer runs PAL 49.7015 Hz. sim_step.c drained a FIXED
    `GENESIS_SIM_WALL_FRAME_MASTER_CYCLES 895780` (one NTSC wall frame) every
    tick regardless of region ⇒ ~16.7 ms of chip audio per ~20.1 ms PAL wall
    frame (~17% production deficit). The DRC bridge servo is clamped to
    ±0.5% (recomp_audio_drc.h max_correction) so it cannot absorb 17%; the
    ring starves and stretch-concealment loops recent audio = the heard
    periodic stutter. Realtime depth-ring probe (new tools/s133-delivery.ps1,
    cmd audio_delivery_dump): EU fill_ms median 17 (target 50), 305/908
    flushes < 12 ms emergency floor; US control median 139, 1 low (startup).
    Concealment increments stretch_events, NOT underrun_events — why the
    [AUDIO-DELIVERY] UNDERRUN ring stayed empty and misled first pass.
  * FIX (carried diff): genesis_clocks.h += GENESIS_PAL_REFRESH_HZ 49.7015;
    sim_step.c drain = g_genesis_pal ? master/49.7015 (~1080313 cyc ⇒ 4501
    PSG samples/frame) : 895780 (US unchanged). Chips-only change: no 68K /
    RAM / dispatch effect ⇒ parity anchors regression-neutral by construction.
  * VERIFY: EU psg_count 4501/frame (Win + Linux); realtime EU depth-ring
    median 131 ms, 1 low flush (startup) = same healthy profile as US ⇒
    starvation/concealment gone. US f100 census EXACT 1194159/61816/81/11
    (Win s133w + Linux s133lw); EU f2024 @005158 EXACT (Win s133e3 + Linux
    s133le); full US route 8 markers EXACT (Win s133r + Linux s133lr:
    1820/2353/2829/2859/10409/10439/12707/12737).
  * RESIDUAL: EU chip clock domain still NTSC-master (pitch ~1% high vs real
    PAL) and the s125 FM attack-curve residual (US-measured) remain; neither
    causes interruptions. EU attract background-plane art (s132 1b) still
    black, but USER confirms gameplay visuals correct ⇒ attract-only cosmetic.
    EU envelope cosim vs web-EU (s124 pipeline is US-anchor-only) optional.
  * TOOLING: tools/s133-wait.input (realtime wait/exit), s133-delivery.ps1
    (realtime depth-ring probe; real SDL audio, NOT dummy — dummy audio has
    no callback so concealment never runs).
  * Carried diff regenerated; submodule local 5eb9ffa (never pushed);
    gitlink stays 9907e77f40. Repackage v0.1.2 for Deck audio re-test.
  * => Next: item 1b attract background art (cosmetic); item 2 package.
- **Session 134 (2026-11-29): USER confirms EU audio fix (v0.1.2, PC + Deck)
  — item 1 CLOSED. Item 1b attract "black background" RESOLVED AS MEASUREMENT
  ARTIFACT: the art chain DOES run (tier-3 capsule owns the EU main loop from
  f62); phase-matched shots show the same art. Residuals = fade band +
  attract-selector phase + 0288 title-idle freeze. Anchors + full US route
  re-verified EXACT Win + Linux.**
  * USER: "Tested and confirming EU audio issue gone." ⇒ s133 region-aware
    drain validated end-to-end. No behavior change this session ⇒ v0.1.2
    remains the current release (no repackage).
  * TRACE TRUTH: s132 INSN_TL/CALLT watches showed the art chain (000AD2 →
    0017DA → 001816 → 001FE8 → 00203C) never executing, while OBJ-TL showed
    real-PC writes (001810/000AD4/00079E). Root: from f62 the EU main loop
    runs INSIDE the tier-3 framed interp capsule — the boot coroutine yield
    (31E0) skip-return re-dispatches the popped return 00077A, an interior
    label of func_0006DA; genesis_log_dispatch_miss runs the floor capsule
    there and the capsule never returns (the main loop is infinite). The
    capsule loop updates g_cpu.PC per instruction but calls NEITHER watch
    hook ⇒ CALLT/INSNT blind, OBJ-TL real. Thereafter ~1 hybrid call/frame
    to the same interior PC = silent no-op (1 raw miss total, 0 true-miss).
    Absence of CALLT/INSNT at a PC does NOT prove non-execution. Extended
    s_watch + INSNT with the s134 transition/art PCs (env-gated, inert
    default) to get backend-agnostic execution truth.
  * ART PRESENT: late-attract native shot (f2599) shows the same pipes /
    platforms / HUD as web; 40x28 luminance-block diff = constant column
    offsets = camera phase (the s122 accepted attract residual), NOT missing
    art. The art-load chain executes every frame via the capsule.
  * PHASE ARTIFACT: the s132 "background black" observation was frame/phase
    mismatch. Phase-matched title shots (native WAIT_RAM16_GE 0288 vs web
    ?stop) show identical screen content; the background differs by one
    luminance band = fade phase. AND 0288 is NOT a valid cross-title phase
    axis: native 0288 stalls above ~0x700 at title idle because glue.c's
    V-int register-save emulation restores a stack-relative 256-byte window
    (STK-256..STK-1) which covers FF0288 with the shallow title-idle stack,
    rolling back the 4E14 bump each V-int; web's true movem range excludes
    it. WAIT_RAM16 is equality (missed values); probes use WAIT_RAM16_GE.
  * DECISION: no code fix — residuals are the cosmetic timing class (s122
    user decision: keep clean-room nominal; web = phase-matched oracle).
    Exact V-int movem-range modeling = future fidelity item only if it ever
    affects gameplay (it does not: user-verified PC + Deck).
  * REGRESSION: US f100 census EXACT 1194159/61816/81/11 (Win s134w + Linux
    s134lw); EU f2024 @005158 EXACT (Win s134e3 + Linux s134le); full US
    route 8 markers EXACT (Win s134r + Linux s134lr: 1820/2353/2829/2859/
    10409/10439/12707/12737). Linux parity runs need capture-mode flags for
    turbo (realtime + OBJ-TL on the /mnt/s 9P mount ≈ 13 fps), a bounded
    GENESIS_OBJ_TL_ADDRS list (full-range tap exhausts the 600k line cap in
    boot), and logs on /tmp.
  * TOOLING: tools/s134-eu.input, s134-phase.input, s134-fade.input,
    s134-viddiff.ps1 (native 320x224 PNG vs web ram-shot VID luminance diff,
    same 40x28 blocks/thresholds as the harness).
  * Carried diff regenerated (reverse_debug.c s134 watch block); submodule
    local 4682c25 (never pushed); gitlink stays 9907e77f40.
  * => Next: item 2 public-safe package (engine-only + GUI launcher).
- **Session 135 (2026-11-29): item 2 first step — PUBLIC-SAFE ENGINE-ONLY
  INTERPRETER BUILD (BoogermanEngine) implemented + VERIFIED Win + Linux:
  full US route 8 markers EXACT, EU f2024 anchor EXACT, 60 fps paced.**
  * DESIGN: no generated C and no ROM at configure/build time. New target
    BoogermanEngine = shared runner + engine/boogerman_engine_adapter.c,
    which supplies the profile link surface: g_game_spec (CRC 0 = accept
    US+EU dumps; US sound seed conditional on !g_genesis_pal), g_game_layout
    (M3 addresses, US/EU identical), empty g_game_insn_costs (nominal
    clean-room timing), call_by_address/recomp_call_addr interpreter stubs,
    and the 7 dispatch-TU link symbols (table size/addr, hook site,
    g_split_sp_popped, tail-frame get/set/walk). GENESIS_ENGINE_ONLY compile
    gate in glue.c genesis_force_interp() makes the Tier-3 interpreter the
    only backend; runtime ROM load + cart-header region detection already
    existed in the runner. Binary 600 KB Linux vs 2 MB profiles (no ROM-
    derived code) — public-safe by construction.
  * ENGINE EDITS (carried diff): force-interp handler bodies now report
    HALT loudly (interp_handler_run; previously a declined handler stalled
    the 0516 phase protocol silently); env-gated GENESIS_DBG_PC /
    GENESIS_DBG_YIELD probes (inert default).
  * VERIFIED: US title render; EU [OBJ-TL] f=2024 pc=005158 EXACT (Win
    s135e + Linux); full US route 13001f, 8 markers EXACT at identical
    frames (Win s135r + Linux s135lr); profile regressions EXACT post-edit
    (US f100 1194159/61816/81/11, EU f2024). Engine US f100 census:
    v0288=81 v0286=11 chunk_yields=61816 EXACT, insns=1194153 (−6 vs hybrid:
    nominal interp spin accounting; state-exact). PERF: --measure-runtime
    600 → 60.007 fps paced, cpu_fps 548.6 (≈11% of frame budget) — full-speed
    PC playability with large headroom.
  * DEBUG STORY (pitfalls): (1) capture-mode runs EXIT at capture_to+1 and
    --exit-at-frame is inert outside capture mode — an early --capture-to
    truncated the route before markers 5-8 and a paced regression run ate
    the 600 s tool cap. (2) The post-mode-3 "stall" was the INTRO CUTSCENE
    (legitimate content, sparse tapped-RAM writes) — sparse OBJ-TL ≠ stall;
    check the screen. Exec-coverage-out diff between two frames isolated
    the post-commit PC set; DBG_PC/DBG_YIELD probes + coverage proved the
    load/cutscene code runs and the fiber parks normally.
  * Linux: build-linux.sh builds BoogermanEngine; parity via capture turbo,
    /tmp logs, bounded OBJ-TL lists (s134 rules).
  * Carried diff regenerated; submodule local 8655c48 (never pushed);
    gitlink stays 9907e77f40. No release repackage (profiles unchanged;
    engine binary not yet packaged — launcher + packaging remain).
  * => Next: item 2 remainder = GUI launcher + public packaging.
- **Session 136 (2026-11-29): item 2 GUI launcher DONE — clean-room SDL2
  launcher UI in the engine-only build, VERIFIED Win + Linux; engine now
  boots double-click with NO env setup.**
  * DESIGN: upstream recomp-ui is ABSENT from the submodule checkout, so the
    launcher is our own code: engine/boogerman_launcher.c (+ .h), rendered
    with the runner's shared software bitmap font (overlay_draw) into an
    ARGB framebuffer uploaded as a streaming texture. Menu (Play / Choose
    ROM / Controls / Settings / Quit); ROM browser (dirs + .gen/.bin/.md/
    .smd) with validation (SEGA header @0x100, size == spec 3MB, region
    @0x1F0 PAL set {E,F,B,H}; interleaved .smd refused with a convert
    message); Controls P1 (device none/keyboard/gamepad/both, 3/6-button,
    12-button rebind by pressing the new key OR pad button/axis, reset
    defaults); Settings (window scale, fullscreen, integer scale, linear
    filter, volume, audio rate, skip-launcher, rewind). Persistence rides
    the runner's own app_config_save (settings.ini incl. [input.pN]) and
    rom_cfg_write on PLAY; skip_launcher + rom-Boogerman.cfg boot straight
    in next time. Keyboard AND SDL_GameController navigation (dpad/left
    stick edges, A select, B back, Start play), hotplug handled.
  * INTEGRATION: main.c gate `#elif defined(GENESIS_BOOGERMAN_LAUNCHER)`
    after the RECOMP_LAUNCHER branch, same positional-ROM/automation guards
    as upstream; CMake BoogermanEngine += launcher source + define.
  * NO-ENV BOOT DEFAULTS (GENESIS_ENGINE_ONLY compile gate, carried diff):
    Z80 FULL_SYNC=1, NO_BUS_HALT=1, watchdog 400M insn / 100M bus unless env
    present (=0 bisects). The public double-click build resolves the boot
    sound handshake guest-driven without the bat env; profiles untouched.
  * VERIFIED Win + Linux: headless UI autotest (env GENESIS_LAUNCHER_EVENTS /
    _SHOT / _TEST_ROM / _START_DIR, inert default) — browser navigate +
    select US dump (region/size/SEGA info line), rebind key.A=28 +
    pad.B=button:0 and settings scale=4/fullscreen=1/freq=32000/skip=1 all
    persisted to settings.ini; launcher Start -> US boot (title renders
    f1200); EU launcher Start -> PAL + [OBJ-TL] f=2024 pc=005158 EXACT;
    skip-launcher cached boot; engine f100 census 1194153/61816/81/11 EXACT
    with NO runtime env; full US route 13001f, 8 markers EXACT at identical
    frames with NO env on BOTH platforms; profile regressions EXACT post-
    edit (US f100 1194159/61816/81/11, EU f2024).
  * PITFALLS: (1) capture-mode / --measure-runtime / --benchmark all set
    no_launcher + max_frames => the launcher gate is skipped; dev/CI runs
    must pass the ROM positionally (a picker dialog appearing headless is
    this gate, not a launcher bug). (2) png_write_argb's last arg is stride
    in PIXELS (its header comment says bytes — stale). (3) path_parent with
    out==path is overlapping snprintf = UB; glibc corrupts it to empty
    (MSVC tolerated) — fixed with a tmp buffer. (4) WSL /tmp is tmpfs: a VM
    restart between calls wipes logs — keep test logs under the repo.
    (5) route captures default --capture-every 1 => 13000 full-res PNGs
    (minutes over drvfs); use sparse --capture-every. (6) UI autotest event
    sequences depend on the browser start dir (remembered ROM changes it)
    — GENESIS_LAUNCHER_START_DIR makes them deterministic.
  * TOOLING: tools/s136-linux-test.sh / s136-linux-debug.sh (headless suite).
  * Carried diff regenerated; submodule local 0869fe9 (never pushed);
    gitlink stays 9907e77f40. No release repackage yet.
  * => Next: item 2 remainder = public packaging (ROM-less configure,
    package scripts, fresh-clone build proof, public release).
- **Session 137 (2026-11-29): item 2 public packaging DONE — public-safe
  package built + verified; a fresh PUBLIC clone builds and plays without
  any ROM at build time. Publish decision pending (assets stay local).**
  * CMake: BOOGERMAN_BUILD_PROFILES option, auto-default ON only when both
    owned dumps exist at the repo root, else OFF; the profiles foreach is
    guarded, BoogermanEngine stays unconditional. build-linux.sh: missing
    dumps = informational (engine-only public build), not an error.
  * PACKAGE SCRIPTS: package-public.ps1 → build/package-public/
    boogerman-engine-win64.zip (BoogermanEngine.exe + SDL2.dll + PLAY.txt);
    package-public-linux.sh → boogerman-engine-linux64.tar.gz
    (BoogermanEngine + PLAY.txt). bsdtar forward-slash entries; forbidden-
    artifact gate (.gen/.bin/.wav/captures/.input/Recomp_). PLAY.txt from
    engine/PLAY-public.txt: own-ROM browser flow, skip-launcher, rebind,
    settings, Deck gamescope, PolyForm Noncommercial note.
  * VERIFIED: fresh clone of git@github.com:demerest/boogerman-pc @81e6c35
    + submodule update --init --recursive (gitlinks 9907e77f40 / 6f705f2)
    + carried diffs apply clean (fresh clone is LF); configure lists ONLY
    BoogermanEngine (no dumps present); Win MSVC + WSL gcc builds succeed;
    clone-built engine f100 census 1194153/61816/81/11 EXACT on BOTH
    platforms with the owned ROM loaded at runtime from OUTSIDE the clone
    (the public play model). Extracted zip exe and tarball binary: same
    census EXACT. Package entries contain no ROM-derived artifacts.
  * PUBLISHED (user decision, this session): public release v0.2.0 on
    demerest/boogerman-pc — github.com/demerest/boogerman-pc/releases/tag/
    v0.2.0 — assets boogerman-engine-win64.zip (1,079,522 B) +
    boogerman-engine-linux64.tar.gz (310,522 B), verified uploaded.
    Private v0.1.2 remains current for the ROM-derived hybrid profiles.
  * => Next: item 3 M4/M6 polish.

- **Session 138 (2026-11-30): ROADMAP restructure (Milestones / Sessions /
  Next Work) + M6 stage-1 widescreen — off byte-identical, on guest-exact.**
  * ROADMAP: three sections; checkmarks to actual state (M0–M5 ✓, M6 in
    progress, M7 new); sessions s3–s137 lifted verbatim from under the M2
    bullet; Next Work refreshed. M7 = launcher extensions per user request
    (2026-11-30): Saves Management, Cheats, Level Select, Local/Online Co-op
    Mod (feasibility notes in Next Work item 3).
  * M6 stage 1 (host-side, present-time only): the upstream widescreen gate
    wired to Boogerman — [widescreen] capable / max_extra_cells=8 /
    eligible_modes=[0x10,0x24] in both profiles; engine adapter g_game_layout
    refreshed to the M3 map (game_mode=FF0245 = LOW byte of the FF0244 mode
    word; player_object FF1A0E; plc_pending FF0254; level_modes 10/24).
    Launcher Settings gains WIDESCREEN 16:9 (persists via app_config_save;
    settings.ini arms the gate even without the env). Headless:
    GENESIS_WIDESCREEN=1.
  * Gate semantics: extra 64px/side ONLY in eligible gameplay modes; fixed
    448px 16:9 canvas, other screens pillarbox the authentic view; no RAM
    poke / no [[widescreen_site]] ⇒ guest code unmodified. Stage-1 limits:
    actors cull at the authentic 320 edge, HUD keeps guest positions, BG
    planes wrap-sample the margins (the in-VRAM plane window covers them
    in-level).
  * VERIFIED Win: engine f100 census OFF and ON 1194153/61816/81/11 EXACT;
    EU f2024 pc=005158 OFF/ON EXACT; hybrid US 1194159/61816/81/11 + hybrid
    EU f2024 EXACT (bat env: US lockstep=boot, EU lockstep=1); full
    13001-frame US route OFF and ON all 8 markers EXACT + DONE 13001;
    **f13000 framebuffer SHA-256 BYTE-IDENTICAL pre-s138 v0.2.0 engine vs
    s138 engine (OFF)**; launcher UI autotest persists scale 4 / fullscreen
    1 / widescreen 1 / freq 32000 / skip 1. Visual: field + sewers margins
    show coherent adjacent BG; lab cutscene pillarboxed. Linux (WSL gcc):
    same matrix EXACT — UI persistence, census off/on, EU f2024 off/on,
    full route off/on 8 markers + DONE 13001.
  * PITFALLS: a UI test leaving widescreen=1 in settings.ini silently arms
    later "OFF" parity runs (rm settings.ini between); PS 5.1 EAP=Stop
    aborts on native stderr; ROM-select RESETS the menu cursor to 0; audio
    default 48000 (two lefts → 32000); capture PNGs named by capture INDEX;
    hybrid EU needs LOCKSTEP=1; CYC-STATS v0286 wraps to the next log line.
  * Tooling: tools/s138-win-test{,-b,-c,-d,-e}.ps1 + s138-linux-test.sh.
    No submodule edits (the gate is upstream present-time API); gitlinks
    stay 9907e77f40 / 6f705f2.
  * => Next: M6 stage 2 (injection sites / presentation adapter / HD
    redraws), then M7.
- **Session 139 (2026-11-30): M6 stage 2a — guest-side actor draw-cull
  widening via [[widescreen_site]] (hybrid) + interpreter instruction-hook
  equivalent (engine); off byte-identical, on route-exact, Win+Linux.**
  * RE: the render-slot cull is func_002A2A (per-slot call from the 002A0E
    loop over FF0AAA). Camera window words FF0222/FF0224 (X) and
    FF0226/FF0228 (Y) come from func_003008: camL = max(camX-16, 0),
    camR = camX-16+352 (FF0698 = scroll camX); four size-class paths
    dispatch on FF022A. Left cull = bmi after (x±w)-camL; right cull =
    bpl after (x∓w)-camR. D0 is RELOADED after every test, so
    pre-mutating D0 at the sub.w site never leaks ⇒ all eight sites are
    plain addreg/subreg (existing vocabulary, no cull_left needed):
    left addreg @002A80/002ADC/002B22/002B3C, right subreg
    @002A96/002AF2/002B0C/002B52 — identical PCs in US and EU.
  * Engine-only build: the identical transform at runtime through the
    existing per-PC interpreter hook (g_game_spec.instruction_hook +
    game_instruction_hook_site in boogerman_engine_adapter.c),
    margin-gated, word-sized with the upper word preserved exactly like
    the emitted C. Zero submodule edits; gitlinks stay
    9907e77f40 / 6f705f2.
  * VERIFIED Win: engine f100 census OFF/ON 1194153/61816/81/11 EXACT;
    hybrid US OFF/ON 1194159/61816/81/11 EXACT; EU f2024 pc=005158
    OFF/ON EXACT (engine + hybrid, bat env); engine OFF route 8 markers
    + DONE 13001 and f13000 SHA-256 BYTE-IDENTICAL to the s138 baseline
    (85BE2764…); engine ON and hybrid US ON routes 8 markers EXACT +
    DONE 13001. Visual: f10400 right-margin walker + carrot and f13000
    eyeball enemy now drawn (absent pre-s139), no sprite wrap artifacts;
    extreme-edge BG wrap remains (stage-2 residual). Linux (WSL gcc):
    same matrix EXACT; OFF route hash equals the Win baseline
    (cross-platform byte-identical).
  * Tooling: tools/s139-win-test.ps1, s139-win-test-r.ps1,
    s139-linux-test.sh.
  * => Next: M6 stage 2b (BG tile-load / camera left-bound widening,
    high-refresh presentation adapter, HD redraws), then M7.
- **Session 140 (2026-11-30): M6 stage 2b (camera-bound half) — scroll-camera
  clamp widening via addimm/subreg + new submem core kind; off byte-identical,
  on route-exact, Win+Linux. BG tile-load RE'd; implementation deferred.**
  * RE: the scroll camera FF0698 is clamped to [0, FF06BC] by func_0017A0
    (left: clamp-branch move.w (camX).l,D1 @0017BE) / func_00175E (right:
    sub.w (camX),D1 @001788 after D1=Max load @001782); initial seed clamp
    005472-005488 US (moveq #0 @005478, write @005488) / 005480/005490 EU.
    The 64px/side margins revealed wrap-sampled plane cells at level edges;
    stopping the camera margin px inside each bound keeps the 448px window
    on real level data (Sonic-2 recipe, WIDESCREEN_ISSUES.md). Sites widen
    clamp VALUES only — camera RAM never written, logic sees authentic
    bounds.
  * Sites (both profiles): addimm reg0 @005478 US / 005480 EU; subreg reg1
    @001788; NEW core kind submem @0017BE (addmem with subtraction; core
    also gains abs.L source support — FFxxxx work-RAM operands assemble as
    abs.L, upstream addmem only had abs.W). Carried in
    m68k-recomp-core-pea-rts.diff (regenerated vs public core base 6f705f2,
    includes pea-rts) + segagenesisrecomp.diff (vs 9907e77f40, includes the
    game_config submem parser). Gitlinks stay 9907e77f40 / 6f705f2.
  * Engine-only equivalents in boogerman_engine_adapter.c: subreg
    pre-mutation @001788; initial-write floor @005488/005490; the dest-only
    left-clamp move emulated in-hook (value + N/Z flags + 16-cycle/census
    charge + PC+=6) because the interpreter's hook-return-1 path is an
    IMPLICIT RTS (pops A7) — single-insn emulation must return 0.
  * VERIFIED Win+Linux: OFF f13000 framebuffer SHA-256 BYTE-IDENTICAL to the
    s138 baseline (85BE2764…); engine f100 census OFF/ON 1194153/61816/81/11
    and hybrid 1194159/… EXACT; EU f2024 pc=005158 OFF/ON EXACT (engine +
    hybrid); engine ON and hybrid US ON routes 8 markers EXACT + DONE 13001
    on both platforms (camera clamps do not leak into game logic). Visual:
    spawn f6500 camera rests at 64 (player mid-view), margins show
    empty-plane black instead of wrap garbage.
  * BG tile-load RE (implementation = s141): BG is a SLIDING tile window,
    not a static full-level plane — anchor FF06D0 = (camX>>3)&~1 recomputed
    per frame by func_0016FA (andi @001708); right seam func_0018C2
    full-refreshes 0x2A=42 columns (addi @0018D0, moveq count @0018E8,
    uploader func_001A2A); left seam func_0018FC incremental -2 (moveq
    @001920); vertical anchor func_001936 (FF06D2). Mid-level margins sample
    outside the maintained window ⇒ stale/wrap cells even with the camera
    clamped. OPEN DECISION (deferred to next session per user): guest-side
    count/anchor widening adds DMA cycles per scroll step ⇒ ON frame pacing
    shifts vs the frame-indexed route markers; alternative is host-side
    margin synthesis through the clean-room video adapter (spec.video).
  * Tooling: tools/s140-win-test.ps1, s140-win-test-r.ps1,
    s140-linux-test.sh. PITFALL: f6200 spawn capture is still fade-in
    black; use f6500 for the left-edge visual.
  * => Next: M6 stage 2c (BG tile-load decision + implementation,
    high-refresh presentation adapter, HD redraws), then M7.
- **Session 141 (2026-11-30): M6 stage 2c (BG half) — host-side GameVideo
  adapter + full meta-tile RE + probe self-check harness; margin synthesis
  landed EXPERIMENTAL (env GENESIS_WS_BGSYN=1, default off = stage-1 wrap
  margins) because the streamed window's upload phase is not yet exact;
  guest tile window never widened; off byte-identical, on guest-exact.**
  * DECISION (the s140 deferred question, resolved on evidence): guest-side
    count/anchor widening REJECTED — it adds DMA/instruction cycles per
    scroll step (ON frame-pacing drift vs the frame-indexed route markers,
    breaking the guest-exact contract held since s138), and a 448px view
    plus 8-cell margins needs ~72 columns while the plane ring is 64 cells
    (FF05C4 mask). Host-side synthesis keeps the guest bit-exact and needs
    no guest surgery.
  * RE (probe-verified against live VRAM mid-level): plane A is the
    level-sized sliding-window layer, a 2x2 META-TILE map: cell map base
    long FF0A38, byte stride FF06C4, meta width/height FF0A78/7A, wrap
    flags FF0A7C (bit1/bit3 set = power-of-two wrap mask, clear = clamp to
    edge, per the guest's own 001B1A-001B4C clamp). Expansion table
    FF0A3C holds 4 plane words per meta; guest adds bias word FF0694
    (= FF05CC tile-base, | 0x8000 if FF0A64 bit0, func_0053A8) before
    upload (uploader
    func_001A9A; VDP reg-2/3 init @005198/0051A6 from FF0A6E/FF0A70 proves
    the plane assignment). Tile patterns fully VRAM-resident (level-load
    DMA); only name-table words stream. Plane B is a small WRAPPING
    parallax backdrop (map FF0A40, table FF0A44, bias FF0696, stride
    FF06CE, 32x16 metas, flags FF0A88=wrap; func_0022B4) that ALSO streams
    a sliding window — unwritten ring columns keep pre-level VRAM (NOA
    probe: right-edge checker persisted with A synthesis disabled) — so B
    is synthesized in PLANE space (x - hscroll_b, line + vsram_b) with
    wrap, independent of camX. EU uses the identical RAM addresses.
    Iterations: raw-map/cell-grid synthesis showed garbage; the meta-tile
    model reproduces individual in-window VRAM words exactly (probe:
    tbl+bias == vramA/B), but a whole-center self-check (GENESIS_BV_DEBUG
    synthesizes the center and diffs vs the captured raster, 8 grid/order
    variants + attribute masks) still mismatches ~10% (A) / ~38% (B) of
    pixels => the streamed window's row/col upload PHASE is not yet
    nailed; shipping synthesis by default would show flipped/shifted
    tiles, so it is env-gated experimental and s142 closes the phase.
    PITFALL: the machine passes gvdp_active_width() (448) as the row
    producer's native_w — the authentic center is gvdp_screen_width();
    using native_w silently disabled synthesis (all early "visual
    improvements" were no-ops).
  * Implementation: native/engine/boogerman_video.{c,h} (const GameVideo
    boogerman_video), linked by all three targets. configure() accepts
    off/fit/ratios + GENESIS_WIDESCREEN env override (keeps the s138-s140
    headless harness); width() mirrors the legacy eligible-mode gate,
    publishes g_ws_margin (s139/s140 cull+camera sites unchanged) and arms
    gvdp ws extra/canvas/bars (stage-1 pillarbox semantics);
    scanline_presented copies the captured raster and (only when
    GENESIS_WS_BGSYN=1) replaces margin plane pixels: meta index from the
    cell map, plane word from the expansion table + bias, pattern nibble
    from VRAM, packed as priority<<7 | opaque<<6 | palette*16 | nibble
    (per fetch_plane_span); composes via gvdp_compose_captured (sprites /
    priority / shadow exactly as native) and expands with the same DAC
    ladder as the machine CRAM cache => center byte-identical. Default
    (gate off) composes the unmodified raster => stage-1 wrap margins.
    At the camera bounds the map carries a filler strip beyond the
    maintained window (probe f13000: real trunk through cell 675, filler
    676+); the synthesizer repeats the window edge column there (guest
    clamp semantics). runner
    main.c: the legacy ws tail of widescreen_update_for_frame skips when
    the adapter owns the frame (carried in segagenesisrecomp.diff).
    Launcher SET_WS now toggles custom_widescreen (mods path) +
    app_config_apply_video; settings.ini persists [mods.widescreen].
  * VERIFIED Win+Linux (synthesis gate OFF = shipped default): engine f100
    census OFF/ON 1194153/61816/81/11 EXACT; hybrid US 1194159/… EXACT; EU
    f2024 pc=005158 OFF/ON EXACT (engine + hybrid); engine OFF route 8
    markers EXACT + DONE 13001 and f13000 SHA-256 BYTE-IDENTICAL to the
    s138 baseline (85BE2764…); engine ON and hybrid US ON routes 8 markers
    EXACT + DONE 13001; launcher UI toggle persists [mods.widescreen]
    enabled=1 and a settings-only run (no env) arms the adapter
    ([BOOGERMAN-VIDEO] ON receipt) with census EXACT. Linux matrix same
    (s141-linux-test.sh). Experimental synthesis (GENESIS_WS_BGSYN=1)
    verified present-time only: census/route unchanged; visuals show the
    phase residual documented above.
  * Tooling: tools/s141-win-test.ps1, s141-win-test-r.ps1,
    s141-linux-test.sh.
  * => Next: M6 stage 2d (close the BG upload phase with the BV self-check,
    then default-on synthesis; high-refresh presentation adapter; HD
    redraws), then M7.
- **Session 142 (2026-11-30): M6 stage 2d — BG upload phase CLOSED, margin
  synthesis DEFAULT ON; off byte-identical, on guest-exact, Win+Linux.**
  * Root-caused the s141 residual with a 16-combo phase sweep (col/row phase
    x word-order x left/right swap) + a per-cell triple dump (map-derived
    word e vs live VRAM ring word V vs captured raster index) against the
    generated uploader (func_001A2A / func_001A9A / func_0022B4). Three
    distinct bugs, all fixed:
    (1) GRID: s141 used odd-aligned columns ((c-1)>>1); the guest converts
        cell->meta with ASR #1 ⇒ EVEN-aligned both axes (meta m = cells
        2m,2m+1). Word order is row-major [even-left, even-right, odd-left,
        odd-right] (idx = cy*2+cx); attrs come ONLY from the expansion table
        word (map word masked 0x3FF) + bias, never merged from the map word.
    (2) HSCROLL: plane A does NOT scroll 1:1 with FF0698. The VDP producer
        fetches plane A at (x - hs_a, line + vs_a) (genesis_vdp.c:1087), i.e.
        hscroll SUBTRACTED; probe cap[x]==model[x-6] at camX=2003, hs_a=51.
        World coords now apply dx=(camX+hs_a)&1023, dy=(camY-vs_a)&1023 in
        full-world space (mwA=341 not a power of two, so 1024-wrap alone
        would alias meta columns). Plane B already used plane space and was
        exact once the grid was fixed.
    (3) RIGHT-BOUND MAP SWITCH: at the right camera bound the exit preload
        re-decompresses the NEXT level into the map RAM while the raster
        still shows this level (f13000: mwA 341->115, maxX 5136->1520,
        tblA FF7064->FF5280). Live-map synthesis there is fundamentally
        wrong; a 3-sample map-vs-VRAM divergence test inside the maintained
        window detects it (switched=1) and the margins repeat the center's
        screen-edge column (the only remaining this-level truth). Mid-level
        and left bound keep true map synthesis; bounds clamp to the window
        edge (filler strip beyond the window).
  * Result: shipped model (om0 cp0 rp0 sw0 + hscroll delta) reproduces the
    captured center 0/320 on BOTH planes mid-level; every other sweep
    variant non-zero ⇒ uniquely confirmed. Synthesis now DEFAULT ON whenever
    widescreen is on; escape hatch GENESIS_WS_BGSYN=0 => stage-1 wrap margins.
    Guest never written; center composes from the unmodified raster.
  * VERIFIED Win+Linux (default-on): engine f100 census OFF/ON
    1194153/61816/81/11 EXACT; hybrid US 1194159/… EXACT; EU f2024 pc=005158
    OFF/ON EXACT (engine + hybrid); engine OFF route 8 markers + DONE 13001
    and f13000 SHA-256 BYTE-IDENTICAL to s138 baseline (85BE2764…,
    cross-platform identical); engine ON + hybrid US ON routes 8 markers
    EXACT + DONE 13001; ON mid-level self-check A=0/320 B=0/320 (switched=0),
    right-bound switched=1 (edge-repeat); escape hatch BGSYN=0 receipt
    "stage-1 wrap"; launcher UI persists [mods.widescreen] enabled=1 and a
    settings-only run arms synthesis with census EXACT. ON visuals f6500 /
    f10400 / f13000 show coherent forest continuation on both margins (no
    checker/flip garbage). Linux matrix same (s142-linux-test.sh).
  * Tooling: tools/s142-sweep.ps1 (phase sweep + triple dump),
    s142-win-test.ps1, s142-win-test-r.ps1, s142-linux-test.sh. The
    GENESIS_BV_DEBUG harness (=1 mid-level, =2 right-bound) stays as a
    permanent inert-by-default self-check. No submodule edits; gitlinks stay
    9907e77f40 / 6f705f2; engine carrier reverse-check RC=0.
  * => Next: M6 stage 2e (high-refresh presentation adapter:
    presentation_configure/capture/interpolate; runner infra + upstream
    video.presentation_rate UI exist), then HD redraws, then M7.
- **Session 143 (2026-11-30): public release v0.3.0 (user-approved) —
  public-safe engine + launcher with M6 widescreen (s138–s142).**
  * Repackaged public-safe assets from the s142 builds via
    package-public.ps1 / package-public-linux.sh (forbidden-artifact gate
    passed): boogerman-engine-win64.zip (1,087,514 B: BoogermanEngine.exe +
    SDL2.dll + PLAY.txt) + boogerman-engine-linux64.tar.gz (321,227 B:
    BoogermanEngine + PLAY.txt). No ROM / no ROM-derived (Recomp_*) code.
  * Fresh PUBLIC clone proof (no dumps at clone root) @30dadbf + submodule
    update --init --recursive (gitlinks 9907e77f40 / 6f705f2) + carried diffs
    apply clean; configure lists ONLY BoogermanEngine (profiles auto-off);
    Win MSVC + WSL gcc builds succeed incl. the new clean-room
    engine/boogerman_video.c. Census EXACT 1194153/61816/81/11 on all four:
    extracted Win zip exe, extracted Linux tarball, clone-built Win,
    clone-built Linux (ROM loaded at runtime from outside the clone);
    extracted Win exe widescreen default-on receipt present.
  * PUBLISHED (user decision, this session): public release v0.3.0 on
    demerest/boogerman-pc — github.com/demerest/boogerman-pc/releases/tag/
    v0.3.0. Private v0.1.2 remains current for the ROM-derived hybrids.
  * Tooling: tools/s143-census.ps1, s143-census-linux.sh.
  * => Next: M6 stage 2e (high-refresh presentation), then HD redraws, M7.
- **Session 144 (2026-11-30): M6 stage 2e — high-refresh presentation
  adapter; widescreen kept opt-in + labelled EXPERIMENTAL after user
  feedback, visual fixes deferred; off byte-identical, PR guest-exact.**
  * User feedback on v0.3.0 widescreen: (1) looks wider than 16:9 —
    measured: the 448x224 canvas is 2:1, letterboxed inside a 16:9 window;
    (2) synthesized margins do not always continue the level area, worst
    when backtracking. Per user decision: feature non-default in the menu
    (it already was opt-in via spec video_default NULL; now labelled
    EXPERIMENTAL in the launcher row + PLAY-public.txt), fixes deferred to
    Next Work 2d, proceed with stage 2e.
  * Stage 2e (engine/boogerman_video.c; NO upstream edits): implements
    presentation_configure/capture/interpolate/reset. Capture copies each
    completed presented row (native 320 or the 448 canvas) into a 3-buffer
    owned snapshot ring; interpolate blends previous (phase 0) to latest
    (phase 1) with 8-bit fixed point, static pixels copied exactly so
    HUD/text/palette never drift; one tick of visual latency by design.
    Host-local only: rewind/reset invalidates snapshots, never saved into
    states/netplay. The runner's 120/144/display present loop is unchanged;
    the launcher gains a HIGH REFRESH row (OFF/120 HZ/144 HZ/DISPLAY)
    persisted as [video] presentation_rate; settings-only runs arm it.
  * Headless semantics learned (cost two hung batteries): capture mode
    forces start_turbo=1 ⇒ high_refresh NEVER engages in --capture-out runs
    (presents==ticks there is expected); --exit-at-frame is capture-only;
    without capture_mode the launcher idles forever under SDL dummy. Paced
    proof = --max-frames N --no-launcher. Receipts: [presentation]
    guest_ticks/presents/interpolated, GENESIS_PRESENT_TRACE/_SNAP/_FRAME,
    GENESIS_RUN_DONE=1 guest-state fingerprints.
  * VERIFIED Win+Linux: fresh no-settings run = widescreen OFF (no receipt),
    census EXACT 1194153/61816/81/11; WS opt-in ON census EXACT; PR=120
    engine US/EU + hybrid US/EU census/anchors EXACT with presents=201
    (NTSC 2x) / 4890 (PAL 2.41x) and interpolated>0; OFF route 8 markers +
    DONE 13001 + f13000 SHA-256 BYTE-IDENTICAL to the s138 baseline
    cross-platform (85BE2764…); PR-only paced f3000 and PR+WS paced f13001
    routes keep all markers; RUN_DONE fingerprints prove guest-exactness:
    PR-only == OFF (de326582292c05b5 @3000) and PR+WS == WS-only
    (a7db8fa2e05e2c0d @13001), identical on Win and Linux (OFF vs PR+WS
    differ legitimately: WS widens the guest camera clamps); BV self-check
    0/320 both planes under PR+WS; present snaps at ~f3000 (cutscene text
    crisp) and ~f10400 (coherent wide blend) visually sane; launcher
    persists presentation_rate=120 with [mods.widescreen] enabled=0;
    settings-only PR run arms presentation with census EXACT.
  * Tooling: tools/s144-win-test.ps1, s144-win-test-r.ps1,
    s144-win-fingerprint.ps1, s144-linux-test.sh. No submodule edits;
    gitlinks stay 9907e77f40 / 6f705f2; engine carrier reverse-check RC=0.
  * => Next: HD redraws (2c) + deferred widescreen polish (2d), then M7.
- **Session 145 (2026-11-30): M6 stage 2c — internal-res HD redraws exposed
  (launcher HD REDRAW row); framework raster-job GPU path qualified.**
  * Discovery: the framework already ships the whole internal-res path —
    GENESIS_HD_JOBS=1 for all three targets (GenesisRecompRunner.cmake),
    gvdp_hd_* job capture in the native sinks, genesis_hd_gpu.c OpenGL
    re-raster of immutable native-density tile/sprite jobs at 1..64x,
    app_config [video] internal_scale parse/save, GENESIS_INTERNAL_SCALE
    env, GENESIS_HD_VERIFY_AT (GPU vs CPU job renderer) + GENESIS_HD_CAPTURE
    png. NO runner/adapter edits needed: the launcher runs before video
    init (main.c 3040 vs 3339) so the row applies on PLAY the same launch;
    the HD present gate requires !s_video_frame.owner and
    bv_renderer_enabled()==s_on, so HD serves native 4:3 and yields to the
    widescreen canvas automatically.
  * Implementation (engine only): boogerman_launcher.c SET_HD row
    (OFF/2X/4X/8X over internal_scale 1/2/4/8; hand-edited values shown as
    %dX), settings row spacing 26->24 for 11 rows; PLAY-public.txt HD REDRAW
    paragraph (crisp/even large or non-integer window scaling, most visible
    with linear filter; needs OpenGL, exact native retained without it;
    off pixel-identical).
  * Headless semantics: dummy/software => genesis_hd_gpu_create NULL =>
    "[HD_GPU] unavailable; native presentation retained" (job capture still
    runs, guest-inert). GL qualification recipe: real windows driver + NO
    SDL_RENDER_DRIVER + capture mode (hidden window) => opengl backend;
    [HD_VERIFY] mismatches=0; log lines may wrap mid-line (read the tail).
  * VERIFIED Win+Linux: fresh default census EXACT, no HD receipt; HD=2
    census/route/EU/hybrid anchors EXACT with fallback receipt; route 8
    markers + RUN_DONE 13001 ac12533fd6cbdff4 + f13000 SHA-256
    BYTE-IDENTICAL to the s138 baseline cross-platform; HD=2 under GL
    RUN_DONE @3000 de326582292c05b5 == OFF (guest-inert); GL 2x/4x
    mid-level (640x448 / 1280x896) + 8x title (2560x1792) all
    [HD_VERIFY] mismatches=0, captured PNGs crisp exact upscales (viewed);
    WS+HD => adapter owns rows, no HD backend, census EXACT; launcher
    persists internal_scale=2 (Win+Linux), settings-only arms; 11-row
    settings layout screenshot clean.
  * Tooling: tools/s145-win-test.ps1, s145-win-gl.ps1, s145-linux-test.sh.
    No submodule edits; gitlinks stay 9907e77f40 / 6f705f2; carrier
    reverse-check RC=0.
  * => Next: deferred widescreen polish (2d), then M7.
- **Session 146 (2026-12-01): public release v0.4.0 (user-approved) —
  public-safe engine + launcher with HD REDRAW (s145), high-refresh
  presentation + EXPERIMENTAL widescreen label (s144).**
  * Rebuilt Win MSVC + WSL gcc from 654dd38; repackaged via
    package-public.ps1 / package-public-linux.sh (forbidden-artifact gate
    passed): boogerman-engine-win64.zip (BoogermanEngine.exe + SDL2.dll +
    PLAY.txt) + boogerman-engine-linux64.tar.gz (BoogermanEngine +
    PLAY.txt). No ROM / no ROM-derived (Recomp_*) code.
  * Fresh PUBLIC clone proof (no dumps at clone root) @654dd38 + submodule
    update --init --recursive (gitlinks 9907e77f40 / 6f705f2) + carried
    diffs apply clean; configure lists ONLY BoogermanEngine on Win AND
    Linux (profiles auto-off); both clone builds succeed.
  * VERIFIED on all four binaries (extracted Win zip, extracted Linux
    tarball, clone-built Win, clone-built Linux): fresh default census
    EXACT 1194153/61816/81/11 with no WS/HD receipts; extracted Win HD=2
    dummy => native fallback EXACT, WS opt-in receipt EXACT, EU f2024
    EXACT; extracted Win + Linux OFF route 8 markers + RUN_DONE 13001
    ac12533fd6cbdff4 + f13000 SHA-256 BYTE-IDENTICAL cross-platform
    (85BE2764…); extracted Win under GL: HD=2 mid-level 640x448 + HD=8
    title 2560x1792 [HD_VERIFY] mismatches=0; launcher HD row => 2X
    persists internal_scale=2, 11-row settings shot clean (HD REDRAW: 2X
    highlighted, WIDESCREEN (EXPERIMENTAL): OFF); extracted Linux HD=2
    fallback EXACT.
  * PUBLISHED (user decision, this session): public release v0.4.0 on
    demerest/boogerman-pc — github.com/demerest/boogerman-pc/releases/tag/
    v0.4.0. Private v0.1.2 remains current for the ROM-derived hybrids.
  * Tooling: tools/s146-win-test.ps1, s146-linux-test.sh. No submodule
    edits; gitlinks stay 9907e77f40 / 6f705f2.
  * => Next: deferred widescreen polish (2d), then M7.
- **Session 147 (2026-12-01): M6 stage 2d deferred widescreen polish —
  true 16:9 canvas + margin-continuity root cause; EXPERIMENTAL dropped.**
  * Aspect: adapter canvas 448x224 (2:1) -> 400x224 (BV_CELLS 5, ~1.786:1);
    runner update_render_logical_size gains a game-owned-wide-canvas branch
    (viewport + ws_capable gate) so the 16:9 window is full-bleed with <1%
    vertical stretch (near-square pixels; integer scale keeps 224 lines).
    g_ws_margin=40 => s139 cull + s140 camera clamps follow the canvas
    (engine hook and hybrid generated sites read the same signal); profile
    comments refreshed. Carrier diff regenerated (main.c hunk only).
  * Margin continuity probes (new, env-gated): GENESIS_BV_DEBUG=3 =
    phase-matched self-check — while a world cell is well inside the
    guest-maintained window, record its uploaded ring word + 8 center
    pixels + 32 pattern bytes; when the cell later lands in a synthesized
    margin compare word (map RAM frontier/filler) and pixel (pattern-byte
    memcmp separates animation from phase bugs). =4 dumps raw map words
    anchor-10..anchor+52 (* = outside the maintained window).
  * ROOT CAUSE: mid-level map RAM is COMPLETE in both scroll directions
    (dbg4 shows live words beyond the window; the s142 "filler strip"
    holds only at level bounds). First probe pass false-positived twice:
    references recorded at the upload frontier (ref=0001) and a missing
    intra-tile vertical phase gate (wy&7) — both probe bugs, fixed.
    Final: swamps backtrack camX 3077->2504 and sewers backtrack to the
    left bound report mapA=patA=mapB=patB=0 on the tails; only residual =
    PATA-CHG animated water tiles (live global VRAM animation frame =
    exactly what the guest center shows, authentic). Bounds margins keep
    the guest-clamp edge repeat (documented in PLAY.txt). => s144
    "miscontinue" RETRACTED: it was the 2:1 stretch + bounds semantics,
    not tile-window residency; no synthesis change needed beyond canvas.
  * Label: launcher row + PLAY-public.txt drop EXPERIMENTAL (true 16:9,
    continuity proven); widescreen stays opt-in, OFF by default.
  * VERIFIED Win+Linux (working-tree binaries): OFF f100 census EXACT
    1194153/61816/81/11 (hybrids 1194159); OFF route 8 markers + RUN_DONE
    13001 ac12533fd6cbdff4 + f13000 SHA-256 BYTE-IDENTICAL cross-platform
    (85BE2764…); WS-on 400px receipt + census EXACT + route 8 markers EXACT
    + EU f2024 EXACT (engine + both hybrids); WS-on RUN_DONE
    3d1313d20c834738 identical Win=Linux (differs from OFF by design:
    widened camera clamps are in the digest); dbg1 center self-check
    A=0/320 B=0/320 both platforms; WS-on backtrack capture f8800 viewed
    (full-bleed 16:9, continuous margins both seams); GL HD=2
    [HD_VERIFY] mismatches=0 unchanged; launcher WS row toggles + persists
    mods.widescreen enabled=1 on exit, 11-row shot "WIDESCREEN: ON".
  * Tooling: tools/s147-backtrack.input, s147-sewers.input, s147-probe.ps1,
    s147-ab.ps1, s147-win-test.ps1, s147-linux-test.sh. Gitlinks stay
    9907e77f40 / 6f705f2; carrier reverse-check RC=0.
  * => Next: M7 launcher extensions.

- **Session 148 (2026-12-01): M7 easy items — launcher SAVES management +
  CHEATS; WS end-of-map flicker/shake documented and DEFERRED (user).**
  * M7a SAVES: launcher gains a SAVES screen over the runner's local_states
    slot files (native_save_N.bin + GTHUMB1 .thumb beside settings.ini):
    nine rows with mtime + 128x90 preview, A = load+play, X/Delete twice =
    delete. Load+play hands the slot over in-process via putenv
    GENESIS_BOOT_STATE; runner main.c loads it like --load-state with a
    normal-boot fallback on failure. In-game save hotkeys (Shift+F1-F9 save,
    hold F1-F9 load, LB/RB pad, BACK+RB browser, BACK+R3 rewind) documented
    in PLAY-public.txt. Main menu now 7 rows (SAVES/CHEATS inserted before
    QUIT; SETTINGS stays index 3 so prior event scripts still work).
  * M7b CHEATS: launcher CHEATS screen (INFINITE LIVES / HEALTH / BURPS)
    persisted as [cheats] lives/health/ammo in settings.ini (app_config).
    Engine applies pins once per guest frame at the frame-prep seam
    (boogerman_video renderer_enabled, sampled unconditionally by
    game_video_prepare_frame before machine_run_frame, every mode/target).
    Pins are UNCONDITIONAL m68k_write16 (lives FF022E=2, health FF023E=0x20,
    ammo FF023C=0x20): the pre-raster bus read16 helper is byte-lane-swapped
    so no read-back condition is used; write16 stores correctly (OBJ-TL
    proven). All knobs off => zero writes, guest untouched.
    - Refuted seams: fixed V-int-entry PC 004DF0 hook fired only at
      boot/title (gameplay delivers a different entry); read-conditioned
      pins failed mid-level due to the swapped read16. Unconditional
      write16 pins verified: 27003 per-frame writes over 9000 frames incl.
      mid-level (f5000) and f9000; cheats-on RUN_DONE c149d6b82fc38286
      (differs from OFF by design).
  * WS bug (user report, DEFERRED until M7 complete, Next Work item 6):
    WS-on flicker + screen "shake" at the far end of level maps (sewers
    unfinishable). Mechanism: at_right / 3-probe `switched` vote have no
    hysteresis; during exit preload the map RAM re-decompresses so
    `switched` flips frame-to-frame and margins alternate edge-repeat vs
    foreign-map synthesis. Evidence captures-us/s148ws (f12600-13000:
    bounds edge-repeat stripes + exit fade). Mid-level/backtrack unaffected
    (s147 0-mismatch probes). PLAY-public.txt notes the known issue.
  * VERIFIED Win (working-tree exe): OFF f100 census EXACT
    1194153/61816/81/11; OFF route 8 markers + RUN_DONE ac12533fd6cbdff4 +
    f13000 SHA-256 BYTE-IDENTICAL (85BE2764…); cheats-off hook inert (0
    writes); WS-on 400px receipt + census EXACT + route 8 markers + RUN_DONE
    3d1313d20c834738 + EU f2024 EXACT + dbg1 A=0/320 B=0/320; GL HD=2
    [HD_VERIFY] mismatches=0; hybrid US 1194159 OFF+WS, EU f2024 OFF+WS
    EXACT. CHEATS UI toggles + persists [cheats] lives=1 on exit. SAVES
    slot create/load+play/delete exercised (tools/s148-saves-ui.ps1).
  * Tooling: tools/s148-win-test.ps1, s148-final-win.ps1, s148-linux-test.sh,
    s148-saves-retest.ps1, s148-saves-ui.ps1, s148-cheats-verify.ps1,
    s148-diag.ps1, s148-vint-probe.ps1. Carrier diff regenerated
    (app_config.[ch] + main.c boot-state hunk); reverse-check RC=0.
    Gitlinks stay 9907e77f40 / 6f705f2.
  * RELEASE v0.5.0 PUBLISHED (user-approved):
    github.com/demerest/boogerman-pc/releases/tag/v0.5.0, assets
    boogerman-engine-win64.zip + boogerman-engine-linux64.tar.gz. Fresh
    no-dumps clone (pubclone148, gitlinks 9907e77f40/6f705f2) builds
    Win+Linux; census EXACT 1194153/61816/81/11 on extracted zip/tarball
    AND clone-built binaries (Win+Linux), 400px WS receipt on extracted
    zip. Linux working-tree battery: OFF byte-identical (sha 85be2764…),
    WS-on EXACT + dbg1 0/320, EU EXACT, cheats pins, boot-state fallback.
  * => Next: M7 c level select (spawn-table RE), then d/e co-op; WS
    end-of-map fix after M7 (item 6).
- **Session 149 (2026-12-01): docs/harness/report-protocol restructure (user
  request) — ROADMAP split, canonical battery + ANCHORS, HARNESS/FEEDBACK/
  QWEN docs; three latent s148 harness bugs found + fixed; no engine change.**
  * USER request: assess roadmap/docs organization + tooling documentation
    for future AI sessions; user plays builds and reports issues, cannot
    review low-level code; asked for a user-report protocol between sessions.
    Full package approved. Assessment findings: 318 KB ROADMAP monolith
    (Next Work buried at line 4127, stale "state as of s140" header, M6 stage
    letters 2c/2d reused), 142 KB RAM_MAP without a current-truth view, stale
    README status sections, tools/README covering only the recompiler, no
    agent instruction file, 286 session-copied scripts with hardcoded paths,
    byte-identity baseline = gitignored local PNG (only truncated hash prefix
    in prose), .qwen/ (284 MB scratch incl. ROM-derived binaries + feedback
    replays) untracked and NOT gitignored, s148 census scripts uncommitted.
  * ROADMAP split (tools/s149-split-roadmap.ps1, .NET UTF-8 no BOM): 4020
    session lines -> SESSIONS.md VERBATIM (SHA-256 block check equal) +
    146-entry one-line index; ROADMAP.md now ~230 lines: title/question +
    Milestones (state s149, unique M6 stage letters 2a-2g) + Next Work +
    toolchain/validation/licenses. Plan stays the continuation anchor.
  * NEW docs: HARNESS.md (build targets, diff-carrier workflow, run modes +
    launcher automation gate, battery, input-script op table, GENESIS_* knob
    reference, TCP cmd-server rules, oracle phase-match rules, tool catalog,
    pitfalls checklist); FEEDBACK.md (F-ID ledger + reporting protocol;
    seeded F-001 WS end-of-map deferred, F-002..004 fixed history); QWEN.md
    (agent rules: doc map, hard safety/legal rules, session protocol, machine
    facts); tests/ANCHORS.md (regression constants; FULL f13000 SHA-256
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C recorded
    durably for the first time).
  * CANONICAL battery: tools/regression-win.ps1 + regression-linux.sh
    promoted from the s148 batteries — portable root ($PSScriptRoot /
    dirname), auto CHECK PASS/FAIL + exit code, 22 Win checks. Extend these,
    don't copy sNNN scripts forward.
  * LATENT s148 harness bugs found + fixed (all pre-existing):
    (1) load+play capture runs: --capture-to sets max_frames => automation
    gate SKIPS the launcher => GENESIS_LAUNCHER_TEST_ROM never consumed =>
    Usage error; all three s148 saves scripts silently failed this check.
    Canonical: paced launcher run + bounded kill; proof = boot-state lines +
    sustained POLL-DIAG frames (a resumed state does not rewrite the mode
    word — checking v=0010 writes was wrong).
    (2) TCP save truncation: gameplay mode 0010 starts ~f6033 (after the
    intro cutscene); s148 4000/6000-frame capture runs exited BEFORE gameplay
    => slot never created => delete check passed vacuously. Fixed: 10000
    frames + slot-existence precondition on delete.
    (3) stale cheats check: pc=004DF0 counts matched an INTERMEDIATE gated
    implementation; the FINAL s148 seam pins unconditionally per frame
    (OBJ-TL pc = current guest PC, only 004DF0 during attract). Fixed checks
    (OFF: zero f0/f1 writes; ON: ~13000 restore writes a=FF023C v=000020) +
    ANCHORS + Next Work 3b text. boogerman_video.c's comment still claims a
    mode gate — flagged as Next Work 7 (comment-only fix at next engine
    touch; engine UNTOUCHED this session).
    Plus PS 5.1: Test-Path treats [!] in ROM names as a wildcard class
    (-LiteralPath); bare [bool] function args bind as strings (parenthesize).
    (4) The NEW Linux script's first run exposed a check-polarity inversion
    (grep/test 0=success vs check() expecting 1=pass) — fixed to shell
    convention before adoption; boot-state check aligned with the Win
    finding (resumed frame counter, not mode-word writes).
    (5) TCP cmd server starts ONLY with debug.ini next to the exe — --port
    merely selects the port (HARNESS §6 corrected). build-linux/ had none =>
    Linux TCP saves silently failed (misreported as "python3 unavailable");
    s148's Linux "boot-state fallback" evidence was the missing-file fallback
    path, not a real slot load. Both batteries now create/restore debug.ini
    explicitly; Win TCP section rechecked PASS (slot + restore).
  * HYGIENE: .qwen/ gitignored; s148-census.ps1/.sh committed (were untracked
    despite the s148 commit citing their results). READMEs refreshed (root
    native status "Exploring" -> playable v0.5.0; native M2/M5 stale sections
    -> current state, layout tree, framework pin, releases history, Build &
    run). RAM_MAP: consolidated current-truth table at top (US+EU), evidence
    sections preserved. PLAY.txt (public + private): feedback.replay sidecar
    reporting instructions added.
  * VERIFIED Win (working-tree binaries, unchanged since s148): run1 19/22
    (3 diagnosed script bugs), run2 21/22 (load+play check corrected),
    run3 **22/22 ALL PASS** — census OFF/WS engine 1194153/61816/81/11 +
    hybrid 1194159/61816/81/11; route OFF/WS 8 markers + RUN_DONE 13001;
    f13000 hash == baseline BYTE-IDENTICAL; cheats off-inert/on-pins;
    WS 400px receipt + BV 0/320; EU f2024 pc=005158; TCP save + launcher
    cheats persist + load+play handoff + delete; GL HD2 mismatches=0;
    hybrid EU OFF/WS; TCP section rechecked PASS with the final
    debug.ini-management code (s149-tcp-recheck.ps1). Linux (WSL, s148
    binaries): first run 13/15 (polarity + debug.ini bugs), final run
    **15/15 ALL PASS** — same census/route/markers, f13000 hash ==
    85be2764…7978c (cross-platform byte-identity), cheats, WS 400px +
    BV 0/320, EU f2024, TCP save + REAL boot-state slot load (resumed
    f6037, not the missing-file fallback).
  * No engine/submodule change; gitlinks stay 9907e77f40 / 6f705f2.
  * => Next: M7 c level select (spawn-table RE); F-001 after M7; Next Work 7
    comment fix at next engine touch.

- **Session 150 (2026-12-01): F-005 cheat fix — byte-vs-word pin clobber +
  the true cape hit counter FF1A3E; s148 "health" was the burp meter.**
  * User report (F-005, v0.5.0 manual play): INFINITE LIVES never game-overs
    but the HUD shows x0; INFINITE HEALTH inert (still 2 hits to die, 3 after
    an extra cape); INFINITE BURPS zeroes ammo (cannot attack). User cape
    model: red = 2 hits to die, yellow = 1, flickering = 3; the extra-cape
    item (always red) upgrades red -> flickering.
  * ROOT CAUSE 1 (byte/word): the s148 pins were m68k_write16 into BYTE
    fields. The big-endian word store zeroes the field byte and stashes the
    value in field+1: lives FF022E byte 0 (HUD reads the byte) while the
    game-over check 00A234 `CMPI.W #0,(FF022E)` sees 0x0002 => never
    game-over; ammo FF023C byte 0 => flick gate (>0) closed. Whole-ROM
    abs-operand scan (tools/s150-scan.{html,ps1}): FF022F/FF023D have ZERO
    guest references (byte pins clobber nothing); FF023F is a flag byte
    (bit7 test 009C50), not health.
  * ROOT CAUSE 2 (wrong health variable): FF023E is the BURP METER (enemy
    contact -1/-4 gated !=0 at 00F2C8/00F40A/00F8C4/00FA0A/012380/012510;
    burp charge gate >=4 009830/009AB2; pickup 003660 +8 BCD clamp 0x20).
    TRUE health = cape hit counter WORD FF1A3E (player ctx+0x30): 2=red,
    1=yellow, 3=flicker, 0=death. Taps (s150d0, attract demo — same hit
    code): reinit 007FD8=2; contact `SUB.W D0,(48,A0)` clamp 0 (0036E4/
    003734/003780, D0=1) steps 2->1->0; state 0 -> 00A156/00A17E respawn
    (024A=FFFF); lives dec gated on FF0230 word==1 (007F9A -> 007FA6 JSR
    0035C4; demo never sets it => no dec in attract). s77 mislabels
    corrected: 0037C0 = score BCD add (0237-023A), 003790 = word table
    lookup FF028C->FF02A0 (SFX) — NOT damage/health-setter.
  * FIX (native/engine/boogerman_video.c, parent repo — no carrier diff):
    lives byte floored at 2 via glue_peek8 (1-ups kept); cape word floored
    1->2 via glue_peek16 (keep 3; skipped during death fade 024A byte FE /
    respawn 024A word FFFF); ammo byte held 0x20. NB: 024A word FF00 is the
    NORMAL field steady state (level reinit 005832 sets the FF byte; the
    field path never clears it) — a plain "!=FF" gate disabled the pin
    in-level, caught by the first verify run. Conditions use side-effect-
    free glue_peek; the s148 "read16 byte-lane-swapped" claim is RETRACTED
    (gbus_read16/peek16 are correct big-endian; the seam hazard is
    m68k_read* bus/scheduler side effects). Stale mode-gate comment
    corrected (closes Next Work item 7).
  * PROOF — canonical battery extended on BOTH platforms:
    tools/cheats-verify.input = replay-best entry prefix + measurement pokes
    at field spawn + DUMP_RAM (exe-relative bins, raw bus order). Pitfalls
    found: (1) PS $Input is an AUTOMATIC variable — the probe param bound
    empty and the first runs had NO script at all (renamed $Route); (2)
    DUMP_RAM is deferred to the post-tick hook — a blocking WAIT 2 must
    separate each dump from the next phase's pokes or they contaminate it.
    ON: cape 0001->0002, lives 00->02, ammo 00->20; phase 2 keeps cape 0003
    / lives 05. OFF: poked values persist (guest untouched). End-to-end
    (s150hit, s79-death route ON): 4 contacts f7117/7343/7477/7931, each
    SUB.W 2->1 then seam floor 1->2 next frame (guest PC at seam varies:
    00490A/0030C4/0048E0/004940 — mode-independent); ZERO respawn (00A17E)
    / lives-dec (0035DC) events; EXIT f8506.
  * VERIFIED Win **30/30 ALL PASS** (22 prior + 8 new semantics checks);
    Linux (WSL rebuild) **23/23 ALL PASS** (15 + 8): OFF f100 census
    1194153/61816/81/11 (hybrid 1194159); OFF route 8 markers + RUN_DONE
    13001 ac12533fd6cbdff4 + f13000 SHA-256 BYTE-IDENTICAL 85BE2764…7978c
    Win=Linux; cheats off-inert 0 / ON ammo byte pin 13006× (s=1) + route
    RUN_DONE 13001 (digest == OFF: the survival route takes no damage, so
    lives/cape pins are no-ops and only ammo refills); WS 400px + census +
    route 3d1313d20c834738 + BV 0/320; EU f2024 pc=005158 engine + hybrid
    OFF/WS; saves TCP + launcher CHEATS persist + load+play + delete; GL
    HD2 mismatches=0; F-001 echo capture refreshed.
  * Docs: FEEDBACK F-005 fixed (user re-test pending); RAM_MAP current-truth
    corrected (cape counter / burp meter / hit flag 0266 / fade 024A /
    life-loss flag 0230 / score 0237-023A; s75 section marked, s75 score
    mislabel already corrected s82); ANCHORS cheats section rewritten
    (poke+dump ON/OFF table); ROADMAP M7b + Next Work 7 closed. Memory:
    seam pitfall corrected; PS $Input pitfall added.
  * Tooling: tools/s150-scan.{html,ps1} (whole-ROM abs-operand scanner),
    s150-probe.ps1 (tap runner, $Route param), cheats-verify.input
    (canonical battery). Gitlinks stay 9907e77f40 / 6f705f2; no submodule
    change.
  * RELEASE v0.5.1 PUBLISHED (user-approved):
    github.com/demerest/boogerman-pc/releases/tag/v0.5.1, assets
    boogerman-engine-win64.zip + boogerman-engine-linux64.tar.gz. Fresh
    no-dumps clone (pubclone150 @ f2d2b60, gitlinks 9907e77f40/6f705f2)
    builds Win+Linux engine-only; census EXACT 1194153/61816/81/11 on the
    extracted zip (Win) AND tarball (Linux); 400px WS receipt + cheats
    semantics (cape1=2 lives1=2 ammo1=32 cape2=3 lives2=5) on the extracted
    Win binary — the published asset carries the fix.
  * => Next: user re-test of v0.5.1 cheats; M7 c level select (spawn-table
    RE); F-001 after M7.

- **Session 151 (2026-12-01): F-006 throw/burp split — 4-knob CHEATS; the
  real INFINITE BURPS pins the C-attack charge meter FF023E.**
  * User re-test of v0.5.1 (F-006): lives + health good; INFINITE BURPS
    made the THROW (A) attack infinite — useful, but wanted as a separate
    option; the burp (C) attack was still finite.
  * Cause: the s148 "burps" label was on the wrong attack. FF023C =
    throw/flick ammo (A; gate >0, dec 00F0AE). The burp (C) charge meter is
    FF023E: start gate >=4 (009830/009AB2); holding C drains 1 per alternate
    tick (009C5A `SUBI.B #1`); FF023F bit7 = charge-tick parity, toggled by
    009C4E `SUBI.B #80` (the s150 scan row "009C50 CMPI.B #80" was that SUBI
    immediate — corrected); release fires (009C6A → resume AACE).
  * FIX: CHEATS screen = 4 rows — INFINITE LIVES / HEALTH / THROWS / BURPS.
    The FF023C pin is relabelled THROWS (ini key `ammo` kept for settings
    continuity); new cheat_burps (ini `burps`) pins FF023E byte 0x20
    unconditionally — the per-tick drain is restored each frame; the FF023F
    cadence flag is deliberately NOT pinned. app_config.[ch] (submodule) +
    boogerman_launcher.c + boogerman_video.c; carrier diff regenerated vs
    the public base (reverse-check RC=0); gitlinks stay 9907e77f40/6f705f2.
    PLAY-public.txt cheat labels updated.
  * PROOF: cheats-verify.input phase 1 now pokes 023E too — ON refill
    00->20, OFF persists 00; full-route ON burp byte pin 13008× (s=1) +
    throw 13006× + RUN_DONE 13001 (digest == OFF, survival route); launcher
    event script toggles row0 (lives) AND row3 (burps) on the 4-row screen,
    both ini keys persist.
  * VERIFIED Win **34/34 ALL PASS** (30 + burp-pins / burp-refill /
    burp-untouched / burps-persist), Linux (WSL rebuild) **26/26 ALL PASS**
    (23 + 3): OFF f13000 hash BYTE-IDENTICAL 85BE2764…7978c Win=Linux;
    census 1194153/61816/81/11 (hybrid 1194159), route 8 markers + RUN_DONE,
    WS 400px + BV 0/320, EU f2024 pc=005158 engine+hybrid OFF/WS, saves TCP
    + load+play + delete, GL HD2 mismatches=0 — all unchanged.
  * RELEASE v0.5.2 PUBLISHED (user-approved):
    github.com/demerest/boogerman-pc/releases/tag/v0.5.2, assets
    boogerman-engine-win64.zip + boogerman-engine-linux64.tar.gz. Fresh
    no-dumps clone (pubclone151 @ a5c604c, gitlinks 9907e77f40/6f705f2)
    builds Win+Linux engine-only — the REGENERATED carrier diff applies
    cleanly to the public base; census EXACT 1194153/61816/81/11 on the
    extracted zip (Win) AND tarball (Linux); 400px WS receipt + 4-knob
    cheats semantics (cape1=2 lives1=2 ammo1=32 burp1=32 cape2=3 lives2=5)
    on the extracted Win binary.
  * => Next: user re-test of v0.5.2 cheats; M7 c level select (spawn-table
    RE); F-001 after M7.

- **Session 152 (2026-12-01): M7c LEVEL SELECT DONE — launcher LEVEL SELECT
  over the game's own password resume points; engine one-shot title injection
  replicates the guest password-match success state. Engine Win+Linux
  battery-proven, off byte-identical. Hybrid codegen drift found PRE-EXISTING
  (Next Work 8), not caused by this change.**
  * RE (password system = level identity): title "Pass" toilet -> password
    screen, 4 icon slots FF020A/020C/020E/0210 (0..9; LEFT/RIGHT select slot,
    UP/DOWN cycle, START validate). Validator 015E6E compares the slots
    against the password table ROM 005EC4 (10-byte entries: 4 icon words +
    mode word; FFFF sentinel @005FBE; 25 entries). On match 015EC4 writes the
    entry's mode word straight to FF0244, then 022E=2, 0230/0236/0240/0241/
    0232/0234=0, 0258=0, 0242=0, 0284=(0284&2)|5 -> normal commit 005062 ->
    00515A config decompress (006EFE[mode*2] -> 09CBC4[N*4] -> FF0A50). The
    mode word IS the level. Self-consistency: config+7 (FF0A57) =
    -(password index+1) feeds the password DISPLAY routine 005E7E; mode 10
    cfg+7=FA -> entry 5 -> mode 10. Mode words (table order): 1B 1C 1D 1E 07
    10 11 12 13 06 0B 0C 0D 0E 09 15 18 16 19 08 20 21 22 23 0A.
  * FEATURE: launcher LEVEL SELECT (menu idx6; menu now 8 rows, QUIT 6->7)
    lists the 25 modes as STAGE nn (MODE xx); A hands off
    GENESIS_LEVEL_SELECT=<hex> via in-process putenv (GENESIS_BOOT_STATE
    style, never persisted). Engine boogerman_level_select_frame() at the
    frame-prep seam (bv_renderer_enabled) waits for the interactive-title
    window (0244=0034 && 1506=0160, +300f) then replicates 015EC4-015F24
    verbatim once; US-only (g_genesis_pal gate). Normal PLAY and SAVES
    load+play clear the env so they still boot to title / the save.
  * PROOF: tools/level-verify.input (NO measurement pokes) with
    GENESIS_LEVEL_SELECT=10 reaches field mode 0x10 WITHOUT START (attract
    cycles 34-37, never 0x10) => the injection committed; dump 0244=0010,
    022E=02. OFF => no BOOGERMAN-LEVEL log line; f13000 hash unchanged
    85BE2764…7978c. Launcher row0 pick => "[BOOGERMAN-LEVEL] armed mode=1B".
    Added to the canonical battery Win+Linux (level-select-injected /
    -mode10 / -lives2 / -off-inert; Win launcher-level-handoff). Menu-index
    shift fixed the cheats-persist / SAVES-delete event scripts (+1 down).
  * ENUMERATION: tools/s152-lvlenum.ps1 fresh-boot injection per mode +
    gameplay capture (captures-us/s152cards, 25 shots). Password loads SKIP
    the level intro card, so world names are NOT readable from captures;
    rows labelled stage index + mode word, world naming = follow-up.
    LOAD_STATE shortcut REFUTED: it shifts the commit phase (title still
    shown at +800/+1200, fade only ~+2000) — use fresh boot for injection.
  * HYBRID DRIFT (PRE-EXISTING, Next Work 8): Win battery hybrid checks FAIL
    (US f100 insns=1193038/61808 vs anchor 1194159/61816; EU f2024 pc=000079
    vs 005158) but the SAME hybrid with GENESIS_FORCE_INTERP=1 == engine
    census EXACT (1194153/61816) => runtime/glue correct, drift isolated to
    emitted-C/core codegen. Present in the session-start build BEFORE any
    s152 edit; clean-first rebuild + apply-engine-patch (both already
    applied) did not cure. Core worktree at local s140 checkpoint 030ffdd
    (submem/addmem) beyond recorded gitlink 6b31838; recompiler v0.1.3 skips
    the 'submem' site. Anchors NOT retuned. Engine/public build unaffected.
  * REGRESSION: engine Win 35 checks PASS incl. all 4 level-select + launcher
    handoff; Linux **30/30 ALL PASS** incl. level select; OFF f13000
    byte-identical Win=Linux. Win hybrid 4 checks FAIL = the pre-existing
    drift above (35/39), reported honestly, not retuned.
  * => Next: user play-test of LEVEL SELECT; world-name labels; hybrid
    codegen drift bisect (Next Work 8); M7 d/e co-op; F-001 after M7.

- **Session 153 (2026-12-01): public v0.5.3 PUBLISHED (user-approved) — M7c
  level select assets boogerman-engine-win64.zip / linux64.tar.gz.**
  * RELEASE: github.com/demerest/boogerman-pc/releases/tag/v0.5.3. Engine-only
    public-safe package (BoogermanEngine + SDL2.dll + PLAY.txt win64;
    BoogermanEngine + PLAY.txt linux64); forbidden-artifact gates clean
    (.gen/.bin/.wav/captures/.input/Recomp_). Carries s152 LEVEL SELECT +
    s151 4-knob cheats + s147 widescreen/HD/high-refresh.
  * FRESH-CLONE PROOF: pubclone153 @ 4d0c90b (no dumps), submodules at public
    bases 9907e77f40 / 6f705f2 (+ rbengine/recomp-net/z80-core/s1disasm
    initialized), both carrier diffs apply --check rc=0; builds Win (MSVC) +
    Linux (WSL gcc 15) engine-only (profiles auto-off); f100 census EXACT
    insns=1194153 chunk_yields=61816 v0288=81 v0286=11 on BOTH clone builds.
  * ON-ASSET RECEIPTS (downloaded + extracted published zip/tarball): Win
    census EXACT; GENESIS_WIDESCREEN=1 => "[BOOGERMAN-VIDEO] ON (400px canvas,
    BG margin synthesis ON)"; GENESIS_LEVEL_SELECT=10 + level-verify.input
    (no pokes) => armed+injected mode=10, dump 0244=0010 lives 022E=02;
    cheats-verify 4-knob semantics cape1=0002 lives1=02 ammo1=20 burp1=20
    cape2=0003 lives2=05. Linux tarball census EXACT 1194153/61816/81/11.
  * PITFALL: `cmake --build --clean-first` for the hybrid targets also removed
    BoogermanEngine.exe (clean step is solution-wide) — rebuild the engine
    target before packaging. PS method-call args need quoted/Join-Path paths
    ($w\file.bin bare is a parse error).
  * Hybrid codegen drift (s152 Next Work 8) remains OPEN and PRE-EXISTING; the
    public engine package is unaffected (interpreter path, census EXACT).
  * => Next: user play-test of v0.5.3 LEVEL SELECT; world-name labels; hybrid
    codegen drift bisect (Next Work 8); M7 d/e co-op; F-001 after M7.

- **Session 154 (2026-12-01): F-007 LEVEL SELECT fix — START now confirms the
  launcher row, and the title injection wins the race against a START press.
  Engine Win 37/37 + Linux 31/31 ALL PASS, off byte-identical. Standing rule
  added: refresh a clean playable build in `playable/` after each session.**
  * REPORT (F-007, v0.5.3 US PC): "Level Select just loads game title ... I
    proceed to level 1 as usual." User replay (tmp/logs): US ROM CRC 1A7A2BEC,
    NO pad input until a single START at f2871 (released f2882), idle to f5936
    — a no-input boot that committed level 1. The s152 injection never fired.
  * ROOT CAUSE (two defects, both proven by OBJ-TL mode/countdown taps):
    1. Launcher SCR_LEVEL handled only NAV_A; NAV_START was ignored. START is
       the confirm button on the main menu AND the game title, so a player who
       highlighted a stage and pressed START never fired lvl_play => the
       GENESIS_LEVEL_SELECT handoff never happened => normal title boot. This
       is the user's exact replay (env unset => no injection).
    2. Even when armed, the s152 +300f injection delay let a START press at the
       interactive title commit level 1 first: title is START-responsive from
       the first window frame (~f2050); START@f2100 wrote 0244=1 @f2103
       (005AAC), and the one-shot injection only caught a LATER attract title
       window (@f3767). Repro: tools/level-race.input.
  * FIX: (1) boogerman_launcher.c SCR_LEVEL plays on NAV_A || NAV_START; footer
    "A/START PLAY LEVEL"; PLAY-public.txt updated. (2) boogerman_video.c
    injects on the FIRST title-window frame (0244=0034 && 1506=0160) and then
    RE-ASSERTS only the mode word + 0284=(0284&2)|5 commit bits each frame
    until the load countdown begins (1506 leaves 0x160), then stops; the
    lives/score zeroing runs once, never per frame. The title START handler
    stays live until the commit stages (~30f), so the re-assert wins the race.
    PITFALL: a naive immediate ONE-SHOT injection is WORSE — START@f2103 still
    overrode mode to 1 and consumed the one-shot (final mode 34). Re-assert is
    required. Env absent => zero writes (off guarantee unchanged).
  * PROOF: race repro START@f2100 now stays mode 0x10 (guest commit 00508E /
    005B54 @f2120/2126, no mode-1 write), lives 2; level-verify mode10/lives2;
    launcher events '...a,start' => armed mode=1B; the staged playable-folder
    binary also passes the race (mode 0x10). Loaded screen = playable swamps
    (lives x2). Battery additions: tools/level-race.input + checks
    level-select-start-race-mode10 (Win+Linux) and launcher-level-start-handoff
    (Win); ANCHORS level-select section rewritten (no +300f; re-assert).
  * REGRESSION: engine Win **37/37 PASS** (41 total; the 4 FAILs are the
    PRE-EXISTING hybrid codegen drift — hybrid-us-census-off/ws-on
    insns=1193038/61808, hybrid-eu-f2024-off/ws-on pc=000079 — identical to
    s152/s153, Next Work 8, NOT caused by this change). Linux **31/31 ALL
    PASS**. OFF f13000 byte-identical 85BE2764…7978C Win=Linux; census
    1194153/61816/81/11; route 8 markers + RUN_DONE; WS 400px + BV 0/320; EU
    f2024 pc=005158; cheats 4-knob; saves; GL HD2 mismatches=0 — all unchanged.
  * TOOLING / STANDING RULE (user request): native/make-playable.ps1 stages the
    engine build into <repo>/playable/boogerman-engine-{win64,linux64}/
    (gitignored, public-safe, NO ROM, forbidden-artifact gate). QWEN.md session
    protocol step 7 + HARNESS §8: refresh it after any session that changes
    code. Refreshed this session (both platforms).
  * PITFALL: the feedback-replay .config.ini sidecar HARDCODES skip_launcher=1
    (diagnostic_replay.c) — it is NOT the user's setting; don't infer launcher
    skip from it. Replay pad masks: I-line f[2..7], GPAD_START=0x80.
  * => Next: user re-test of LEVEL SELECT (playable/ folder); world-name labels;
    hybrid codegen drift bisect (Next Work 8); M7 d/e co-op; F-001 after M7.

- **Session 155 (2026-12-02): F-007 residual root cause — main-menu START was
  hardcoded to PLAY, so highlighting LEVEL SELECT and pressing START booted
  straight to the title and the handoff never fired. Menu START now activates
  the highlighted row like A. SUPERSEDES the s154 "F-007 fixed" claim (s154
  fixed the SCR_LEVEL screen + injection race but missed the menu).**
  * REPORT (user re-test of the s154 playable build): "Still the same behavior."
    Logs left in playable/boogerman-engine-win64/logs. Replays show START mashing
    at/around the title and NO injection; the s154 exe hash matches the fixed
    build, and a controlled launcher→paced run (a opens LEVEL SELECT, a plays)
    DOES inject + load (mode 1B @f2051). So the engine was correct; the user's
    handoff never fired because they confirmed with START on the MAIN MENU.
  * ROOT CAUSE: SCR_MENU handled NAV_START => try_play unconditionally (footer
    "START PLAY"). A gamepad player highlights LEVEL SELECT and presses START to
    confirm => normal play, env cleared, title boot. s154 only added START on
    SCR_LEVEL, which the user never reached. Early-START-at-title (f1900) was
    also tested: the guest ignores START before the title is interactive, so it
    is NOT a race (s154 re-assert already covers START once interactive).
  * FIX: SCR_MENU NAV_A || NAV_START activates the highlighted row (row 0 = PLAY,
    so START on boot still plays); footer "A/ENTER/START SELECT"; PLAY-public.txt
    gamepad navigation updated. Combined with s154 (SCR_LEVEL A/START plays),
    the whole gamepad flow works with START alone.
  * PROOF: launcher events 'down x6, start, start' => armed mode=1B (menu START
    opens LEVEL SELECT, second START plays row0). New battery check
    launcher-menu-start-opens-level (Win). Full launcher→paced injection
    re-verified (armed+injected mode=1B, mode holds 1B).
  * REGRESSION: engine Win **38/38 PASS** (42 total; the 4 FAILs are the
    PRE-EXISTING hybrid codegen drift, Next Work 8, unchanged), Linux **31/31
    ALL PASS**. OFF f13000 byte-identical 85BE2764…7978C Win=Linux (launcher-only
    change, no guest writes); census 1194153/61816/81/11; route/WS/EU/cheats/
    saves/HD all unchanged; launcher-menu-start-opens-level PASS.
  * => Next: user re-test of LEVEL SELECT via START (playable/ refreshed);
    world-name labels; hybrid drift bisect (Next Work 8); M7 d/e; F-001 after M7.

- **Session 156 (2026-12-02): F-007 true root cause — the level only loaded at
  the ~34s interactive title, so players saw boot+title and quit before it
  loaded ("always opens title", for BOTH A and START). Injection now runs during
  BOOT (~f300); the level loads by ~f335, skipping boot/title/intro. SUPERSEDES
  the s154/s155 "fixed" claims (those fixed real launcher/race defects but the
  feature still appeared broken because of the 34s wait).**
  * REPORT (user re-test of s155 playable build): "doesn't work for both START
    and A. Always opens title." Replays: sessions end at f1502/1952/1906 (~25-32s)
    — BEFORE the title window (~f2050 = ~34s) where s152-s155 injected. The exe
    hash matched the s155 build; controlled runs (synthetic launcher events, and
    the user's exact boot-button timeline) DID inject+load at ~f2051. So the
    engine worked but only after ~34s; the user quit first. PLAY.txt promised
    "skip the title and intro" but the implementation waited for the title.
  * FIX: boogerman_level_select_frame injects the password-match write set at
    ~f300 (boot, main loop up after fill-loop/sound-init) instead of the title
    window; re-asserts mode + 0284 commit bits until the guest load countdown
    (1506 = 00D1..00E8) begins, then stops. Level commits by ~f335 (~5s).
  * PROOF: modes 1B/0A/23/10 each dump [0244]=their mode, [022E]=02 at f1000
    (tools/level-early.input); loaded screen = playable swamps at f2000. OFF
    (env unset): [0244]=0000 at f1000, zero BOOGERMAN-LEVEL lines. New battery
    check level-select-early-mode10 (Win+Linux); level-verify + level-race +
    launcher handoff checks retained.
  * REGRESSION: engine Win **39/39 PASS** (43 total; 4 FAILs = PRE-EXISTING
    hybrid codegen drift, Next Work 8), Linux **32/32 ALL PASS** (re-run alone).
    OFF f13000 byte-identical 85BE2764…7978C Win=Linux (injection only when
    armed); census/route/WS/EU/cheats/saves/HD unchanged; level-select-early-
    mode10 + launcher handoff/menu-START checks PASS.
  * PITFALL: the first Linux run showed tcp-save/boot-state FAIL ONLY because
    the Win battery ran concurrently (both TCP 4400; WSL2 localhost forwarding
    cross-talk). Re-run alone = 32/32. HARNESS §10 now says run the batteries
    sequentially.
  * => Next: user re-test (playable/ refreshed; level now loads in ~5s);
    world-name labels; hybrid drift bisect (Next Work 8); M7 d/e; F-001 after M7.

- **Session 157 (2026-12-02): F-007 reload loop — s156's unbounded re-assert
  re-committed most levels every ~217f ("keep reloading after title appears").
  Re-assert now bounded to ~60f after injection; all 25 modes stable.**
  * REPORT (user re-test of s156): "I see levels now but most of them keep
    reloading after title appears." Replay: no input, 1530f.
  * ROOT CAUSE: s156 stopped re-asserting only when 1506 entered the load
    countdown 00D1..00E8. Modes 10/11/12/13/15/16 touch it (stable), but MOST
    (1B,1C,1D,1E,06,07,08,09,0A,0B,0C,0D,0E,18,19,20,21,22,23) never do, so the
    re-assert ran forever: each time the guest changed 0284 in-level it re-forced
    =5, re-triggering the commit chain (00586E clear -> 002F88/00508E/005B54) =>
    reload every ~217f. OBJ-TL mode-write sweep over all 25 modes showed the
    periodic re-commits vs the stable group.
  * FIX: bound the re-assert to ~60 frames after injection (guest consumes the
    commit by ~+30f), then s_lvl_done=1 permanently. Removed the 1506 condition.
  * PROOF: 25-mode sweep to f2500: zero mode writes after f400 for 20 modes;
    06/07/08/09/0A show only SPACED (~1100f) re-commits = guest death-respawn
    when idle (lives 2->1 @f1508 for 06), not the injection. New battery check
    level-select-no-reload-loop (Win+Linux, mode 1B, zero late mode writes).
  * REGRESSION: engine Win **40/40 PASS** (44 total; 4 FAILs = PRE-EXISTING
    hybrid drift, Next Work 8); Linux re-run alone (sequential, s156 pitfall).
    OFF f13000 byte-identical 85BE2764…7978C unchanged; census/route/WS/EU/
    cheats/saves/HD unchanged; level-select-early/no-reload-loop/start-race +
    launcher handoff/menu-START checks PASS.
  * => Next: user re-test (playable/ refreshed; levels load ~5s and stay);
    world-name labels; hybrid drift bisect (Next Work 8); M7 d/e; F-001 after M7.

- **Session 158 (2026-12-02): M7c level labels + progression order; public
  v0.6.0 release. LEVEL SELECT rows now show world+level names in game order.**
  * LABELS RE: the ROM intro-card text table (~007495+) holds the world names in
    progression order: BOOGERVILLE / FLATULENT SWAMPS / MUCOUS MOUNTAINS / NASAL
    CAVERNS / THE PITS / PUS PALACE / SEWER CITY, each with LEVEL n (+BONUS). The
    25 password resume points cover the first six worlds; group sizes 5/5/3/3/4/5
    match the card table. Spot-checked against loaded captures (mode 10 = swamps,
    mode 0A = Pus Palace throne). Password loads skip the card, so names come
    from the ROM table, not runtime text.
  * CHANGE: boogerman_launcher.c s_level_labels[25] parallel to s_level_modes;
    draw_level shows "<world> <level>  MODE xx" (was "STAGE nn (MODE xx)"); rows
    already in password-table = progression order; dim note moved y300->328 (was
    overlapping row 11). PLAY-public.txt LEVEL SELECT paragraph updated.
  * PROOF: launcher UI shot (GENESIS_LAUNCHER_SHOT) shows readable labels in
    order; engine Win **40/40 PASS** (44 total, 4 pre-existing hybrid drift),
    Linux **33/33 ALL PASS** (sequential); off f13000 byte-identical unchanged.
  * RELEASE v0.6.0 (public, user pre-approved): package-public.ps1 +
    package-public-linux.sh; extracted published zip/tarball verified: census
    EXACT 1194153/61816/81/11 Win+Linux, level-early mode 10/lives 2 on both.
    Engine-only, no ROM. PUBLISHED (user pre-approved):
    https://github.com/demerest/boogerman-pc/releases/tag/v0.6.0 (tag at ceb27fc).
  * => Next: user play-test of v0.6.0 labels; hybrid drift bisect (Next Work 8);
    M7 d/e co-op; F-001 after M7.

- **Session 159 (2026-12-02): Framework vendored in-tree — submodules and
  carrier diffs retired; trimmed upstream snapshot is now ordinary tracked
  source (user-approved).**
  * MOTIVATION (user): the submodule + carrier-diff setup is hard to maintain;
    asked whether the upstream code could live in this repo with author credit.
    License check first: engine + m68k/z80 cores are **PolyForm Noncommercial
    1.0.0** (Copyright 2026 Matthew Stan), rbengine MIT — copying/modifying/
    redistributing is permitted for this noncommercial hobby port PROVIDED the
    license texts + copyright notices travel with the code (README credit
    alone is insufficient). User approved the trimmed-vendoring plan.
  * PRE-CONVERSION PROOF (nothing lost): keep-set of 541 files compared
    worktree vs scratch checkout of public base 9907e77f40 +
    segagenesisrecomp.diff, core 6f705f2 + m68k-recomp-core-pea-rts.diff:
    **518 byte-identical + 1 identical modulo CRLF/LF, 0 content mismatches**;
    rbengine b29bdde / z80-core 4dfc5fc clean at their recorded gitlinks (the
    22 "worktree-only" files = those nested public cores). The carrier diffs
    fully reproduced the tested worktree. Latent hazards confirmed: submodule
    HEAD sat on never-pushed local checkpoints (engine f47ea49, core 030ffdd)
    with a dirty tree, and the engine diff bumps the core gitlink to
    local-only 030ffdd — a post-patch `submodule update` would try to fetch a
    commit that does not exist publicly.
  * CHANGE: `native/segagenesisrecomp/` = trimmed in-tree snapshot, 540 files
    (~13 MB): runner/ (incl. ymfm/superzazu/clowncommon/minicoro/xxhash/SDL2
    x64), cmake/, recompiler/, external/{m68k-recomp-core,z80-recomp-core,
    rbengine}, tools/replay_diagnostic.py, root README/LICENSE files.
    Excluded: sonicthehedgehog/ (incl. the Sonic 1 disasm — ROM-derived),
    puyo/, rka/, ghidra/, docs/, tests/, .github/, release/, scratch/,
    external/recomp-net/ (netplay option OFF), upstream tools except
    replay_diagnostic.py, SDL2 x86 libs + redundant SDL2-VC.zip. Retired:
    .gitmodules, apply-engine-patch.ps1, both carrier diffs (preserved in git
    history). build-linux.sh drops submodule-init + diff-apply. Root LICENSE
    (PolyForm NC 1.0.0 — makes the ROADMAP's declared intent explicit) +
    NOTICE.md (component inventory, snapshot bases, copyrights); vendored
    README gains a provenance banner; QWEN.md/HARNESS.md/ROADMAP.md/READMEs
    updated. Submodule git history (555 files, 39 MB) backed up to
    .qwen/tmp/vendor-git-backup during the session.
  * PROOF: Win engine **40/40 PASS** (44 total; 4 FAILs = PRE-EXISTING hybrid
    drift, Next Work 8, values unchanged: 1193038/61808, EU pc=000079);
    Linux **33/33 ALL PASS** (sequential runs, s156 rule). OFF f13000
    byte-identical **85BE2764…7978C on BOTH platforms** (Linux sha256sum
    re-verified on captures-us/s149lr0/frame_000001.png); census/route/WS/
    EU/cheats/saves/HD/level-select anchors unchanged.
  * FRESH-CLONE PROOF (receipt): pubclone159 @ 0496be1 — plain `git clone`
    from GitHub, NO submodule steps (.gitmodules / apply-engine-patch.ps1
    absent), no dumps at clone root => engine-only Win build from scratch.
    f100 census EXACT 1194153/61816/81/11; route RUN_DONE frames=13001
    state=ac12533fd6cbdff4; OBJ-TL stream bit-identical to the battery log
    (9589 lines, 0 diffs); dummy-headless f13000 hash **85BE2764…7978C
    EXACT** on the clone exe.
  * WIN REAL-DEVICE HASH PHASE (s159 finding, PRE-EXISTING, NOT vendoring):
    ad-hoc evening runs of BOTH the clone exe and the working-tree exe land
    on EC84E552… — 780 pixels in the raster dither band (present y824-959),
    while guest OBJ-TL/census/state digest stay identical; capture is
    synchronous per-scanline (gvdp_capture_presented_scanline), so mid-frame
    palette phase follows host scheduling. The SAME working-tree binary
    produced 85BE2764… in the morning canonical battery; evening
    canonical-equivalent cells (debug.ini moved aside, absolute capture dir,
    PS env) still EC84 => host-state dependent (load/device state), not
    source or binary. Deterministic headless path (SDL_VIDEODRIVER=dummy
    SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy) matches 85BE2764…
    EXACT on Win (captures-us/s159dummy) and Linux (battery). Anchor NOT
    retuned; HARNESS §10 pitfall + Next Work 9 opened (battery hardening /
    raster-phase determinism candidate).
  * PITFALLS (HARNESS §10 updated): PS 5.1 `Enum` is a reserved keyword
    (function parse error); `Remove-Item -Force` on a dir with children
    PROMPTS interactively (hangs headless tools — add -Recurse); the
    submodule's in-worktree `.git` was a real hidden directory locked by an
    editor git-watcher: Move-Item denied even with -Force, cmd `move` cannot
    move hidden dirs at all; `robocopy /E /MOVE` succeeded bottom-up (watcher
    released once contents were gone).
  * => Next: hybrid drift bisect (Next Work 8); Next Work 9 raster-phase
    hardening; M7 d/e co-op; F-001 after M7; user re-tests (v0.6.0 labels,
    F-007) still pending.

- **Session 160 (2026-12-04): M7 d/e co-op RESEARCH RECEIPT — the guest
  already reads both pads; companion-object design chosen; docs only, NO code
  change (build/battery NOT re-run, nothing to re-verify).**
  * SCOPE: user request "research and plan the implementation for local and
    online co-op mod from M7" (ROADMAP Next Work 3d/3e). Read-only RE +
    framework audit. USER DECISIONS taken this session: (a) M7d = **companion
    object only** — the cheap "shared-character input merge" variant is
    REJECTED and will not be built; (b) M7e = **LAN / direct-IP only** — no
    ICE/libjuice, no lobby or relay server we would have to run; (c) record
    the plan as docs now, implement later.
  * METHOD: static RE of the US dump (`tools/s70-disasm.ps1`, runs
    `captures-us/coopd1` = $006D50-$006E60, `coopd2` = $0058A0-$005920) +
    cross-checks against the US emitted C in `build/generated/boogerman_us/`
    (NOT `native/generated/`, which is the EU reference copy) + ROM-wide
    abs.L operand counts + a framework source audit (input_map/gamepad/
    genesis_bus/sim_step/rb_state/netplay/CMake).
  * FINDING 1 — **P2 is already sampled into guest RAM every frame, in both
    builds, with zero modification.** The US VBlank handler `func_004DF0`
    (IRQ6 vector $000078) calls ReadJoypads `func_006D60`
    (`boogerman_us_part02.c:1154`); that routine writes `$FF0502`
    (`boogerman_us_part22.c:126`) and `$FF0504` (`:231`) with `A0 = $A10003`
    (`:347`). Disasm $006D60: skips when `$FF0516 == 8`; else port index
    `D1=0` → `$FF0502`, `D1=1` → `$FF0504`; the protocol routine `$006DE0`
    writes TH to the port CONTROL reg (`(6,A0,D1)` = `$A10009`/`$A1000B`) and
    reads/writes the port DATA reg (`(0,A0,D1)` = `$A10003`/`$A10005`), with
    6-button signature detection (`$70` / `$3F` → `$006EF0`). Edge processing
    (disasm $0058B6): P1 `$FF0502` held / `$FF0508` prev / `$FF050C` change
    mask; **P2 `$FF0504` / `$FF050A` / `$FF050E`** — identical treatment
    (`MOVE.W (FF0504).L,D0; MOVE.W (FF050A).L,D1; MOVE.W D0,(FF050A);
    EOR.W D0,D1; AND.W D1,D0; MOVE.W D1,(FF050E)`).
  * FINDING 2 — **RAM_MAP joy block CORRECTED** (see RAM_MAP current-truth
    table + the new s160 section): the s34/s35 reading "`$FF0502` held /
    `$FF0504` pressed" is WRONG — `$FF0504` is **port B held**, and
    `$FF050C`/`$FF050E` are the **P1/P2 change masks** (XOR of prev and held,
    not a pure rising edge), which is what s35 saw the title read. P2 is
    already CONSUMED by title/menu code: 6 abs.L reads of `$FF0504` in the US
    ROM, in the pattern `MOVE.W (FF0502),D0; OR.W (FF0504),D0` (either pad
    drives the menus).
  * FINDING 3 — **host P2 plumbing is complete; exactly two switches are
    off.** `runner/input_map.c` carries a full P2 binding set (I/K/J/L/N/M/
    comma/RShift + a second gamepad) with `p2->device = INPUT_DEV_NONE`
    ("2-player is opt-in (no regression)"); `INPUT_MAX_PLAYERS = 6`;
    `app_config.c` persists `[input.p1]..[input.p6]`; `sim_step.h` seals
    `pad[6]` + `pad_type[2]` + `human_mask` (adapters must decide human vs
    CPU from `human_mask`, never a live device query); `input_script`
    supports `PLAYER 1..6` and `<frame> P<n>:BUTTONS`, so P2 routes are
    scriptable TODAY. Blockers: `.logical_players = 1` in `profiles/{us,eu}/
    spec.c` AND `engine/boogerman_engine_adapter.c` → `gamepad.c:
    open_pad_index` only fills slots `i < s_player_limit`, so **a second
    physical gamepad is never opened** (keyboard P2 would work); the launcher
    CONTROLS screen is P1-only (`g_input_map.p[0]`, header "CONTROLS P1").
  * FINDING 4 — **room + mechanism for injected guest code.** Free ROM in the
    US dump: **32,710 B at `$03003A-$037FFF`** and 7,696 B at
    `$01E1F0-$01FFFF` (0xFF runs; still to be proven unreferenced by any
    pointer/table before use). Engine build: `g_rom[0x400000]` is a plain
    writable host buffer (`glue.c:71`, memcpy `glue.c:1747`), `main.c:3498`
    marks "g_rom is populated now" (clean patch seam), the engine spec sets
    `expected_rom_crc32 = 0` (no CRC gate), and `GameSpec.instruction_hook` +
    `game_instruction_hook_site()` give audited per-PC hooks (return 1 =
    replace the routine) — the same seam M6 uses for widescreen.
  * FINDING 5 — **the hybrid cannot use `instruction_hook`.** It is invoked
    ONLY from `m68k_interp.c:318`; emitted C bypasses it, and the generated
    hybrid's `s_game_hook_sites[]` is empty. The hybrid equivalents are the
    recompiler-baked `[[widescreen_site]]` transforms (addreg/subreg/addimm/
    submem/call_widen) and `[functions] extra = [...]`, which promotes PCs to
    emitted functions. ⇒ **a ROM-code mod for the hybrid requires a
    patched-ROM profile re-run through GenesisRecomp** (separate profile, own
    CRC, injected entries listed in `extra`), not a runtime poke.
  * FINDING 6 — **what makes a second CHARACTER expensive** (the honest cost
    of the chosen design). ROM-wide abs.L operand counts (US): **94** ×
    `00FF0502`, **60** × `00FF050C` (= 154 absolute P1-input reads), **26** ×
    `00FF1A0E` (player-ctx immediates), **6** × `00FF0504`. Object model
    (RAM_MAP s126): ctx stride `$58`, chain head = player `$FF1A0E`,
    `next = (0,A4)&7FFF`, terminus `CMPA #FF220E`; guest allocator free list
    `$FF02BC` (207 slots); create `$011104` → `$350A`/`$3520` → `JMP $3450`;
    hit-target table `$FF225A` = WORD ctx offsets with an ADDRESS-IDENTITY
    player check (`CMPI #1A0E` @ `$003766`); the player renders through its
    OWN sprite uploader (render-table slot = `$FFFF` sentinel), so a companion
    needs a real `$FF0AAA` slot (stride `$E`) or a second uploader; single
    camera `$FF0698` (mirrors `06A0`/`06AC`) clamped by `$0017A0`/`$00175E`;
    lives `$FF022E` / throws `$FF023C` / burps `$FF023E` / score `$FF0237-9`
    are GLOBAL, health is per-object (`ctx+$30` = `$FF1A3E`).
  * FINDING 7 — **online: the facade is vendored, the transport is not.**
    Present: `runner/netplay/{genesis_netplay.c (738 lines),
    genesis_netplay_rb.c, genesis_netplay_identity.c, genesis_host_lobby.c}` —
    N-seat 1..6, ROLLBACK (default) or delay-sync, transports lan/hub/relay/
    ice, published-input discipline (the local pad reaches the tick through
    the session like everyone else's), a 4-byte pad blob (2 B GPAD bits +
    **2 B game-defined deterministic sync bytes**), desync fork reporting,
    `netplay_config_image`/`netplay_config_adopt` mod-set seal, host-only SRAM
    writes. Every `main.c` call site already exists behind
    `#if GENESIS_HAS_RECOMP_NET` (admit/stall loop; no pause, turbo, rewind or
    save online). MISSING: `external/recomp-net/` — excluded from the s159
    snapshot (NOTICE.md) but **MIT** per `THIRD-PARTY-LICENSES.md`, so
    re-vendoring is license-compatible — and recomp-ui's
    `recomp_target_launcher_netplay()` lobby backend, without which
    `cmake/GenesisRecompNetplay.cmake` **FATAL_ERRORs** (we ship a clean-room
    launcher instead; `genesis_host_lobby.c` is vendored but unbound).
    rbengine + `rb_state.c` partitioned digests are already compiled and used
    by local rewind. TWO GAPS: the adapter implements **no
    `rb_state_save/load`** (host-side co-op state would not round-trip a
    rollback/rewind — today only the level-select statics are affected and
    they are inert after ~f360), and session identity is hashed from the RAW
    dump (`main.c:3510` `genesis_identity_sha256(rom_raw,…)`), so a runtime
    `g_rom` patch is INVISIBLE to it ⇒ the mod must be declared through
    `netplay_config_image`.
  * DECISION — design chosen (user): **B, the companion object.** P1 keeps the
    authentic player; new 68K in the `$03003C` cave allocates a second ctx
    through the guest allocator, reads `$FF0504`/`$FF050E`, reuses the
    A0/A4-relative guest physics, renders via an `$FF0AAA` slot and is leashed
    to the camera window. Design A (OR P2's pad into P1 at the sealed-input
    seam) was offered as a ~1-day interim and REJECTED. Design C (make the
    player object generic: rewrite the 154 input sites + 26 ctx refs + camera
    + resources) is rejected as ≈ a game rewrite. Engine/interpreter build
    first (runtime `g_rom` patch + `instruction_hook`); hybrid later via a
    patched-ROM profile. EU is out of scope until the US companion is proven
    (EU PCs differ — e.g. EU ReadJoypads is `$006D96` vs US `$006D60`).
  * PLAN: ROADMAP Next Work 3d restaged d0-d5 (d0 = this docs receipt; d1 P2
    liveness proof with no guest mod; d2 companion prototype; d3 companion
    interaction; d4 camera/leash + resource policy; d5 battery/ANCHORS/PLAY/
    package) and 3e restaged e1-e4 (e1 vendor recomp-net + optional-lobby
    CMake; e2 two-process LAN rollback determinism ledger + tick-cost
    measurement, delay-sync fallback; e3 `rb_state_save/load` + mod-set seal +
    peer refusal; e4 LAN/direct-IP shipping + docs — no internet transport).
  * PITFALL (re-hit, already in HARNESS §10): PS 5.1 `[byte] -shl 8` wraps to
    0 — the first caller/pointer scan silently produced an all-zero opcode
    stream and reported "no callers of 006D60". Cast `[int]` before shifting.
    Also: `native/generated/` is the **EU** copy — grepping it for US PCs
    yields addresses shifted by ~$36 (func_006D96 vs func_006D60); always use
    `build/generated/boogerman_us/` for US RE.
  * TOOLING: no new scripts; `captures-us/coopd1-disasm.txt` +
    `coopd2-disasm.txt` hold the two disassembly listings cited above
    (gitignored captures dir, reproducible with `s70-disasm.ps1`).
  * RUNS: none (docs-only session; no build, no battery, no anchor touched).
  * => Next: M7d stage d1 (P2 liveness: `logical_players = 2` behind a `[coop]`
    knob, launcher CONTROLS P2 page + CO-OP row, `PLAYER 2` .input + OBJ-TL
    taps on FF0504/FF050A/FF050E; OFF and ON-with-no-P2-input must keep the
    census + f13000 hash), then d2 companion prototype. Still open: hybrid
    drift bisect (Next Work 8), raster-phase hardening (Next Work 9), F-001
    after M7, user re-tests (v0.6.0 labels, F-007).

- **Session 161 (2026-12-04): M7d d1 — P2 liveness, host-side only, NO guest
  mod. The second controller port is live; co-op OFF and ON-with-no-P2-input
  stay byte-identical. Engine Win 50/50 + Linux 40/40 ALL PASS (the 4
  pre-existing hybrid codegen-drift FAILs are unchanged, Next Work 8).**
  * SCOPE: ROADMAP Next Work 3d stage d1 (user "Proceed with M7 d1"). Make P2
    input reach the guest WITHOUT modifying any guest code; the companion
    CHARACTER is d2+. Engine/interpreter build first; hybrid profiles untouched
    (`logical_players` stays 1); EU out of scope until the US companion is
    proven. d1 only lets the host feed port B, which the guest already polls
    every VBlank (s160) — so with CO-OP on, P2 drives the menus alongside P1.
  * CHANGES (engine + vendored runner, all host-side):
    - `engine/boogerman_engine_adapter.c`: `.logical_players = 1 -> 2` (opens
      both host pad slots; `gamepad.c:open_pad_index` can now assign slot 1 to a
      second physical pad).
    - `runner/app_config.[ch]`: new `AppConfig.coop_mode` + `[coop]` section
      (`mode` 0 OFF / 1 COMPANION) in settings.ini load/save/defaults. A
      post-parse load fixup keeps `[coop]` the master gate: COMPANION with no
      P2 device -> keyboard+gamepad; OFF forces P2 device NONE (a stray
      `[input.p2] device` can never arm P2 alone). Runs after the parse loop so
      section order in the file doesn't matter; absent file => early return,
      defaults stand (OFF runs unaffected).
    - `engine/boogerman_launcher.c`: main-menu CO-OP row at idx7 (OFF/COMPANION,
      toggles on A/START/LEFT/RIGHT; QUIT moved 7->8, menu now 9 rows); CONTROLS
      gains a P1/P2 page (row0 PLAYER, LEFT/RIGHT/A switches; DEVICE/PAD TYPE/
      buttons/RESET edit the shown player). The P2 DEVICE row keeps `coop_mode`
      in sync (non-NONE => COMPANION, NONE => OFF). RESET is player-local (P1
      reset no longer clears P2/co-op). Rebind (key/pad/axis) targets the shown
      player.
    - NO guest mod, no `instruction_hook`, no `g_rom` patch, no frame-prep seam
      change.
  * PROOF (new `tools/coop-p2.input`, P2-only presses RIGHT@400 B@2200 C@2400
    DOWN@2600 UP@2800; `[coop] mode=1`; `GENESIS_OBJ_TL_ADDRS=504,50A,50E`):
    - `FF0504` (P2 held, ReadJoypads `pc=006DB0`) = each pressed GPAD mask (5/5:
      000008/000010/000020/000002/000001); `FF050A` (prev, `pc=0058DE`) tracks
      the held value; `FF050E` (change, `pc=0058E8`) = 5 rising-edge pulses, one
      per press. OBJ-TL values print as 6 hex digits (`v=000008`).
    - Parity: co-op ON (no P2 input) f100 census == 1194153/61816/81/11 and the
      full 13001-frame route 8 markers + `RUN_DONE frames=13001` + f13000
      SHA-256 == `85BE2764...` EXACT on Win AND Linux. Co-op OFF parity = the
      existing engine-off checks (now run with `logical_players=2`, coop default
      OFF) — also EXACT. Pad reads are data-only until a button is pressed.
    - Launcher (Win): CO-OP COMPANION persists `[coop] mode=1` + `[input.p2]
      device=3`; OFF persists `mode=0` + `device=0`; a P2 key rebind persists to
      `[input.p2]` (`key.Up=44`), checked via the section body (new `IniSec`
      helper) so P1's identical keys never false-match.
  * CORRECTION (SUPERSEDES s160): the change masks `FF050C`/`FF050E` are the
    RISING edge `(prev^held)&held` — a pulse on PRESS only, NOT "prev XOR held,
    press AND release". The emitted C `0058CA`/`0058E6` AND the XOR back into D1
    before the store; the P2 probe shows `FF050E=0008` at f400 (RIGHT press) and
    NO pulse at f460 (release). RAM_MAP joy-block text corrected with a
    SUPERSEDED marker. Also: `FF0502` (P1) is NOT a clean idle indicator on a
    boot->title route — the attract demo drives P1 from ~f1820 (`pc=005A8A`), so
    the proof taps P2's block only.
  * BATTERY: canonical Win + Linux extended (no new `sNNN` script). Win gains
    engine-coop-on-census/route-markers/route-done/byte-identical,
    coop-p2-held/change/prev, launcher-coop-on/off-persist,
    launcher-coop-p2-rebind (10 checks; 40->50 engine/launcher PASS). Linux gains
    the 7 engine co-op checks (33->40, ALL PASS). The two Win launcher QUIT event
    scripts (cheats-persist, SAVES-delete) gained one extra `down` for the 9-row
    menu. ANCHORS.md: new Co-op section + menu-9-rows note.
  * RUNS: `regression-win.ps1` = TOTAL 54, 50 PASS, 4 FAIL — the 4 FAILs are the
    PRE-EXISTING hybrid codegen drift (hybrid-us-census-off/ws-on
    insns=1193038/61808, hybrid-eu-f2024-off/ws-on pc=000079; Next Work 8, open
    since s152), NOT caused by d1 (hybrid runs have no settings.ini so the coop
    fixup never runs; hybrid `logical_players=1` unchanged). `regression-linux.sh`
    = TOTAL 40, 40 PASS, 0 FAIL. Builds verified linked both platforms (Win
    BoogermanEngine.exe; WSL build-linux.sh all 3 targets).
  * TOOLING: `tools/coop-p2.input` (P2 liveness route); `IniSec` helper in
    regression-win.ps1; `captures-us/coopprobe` (discovery probe) + s161*
    battery logs/captures (gitignored).
  * => Next: M7d d2 COMPANION prototype (injected 68K in the `$03003C` cave, a
    second ctx via the guest allocator, A0/A4-relative physics, an `$FF0AAA`
    render slot; engine `instruction_hook` + runtime `g_rom` patch, hybrid needs
    a patched-ROM profile). Still open: hybrid drift bisect (Next Work 8),
    raster-phase hardening (Next Work 9), F-001 after M7, user re-tests (v0.6.0
    labels, F-007).

- **Session 162 (2026-12-04): standing harness workflow — background +
  notification, NOT sleep-polling. DOCS ONLY (no code, no build, no battery
  run, no make-playable — nothing code changed).**
  * SCOPE: user observed the regression harness "eats a lot of tokens during
    each session" (the long runtime itself "not a problem") and asked whether
    to outsource it to a cheaper-model subagent; then approved making the
    notification-driven background workflow standing + noting it in HARNESS.md
    so it survives continuation.
  * DIAGNOSIS (from s161): the battery output never streamed into context —
    both batteries ran as background shells teed to log files. The token cost
    was the main-context POLLING loop (~10 `Start-Sleep` + ~12 progress
    greps/reads with reasoning between), not the harness. The fix is workflow,
    not model cost.
  * CHANGE: HARNESS.md §3 gains "Running the battery: background +
    notification, NOT sleep-polling (standing workflow, s162)" — finish code +
    result-independent docs, launch each battery background teed to a log (Win
    then Linux sequentially, TCP 4400), END THE TURN, let the completion
    notification wake the session, then grep the log for CHECK/TOTAL/hash,
    write SESSIONS from the real results, refresh playable, commit, push. It
    also records that the 4 pre-existing hybrid drift FAILs are the expected
    Win exit-1 baseline (never retune). QWEN.md "Build & test quick reference"
    gains a one-line pointer to the HARNESS workflow. ROADMAP currency line
    bumped to s162 (no plan change).
  * DECISION — cheaper-subagent delegation judged MARGINAL for this project:
    (a) privacy override — battery logs are ROM-derived (guest PCs/RAM/hashes)
    ⇒ the free CoArena tier is blocked, only a PAID subagent qualifies;
    (b) the verdict needs project judgment (pre-existing drift vs a real
    regression; never retune anchors); (c) integrity — keep the actual CHECK
    lines + f13000 hash in the main transcript, not a trusted summary.
    Background + notification already absorbs the wait off-context for free, so
    a subagent adds cost/risk for little gain. User token-cost preference
    recorded (runtime fine, polling burns tokens).
  * RUNS: none (docs-only). No build, no battery, no anchor touched, no
    make-playable.
  * => Next: unchanged — M7d d2 companion prototype; hybrid drift bisect
    (Next Work 8), raster-phase hardening (Next Work 9), F-001 after M7, user
    re-tests (v0.6.0 labels, F-007).

- **Session 163 (2026-12-04): M7d d2 — COMPANION prototype (engine/interpreter,
  US). A second player-typed guest object, created by injected 68K, driven by
  P2 through the guest integration pass, and drawn via the SAT sprite chain.
  Win 55 checks / 51 PASS (the 4 FAILs are the PRE-EXISTING hybrid codegen
  drift, Next Work 8); Linux 41/41 ALL PASS. OFF f13000 hash 85BE2764…7978C
  EXACT on both platforms.**
  * SCOPE: ROADMAP Next Work 3d stage d2 (user "Continue with M7 d2", then
    "finish rendering now" at the render checkpoint). Engine-first; hybrid
    profiles untouched; EU out of scope. Single settled level is the d2 proof;
    flick/attack, tile collision, level-transition re-spawn and dedicated
    companion art are d3/d4.
  * RE (paid re-worker, privacy override; verified against US emitted C +
    runtime OBJ-TL): CORRECTS s126/s160 — `$FF0AAA` is the level SPAWN table
    (`$002A2A` creates objects from it), NOT a render table; sprites live in the
    SAT RAM mirror `$FF146E` (80x8: Y, size/link, pattern, X) uploaded to VRAM
    `$F000` by the V-int, rendered only via the sprite LINK chain from entry 0;
    ctx allocator `$002E30` (arena `FF1A0E..FF220E`), create `$002CDA` (D0/D1
    spawn X/Y, D3 type=`(FF0A5C)`, D7=`FFFF`; returns A4), `$FF02BC` is a
    VRAM-tile bitmap (not a ctx free list), `$011104` is mid-instruction;
    dispatcher `$0031B2` (tail-JMP ctx+4, yield `JSR $0031E0`), not `$000BEC`
    (camera scroll-limit); integration `$002752` (priority>=2) folds velocity
    +`$36/$38` into impulse +`$32/$34` then world X/Y +`$16/$18`; coll X=+`$20/$22`,
    coll Y=+`$24/$26` (s126 had them swapped). Full list: RAM_MAP s163 section.
  * CHANGES: `engine/boogerman_coop.[ch]` (new): cave bytes + install + per-frame
    logic; `engine/boogerman_engine_adapter.c`: `$000776` hook (movement) +
    `$000782` hook (render) gated on `boogerman_coop_active()`; `CMakeLists.txt`:
    engine-only source. `tools/s163-asm68k.py` (minimal self-tested 68K
    assembler; no m68k binutils on this host) + `tools/s163-coop-cave.asm`;
    `tools/coop-companion-stable.input` (P1 idles, P2 walks/jumps); battery +
    ANCHORS d2 checks; RAM_MAP s163 + ROADMAP d2.
  * DESIGN: cave `$03003C` (zero-filled host window past the 3MB dump; bus maps
    a<`$400000`; do not cross `$038000`, live LEA @ `$098BC0`). Patch `$000776`
    (BSR `$0031B2`; BSR `$002752`) -> JSR cave + NOP; cave entry reproduces both
    calls and RTSes. Spawn via `$002CDA` gated on 120 CONSECUTIVE gameplay
    frames (settled arena); companion priority 2, resume = cave yield stub,
    player hit entry `FF225A[0x50]` restored. Host `$000776` hook maps P2
    held/edge -> walk impulse + jump/gravity; guest `$002752` integrates. Host
    `$000782` hook (after guest sprite builder, before V-int DMA) writes SAT
    entry 76 (`$FF16CE`) and inserts it into the sprite link chain
    (terminator.link=76, entry76.link=0); appearance = self-calibrated
    placeholder (first live guest sprite pattern).
  * BUGS FOUND+FIXED (each cost a probe cycle): (1) cave entry ended JMP not
    RTS -> 4-byte stack leak/frame -> PC=0 crash; (2) spawning during the
    level-commit churn (mode flicker + field-entry arena wipe `$0032F6`) let the
    guest overwrite the companion ctx -> re-create loop -> arena exhaustion ->
    PC=0 crash; fixed by the settled-arena gate; (3) SAT write at `$000776` was
    BEFORE the guest sprite builder and copied the link field and never
    inserted entry 76 into the chain -> invisible; fixed by the `$000782` seam
    + chain insert + size-only mask; (4) relinking terminator=76 -> `76.link=76`
    self-loop hung the guest sprite builder (late halt); fixed by skipping
    relink when idx==76; (5) battery nohalt check used case-insensitive
    Select-String 'HALT' which false-matched Z80-SYNC 'halted_advances'; fixed
    to 'HALT st='.
  * PROOF: `coop-companion-stable.input` (normal boot->field, P1 idles, P2
    RIGHT/LEFT/B): companion ctx=$FF1B6E stable (link 0058, resume=yield_cont,
    pri 2, count steady); world X `FF1B84` (guest `pc=00279C`) walks ~1.5px/frame
    under P2 LEFT (range >= 32); B-jump visible airborne in captures; companion
    sprite renders (placeholder art). OFF: no patch/hook => census + f13000 hash
    unchanged. Boot census with coop ON unchanged (companion needs 120 gameplay
    frames). P2-edge checks (coop-p2.input) unchanged.
  * BATTERY: s161 full-route ON hash-identity anchor RETIRED (coop ON in-level
    is now a MOD); replaced by single-level d2 checks
    engine-coop-companion-{spawned,nohalt,moves,done} on Win+Linux. Win TOTAL 55
    / 51 PASS / 4 FAIL (hybrid-us-census-off/ws-on, hybrid-eu-f2024-off/ws-on =
    pre-existing drift, unchanged); Linux TOTAL 41 / 41 PASS / 0 FAIL. OFF hash
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C both.
  * TOOLING: s163-asm68k.py (SELFTEST against verified encodings), s163-coop-cave.asm,
    coop-companion-stable.input; probes captures-us/coopd2* (gitignored).
  * => Next: M7d d3 (companion interaction: hit-target registration, damage/
    death/respawn), d4 (camera leash + resource policy + level-transition
    re-spawn), d5 (ship: PLAY.txt, EU parity decision, public v0.7.0). Still
    open: hybrid drift bisect (Next Work 8), raster-phase hardening (Next Work
    9), F-001 after M7, user re-tests (v0.6.0 labels, F-007).
- **Session 164 (2026-12-09): M7d d3 companion interaction. d3a field inits
  landed; positive damage proof BLOCKED by a measured contact-destroy
  behavior. RE question open: what routes companion contact through the
  damage pipeline vs. the destroy utility. (s165 correction: the heading's
  "IN PROGRESS — checkpoint" is stale — d3a committed 96bbc72.)**
  * d3a (carried from the prior s164 work segment; s165 correction:
    "uncommitted" is stale — committed 96bbc72): cave spawn
    section now writes ctx+`$2C`=1 (hit-category bit0 — gate `$003A2E` ANDs
    victim.`$2C` against the attack mask) and ctx+`$30`=5 (intended health;
    hit handler `$003744` does SUB.W D0,`$30(A0)`). Verified behaviorally:
    probe `s164-d3-hit.input` gate `WAIT_RAM16 FF1B9E 0x0005` passes =>
    health init lands. NOTE: health=5 is OUT of the documented cape-counter
    range (2=red/1=yellow/3=flicker/0=death, RAM_MAP s75/s150) — moot until a
    non-fatal damage source exists, but flagged for the d3 RE pass.
  * MEASURED (OBJ-TL taps `1B9E,1B84`; logs `.qwen/tmp/s164-d3-hit*.log`,
    `captures-us/s164ctl2*`, `captures-us/s164v5*`):
    - CONTROL: `coop-companion-stable.input` verbatim, `--capture-to 7600` =>
      CLEAN (RUN_DONE). The battery's 6900-frame window simply ended before
      the probe trigger points; the wipe is NOT time-based.
    - DISCRIMINATOR v5 (`tools/s164-d3-hit-v5.input`): stable prefix + single
      safe nudge `FF1B84`=`$0060` (on-screen, no hazards) + capture 7600 =>
      CLEAN (RUN_DONE frames=7601). Harness worldX writes per se are safe.
    - v4 (thorn nudge `FF1B84`=`$0300`, mid-thorn band): zero-fill => HALT
      PC=$000000. (s165 correction: "wipe f6866, 2 frames after the nudge at
      f6864" is only half supported — f6866 IS a real `pc=$0032F6` wipe tap in
      `s164-d3-hit5.log`, but NO nudge tap exists at f6864 (the tap stream
      records guest writes; harness pokes are invisible), and hit4's (the
      health=5-gate tap run) only wipe is f6890; hit2/hit3 wiped at f6468.
      The guest integration rewrites `FF1B84`=`$38` every ~2 frames
      (pc=`$00279C`), so `$0300` never survives as a guest write. Thorn
      contact is INFERENCE from discrimination (v4-type wipes / v5 safe-nudge
      CLEAN / control CLEAN), not a tapped in-band position.)
    - v3 (prior segment, P1 walks into companion): zero-fill ~3 frames after
      spawn => HALT.
    - NO `FF1B9E` write with `0<v<5` ever precedes the zero-fill in any probe:
      the `$003744` damage pipeline NEVER runs for the companion. Contact =
      instant destroy; ctx+`$4` (resume)=0 => dispatcher `$0031B2` tail-JMP
      PC=0 => HALT.
  * RE FINDING: `$0032D8` = destroy/zero-fill utility (reads base pointer from
    ctx+`$4E`, zero-fills a range; the `$0032F6` loop is its body). US =
    interp-only (no codegen label in US generated C; EU part08.c has it).
    Called from `$014CB6` (near level-transition code, `$014CA4` writes
    mode=1). The s163 "field-entry arena wipe" trigger phrasing is SUPERSEDED
    (RAM_MAP corrected): the wipe is CONTACT-triggered; the 120-frame
    stability gate itself remains valid (commit-time churn was real).
  * OPEN (d3 next): the companion lacks whatever the player/enemies have to
    route contact through `$003744` (damage + invuln) instead of `$0032D8`
    (destroy). Candidates: collision type ctx+`$2E` — s165: REFUTED by this
    entry's own cave-asm correction + disasm (gate `$3A2E` reads victim
    ctx+`$2C`; no hit-path read of +`$2E` was ever shown), plus invuln/damage
    flags, hazard classification, and the missing `$FF225A` hit-target
    registration (create aimed the companion's type slot at the companion,
    then the cave restored P1's entry — the companion sits in NO slot).
    Approaches: (a) find a non-fatal hit source that
    goes gate `$003A2E` => `$003744`; (b) complete the companion ctx fields so
    the destroy path takes a normal branch (more RE); (c) re-stage d3: prove
    hit-target registration (gate scan finds the companion) separately from
    durability (d3b).
  * TOOLING: `tools/s164-d3-hit.input` (v4 thorn-nudge probe, header corrected
    this session), `tools/s164-d3-hit-v5.input` (safe-nudge discriminator).
  * BATTERY (d3a cave-word change): Win TOTAL 55 / 51 PASS / 4 FAIL — the 4
    are the pre-existing hybrid drift checks (Next Work 8), unchanged; all
    d2/d3 companion checks PASS. Linux (fresh build-linux) 41/41 ALL PASS.
    OFF f13000 hash
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT
    (Win). Logs: `captures-us/battery-win-s164.log` + WSL
    `/tmp/battery-linux-s164.log`.
  * => Next: d3 RE pass — decide approach (a)/(b)/(c) above after reading the
    `$003744` handler + hazard-contact classification; then d3b (death/
    respawn), d4 (camera + transitions), d5 (ship). (s165 correction: "d3a
    commit rides with the first verified d3 increment" is stale — d3a is
    committed, 96bbc72.)
- **Session 165 (2026-12-16): M7d d3 — the s164 "contact = instant destroy"
  is fully attributed and FIXED: it was the guest's camera-cull → def-resume
  reload → stray-control destroy tail, not a contact damage/destroy event.
  Cave now pins the companion (ctx+$8 bit6); probe CLEAN 9001 frames.
  Positive damage proof still BLOCKED (d3b): the yield stub never processes
  guest hits — `$3744` lives in the object's own def code.**
  * DOCS HYGIENE FIRST (s164 verdict items): corrected the stale "IN PROGRESS —
    checkpoint" heading, the "uncommitted" d3a wording (96bbc72), and the
    unreproducible f6864 "nudge tap" citation in SESSIONS/RAM_MAP/ROADMAP and
    both s164-d3-hit*.input headers; ctx+$2E "collision type" marked
    unverified (gate `$3A2E` reads +`$2C`); "zero-fill 2 frames later" marked
    unsupported. All corrections carry "(s165 correction: …)" markers.
  * ATTRIBUTION CHAIN (all measured this session, US interp; tools:
    `s165-m68k.py` capstone disasm/callers/scan/words + OBJ-TL taps +
    env-gated `GENESIS_COOP_DESTROY_TRACE` DESTROY/FILL-TRACE hooks at
    `$32D8`/`$32F6`):
    1. The fatal `$32D8` run on the companion WAS caught by the hook —
       `[DESTROY-TRACE] caller=$00A486 a4=$FF1B6E resume=007F72 h3E=0000
       h4E=$000000` (the s165 run-2 ":COMPANION" filter keyed on resume==yield
       and missed it because resume was already corrupted — filter lesson).
    2. `$00A486` = `jsr $32D8; jmp $3450` — the guest's standard object
       destroy tail (claim release + free).
    3. `$32D8` decoded: base = `FF02BC + 2·ctx+$3E − $262`, count =
       `[ctx+$4E−2] − 1`, body = the `$32F6` zero-fill loop. With the
       bare-create ctx+$3E/$4E=0 the count comes from a WRAPPED `[$FFFFFE]`
       read ⇒ ~1.3M words ⇒ ~2.6MB sweep from base `FF005A` ⇒ arena wipe
       (taps: the fill zeroes FF1B72/1BAC/1BBC — resume/$3E/$4E — and the
       companion ctx) ⇒ HALT PC=0. NOTE: dbra can never run zero iterations
       (count 0 ⇒ 65536) — any future claim-init must pick count ≥ 1.
    4. Resume corruption: the camera-cull sweep `$305E` (per-object, view box
       `FF0222`-`FF0228`, margins ctx+$28/$2A) reloads resume for any object
       with ctx+$8 bit6 CLEAR outside the view: `$0030B8 bsr $30D2` →
       `$0030DA move.l $3848[ctx+$E·4],$4(a4)`. The companion's ctx+$E is
       create-flag garbage ⇒ def-table read lands in the string table ⇒
       resume = `$007F72` (DATA word; tapped at f=6864, pc=$0030DA).
    5. Dispatcher JMPs to `$7F72` ⇒ string data executes as code ⇒ stray
       control reaches the `$A486` destroy tail ⇒ the chain of 3. Contact
       timing correlation survives as inference (companion knocked out of the
       view — candidate: hit impulse; not separately proven).
  * FIX: cave spawn now sets ctx+$8 bit6 (`ORI.W #$0040,(8,A4)` — the guest's
    own cull-skip switch, `$306E and.w $8(a4),d0; bne skip`). Cave grew to
    198 B / 99 words (SELFTEST PASS); yield stub moved `$0300F4/$0300FA` →
    `$0300FA/$030100`; `COOP_YIELD_PC/CONT` updated in lockstep. The field-diff
    dump (`GENESIS_COOP_DUMP`, player FF1A0E vs companion FF1B6E) shows the
    remaining bare-create gaps (+$2E `FFFF` vs `0014`, +$3E/$4E/$50 claim
    ptrs 0, tail +$58..$5E garbage, +$8 `0000` vs `0001`) — all latent now
    that cull skips the companion; revisit in d3b if damage/death needs them.
  * EVIDENCE (`.qwen/tmp/s165-fix-probe.log`, v4 thorn probe + taps
    1B9E/1B84/1B72 + DESTROY_TRACE): NO HALT, `[DONE] 9001 frames`; companion
    ctx FF1B6E; health FF1B9E = 5 (cave init, pc=$0300F2, f=6465) and NEVER
    written again (no `0<v<5` — damage still unprocessed, as expected for the
    yield stub); resume yields `$030100` via `$31E0` every 2 frames (2537
    yields through f8999); worldX integrated by `$279C` through f8999; only
    the 6 legit `$32D8` fills (boot + `$00DF0A` despawns), zero companion
    destroys. Pre-fix logs: s165-destroy-trace{,2,3,4}.log (attribution),
    s165-coop-dump{,2}.log (field diff; HALT reproduced).
  * BATTERY: Win TOTAL 55 / 51 PASS / 4 FAIL — the 4 are the pre-existing
    hybrid drift checks (Next Work 8), unchanged; all companion + P2 checks
    PASS with the new cull-pin cave words (companion-worldX range 96 ≥ 32);
    OFF f13000 hash
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT.
    Linux (fresh build-linux) 41/41 ALL PASS. Logs: Win background-shell
    output + WSL `/tmp/battery-linux-s165.log`.
  * TOOLING: `tools/s165-m68k.py` (capstone m68k dis/callers/scan/words for
    the US ROM; binutils has no m68k target on this host); `GENESIS_COOP_
    DESTROY_TRACE=1` + `GENESIS_COOP_DUMP=1` diagnostic knobs (inert by
    default; hook sites gated on coop ON + env). Logs/captures gitignored.
  * => Next: d3b — decide the damage-reaction design (host-side decrement +
    invuln flicker in the coop frame hook vs. resume = player def code so the
    guest's own `$3744`/death path runs — the latter conflicts with host
    impulse injection and would mirror P1 input, so host-side is the
    candidate), then d4 (camera + transitions), d5 (ship). Still open:
    hybrid drift bisect (Next Work 8), raster-phase hardening (Next Work 9),
    F-001 after M7, user re-tests (v0.6.0 labels, F-007).
- **Session 166 (2026-12-17): M7d d3b — host-side damage reaction (Option A,
  user-approved) IMPLEMENTED and PROVEN: the companion takes contact damage
  (natural hit 5→4, threat identified), blinks through invulnerability, KOs at
  0 and respawns beside the player. The guest hit system is confirmed
  P1-addressed end-to-end (gate `$3A2E` hardcodes `$FF1A0E`; victims come from
  the per-type slot table `FF225A[type*4]`; 122 gate callers = enemy attack
  sites), so no guest-code path can hit the companion without invasive
  gate/attacker edits — the s165 d3b design question is CLOSED (Option A).**
  * DESIGN (user decision, Option A): host-side reaction in the coop frame
    hook — NOT resume=player-def-code (would mirror P1 input and conflict with
    host impulse injection; and the guest hit system is P1-only anyway).
    Threat classifier uses the guest's own aliveness/hittability signals: live
    chain block (link bit15 clear), ≠ P1 (`$FF1A0E`) and ≠ companion, cat
    (+`$2C`) != 0 (the mask `$3A2E` ANDs against the attack mask), hp (+`$30`)
    > 0. Spawn-dump dataset: enemy 004E (cat 0200, hp 3) qualifies; the
    FFFF/cat0080 trigger pair (hp 0) and cat=0 pickups are excluded by the
    guest's own semantics — no type taxonomy needed for v1. Geometry =
    center-to-center Chebyshev <= 28px, NOT box overlap: boxes are
    integration-updated (s163 RE) but the d2 floor clamp floats the companion
    ~8px above enemy ground (spawn dump: companion feet `$F8` vs ground
    `$100`, centers 25px apart — dy=25 needs the margin); 28px ≈ guest box
    edges (enemy wx±$10, companion wx±$9).
  * IMPLEMENTATION (`boogerman_coop.c`): frame hook scans the chain per hook
    call; hit = health −1 (ctx+`$30`, tap `FF1B9E`) + invuln 64 hook calls —
    the guest's own hurt-invuln length (`$FF0248`=`$40` @ `$00A06A`/`$00A07E`,
    re-verified by disasm this session; NOTE the guest counts per FRAME while
    the host counts per `$776` hook call (~every 2 frames measured) ⇒
    effective ~2.1s vs guest ~1.07s — v1 feel item). Render hook: invuln
    flicker = SAT-insert skip on bit-1 parity (2-frame blink); KO = blackout.
    KO at hp 0 → 90 hook calls → respawn beside player (X−16, player Y), hp 5,
    invuln 64. No life cost (v1; lives stay the party-shared resource). The
    host NEVER calls guest destroy (`$2F38`/`$32D8` hazard). Known v1 edge:
    P1's own projectiles (chain objects with cat/hp) count as threats —
    friendly fire until a type taxonomy says otherwise; user feedback decides.
  * PROOF (`tools/s166-d3b-damage.input`, capture 7200; logs
    `.qwen/tmp/s166-dmg.log` + `captures-us/s166dmg/`): stable prefix (NO
    walk) + spawn gate + worldX sweep `$B0..$188` ×24f + health poke→1 +
    sweep. ctx f6467; NATURAL hit f6593: `threat=$FF1A66 type=004E cat=0200
    hp=4` — 0<hp<5 ⇒ the s164 "damage pipeline never fires for the companion"
    blocker is RESOLVED (the guest never will; the host does). The enemy
    closed on the stationary companion at spawn (no pokes involved).
    Re-contact at fc+72 (invuln 64 + 8 reacquire); hp poke f6735 → hit f6737
    hp=0 → KO → respawn f6917 = +90 EXACT. RUN_DONE 7201, no HALT. Guest
    OBJ-TL taps `1B9E`: written exactly ONCE post-spawn (cave init f6465
    pc=`$0300F2`) ⇒ the host is the sole health writer. Two runs identical
    (deterministic inputs).
  * RE/dataset (chain dumps, `GENESIS_COOP_DUMP`): object box fields
    +`$20`/+$`22`/+$`24`/+$`26` = ABSOLUTE X0/X1/Y0/Y1 bounds (player wx±~$C,
    wy−$18/+$18, feet ~$100; RAM_MAP current-truth updated). Field entry
    double-wipes at f6064/f6241 (`$2F4A`); the first create attempt FAILS
    (f6307 carve, no hp init) and the second succeeds (f6465). `$776` hook
    fires ~every 2 frames (fc ≠ frames; hit spacing consistent across runs).
    RETRACTED (this session's earlier mid-run attribution, SUPERSEDED):
    "arena-kill `$2F38` fires at f2409/f2903 killing the companion slot" —
    those taps are BOOT-CHURN (pre-spawn f6465) and cannot kill a companion
    that does not exist yet; the beat run's companion survived to capture end
    (heartbeats through fc=1002 ≈ f8471, ctx-lost never fired), and the late
    `FF1B84`=`$38` writes are `$279C` integration on the LIVE companion —
    the stable script's LEFT walk overshoots the spawn and pins it at the
    level-left edge ($38 boundary = inference), not slot reuse. No unexplained
    mid-run companion loss exists; cross-transition lifecycle stays a d4 item.
  * BATTERY: +4 gated checks per platform (damage-hit / ko-respawn / nohalt /
    done) over the probe in `regression-win.ps1` + `regression-linux.sh`.
    Win TOTAL 59 / 55 PASS / 4 FAIL — the 4 are the pre-existing hybrid drift
    checks (Next Work 8), unchanged. Linux (fresh build-linux) 45/45 ALL PASS.
    OFF f13000 hash
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT
    (Win). Logs: `.qwen/tmp/battery-{win,linux}-s166.log` +
    `build-linux-s166.log`.
  * TOOLING: `tools/s166-d3b-damage.input` (damage/KO/respawn probe); `[COOP]`
    log lines carry `f=` (runner `g_frame_count`) for tap correlation;
    repeating chain dumps + heartbeat + ctx-lost detector (`GENESIS_COOP_DUMP`,
    inert by default) from the d3b RE pass.
  * => Next: d4 — camera leash + level-transition companion lifecycle
    (re-spawn across the guest's arena churn; the field-entry double-wipe
    pattern), then d5 (ship). Still open: hybrid drift bisect (Next Work 8),
    raster-phase hardening (Next Work 9), F-001 after M7, user play-test of
    the damage feel (invuln length, friendly-fire edge, 28px range).
- **Session 167 (2026-12-17): co-op PLAY-TEST feedback triage (DOCS ONLY, no
  code/build/battery). The user played COMPANION mode and reported three
  items; both open questions answered from the code: the icon-like companion
  look is the INTENTIONAL s163 placeholder art, and the missing platform
  collision is UNIMPLEMENTED as scoped (d2 floor clamp = config spawn Y
  `FF0A5A`). Logged F-008 (art) + F-009 (collision); d4 restaged: tile
  collision + dedicated art first, then camera leash + transition lifecycle.
  Index lines backfilled s164–s166 (pre-existing gap: full entries existed
  without index lines).**
  * USER REPORT (2026-12-17, playable build, US, PC): (1) "Companion
    character model looks the same as an icon near number of lives, and not
    like main character model. Is it intentional temporary placeholder or a
    bug?" (2) movement + jumps seem to work, but "smaller model makes it not
    obvious" how they differ from P1. (3) "Collisions for companion are not
    working (jump on the branch at the very beginning of the level). As far
    as I know it is not implemented yet, right?"
  * ANSWER (1) = intentional placeholder, not a bug: `boogerman_coop_render()`
    self-calibrates size + pattern from the first live guest SAT sprite (s163
    "placeholder sprite art (self-calibrated)"), so the companion draws as
    that borrowed small tile (user reads it as the lives icon); no animation,
    no dedicated art (s163 explicitly deferred "dedicated art" to d3/d4).
    => F-008.
  * ANSWER (3) = correct, unimplemented: `boogerman_coop_frame()` walks the
    companion on an invisible floor at the config spawn Y (`FF0A5A`) with
    fixed gravity (+$0040/frame) and jump impulse (−$0500); platforms,
    branches and slopes are not detected (the floor clamp comment says "no
    tile collision in the d2 prototype; that is d3/d4"; d3 shipped damage
    first). => F-009.
  * ANSWER (2): movement/jump are host-side impulses folded by the guest
    integrator (`$0026D4`/`$002752`) — there is no animation/attack/boost
    differentiation from P1 yet; flick/attack was explicitly deferred in s163.
  * ACTIONS: FEEDBACK F-008/F-009 (status confirmed; fix slots in ROADMAP
    3d d4); ROADMAP M7 state bumped to s167 + d4 restaged IN ORDER:
    (1) tile collision (RE candidates from RAM_MAP notes: ground clamp
    `0045F4`/`004600`, solid-platform top `0027D8`, map ptrs `FF0A7A`/
    `FF0A38` + tile-attr mask `4000` @ `45E8`/`45F0`), (2) dedicated art,
    (3) camera leash + resources, (4) transition lifecycle. No code change =>
    no build, no battery, no make-playable (s162 precedent).
  * => Next: d4(1) companion tile collision (F-009) — the top playability
    gap; then dedicated art (F-008), camera leash, transition lifecycle, d5
    (ship). Still open: hybrid drift bisect (Next Work 8), raster-phase
    hardening (Next Work 9), F-001 after M7, v1 damage-feel tuning (invuln
    ~2.1s, friendly-fire, 28px) pending further play-test.
- **Session 168 (2026-12-17): M7d d4(1) companion TILE COLLISION (F-009) —
  the cave's yield_cont now JSRs the guest's own ground clamp $00453E and the
  host floor physics were rebuilt around the clamp-zeroed vy. Probe-proven:
  settle at the TRUE per-X surface (spawn wy $E0->$E8; d2's invisible floor
  floated 8px high), staircase climb (map cols 36-43) onto the row-12
  platform (wy ramps $E8->$A8 from col 36, platform walk to X $2E1+), jump
  apex $B3 landing back on the surface; battery +7 checks/platform Win 66/62
  PASS (4 pre-existing hybrid drift, Next Work 8) + Linux 52/52 ALL PASS;
  OFF f13000 hash EXACT both platforms; playable/ refreshed.**
  * RE (guest ground clamp, US): $00453E — col=(X>>4)*2, row=Y1>>4 (Y1=ctx
    +$26 feet); map base $FF0A38 (abs long = $FF3872), row width $FF06C4
    (=682B), rows $FF0A7A (=21); tile word at base+row*width+col*2, solid =
    (tile & $FC00) >= $4000; scans rows r0-1..r0 ONLY; surface = (r+1)*16-h;
    d3=surface-Y1<0 => +d3 to $24(y0)/$18(wy)/$26(y1)/$1E(dy), zero $38(vy),
    return 1. $004744 = type-6 ride pre-check at entry (dy<0 -> $3F5A
    chain-walk; dy==0 -> $47EE return-0 safe skip; ride found -> push up +
    zero vy + return 1 @ $47C8). $004612 = bottom clamp (no direct callers);
    $004622/$00462A = mask variants. Dispatcher $0031B2 tail-JMPs ctx+4 with
    a4=ctx and $00453E preserves a4 => the cave can call the clamp against
    the companion ctx (RAM_MAP current-truth row added).
  * DESIGN (cave, not host formula): yield_cont grows +6B — JSR $00453E +
    BRA.S yield (cave 198->204B/102 words; COOP_YIELD_PC/CONT unchanged, so
    host ctx-detection + spawn-scan stay valid; `tools/s163-coop-cave.asm`
    regenerated via s163-asm68k.py). Host: FF0A5A fixed-floor clamp REMOVED;
    per hook pokes +$1E(dy)=0 ($4744 safe skip) + $26(y1)=wy+$18 (fresh
    feet); vy0==0 (clamp-zeroed) gates the jump (-$500); gravity +$40 always
    (ledge walks must fall), cap $600 (2-row scan anti-tunnel).
  * H-TABLE MYSTERY (OPEN residual — documented, not papered over): h =
    word[$F58+idx], idx=(((tile>>10)-$10)&$1F)<<5+((X&$F)<<1); static decode
    for spawn tile C043/X=$80 gives h=$23=35 => surface $ED, runtime rests
    y1=$100 (effective h=16; word[$F62]=$0010 matches). $F58 holds 14-byte
    records [0023][2000][0000][VAR1][VAR2][0010][0020], not a height array;
    table static (no OBJ-TL writes f2061-f7099); probed mask polarity, col/
    row math, dump offsets, tile identity, animation, byte-vs-word, re-disasm
    from $45B8 — unresolved. RESOLUTION BY DESIGN: the cave calls the guest's
    own $00453E; nothing host-side replicates the formula.
  * PROOF (`tools/s168-coop-collision.input`, capture 8300; logs
    `captures-us/s168/probe-col.log` + `probe-col2.log`): settle wy $E0->$E8
    (~16 hooks; standing churn $E8/$E9 = guest-native 1px sink+restore);
    walk $98->$11F; jump apex wy $B3 (53px rise) -> lands $E8; PHASE 3
    staircase: wy ramps $E8->$A8 from f7571 at col 36 (X $240, the CD9B
    row-15 step) and the companion walks the row-12 platform (surface $C0 ->
    wy $A8) to X $2E1+; damage hits still fire (enemy 004E; HP pokes held 4,
    no KO confound); no HALT; RUN_DONE 8301. Battery wy-tap stats Win ==
    Linux EXACT (rest-e8 505, rest-a8 282, max $ED, min $00 spawn).
  * BATTERY: +7 gated checks/platform (spawned/settles/jumps/climbs/nofall/
    nohalt/done; ANCHORS s168 block). Win TOTAL 66 / 62 PASS / 4 FAIL — the
    4 are the pre-existing hybrid drift (Next Work 8), unchanged. Linux
    (fresh build-linux) 52/52 ALL PASS. OFF: Win engine-off-byte-identical
    PASS + Linux f13000 hash
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT.
    s163 moves (range 96) + s166 damage (hit/KO-respawn) still PASS at the
    new landing height (enemy dy 17 <= 28).
  * PITFALLS: (1) cmd `echo mode = 1>>file` — `1>>` parses as a HANDLE
    redirect and silently drops the `1` (first probe ran with an empty coop
    value; zero [COOP] lines). Use write_file / PS Set-Content. (2) PS 5.1
    `> log` writes UTF-16 — findstr/python can't grep it; Select-String can
    (scratch parsers needed encoding='utf-16'). (3) PS 5.1 `'{0,4:X}' -f
    $var` inside a battery double-quoted string threw a context-dependent
    "Format specifier was invalid" (runs 1-3) though the identical line
    works standalone with correct values (in-battery DBG: wmin=0 wmax=237) —
    replaced with plain decimal interpolation; the CHECKS were always
    computed from real values (cross-verified against an independent python
    parse of the same capture). (4) A one-shot "grounded" stderr log spammed
    ~180 lines (vy churn re-arms it; the apex vy0==0 false-positives) —
    removed before any battery ran it; the wy taps are the evidence.
  * TOOLING: `tools/s168-coop-collision.input` (settle/walk/jump/staircase
    probe with HP pokes); battery s168 sections (Win+Linux); ANCHORS s168
    block; scratch parsers `.qwen/tmp/s168-*.py`.
  * => Next: d4(2) dedicated art (F-008), then camera leash + resources
    (d4-3), transition lifecycle (d4-4), d5 (ship). Residuals from this
    session: the 53px jump cannot reach the row-10/11 branch TOPS (~80px up;
    guest-player jump parity not RE'd — the user's literal "jump on the
    branch" repro now respects terrain but branch-top landings still need a
    jump-height decision), ledge falls have no bottom-kill, h-table mystery
    open. Still open: hybrid drift bisect (Next Work 8), raster-phase
    hardening (Next Work 9), F-001 after M7, v1 damage-feel tuning pending
    play-test.
- **Session 169 (2026-12-18): M7d d4(2) companion DEDICATED ART (F-008) —
  the render hook clones the PLAYER's own live SAT entries into the unused
  slots 76-79 (translated by the companion-player world delta), so the
  companion draws as Boogerman with P1's current animation frame instead of
  the borrowed HUD tile. Tail PNG: two Boogermans. Battery +3 checks/platform
  Win 69/65 (4 pre-existing hybrid drift, Next Work 8) + Linux 55/55 ALL
  PASS; OFF f13000 hash EXACT both; playable/ refreshed.**
  * USER REPORT (2026-12-18, playable build, US, PC): "Collisions are seem to
    be working. I see damage blinking effect but I can't say anything about
    'damage-feel' until proper character model and animations got
    implemented." => F-009 USER-CONFIRMED; F-008 note: damage-feel tuning
    (invuln ~2.1s, friendly-fire, 28px) stays deferred by the user until
    model+animations are re-tested; the s166 invuln flicker is field-visible.
  * RE (dump-diff, `tools/s169-sat-probe.input` -> captures-us/s169/sat-
    {idle,jump,walk}.bin, parser .qwen/tmp/s169-satdiff.py): the player
    uploader writes SAT entries 21-28; the LIVE subset is the current pose
    (stand/walk/jump all 21-24, patterns 0531/0541/0549/054D-054B; 25-28
    parked reserves Y=$0180). Identification: walk dump shifts 21-24 +51
    together WITH the camera (screen-anchored cluster) while HUD/enemies
    differ; jump dump re-poses the same four (limb splay). Entry 76 borrowed
    entry 0's pattern 86DF = the HUD lives-icon tile (F-008 icon confirmed at
    the pixel level); entry 76 read Y=$0180 in the idle dump = a flicker-skip
    frame (the render hook skips the insert while s_invuln&2), the jump dump
    caught it live at Y=$0110. Clone slots 76-79 unused by the guest (parked,
    pattern 0, never in the builder chain).
  * DESIGN (clone, not new art): screen = world - cam + bias is
    translation-invariant => clone_i = P_i + (comp - player) world delta
    re-poses the companion with the player's exact frame; word1/word2 copied
    verbatim (size + flip + pose tiles follow); live subset filtered at clone
    time (pose-following), capped at 4 (slots 76-79); sub-chain 76->..->0
    appended at the builder chain tail with the s163 self-loop guard. No
    per-sprite offsets, no ROM-derived art committed (public-safe: the guest's
    own VRAM tiles at runtime).
  * PROOF: `[COOP-ART] n=4 match=1 dwx=24 dwy=-8` IDENTICAL Win and Linux
    (one-shot read-back self-check under GENESIS_COOP_ART_CHECK); tail PNG
    captures-us/s169/frame_000001.png shows two Boogermans side by side
    (companion mirrors P1's pose). Battery +3 checks/platform (art-clones/
    nohalt/done; ANCHORS s169 block). Win TOTAL 69 / 65 PASS / 4 FAIL — the 4
    are the pre-existing hybrid drift (Next Work 8), unchanged. Linux 55/55
    ALL PASS. OFF: Win engine-off-byte-identical PASS + hash
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT
    Win AND Linux.
  * RESIDUALS: the 21-28 uploader range is proven on the level-1 field only
    (single-level d-stage scope); the companion mirrors P1's animation frame
    rather than driving its own animation state (walk/jump frames keyed to
    companion motion = later stage); poses that use parked slots 25-28 clone
    correctly (live filter) but a pose using entries outside 21-28 would miss.
  * PITFALLS: (1) a config write_file and the engine launch that reads it were
    issued in the SAME parallel tool block — the first probe ran with coop OFF
    (no settings.ini yet) and blocked on the hp gate; sequence config writes
    before dependent runs. (2) `findstr | more` hangs the tool shell (pager).
    (3) capture-to must exceed the last dump frame (the walk dump at ~f6924
    missed a 6900 tail). (4) WSL python needs /mnt/s paths + os.path.join
    (the .input's Windows-absolute dump paths are runner-side literals).
    (5) DUMP_RAM = the whole 64KB work window (offset = addr - $FF0000); its
    frame boundary can sit between the guest builder and the $000782 hook.
  * TOOLING: `tools/s169-sat-probe.input` (RE dumps), `tools/s169-coop-art.input`
    (art probe + gate); battery s169 sections (Win+Linux); ANCHORS s169 block;
    RAM_MAP s169 section; parser .qwen/tmp/s169-satdiff.py (scratch).
  * => Next: d4(3) camera leash + resource policy (lives/throws/burps/score
    stay global; health per-object; camera $FF0698 leash), then d4(4)
    transition lifecycle, d5 (ship: EU parity decision, public v0.7.0).
    Still open: hybrid drift bisect (Next Work 8), raster-phase hardening
    (Next Work 9), F-001 after M7, v1 damage-feel tuning pending the user's
    model+animation re-test.
- **Session 170 (2026-12-19): M7d d4(3) companion CAMERA-WINDOW LEASH —
  the guest camera keeps following P1 and the s165 cull-pin keeps a lagging
  companion alive off-view; the host now clamps the companion's worldX into
  the visible window every frame, so it can never walk off-screen. RE-
  calibrated screen mapping G=$74 via SAT mirror dump-diff. Probe-proven:
  clamps=96 / viol=0 across all three phases; battery +5 checks/platform
  Win 74/70 PASS (4 pre-existing hybrid drift, Next Work 8) + Linux 60/60
  ALL PASS; OFF f13000 hash EXACT both; playable/ refreshed.**
  * USER REPORT (2026-12-19, playable build, US, PC): companion model
    confirmed same as main character (F-008 => USER-CONFIRMED); observed
    "animations are not implemented properly yet - they apply from P1
    controlls to both character models" => the s169 mirror design read as a
    bug; confirmed INTENTIONAL (s169 residual), filed F-010 with status.
    PLAY-public.txt CO-OP section rewritten from d1-era ("companion arrives
    in a later update") to the shipped behavior (walks/jumps on terrain,
    takes damage, leashes, mirrors P1's pose, shared resources, per-
    character health).
  * RE (camera + screen mapping, `tools/s170-camcal.input` -> cal-a dump-
    diff): the single camera is `$FF0698` (mirrors 06A0/06AC, clamps
    0017A0/00175E) and keeps following P1 alone; screenX = worldX - camX +
    G. G calibrated by dump-diff: the player pose tile (SAT 21) and the
    companion clone tile (SAT 76) give the IDENTICAL constant G=$74 — the
    s169 clone identity makes the companion's rendered position exactly
    worldX - camX + G, so the clamp is exact. The leash clamps worldX into
    [camX-$74+M-ws, camX-$74+320+ws-M], M=16, symmetric widescreen widening.
  * DESIGN (host-side clamp): inserted in `boogerman_coop_frame()` between
    the KO/respawn handling and P2 input processing — every non-KO gameplay
    frame the companion is dragged back into the window (hard-clamp chosen
    semantics; a shared/average camera is a separate later decision). X-only:
    Y stays with the guest (ground clamp s168; pit falls have no bottom-kill
    yet). Violation tracking counts out-of-window frames past a +-8px
    tolerance.
  * HOOK TIMING (measured): the `$000776` instruction_hook fires ~0.5x per
    guest frame (fc=601 <-> f=7665); the hook reads camX BEFORE the guest
    scroll phase, so the clamped companion trails the window by ~one scroll
    step (~3px) — tolerance +-8px absorbs it (viol=0 over 600 frames).
  * d4(4) HAZARD OBSERVED LIVE: first probe (no HP pokes) LOST the
    companion ctx at fc=438 — P1 died mid-sprint and the guest arena churn
    wiped the companion (chain dump: player respawned at spawn, companion
    block gone). This is the transition-lifecycle hazard d4(4) must handle;
    probe fixed with HP pokes every 60f for BOTH P1 ($FF1A3E) and companion
    ($FF1B9E) (a companion KO respawns beside P1 and confounds the window).
  * PROOF (`tools/s170-coop-leash.input`, capture 7800,
    GENESIS_COOP_LEASH_CHECK=1): `[COOP-LEASH] armed G=$74 M=16`; phases P1
    sprint right 240f (lag => clamped at the LEFT window edge, camera moves
    ~3px/f against the clamp), P2 walks right to catch up, P1 walks left
    (right-edge tracking); summaries `fc=301 f=7065 clamps=68 viol=0` then
    final `frames=600 clamps=96 viol=0`. IDENTICAL Win and Linux.
  * BATTERY: +5 gated checks/platform (leash-spawned/fired/clean/nohalt/done;
    ANCHORS s170 block). Win TOTAL 74 / 70 PASS / 4 FAIL — the 4 are the
    pre-existing hybrid drift (Next Work 8), unchanged. Linux 60/60 ALL PASS
    (fresh build-linux). OFF: Win engine-off-byte-identical PASS + hash
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT
    Win AND Linux. s168 collision checks all PASS with the s170 PHASE 3 fix.
  * PITFALLS: (1) calibration probe at capture-to 5600 produced no dumps —
    the spawn gate needs ~120 gameplay frames after ~6400 boot frames; use
    7000 (the proven s169 prefix length). (2) First leash probe viol=66 at
    +-4px — the ~3px scroll phase exceeded it; widened to +-8px => viol=0.
    (3) Win battery collision-climbs FAIL: s168 PHASE 3 had P1 idle, so the
    camera parked and the leash clamped the companion at the spawn window
    edge (rest-a8 measured 0) — PHASE 3 now walks P1 right IN SYNC (rest-a8
    = 60 after fix). (4) Linux leash checks FAIL "NONE": the WSL engine was
    stale (only the MSVC tree was rebuilt) — the battery wrapper now rebuilds
    build-linux/ first.
  * TOOLING: `tools/s170-camcal.input` (G calibration dumps),
    `tools/s170-coop-leash.input` (battery probe); battery s170 sections
    (Win+Linux); ANCHORS s170 block; RAM_MAP s170 section (G=$74, leash
    formula, hook timing, d4(4) hazard).
  * => Next: d4(4) transition lifecycle (the fc=438 arena-churn wipe is the
    concrete bug: P1 death must not destroy the companion; respawn/transition
    re-spawn rules to decide), then d5 (ship: EU parity decision, public
    v0.7.0). Still open: hybrid drift bisect (Next Work 8), raster-phase
    hardening (Next Work 9), F-001 after M7, v1 damage-feel tuning pending
    the user's model+animation re-test.
- **Session 171 (2026-12-19): Next Work REORDER (docs only) — companion-
  driven animation moves AHEAD of the transition lifecycle per user decision
  ("Let's put animation before lifecycle"). The s170 "=> Next: d4(4)
  transition lifecycle" pointer is SUPERSEDED: d4(4) is now companion-
  driven animation (F-010), lifecycle renumbered d4(5). No code/build/
  battery.**
  * F-010 status updated: companion-driven frames = the NEXT d4 stage
    (ahead of lifecycle). ROADMAP milestone + d4(3)/d4(4) cross-refs
    renumbered with reorder markers.
  * RE scope for the new d4(4): first determine whether the guest keeps an
    animation state / pose-slot mapping for the companion object (it was
    never drawn before s163), or whether the host must pick the companion's
    pose frames from its own motion state (stand/walk/jump/facing); then
    source the s169 clone from the companion's own pose tiles instead of
    P1's live entries. Proof shape: pose-switch evidence (companion jumps
    while P1 stands => companion jump frames, not P1's stand).
  * => Next: s172 = d4(4) animation RE + implementation; then d4(5)
    lifecycle (the fc=438 arena-churn wipe), then d5 (ship: EU parity
    decision, public v0.7.0). Still open: hybrid drift bisect (Next Work
    8), raster-phase hardening (Next Work 9), F-001 after M7, v1 damage-
    feel tuning pending the user's model+animation re-test.
- **Session 172 (2026-12-19): M7d d4(4) companion-driven animation (F-010) —
  RE: the guest keeps NO animation state for the companion; the host learns
  P1's renders into per-(state,facing) rings and drives the companion from
  its OWN motion state; INDEP proven first try (companion rise while P1
  stands); battery +6 checks/platform Win 80/76 PASS (4 pre-existing hybrid
  drift) + Linux 66/66 ALL PASS; OFF f13000 hash 85be2764 EXACT both; F-010
  fixed pending user re-test; playable/ refreshed.**
  * RE (`captures-us/s172/re-probe.log`, `tools/s172-coop-anim-re.input`):
    companion ctx `$FF1B6E` words = position/box/free-timer/velocity only —
    no animation/pose field exists and the guest materialises NO companion
    poses; the player's poses live in SAT entries 21-28 per (state, facing):
    05xx family = right, 0Dxx = left (tile families, not a flip bit); every
    pose animates (stand ~5 variants, walk ~12 frames using 5-6 entries —
    clipped to the 4-clone cap; 7-8-entry frames = hit scatter, filter
    2..6). Ground vy0 residuals <= $0100; host jump = vy0 -$0500 with
    gravity +$0040/hook => deterministic arc (apex ~12-17 hooks, landing
    ~30-34); the guest clamp zeroes vy0 on ground contact = landing signal.
  * Implementation (`boogerman_coop.c`): render-seam learning — snapshots
    tagged by P1's state (vy!=0 => rise/fall, dx => walk+face, else stand)
    into per-(state,facing) 8-slot LRU rings (dedupe by w2, camera-corrected
    cx = s.x + (wx-capWx) - (camX_now-capCamX)); the companion picks
    `(g_frame_count>>3) % rn` from its OWN motion state (frame-hook-tracked
    vy/dx; air = poked vy with a 24-hook apex guard + clamp-zeroed vy0
    landing; KO respawn resets); empty ring => the s169 live-mirror
    fallback; rings clear on gameplay-mode exit. `[COOP-ANIM]` state/INDEP/
    SUMMARY evidence lines.
  * Evidence: `tools/s172-coop-anim.input` (PHASE A teaches all 8 keys,
    PHASE B companion jumps while P1 stands): INDEP f=7489 (cmp-st=rise
    cmp-w2=0531 vs p1-st=stand p1-w2=0D31), SUMMARY keys=8, COOP-ART n=4
    match=1, RUN_DONE f7601, no HALT — Win AND Linux IDENTICAL (turbo
    determinism). Battery Win 80/76 PASS (4 pre-existing hybrid drift, Next
    Work 8) + Linux 66/66 ALL PASS; OFF f13000 hash 85be2764... EXACT both.
    F-010 status: fixed, pending user re-test.
  * Pitfalls: (1) first-cut air detection (vy<0 || vy>=$200) showed a
    "stand" blip at the jump apex (vy passes through [0,$200) near zero for
    ~1 hook) — fixed with the 24-hook apex guard + vy0==0 landing confirm;
    measured arc rise f7489 -> fall f7529 -> stand f7577, no blip.
    (2) The jump gate `vy0==0 && rising edge` is a 1-guest-frame pulse and
    the $000776 hook fires ~0.4-0.5x/frame => a single PRESS B is
    probabilistic (missed twice); the probe presses B 6x spaced 12f =>
    near-certain. (3) The CTX trace cap (500 hooks) expired before the jump,
    so the in-flight vy0 series was unavailable; the arc constants came from
    the poke values + probe transitions instead. (4) PowerShell Tee-Object
    truncated the battery log (PS 5.1 pipeline); the background-shell output
    file + the task notification are the authoritative record.
  * Tooling: `tools/s172-coop-anim-re.input` (RE dump) +
    `tools/s172-coop-anim.input` (battery probe); battery s172 sections
    (Win+Linux, 6 checks each); ANCHORS s172 block; RAM_MAP s172 section;
    parsers `.qwen/tmp/s172-*.py` (scratch); battery logs
    `.qwen/tmp/s172-battery-{win,linux}.log` (win log truncated, see
    pitfall 4).
  * => Next: d4(5) transition lifecycle (the fc=438 arena-churn wipe: P1
    death must not destroy the companion), then d5 (ship: EU parity
    decision, public v0.7.0). Still open: hybrid drift bisect (Next Work
    8), raster-phase hardening (Next Work 9), F-001 after M7, v1 damage-
    feel tuning pending the user's model+animation re-test (F-010 re-test
    included).
- **Session 173 (2026-12-19): F-011 recorded + Next Work reorder (docs only)
  — user play-test of the s172 build: companion animation broken (model
  shatters into pieces on every P2 action; P1 controls still affect the
  companion animation); user direction: record first, fix = the NEXT work
  item. No code/build/battery; supersedes the s172 "=> Next: d4(5)
  lifecycle" pointer.**
  * F-011 filed (FEEDBACK.md, status new) with the user's verbatim report +
    fix hypotheses (torn ring-snapshot reads at the render seam; clone
    slots 76-79 not cleared between poses with differing entry counts;
    ring-index jumps across different rn; P1-bleed = by-design ring
    learning vs a real state read — discriminating test: freeze P1 idle,
    act with P2 only). F-010 status updated: the s172 fix was probe-proven
    but the companion renders broken in play => the s132 markers-vs-play
    pattern; d4(4) stays probe-proven only.
  * ROADMAP: milestone Next line now d4(5) F-011 fix -> d4(6) lifecycle ->
    d5 ship; the d4 list renumbered (lifecycle (5)->(6), both stale
    cross-refs marked); the F-011 item carries diagnose-first scope + the
    requirement that headless markers alone are NOT sufficient for this
    class (shatter-catching battery check + user play re-test).
  * => Next: s174 = d4(5) F-011 diagnose + fix; then d4(6) lifecycle,
    then d5 (ship). Still open: hybrid drift bisect (Next Work 8),
    raster-phase hardening (Next Work 9), F-001 after M7.
- **Session 174 (2026-12-20): M7d d4(5) F-011 companion-render fix — torn
  pose-change learn captures + clip-to-4 pool (F-011 fixed pending user
  re-test)**
  * Diagnose (tools/s174-f011-repro.input + GENESIS_COOP_RE_TRACE and the
    GENESIS_COOP_NO_RING A/B): repro f7400 shatters with the ring path,
    BOTH characters intact with NO_RING => ring data culpable, insert/
    guest fine. [COOP-LEARN] traces show the torn sets at POSE-CHANGE
    frames: the guest builder is mid-update there (old-pose tiles not yet
    parked + new-pose tiles half written), so P1's slots 21-28 hold a
    mixed w2 set; the ring stored it faithfully and replayed it every
    8 frames = persistent jigsaw. The s172 clip-to-4 pool compounded it
    (5-7-tile walk frames stored as 4-tile subsets). Hypothesis 1 from
    s173 ("torn reads at the render seam") confirmed with that mechanism;
    clone-slot residue and ring-index jumps NOT factors.
  * Fix (native/engine/boogerman_coop.c): learn-time pose-stability gate —
    a snapshot is stored only when its w2 multiset equals the previous
    frame's for the same (state, facing) key (phase-change captures
    skipped; ring loses one sample per phase, keeps the cycle); clone pool
    4->8 (preferred 76-79 + guest-parked 36-75 overflow, re-chosen per
    insert) so 5-7-tile frames store/insert UNCLIPPED; [COOP-ART]
    read-back self-check made per-frame (was one-shot) = per-insert
    shatter-catcher (n == src + mirror read-back == source).
  * Evidence: repro-fix2 PNG f7375/f7400/f7525 render whole poses == the
    no-ring A/B control; 118 unclipped `n=5-7 src=5-7 match=1` ART lines;
    zero match=0; RUN_DONE 8001. Battery Win 82 checks 78 PASS (4
    pre-existing hybrid drift FAILs) + Linux 68/68 ALL PASS; OFF f13000
    hash 85be2764 EXACT both. +2 shatter-catcher checks/platform
    (src5-7 present + no match=0); ART gate pattern now includes src=.
    F-011 symptom 2 ("P1 controls still affect companion animation")
    documented BY DESIGN (rings learn ONLY from P1's renders; guest keeps
    no companion anim state; the pose pick follows the companion's OWN
    motion state) — user play re-test pending.
  * Pitfalls: (1) headless capture runs need SDL_RENDER_DRIVER=software —
    SDL_VIDEODRIVER=dummy alone has no render driver and SDL_CreateRenderer
    fails; (2) the first Linux battery run FAILed 3 checks on a STALE
    build-linux exe (old ART format without src=) — rebuild before the
    Linux battery; (3) leftover build/Release/settings.ini ([coop] mode=1)
    deleted before the Win battery.
  * => Next: d4(6) transition lifecycle (arena-churn wipe), then d5 (ship).
    Still open: hybrid drift bisect (Next Work 8), raster-phase hardening
    (Next Work 9), F-001 after M7, F-010/F-011 user re-tests.
- **Session 175 (2026-12-20): user re-test feedback recorded + Next Work
  user-gated animation trio (docs only)**
  * User play-test of the s174 build: (1) missing/scattered companion parts
    persist on jump/move/crouch (user clarification: "dock" = the crouch
    dodge pose, press-down bend-knees), slightly less fractured than s172
    => F-011 REOPENED; (2) the companion still repeats P1's animation on P1
    presses and the user REJECTS the "by design" label ("I did not agree
    with that") => F-012 filed: companion animation must be independent of
    P1 input, same Boogerman sprite acceptable; the F-011 by-design reading
    is withdrawn; (3) P2 always semi-transparent/blinking even idle =>
    F-013 filed (lower priority per user, fix required before the trio
    closes).
  * ROADMAP: USER GATE banner at the top of Next Work (animation trio
    before d4(6)/d5); d4(5) marked REOPENED with new items (5b) residual
    tear, (5c) companion-owned animation, (5d) transparency/blink.
    FEEDBACK: F-011 status REOPENED (s174 status kept as history), F-012/
    F-013 filed above it.
  * No code/build/battery this session (feedback + planning only, per user
    direction: "Feedback only for now. Don't start working on anything.").
  * => Next: s176 = the animation trio, diagnose-first order (5b) -> (5c)
    -> (5d); each closes with battery + user re-test per the gate.
- **Session 176 (2026-12-20): HARNESS §11 continuation-card rule (docs only)**
  * User approved codification after the compaction review (asked whether
    compaction was noticed / costly and whether protocol should adapt):
    new HARNESS §11 — per-session scratch continuation card at
    `.qwen/tmp/sNNN-continuation.md`, touched at state-changing moments
    (hypothesis flip, fix landed, battery launched/finished, commit, session
    end) with hypothesis + evidence pointers, exact commands + FULL env set,
    artifact paths and acceptance-PNG frame indices; read-first on resume,
    then re-verify load-bearing facts against disk. SESSIONS.md stays the
    durable committed log; the card is gitignored scratch.
  * The s175 "=> Next: s176 = animation trio" pointer is SUPERSEDED: the
    trio moves to s177 (s176 = this docs-only harness rule). The user gate
    (animation trio before d4(6)/d5) is unchanged.
  * No code/build/battery this session.
  * => Next: s177 = the animation trio, diagnose-first order (5b) -> (5c)
    -> (5d); each closes with battery + user re-test per the gate.
- **Session 177 (2026-12-20): M7d d4(5b/5c/5d) companion animation trio —
  USER GATE (F-011 residual / F-012 independence / F-013 blink)**
  * RE: F-013 root cause PROVEN (probe2 OBJ-TL): the guest object sweep
    func_004882 (park loop $0048CE-$0048DA, JSR $000796/$0007D6 — AFTER the
    $000782 render seam) re-parks every unused SAT entry's Y word to $0180
    every frame, clone slots included; the render hook hits ~0.5x/frame =>
    ~50% duty cycle = the constant blink/semi-transparency.
  * F-012 confirmed by construction: rings learn ONLY from P1 renders => P1
    input changes companion frames.
  * F-011 residual: renderer classifies crouch as stand (vy=0, dx=0);
    held-crouch frames pass the w2-multiset stability gate and enter the
    stand ring; 2-tile h0x05 tear fragments also enter. Open-field crouch
    probe (probe3): crouch = st0 n3 h0x20 vs stand cycle st0 n4 h0x18, sway
    h0x21, tear blends h0x28 (74 samples).
  * Fixes (engine): F-013 = $0048D6 instruction hook (park loop per-entry
    advance; A1 = $FF0000+slot*8 at hook time) -> boogerman_coop_unpark()
    restores the clone Y word at the park site itself, per entry, every frame
    (pool_last/pool_cy filled at insert; gated on the insert hide condition
    so flicker/KO still hide); $0048DE relink kept (idempotent, harmless).
    F-012 = per-key learn freeze COOP_ANIM_FREEZE_SEEN=240 attempts (s172
    probe teaches <240/key => battery ring content untouched; frozen ring =
    companion-owned data; pick stays on companion's own motion state).
    F-011 = COOP_ANIM_LEARN_MIN 2->3 + stand-key-only bbox-height continuity
    gate COOP_ANIM_GEO_GATE=0x07 vs last accepted height (rejects crouch
    0x20 + tears 0x28 + 2-tile 0x05, keeps sway 0x21; walk/rise/fall ungated
    — their bboxes vary within cycle).
  * Probe-harness traps (all hit): NO lockstep env for probes (stalls/
    watches-dog the engine boot); script must END with `EXIT 0`; NO PLAYER 2
    phase => no companion; companion does NOT auto-follow P1 (off-screen-left
    capture window fakes "companion missing"; SAT X word = screen X + ~112;
    bring-back 170f puts the companion ON screen).
  * Evidence: probe7 verify PNGs frame_000000 (stand) / 000001 (pose change)
    / 000010 (walk-cycle pose): companion opaque + whole + pose-cycling on
    consecutive frames => blink gone, ring alive. SAT dumps: sat-idle-s177.bin
    (clone slots live), sat-crouch-open.bin (stand ring clean during crouch
    hold; crouch n3 set absent). Battery Win: 82 checks, 78 PASS, 4 FAIL =
    the 4 pre-existing hybrid-drift FAILs; OFF f13000 hash 85BE2764...27978C
    EXACT; s172 anim section unbroken (keys=6>=5, art PASS, src5-7, no-miss)
    with freeze+gate. Battery Linux: 68/68 ALL PASS; OFF hash EXACT.
  * => Next: user play re-test of the trio; then d4(6)/d5.
- **Session 178 (2026-12-20): user re-test of the s177 trio — F-013 CLOSED,
  F-011/F-012 REOPENED (report + verification critique; docs only)**
  * User re-test, verbatim: (1) "Companion model appears not transparent
    like it was before." => F-013 CLOSED user-confirmed. (2) "Still does
    not play any animations on P2 actions crouch, move, jump (jump just
    moves model but without proper animation)." (3) "P1 animations still
    apply to P2 model."
  * Clarifying answers (asked same day): idle pose = P1's idle animation,
    "P2 just mimics it as well as other animations"; P1 mirror = SAME
    MOMENT; non-stand poses appear only when P1 did them => the companion
    is a same-moment LIVE MIRROR of P1 for every pose => in play-pattern
    the ring path is dead and the live-mirror fallback carries every key
    (the s177-documented residual became the observed behavior).
  * Verification critique (user: "Is there something wrong with
    verification method? You said it is fixed but it is not."): YES. s177
    evidence proved proxy properties only — no-blink PNGs, ring mechanics
    under scripted input, stand-ring cleanliness during crouch — plus one
    one-shot narrow INDEP event (companion airborne + P1 stand + tile sets
    differ). The F-012 acceptance test (P1 input must not change the
    companion's replay; pick on the companion's OWN motion state) was never
    encoded as a check, and nothing paired P2-action-driven pose change
    with P1-independence under play-pattern input. probe7's "pose cycling"
    looked right in stills without establishing what drove the cycle. The
    s132 markers-vs-play pattern recurred and the F-011/F-012 "fixed"
    claims exceeded the evidence; recorded here as a method defect, not a
    data error.
  * Decision: research-first before further ring patches (ROADMAP Next Work
    5e): (a) play-pattern probe to separate learn-gate rejection from
    pick-fallback; (b) RE the guest object-2 sprite path (object table
    FF0AAA / player ctx FF1A0E) — if the guest animates the companion
    object itself, retire the ring; (c) paired acceptance checks into the
    battery (HARNESS §3 s178 rule). REA MCP trial scoped into 5e (host
    Ghidra loads PE/DOS MZ only; raw .gen load unverified; engine-PE
    decompile + frida/rizin in scope; WSL objdump + rdb stay the baseline).
  * HARNESS §3 gains the s178 play-pattern acceptance rule.
  * No code/build/battery this session (report + docs only).
  * => Next: s179 = research-first 5e (probe + RE + acceptance checks),
    then implementation.
- **Session 179 (2026-12-21): s179 research-first 5e — ROOT CAUSE of the
  s178 re-test reproduced (ring starvation); guest keeps no pose bytes on
  object 2 (probes probe1/3/4 + ctx diff; no code)**
  * probe1 (tools/s179-playpattern.input, clean-hold P1 + P2 actions +
    RAM dumps): ring path HEALTHY — picker follows P2 (st=walk/rise/fall
    on P2 actions, src=learned, INDEP f=7997, SUMMARY keys=6). So the
    s178 mirror state is NOT inherent to the ring architecture.
  * probe3 (same + P1 death => arena churn): churn EXONERATED — post-churn
    rings still learn (f8847 rise/fall src=learned, keys=6 indep=52);
    coop_anim_clear resets every ring/gate/freeze static.
  * probe4 (CHAOTIC P1 from spawn, teach sweep removed = faithful play
    pattern): REPRO. keys=1->4 (stand family only); P2 walk => st=walk
    src=live; P2 jump => st=rise/fall src=live (= "jump just moves the
    model"); idle => frozen stand ring = P1 idle poses (= "mimics P1's
    idle animation"). All three s178 user observations reproduced.
  * ROOT CAUSE: coop_anim_learn increments s_ring_seen BEFORE the
    stability/geo gates, so the 240-attempt freeze budget counts REJECTED
    attempts; chaotic human-like input (face flips, direction changes)
    has a low stability-pass rate => walk/rise/fall keys freeze EMPTY
    early and freeze blocks re-learning => permanent live-mirror fallback.
    Clean-hold probes keep the pass rate high, which is why s177's probes
    and battery never saw it (the s132/s178 verification gap again).
  * 5e-b (guest object-2 pose path): ctx diff of $FF1B60-$FF1BC0 across
    P2 idle/walk/air/crouch dumps (s179-ctxdiff.py) shows position +
    persistent flags ONLY — no crouch-specific or walk-cycle pose bytes
    => the guest does NOT animate object 2; the ring path (fixed) stays
    the pose source; no architecture swap. Crouch has no ring key at all
    (4 states x 2 faces), so P2 crouch can never animate as-is.
  * REA trial: NOT taken — the decisive 5e-b evidence was a runtime RAM
    diff, not static RE; host Ghidra loads PE/MZ only (raw .gen unverified)
    and WSL objdump + rdb remain the approved baseline. Revisit REA only
    if engine-side tracing becomes necessary.
  * Fix direction for s180 (ring patch, gated): freeze budget counts
    ACCEPTED snapshots (and never freeze a ring with n<2); chaos-tolerant
    learn (stability gate vs last-accepted instead of last frame, or a
    2-frame tolerance); crouch key decision (P1-crouch-sourced ring vs
    documented limitation); chaotic-input acceptance checks into the
    battery per HARNESS §3 s178 rule (keys>=5 + src=learned on P2 actions
    after a chaotic phase).
  * No code/battery this session (research + docs + probe scripts).
  * => Next: s180 = the ring fix per the s179 direction + acceptance
    checks, then user re-test.
- **Session 180 (2026-12-21): s180 companion-animation ring fix LANDED
  (USER GATE): episode-skip learn gate + acceptance-based freeze + crouch
  ring key; chaotic-input acceptance checks +8/platform; probe: P2
  walk/jump/crouch all src=learned + INDEP; Win 86/90 (4 pre-existing
  drift) + Linux 76/76 ALL PASS, OFF hash EXACT both; user re-test pending**
  * Measured deepening of the s179 root cause BEFORE fixing: the s174
    multiset-equality stability window STRUCTURALLY cannot learn cycles
    whose art advances between the render hook's ~2-frame samples — the
    probe's walk-R key saw 37 attempts, all-distinct multisets, 0 matches
    (s172/s174 had learned walk only by sampling-phase aliasing). The
    window is REPLACED by an episode-skip gate: COOP_ANIM_EPI_SKIP=3
    in-range attempts skipped per (state,facing) episode (torn frames sit
    at episode starts; filtered attempts do not advance the episode), then
    every attempt accepted subject to the existing n/LEARN_MAX/geo gates.
  * Freeze is acceptance-based (s179 root cause: the 240 budget counted
    REJECTED attempts => chaotic input froze rings EMPTY => permanent
    live-mirror): s_ring_seen increments only on stored snapshots and the
    freeze guard requires s_ring_n[key] >= 2 (never freezes an empty ring).
  * Crouch ring key added (s179: rings were 4 states x 2 faces, so P2
    crouch could never animate): COOP_ANIM_CROUCH 4, KEYS 8->10. Learn tag
    = P1 DOWN pad bit (FF0502 & 0x02) at the render seam, between the walk
    and stand branches; pick = P2 DOWN grounded+still via
    `vy < 0x0200 && !s_cmp_air` — a strict vy0==0 test flapped (the ground
    clamp does not zero the gravity poke every hook; vy0 oscillates
    0/0x40). Per-state learn floor: the crouch pose measures 2 tiles, so
    LEARN_MIN=3 filtered it out (nmin=2 crouch-only; the bbox geo gate now
    covers stand+crouch).
  * New probe tools/s180-coop-chaos.input: chaotic P1 from spawn teaching
    every state in BOTH facings (walk-R/L, crouch-L/R, jump-R/L) + HP pokes
    (arena-churn / KO-respawn confound guards), then discrete P2 actions
    facing LEFT (walk, 6x jump pulses @12f, crouch hold). Probe-side
    pitfall found and fixed: chaos v1 taught crouch only after LEFT holds
    and the clean rise attempts were face=-1 (rise-R attempts were
    hit-contaminated n=7-8, correctly rejected by LEARN_MAX), so P2's
    right-facing actions found empty rings — every state must be taught in
    both facings for the per-(state,facing) rings.
  * Measured (probe run 3, --capture-to 7600): walk f7187 st=walk face=-1
    src=learned n=4; rise f7289 src=learned + INDEP f=7289 cmp-st=rise
    cmp-w2=0D31 p1-st=stand p1-w2=0531 (companion's OWN jump pose while P1
    stands — independence demonstrated); fall learned f7319; crouch f7445
    src=learned n=2; SUMMARY f=7423 keys=8 indep=64; 568 [COOP-ART] lines
    all match=1, zero match=0 (shatter-catcher silent); RUN_DONE frames=7601.
  * Battery: +8 checks/platform (chaos spawned / walk learned / crouch
    learned / INDEP / keys>=5 / art-no-miss / nohalt / RUN_DONE). Win 86/90
    (4 FAIL = the known pre-existing hybrid-drift baseline, Next Work 8) +
    Linux 76/76 ALL PASS; engine-off-byte-identical PASS both, f13000 hash
    85BE2764...3227978C EXACT; all 8 s172 anim checks still PASS (the gate
    redesign did not regress them).
  * PS 5.1 pitfall: stderr capture WRAPS long [COOP-LEARN] lines (192/200
    "mismatched" — not data loss); scratch .qwen/tmp/s180-analyze.ps1
    reassembles continuation lines and replays the gate logic per key (the
    diagnostic that found the all-distinct-multiset root cause).
  * Residuals (documented in ANCHORS.md): untaught (state,facing) keys stay
    live-mirror until taught; hurt/knockback frames can enter rings (learn
    samples P1's renders incl. damage flicker); freeze latency = 240
    accepted attempts/key; level-1 scope only. PLAY-public.txt companion
    paragraph updated (walk/jump/fall/crouch).
  * => Next: user re-test of F-011/F-012 (play truth supersedes markers,
    s132 pattern); then d4(6) transition lifecycle, then d5 ship.
- **Session 181 (2026-12-21): user re-test of s180 — F-011/F-012 STILL
  REPRODUCED (pixel distortion; pattern looks different from earlier re-
  tests); s180 "fixed" claim RETRACTED at play level; docs only per user
  direction**
  * User re-test (playable build post-s180, US): "F-011/F-012 are not fixed.
    Both are still reproduced; pixel distortion pattern seems to be
    different but nothing is fixed." Direction: document for now (no code).
  * RETRACTED (play level): the s180 fix claim. The s180 build passed every
    marker and both batteries (Win 86/90 baseline + Linux 76/76 ALL PASS,
    OFF hash EXACT; chaos probe src=learned + INDEP + 568 ART match=1) yet
    play still shows distortion. Third recurrence of the s132/s178
    verification gap: markers prove probe properties, not play. The s180
    entry above stands as the historical record (its "user re-test pending"
    was accurate at the time).
  * Evidence preserved (NOT committed — playable/ is gitignored +
    ROM-derived): the re-test left `Boogerman-feedback.replay` (838,650 B,
    2026-12-21 21:49 local) + .sav (0 B) + .config.ini (widescreen OFF, no
    mods, skip_launcher=1) + .mods.txt ((none)) in
    playable/boogerman-engine-win64/logs/. Next session: headless repro
    from this replay FIRST (WSL replay_diagnostic.py or the .input route),
    then locate the distortion source before any fix claim.
  * Hypothesis (INFERENCE, not measured): "pattern seems different" is
    consistent with the rings now learning under s180 (the s178 state was
    complete live-mirrored poses) but storing torn/contaminated snapshots —
    hurt/knockback frames and mid-episode builder updates pass the s180
    gates (episode-skip only drops the first 3 attempts per key change; the
    ANCHORS s180 residuals list exactly this exposure), and the 2-tile
    crouch floor admits fragments the LEARN_MIN=3 states reject. Unverified.
  * No code/build/battery this session. Docs: FEEDBACK F-011/F-012 REOPENED
    with the retraction; ROADMAP gate + d4(5e) + milestones updated;
    ANCHORS s180 block annotated. Playable NOT refreshed (docs-only; it was
    refreshed at s180).
  * => Next: research-first tearing diagnosis from the preserved replay
    (repro headless -> which key/episode/snapshot renders distorted ->
    gate fix + play-pattern acceptance checks), then user re-test. Gate
    holds: nothing else proceeds until F-011/F-012 are user-confirmed.

## s182 — F-011/F-012 torn-snapshot root cause + coherence gate (fix, pixel proof)
  * Research-first repro of the s181-preserved feedback replay: exact-session
    headless replay matched on the saved exe (9649/9649 executions), and the
    capture window (exec 5234-6284, every 16) reproduced the user's symptom
    in PNGs - the companion rendered as scattered fragments (plank tiles
    inside the set) while P1 was intact. [COOP-ART] misses 0/3920 exonerated
    the insert path; hits/ko 0 exonerated contamination at the companion.
  * Mechanism, measured: the learn captures P1's SAT slots 21-28 blind; on
    some frames the guest parks scene/enemy tiles in that range, so the
    captured set = P1's pose + intruder tiles (xspan 48-64 vs clean max 44;
    stand yspan 44-56 vs clean 32). The ring then replays each tear every 8
    frames = the persistent jigsaw; episode-skip (temporal) cannot see them
    (they land mid-episode). HURT/KNOCKBACK variant DISPROVEN: P1's health
    word (p1 ctx +0x30 = FF1A3E) is constant over the whole session (3919
    CTX samples, 0 drops; .qwen/tmp/s182-hurt.py). Second defect measured:
    stale facing - s_p1_face updated only on walk dx, so left-family (0D)
    stand poses were stored under right-facing keys (x1706) = wrong-facing
    renders (F-012 side).
  * Fix (native/engine/boogerman_coop.c): coop_set_coherent() = family
    uniformity + per-state bbox envelope (XCAP 44; YCAP {42,40,72,72,12} -
    MEASURED from trace.log + chaos.log learn histograms, not guessed),
    applied at learn (after the geo gate) and at pick time as the ungated
    [COOP-TEAR] shatter catcher; facing key now = the set's own tile-family
    majority (05=R / 0D=L); s_p1_face deleted. Battery: new
    engine-coop-chaos-no-tear check in regression-win.ps1 +
    regression-linux.sh chaos sections.
  * Evidence: smoke on the new exe (chaos probe, RE_TRACE): TEAR=0, 29
    rej=coh rejects, rings stay full (14750 learned picks vs 7 live),
    family re-key proven (face=-1 key holds only 0D sets). PIXEL PROOF
    (chaos probe captures 6500-7500 every 50, cap-smoke3/): companion whole
    and coherent in stand/walk/crouch/lean poses - no scattered fragments.
    Battery: Win 91 checks 87 PASS 4 FAIL = the 4 pre-existing hybrid drift
    (us-census off/on, eu-f2024 off/on); Linux 77/77 ALL PASS (76 + no-tear);
    OFF f13000 hash 85BE2764...3227978C EXACT both; chaos keys=8 both.
  * Pitfalls: --capture-to does NOT end the run unless --capture-out is
    given (capture-out stops the run after the window); RE_TRACE stderr
    flood starves turbo (~25 fc/s) - trace-free runs for capture windows;
    the attract loop pushes gameplay start to ~f6465 (a 2400-3400 window
    captures title/intro); the preserved replay CANNOT be replayed on a new
    build (BUILD fingerprint gate) - verification is input-route only.
  * Docs: FEEDBACK F-011/F-012 s182 status; ROADMAP gate + milestones;
    ANCHORS s182 block. Playable refreshed (make-playable.ps1).
  * => Next: user re-test of the s182 build (play truth decides; markers
    alone proved nothing three times). Gate holds until user-confirmed.

## s183 — s182 re-test FAILED again; docs-only; rework options on the table
  * User re-test 2026-12-22: "F-011/F-012 same behavior. don't see
    improvements. no distinct animations for P2, P1 animations stil mirror
    on P2." Fourth marker-vs-play gap (s132/s178/s181 before this); the
    s182 fix claim is RETRACTED at play level. Docs-only session per user
    ("just document"); no code/build/battery changes, playable NOT refreshed.
  * Read-the-code mechanism for the perception (not guessed): the companion's
    pick STATE follows P2's pad (ix/held from FF0504/FF050E, frame hook),
    so state-level mirroring of P1 is NOT the defect; but (1) pose CONTENT
    is P1's renders (the ring is learned from P1's SAT entries - the guest
    keeps no pose bytes on object 2, s172/s179 ctx diff), (2) the ring cycle
    clock is GLOBAL ((g_frame_count>>3)%rn), phase-locked to the guest's own
    art cadence, and (3) an empty key's ring falls back to live-mirroring
    P1's CURRENT entries. Net: the companion reads as a phase-locked clone
    of P1 - "no distinct animations for P2" is inherent to the architecture,
    not a gate bug. The s182 coherence work fixed fragmentation only.
  * User asks whether the whole P2 display/animation approach should be
    re-worked. Options recorded in ROADMAP Next Work: (a) host-owned cycle
    clock + visual identity; (b) (a) + host-side pose timeline; (c)
    guest-native 2P (cave-scale, boot/anchor-sensitive). Recommendation
    (b) first; (c) only if guest-authentic P2 is wanted. USER DECISION
    PENDING; gate holds either way.
  * Docs: FEEDBACK F-011/F-012 REOPENED (2026-12-22) with the retraction +
    rework pointer; ROADMAP gate + milestones; ANCHORS s182 block annotated
    with the play-level retraction.
  * => Next: user decision on the rework direction; then plan-mode the
    chosen option with play-pattern acceptance checks (HARNESS s178 rule).

## s184 — host-owned companion animation clock (user-chosen rework)
  * User chose the host-owned-identity option (ask_user_question, 2026-12-22)
    after the s183 re-test failure and the rework options write-up.
  * Change (native/engine/boogerman_coop.c): the ring pick cycle was
    (g_frame_count>>3)%rn - GLOBAL, phase-locked to the guest's art cadence,
    so the companion walked/swayed in sync with P1 (the s183-measured
    perception). Now: s_cmp_anim_tick advances from the companion's OWN state
    entry (reset on every cstate change) plus a fixed per-key phase offset
    (ckey*3): pick = ((tick>>3) + ckey*3) % rn. [COOP-PICK] trace gains own=%u.
  * Smoke (new exe, RE_TRACE): chaos probe - own= resets at each state entry
    (walk f7187 own=0..; slot=6=(0+2*3)%8 phase applied), TEAR=0; both-walk
    probe (new native/tools/s184-bothwalk.input: P1+P2 hold RIGHT together,
    then P2 crouches while P1 keeps walking) - own= resets at the crouch
    entry while P1 still walks, TEAR=0. Pixel note: the both-walk PNGs show
    the two actors OVERLAPPED (same key from same spawn = same velocity);
    in real play P2 moves independently, so the desync is user-visible by
    cadence, not side-by-side pose comparison.
  * Battery: Win 91 checks 87 PASS + 4 pre-existing hybrid drift; Linux
    77/77 ALL PASS; engine-coop-chaos-no-tear PASS both; chaos keys=8 both;
    OFF f13000 hash 85BE2764...3227978C EXACT both.
  * Residuals unchanged/documented: empty-key live-mirror still shows P1's
    current entries (crouch ring empty until P1 crouches once - measured in
    the both-walk smoke, transient); poses remain P1-derived art (chosen
    scope: cadence/identity, not new sprite data).
  * Docs: FEEDBACK F-011/F-012 s184 status; ROADMAP gate + milestones;
    ANCHORS s184 block. Playable refreshed.
  * => Next: user re-test (play truth decides). Gate holds until confirmed.

## s185 — s184 re-test FAILED (fifth gap); companion-mirror route retired; guest-native 2P chosen (docs only)

- User re-test of the s184 build: "still as mirroring in play and fix
  didn't seem change anything, at least what I observe." The s184
  host-owned-clock claim is RETRACTED at play level - fifth marker-vs-play
  gap (s132, s178, s181, s182 re-test, s184 re-test). Four successive fixes
  (s177/s180/s182/s184) all passed markers and batteries while play still
  showed a P1 clone; per the s183 read-the-code analysis the
  ring-learns-from-P1-renders architecture cannot deliver a guest-distinct
  P2 identity at the cadence the user perceives.
- USER DECISION: abandon the host-side companion-mirror approach ("It is
  not going anywhere"); agree to proceed with guest-native 2P (option (c)
  of the s183 rework list): duplicate the guest player routine for object 2
  in injected 68K so P2 physics + animation are guest-owned natively.
  Known scale facts: guest keeps no pose bytes on object 2 (measured
  s172/s179); 32,710 B free ROM at $03003A (s160); touches boot/
  anchor-sensitive code => milestone-sized, riskier route.
- Session scope: docs only (FEEDBACK F-011/F-012, ROADMAP milestone + Next
  Work, this entry). No code, no battery run, no playable refresh (nothing
  changed).
- => Next: PLANNING SESSION for the guest-native 2P initiative - scope the
  guest-side work, split it into small sessions each carrying measurable
  value toward the final result, per-session acceptance (headless markers
  AND play-level re-test). User explicitly deferred planning here: "For
  now just document the decision and stop."

## s186 — guest-native 2P planning session (docs only; slices f1-f7 staged)

- Executed the planning session deferred by the user in s185 ("careful
  planning ... each session small enough but bringing value"). No code, no
  battery run, no playable refresh (docs only).
- Grounding re-read before staging: s183 option (c) wording; RAM_MAP
  player facts (field logic 0080AE-0092xx A4=FF1A0E; 26 #FF1A0E
  immediates; $FF0260 pointer variable with 3 readers = a partial
  indirection already present; arena/allocator/create; $00453E + $0031B2
  preserve a4); s160 cave + in-file free space; s172/s179 "guest keeps no
  pose bytes on object 2"; legacy surface inventory (boogerman_coop.c
  ring/render/clone machinery + GENESIS_COOP_* env knobs).
- Staged plan recorded in ROADMAP Next Work 3f: f1 RE inventory (docs-
  only output) -> f2 spawn+settle parity -> f3 locomotion -> f4 animation
  parity -> f5 USER PLAY GATE (closes F-011/F-012) -> f6 interaction
  carry-over (damage/leash/respawn) -> f7 retire legacy + ship. Rules:
  one session per slice; battery Win+Linux + OFF hash EXACT every slice;
  play-level re-test gates every user-visible slice (five marker-vs-play
  gaps taught this); legacy host companion path stays live until f6
  parity, retired at f7; engine-only first (hybrid patched-ROM deferred
  per d2 precedent).
- => Next: execute f1 (RE inventory of the player routine +
  parameterization strategy, docs-only output).

## s187 — guest-native 2P f1 RE inventory + strategy (docs only)

- Executed ROADMAP Next Work 3f slice f1 (s186's "NEXT = execute f1").
  No code, no battery, no playable refresh (docs only; the f1 acceptance
  "inventory + strategy committed" is this commit).
- METHOD: static disasm (`tools/s70-disasm.ps1`, headless-Chrome 68k) of
  the dispatcher head 0080AE-009300 + the builder region + the callee
  helpers (captures `s187d1-d9`); runtime OBJ-TL write taps on the SAT
  pattern words FF151A-FF1552 + ticker FF06D0 (`tools/s187-sat-tap.input`,
  engine build 12/22, coop OFF, 8001 frames, RUN_DONE clean).
- Results (full tables in RAM_MAP s187):
  * The dispatcher head is fully A4-relative for ctx (ZERO #FF1A0E
    immediates); the P1-specific set = 54 pad reads (FF0502 x31, FF050C
    x21, FF050E x2 — the guest's own quirk: P1's combo test reads P2's
    change mask) + 25 per-object flag sites (FF0266 x11, FF0248 x8,
    FF0240 x4, FF0268 x2) + 41 continuation-PC immediates -> (72,A4).
    Continuations span up to ~00D2xx => the cluster is ~20.8KB, fits the
    32,710B cave. FF0508 unused (change masks precomputed by 0058B6).
  * Builder pinned: sweep $004882 (row list @ $FF2212) -> tile writer
    $0048E0; SAT write site $004956 writes ALL EIGHT pattern words every
    frame (7268x each over 8001 frames); per-tile descriptor table
    (stride 2): flags @+0x16EE, worldX @+0x178E, worldY @+0x182E,
    PATTERN @+0x18CE (= the animation state; producer PC unresolved ->
    f4 RE), size @+0x196F. Camera window tests on FF0698/FF069A + scroll
    regs FF067C/7E/76 (shared camera — object 2 rides it). FF06D0 "anim
    ticker" is NOT the driver (46 writes/8001f; builder never reads it).
    Secondary SAT writers 0072FC/007264 (level-card re-park family, s80)
    recorded — f4 must not race them.
  * Every dispatcher callee verified object-generic: overlap queries
    00405A/004212/0042F6 = A4 collision box + shared chain head + type
    arg; helpers 003304/003310/0033EA/003806/00413E/00453E/004970/
    yields/003A2E hit gate = A4-relative or $FF0000 base — zero
    P1-specific absolutes (grep s187d7/d8/d9). The copy calls them as-is.
  * STRATEGY: Option A ADOPTED — cave copy of the cluster with rewritten
    immediates {pads -> P2 words (FF0502->FF0504, FF050C->FF050E,
    FF050E->FF050C symmetric), per-object flags -> new obj-2 words,
    continuation PCs -> +delta}; shared callees/resources kept. P1's
    bytes untouched => zero P1-regression risk under ON + trivial OFF
    guarantee (d2/d3 precedent); the rewrite map is machine-verifiable
    (disasm diff copy-vs-original: every differing site in one of the
    three classes). Option B (in-place generalisation) REJECTED: no
    ON-path P1-identity anchor coverage for 54+ in-place pad rewrites on
    P1's hottest path. $FF0260 indirection is not a 2P mechanism (one
    variable, two simultaneous objects).
  * Current-truth corrections folded in: object create = $002CDA (row
    still carried the stale s77 $011104); rows added for dispatcher
    $0031B2, player action dispatcher $0080AE, sprite builder, and the
    P1-scoped flag words FF0268/FF0240/FF026C/FF026E.
- Pitfalls: (1) WSL objdump has no m68k target ("can't use supplied
  machine 68000") — s70-disasm stays the m68k tool; (2) s70 desyncs on
  some builder-range bytes (dc.w artifacts 004890/0048A0/0048BC; fused
  MOVE forms 004956/00495C) — the tap PCs + the re-synced 0048E0 decode
  are the authority; `LEA $FF2212,A2` is an inferred reading; (3) the
  first OBJ-TL taps land at f=78 (boot-phase zero writes) — the gameplay
  window (~f6000+) is where pose values land; (4) 008268 writes attract
  mode $34 from a dispatcher state (shared-mode hand-off, -> 00A32C =
  the demo-controller overlap target) — flagged for f6 ownership.
- Tooling: `tools/s187-sat-tap.input` (tap probe, kept per HARNESS §8);
  disasm + tap log in captures-us (gitignored). RUNS: 1 engine tap run
  (8001 frames, RUN_DONE clean). No engine change.
- => Next: execute f2 (spawn + settle parity: object 2 exists and
  falls/settles/climbs with real guest physics; s168-style markers +
  battery). f2 inputs per RAM_MAP s187: per-object-2 flag-word selection
  + spawn design, FF026C/FF026E semantics, tail-span reference scan.

## s188 — guest-native 2P f2: cave-copy object 2 (impl + probe + battery GREEN)

- Executed ROADMAP Next Work 3f slice f2 (s187's "NEXT = implement f2").
  f2 acceptance MET: s168-style collision probe markers (settle/staircase/
  apex) fire from the guest's own physics on both spawn variants + battery
  green both platforms (Win 102 checks, 98 PASS + only the 4 pre-existing
  hybrid-drift FAILs; Linux 88/88; OFF f13000 hash EXACT both).
- IMPLEMENTATION (Win build clean — all 3 targets relinked):
  * Site table: 264 sites (`boogerman_coop2_sites.h`, generated); install
    self-check + residual scan clean (264 sites, 0 residual).
  * Stub $034000 (270 B, `tools/s188-coop2-cave.asm` assembled by
    `s163-asm68k.py`): create $002CDA type **5** — the first probe ran
    type 2 and the $4970 animation-handler gate `cmpi.w #$4,(2,A4)`
    skipped the whole handler chain (impulse set, no lift, no jump);
    frame-table ptr (4E,A4) = FF1A5C ($4B8C, called by the $AA9A handler,
    reads (4E,a4); create leaves 0 => garbage fetches); resume = 0x030200;
    cull-pin bit6; hit gate (2C,A4)=0 (design said 1 — the FF0266
    producer's object-generality is unverified, f6); health 5; spawn words
    = cave data $034200/$034202 (engine-poked at install; the design's
    FF024E/FF0250 are guest-used by the mode-init writes); env
    GENESIS_COOP2_SPAWN_X/Y (hex) override.
  * Engine: `boogerman_coop2.c/h` — install behind the 120-frame
    settled-arena gate (s163 lesson), $000776 hook via the adapter seam
    (legacy-coop-exclusive), ctx located by the resume-in-copy-range scan,
    markers [COOP2-SETTLE] (imp==0 x8 frames) / [COOP2-STAIR] (settle
    wy < $C0) / [COOP2-APEX] (vy sign flip). All TEMP debug removed before
    the final build.
  * Probe input `tools/s188-coop2-probe.input`: PLAYER 2 window (the site
    generator's PAD class routes the copy's pad reads to the P2 words
    FF0504/FF050E — an early probe ran PLAYER 1 and obj2 never reacted);
    RIGHT walk + B jump fires the guest jump state $00902A.
- PROBE EVIDENCE (p5/p6 logs, --capture-to 8300; debug build — the marker
  path is identical to the clean build): ground spawn X=0098/Y=00C0 =>
  SETTLE wy=$E8, APEX wy=$B4 (52px rise), re-SETTLE $E8; platform spawn
  X=0300/Y=0090 => SETTLE+STAIR wy=$A8, APEX wy=$74; ctx=$FF1B6E,
  resume=$0312BA on both.
- RE facts (RAM_MAP s188 "f2 implementation" addendum): ctx+$38 = Y
  IMPULSE (transient; $26D4 clamps ±ctx+$3C, sign-flips by ctx+8 bit12,
  adds to velocity); ctx+$34 = Y VELOCITY (8.8 persistent; $2752 folds
  the integer part into wy ctx+$18, zeroes the impulse) — CONFLICTS with
  the s163-era note above (the Y pair is swapped there); the s188 disasm
  sweep supersedes it and the markers are symmetric under the swap (the
  battery is unaffected either way); the full X/Y word layout = f3. The
  jump state's per-iteration `subi #$900,(0x38,A4)` cancels $26D4's
  FF0A52 gravity add exactly => a host vy/impulse kick cannot accumulate;
  the apex marker needs REAL P2 input.
- Battery: sections ADDED (Win s188cg/s188cp; Linux s188lcg/s188lcp; 11
  checks/platform) + the ANCHORS coop2 block. RESULTS 2026-12-24: Win
  TOTAL 102, PASS 98, FAIL = only the 4 pre-existing hybrid drift checks
  (Next Work 8 baseline); Linux 88/88; engine-off-byte-identical hash
  85BE2764…3227978C EXACT both platforms; all 11 coop2 checks PASS both
  (the clean build reproduces the p5/p6 anchors exactly: ground settle
  $E8 + apex $B4, platform settle+stair $A8 + apex $74). Logs:
  captures-us/battery-win-s188.log, /tmp/battery-linux-s188.log.
- Pitfalls: (1) type 2 objects skip $4970's handler chain (the cmpi.w
  #$4 gate) — jump impulse without lift; (2) create leaves ctx+$4E = 0 —
  the frame-table ptr must be copied from FF1A5C or $4B8C fetches garbage;
  (3) s163-asm68k.py parses bare numbers as DECIMAL — hex displacements
  need the `(0x4E,A4)` form (the stub's older `(44,A4)` = +0x2C decimal);
  (4) the copy reads the P2 pad words (PAD class) — the probe input needs
  PLAYER 2; (5) host vy kicks cannot accumulate (jump-state subi vs
  $26D4 gravity — exact cancel); (6) WSL objdump has no m68k target —
  `s165-m68k.py` (capstone) is the disasm helper; (7) the battery scripts
  carry pre-existing em-dashes despite the ASCII-only header — the s188
  additions were kept ASCII (both scripts parse-check clean: PS Parser
  0 errors + bash -n OK).
- Tooling: `s188-coop2-cave.asm` + `s188-coop2-probe.input` kept per
  HARNESS §8; probe logs captures-us/s188p*.log (gitignored).
- => Next: f3 (locomotion: P2 pad drives object 2 walk/jump/crouch through
  the duplicated input path; displacement traces per action + INDEP marker
  + battery). f2 residuals carried forward: hit gate 0 (f6), obj2
  invisible (f4), cluster upper bound + pad-combo quirk + FF0266 producer
  generality (f3 census/CFG walk).

## s189 — guest-native 2P f3: locomotion (combo-quirk fix + XMOVE/INDEP/CROUCH markers + battery GREEN)

Slice f3: the P2 pad drives obj2's walk/crouch/jump through the duplicated
input path. Closes the s188 f3-census items (pad-combo quirk, FF0266
producer, camera) and the s188 "full X/Y word layout = f3" note.

- **Combo-quirk fix**: the s188 symmetric pad swap (FF050E->FF050C) at the
  combo-test sites 008156/00831E made obj2's combo read P1's change mask
  (input bleed — an F-012 violation). Removed from the generator's PADS
  map (now {0502->0504, 050C->050E}); obj2 reads its OWN FF050E, mirroring
  the guest quirk. Sites header regenerated: 262 sites (was 264), 0
  errors; 008156/00831e logged KEEP shared-abs.
- **RE (s189, s70 decimal ea)**: worldX = ctx+0x16 ((22,A4) — the effect-
  spawn staging reads it next to (24,A4)=worldY), velX = ctx+0x36,
  crouch-slide word = ctx+0x24 (00865E `ADDI.W #0018,(36,A4)`; 36 dec =
  $24 hex). P1 worldX = FF1A24. **Camera census — NO ACTION**: FF027A/7C
  are effect-spawn staging words consumed atomically by 0034E0 (a create
  wrapper, JSR $002CDA), not camera words; the camera is FF0698/FF069A via
  helper 003550 (`ADD.W D0,(FF0698)`); the cut has ZERO camera writes.
  **FF0266 census**: the producer is external only (the sole clear is the
  00A040 hurt path) — obj2's FF0270 stays 0; hit gate 0 maintained for f6.
- **Markers** (boogerman_coop2_frame, cap COOP2_EMIT_MAX 64): XMOVE episode
  on worldX (|x-base|>=3 starts; 12 samples with <2 change end;
  dir/from/to/p1x), INDEP1 (XMOVE while P1 frozen), INDEP2 (P1 episode
  while obj2 frozen; once), CROUCH (+$18 delta on ctx+0x24).
- **Probe** tools/s189-coop2-loco.input (s188 stable prefix; P2 walk
  right/left 120f, crouch, jump RIGHT+B, then P1 walks while P2 idle):
  deterministic — two identical runs (captures-us/s189p1/p2.log). Anchors:
  SETTLE wy=$E8; XMOVE dir=+1 from=$98 to=$1EF; dir=-1 to=$A4; CROUCH
  w24=$E8; APEX wy=$B4 (f2 anchor reproduced); 3rd XMOVE = jump arc +
  residual walk (RIGHT held ~70f after landing; to=$321); INDEP1 x3
  (unique p1x=$80); INDEP2 p1=$83->$1D7 objx=$321.
- **Battery**: sections ADDED to both scripts (11 checks each; the Linux
  mirror landed this session). RESULTS 2026-12-24: Win TOTAL 113, PASS
  109, FAIL = only the 4 pre-existing hybrid-drift checks (Next Work 8
  baseline); Linux 99/99 ALL PASS; engine-off-byte-identical hash
  85BE2764…3227978C EXACT both platforms; all 11 coop2-loco checks PASS
  both. Logs: captures-us/battery-win-s189.log, /tmp/battery-linux-s189.log.
- Pitfalls: (1) the cmd.exe host shell has no grep — use the grep_search
  tool or findstr; (2) PS `PSParser::Tokenize` counts TOKENS, not errors —
  parse-check with `Language.Parser::ParseFile` (errors ref); (3) the
  jump-phase XMOVE merges the arc and the post-landing walk into ONE
  episode (RIGHT still held) — xmove-count=3 and its INDEP1 is legitimate
  (P1 frozen at $80 the whole phase).
- Tooling: s189-coop2-loco.input kept per HARNESS §8; the generator
  (s188-gen-sites.mjs) PADS map updated in place (no new tool).
- Carried: the cluster upper-bound census stays open (s188 retraction: the
  span is unconverged at >=41.8KB) — needed for the f4 scope (render-
  builder duplication); hit gate 0 (f6); obj2 invisible (f4).
- => Next: f4 (animation parity: the duplicated render builder writes
  object 2's OWN pose into free SAT slots from object 2's own animation
  state; pose-family trace + headless pixel proof + battery).

## s190 — guest-native 2P f4: animation parity RE + bank-accumulator poke (impl + probe + partial proof)

f4 start: RE of obj2's invisibility-as-character + the first host-side
descriptor parity pokes. The builder sweep and tile writer were already
proven to render obj2 into free SAT slots (s188); what was missing was the
ART BANK: the pattern producers compute `stack + ctx+$3E | ctx+$46 +
$FF05CE` ($49CC for the P1 tail, $4BD4 for the generic per-object writer
the OBJ-TL tap caught at PC $004BE4 writing FF18EC every 2 frames). P1
carries ctx+$3E = 0x0131 (character-art bank); the cave copy's ctx starts
0 => obj2's patterns landed in the 04xx background family (measured
FF18EC=0400). The row-list premise was wrong, not missing: create $002CDA
already adds obj2's entry ($FF2212 list shows 1B6E from spawn; the f4
insertion code is a no-op safety net).

- **Impl (boogerman_coop2.c, f4 block)**: per-frame (gameplay-gated, at
  the $000776 seam): poke obj2 ctx+$3E from P1's live word (COOP2_ARENA
  +$3E, tracks level changes) + mirror P1's 9 size words @$196E into
  obj2's (tile writer $00495C reads byte $196F per tile; the tail jsr
  sites feeding $49FC — 94 call sites, all outside the cut — never run
  for the copy, so obj2's sizes were stale init garbage). [COOP2-POSE]
  trace (visible-tile pattern hash, episode on change) shipped with f4.
- **Evidence (s190-anim-seq.input, engine exe, coop ON, capture-to 7000)**:
  first POSE line at spawn = `0400 0410 0418` (pre-poke frame), next frame
  `0531 0541 ...` — family flip proven in-run. Parser (s190-seqparse.mjs
  v3.1, SAT window 21-45 full 4-word entries): obj2 tiles sit at SAT slots
  34-40 with 05xx patterns + on-screen Y/X; obj2 stays 05xx while P1
  switches to the 0Dxx left family (walkL/jumpDn/crouch phases) = P2-
  independent poses at RAM level; size parity holds whenever obj2's tile
  set equals P1's (idle-phase dumps: obj2 sizes {0F,0E,02,02,05,05} ==
  P1's).
- **Pixel proof v2 (tools/s190-pose-proof2.input, 36f/24f episodes +
  settle; v1's 90f walk left obj2 off the P1-locked camera)**: shots a
  (idle at spawn) and c (P1 walks, obj2 fixed) show TWO WHOLE Boogerman
  sprites (zoom-verified: head/torso/arms/legs/shoes). Shot b garbles:
  obj2's sway set {0549,0548,0551,0554} differs from P1's {0531,0541,
  054D,0550,...} at that frame, and the index-parity size mirror then
  gives each tile P1's footprint for a DIFFERENT pattern => missing legs
  + detached foot tiles + one stray block. Diagnosis pinned by the f0/f1/
  f2 RAM dumps added to the probe (proof-b O2 table + SAT slots).
- **Pitfalls**: (1) `--capture-to` only binds max_frames when `--capture-out`
  is also passed (main.c:2894) — the first probe run without it ran past
  frame 25000 forever (harmless: all dumps had landed; the run was just
  unbounded). (2) DUMP_RAM/SCREENSHOT paths are relative to the exe cwd
  (native/build/Release). (3) hybrid exe still stalls headless on the
  Interplay logo — probes run on BoogermanEngine.exe. (4) PS 5.1 console
  mangles em-dashes in Get-Content output (вЂ“) — docs edits must anchor
  on clean ASCII lines only.
- **Carried**: size parity completion (pattern-keyed mirror or guest-native
  tail production for obj2 — the sway-set-mismatch garble above); f5 user
  play gate; hit gate 0 (f6).
- Battery: Win 115 checks 109+6 PASS + only the 4 pre-existing hybrid-drift
  FAILs (first run pre-dated the f4 section: 113/109+4 = no regression);
  Linux 105/105 (f4 6/6); OFF hash EXACT both. Anchors:
  tests/ANCHORS.md "f4 (s190)" block.
- => Next: f4 remainder (size parity completion: pattern-keyed size mirror
  as the cheap stopgap, else duplicate the tail's pose->(pattern,size,wx,wy)
  production into the cave copy) + f5 USER PLAY GATE re-test.

## s191 — F-014 diagnosis (exact-session replay repro) + P2 device-gate fix
  * Research-first per the s178 rule: reproduced the user's 2026-12-25
    play-test EXACTLY headless. The preserved feedback replay
    (playable/boogerman-engine-win64/logs/Boogerman-feedback.replay, BUILD
    c5cc1dfd) replays ONLY on the saved playable exe (the fingerprint hashes
    the WHOLE exe; a rebuild can never match). With GENESIS_COOP2=1 + the
    user's LIVE settings.ini: **all 7874 recorded executions matched**; with
    coop2 OFF: FIRST DIVERGENCE exec 2219 (the attract-phase install). => the
    session ran coop2 ON, legacy OFF, cheats lives=1, rewind on.
  * Symptom 1 (P2 unresponsive) ROOT CAUSE PROVEN: recorded pad1 nonzero=0 /
    human_mask=1 over all 7874 frames — P2 keys never reached FF0504. The s161
    master gate (app_config.c) forces g_input_map.p[1].device=NONE whenever
    [coop] mode=0, the exact mode coop2 active() requires (legacy OFF).
    Structural deadlock. FIX: boogerman_coop2_install arms
    p[1].device=KEYBOARD|GAMEPAD when NONE (host-side; input_current_mask reads
    device live each frame; gamepad pads opened at init for logical_players=2;
    no settings.ini / launcher-UI write). Smoke: install logs p2dev=3 and the
    s189 loco markers (XMOVE/INDEP1/INDEP2/CROUCH/APEX/SETTLE) all intact.
  * Symptom 3 (~4px junk across background) PROVEN coop2-EXECUTION-caused, not
    the cave ROM overwrite: replay-best route A/B at f7000 — coop2 OFF clean
    forest; coop2 ON plane-B nametable (VDP reg04=07 => VRAM $1C00) replaced by
    a repeating junk-tile grid; coop2 ON + GENESIS_COOP2_NOPATCH=1 (cave
    copy/stub written, $000776 unpatched, obj2 never spawns/runs) = clean,
    identical to OFF. Sub-mechanism (create $002CDA / dispatched copy vs
    descriptor overlap) OPEN — f4/f6 scale. Bisect knobs shipped inert-default:
    GENESIS_COOP2_NOPATCH, GENESIS_COOP2_NOPOKE.
  * Symptom 2 (P1 anim mirrors to obj2) root-caused by code read: the f4 host
    pokes copy P1's LIVE bank (ctx+$3E) + size words (@$196E) into obj2 every
    frame and the stub shares P1's frame-table pointer (FF1A5C) => obj2
    footprint/bank track P1 actions. Proper fix = f4 remainder (guest-native
    pose/size production), NOT the host mirror. UNFIXED this session.
  * Recorder-fidelity gap found: the synthesized .config.ini sidecar DROPS
    [cheats]/[coop]/[input]; the lives pin writes FF022E from boot with no mode
    gate, so a cheats-ON session only reproduces with the live settings.ini
    restored (first repro attempt diverged at exec 0 for this reason).
  * Battery: new invariant coop2-loco-p2dev-armed (install log p2dev=3) in
    regression-win.ps1 + regression-linux.sh. RESULTS 2026-12-25: Win TOTAL
    120, 116 PASS, FAIL = only the 4 pre-existing hybrid-drift checks (Next
    Work 8 baseline); Linux 106/106 ALL PASS; OFF f13000 hash
    85BE2764...3227978C EXACT both. Logs: captures-us/battery-win-s191.log,
    /tmp/battery-linux-s191.log.
  * Pitfalls: --capture-* cannot combine with --benchmark; capture alone did
    NOT force turbo here (paced ~60fps) — use --benchmark N to bound+uncap;
    DUMP_RAM/DUMP_VRAM land in the EXE dir not cwd; paced unbounded runs eat
    tool timeouts.
  * Docs: FEEDBACK F-014 diagnosed; ROADMAP 3f F-014 line + s191; RAM_MAP s191;
    ANCHORS s191 block. Playable refreshed (make-playable.ps1).
  * => Next: f4 remainder (guest-native pose/size production) + the BG-
    corruption mechanism (spawn/dispatch vs descriptor overlap), then the f5
    USER PLAY GATE (still blocked: symptoms 2/3 open).

## s192 — F-014 symptom 3 localized to COPY EXECUTION (4-way bisect); P2 fix user-confirmed
  * User re-test post-s191: "P2 controls are working. Other 2 still see not
    fixed as you said." => symptom 1 USER-CONFIRMED (FEEDBACK F-014 updated);
    symptoms 2/3 remain, f5 gate still blocked.
  * Symptom 3 (BG junk) mechanism pinned by a 4-way route A/B at f7000
    (replay-best, capture PNGs .qwen/tmp/s192-{nopoke,nodispatch}/):
    coop2 OFF clean; ON grid; ON+NOPOKE (host bank/size mirror off, obj2 runs)
    STILL grid => host pokes innocent; ON+NOPATCH (obj2 never spawns) clean
    (s191); ON+NODISPATCH (NEW knob: obj2 DOES spawn — create $002CDA + row
    entry + descriptor run + guest builder render all run — but copy entry
    $030200 overwritten with RTS so no player logic/uploader executes) CLEAN.
    => the corruption is caused by EXECUTING the copied player coroutine for
    obj2: its art-upload tail runs with obj2's UNINITIALIZED art state (the
    per-pose setup jsr sites sit outside the cut, s190) and DMAs garbage into
    the plane-B VRAM region. NOT create/builder/descriptor-pool overlap.
  * This is the SAME root cause as the f4 remainder / symptom 2 (obj2 borrows
    P1 art instead of owning guest-native production). A proper f4 fix (obj2
    own pose->pattern/size/wx/wy + upload, or gating the P1 upload path in the
    copy until obj2 art state is initialized) is expected to clear symptom 3
    and reduce symptom 2. No fix claimed this session (research-first).
  * Knob GENESIS_COOP2_NODISPATCH shipped inert-default (RTS at copy entry).
  * Battery (inert knob, no behavior change): Win TOTAL 120, 116 PASS, FAIL =
    only the 4 pre-existing hybrid-drift; Linux 106/106 ALL PASS; OFF f13000
    hash 85BE2764...3227978C EXACT both. Logs: captures-us/battery-win-s192.log,
    /tmp/battery-linux-s192.log.
  * Pitfall: a truncated replay-best + appended DUMP/EXIT probe stalls on a
    mid-route WAIT_RAM op kept out of order by frame-line filtering — do not
    build dump probes that way; use OBJ-TL or a purpose-built prefix.
  * Docs: FEEDBACK F-014 (symptom 1 confirmed + symptom 3 s192); ROADMAP 3f
    s192; RAM_MAP s192. Playable refreshed (make-playable.ps1).
  * => Next: s193 f4 remainder — obj2 guest-native art production (or gate the
    P1 upload path in the copy), expected to clear symptoms 2+3; then f5.

## s193 — f4 RE receipt: animation/upload trigger + handler map (docs/RE only)
  * Tooling: WSL objdump is x86-only (cannot -m m68k); no m68k objdump present.
    Used WSL python3 capstone 5.0.7 (CS_ARCH_M68K big-endian) + byte-pattern
    scans for jsr targets (.qwen/tmp/s193-disasm.py / -disasm2.py / -scan.py).
    Disasm from a mid-routine address desyncs — anchor at known entries (the
    ctx+$48 self-write targets) or byte-scan jsr opcodes.
  * TRIGGER pinned: the copy calls $4970 at 26 sites (00821A..008BDE). $4970 =
    gate (link active + type>=4) + ctx+$4C countdown, then jmp (ctx+$48) — the
    pose-handler pointer. Pose handlers (~$D358/$D380, self-chaining via
    move.l #imm,$48(a4)) call $4AF2 (park all), $4B14/$4B36 (unpark), and the
    producers $49B6 (x164) / $49FC (x94) whose jsr sites sit at $D328..$FDxx
    (per-pose tail, OUTSIDE the cut).
  * FRAME TABLE: $4B8C = d0&=FFFF,*4; a0=(ctx+$4E); a1=(a0,d0); a0+=a1;
    count=(a0)+; a1=$FF0000+ctx+$40; loop size=(a0)+->$196E(a1), unpark
    $16EE(a1); then $4BC6 pattern producer. obj2 ctx+$4E = FF1A5C = P1's LIVE
    frame-table ptr (stub) => obj2 reads P1's frame selection = symptom 2.
  * UPLOAD DMA: $4B4C..$4B8A flushes the GLOBAL upload queue $FF045E (head
    $FF045A, staging $FF3852) via $4F86/$4FD0 (VDP DMA). With obj2's
    UNINITIALIZED art state the queued dest/size are garbage => DMA overwrites
    plane B = symptom 3. Consistent with the s192 NODISPATCH-clean bisect.
  * f4 IMPLEMENTATION PLAN (s194): obj2 own frame-table ptr + frame index at
    ctx+$4E (private, not P1 live FF1A5C); own bank ctx+$3E (drop P1 mirror);
    valid/private upload-queue dest for obj2. Acceptance: BG clean (route A/B
    f7000), obj2 pose INDEP of P1 ([COOP2-POSE]), battery Win+Linux OFF EXACT,
    then f5 USER PLAY GATE.
  * No code change, no battery, playable NOT refreshed (docs/RE session,
    s181/s183/s186 precedent). Docs: RAM_MAP s193, ROADMAP 3f s193.
  * => Next: s194 f4 implementation per the plan; then f5.

## s194 — f4 RE: P1-vs-obj2 ctx art-state comparison (docs/RE only)
  * Runtime ctx dump (s189-coop2-loco + appended DUMP_RAM/EXIT, coop2 ON,
    --benchmark 12000; dump lands in exe dir; .qwen/tmp/s194-ctx.py compares
    P1 $FF1A0E vs obj2 $FF1B6E). Findings:
    - obj2 ctx+$4E/$50 = 0011/2EC2 = SAME static ROM frame table $00112EC2 as
      P1 (the stub copies the pointer VALUE, not a live ptr). CORRECTION to
      s193: shared static table base is fine; the mirror comes from the host
      bank/size mirror + frame index, NOT the table base.
    - obj2 ctx+$48 handler = $00032694 (cave copy of source $00A542) vs P1
      $0000A4EA (original): obj2 runs the COPIED handler chain (site-rewritten
      self-chain immediates). Both object-generic.
    - UNINITIALIZED obj2: +0x52=0 (P1 $A620), +0x54=0 (P1 2). +0x54 is a copy
      state countdown, +0x2E copy-written; +0x52 not read in copy/producer/tail
      listings => candidate art/VRAM ptr / upload-dest source, NOT yet proven.
  * Decision: NO speculative code fix (research-first; the project has been
    burned by 5 marker-vs-play gaps). f4 plan refined: one-time init of obj2
    art-state (+0x52/+0x54 + VRAM-bank word) at first spawn, own frame index,
    drop per-frame bank/size mirror; PROVE upload-queue dest valid (OBJ-TL
    $FF045E/$FF3852 + route A/B BG-clean) before claiming. Implementation s195.
  * No code change, no battery, playable NOT refreshed. Docs: RAM_MAP s194.
  * => Next: s195 f4 implementation (init obj2 art-state, prove BG-clean +
    pose INDEP), then battery + f5.

## s195 — upload DEST SOURCE PROVEN (ctx+$52); one-time init REFUTED; battery trims documented
  * Enqueue disasm ($4C7E-$4CFC, capstone): d1=(a0)+ size; **d3=(ctx+$52) = the
    VRAM upload DEST base**; a0=ROM pattern src; queue entry (count,src,d3) to
    head $FF045A (buffer $FF045E..$FF04DE, staging $FF3852), split on $FF0000
    boundary; flush $4B4C -> $4F86/$4FD0 DMA src->dest. obj2 ctx+$52=0 at spawn
    => DMA to VRAM $0 = plane-B pattern region = symptom 3. DEST SOURCE PROVEN.
  * EXPERIMENT knob GENESIS_COOP2_INIT_ART (inert default): one-time copy of
    P1 +0x52/+0x54 into obj2 at first detection ([COOP2-INITART] +52=A620).
    Route A/B f7000 (.qwen/tmp/s195-initart/): background STILL corrupt but grid
    PATTERN CHANGED (brown-hooks -> red/green stripes) => +52 is the dest (moving
    it moved the corruption) but one-time init INSUFFICIENT (guest re-zeros it
    after spawn / more art state uninitialized). REFUTED as a fix. Copying P1's
    $A620 would also clobber P1's art bank. Correct fix = PRIVATE obj2 VRAM bank
    at +52 with matching pattern indices + own frame index = full f4 (s196).
  * Battery (inert knob): Win TOTAL 120, 116 PASS, FAIL = only the 4 pre-existing
    hybrid-drift; Linux 106/106 ALL PASS; OFF f13000 hash
    85BE2764...3227978C EXACT both. Logs: captures-us/battery-win-s195.log,
    /tmp/battery-linux-s195.log.
  * Documented ROADMAP Next Work item 10 (deferred battery maintenance, user OK
    keeping as-is): (a) retire legacy-companion suite (s161-s180, 8 runs/plat)
    only after coop2 f5 play gate + legacy mode=1 retired; (b) reclassify the 4
    hybrid-drift census checks as EXPECTED-DRIFT (classification, not retune).
  * Docs: RAM_MAP s195, ROADMAP 3f s195 + item 10. Playable refreshed.
  * => Next: s196 f4 full (private obj2 VRAM bank + matching pattern indices +
    own frame index; prove BG-clean + pose INDEP), then battery + f5.

## s196 — private-bank experiment: bank/dest mechanism CONFIRMED, not durable
  * Bank/dest relation PROVEN: P1 pattern_idx = ctx+$3E($131) + $FF05CE($400) =
    $531; VRAM upload dest ctx+$52 = $531*32 = $A620. One base drives both the
    producer's pattern indices and the upload destination.
  * Knob GENESIS_COOP2_PRIVBANK=<hex bank> (inert default): per-frame set obj2
    +3E=bank and +52=(bank+$FF05CE)*32; SKIP the P1 size mirror (guest $4B8C
    fills obj2's own sizes). Tested bank=1B1 (dest $B620), replay-best captures
    f6100/6400/6700/7000 (.qwen/tmp/s196-priv1b1/).
  * RESULT: f6400 background CLEAN (authentic forest + correct HUD) => private
    bank DOES stop the plane-B DMA (mechanism confirmed). BUT f7000 background
    CORRUPT again (red/green grid) => NOT durable: guest re-inits obj2 art
    state/bank later in the route (or reuses the private region), so a host
    per-frame poke at the $000776 seam is mis-timed/insufficient. Fix INCOMPLETE.
  * Durable fix (s197): run the GUEST's own bank-assignment/init tail for obj2
    (outside the cut) at the correct point, or extend the copy to include it —
    not a host per-frame poke. Knob kept inert (bisect aid).
  * Battery (inert knob): Win TOTAL 120, 116 PASS, FAIL = only the 4 pre-existing
    hybrid-drift; Linux 106/106 ALL PASS; OFF f13000 hash
    85BE2764...3227978C EXACT both. Logs: captures-us/battery-win-s196.log,
    /tmp/battery-linux-s196.log.
  * Docs: RAM_MAP s196, ROADMAP 3f s196. Playable refreshed.
  * => Next: s197 guest-native bank init for obj2 (durable), prove BG-clean +
    pose INDEP across the route, then battery + f5.

## s197 — durability blocker LOCATED: generic ctx-clear loop $002E9C (RE receipt)
  * OBJ-TL taps obj2 +3E ($FF1BAC) / +52 ($FF1BC0), coop2 ON loco route:
    pc=$002F4A writes $FFFF (alloc sentinel); pc=$002E9C writes $0000 to both
    REPEATEDLY on state transitions; pc=$014974/$09C8DC advance +3E (uploader).
  * Disasm $002E9C = `clr.w -(a4); dbra` — GENERIC object-ctx word-run clear at
    spawn/state-reset. Zeroes the art block for ANY object; P1 then gets a real
    bank from its tail init (outside cut), obj2's never runs => stays 0. This is
    exactly why the s196 host per-frame poke is not durable (zeroed mid-frame).
  * Durable fix (s198) options: (a) guest patch at the enqueue $4C80
    `move.w $52(a4),d3` -> cave stub substituting a private bank when the object
    is obj2 (host-poked obj2-ctx global or ctx+$48-in-cave test); or (b) hook the
    clear's rts path ($002EA2) to run an obj2 bank-assignment right after the
    clear, before the handler uploads. Both keep P1 untouched. Acceptance:
    BG-clean across WHOLE route (f6400+f7000+f13000) + pose INDEP, then battery
    + f5.
  * No code change (RE receipt); no battery; playable NOT refreshed. All coop2
    bisect knobs inert-default. Docs: RAM_MAP s197, ROADMAP 3f s197.
  * => Next: s198 implement the durable obj2 bank assignment (option a or b),
    prove BG-clean + pose INDEP, then battery + f5.

## s198 — enqueue-trampoline attempt CRASHED; kept inert; durable fix still open
  * Implemented option (a) behind knob GENESIS_COOP2_ENQFIX (inert default):
    6-byte JSR trampoline at enqueue $004C80 (move.w $52(a4),d3 [4B] + move.l
    a0,d0 [2B]) -> cave stub @ $03FBB4. Stub: obj2 iff ctx+$48 in
    [030200,033452) => set +3E=$1B1, d3=$B620 (private); else P1 $52 passthrough;
    displaced move.l a0,d0 then RTS.
  * A/B replay-best f6400/8600/10800/13000 (.qwen/tmp/s198-enqfix/): f6400+f8600
    BG CLEAN, but f10800+f13000 BLACK + `[FORCE_INTERP] handler HALT st=3
    PC=$688268/$C13DC1/$C89D6C op=$0000` (garbage PCs) => guest CRASHED mid-route.
    NOT safe; NOT enabled by default.
  * Crash cause UNPROVEN: (i) $03FBB4 zero-run slot owned by another engine
    feature at runtime; (ii) trampoline reg/disp bug; (iii) private-bank DMA
    clobbering a live VRAM region later indirect-jumped. Kept inert so normal
    play + battery unaffected.
  * Battery (knob inert): Win TOTAL 120, 116 PASS, FAIL = only the 4 pre-existing
    hybrid-drift; Linux 106/106 ALL PASS; OFF f13000 hash
    85BE2764...3227978C EXACT both. Logs: captures-us/battery-win-s198.log,
    /tmp/battery-linux-s198.log. Playable refreshed. Docs: RAM_MAP s198,
    ROADMAP 3f s198.
  * => Next: s199 durable fix, safer: verify cave-slot ownership vs ALL engine
    caves; or option (b) hook $002EA2 clear-return to assign obj2 bank (no
    enqueue patch); or extend copy with guest bank-assign tail. Acceptance:
    BG-clean whole route + pose INDEP + NO HALT, then battery + f5.

## s199 — clear-return hook: return-addr bug fixed, but a4-not-ctx freezes P1; kept inert
  * Option (b): tools/s199-clearhook.asm assembled via s163-asm68k.py at org
    $03FBB4 (44B), knob GENESIS_COOP2_CLEARHOOK (inert default); patch $002EA2
    (MOVEM.L (A7)+,D0-D7/A0-A3 ; RTS = 6B) -> JSR $03FBB4. Stub: displaced MOVEM,
    save D0, discriminate ctx+$48 in cave range, obj2 => +3E=$1B1/+52=$B620,
    restore D0, RTS.
  * v1 CRASHED (HALT PC=$FF182E=RAM): displacing the RTS made stub RTS return to
    $002EA8 (next ROM routine) not caller. Fixed with ADDQ.L #4,A7 (drop JSR ra)
    before RTS. v2: NO HALT.
  * v2 FROZE game: f6400/8600/10800/13000 identical spawn scene score 0
    (.qwen/tmp/s199-clearhook2/). Cause: at clear RETURN a4 = cleared BLOCK START
    (loop decrements a4), NOT ctx base => discriminator `(48,a4)` reads garbage,
    can match cave range for P1 => writes private bank into P1 => P1 corrupted /
    frozen. BG clean but unplayable. NOT safe; kept inert.
  * Battery (knob inert): Win 120/116 + only 4 pre-existing hybrid-drift FAIL;
    Linux 106/106 ALL PASS; OFF f13000 hash 85BE2764...3227978C EXACT both.
    Logs: captures-us/battery-win-s199.log, /tmp/battery-linux-s199.log.
    Playable refreshed. Docs: RAM_MAP s199, ROADMAP 3f s199.
  * => Next: s200 durable fix with a RELIABLE obj2 discriminator at the clear
    (a4=block start at return): compare cleared range vs host-poked obj2-ctx
    global, or hook clear ENTRY (a4=block end,d6=count), or extend the copy with
    the guest bank-assign tail. Acceptance: BG-clean whole route + pose INDEP +
    no HALT + P1 progresses, then battery + f5.

## s200 — bank ALLOCATOR fully mapped; clean durable fix identified (RE receipt)
  * OBJ-TL on P1 +3E ($FF1A4C) / +52 ($FF1A60): after each $002E9C clear, P1's
    bank re-assigned by pc=$0032D2 (+3E=$131) / pc=$00322A (+52=$A620).
  * Disasm $3200-$32E0: guest object-generic allocator. $3208 = jsr $13AC
    (frame-table) -> +4E=a0; bsr $3274; d7=+3E+$FF05CE; *32 -> +52. $3274 scans
    free-slot table $FF02BC (0xCF words), marks slot used, returns idx d2;
    $32CE +3E = d2+$131. P1 slot0 => $131/$A620. $3244 variant bank=(ctx+$0A)*
    $58+$C.
  * CLEAN DURABLE FIX (s201): invoke guest $3208 for obj2 whenever obj2+3E==0
    (post-spawn / post-clear). Allocates NEXT free slot (slot1 => $132/$A640) =
    PRIVATE bank, marks used, sets +4E/+52 consistently; object-generic so no
    discriminator/constant guessing. Add to coop2 per-frame stub (or clear-hook
    with reliable discriminator): obj2 found & +3E==0 -> JSR $3208, a4=obj2 ctx.
    Replaces ALL host bank/size pokes + the mirror (symptom 2): obj2 own bank +
    guest $4B8C fills own sizes/patterns from own frame index.
  * Acceptance (s201): BG-clean whole route + P1 progresses + no HALT + obj2
    pose INDEP + renders from private bank; then battery + f5.
  * No code change (RE receipt); no battery; playable NOT refreshed. Docs:
    RAM_MAP s200, ROADMAP 3f s200.
  * => Next: s201 implement the guest-allocator invocation for obj2; verify;
    battery + f5.

## s201 — enqueue-alloc (guest $3208 for obj2): no HALT + obj2 renders, but FREEZE + top junk band; kept inert
  * tools/s201-enqalloc.asm @ $034140 (coop2 stub gap), knob
    GENESIS_COOP2_ENQALLOC (inert default); patch $004C80 -> JSR stub. obj2
    (+48 in cave) & +3E==0 => MOVEM-save, JSR $3208, MOVEM-restore, d3=+52; P1
    passthrough; displaced move.l a0,d0; addq#4,a7; rts.
  * A/B replay-best f6400/8600/10800/13000 (.qwen/tmp/s201-enqalloc/): NO HALT;
    TWO Boogermans render; forest mostly clean. BUT junk band across top rows,
    and f8600==f13000 identical score 0 => FROZE (P1 not progressing). NOT safe.
  * Causes: $32CE +3E=slot+$131 => obj2 slot1 $132 only 1 tile from P1 $131 (not
    separated; $3244 variant uses *$58 spacing) => obj2 art overlaps P1/BG top
    rows; $3208 jsr $13AC / slot-table mark side-effects freeze P1.
  * ALL guest-side attempts now failed verification (s198 enq-const crash, s199
    clear-hook freeze, s201 enq-alloc freeze+junk). Kept inert. DECISION POINT
    for user: (a) invest in deeper RE (VRAM layout + allocator side effects +
    correct per-player bank spacing) for a durable cosmetic fix; (b) ship coop2
    with known cosmetic limits behind the flag; (c) defer co-op cosmetics.
  * Battery (knob inert): Win 120/116 + only 4 pre-existing hybrid-drift FAIL;
    Linux 106/106 ALL PASS; OFF f13000 hash 85BE2764...3227978C EXACT both.
    Logs: captures-us/battery-win-s201.log, /tmp/battery-linux-s201.log.
    Playable refreshed. Docs: RAM_MAP s201, ROADMAP 3f s201.
  * => Next: user decision (a/b/c); if (a) s202 = VRAM-layout + allocator
    side-effect RE then correct private-bank assignment; then battery + f5.

## s202 — deeper RE (user chose a): VRAM map + enq-patch crash ROOT-CAUSED
  * VRAM map (DUMP_VRAM coop2 OFF @gameplay): 64KB nearly full; free private
    region $0B000-$0B800 (6% nonzero); P1 art $A620 ends below it. Private bank
    $1B1 => dest $B620 verified free.
  * enq-const crash isolations (all STILL crashed, identical garbage PCs):
    slot $03FBB4->$034140 (refutes slot collision); CMPA.L->CMPI.L on D0
    (s202-enqconst.asm, refutes unimplemented-CMPA); NOP +3E write (refutes bank
    write); PURE PASSTHROUGH trampoline (no writes) ALSO crashed (HALT st=1
    PC=$03778E op=$FFFF). => the JSR-at-$004C80 patch MECHANISM is unreliable in
    FORCE_INTERP (stale pre-decoded block cache for mid-block ROM patch).
    Root-causes s198/s202 crashes.
  * $002EA2 clear-return patch (s199) mechanically fine (no staleness crash);
    its failure was logic (a4=block start). => viable durable hook = $002EA2 (or
    the already-patched $000776 stub), NOT $4C80.
  * s203 plan: clear-return hook @002EA2 + RELIABLE obj2 discriminator (host-
    poked obj2-ctx global; recover ctx from block start) + private bank
    $1B1/$B620 (or guest $3208 with recovered ctx). Acceptance: BG-clean whole
    route + P1 progresses + no HALT + obj2 pose INDEP; battery + f5.
  * ENQFIX knob kept inert (broken mechanism); constants restored.
    tools/s202-enqconst.asm added (CMPI variant, for the record).
  * Battery (knobs inert): Win 120/116 + only 4 pre-existing hybrid-drift FAIL;
    Linux 106/106 ALL PASS; OFF f13000 hash 85BE2764...3227978C EXACT both.
    Logs: captures-us/battery-win-s202.log, /tmp/battery-linux-s202.log.
    Playable refreshed. Docs: RAM_MAP s202, ROADMAP 3f s202.
  * => Next: s203 clear-return hook with reliable discriminator; verify; battery
    + f5.

## s203 — clear-return hook v3: BG CLEAN but game FREEZES; kept inert; decision left to user
  * tools/s203-clearhook.asm @ $03FBB4, knob GENESIS_COOP2_CLEARHOOK; patch
    $002EA2. At clear return a4=block start; recover ctx via handler ptr at
    (a4+$0A) [block=ctx+3E] or (a4+$48) [block=ctx]; obj2 match => +3E=$1B1 /
    +52=$B620 (free region). Displaced MOVEM + ADDQ#4,A7 + RTS.
  * A/B replay-best f6400/8600/10800/13000 (.qwen/tmp/s203-clearhook/): NO HALT;
    background CLEAN (no junk band) => private-bank-at-clear-return stops the
    plane-B DMA durably (BG mechanism SOLVED). BUT f8600==f13000 identical score
    0, P1 idle at spawn => FREEZES. NOT playable; kept inert.
  * Freeze cause UNPROVEN (candidate: hook side-effect on P1's post-clear $3208
    bank assignment, or obj2-with-valid-bank shared-state interaction). Remaining
    blocker = freeze (separate shared-state issue), not the BG.
  * User absent for s203/s204; instructed "proceed s204 only if no decisions".
    A decision IS required (b ship-with-limits / c defer / a-continue root-cause
    freeze) => STOPPED after s203; decision left to user. All fix knobs inert.
  * Battery (knobs inert): Win 120/116 + only 4 pre-existing hybrid-drift FAIL;
    Linux 106/106 ALL PASS; OFF f13000 hash 85BE2764...3227978C EXACT both.
    Logs: captures-us/battery-win-s203.log, /tmp/battery-linux-s203.log.
    Playable refreshed. Docs: RAM_MAP s203, ROADMAP 3f s203.
  * => Next: user decision (b/c/a-continue). If a-continue: s204 root-cause the
    freeze (OBJ-TL P1 bank/worldX with CLEARHOOK on vs off); then battery + f5.

## s204 — user chose A: freeze localized to P1 MID-LEVEL STALL (worldX $01F5)
  * OBJ-TL (CLEARHOOK on, replay-best): P1 worldX $FF1A24 advances to $01F5 by
    ~f1042 then STALLS; P1 bank assigned normally ($131 @f78 pc=$32D2). Mode
    word $FF0244 tap only caught word writes (gameplay mode = byte write at
    $FF0245, untapped) => earlier "mode never 10" was a tap artifact, not cause.
  * => freeze = P1 mid-level stall once obj2 has a valid private bank and its
    uploads become active. Leading hypothesis: obj2's active pattern uploads
    saturate/disturb the SHARED upload queue ($FF045E/$FF3852)/shared art state,
    starving P1 => stall. BG stays clean (private dest). Root-cause still open.
  * No code change (RE); knobs inert. Docs: RAM_MAP s204, ROADMAP 3f s204.
    (s203 battery still running at write time; commit s203 code + s204 docs on
    its completion.)
  * => Next (s205 if A continues): OBJ-TL upload queue head/tail $FF045A/$FF045E
    + P1/obj2 enqueue PCs to confirm queue starvation; gate obj2 uploads (only
    on pose change) or private queue; acceptance unchanged; battery + f5.

## s205 — freeze ROOT-CAUSE CONFIRMED: shared upload-queue saturation by obj2
  * OBJ-TL (CLEARHOOK on, replay-best) queue head $FF045A / tail $FF045E: head
    pinned $00FF (FULL) from f78 (pc=$004B84 writes $FF every ~2f); tail cycles
    $0000/$01D0. => obj2's active uploads SATURATE the shared queue; P1 starves
    => mid-level stall (worldX $01F5). FREEZE ROOT-CAUSE CONFIRMED.
  * Fix direction (s206): gate obj2 enqueue to pose-change only, or private
    queue (patch enqueue $4C80 + flush $4B4C globals for obj2). $4C80 mid-block
    patch stale-cache unreliable (s202); patching at BOOT (before decode) may
    avoid staleness — test. Acceptance unchanged; battery + f5.
  * No code change (RE); knobs inert. Docs: RAM_MAP s205, ROADMAP 3f s205.
  * => Next: s206 implement obj2 upload gating / private queue (boot-time patch);
    verify whole route; battery + f5.

## s206 — freeze ROOT-CAUSE CORRECTED (CLEARHOOK stub stack bug) + FIXED; s205/s202 retracted
  * RETRACTED s205 "queue saturation": $FF045A is a LONG write-ptr; OBJ-TL splits
    long writes into two word taps (glue.c obj_tl_note) so a tap on $FF045A reads
    the always-$00FF HIGH word, not a fullness flag (real low word = $FF045C).
    At the s203 freeze the queue was EMPTY ($FF045A long=$00FF045E, count 0).
  * RETRACTED s202 "stale block cache": m68k_interp decodes every instruction live
    from g_rom (busview/m68k_decode); no pre-decoded cache exists.
  * REAL cause (measured): stuck PC=$004326/$004380 A4=P1 A0=obj2 = P1 contact-scan
    $0042F6 walking the arena by link stride; obj2 link=$0000 (stride 0, active)
    => a0+=0 infinite loop (allocator $002E30 same). obj2 link=0 because create
    $002D38 read template 0: A1 CLOBBERED by the CLEARHOOK stub — its displaced
    MOVEM.L (A7)+ ran with the patch JSR's return addr ON TOP of the saved regs,
    restoring shifted garbage into D0-D7/A0-A3. Trace: [S206-HOOK] a4=FF1B6E then
    [S206-CREATE] a1=000000 tmpl=0000 (without CLEARHOOK a1=$7F72 tmpl=$0058).
    Corrupted returns also explain the garbage-PC HALTs (s198 class).
  * FIX: s203-clearhook.asm / boogerman_coop2.c clearhook[] — ADDQ.L #4,A7 FIRST
    (drop JSR ra), THEN displaced MOVEM, RTS to clear's caller (no end ADDQ).
    Reassembled bytes verified vs C array (branch offsets unchanged). Temporary
    create/hook instruction-hook diagnostic added then REMOVED; interim stub
    link-poke + per-frame stride guard REVERTED (fix is purely the hook stack).
  * PROVEN (CLEARHOOK on, replay-best): create tmpl=$0058 (A1 intact); obj2 ctx
    found resume=$0312BA; COOP2-SETTLE wy=$E8; COOP2-INDEP2 p1=$0083->$0637
    objx=$0098; TWO whole Boogermans render f6600 (.qwen/tmp/s206-two); spin_yields
    climbs ~123381 (no install freeze). BG clean at spawn f6400 but grid RETURNS
    by f6600 => s203 "BG durably solved" RETRACTED (host bank mirror + CLEARHOOK
    discriminator not durable) = f4 remainder.
  * REMAINING (f6): ~f10500 HALT entry=$004DF0 (V-int) jsr (a0) garbage
    $688268/$C13DC1/$C89D6C; obj2 ctx wiped at a level transition (s170
    arena-churn), descriptor base ctx+$40 garbage => wx producer $004C0E writes
    queue ptr $FF045C => V-int table garbage. f6 = transition respawn/re-init.
    CLEARHOOK stays inert-default.
  * Battery (knobs inert): Win 120/116 + only 4 pre-existing hybrid-drift FAIL;
    Linux 106/106 ALL PASS; OFF f13000 hash 85BE2764...3227978C EXACT both.
    Logs: captures-us/battery-win-s206.log, /tmp/battery-linux-s206.log.
    Playable refreshed. Docs: RAM_MAP s206 (+s205 SUPERSEDED), ROADMAP 3f s206,
    FEEDBACK F-014.
  * => Next: f6 transition lifecycle (obj2 respawn across arena churn) + f4
    durability (guest-native bank/pose/size); then battery + f5.

## s207 — CLEARHOOK discriminator hardened (resume PC); BG-junk narrowed to VRAM pattern collision
  * CLEARHOOK discriminator now uses the RESUME PC (ctx+4, always cave for obj2)
    instead of the +48 handler ptr, which self-chains to original ROM on some
    states and missed clears (s203). candidate1 (a4-$3A) [block=ctx+3E],
    candidate2 (a4+4) [block=ctx]. Reassembled bytes verified; branch offsets
    unchanged. s203-clearhook.asm + boogerman_coop2.c clearhook[].
  * BG-junk root cause NARROWED (measured): with CLEARHOOK+PRIVBANK=1B1 the grid
    still returns by f6600. It is NOT +52==0 on clear frames (resume discriminator
    matches every clear), NOT a plane-B 68K->VDP DMA (DMA trace: only sprite-table
    F000 uploads), NOT obj2 writing the nametable directly (VRAM trace: no cave-PC
    writes to $C000-$EFFF). Leading hypothesis (INFERRED, not yet proven): obj2's
    hardcoded private bank $B620 overlaps BG PATTERN tiles the guest streams into
    $0B000-$0B800 as the level scrolls (s202 "free region" map valid only at spawn)
    => obj2 art overwrites live BG patterns => grid. Fix needs guest-native bank
    RESERVATION (mark slot used in the allocator so BG won't reuse it) or a
    truly-free region — a deeper allocation change, deferred.
  * Temporary DMA/VRAM traces added to genesis_vdp.c then REMOVED (file pristine).
  * Battery (knobs inert): Win 120/116 + only 4 pre-existing hybrid-drift FAIL;
    Linux 106/106; OFF f13000 hash 85BE2764...3227978C EXACT both. Logs:
    captures-us/battery-win-s207.log, /tmp/battery-linux-s207.log. Playable refreshed.
  * => Next: DECISION POINT — f4 BG (guest bank reservation) + f6 (transition
    respawn) are hard multi-session problems; choose continue-deep-debug vs
    ship-experimental-with-limits vs pause-coop2.

## s208 — f4 BG: ownership-reservation + integration/parallax RULED OUT; writer still unknown
  * User chose keep-fixing (guest-native). Tested GENESIS_COOP2_RESERVE (mark
    obj2's 16 art tiles used in the $FF02BC VRAM-ownership bitmap each frame,
    CLEARHOOK+PRIVBANK=1B1): BG grid UNCHANGED at f7600 => BG streaming does not
    respect that bitmap for this region (or the grid is not a collision).
    RESERVE knob REVERTED (refuted); tree restored to s207.
  * Also ruled out: integration $002752 (type>=2, writes only world/coll box) and
    parallax/row-mirror $0027FE (type>=3, writes only obj2's own descriptors
    $178E/$182E) — neither touches BG. So the grid writer is still unidentified;
    next RE should target VDP register / scroll / nametable-base writes by the
    copy (via the $FF0202 helper) or a camera conflict.
  * No durable code change (RE receipts). Battery unchanged (s207). Knobs inert.
  * => Next: DECISION POINT (f4 writer RE is deep; f6 transition respawn separate).

## s209 — f6 transition HALT FIXED (deferred re-create + static frame-table + host guard)
  * Delegated deep RE to paid DeepSeek worker (user authorized; privacy override =>
    paid, not free). Worker measured: mode-commit $005062 runs arena reset $002F38
    (FFFF-fills $FF1A0E..$FF220E) at ~f10487, re-creates P1; the coop2 stub re-creates
    obj2 ~12f later but copies $FF1A5C (P1 ctx+4E) BEFORE P1's $003208 sets it that
    frame => obj2 +4E=0 => $4B8C garbage count (~1700) => runaway producer writes
    pattern/size words over the descriptor rows AND arena (ctx+40 base smashed) =>
    $004C0E wx-producer writes the upload-queue ptr $FF045C => flush walks RAM =>
    V-int $004DF0 jsr (a0) garbage => HALT. (Corrects s206 "cull/contact wipe": it is
    the mode-commit arena reset; garbage base is downstream of the null frame table.)
  * FIX (guest-native stub s188-coop2-cave.asm / s_coop2_stub[], 294B, verified vs
    assembler): (1) TST.L $FF1A5C / BEQ done before create (defer until P1 art ready,
    1-frame cost); (2) after the +4E copy, TST.L (4E,a4)/BNE + MOVE.L #$00112EC2
    static fallback. Plus host guard in boogerman_coop2_frame: if ctx+4E==0 poke
    $00112EC2; if ctx+40 not $FFFF and >$74 poke $001E.
  * VERIFIED: replay-best --benchmark 13001, coop2 ON: NO HALT, RUN_DONE frames=13001,
    P1 worldX -> $13A0 (through the transition), spin_yields 152688 climbing.
    .qwen/tmp/s209-f6.log. BG grid (f4) still present without CLEARHOOK — separate.
  * Battery: Win 120/116 + 4 pre-existing hybrid-drift FAIL; OFF f13000 hash
    85BE2764...3227978C EXACT. Linux pending. .qwen/tmp/s209-f6.log.
  * => Next: f4 BG durability (free-region worker running); then battery + f5.

## s210 — f4 BG-grid FIXED guest-native: reserve private art bank via guest $003274
  * Paid DeepSeek worker (follow-up) delivered the authority correction: VRAM BYTE
    occupancy is NOT the allocator authority (freed slots keep stale art); the
    ownership bitmap $FF02BC is. Object-art pool = $A620-$BFFF (207 slots, slot i bank
    $131+i, dest $A620+i*32); level tileset $0000-$7FFF; planes $C000+. No BG pattern
    streamer exists — all dynamic pattern art allocates via $003274. So the s208
    per-frame $FF02BC poke could not evict owners; the correct reservation is calling
    $003274 at obj2 creation.
  * FIX (s188-coop2-cave.asm / s_coop2_stub[], 330B verified vs assembler): after the
    frame-table setup, pre-seed +3E=P1 live bank ($FF1A4C) as failure fallback, then
    D0=45 (max single-pose span, P1 tiles $531-$55D) + JSR $003274 (guest first-fit,
    marks $FF02BC, sets +3E), then +52=(+3E+$FF05CE)*32. Level-1 => +3E=$172/+52=$AE40
    (slots 65-109, free whole route; peak demand 157+45=202<=207). NOT hardcoded
    (sewers re-create yields first-fit result). ENQFIX/ENQALLOC inert slot moved
    $034140->$034160 (stub grew past it).
  * coop2_frame: default now GUEST-NATIVE — the per-frame P1 bank/size mirror is opt-in
    (GENESIS_COOP2_MIRROR) so it cannot overwrite the reserved bank / obj2's own sizes.
  * VERIFIED: coop2 ON default, replay-best: obj2 +3E=$0172/+52=$AE40 (OBJ-TL), BG CLEAN
    at f6400/f7600 (proper forest, no grid; .qwen/tmp/s210-f4), no HALT, RUN_DONE
    frames=10001, INDEP2 p1=$0083->$0637. f6 (s209) + f4 (s210) both hold.
  * Battery: first Win run flagged coop2-anim-family (hardcoded 0531 = P1 bank $131);
    obj2's private bank $172 emits 0572 (verified player family 05xx + animates). The
    check expectation was outdated (written for the mirror), NOT a regression: updated
    regression-win.ps1 + regression-linux.sh to match the bank-agnostic player family
    05[0-9A-F][0-9A-F]. Re-run: Win 120/116 + 4 drift, Linux 106/106, OFF EXACT both.
    Committed 5522f0a, pushed; playable refreshed.
  * => Next: battery + f5 user play gate (co-op now BG-clean + transition-safe).

## s211 — f5 play-test RECEIPT (docs only): locomotion/render PASS, actions FAIL => F-015
  * User play-test of the s210 playable build (2026-12-28). CONFIRMED: P2 distinct
    walk/jump animations, jump/walk speed parity with P1, branch/platform jumps,
    BG clean. => f4 BG + locomotion independence user-verified (F-014 core resolved).
  * OPEN (F-015, new): (a) crouch (P2 DOWN) no-op; (b) burp attack no-op; (c) throw
    attack works exactly ONCE then ALL P2 stops (reproduced 2x). CONFIRMED: P2 sprite
    FROZEN visible, P1 fine => obj2-LOCAL stall (throw handler/state never completes
    or stuck resume PC; NOT the s209 arena-smash class). Needs-info: feedback replay
    zip; burp/throw button mapping.
  * PLAN (no code this session): f6 interaction RE, delegated to paid DeepSeek worker
    (standing authorization; privacy override => paid). Tasks: (1) map the copy's
    crouch/burp/throw handler PCs + the P2 input->action mapping (which pad bits gate
    each; why crouch/burp no-op); (2) root-cause throw-once-then-stop (shared
    projectile/damage global side effect vs obj2 ctx smash, cf. s209 runaway class);
    (3) propose guest-native minimal fixes. Then integrate + per-item probes +
    battery + f5 re-gate. Docs: FEEDBACK F-015 (+F-014 status), ROADMAP 3f f5/f6 + s211.
  * No code change; no battery run (receipt/plan only).
  * => Next: s212 f6 interaction RE (F-015) via paid worker; then fix + battery + f5.

## s212 — f6 F-015 actions ROOT-CAUSED + FIXED (cut extension + crouch/burp/throw overrides)
  * Deep RE delegated to the paid DeepSeek worker (re-worker-paid, Agent tool,
    BACKGROUND; privacy override => paid not free, per s211 standing authorization).
    Main thread VERIFIED the report via capstone disasm (s165-m68k.py) + OBJ-TL
    runtime taps BEFORE integrating (treat output as evidence, not truth).
  * ROOT CAUSE (all three F-015 symptoms, one mechanism): the coop2 minimal cut
    [0080AE,00B300) idle-redirects every continuation/branch targeting >= B300.
    The action-completion handler 00B37E (`move.w #$ffff,$56(a4); jsr $49aa; bra
    self`; 00D226 = byte-identical twin) sits just ABOVE the cut and is the ONLY
    writer of the ctx+0x56=-1 done-flag (and ctx+0x4c=-1 via $49AA) that the
    throw/crouch/burp state loops wait on. (c) Throw: 00B09A `bra B37E` was
    BRANCH_IDLE => obj2 stuck in the 009F7A `tst $56; bpl` WAIT LOOP after one use
    (NOT a stuck resume PC / arena smash). (a) Crouch: pose handlers B9EE/B848/
    BA04/B85E + stand-up BA12 above cut => idle pose; ALSO release-compare 008778
    `cmpi.l #BA12,$48; bge` always taken (idle handler 0x0325E4 > BA12) so
    DOWN-release never stood up. (b) Burp: held-C 0098E4 `#B38E` above cut => idle;
    a 1-frame tap ran the B2A6 spawn then fell off the cut end B300 -> PC 0x033452
    op FFFF => interpreter HALT. Handler protocol: $4970 dispatch via ctx+0x48;
    $49B0 yield / $49AA yield+timer-1. Button map: throw=A (FF023C), burp=C
    (FF023E), crouch=DOWN.
  * FIX (guest-native; P1 bytes untouched; OFF installs nothing):
    (1) cut extended [0080AE,00B38E) — copy 13024 B, COOP2_COPY_END 0x0334E0; the
    B300-B38E tail = completion handler + burp sound/spawn staging (inline data
    copied verbatim). The 4 escape branches (00B09A/00B120/00A572 -> B37E, 00B2BE
    -> B30C) become in-cut (contiguous copy keeps original displacement).
    (2) tools/s188-gen-sites.mjs: CUT_END B38E + CONT_OVERRIDE class/sites — burp
    held-C 0098E4 -> B264 copy 0x0333B6; crouch 008664/008682/008612/008630 -> C0
    stub 0x034220, 008796 + NEW release-compare 008778 -> C1 stub 0x034250;
    from-crouch 0099CA -> B264, 009F9C -> ACBE 0x032E10, 009FAE -> AC86 0x032DD8.
    Regenerated boogerman_coop2_sites.h 262 -> 259 sites; diff vs backup = ONLY
    intended changes. (3) tools/s212-crouch-stubs.asm (NEW): C0 = frames $32/$33 ->
    in-cut A96A hold (0x032ABC); C1 = frame $32 -> in-cut B37E completion
    (0x0334D0). Assembled + verified vs s163-asm68k.py. (4) boogerman_coop2.c:
    CUT_END/COPY_END, C0/C1 arrays + install writes, s_coop2_stub[] scan bound
    033452->0334E0 (verified == assembler, 330 B), inert ENQFIX/ENQALLOC/CLEARHOOK
    bounds updated. s188-coop2-cave.asm scan bound + comments updated.
  * PROBE PROOF (tools/s212-coop2-actions.input, GENESIS_COOP2=1, OBJ-TL
    23C/23E/FF1BC4, capture-to 8600 --capture-every 8600, P1 idle): crouch pose
    changes (res=03088C) + stands up on release; burp x2 animates (res=031AD8) +
    meter FF023E 0x20->1F->1E (pc 00F2C6); throw x3 animates (res=0320B0) + ammo
    FF023C 0x20->1F->1E->1D (pc 00F0AC); B37E-copy pc=0334D0 writes ctx+0x56=FFFF
    x6 (crouch stand-up f6795 + burp f6889/7009 + throw f7113/7233/7353); obj2
    WALKS after the throws ([COOP2-XMOVE] dir=+1 0098->01EF, INDEP1); no HALT;
    RUN_DONE frames=8601 state=5613a0974c3072e3 (tapped == untapped, deterministic).
  * BATTERY: +8 coop2-actions checks/platform (spawned/crouch/throw-pose/
    throw-responsive/ammo-3throws/burp-drain/nohalt/done). Win 128 checks 124 PASS
    + ONLY the 4 pre-existing hybrid-drift FAILs (Next Work 8); Linux 114/114 ALL
    PASS. OFF f13000 hash EXACT both 85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C.
    Existing coop2 ground/loco/anim checks still PASS (no locomotion/BG regression).
    Logs native/captures-us/battery-win-s212.log + /tmp/battery-linux-s212.log.
  * PITFALLS: (1) this engine's capture mode PACES ~60 fps (NOT turbo); a run
    WITHOUT --capture-every N writes a PNG per frame and crawls (~20 fps) — always
    pair --capture-to N --capture-every N (the canonical battery already does).
    (2) Worker claimed the generator's disasm captures were absent — they ARE on
    disk (native/captures-us/s187d1+s188d1-disasm.txt), so the site table
    regenerated cleanly (verify worker claims). (3) Worker's crouch-compare numeric
    justification had a slip (0x0334DC is NOT >= 0x034250) but the fix works via the
    ctx+0x56<0 exit at 008766 — confirmed by probe. (4) The extended tail has inline
    sound/spawn data that desyncs linear disasm — copy raw bytes, do NOT feed it to
    the generator's linear parser.
  * RESIDUALS: crouch/burp VISUAL feel awaits the f5 user play re-gate (s132:
    markers alone don't prove feel). Other out-of-cut action paths (air flick etc.)
    still carry the same numeric handler-compare hazard — out of scope for F-015.
    Damage/invuln + camera-leash carry-over still queued (obj2 hit gate ctx+2C=0).
  * Docs: FEEDBACK F-015 (fix landed), ROADMAP 3f f6 + s212 note, ANCHORS "f6
    (s212)", RAM_MAP s212. Tooling: s212-crouch-stubs.asm, s212-coop2-actions.input,
    s188-gen-sites.mjs CONT_OVERRIDE.
  * => Next: f5 USER PLAY RE-GATE (co-op crouch/burp/throw feel); then f7 retire
    legacy companion + ship. playable/ refreshed this session.

## s213 — f5 PLAY RECEIPT: F-015 core user-verified FIXED; new F-016/017/018 (docs only)
  * User play-tested the s212 playable build (co-op). RECEIPT:
    PASS: P2 crouch works; P2 burp works; P2 throw works MULTIPLE times with no
    control loss (the F-015(c) stall is gone); P2 mid-air throw (during jump)
    works; P2 burp/throw damage and kill enemies; camera follows P1 and P2 can go
    off-screen + catch up — user: "absolutely correct behavior to me" (=> the
    queued camera-leash sub-item is CLOSED, not wanted).
    NEW GAPS: (F-016) crouch+throw gives STANDING throw not crouching throw; no
    P2 idle animation (P1 has it); no strong burp (hold-then-release; general burp
    plays on press instead); no fart (crouch+burp); no strong fart. (F-017) P2
    can't be hurt by enemies; can't pick up items; can't jump on jump pad; can't
    activate checkpoint. (F-018, GAME-BREAKER) P2 slides the green slimy rope with
    correct animation BUT at the rope tip the game FREEZES FOR BOTH players; in the
    later multi-rope tip-to-tip sequence, P2 jumping there freezes ONLY P2 (P1 moves).
  * F-015 => FIXED s212 + USER-VERIFIED s213 (three original symptoms closed).
    New entries F-016 (action repertoire), F-017 (world interaction), F-018 (rope
    freeze, top priority) added to FEEDBACK; ROADMAP 3f f6 + Next Work CURRENT line
    + s213 note updated. All new gaps are the same minimal-cut residual family
    (escape-redirect / numeric-handler-compare) EXCEPT F-017 which is interaction
    carry-over (hit gate ctx+2C=0 + missing world-object handlers).
  * DECIDED NEXT (not started, per user "do not start actual work"): (1) F-018
    rope freeze RE+fix FIRST (game-breaker); (2) F-016 action repertoire; (3) F-017
    world interaction. Each via paid DeepSeek RE (background) -> harness verify ->
    guest-native fix -> battery -> f5 play gate. Open design question for F-017:
    P2 lives/health/death model when P2 becomes mortal.
  * No code change; no battery run; no make-playable (docs-only receipt, per the
    s160 memory rule). Questions for the user: F-018 repro aid (level + replay/save);
    F-017 damage design; near-term milestone scope.
  * USER ANSWERS (s213 follow-up): milestone = **FULL PARTNER IN ONE GO** (F-018 +
    F-016 + F-017 all fixed before co-op ships); F-018 repro = **feedback replay zip**
    (user providing; level TBD). F-017 damage design (P2 lives/health/death) deferred
    to the F-017 slice.
  * => Next: user drops the replay zip -> s214 F-018 rope-freeze RE (paid worker,
    replay-driven repro) + fix; then F-016, then F-017. Work NOT started (user: "do
    not start actual work" this turn).

## s214 — F-018 rope-slide FREEZE root-caused + FIXED (below-cut branch overflow -> trampoline)
  * User dropped logs_F-018.zip (playable/boogerman-engine-win64). RE done in the MAIN
    thread (the faithful replay made the root cause directly accessible; no worker
    needed). Replay = from-boot session, 6292 executions, [cheats] lives=1 (infinite
    lives ON, load-bearing), [coop] mode=0.
  * REPRO (saved playable exe, fingerprint a75250ee; live settings.ini restored into
    GENESIS_USER_DIR; GENESIS_COOP2=1 GENESIS_REPLAY_RECORD=0; --replay-diagnostic
    --benchmark): all 6292 recorded executions MATCHED; [FORCE_INTERP] HALT st=1
    PC=$0380A8 op=$FF00 at ~f5933 (rope tip); spin_yields flat after => both players
    frozen. OBJ-TL: obj2 resume in rope wait loop copy-of-009E9C/009EAE
    (0x031FEE/0x032000); handler chain in original ROM 00C5AC+ (rope anim, above cut).
  * ROOT CAUSE: rope-exit branch 009EA4 `bne.w $80A8` (and 009BFC), taken when the
    $453e overlap query returns nonzero at the rope tip. $80A8 = jsr $3a14 (yield) +
    fall into coroutine head 0080AE, BELOW cut start 0080AE. The s188 generator rule
    (d) below-cut BRANCH_SHIFT disp=T-(addr+2)-DELTA is BROKEN: a 16-bit branch from
    the copy ($031FF6) cannot reach $0080A8 (~$28000 > ±$8000); disp wraps to $60B0 ->
    target $0380A8 (garbage) -> interpreter HALT. (s188 "all callees object-generic"
    did not cover below-cut BRANCH targets.)
  * FIX (guest-native; P1 untouched; OFF installs nothing): cave trampoline $034260
    (s_coop2_rope_tramp[] in boogerman_coop2.c; source tools/s214-rope-tramp.asm;
    assembler-verified 4eb900003a144ef900030200) = jsr $3a14 (yield; resume:=$034266)
    + jmp $030200 (obj2 head copy). Generator rule (d) below-cut now redirects to
    ROPE_TRAMP $034260 (guard T==$80A8 else error). Sites 009BFC disp $2510 / 009EA4
    disp $2268 (both land $034260, within 16-bit range). Regenerated 259 sites, 0 errors.
  * HEADLESS PROOF (fixed exe): replay refuses a rebuilt exe (BUILD fnv check,
    diagnostic_replay.c:351). Workaround: sed the replay BUILD fnv a75250ee->a17331e5
    PRESERVING LF (PowerShell Set-Content CRLF breaks the strict sscanf line check) +
    rename .sav/.config.ini/.mods.txt sidecars. Fixed exe matches to execution 5933
    EXACTLY, then FIRST DIVERGENCE cpu/scheduler (NO HALT); OBJ-TL resume at f5933 =
    $034266 (trampoline+6) => obj2 yields + re-enters head (responsive). Logs
    .qwen/tmp/s214-{repro,fixverify,fixtap}.log. Replay is user-confidential/local-only
    (gitignored), NOT committed; no replay-based battery check (not repo-reproducible).
  * BATTERY: Win 128 checks 124 PASS + ONLY the 4 pre-existing hybrid-drift FAILs;
    Linux 114/114 ALL PASS. OFF f13000 hash EXACT both
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C. All coop2
    ground/loco/anim + 8 actions checks PASS (no trampoline regression). Logs
    native/captures-us/battery-win-s214.log + /tmp/battery-linux-s214.log.
  * PITFALLS: (1) below-cut BRANCH targets are out of 16-bit range from the cave copy —
    the s188 BRANCH_SHIFT formula silently wraps; any future below-cut branch needs a
    trampoline (generator now errors on non-$80A8 below-cut targets). (2) replay BUILD
    fnv must match the exe; sed it (LF-preserving) to drive a fixed exe with recorded
    input; CRLF re-encoding corrupts the replay. (3) infinite-lives cheat is
    load-bearing for this replay — restore the LIVE settings.ini, not the sidecar.
  * RESIDUAL: the multi-rope tip-to-tip P2-only freeze (user-reported) was NOT in the
    replay; both rope-exit branches are patched so it may be resolved, but the f5 user
    re-test must confirm that specific spot (grab a replay if it persists). F-016
    (action repertoire) + F-017 (world interaction) still queued (full-partner milestone).
  * Docs: FEEDBACK F-018 (root cause + fix), ROADMAP CURRENT (s214), RAM_MAP s214,
    ANCHORS s214. Tooling: s214-rope-tramp.asm. playable/ refreshed this session.
  * => Next: f5 USER PLAY RE-GATE (rope tip both-player + multi-rope P2-only); then
    F-016 action repertoire, then F-017 world interaction.

## s215 — f5 ROPE PLAY RECEIPT: single-rope HALT user-verified FIXED; multi-rope P2-only remains; F-019 fast-slide anim (docs only)
  * User play-tested the s214 playable build (co-op ropes). RECEIPT:
    PASS: single rope tip no longer crashes P1+P2 controls — P2 slides to the tip and
    play continues (the s214 both-player HALT fix is USER-VERIFIED).
    REMAINS: multi-rope tip-to-tip section STILL crashes P2 controls (the P2-only
    variant). => the s214 guess that it was the same below-cut branch class is
    RETRACTED / DISPROVEN (it persists after the branch fix) — it is a DISTINCT
    obj2-local stall needing its own RE.
    NEW (F-019): pressing DOWN on the slimy rope to fast-slide plays the WRONG
    animation, but the speed still increases correctly (physics works, pose wrong;
    same above-cut anim family as F-016).
  * User provided a NEW replay capturing BOTH complaints:
    playable/boogerman-engine-win64/logs_multiple_slimy_ropes.zip (255466 B; the 4
    feedback files). CORRECTION (s216): the .sav is 0 B (empty) — a FROM-BOOT session
    of 10727 executions, NOT a save-state attachment (the earlier "8192 B save" note
    was a misread of the zip listing). Confirmed present + listed; not analyzed in
    this docs-only turn.
  * FEEDBACK: F-018 status updated (single-rope fixed+verified; multi-rope P2-only
    remains, top priority; retracted the same-class guess); NEW F-019 (rope fast-slide
    DOWN wrong animation). ROADMAP CURRENT (s215) re-ordered: (1) F-018 multi-rope
    P2-only, (2) F-019 fast-slide anim, (3) F-016 action repertoire, (4) F-017 world
    interaction.
  * No code change; no battery run; no make-playable (docs-only receipt). Work NOT
    started (user: "Document. Don't start any actual work yet").
  * => Next: s216 = F-018 multi-rope P2-only freeze RE (replay-driven) + fix; then
    F-019 fast-slide anim; then F-016, F-017. The replay is from-boot (empty .sav);
    the multi-rope section is reached by replaying the recorded input (~f9893 stall).

## s216 — F-018 multi-rope P2-only freeze + F-019 fast-slide FIXED (restore rope handlers)
  * User authorized the multi-rope fix. RE via paid DeepSeek worker (background,
    task re-worker-paid-call_94eb668818154771b4e27325); main thread VERIFIED the report
    via disasm + site-table cross-check + a frame-indexed .input route converted from
    the user replay (worker probe0.input) BEFORE integrating.
  * REPRO: logs_multiple_slimy_ropes.zip (from-boot, empty .sav, 10727 exec) on saved
    exe a17331e5: all 10727 MATCHED, NO global HALT (P2-only stall). obj2 stuck f9893->end
    in on-rope loop 009CD4 (resume copy 031E3C/031E42); handler idle-redirected 0x0325E4.
  * ROOT CAUSE: the on-rope hang/climb loop 009CD4 exits ONLY when its handler sets
    ctx+4C=-1 (jsr $49AA). The generator idle-redirected 10 rope handler sets
    (CONT_IDLE->0x0325E4); the idle hub never sets ctx+4C=-1 => obj2 froze. f9933 trigger:
    RIGHT-held climb 009D86 `move.l #$BC8E,$48` -> idle hub. The hang worked only by
    accident: the s70 disasm desync (dc.w D36C @009C9E/009E36) left 009CAA/009E42
    un-site'd (original $C45C/$C580 kept). $42F6-type28 is the HURT check (red herring);
    B-jump escapes but direction-held re-sticks on the next rope.
  * FIX (site-table only; no new code/trampoline => no s206 MOVEM pitfall): generator
    OVERRIDES restore the ORIGINAL above-cut rope handler pointers (NOT cave-copied —
    they are object-generic, pure (a4) ctx + jsr $4b8c/$49aa/$49b0/$d21c, no FFxxxx in
    00BA00..00C620; AND the state machine compares ctx+48 numerically vs kept constants
    009D68/009DCA/009E02 cmpi.l #$c45c, so a cave 0x03xxxx breaks ordering — the s212
    008778 hazard): 009ACE/009B26->$BA92, 009B08->$BA20, 009CAA/009E06->$C45C,
    009CC6->$BB04, 009D56/009DB8->$C55C, 009D86/009DE8->$BC8E, 009E42->$C580,
    009E7C->$C608 (F-019 fast-slide; speed worked because 009E8A sets ctx+38=$500
    independent of handler). 009CAA/009E42 added as explicit no-op rows (regen-safe).
    Regenerated boogerman_coop2_sites.h 259 -> 261 sites, 0 errors.
  * PROOF (fixed exe, probe0.input, OBJ-TL 1B84/1B74/1BB6/1BB8/1BBA; logs
    .qwen/tmp/s216-fixprobe.log + s216-fixfull.log): f9933 pc=031ED8 writes ctx+48=$BC8E
    (was $0325E4); NO rope site writes idle hub; completion ctx+4C=FFFF x92; obj2 X climbs
    0x0A03->0x0F37 (+3/frame via climb handler addi#3,$16(a4)); resume leaves the rope to
    ground (copy-of-008EA4/008EC0); no HALT, no re-freeze; P1 worldX unchanged. F-019:
    pc=031FCE(009E7C) writes ctx+48=$C608. Worker also confirmed B-escape + re-stick
    pre-fix (probeB/probeB_late). Replay/route confidential (gitignored), NOT committed;
    no replay-based battery check (not repo-reproducible).
  * BATTERY: Win 128 checks 124 PASS + ONLY the 4 pre-existing hybrid-drift FAILs;
    Linux 114/114 ALL PASS. OFF f13000 hash EXACT both
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C. All coop2
    ground/loco/anim + 8 actions checks PASS (s214 trampoline + s212 rows untouched).
    Logs native/captures-us/battery-win-s216.log + /tmp/battery-linux-s216.log.
  * PITFALLS: (1) above-cut OBJECT-GENERIC handlers can run at their ORIGINAL addresses
    for obj2 — but only when the state machine does not numerically compare ctx+48
    against cave-shifted values; here the compares use kept original constants, so
    restore originals (do NOT cave-copy). (2) the s70 disasm desync (dc.w D36C) silently
    drops sites — an accidental leak that masked the rope bug; explicit no-op override
    rows guard against a future regen. (3) replay-diagnostic aborts at first divergence,
    so a converted .input route (not the replay) is the way to observe a fixed exe past
    the bug frame.
  * RESIDUAL: F-016 action repertoire (crouch-throw/idle/strong-burp/fart/strong-fart)
    has the SAME idle-redirect pathology at ~21 other CONT_IDLE sites (worker listed
    008340/00837C/0083E2/00845A/0084B4/0087F8/008848/009396/0096D0/009708/009748/
    0097C2/0099B8/009A9E/009ABC/00A08E/00A12A/00A208/00A29E/00A352/00A396) — next slice.
    F-017 world interaction (hurt/items/jump-pad/checkpoint) queued after.
  * Docs: FEEDBACK F-018 (both variants fixed) + F-019 (fixed), ROADMAP CURRENT (s216),
    RAM_MAP s216, ANCHORS s216. playable/ refreshed this session.
  * => Next: f5 USER PLAY RE-GATE (multi-rope tip-to-tip + DOWN fast-slide); then F-016
    action repertoire, then F-017 world interaction.

## s217 — f5 ROPE PLAY RECEIPT: F-018 + F-019 user-verified FIXED; new F-020 fart-fly (docs only)
  * User play-tested the s216 playable build (co-op ropes). RECEIPT:
    PASS: multi-rope tip-to-tip section — NO P2 crash, animation correct (F-018
    multi-rope P2-only freeze USER-VERIFIED FIXED). DOWN on a rope to fast-slide —
    animation correct (F-019 USER-VERIFIED FIXED).
    NEW (F-020): fart-fly does not work; user notes it needs the pepper item picked
    up first. Likely a downstream consequence of F-017 (P2 can't pick up items =>
    can't get pepper). OPEN QUESTION for the F-017 slice: once P2 can pick up pepper,
    does fart-fly work, or is the fart-fly action itself also broken (fart-boost
    009168/009180 / flight handler possibly another above-cut idle-redirect, F-016
    family)? Verify both when items are carried over.
  * FEEDBACK: F-018 => fully fixed + user-verified (both variants); F-019 => fixed +
    user-verified; NEW F-020 (fart-fly, likely gated by F-017). ROADMAP CURRENT (s217)
    updated: next F-016 action repertoire, then F-017 world interaction + re-check
    F-020 fart-fly.
  * No code change; no battery run; no make-playable (docs-only receipt). Work NOT
    started (user: "Feedback only. Don't proceed with any work").
  * => Next: F-016 action repertoire (crouch-throw/idle/strong-burp/fart/strong-fart;
    ~21 idle-redirect sites), then F-017 world interaction (hurt/items/jump-pad/
    checkpoint) + re-check F-020 fart-fly once pepper pickup works.

## s218 — F-016 action repertoire FIXED (crouch-throw/idle/strong-burp/fart/strong-fart)
  * Deep RE delegated to the paid DeepSeek worker (re-worker-paid, Agent tool,
    BACKGROUND; privacy override => paid not free, per s211 standing authorization).
    Main thread VERIFIED the report via a desync-proof ROM byte-scan (00FFxxxx
    absolute-operand scan) + capstone + site-table cross-check BEFORE integrating
    (treat output as evidence, not truth). All worker claims held.
  * ROOT CAUSE (all 5 F-016 symptoms, one mechanism = the s212/s216 idle-redirect
    pathology at the action-VARIANT handlers): (1) crouch-throw POSE — s212 pointed
    009F9C/009FAE at the STANDING flick chains (ACBE/AC86 copies 0x032E10/0x032DD8)
    instead of the crouch-flick scripts C93E/C87E. (2) idle sway — the idle fidget
    tail 00A558 `bra.w C6B4` was BRANCH_IDLE'd (the C6B4..C87A fidget + CB0A..CC12
    PRNG branch never ran; obj2 looped the short A492 intro). (3) strong burp — s212
    pointed held-C 0098E4 at the basic-burp B264 copy 0x0333B6, so the B38E charge /
    hold-release path never ran (basic burp on press); release 0099B8 idle-redirected.
    (4) fart — s212 pointed crouch-burp 0099CA at the regular-burp B264 copy (no fart);
    weak release 009A9E idle-redirected. (5) strong fart — 009ABC idle-redirected.
    The release handlers B47E/B76C/B678 read P1-scoped FF0241 (projectile-TYPE select)
    => NOT object-generic => cave stubs required (not restore-original).
  * FIX (guest-native; P1 bytes untouched; OFF installs nothing):
    (1) generator OVERRIDES (tools/s188-gen-sites.mjs): restore original object-generic
    handlers 009F9C->C93E, 009FAE->C87E (crouch-flick; only shared FF027A/7C staging,
    no numeric compare targets them, chain ends A96A hold < C1 so DOWN-release stands
    up), 0098E4->B38E (burp charge), 0099CA->B588 (fart charge); release rows
    0099B8->S3 0x034280, 009A9E->S4 0x0342E0, 009ABC->S5 0x034320; idle 00A558 2-byte
    disp override $1BC4 -> cave trampoline 0x034270 = `jmp C6B4` (16-bit branch cannot
    reach C6B4 from the copy — s214 hazard class). Kept-original numeric compares
    0098F2 #B43E / 009910 #B47E / 0099E2 #B638 / 009A00 #B678 (DEAD_CMP) make the
    restore ordering match P1. 0099CA must land WITH 009A9E/009ABC (else obj2 stalls
    in the 0099D8 loop with an idle pose).
    (2) tools/s218-f016-stubs.py (NEW): generates S3/S4/S5 + idle tramp by copying each
    handler's branch-free ROM prefix VERBATIM, replacing the FF0241 compare with
    obj2-private FF0243, then JMP.L into the ORIGINAL object-generic branch bodies
    (spawn type A/B; end B37E completion). Self-checks prefix branch-free + P1-flag-free;
    byte-identical-to-ROM check PASSED (idle 6 B, S3 94 B, S4 48 B, S5 72 B). Layout in
    free cave after the s214 rope tramp 03426C. FF067A=2 written only by strong releases.
    (3) boogerman_coop2.c: 4 #defines + 4 stub arrays + install writes. Regenerated
    boogerman_coop2_sites.h: site count stays 261 (4 auto sites re-classed to OVERRIDE,
    4 rows edited), 0 errors; diff vs backup = ONLY the 8 intended rows.
  * PROBE PROOF (tools/s218-coop2-f016.input, GENESIS_COOP2=1, OBJ-TL 1BB8,067A,23C,
    capture-to 9400 --capture-every 9400, P1 idle; log native/captures-us/s218f016.log):
    ctx+48 low word (FF1BB8) = C93E crouch-flick (C952 anim hold x262) / C6CA idle
    fidget / B38E->004280 (S3) / B588->0042E0 (S4) / 004320 (S5); FF067A=2 @pc=0342A0
    (S3) + 03432A (S5); ammo FF023C 0x20->1F (crouch-throw); no HALT; RUN_DONE
    frames=9401 state=94eff2f6b7e3c2ea (deterministic). obj2 ctx=FF1B6E.
  * BATTERY: +10 coop2-f016 checks/platform (spawned/crouch-throw/crouch-throw-ammo/
    idle-fidget/strong-burp/fart/strong-fart/strong-scroll/nohalt/done). Win 138 checks
    134 PASS + ONLY the 4 pre-existing hybrid-drift FAILs (Next Work 8); Linux 124/124
    ALL PASS. OFF f13000 hash EXACT both 85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C.
    Logs native/captures-us/battery-win-s218.log + /tmp/battery-linux-s218.log.
  * PITFALLS: (1) STALE LINUX BINARY — first Linux run FAILED the 6 handler-pointer
    checks because build-linux/BoogermanEngine predated the coop2.c edit (rebuilt Win
    only); its log showed the OLD standing crouch-throw 002E10, no C93E. Rebuild BOTH
    platforms (build-linux.sh) before the Linux battery; the FAILs were a stale-binary
    artifact, NOT a regression. (2) PROBE CHARGE-HOLD TIMING — the B38E burp charge
    anims run ~6f apart x8 = ~48f to the B43E loop head; releasing C at the #B43E BGT
    boundary (ctx+48==B43E, not >) takes the early/basic path 0098CC->B2A6. HOLD C must
    outlast the anims into the loop (S3 50->90f, S5 50->70f) to fire the strong release.
    (3) ROM byte-scan FALSE POSITIVES — the idle fidget's 00FFxxxx hits (FF8A39/FFDC30/
    FFDC39) are branch DISPLACEMENTS (6d00ffdc blt.w / 6a00ff8a bpl.w), not absolute
    refs; capstone confirmed zero actual FF refs (object-generic). Odd-aligned hits are
    always false. (4) a verify-script BRA.W read bug (disp is bytes[2:4], not [0:2])
    briefly mis-reported the 00A558 target; worker was correct (bra.w C6B4).
  * RESIDUAL: F-016 VISUAL feel awaits the f5 user play re-gate (s132: markers alone
    don't prove feel). 21-site backlog classified (RAM_MAP s218): F-017 hurt/death =
    00A08E/00A12A/00A208/00A29E/00A352; jump-pad = 009396 (also a numeric-compare hazard
    009382 #CC72); flush 008848 + level-exit 009648 block + door/pipe 0083E2/00845A/
    0084B4/0087F8 + 6-button 008340 + level-return 00837C + attract 00A396 = other /
    unreachable-for-obj2 (deferred). F-020 fart-fly re-check queued with F-017 items.
  * Docs: FEEDBACK F-016 (fixed s218), ROADMAP CURRENT (s218), RAM_MAP s218, ANCHORS
    "f6 (s218)". Tooling: s218-f016-stubs.py, s218-coop2-f016.input. playable/ refreshed.
  * => Next: f5 USER PLAY RE-GATE (F-016 action variants); then F-017 world interaction
    (hurt/items/jump-pad/checkpoint) + re-check F-020 fart-fly once pepper pickup works.

## s219 — F-016 USER-VERIFIED + pepper/flaming gate confirmed + shared-design decision (docs only)
  * USER PLAY RECEIPT (2026-12-30, playable win64 refreshed s218, US, PC; replay
    playable/boogerman-engine-win64/logs_flaming_burp_fart.zip, confidential/gitignored):
    **F-016 USER-VERIFIED FIXED** — P2 crouch-throw, strong burp, fart, strong fart ALL
    work; strong burp/fart AND simple fart/crouch-throw projectiles hurt and kill enemies.
    Idle sway probe-proven (not separately named in the receipt). F-016 closed.
  * NEW OBSERVATION (same receipt): P1 picked up the pepper => P1 burp/strong-burp/fart/
    strong-fart became FLAMING and fart-fly became an ability; ALL P2 burp/fart attacks
    stayed GREEN and P2 fart-fly did not work. User noted this area is untouched (F-017).
    GROUNDED explanation (read-only RAM_MAP/generator check, no new RE): the flaming
    projectile-type is selected by FF0241 (==0 green types 0x0A-0x0E; ==1 types 0x1E/0x1F);
    obj2's s218 stubs read the PRIVATIZED FF0243 (zeroed at spawn), so P1's pepper never
    reaches P2 => P2 green. EXPECTED, not an s218 regression. FF0241 semantics still
    flagged unresolved (s218) — F-017 RE to confirm it is the pepper/flaming/fart-fly gate.
  * USER DESIGN DECISION (ask_user_question, both confirmed): **(1) SHARED ABILITIES** —
    pepper and other picked abilities apply to BOTH players once EITHER picks them up
    (obj2 reads the same shared power-up flag P1 uses; no per-P2 pickup/inventory logic).
    **(2) SHARED HEALTH POOL** — damage to EITHER character reduces one shared pool;
    start co-op with a bit MORE health than single-player. Rationale (measured architecture):
    lives ($FF022E) + burp bar ($FF023E) + throws ($FF023C) + score are ALREADY shared;
    only the hits-to-die cape hit-counter (ctx+0x30; P1 $FF1A3E, obj2 $FF1B9E) is
    per-object — sharing it reuses single-player death/respawn instead of a second
    independent death system. Invuln FF0248 stays per-object (gates the fade). Both fit
    the companion scope (camera follows P1, user-accepted). The open F-017 "P2 death"
    question resolves to shared-pool depletion => shared death/respawn.
  * SIMPLICITY VERDICT (answered the user's two questions): shared is SIMPLER than
    per-player for BOTH — shared abilities avoid duplicating P2 pickup/inventory (ammo/
    burp pickups already benefit both via shared globals; flaming/fart-fly just need obj2
    to read the shared flag); shared health avoids a second hurt/death/respawn system.
    Fart-fly likely follows the shared flag; its ACTION path (fart-boost 009168/009180
    in-cut; flight handler possibly above-cut idle-redirect, F-016 family) to re-check
    once the flag is shared.
  * Docs: FEEDBACK F-016 (user-verified s219) + F-017 (s219 observation + design decision)
    + F-020 (gate confirmed, shared-ability resolution path); ROADMAP CURRENT (s219);
    RAM_MAP s219 (FF0241/flaming hypothesis + cape-counter health + shared design).
  * No code change; no battery run; no make-playable (docs-only receipt + decision, per
    user "Feedback, next steps decision only. Don't proceed with actual work").
  * => Next: F-017 world interaction implementing the s219 shared-ability + shared-health
    design — RE (paid worker) to confirm the pepper/flaming/fart-fly flag (FF0241 candidate)
    + the shared health/death wiring + jump-pad/checkpoint handlers; then guest-native fix
    -> battery Win+Linux -> f5 user play gate; re-check F-020 fart-fly once the flag is shared.

## s220 — F-017 sub-step A: SHARED ABILITIES + F-020 fart-fly FIXED (shared-health next)
  * Deep RE delegated to the paid DeepSeek worker (re-worker-paid, Agent tool, BACKGROUND;
    privacy override => paid). Comprehensive F-017 brief (A shared abilities/fart-fly,
    B shared health/hurt, C items/jump-pad/checkpoint). Main thread VERIFIED the report
    via ROM byte-scan + capstone BEFORE integrating: pepper grant 00F036 move.b #1,FF0241,
    fart-fly gate 009418, hit-routine entries 0036BA/0036F4/003744 = 41F9 00FF225A,
    health reinit 007FD8/007FEA, jump-pad 009396/009382, CCCA object-generic — all hold.
  * MEASURED: FF0241 is the SINGLE pepper/flaming flag — gates all 4 projectile-type
    selects (00B2B6 basic burp / 00B4C6 / 00B6AA / 00B786 releases) AND the fart-fly gate
    009418 AND the FF150E DMA slot (0064C6). Pickup grant 00F036 (pepper item type 7,
    coroutine 00EF64; second granter 01CB50 prize container). FF0240 = separate item-2
    power-up (grant 00EF12, alternate poses). 18-hit FF0241 reference map confirmed.
  * FIX (sub-step A, guest-native; P1 untouched; OFF installs nothing):
    (1) generator FLAGS: REMOVE 0x0241:0x0243 + 0x0240:0x0275 => obj2 reads the SHARED
    flags (any player's pickup powers both — the s219 design). 15 FLAG rows drop.
    (2) generator OVERRIDES: 00916E -> word4($CC16) (fart-fly meter-empty fall pose; was
    CONT_IDLE; CC16 object-generic; kept-original compare 009440 #CC16 needs original).
    (3) s218 release stubs S3/S4/S5 compare operand FF0243 -> FF0241 (s3[0x4D]/s4[0x1F]/
    s5[0x37]); tools/s218-f016-stubs.py tail() emits FF0241. Stub PCs UNCHANGED
    (004280/0042E0/004320) so s218 battery checks hold. (4) coop2.c residual scan dropped
    FF0240/FF0241 (now legitimately shared). COOP2_SITE_COUNT 261 -> 246; 0 errors; diff
    vs backup = ONLY the 15 FLAG removals + 00916E reclass + count. Stub arrays
    byte-identical (stubcheck updated to FF0241, ALL MATCH).
  * F-020 FART-FLY PATH (measured): gate 009418 is in the AIRBORNE state (0092A0 gravity /
    ctx+0x38 Y-vel), NOT walk — JUMP (B) then hold C in mid-air with FF0241=1 + meter>0 =>
    flight loop 009ACE (in-cut), poses BA92/BA20 (original, restored s216), meter drains
    009C5A (copy 031DAC) / parity 009C4E, exit AACE in-cut, landing via s214 below-cut
    trampoline; meter-empty => 009168 fall pose CC16. PITFALL: first probe used HOLD RIGHT
    (walk) => obj2 idle, no flight; corrected to PRESS B + hold C => flight proven.
  * PROBE PROOF (tools/s220-coop2-f017.input, WRITE_RAM8 FF0241=1 after settle, OBJ-TL
    1BB8,0241,023E,067A,23C, capture-to 9000; log native/captures-us/s220f017.log):
    flight BA92/BA20 (pc=031C20/031C5A), meter drain pc=031DAC, fall CC16; regression
    C93E/004280/0042E0/004320 + FF067A=2 (pc=0342A0/03432A); no HALT; RUN_DONE frames=9001
    state=f34d6b31fad0b28f. Flaming projectile VISUALS + fart-fly feel = f5 user play gate.
  * BATTERY: +10 coop2-f017 checks/platform (spawned/pepper-shared/fart-fly/fart-fly-drain/
    fall-pose/strong-burp/fart/strong-fart/nohalt/done). Win 148 checks 144 PASS + ONLY the
    4 pre-existing hybrid-drift FAILs; Linux 134/134 ALL PASS. ALL 10 coop2-f016 regression
    checks PASS both platforms (stub PCs unchanged; FF0241=0 in s218 probe => green types).
    OFF f13000 hash EXACT both 85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C.
    Logs native/captures-us/battery-win-s220.log + /tmp/battery-linux-s220.log. Linux binary
    rebuilt BEFORE its battery (s218 stale-binary pitfall avoided).
  * HURT IMPLICATION (shared FF0241/FF0240): a hurt to EITHER player clears the shared flag
    (copy clears 00A050/00A110/00A176 + 00A048/00A108/00A16E now write shared) => lose pepper
    for both on any hurt (single-player semantics applied to the shared pool).
  * REMAINING F-017 (next sub-steps, NOT done): B SHARED HEALTH + hurt — worker design:
    pool = P1 ctx+0x30 (FF1A3E); enable obj2 hittable (spawn stub hit-gate ctx+2C 0->1);
    3 hit-routine entry patches (0036BA/0036F4/003744) -> cave stubs redirect obj2-target
    damage to P1 pool (discriminator: target resume ctx+4 in [030200,0334E0)); bigger co-op
    start (007FD8 imm 2->4, 007FEA 3->5 + extra-cape item 00368A/3696/36A2); hazard stubs
    00A024/00A03A/00A0EA so P2 cannot freeze. DESIGN CONFIRMED user s220 (ask_user_question):
    **P1 IS THE HEALTH AVATAR** — P1 flinches/dies/respawns for either player's hit, P2 keeps
    acting (simplest; reuses single-player hurt/death/respawn exactly; fits companion scope).
    Hit-routine entries 0036BA/0036F4/003744 = 6-byte 41F9 00FF225A (JSR-patchable); 0036F4
    geometry (a4)+0x18+8 vs target+0x26, 003744 (a4)+0x18 vs target+0x26; P1 test = a0 low
    #$1A0E. Spawn stub hit-gate write @ s_coop2_stub[0x100] (397C 0000 002C; imm low byte
    [0x103] 0->1). Bigger start 007FDA imm 2->4 / 007FEC 3->5 + extra-cape 00368A/3696/36A2
    (worker caveat: 4/5 has no distinct cape visual; fallback 3 if play feels wrong).
    Discriminator: target resume ctx+4 >= $030200 => obj2 (P1 never cave-resumes); redirect
    a0=$FF1A0E + P1 invuln/flag path. Assembler tools/s163-asm68k.py. C1 items (falls out
    of hit-gate); C2 jump-pad (restore 009396->CCCA + 009382 #CC72 guard stub); C3 checkpoint
    UNRESOLVED (needs runtime capture to identify the object).
  * Docs: FEEDBACK F-020 (fixed s220) + F-017 (shared-abilities done, shared-health pending),
    ROADMAP CURRENT (s220), RAM_MAP s220, ANCHORS "f6 (s220)". Tooling: s220-coop2-f017.input.
    playable/ refreshed.
  * => Next: F-017 sub-step B SHARED HEALTH + hurt (design CONFIRMED P1-avatar s220;
    implement 3 hit-stubs + spawn hit-gate 0->1 + bigger start + hazard stubs, probe
    enemy-hit/death/respawn + battery Win+Linux); then C1 items / C2 jump-pad / C3
    checkpoint; f5 user play gate closes F-017/F-020.

## s221 — F-017 sub-step B: SHARED HEALTH implemented (P1 = health avatar); sub-step A + F-020 USER-VERIFIED

  * PLAY RECEIPT (2026-12-30): user VERIFIED s220 sub-step A + F-020 at play level —
    "P2 fart-fly, flaming fart/burp, charged flaming fart/burp are working." => F-020 +
    F-017 sub-step A USER-VERIFIED s221; the f5 play gate for shared-abilities CLOSED.
    FEEDBACK F-020/F-017 + ROADMAP updated. Next = sub-step B (this session).
  * Deep RE delegated to the paid DeepSeek worker (re-worker-paid, Agent tool, BACKGROUND;
    privacy override => paid). Main thread VERIFIED the report via ROM disasm (s165
    capstone) + re-assembly (s163-asm68k.py) + capstone branch-target check BEFORE
    integrating. Worker also ran one read-only headless probe (MEASURED obj2 hit-slot).
  * DESIGN (user-confirmed s220): SHARED HEALTH POOL = P1 ctx+0x30 (FF1A3E). Damage to
    EITHER player drains it; P1 flinches/dies/respawns via the EXISTING single-player
    hurt/death/respawn path; obj2 keeps acting (never its own hurt/death). Bigger co-op
    start. Reuse single-player death — no second independent death system.
  * FIX (guest-native; P1 untouched; OFF installs nothing):
    (1) obj2 hittable: spawn stub hit-gate ctx+0x2C 0->1 (s_coop2_stub[0x103]); the copy's
        states maintain it exactly as P1's (#1 vulnerable 008286/0083A8/00841E/0084E0, #0
        invuln/death). Gate=1 matches enemy masks (same code P1 runs).
    (2) hit-redirect stubs h1/h2/h3 (tools/s221-coop2-health.asm, org 034368, 366 B block):
        6-byte JMP replaces the `lea $FF225A,a0` at 0036BA/0036F4/003744 (install writes).
        JMP not JSR — the routine RELOADS the target from the slot table right after the
        lea, so only the caller's return addr may stay on the stack; the stub re-implements
        the whole routine and RTSes to the caller. Discriminator = target resume PC ctx+4 in
        [030200,0334E0); geometry stays on the CONTACTED object; damage + P1 invuln/flinch
        (FF0248/FF0266) flip to P1 (FF1A0E); std path byte-faithful (slot-0 gate h1, #$1A0E
        gate h2/h3, clamp 0) so P1/enemy damage to non-obj2 is unchanged.
    (3) in-cut hurt/death guards (site-table CONT_OVERRIDE BRA.W, +4 rows): 00A024/00A03A ->
        hz_a024 034480 (invuln gate + $42F6 fatal-class query + drain shared pool SUBI + P1
        flinch + jmp obj2 head); 00A0EA/00A156 -> hzd_fatal 0344C0 (empty pool + flinch, NO
        invuln gate — SP fatal kills while blinking). P1 keeps the ROM originals.
        COOP2_SITE_COUNT 246 -> 250; generator regen 0 errors.
    (4) bigger co-op start (install-time immediates, co-op-only): 007FDA 2->4 / 007FEC 3->5 /
        extra-cape 00368A 2->4 / 003696 2->4 / 0036A2 3->5, PLUS install glue_poke16 FF1A3E=4
        seed (the level-load reinit 007FD8 runs BEFORE install, so the imm patch alone only
        affects respawn/next-level). Cape/HUD has no distinct tier above the 3-hit visual.
  * MEASURED / REFUTED: obj2 hit-slot is DYNAMIC first-fit ($002E0C, stride 2, cmpi #$48),
    NOT the s220-hypothesized 0x50 — worker probe measured P1 slot=0 (FF225A=$1A0E), obj2
    slot=0x08 (FF2262=$1B6E). FF22AA (=FF225A+0x50) is OUTSIDE the 0x48 hit table; it is the
    dispatcher A6 source ($0031B2 reads ctx+0x14=0x50 -> FF22AA=$1A0E -> A6=P1 ctx). The
    stub's move.w #$1A0E,$FF22AA is KEPT (A6 source, not a hit redirect). s220 "hit entry
    FF225A[0x50]" model SUPERSEDED.
  * PROBE PROOF (tools/s221-coop2-health.input, deterministic fatal-only, GENESIS_COOP2=1,
    OBJ-TL 1A3E,0266,1B9E,022E, capture-to 8500; log native/captures-us/s221health.log):
    fatal-hazard teleport (obj2 worldX 02B0 / worldY 00E8) => hzd_fatal pc=0344C0 empties
    shared pool FF1A3E=0 + pc=0344C8 FF0266=1 (P1 flinch) => P1 hurt/death (consumes 00A040)
    => lives BCD dec pc=0035DC FF022E=1 => respawn reinit pc=007FD8 FF1A3E=4 (bigger start).
    obj2 own pool FF1B9E=5 written ONLY at spawn (pc=034106), untouched by damage. No HALT.
    Deterministic RUN_DONE state 4e5fd90f1c155f06.
  * HONEST SCOPE NOTE: the enemy-contact hit stubs h1/h2/h3 + hz_a024 are capstone-verified
    (encoding + every branch target) + byte-faithful std path + redirect logic identical to
    the probe-proven fatal path, but were NOT runtime-fired by the probe: tile thorns/falls
    route through the fatal guard (00A0EA/00A156), NOT the hit routines; live enemy contact
    proved state-dependent (teleports fell / natural walk took no damage). Their in-play
    feel = f5 user play gate (s132: markers alone don't prove feel). Fatal-hazard
    death/respawn IS probe-proven. Gate correctness verified by disasm (P1/obj2 same code).
  * BATTERY: +8 coop2-health checks/platform (spawned/obj2-health/fatal-pool/fatal-flinch/
    lives-dec/respawn-start4/nohalt/done). Win 156 checks 152 PASS + ONLY the 4 pre-existing
    hybrid-drift FAILs; Linux 142/142 ALL PASS. ALL s212/s214/s216/s218/s220 coop2 checks
    hold. OFF f13000 hash EXACT both 85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C.
    Logs native/captures-us/battery-win-s221.log + /tmp/battery-linux-s221.log. Linux binary
    rebuilt BEFORE its battery (s218 stale-binary pitfall avoided).
  * PITFALLS: (a) assembler s163 SUBQ/ADDQ size bug => use SUBI for abs EA (worker-flagged,
    capstone-verified). (b) MOVEA.W is flagless in this engine => 0036C8 bne tests d2 (slot),
    not the loaded word. (c) fatal-hazard nuance: obj2 fatal funnels to P1 health-0 death
    (00A156), lives dec once at respawn reinit not immediately at 00A0EA — same end state.
    (d) bigger-start needs the install seed (level-load reinit precedes install).
  * Docs: FEEDBACK F-020/F-017 (A user-verified, B done), ROADMAP CURRENT (s221), RAM_MAP
    s221, ANCHORS "f6 (s221)". Tooling: s221-coop2-health.asm/.input. playable/ refreshed.
  * => Next: C1 items / C2 jump-pad (restore 009396->CCCA + 009382 #CC72 guard stub) / C3
    checkpoint (needs runtime capture); then the f5 user play gate closes F-017 (shared
    health + hurt feel, enemy-contact redirect) and confirms sub-step B in play.

## s222 — Feedback & maintenance: sub-step B + C1 items USER-VERIFIED; legacy coop RETIRED (coop2 = menu co-op); ~70GB captures cleaned

  * PLAY RECEIPT (2026-12-31): user CONFIRMS F-017 sub-step B shared health + C1 items:
    "P2 can take damage from enemies"; "Number of hits to die is 4 which is correct";
    "P2 can pick up items ... everything at early level 1 was picked up correctly";
    "After death P2 spawns correctly". => the s221 open item (enemy-contact hit-redirect)
    WORKS in play; C1 item pickup works (side effect of the hit-gate, as predicted).
    FEEDBACK F-017 updated. LOW-PRIORITY polish requests filed: F-021 (cape color per
    remaining hit — any colors, e.g. blinking/purple/red/orange/yellow) + F-022 (P2 a bit
    different-looking from P1, e.g. darker skin; SKIP if it risks breaking animation).
  * MAINTENANCE 1 — captures cleanup: root captures-us (47GB, s190 dump/proof/seq/tap) +
    native/captures-us (23GB, hundreds of s52-s221 session dirs/logs/PNGs/RAM dumps)
    deleted => ~70GB reclaimed. KEPT only native/captures-us/s187d1-disasm.txt +
    s188d1-disasm.txt (the s188-gen-sites.mjs inputs — load-bearing; verified the only
    committed tool that READS captures). All deleted content is historical evidence
    already recorded in SESSIONS/ANCHORS (regenerable from the ROM). Script
    .qwen/tmp/s222-cleanup.ps1 (aborts if a keep-file is missing).
  * MAINTENANCE 2 — legacy coop RETIRED (user agreed; abandoned since s185): coop2
    (guest-native) is THE co-op mode, armed by the launcher CO-OP toggle. Changes:
    - boogerman_coop.c/.h REMOVED (git rm; host companion ring/learn/render/leash).
    - boogerman_engine_adapter.c: legacy hooks removed (0x000782 render, 0x0048D6
      unpark, 0x0048DE relink, 0x0032D8/F6 destroy-trace, legacy 0x000776 branch);
      only the coop2 0x000776 seam remains (+ its hook-site predicate).
    - boogerman_coop2.c active(): (coop_mode==1 || GENESIS_COOP2 env) && !pal — the
      menu toggle arms coop2; env kept as the probe/battery override. coop_mode read
      live (launcher sets it pre-boot); only the env cached.
    - CMakeLists engine source list dropped boogerman_coop.c. Launcher CO-OP label
      COMPANION->ON; app_config [coop] comment + master-gate comment updated (the
      master gate already enables the P2 device when mode=1, so no functional change).
    - Battery: legacy companion suite (s161/s163/s166/s168/s169/s170/s172/s180) removed
      Win+Linux (it tested boogerman_coop.c behavior coop2 does not use); 8 orphaned
      legacy .input fixtures git-rm'd. coop-p2.input P2-plumbing test KEPT (coop2 uses
      it). ANCHORS legacy section marked RETIRED (kept as historical record).
    - PLAY-public.txt CO-OP paragraph rewritten (shared pool / P1 avatar / shared
      abilities / camera follows P1). ROADMAP CURRENT -> s222.
  * MENU WIRING VERIFIED: probe with [coop] mode=1 + NO GENESIS_COOP2 env => obj2
    spawns (ctx FF1B6E) + fatal death/respawn, RUN_DONE state 4e5fd90f1c155f06 — the
    SAME deterministic digest as the env-armed s221 run. Added coop2-menu-* battery
    check (spawned/fatal-pool/respawn-start4/nohalt) Win+Linux.
  * BATTERY (trimmed): Win 119 checks 115 PASS + ONLY the 4 pre-existing hybrid-drift
    FAILs; Linux 105/105 ALL PASS. All coop2-health (8) + coop2-menu (4) + coop-p2 +
    launcher-coop checks PASS both. OFF f13000 hash EXACT both
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C. Logs
    native/captures-us/battery-win-s222.log + /tmp/battery-linux-s222.log. Linux binary
    rebuilt BEFORE its battery. Win+Linux engines both compile clean with the retirement.
  * PITFALL: the s161 "co-op ON no-P2-input census/hash unchanged" premise is INVALID
    for coop2 (a guest mod) — retired with the legacy suite. Battery .ps1 spliced via
    .NET WriteAllLines (CRLF) but git autocrlf normalizes => clean diff; the .sh MUST
    stay LF (.gitattributes eol=lf) — spliced with explicit "`n" join, no BOM.
  * => Next: C2 jump-pad (restore 009396->CCCA + 009382 #CC72 guard stub) / C3
    checkpoint (needs runtime capture); then the f5 user play gate closes F-017.
    LOW-PRIORITY polish queued: F-021 cape colors per health, F-022 P2 distinct look.

## s223 — F-023 nose-gate P2 freeze FIXED (door handlers restored) + invisible-duplicate obj2 FIXED
  * User report (2026-12-31, s222 build play-test): "went further into the level till big
    nose (up key moves character to different place). P2 attempt to interract with nose
    using up key stops P2 controls (P1 still moves)." Replay zip
    playable/boogerman-engine-win64/logs_nose_gate_P2_hang.zip (from-boot, empty .sav,
    15198 exec, [coop] mode=1 + [cheats] lives=1 + rewind on; user disconnected the
    controller before closing => tail pad=0 anomaly is NOT the bug). FEEDBACK F-023 filed
    BEFORE coding. RE done in the MAIN thread (the faithful replay made the root cause
    directly accessible — s214 precedent; no worker needed).
  * REPRO (saved playable exe BUILD a65a1320; live settings.ini restored into
    GENESIS_USER_DIR; GENESIS_REPLAY_RECORD=0; --replay-diagnostic --benchmark, headless
    dummy): ALL 15198 recorded executions MATCHED, no global HALT (P2-only stall).
    OBJ-TL taps (obj2 ctx FF1B16 from f5299; FF1B6E was obj2 #1 f1857-5103 then guest
    objects): obj2 worldX frozen at 0F38 from f13765; resume oscillates 0305C6/0305CC
    (copy of the 00847A/00847E wait loop) x716 to session end; handler = idle hub 0325E4.
    P1 worldX progresses identically to the recording (0EBF->0ECA f14213-14219).
  * ROOT CAUSE 1 (F-023 freeze): P2 UP at the nose (f13765 pad=0001) runs the guest
    door-entry path 00842E-0084EC. Site 00845A `move.l #$CD4E,$48` (entry-anim handler)
    was CONT_IDLE (sites.h line 61) => the 00847A `tst +4C; bmi` wait loop never exits
    (idle hub never writes +4C=-1; only the handler's $49AA tail does). EXACT s216 rope
    pathology. The nose is a TWO-WAY in-level warp door (no mode change — FF0245 stayed
    10 the whole session): entry anim CD4E ($18E->$195) -> D202 ($4AF2 park + $49AA done)
    -> $84F0 teleport (ctx+0A door type selects door-set destination globals FF0A9A-FF0AA8)
    -> wait FF068C/8E (camera flags, 0 when P1 idle) -> exit anim CD7E ($195->$18E) ->
    +2C=1/+2E=14 -> bra $80AE head. Variant A (0083B8) uses D202 directly; landing/getup
    states 008334/00837C use CF70/CEF8 (anim + $6F82 sound whose inline params live in the
    ORIGINAL ROM => correct at the original address). ALL five handlers object-generic;
    NO numeric cmpi targets CD4E/CD7E/D202/CF70/CEF8 anywhere in the ROM (compare-scan).
  * ROOT CAUSE 2 (invisible duplicate): the stub's cave-only resume scan ([030200,0334E0))
    misses obj2 while it runs ORIGINAL ROM handlers (s216-restored rope handlers) or yields
    at the rope trampoline $034266 (above COPY_END). Proven: obj2 #3 created f9025 (ctx
    FF1C76, spawn X=0098 far off-screen) while obj2 #2 (FF1B16) lived on — the duplicate
    ANSWERED P2 input off-screen, masking the visible freeze. Guest objects CAN be type 5
    (measured: P1 + several level objects) but NEVER dispatch idx $50 => type5+idx$50 is
    obj2-unique (both stub-set at create).
  * FIX (guest-native; P1 untouched; OFF installs nothing):
    (1) generator OVERRIDES += 5 CONT_OVERRIDE rows restoring the ORIGINAL above-cut door
    handlers: 008340->CF70, 00837C->CEF8, 0083E2->D202, 00845A->CD4E, 0084B4->CD7E.
    Regenerated sites.h: count STAYS 250 (5 CONT_IDLE->CONT_OVERRIDE in place;
    CONT_OVERRIDE 31->36), 0 errors, 0 residual. The level EXIT family 0087F8/008848
    STAYS idle-redirected ON PURPOSE (00882A writes mode FF0244=FF0A98 + commit FF0284|=5
    — obj2 must not trigger a global level transition; design decision recorded).
    (2) s188-coop2-cave.asm scan_type fallback (resume-in-cave OR type==5 && ctx+0x14==$50;
    asm displacements are DECIMAL — (20,A4)=ctx+0x14; first attempt used (14,A4)=ctx+0x0E
    and silently missed, caught by the create census). Reassembled 330->348 B (ends
    $03415C, clear of the $034160 inert-knob slot); s_coop2_stub[] spliced. Host hook
    boogerman_coop2_frame mirrors the fallback (markers/row/guard stay live during ROM
    handler windows) + emits [COOP2-DUP] count=N if >1 obj2 ever exists.
  * HEADLESS PROOF (fixed exe + converted .input route — replay-diagnostic aborts at first
    divergence = the f9025 duplicate-fix point BEFORE the nose, so the route is the way;
    s216 pitfall 3): only 2 stub creates (f1857/f5299), NO duplicate at f9025; UP f13765 ->
    handler 00CD4E -> entry anim (00CD6A x8) -> $49AA done -> warp pc=03067E wx 0F38->0F98
    (FF0A9A) -> exit 00CD7E -> second UP f13867 warps BACK (pc=0306B2, FF0A9E=0F38) ->
    obj2 WALKS away under P2 control (walk handlers f13969+, wx changes to f14827+). No
    HALT; RUN_DONE frames=15199. Replay/route confidential (gitignored), NOT committed;
    no replay-based battery check (not repo-reproducible) — s216 precedent.
  * BATTERY +15 checks/platform: 6 static guards (5 override rows + stub scan_type/(20,A4)),
    staged door probe s223-coop2-door.input (pokes obj2 into the entry wait loop resume
    0305BA + handler CD4E + ground wy/zero vel — the staging MUST replicate the 008438-54
    setup or obj2 falls through the map; deterministic RUN_DONE 9546227a8c633386):
    entry-anim/warp/exit-anim/responsive/nohalt/nodup/done-run (the warp write IS the
    wait-loop completion proof — a direct +4C tap is slot-fragile under arena churn), plus
    coop2-nodup-all-probes (no [COOP2-DUP] in ANY s188-s223 coop2 probe log).
    PITFALL: the +18-byte stub insertion shifted ALL main-stub PCs — the s221
    coop2-health-obj2-health check (pc=034106) FAILED on the first battery run; updated
    034106->034118 (health write), hit-gate byte index [0x103]->[0x115], idx write
    0340F2->034104 (ANCHORS/RAM_MAP current-truth updated; SESSIONS history untouched).
    Separate stub arrays (crouch/rope/idle/S3-S5/health at 034220-0344xx) are FIXED
    addresses — unaffected.
  * BATTERY RECEIPTS: Win 134 checks 130 PASS + ONLY the 4 pre-existing hybrid-drift FAILs
    (Next Work 8); Linux 120/120 ALL PASS. All 15 s223 checks + coop2-health-obj2-health
    PASS both. OFF f13000 hash EXACT both
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C. Logs
    native/captures-us/battery-win-s223.log + /tmp/battery-linux-s223.log (build
    /tmp/build-linux-s223.log). Linux binary rebuilt BEFORE its battery.
  * Docs: FEEDBACK F-023 (root cause + fix + proof; user re-test pending), ROADMAP CURRENT
    (s223), RAM_MAP s223 (door family + scan discriminator), ANCHORS s223 block + s221
    offset corrections. Tooling: s223-coop2-door.input; generator + asm + adapter updated.
    playable/ refreshed this session.
  * => Next: f5 USER PLAY RE-GATE (F-023 nose re-test: P2 UP at the nose warps and keeps
    control; no invisible duplicate). Then F-017 remainder C2 jump-pad (009396->CCCA +
    009382 #CC72 guard stub) / C3 checkpoint (runtime capture); F-017 closes => co-op
    ships (f7). LOW-PRIORITY polish queued: F-021 cape colors, F-022 P2 distinct look.

## s224 — F-024 toilet-warp P2 freeze FIXED (level-exit handlers restored; obj2 transition survival) + F-023 nose USER-VERIFIED

  * User report (2027-01-01, s223 build play-test): "Tested and confirming that nose warp
    is working. Found one more case where P2 controls stop working - P2 attempt to toilet
    warp (flush)." => F-023 nose fix USER-VERIFIED (f5 play gate CLOSED); F-024 filed
    BEFORE coding. Replay zip playable/boogerman-engine-win64/logs_toilet_warp_P2_hang.zip
    (from-boot, empty .sav, 15254 exec, complete session; [coop] mode=1 + [cheats] lives=1,
    rewind enabled=1 with 2543 periodic snapshots / 0 restores). RE done in the MAIN thread
    (the faithful replay made the root cause directly accessible — s214/s223 precedent; no
    worker needed).
  * REPRO (saved s223 playable exe BUILD fd670a18; live settings restored into
    GENESIS_USER_DIR; GENESIS_REPLAY_RECORD=0; --replay-diagnostic --benchmark, headless
    dummy): ALL 15254 recorded executions MATCHED, no global HALT, no [COOP2-DUP] (P2-only
    stall). OBJ-TL taps (obj2 ctx FF1B6E): obj2 walks to wx=11A8; P2 DOWN at the toilet
    f14573-14587 (the flush); from f14575 resume oscillates 030964/030970 (= copy of the
    008812/00881E exit wait loop) to session end; wx stuck 11A8; handler = idle hub 0325E4.
    Mode FF0244 stayed 10 (the 00882A commit never ran). P1 keeps moving.
  * ROOT CAUSE (F-024): the toilet flush routes obj2 into the LEVEL-EXIT handler family
    that s223 left CONT_IDLE on purpose. P2 DOWN runs site 0087F8 `move.l #$CA8C,$48`
    (exit anim) — CONT_IDLE => idle hub 0325E4. The exit wait loop 008806-008826 (jsr $4970
    runs the handler; jsr $31E0/$453E; yield $3A14; `tst +4C; bmi $882A; bra $8806`) never
    exits because the idle hub never writes +4C=-1 (only CA8C's $49AA tail does). EXACT
    s216 rope / s223 nose pathology, in the exit family (0087F8 CA8C / 008848 CAD0).
  * FIX (guest-native; P1 untouched; OFF installs nothing) — DESIGN REVERSAL of s223:
    generator OVERRIDES += 2 CONT_OVERRIDE rows restoring the ORIGINAL above-cut exit
    handlers: 0087F8->CA8C (toilet/level exit anim), 008848->CAD0 (exit variant). Both
    object-generic VERIFIED (CA8C = ctx+54 $115->$128 anim + $4B8C/$49B0/$4AF2/$49AA +
    $6F82 sound whose inline params live in the ORIGINAL ROM; CAD0 = $1EF->$214 anim ->
    AA90 $49AA done-loop; 008848's wait loop 00886E exits to in-cut 008274 reset/respawn,
    NO mode commit). NO numeric cmpi targets CA8C/CAD0/A4A8 anywhere in the ROM (s224
    compare-scan) => no s212 ordering hazard. The toilet IS a level exit, so obj2 must
    complete it: the 00882A mode commit (FF0258++, FF0244:=FF0A98, FF0284|=5) advances BOTH
    players (natural co-op: either partner triggers the exit); the s209/s210 arena-reset
    hardening re-creates obj2 in the new level. Regenerated sites.h: count STAYS 250 (2
    CONT_IDLE->CONT_OVERRIDE in place; CONT_IDLE 13->11, CONT_OVERRIDE 36->38), 0 errors,
    0 residual. Host hook boogerman_coop2.c adds [COOP2] ctx REFOUND (re-detection after the
    transition wipe) so obj2 transition survival is provable.
  * HEADLESS PROOF (fixed exe + converted .input route — replay-diagnostic aborts at first
    divergence = the f14575 fix point, so the route is the way; s216/s223 pitfall): flush
    f14575 -> handler CA8C -> $49AA done -> mode commit f14653 (pc 03097C FF0258 0->1,
    030984 FF0244:=1024, 03098E FF0284|=5) -> mode 0x24 (f14683) -> ctx LOST (arena reset)
    -> REFOUND ctx=FF1C1E resume=0312BA -> obj2 re-created wx=0098 (f14745) and WALKS on P2
    LEFT (0096->0071) / RIGHT (0074->0094), 121 distinct wx to session end. No HALT, no DUP;
    RUN_DONE 16001. Replay/route confidential (gitignored), NOT committed; no replay-based
    battery check (not repo-reproducible) — s216/s223 precedent.
  * STAGED PROBE tools/s224-coop2-exit.input (repo-reproducible; GENESIS_COOP2=1, OBJ-TL
    1BB8,1BBA,1B84,0244,0258,0284, capture-to 8600; P1 idle): stages obj2 into the exit wait
    loop (resume 030958 = copy of 008806, handler CA8C, destination FF0A98=1024, ground wy +
    zero vel/imp) => the restored exit runs to completion + transition + obj2 re-create +
    responsive. Deterministic RUN_DONE 8bd48530472cc890. PITFALL: the intro cutscene runs to
    f6033 before mode 0x10 — capture-to 6000 exits BEFORE gameplay (prefix stuck at 0x03);
    use 8600 like s223. The mode commit IS the wait-loop completion proof (00881E exits only
    on +4C=-1; a direct +4C tap is slot-fragile under arena churn).
  * BATTERY +10 checks/platform: 2 static site guards (coop2-exit-site-87f8/8848) + 8 staged
    probe checks (spawned/commit/mode/refound/responsive/nohalt/nodup/done-run);
    coop2-nodup-all-probes now includes s224exit.log (s188-s224). NO stub PC shift (site
    overrides only + host C marker) — the s221/s223 stub anchors unchanged (coop2-health-
    obj2-health / coop2-door-warp / coop2-door-done-run all still PASS).
  * BATTERY RECEIPTS: Win 144 checks 140 PASS + ONLY the 4 pre-existing hybrid-drift FAILs
    (Next Work 8); Linux 130/130 ALL PASS. All 10 s224 checks PASS both. OFF f13000 hash
    EXACT both 85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C. Logs
    native/captures-us/battery-win-s224.log + /tmp/battery-linux-s224.log (build
    /tmp/build-linux-s224.log). Linux binary rebuilt BEFORE its battery.
  * Docs: FEEDBACK F-024 (root cause + fix + proof; user re-test pending) + F-023
    USER-VERIFIED, ROADMAP CURRENT (s224), RAM_MAP s224 (exit family + transition survival),
    ANCHORS s224 block. Tooling: s224-coop2-exit.input; generator + adapter updated.
    playable/ refreshed this session.
  * => Next: f5 USER PLAY RE-GATE (F-024 toilet re-test: P2 DOWN flush warps BOTH players
    and P2 keeps control in the new level). Then F-017 remainder C2 jump-pad (009396->CCCA +
    009382 #CC72 guard stub) / C3 checkpoint (runtime capture); F-017 closes => co-op ships
    (f7). LOW-PRIORITY polish queued: F-021 cape colors, F-022 P2 distinct look.

## s225 — F-024 FORWARD user-verified; F-025 RETURN-transition P2 off-screen filed (root cause proven) + next-work decision — DOCS ONLY

  * User report (2027-01-01, s224 build play-test): "Now P2 successfully flushes and both
    appear in the sewers. I was able to finish sewers and flush back (by P2) to Level 1 BUT
    only P1 appeared on Level 1. P1 [sic: P2] was not there, either he did not spawn or
    spawn invisible or spawn at wrong place off screen - I don't know." => F-024 FORWARD
    flush USER-VERIFIED (both appear in sewers); the RETURN direction is a NEW bug. User
    scope for this session: "Feedback + next work decision only" => NO code change, NO
    battery, NO make-playable (docs-only per house rule); read-only replay analysis only.
  * REPRO (saved s224 playable exe BUILD 7b56b114; live settings [coop] mode=1 + [cheats]
    lives=1 restored into GENESIS_USER_DIR; --replay-diagnostic --benchmark, headless
    dummy): ALL 29551 recorded executions MATCHED (logs_back_from_sewers_P2_not_spawns.zip,
    from-boot, complete, 4926 periodic snapshots / 0 restores). RE in MAIN thread (faithful
    replay made it directly accessible — s214/s223/s224 precedent; no worker needed).
  * ROOT CAUSE (F-025, PROVEN): obj2 IS re-created after the return (ctx LOST -> REFOUND
    FF1ABE) — NOT a spawn failure. But the stub re-spawns obj2 at the level DEFAULT start
    (wx=0098 @f27717, pc 002D80) while P1 re-spawns at the transition RETURN POINT
    (wx=1378 @f27702, pc 002D80). ~4832 px apart; camera follows P1 => obj2 far OFF-SCREEN
    left. obj2 is alive + responsive (walks 0098->0063 on P2 input), just invisible. Forward
    flushes (L1->sewers) work only because the spawn point there EQUALS the level start
    (both wx=0098). Measured transition sequence: f11333 L1->sewers (mode 24, REFOUND
    FF1C1E), f12683 death/respawn->L1 (hurt-region PCs 00A156/00A2F2/00A30E, REFOUND
    FF1B16), f20283 ->sewers (REFOUND FF1C1E), f27621 return flush->L1 (mode 10, REFOUND
    FF1ABE = the bug). The stub's post-transition obj2 re-creation uses a FIXED spawn
    instead of tracking P1's actual spawn position.
  * DECISION (next work): FIX F-025 = spawn obj2 at/near P1's actual post-transition spawn
    (so it is on-screen after ANY transition, incl. returns). This is the next priority
    (a co-op correctness bug — P2 effectively vanishes after a return — blocks the FULL
    PARTNER goal), ahead of the F-017 C2 jump-pad / C3 checkpoint remainder. Approach for
    next session: locate the stub's re-creation spawn write (pc 002D80 region / the s209/
    s210 arena-reset re-create path), make obj2 inherit P1's spawn wx/wy (or a small offset),
    harness-verify with a return-transition probe + battery Win+Linux, then f5 user re-gate
    (flush to sewers AND back, P2 visible both ways).
  * Docs: FEEDBACK F-025 filed (root cause + evidence) + F-024 status -> FORWARD
    USER-VERIFIED / return split to F-025; ROADMAP CURRENT (s225) + Next Work (F-025 first).
    No code/site/battery/ANCHORS change (nothing to anchor yet — the fix is next session).
    Replay zip confidential/local-only (gitignored), NOT committed.
  * => Next: implement F-025 (obj2 post-transition spawn tracks P1), battery Win+Linux, f5
    user play re-gate (both directions). Then F-017 C2 jump-pad / C3 checkpoint => co-op
    ships (f7). Polish queued: F-021 cape colors, F-022 P2 distinct look.

## s226 — feedback batch filed: F-026 dig / F-027 stomp-breakable / F-028 stomp-enemies + far-distance teleport safety request — DOCS ONLY

  * User (2027-01-01): "Don't start fixing F-025 yet. More feedback before that." Five
    play-test replay zips dropped in playable/boogerman-engine-win64, each showing P2 fail
    then P1 succeed. Scope: FILE feedback + next-work decision only => NO code change, NO
    battery, NO make-playable (docs-only house rule); bounded read-only replay analysis.
  * NEW items filed (all faithful-replayed on the saved s224 exe BUILD 7b56b114, ALL
    executions matched, obj2 alive — no HALT/freeze/DUP, ctx FF1B6E — but the interaction
    has no effect; mechanism INFERRED, to pin at fix time):
    - F-026 dig garbage pile (hold DOWN on a garbage heap => dig until item found/picked):
      logs_dig_garbage_pile.zip, 3615 exec. Likely F-017 world-interaction / idle-redirect
      class (dig trigger/handler P1-scoped or CONT_IDLE). NOT yet root-caused.
    - F-027 stomp-breakable (jump on objects to destroy them): logs_jump_on_breakable_obj.zip,
      3774 exec. Landing/stomp contact response; may share root cause with F-028.
    - F-028 stomp-enemies (jump on enemies to hurt/kill): logs_jump_on_enemies.zip, 4127
      exec. DISTINCT from burp/throw projectile damage (confirmed working s222). Landing/
      stomp contact response; may share root cause with F-027.
  * ALREADY-REPORTED items got fresh evidence (no new F-ID): logs_jump_on_jumppad.zip (4300
    exec) + logs_jump_on_checkpoint.zip (8565 exec) => F-017 C2 jump-pad / C3 checkpoint
    (both complete on the same s224 build; inspected, not re-run this session).
  * SAFETY REQUEST (user, to implement WITH F-025, NOT as the F-025 fix): when P2 is more
    than 1.5x the visible-area width from P1, teleport P2 to P1. An EXTRA far-distance guard
    against P2 getting lost off-screen; the F-025 spawn-position remedy stays the
    correct/intended fix (do not substitute the teleport). Distinct from the rejected
    continuous leash (s219 camera-follows-P1): one-shot reposition only when very far.
    Env/config-gated, OFF-safe. Recorded in F-025 + ROADMAP Next Work.
  * Docs: FEEDBACK F-026/027/028 filed + F-025 safety-request bullet + F-017 C2/C3 fresh
    evidence; ROADMAP CURRENT (s226) + Next Work (F-025 + safety first, then the s226
    interaction backlog + C2/C3). No code/site/battery/ANCHORS change. Replay zips
    confidential/local-only (gitignored), NOT committed.
  * => Next: implement F-025 (obj2 post-transition spawn tracks P1) + the far-distance
    teleport safety, battery Win+Linux, f5 re-gate (both directions). Then root-cause + fix
    F-026/027/028 + C2 jump-pad / C3 checkpoint via their faithful replays => F-017 closes
    => co-op ships (f7). Polish queued: F-021 cape colors, F-022 P2 distinct look.

## s227 — F-025 teleport-safety dimensions clarified: BOTH width and height — DOCS ONLY

  * User clarification (2027-01-01) of the s226 far-distance safety request: "There are
    some levels that are too vertical. 1.5 x both dimensions should be considered. Just
    correct the feedback now." => the s226 wording ("1.5x the visible-area width", which I
    had read as horizontal-only) is SUPERSEDED: the teleport triggers when P2 is > 1.5x the
    visible-area WIDTH away horizontally OR > 1.5x the visible-area HEIGHT away vertically.
    Both dimensions count because some levels are very vertical (P2 can be lost above/below
    P1 even when horizontally close). Still an EXTRA guard, NOT the F-025 spawn fix; still
    one-shot / env-gated / OFF-safe / distinct from the rejected continuous leash.
  * Docs corrected: FEEDBACK F-025 safety bullet (both dimensions + user quote), ROADMAP
    CURRENT + Next Work. No code/site/battery/ANCHORS change; no battery / make-playable
    (docs-only). F-025 + safety remains next work.
  * => Next: unchanged from s226 — implement F-025 (obj2 spawn tracks P1) + the
    both-dimension far-distance teleport safety, battery Win+Linux, f5 re-gate; then
    F-026/027/028 + C2/C3 => co-op ships (f7).

## s228 — F-025 RETURN-transition P2 off-screen FIXED (obj2 spawn tracks P1) + far-distance teleport safety guard IMPLEMENTED

  * Scope (ROADMAP Next Work s227): implement F-025 (obj2 post-transition spawn tracks P1)
    + the user's far-distance P2->P1 teleport safety (BOTH dims, s227) as an EXTRA guard,
    NOT the fix. Harness-verify (return probe + battery Win+Linux), then f5 user play
    re-gate. Root cause PROVEN s225 (faithful replay 29551/29551 on the saved s224 exe BUILD
    7b56b114): the stub re-creates obj2 after a transition wipe but reads the FROZEN
    install-time spawn words $034200/02 (poked once at install = P1 config FF0A58+$18 /
    FF0A5A-$20) => RETURN flush obj2 at level default wx=0098 while P1 at the return point
    wx=1378 (~4832px off-screen). RE in MAIN thread (staged probes made it directly
    accessible — s214/s223/s224/s225 precedent; no worker needed).
  * FIX 1 — F-025 spawn tracking (host-side, boogerman_coop2_frame; P1 untouched, OFF
    installs nothing): track P1's LIVE worldX/worldY (FF1A24/FF1A26) into the stub spawn
    words $034200/02 (= P1+$18 / P1-$20) EVERY gameplay frame, gated FF1A5C!=0 (the stub's
    own create gate => P1 wx/wy valid). The frame hook fires at the $000776 instruction hook
    IMMEDIATELY BEFORE the patched JSR to the stub's spawn scan, so the words are fresh
    before every re-create (race-free); runs even while obj2 LOST (before the ctx scan). Env
    GENESIS_COOP2_SPAWN_X/Y overrides skip tracking (staged-probe geometry preserved). NO
    stub/site-table change (COOP2_SITE_COUNT stays 250; no stub PC shift — s221/s223/s224
    stub anchors unchanged). [COOP2] ctx REFOUND marker extended with wx/wy.
  * FIX 2 — far-distance teleport guard (EXTRA, NOT the F-025 fix): one-shot reposition of
    obj2 to P1+$18 when |dx| > 1.5x visible WIDTH (320+2*g_ws_margin => 480/600) OR |dy| >
    1.5x visible HEIGHT (224 => 336) — BOTH dimensions (s227 user: vertical levels). Signed
    16-bit deltas (world coords wrap; levels <32768px). POSITION-ONLY (state words
    preserved). boogerman_coop2_teleport_armed(): env GENESIS_COOP2_TELEPORT set ? e[0]!='0'
    : (coop_mode==1) => launcher co-op play ON, env-armed probes INERT unless =1; =0 forces
    off. Marker [COOP2-TELEPORT] from/to/dx/dy (cap 64). One-shot (distance clears after =>
    not the rejected continuous tether, s219).
  * PITFALL FOUND (s228 diag): zeroing motion/state words (+32/+34/+36/+38) around the
    teleport STALLED obj2's idle->walk entry (P2 RIGHT held 200f, FF0504=8, resume idle
    03038A, wx frozen 0098). A minimal position poke + teleport walks normally (wx
    0098->0140+). The s221-style probe staging zeroing (+38/+3A) ALSO stalls idle obj2 =>
    the teleport probe pokes position ONLY. Fix = position-only reposition; obj2 stays
    responsive, guest ground clamp re-settles. (Which exact word gates stand/walk not
    pinned — not needed; position-only is proven safe.)
  * MEASURED PROOF (staged probes, fixed exe):
    - RETURN (tools/s228-coop2-return.input, GENESIS_COOP2=1, OBJ-TL 0A58,1A24,1B84,0244,
      0258,0284, capture-to 8600; P1 idle): stages return-to-L1 exit (resume 030958 = copy
      of 008806, handler CA8C, dest FF0A98=1010) + return point FF0A58=1378/FF0A5A=0108. The
      FF0A58 poke SURVIVES the L1 load (guest create reads FF0A58/5A; C3 "no gameplay
      writer" = none during normal play, transition loads set it) => P1 re-spawns wx=1378.
      Mode commit f6813 pc03097C FF0258 0->1 / pc030984 FF0244:=1010 -> ctx LOST -> REFOUND
      ctx=FF1ABE resume=0312BA **wx=1390** (P1+$18) wy=0061 -> obj2 WALKS on P2 RIGHT (XMOVE
      dir=+1 from=1390 to=14E9 p1x=1378). No HALT, no DUP. RUN_DONE frames=8601
      state=1ccf4f89beb0865c. PRE-FIX obj2 re-created at frozen 0098 (the bug).
    - TELEPORT ON (tools/s228-coop2-teleport.input, GENESIS_COOP2=1 + GENESIS_COOP2_TELEPORT=1,
      OBJ-TL 1B84,1B86,1A24,1A26; P1 idle 0080/00E8): stage obj2 wx=02B0 (dx=560>480) then
      wy=0268 (dy=384>336), position-only. [COOP2-TELEPORT] from=02B0,00E8 to=0098,00E8
      dx=560 dy=0 (horizontal) + from=0098,0268 to=0098,00E8 dx=24 dy=384 (vertical); obj2
      WALKS after (XMOVE dir=+1 from=0098 to=0177 p1x=0080). No HALT/DUP. RUN_DONE
      f0a7fbb44c910e58.
    - TELEPORT OFF (same probe, GENESIS_COOP2_TELEPORT=0): NO [COOP2-TELEPORT] marker (guard
      inert), no HALT/DUP (obj2 at the fatal 02B0 spot dies -> shared-health P1 death/respawn,
      clean). RUN_DONE 88a5e5891b5a3d84.
  * BATTERY (Win then Linux, background sequential): +18 checks/platform (return 8, teleport
    ON 7, OFF 3). Win 162 checks 158 PASS + ONLY the 4 pre-existing hybrid-drift FAILs
    (hybrid-us-census-off/ws-on, hybrid-eu-f2024-off/ws-on — Next Work 8, NOT a regression);
    Linux 148/148 ALL PASS. OFF f13000 hash 85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B
    041AEE5A3227978C EXACT both platforms. s222 menu probe isolated with
    GENESIS_COOP2_TELEPORT=0 (config-armed would arm the guard; the fatal-hazard staging
    places obj2 560px from P1 on purpose). coop2-nodup-all-probes extended to
    s228return/s228tp/s228tpoff (s188-s228). Logs native/captures-us/battery-win-s228.log +
    /tmp/battery-linux-s228.log.
  * Docs: FEEDBACK F-025 -> FIXED s228 (harness-proven; f5 user play re-gate pending) +
    safety-request bullet IMPLEMENTED; ROADMAP CURRENT (s228) + Next Work (f5 re-gate, then
    F-026/027/028 + C2/C3 => co-op ships f7); RAM_MAP s228; ANCHORS "f6 (s228)"; PLAY-public
    co-op safety note (P2 reappears beside P1 after transitions + far-distance safety net).
    Tooling: s228-coop2-return.input + s228-coop2-teleport.input (canonical battery).
  * => Next: f5 user play re-gate for F-025 (flush to sewers AND back, P2 visible both ways)
    + teleport safety feel. Then the s226 interaction backlog: F-026 dig garbage pile, F-027
    stomp-breakable, F-028 stomp-enemies (027/028 may share a landing/contact root cause) +
    F-017 C2 jump-pad (009396->CCCA + 009382 #CC72 guard stub) / C3 checkpoint (runtime
    capture); root-cause each via its faithful replay, fix, battery, f5 re-gate => F-017
    closes => co-op ships (f7). Polish queued: F-021 cape colors, F-022 P2 distinct look.

## s229 — s228 play receipt: F-025 RETURN fix USER-VERIFIED; F-029 teleport placement + F-030 Level-2 missing spawn filed — DOCS ONLY

  * User play-test of the s228 build (2027-01-01). Scope: "Feedback/docs/next work plan
    only." => NO code change, NO battery, NO make-playable (docs-only house rule);
    mechanisms pinned from existing code/RE (no new headless run — token-bounded).
  * RECEIPT:
    + "Toilet warp back to Level 1 works" => F-025 RETURN-transition spawn fix
      USER-VERIFIED; the f5 play gate for the return is CLOSED.
    + "P2 correctly exits level 1 and proper cutscene triggers" => the level-exit family
      (F-024) works for P2; P2 triggers the L1->L2 transition.
    +/- "Teleport works but spawns P2 lower and he appears under the ground or even dies
      ... Better to always teleport P2 above P1." => F-029 filed.
    - "P2 does not spawn at Level 2. I tried to move further to trigger teleport but no
      luck." => F-030 filed.
  * F-029 (teleport placement, mechanism PINNED from s228 code): the guard repositions obj2
    to (P1 wx+$18, P1 wy) — the SAME ground row. The +$18 X offset can embed obj2 in higher
    terrain ("under ground") or drop him over a pit/hazard (death); placing at P1's exact
    wy does not let the ground clamp re-settle him. FIX (user prescription) = teleport
    ABOVE P1 (wy-$20, the install offset) so obj2 drops and the guest ground clamp settles
    him (install spawn proven safe: settle wy=00E8); consider P1's exact X; keep
    position-only/state-preserving (s228 diag: zeroing stalls idle->walk).
    logs_teleport_P2_death.zip (from-boot, complete, .replay 225027 B).
  * F-030 (Level-2 missing spawn, ROOT CAUSE PINNED from s96 RE + s188/s228 code): the
    coop2 stub entry (s188-coop2-cave.asm: cmpi #$10 / #$24) AND the host frame hook
    (gameplay = mode==0x10 || mode==0x24) only accept Level-1 field ($10) + sewers ($24).
    Level 2 gameplay = mode $11 (RAM_MAP s96: "level-2 gameplay 0x11 @10980"; L2 load $14).
    At L2 the stub mode gate never passes => obj2 NOT re-created after the L1->L2 wipe; the
    host gate is also false => no tracking/teleport. The teleport guard cannot recover a
    MISSING obj2 (it repositions an existing ctx) — explains "move further to trigger
    teleport but no luck". DISTINCT from F-025 (spawn POSITION; this is spawn ABSENCE in
    non-$10/$24 levels). FIX = widen the gameplay-mode gate (stub + host) to the full
    field-mode set (password table 005EC4 census); stub edit => byte regen + PC shift =>
    update s221/s223 stub-PC anchors; L2 mode-$11 transition probe + battery + f5 re-gate.
    logs_till_early_level2.zip (from-boot, complete, .replay 2206280 B).
  * Docs: FEEDBACK F-025 -> USER-VERIFIED s229 (+ guard refinement split to F-029) + F-029/
    F-030 filed; ROADMAP CURRENT (s229) + Next Work (F-030 widen mode gate + F-029 teleport
    above P1, then the s226 backlog + C2/C3 => co-op ships f7). No code/site/battery/ANCHORS
    change (docs-only). Replay zips confidential/local-only (gitignored), NOT committed.
  * => Next: implement F-030 (widen gameplay-mode gate; L2=$11) + F-029 (teleport above P1),
    battery Win+Linux, f5 re-gate. Then F-026/027/028 + C2 jump-pad / C3 checkpoint => F-017
    closes => co-op ships (f7). Polish queued: F-021 cape colors, F-022 P2 distinct look.

## s230 — F-030 P2 spawns at ALL field levels (Level 2+) + F-029 teleport ABOVE P1 — FIXED

  * Scope (user): "Yes, fix F-030 and F-029". Code session. Root causes pinned s229
    (F-030 from s96 RE: L2 gameplay mode $11 excluded by the $10/$24 gate; F-029 from
    s228 code: teleport placed obj2 at P1's exact wy). RE in MAIN thread (the mode set
    is in the password table; the fix is a host flag + small stub entry edit).
  * FIX F-030 (host + stub):
    - Host boogerman_coop2_field_mode(mode) checks s_field_modes[26] = the password-table
      005EC4 census (boogerman_launcher.c s_level_modes[], s152/s158: 25 resume points)
      + sewers $24: {06,07,08,09,0A,0B,0C,0D,0E,10,11,12,13,15,16,18,19,1B,1C,1D,1E,20,
      21,22,23,24}. Scattered (NOT a range) => set membership. `gameplay` uses it (was
      mode==0x10||0x24).
    - Host publishes COOP2_FIELD_FLAG ($034204, free cave gap before crouch C0 $034220)
      = 1 if field else 0 EVERY frame post-install at the $000776 hook (before the stub
      scan), even when !gameplay (flag=0 => menus/cutscenes never spawn obj2).
    - Stub entry (s188-coop2-cave.asm) now TST.W $034204.L ; BEQ.W run_dispatch (replaces
      the two CMPI #$10/#$24). Assembled s163-asm68k.py (supports TST.W abs.L; the
      assembler lacks indexed EA, so a host flag beats a guest lookup table). Entry
      26B->10B => s_coop2_stub 348->332B; main-stub internal PCs -16 (spawn 03402E->
      03401E, done 03415A->03414A, health write 034118->034108). FF1A5C create gate
      (s209) + site table (250) + player copy UNCHANGED. Verified the assembler
      reproduces the original 348B stub exactly before editing.
  * FIX F-029 (host): teleport ny = (uint16)(P1 wy - $20) (ABOVE P1, the install spawn
    offset) instead of P1 wy; obj2 drops and the guest ground clamp settles him
    (install-proven safe: settle wy=00E8). X stays P1+$18. Position-only / state-
    preserving unchanged (s228 diag: zeroing motion/state words stalled idle->walk).
    Marker [COOP2-TELEPORT] to=(nx,ny).
  * MEASURED PROOF (staged probes, fixed exe):
    - L2 (tools/s230-coop2-l2.input, GENESIS_COOP2=1, OBJ-TL 1A24,1B84,0244,0258,0284,
      capture-to 9200; P1 idle): stages level exit to L2 (dest FF0A98=1011, handler
      CA8C, resume 030958). Mode commit f6813 pc030984 FF0244:=1011 -> ctx LOST ->
      REFOUND ctx=FF1ABE wx=0D10 wy=02F1 (P1 0CF8 + $18) -> obj2 WALKS at L2 (XMOVE
      dir=+1 from=0D10 to=0E67 p1x=0CF8). No HALT/DUP. RUN_DONE 9201 30cebe053a5172af.
      PRE-FIX obj2 absent at L2 (mode $11 excluded). The staged exit transitioned cleanly.
    - TELEPORT ON (s228-coop2-teleport.input, TELEPORT=1): from=02B0,00E8 to=0098,00C8
      dx=560 dy=0 (horizontal) + from=0098,0268 to=0098,00C8 dx=24 dy=384 (vertical);
      obj2 WALKS after (XMOVE from=0098 to=0177). RUN_DONE 8601 4901b98cea6bc9c7 (was
      f0a7fbb44c910e58). OFF (TELEPORT=0): no teleport, RUN_DONE 88a5e5891b5a3d84
      UNCHANGED (stub entry change does not alter guest RAM state).
    - RETURN regression (s228-coop2-return.input): REFOUND wx=1390, XMOVE 1390->14E9,
      RUN_DONE 8601 1ccf4f89beb0865c UNCHANGED. The verified s228 return fix intact.
  * BATTERY (Win then Linux, background sequential): +7 checks/platform (L2 spawned/
    mode/refound/responsive/nohalt/nodup/done-run). Win 169 checks 165 PASS + ONLY the 4
    pre-existing hybrid-drift FAILs (hybrid-us-census-off/ws-on, hybrid-eu-f2024-off/
    ws-on — Next Work 8, NOT a regression); Linux 155/155 ALL PASS. OFF f13000 hash
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT both.
    coop2-health-obj2-health anchor pc 034118->034108 (Win+Linux); teleport to-wy
    00E8->00C8 + ON digest 4901b98cea6bc9c7 (Win+Linux). coop2-nodup-all-probes +=
    s230l2 (s188-s230). Logs battery-win-s230.log + /tmp/battery-linux-s230.log.
  * Docs: FEEDBACK F-029/F-030 -> FIXED s230 (+PROOF); ROADMAP CURRENT (s230) + Next
    Work (f5 re-gate, then s226 backlog + C2/C3 => co-op ships f7); RAM_MAP s230;
    ANCHORS "f6 (s230)". Tooling: s230-coop2-l2.input (canonical battery); s188-coop2-
    cave.asm entry updated + s_coop2_stub regenerated.
  * => Next: f5 user play re-gate for F-030 (P2 appears at Level 2+) + F-029 (teleport
    lands P2 safely above P1). Then F-026/027/028 + C2 jump-pad / C3 checkpoint => F-017
    closes => co-op ships (f7). Polish queued: F-021 cape colors, F-022 P2 distinct look.

## s231 — F-030 Level-2 spawn USER-VERIFIED; F-029/F-031 teleport robustness FIXED (coll sync + behind P1)

  * User play receipt (s230 build, 2027-01-02): "Tested and confirm P2 correct spawn at level
    2" => F-030 USER-VERIFIED (f5 gate closed). "Teleport is still problematic": P2 still dies
    in the simple walk-away test (logs_teleport_P2_death2.zip) + air-walk at L2 — P2 spawned
    above a branch and walked an invisible line parallel to the branch below
    (logs_teleport_P2_air_walk_bug.zip). Filed F-029 REOPENED + F-031 (air-walk). Scope:
    "Record and proceed with next work" => fix the teleport (open correctness report).
  * ROOT CAUSE — TWO parts, both CONFIRMED by probe (RE in MAIN thread; no worker needed):
    (1) COLL DESYNC (F-031 air-walk): integration $002752 adds impulse to world X/Y AND the
    coll box but NEVER recomputes coll from world pos, so a world-pos-only teleport poke
    desyncs them permanently. MEASURED (s231diag on s230 exe): obj2 wy(FF1B86)=00C8 vs coll
    Y1(FF1B94)=0100 => offset 0x38 (normal 0x18; P1 FF1A26=00E8/FF1A34=0100). Ground clamp
    $00453E reads coll Y1 (feet) => settles obj2 against the stale box => renders 32px above
    its collision = air-walk (the s168 "invisible floor" pattern; s168 host had to refresh
    y1=wy+$18 "stale between integration and next resume").
    (2) HAZARD DESTINATION (F-029 death): obj2 placed at P1's current X (or +$18) lands on a
    hazard P1 is only PASSING THROUGH (P1 moving/invuln); obj2 STAYS => repeated hazard
    self-dmg (cave H3 pc 034472) drains shared pool. MEASURED at 027E near the s221 thorn 02B0.
  * DAMAGE-SOURCE DISCRIMINATION (key s231 finding): the cave hit stubs (H1/H2/H3) fire for
    BOTH P1 and obj2 (redirect only obj2's dmg), so pc=034472 alone does NOT identify the
    victim. Tapped P1 hit/invuln (FF0266/FF0248) vs obj2 (FF0270/FF0271): the walk-away pool
    drain was P1 (FF0266=1, FF0248=0x40 countdown at f7463 — P1 walked into the thorn band on
    the probe route); obj2 FF0271/FF0270 NEVER nonzero => obj2 unharmed. So the behind-P1 fix
    already protects obj2; the probe's P1 damage is incidental. (Avoided a wrong "obj2 dies"
    conclusion / unnecessary worker delegation by measuring the victim.)
  * FIX (host boogerman_coop2_frame teleport, no stub/site change): nx = BEHIND P1 opposite
    P1 velX (FF1A44=ctx+0x36): vx>0 -> P1x-$18, vx<0 -> P1x+$18, vx==0 -> P1x (traversed safe
    ground); ny = P1y-$20 (drop + ground-clamp settle). FORCE obj2 coll box to P1's shape:
    obj2 ctx+$20/$22/$24/$26 = P1 FF1A2E/FF1A30/FF1A32/FF1A34 + (ddx=nx-P1x, ddy=ny-P1y) —
    guarantees coll/world sync even if obj2 pre-desynced. Position-only/state-preserving
    (s228 diag) unchanged. Marker [COOP2-TELEPORT] adds y1=coll feet. Iterated: above-P1+$18
    (s230, hazard) -> above-P1 exact-X (still hazard: P1's current X unsafe to stand) ->
    behind-P1 (traversed ground, safe).
  * MEASURED PROOF (fixed exe): walk-away (tools/s231-coop2-walkaway.input, P1 walks RIGHT
    220f, P2 STAYS — matches user test): teleport to=0266,00A8 dx=486 dy=32 y1=00C0; obj2 NO
    damage (FF0271 never nonzero), ctx never LOST. RUN_DONE 7801 b8805d336665d7f5. Teleport
    probe (P1 idle vx=0 => nx=P1x): to=0080,00C8 y1=00E0 BOTH dims (coll synced), XMOVE
    from=0080 to=015F (responsive). RUN_DONE 8601 050b340dd585cf22. OFF contrast unchanged
    (88a5e5891b5a3d84). Return/L2 probes unchanged (teleport inert there).
  * BATTERY (Win then Linux, background sequential): +6 checks/platform (walkaway spawned/
    teleport/obj2-nohurt/nohalt/nodup/done-run). Win 175 checks 171 PASS + ONLY the 4
    pre-existing hybrid-drift FAILs (Next Work 8, NOT a regression); Linux 161/161 ALL PASS.
    OFF f13000 hash 85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT
    both. Teleport anchors re-anchored (to=0080,00C8 y1=00E0, digest 050b340dd585cf22);
    coop2-nodup-all-probes += s231walk (s188-s231). Logs battery-win-s231.log +
    /tmp/battery-linux-s231.log.
  * Docs: FEEDBACK F-030 USER-VERIFIED + F-029/F-031 FIXED s231 (+ROOT CAUSE/PROOF); ROADMAP
    CURRENT (s231) + Next Work (f5 teleport re-gate, then s226 backlog + C2/C3 => co-op ships
    f7); RAM_MAP s231; ANCHORS "f6 (s231)". Tooling: s231-coop2-walkaway.input (canonical).
  * => Next: f5 user play re-gate for F-029/F-031 (teleport lands P2 safely behind/above P1,
    no death / air-walk). Then F-026/027/028 + C2 jump-pad / C3 checkpoint => F-017 closes =>
    co-op ships (f7). Polish queued: F-021 cape colors, F-022 P2 distinct look.

## s232 — s231 play receipt: F-029/F-031 teleport USER-VERIFIED; F-032 vertical mid-jump edge case documented (accepted) — DOCS ONLY

  * Scope: user "Feedback only." Play receipt on the s231 playable win64 build (2027-01-02).
    Docs-only session: no code, no battery, no make-playable (docs-only convention).
  * User play receipt (findings):
    + "P2 Horizontal teleport works fine" => F-029 horizontal USER-VERIFIED.
    +/- "P2 vertical teleport does everything correct but sometimes P2 can die if he spawns
      between branches (mid-jump teleport). Maybe death plane became too high because of some
      incorrect miscalculation. Maybe even game does it intentionaly. I don't know. I don't want
      to spend more effort on this item. It is just a safety measure, not a game mechanic. Just
      document the problem." => residual edge case filed F-032, DOCUMENTED + ACCEPTED (no fix).
    + "No air-walk observed" => F-031 USER-VERIFIED FIXED (f5 gate closed).
    + "Found item that replaces throw with spit. Animation and projectile work correctly for P2"
      => item-driven attack swap (F-017 C1 items + shared abilities) confirmed in play.
    + "Reached Level 3 naturally. Selected some level using level select in menu. Selected
      boss-level using level select in menu. In all 3 cases P2 spawned correctly." => F-030
      all-level spawn RE-VERIFIED (natural progression + LEVEL SELECT normal + boss).
    + "Tested Quick Save / Quick Load. P2 appear on the same position as he was before and
      controls are still functional." => save/load preserves obj2 position + controls (verified).
  * F-032 (NEW, next free F-ID): vertical teleport firing while P1 is MID-JUMP between two
    branches can place obj2 (forced drop at P1y-$20, behind P1) in the gap => fall/contact death.
    USER DECISION: accept + document, NO fix planned — the far-distance teleport is an extra
    safety guard (F-025), not a core mechanic. The user's "death plane too high / miscalculation"
    is UNVERIFIED speculation (no probe run; user declined further effort) — recorded as a
    hypothesis, NOT a measured fact. Re-open only on user request.
  * Docs changed: FEEDBACK F-032 filed (Open, accepted limitation); F-029 + F-031 status ->
    FIXED s231 + USER-VERIFIED s232 (f5 teleport gate CLOSED; residual split to F-032); F-030
    RE-VERIFIED s232 (L3 natural + level-select + boss); F-017 + s232 spit-item confirmation.
    ROADMAP CURRENT (s232) + Next Work (f5 teleport gate closed; NEXT = s226 backlog F-026/027/028
    + F-017 C2/C3 => co-op ships f7; polish F-021/F-022). No RAM_MAP/ANCHORS change (no new
    measured constants/addresses; the death-plane hypothesis is unverified).
  * => Next: the s226 interaction backlog — F-026 dig garbage pile, F-027 stomp-breakable,
    F-028 stomp-enemies (027/028 may share a landing/contact root cause) + F-017 remainder C2
    jump-pad / C3 checkpoint; root-cause each via its faithful replay, fix, battery, f5 re-gate;
    then F-017 closes and co-op ships (f7). Polish queued: F-021 cape colors, F-022 P2 look.

## s233 — s226 interaction backlog FIXED: F-026 dig (harness-proven) + C2/F-027/F-028 stomp/bounce/pad (one mechanism, normalizing guard stub)

  * Scope (ROADMAP Next Work s232): root-cause + fix the s226 interaction backlog (F-026 dig
    garbage pile, F-027 stomp-breakable, F-028 stomp-enemies) + F-017 C2 jump-pad. Token-heavy
    m68k root-cause hunt delegated to the PAID DeepSeek worker (re-worker-paid, BACKGROUND;
    privacy override — ROM-derived RE never goes to the free/CoArena tier). Worker returned a
    complete report (static capstone RE + ROM byte-scans, read-only, no commits); main thread
    VERIFIED every claim via capstone + the harness before integrating (treat output as evidence).
    C3 checkpoint deferred (needs runtime capture). C2 handled in the main thread.
  * WORKER FINDINGS (verified): NONE of the three is a world-object P1-hardcode. FF1A0E abs
    scan = 26 hits ALL in engine core (002754..005866), ZERO in handler space; FF0502 outside
    the cut only in menus/title/level-2. F-026 = player-side dig handler mis-overridden;
    F-027/F-028/C2 = ONE player-side landing/stomp path (the worker's key consolidation).
  * F-026 DIG ROOT CAUSE (capstone-verified): idle DOWN -> crouch 008642; 008664 #B9EE plain
    crouch (-> C0 stub); 008672 move.w #$4E,d0 jsr $0042F6 (floor tile-class scan, $4E =
    diggable garbage heap); ON heap 008682 move.l #B848,$48 (DIG entry). Sibling sub-state
    008620 #4E scan -> 008630 #B85E (DIG loop head). s212 mis-classified BOTH 008682/008630 as
    plain crouch -> C0 ($034220), so obj2 crouched on heaps but never dug. B848..B9EE object-
    generic (anims 32/1E7/1E8.. + $4B8C/$49B0 + shared FF027A/7C dirt staging via $34E0 inline
    params + 00B9C6 jsr $3A2E mask $200 + 00B9D8 jsr $36BA releases the buried item; no P1 abs).
  * F-026 FIX (guest-native, P1 untouched, OFF installs nothing): generator OVERRIDES restore
    008682->B848 + 008630->B85E (CONT_OVERRIDE; s216 restore-object-generic pattern; run at
    original addresses, bra.w A96A/B85E in original space => no branch-range hazard; $34E0
    inline params correct in original ROM; heap/item target is a guest object => s221 h1
    hit-stub byte-faithful std path). Plain crouch (008664/008612 -> C0) unchanged.
  * C2/F-027/F-028 ROOT CAUSE (capstone-verified, ONE mechanism): gate class ctx+2C & 2 =
    stompable/bounceable (35 objects: enemies type5 00D79C, breakables, jump-pad). Airborne
    query 009374 move.w #2,d0 jsr $3A2E (mask 2, stores target slot -> ctx+$A) when falling
    (00936A velY>=0) -> guard 009382 cmpi.l #$CC72,$48 bgt 93A4 -> 009396 move.l #CCCA,$48 =
    stomp/bounce handler CCCA (00CCCA velY:=$F700 bounce; 00CD06 jsr $36BA d0=1 damages the
    gate-2 target => enemy hp 1->0 destroy tail 00DEAA; breakable ->0 destroys; pad damaged).
    Projectiles already work for obj2 (damage runs from the SPAWNED projectile, not this
    landing handler). TWO obj2 blockers: 009396 CONT_IDLE ($0325E4) + the kept-original guard
    ALWAYS diverts obj2 (cave fall resumes A97A+delta=$032ACC / AACE+delta=$032C20 > $CC72).
  * C2/F-027/F-028 FIX: 009396->CCCA (CONT_OVERRIDE) + 009382 BRA.W {60,00,30,2a} (CONT_OVERRIDE
    byteOff 0) -> NORMALIZING guard stub $034500 (tools/s233-coop2-stomp.asm, s_coop2_stomp_guard
    [50] in boogerman_coop2.c, s163-asm68k.py assembled + capstone-verified): if ctx+$48 in
    [$030200,$0334E0) subtract $28152 then cmpi #$CC72, else cmpi direct; preserves D0 (009394
    bclr D0,(a4) needs the query result; MOVE leaves CCR intact); tail-JMP $0314E0 (continue=
    00938E+delta) / $0314F6 (skip=0093A4+delta). **RETRACTED initial approach:** a plain
    threshold shift to $034DC4 (CC72+delta) is UNSAFE — restored-original handlers CD4E/CD7E/
    CEF8/CF70/D202 (> CC72 but < 034DC4) would wrongly pass (worker caught this; the normalize
    stub is exactly P1-faithful for every resume). Site count 250->251 (CONT_SHIFT 44,
    CONT_OVERRIDE 40, CONT_IDLE 10), regen 0 errors. No stub PC shift (stub block grows into
    the free cave gap after the s221 health block which ends $0344D6).
  * MEASURED PROOF (fixed exe):
    - DIG staged probe tools/s233-coop2-dig.input (GENESIS_COOP2=1 + TELEPORT=0 + RUN_DONE=1,
      OBJ-TL 1BB8,1B84,1B86, capture-to 8000; P1 idle): obj2 poked onto the level-1 heap tile
      wx=0121 wy=00E8 (coll synced) + P2 DOWN 90f => pc=0307D4 (008682 copy) writes **B848**
      (pre-fix wrote 034220 C0), dig loop B85E + anims B92A/B940/B956/B96C cycle (f6885..6971).
      RUN_DONE 8001 **343d1d9575abe493**, no HALT/DUP. ALSO the user dig replay route converted
      to .input on the fixed exe: obj2 resume B848/B85E + anims at f2833/f2923 (confidential).
    - STOMP trigger: mechanism + capstone guard stub + sites + object-generic CCCA verified;
      obj2 locomotion intact (jumps/apex $B4, no HALT/DUP in all probes). A clean headless
      TRIGGER repro is BLOCKED by staging precision (see pitfalls) => stomp/breakable/enemy/
      jump-pad feel = f5 USER PLAY RE-GATE (s221 precedent: capstone-verified + f5 gate).
  * PITFALLS FOUND (staging the stomp trigger): (1) fake guest objects carved from the free
    arena block HALT the dispatcher at garbage PC=$000102 op=$4741 (the chain needs full ctx
    fields — frame-table +4E, art bank +3E, proper link termination; even a 58-byte active block
    + free terminator HALTed). (2) real objects (FF1B16 gate-$80) reset via their handlers;
    host WRITE_RAM* pokes are NOT logged by OBJ-TL (guest-bus writes only). (3) resume pokes
    fight the state machine: $032ACC = jump-RISE (A97A anims), $032C20 = fall (AACE), mid-handler
    $0314C6 redirects to the CC16 fall pose; obj2 lands on ground before the query overlaps.
    (4) converted replay routes drift off SMALL targets (dig's large heap tile tolerated it;
    P1 never reaches 009374 in the converted jumppad route — the precise pad landing doesn't
    survive conversion). (5) DUMP_RAM paths resolve relative to the EXE dir (use absolute
    S:/... forward slashes); GENESIS_RUN_DONE=1 prints "RUN_DONE frames=" (else "[DONE] N
    frames completed"); cmd.exe mangles python -c with >| quotes (use WSL script files).
  * TOOLING: tools/s233-coop2-dig.input (canonical battery dig probe), tools/s233-coop2-stomp.asm
    (guard stub source). Generator + adapter updated. A scratch replay->input converter +
    converted routes + RAM dumps live in .qwen/tmp (gitignored, confidential, NOT committed);
    the non-triggering scratch stomp probe was deleted (not evidence of the fix).
  * BATTERY (Win then Linux, background sequential): +13 checks/platform (6 static guards:
    coop2-dig-site-8630/8682, coop2-stomp-site-9396/9382, coop2-site-count-251, coop2-stomp-
    guard-normalize; 7 dig probe: spawned/entry/loop/anim/nohalt/nodup/done-run). Win **188
    checks 184 PASS + ONLY the 4 pre-existing hybrid-drift FAILs** (hybrid-us-census-off/ws-on,
    hybrid-eu-f2024-off/ws-on — Next Work 8, NOT a regression); Linux **174/174 ALL PASS**.
    OFF f13000 hash **85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT
    both**. coop2-nodup-all-probes += s233dig (s188-s233). Logs native/captures-us/battery-win-
    s233.log + /tmp/battery-linux-s233.log (build /tmp/build-linux-s233.log). Linux binary
    rebuilt BEFORE its battery.
  * Docs: FEEDBACK F-026 FIXED+proven, F-027/F-028 FIXED (mechanism) + f5 pending, F-017 C2
    DONE; ROADMAP CURRENT (s233) + Next Work (f5 re-gate dig+stomp, C3 checkpoint, then f7);
    RAM_MAP s233 (dig + stomp mechanism + object chain + pitfalls); ANCHORS f6 (s233).
    playable/ refreshed this session.
  * => Next: f5 USER PLAY RE-GATE for the s233 fixes (F-026 dig hold-DOWN-on-heap => item;
    F-027 stomp-breakable; F-028 stomp-enemies; C2 jump-pad — all share the restored stomp/
    bounce path). Then F-017 C3 checkpoint (runtime capture; logs_jump_on_checkpoint.zip 8565
    exec) => F-017 closes => co-op ships (f7). Polish queued: F-021 cape colors, F-022 P2 look.

## s234 — play receipt: F-026 dig USER-VERIFIED; s233 stomp fix FAILED; RETRACTED "airborne bypass" (log-decoding error); verified query misses on no-overlap

  * Scope (docs + investigation, NO code change): user play-tested the s233 build in one
    session (logs_s233_testing.zip): "+ P2 garbage digging works fine. - Jumps on
    breakables/enemies/jumppad/checkpoint don't work." F-026 dig USER-VERIFIED. F-027/F-028/
    C2 stomp + C3 checkpoint still fail => the s233 stomp fix did NOT work in play.
  * Faithful reproduction: saved playable exe BUILD 82821d96 (git 35749a2-dirty = s233 fixed
    build pre-commit; the BUILD-string source file wasn't recompiled so its timestamp reads
    12:36:52, but the coop2 code IS s233 — dig working confirms). Isolated repro dir
    .qwen/tmp/s234-repro with the user's LIVE settings.ini ([coop]mode=1 [cheats]lives=1
    [input]; the recorder sidecar DROPS these). Ran saved exe --no-launcher
    --replay-diagnostic --benchmark 2147483647 + GENESIS_COOP2=1 TELEPORT=1 OBJ_TL.
    **ALL 12114 recorded executions matched**; obj2 ctx FF1B6E.
  * **RETRACTED the s234 initial root-cause ("obj2 airborne bypasses 009374 / never A97A/
    AACE")** — it was a LOG-DECODING ERROR, caught by the paid worker (re-worker-paid,
    background) + main-thread verification:
    - OBJ-TL taps the LOW WORD of the 32-bit continuation ctx+48 (FF1BB6 hi / FF1BB8 lo),
      printed %06X. So `v=002ACC` IS the low word of `0x00032ACC` (=A97A+delta), NOT address
      0x002ACC. obj2 DOES set A97A (032ACC, 35x via pc=031478=009326) and AACE (032C20, 20x
      via pc=031490=00933E). My grep for "v=032ACC" missed the padded low-word form.
    - `res=` in [COOP2-POSE] is ctx+4 (coroutine resume), NOT ctx+48 (handler).
    - pc=0314C6/0314D4 (query/guard) write NO tapped address, so their absence in the log
      proves nothing. POSE res=0093DE (x28) / 0094A8 (x6) are only reachable PAST the query
      (0093D8 jsr 3A14 / 0093A2 jsr 3A14) => the query EXECUTED >=34 times.
  * VERIFIED findings (worker RE + main-thread capstone + faithful-replay taps):
    - obj2 runs the SAME airborne state machine as P1 (no divergence; no sites between
      00930A and 009382 except the s233 ones). Reaches 00936A + executes 009374 every
      descending frame.
    - Query 003A2E is OBJECT-GENERIC: querier box from $24/$26/$20/$22(a4) (a4-relative,
      capstone-verified), target box from a0; on hit 003A98 move.w $12(a0),$a(a4), d0=1.
      NOT P1-absolute. Chain head FF1A0E hardcoded but querier box is a4.
    - P1 STOMPS in this replay: f3511 pc=009396 writes CCCA (FF1A58), f3513 pc=00CCCA bounce
      velY F700 (FF1A46), pc=0049B0 resume CCE6; again f5355/5357.
    - obj2 NEVER writes CCCA => query D0=0 every frame => NO gate-2 target box overlaps
      obj2's box at any query frame. Worker proved query-hit => CCCA ALWAYS (the s233 guard
      stub normalizes every reachable resume <= CC72 on a hit frame), so no-CCCA <=> query=0.
    - Box shape obj2 == P1 (±9 X / ±0x18 Y; s233-ram.bin obj2 FF1B8E..94 = 008F/00A1/00D0/
      0100 for wx0098/wy00E8 == P1 0077/0089/00D0/0100). Tracks wx/wy via integration 002752.
      Enemy gate ctx+2C=2 confirmed (FF1AEA=2 @pc=0141B4).
    - Measured near-miss f5699 (replay-box.log): obj2 wx0391 box X[0388,039A] Y[0076,00A6]
      vs enemy FF1ABE wx03BD box X1=03C6 (X0~03A9) — obj2 lands ~39px SHORT, genuine
      no-overlap (the worker's earlier "0px miss vs enemy@0374" used the wrong enemy position
      from the walk-dump; corrected here). The wx0637 case is obj2 STANDING (not jumping).
    - Staged falling-obj2 test (.qwen/tmp/s234-stomp.input, ctx+4=0314BC airborne query sweep
      + ctx+48=032ACC + velY falling): obj2 ENTERS the airborne loop (sets A97A/AACE @f7183,
      reaches 009300 gravity) but the enemy walks/falls so overlap timing fails; obj2 lands
      idle (0325E4) @f7185. Confirms the loop is reachable; staging a moving target is hard.
  * VERDICT: the s233 guard stub + 009396->CCCA restore are CORRECT and ON the path (kept).
    There is NO airborne routing/compare/handler-family bug. The stomp fails because obj2's
    query finds no box overlap during the user's jumps. OPEN QUESTION: why obj2's jumps don't
    overlap gate-2 targets in play (positioning/physics vs P1, or user play) — needs a
    controlled STATIONARY-target stomp test (prove obj2 stomps when overlap holds) + a
    P1/obj2 jump-physics/positioning comparison. Do NOT force CCCA without a query hit
    (would bounce obj2 off thin air).
  * PITFALLS: OBJ-TL low-word %06X decoding (v=002ACC=032ACC); POSE res= is ctx+4 not ctx+48;
    absence of a PC in OBJ-TL proves nothing if it writes no tapped address; the recorder
    sidecar drops [coop]/[cheats]/[input] (use live settings.ini); faithful replay needs the
    SAVED exe (fingerprint hashes whole exe); integration moves objects regardless of resume
    (freezing resume doesn't stop movement).
  * Docs: FEEDBACK F-026 USER-VERIFIED s234; F-027/F-028 RETRACTED bypass claim + corrected
    verified findings; ROADMAP CURRENT s234 + NEXT after s234 (stationary-target test +
    physics comparison). NO code/battery/ANCHORS change (s233 fix kept; OFF hash unchanged).
  * => Next: controlled stationary-target stomp test (obj2 falling with guaranteed overlap
    onto a gate-2 breakable/pad => must show pc=0314E8 CCCA + bounce F700 + target hp->0) +
    P1/obj2 jump-physics comparison to pin the no-overlap cause => fix => battery Win+Linux =>
    f5 re-gate (stomp/breakable/enemy/jump-pad) + C3 checkpoint => F-017 closes => co-op ships
    (f7). Polish queued: F-021 cape colors, F-022 P2 look.
  * **SUPERSEDED by s235:** the s234 "query returns D0=0 / no gate-2 box overlap /
    positioning" conclusion was WRONG — a misread grep (`v=0000` also matched `v=000002`).
    The query DID hit gate-2 targets (obj2 ctx+$A slot writes pc=003A98). The real bugs were
    in the s233 guard stub (CCR) + the 009310 airborne re-assign; s235 fixed both. The
    "airborne bypass" retraction earlier in this entry stands (that was a log-decoding error).

## s235 — STOMP FIXED (F-027/F-028/C2): s233 guard CCR bug + 009310 airborne re-assign hazard (two stacked bugs)

  * Scope: the s233 stomp fix FAILED in play (user s234). Root-caused via a stub marker
    (normalized resume -> FF027E) + branch-NOP isolation on the faithful user replay
    (logs_s233_testing.zip, ALL 12114 execs matched on the saved s233 exe, obj2 FF1B6E).
    RETRACTED the s234 "query D0=0 / no overlap / positioning" claim (misread grep — the
    query DID hit gate-2 slots 2/4/6/$C, pc=003A98 a=FF1B78 at f2825/3725/5005/5701/8423).
  * BUG 1 (guard CCR): the s233 normalizing guard stub ($034500) restored D0 via
    `move.l (a7)+,d0` BETWEEN `cmpi.l #CC72,d0` and `bgt.s`; that intervening move disturbed
    the condition codes the branch reads (recomp lazy-CCR), so bgt was wrongly TAKEN (skip)
    even for normalized resumes < CC72. Marker pc=03451C a=FF027E showed AB3C/AB52/AA2A/AA40
    (all < CC72, should continue) yet obj2 skipped; NOP-ing the bgt made obj2 write CCCA at
    every hit (pc=0314E8 a=FF1BB8 v=00CCCA) => the branch was the bug, continue path correct.
  * BUG 2 (airborne re-assign): after the guard let CCCA through, 009310 cmpi.l #A97A,$48 ;
    bgt 934C (s218 CONT_SHIFT'd threshold $032ACC) mis-compared the ORIGINAL CCCA ($0000CCCA
    < $032ACC) => fell through to the A97A/AACE re-assign (009326/00933E), OVERWRITING CCCA
    before the dispatcher ran it (measured pc=031478/031490 rewrite 032ACC/032C20 over CCCA
    every frame). The s216 numeric-ctx+48-compare hazard: original restored handlers mix with
    cave-shifted thresholds.
  * FIX 1: stomp guard stub uses D1 scratch (NOT D0): no push/pop (D0 query result preserved
    for 009394 bclr D0,(a4)); CMPI.L #CC72,D1 IMMEDIATELY followed by BGT.S. tools/s233-
    coop2-stomp.asm rewritten (46 B, sg_cmp=$03451A sg_skip=$034528); s_coop2_stomp_guard[].
  * FIX 2: 009310 site CONT_OVERRIDE BRA.W {60,00,30,dc} -> normalizing stub $034540
    (tools/s235-coop2-airborne.asm, 46 B, ag_cmp=$03455A ag_skip=$034568; normalize cave
    resumes minus delta then cmpi #A97A,D1 immediately before bgt; tail-JMP $03146E=00931C
    re-assign / $03149E=00934C skip). s_coop2_airborne_guard[] + install write. Generator
    AIRBORNE_GUARD const + 0x009310 override. Site count 251 (CONT_SHIFT 43, CONT_OVERRIDE
    41, CONT_IDLE 10), regen 0 errors. Reverted the diagnostic INSN-watch addition.
  * MEASURED PROOF (converted user route .qwen/tmp/s235-route.input on the fixed exe):
    obj2 query hit -> pc=0314E8 CCCA -> pc=00CCCA bounce velY F700 -> pc=00CCE6 yield at
    f2825/2827/2829, f3725/3727/3729, f5005/5007/5009. No HALT/DUP. Dig still passes
    (RUN_DONE 8001 343d1d9575abe493 unchanged). A repo-reproducible staged stomp probe is
    blocked (a frozen gate-2 target above obj2 acts as a solid ceiling and blocks the jump,
    even type 5); the converted user route is the behavioral proof; stomp trigger feel = f5
    user play re-gate.
  * BATTERY (Win then Linux, background sequential): +3 static guards/platform (coop2-
    airborne-site-9310 BRA 30DC, coop2-airborne-guard-normalize, coop2-stomp-guard-d1-ccr).
    ANCHOR RETUNE (justified, not silent): coop2-walkaway-done-run digest b8805d336665d7f5
    -> ef0e9db1f0acf9fb (the 009310 airborne guard changed obj2's jump trajectory; the
    walkaway behavior checks spawned/teleport from=0098,00E8 to=0266,00A8 dx=486/obj2-nohurt/
    nohalt/nodup UNCHANGED + pass). Win **191 checks 187 PASS + ONLY the 4 pre-existing
    hybrid-drift FAILs** (Next Work 8); Linux **177/177 ALL PASS**. OFF f13000 hash
    85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C EXACT both. Logs
    native/captures-us/battery-win-s235b.log + /tmp/battery-linux-s235.log. Linux binary
    rebuilt BEFORE its battery.
  * PITFALLS: never put a flag-disturbing instruction between a cmpi and its conditional
    branch in a recomp stub (lazy-CCR mis-branch); INSN_TL (GENESIS_INSN_TL) is INTERPRETER-
    side only — it does NOT trace emitted/recomp PCs (player coroutine is emitted), use
    OBJ-TL RAM taps or a stub marker write; OBJ-TL `v=0000` grep also matches `v=000002`
    (anchor the full value); a frozen target above obj2 blocks the jump (ceiling).
  * Docs: FEEDBACK F-027/F-028/C2 root cause + fix (RETRACTED s234 no-overlap); ROADMAP
    CURRENT s235 + NEXT after s235 (f5 re-gate + C3); RAM_MAP s235; ANCHORS f6 (s235) +
    walkaway retune; SESSIONS s234 SUPERSEDED note. playable/ refreshed this session.
  * => Next: f5 USER PLAY RE-GATE for the s235 stomp fix (F-027 stomp-breakable, F-028
    stomp-enemies, C2 jump-pad — obj2 now query-hit -> CCCA -> bounce). Then F-017 C3
    checkpoint (runtime capture; logs_jump_on_checkpoint.zip 8565 exec) => F-017 closes =>
    co-op ships (f7). Polish queued: F-021 cape colors, F-022 P2 look.

## s236 — play receipt: F-027/F-028 stomp USER-VERIFIED; C2 jump-pad REOPENED (NOT the stomp mechanism) + C3 checkpoint still fail

  * Scope (receipt + investigation kickoff): user play-tested the s235 playable build in one
    session (logs_s235_testing.zip; from-boot, .sav 0 B, 11270 exec; BUILD f9ae44fc git
    2c3b3e3f70-dirty compiled Jan 2 2027 19:49:36 = the s235 playable exe, faithful-replay
    matchable). Receipt: "+ P2 Jump on breakables work / + P2 Jump on enemies work / - P2
    Jump on jumppad does not work / - P2 Jump on checkpoint (wooden toilet) does not work".
  * VERIFIED: F-027 stomp-breakable + F-028 stomp-enemy USER-VERIFIED — the s235 CCCA stomp
    fix (D1-scratch guard + 009310 airborne normalizing stub) is CORRECT for enemies/breakables.
    Those f5 play gates CLOSE.
  * SUPERSEDED (s233/s235 claim): "C2 jump-pad = same stomp mechanism (gate-2 CCCA)" is WRONG
    at play level. The jump-pad STILL FAILS while enemies/breakables work => the jump-pad
    launch is NOT the generic CCCA stomp/bounce (F700 small bounce + 36BA damage). It is a
    distinct handler/mechanism the obj2 copy does not carry. The s235 converted-route CCCA
    proof was on enemy/breakable targets, never an actual jump-pad — C2 was inferred, not
    proven. C2 REOPENED.
  * C3 checkpoint re-confirmed failing: the wooden outhouse you jump on to set a respawn
    point (DISTINCT from the F-024/F-025 level-exit flush toilet). Both C2 + C3 are "jump on
    object" interactions with unresolved handlers.
  * EVIDENCE PREP (main thread): converted the receipt replay to .qwen/tmp/s236-route.input
    (358 directives, 11270 execs) via tools/s233-replay-to-input.py; confirmed the playable
    exe == build/Release exe (555008 B, the f9ae44fc build) so faithful replay-diagnostic
    matches. Prior jump-pad scratch: .qwen/tmp/s233-jumppad.log / s233-jumppad-p1.log /
    s233-gate2.py (gate-2 census).
  * => Next: RE + runtime capture of the jump-pad launch handler + checkpoint activation
    handler (paid DeepSeek worker, background; privacy override applies — ROM-derived).
    Verify worker output via the harness (converted route + staged probe), fix guest-native
    (P1 untouched, OFF installs nothing), battery Win then Linux, OFF f13000 hash EXACT,
    docs + commit + push + playable refresh => F-017 C2/C3 close => co-op ships (f7).

