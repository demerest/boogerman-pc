# Harness & tooling guide — Boogerman native port

How to build, run, measure, and regression-test the native port. Read this
before writing a new test script. Companion docs: `ROADMAP.md` (plan),
`SESSIONS.md` (evidence history), `RAM_MAP.md` (guest addresses),
`FEEDBACK.md` (user reports), `../tests/ANCHORS.md` (regression constants).

**Rule of thumb:** prefer extending `tools/regression-win.ps1` /
`regression-linux.sh` over creating another `sNNN-*.ps1`. Session-specific
probes are fine, but anything that proves a parity guarantee belongs in the
canonical battery with an anchor in `tests/ANCHORS.md`.

## 1. Build targets

| Target | What | ROM needed at build time |
|---|---|---|
| `BoogermanEngine` | public-safe: clean-room interpreter + SDL launcher; loads the user's dump at runtime; region auto-detected | no |
| `BoogermanRecomp_us` / `_eu` | hybrid: statically recompiled game C + runtime; profiles in `profiles/{us,eu}/` | yes (opt-in `BOOGERMAN_BUILD_PROFILES`, auto-ON when both dumps sit at repo root) |

Engine default debug port 4402; hybrid 4400 (both override with `--port`).
The launcher ships **only** in the engine build.

### Windows (MSVC, VS2022 Build Tools)

CMake is the VS2022 BuildTools-bundled one, not on PATH — use its full path
or a Developer prompt.

```
cmake -S native -B native/build -G "Visual Studio 17 2022" -A x64 ^
  -DGENESIS_RECOMPILER_EXE=native\tools\recompiler\GenesisRecomp.exe
cmake --build native/build --config Release --parallel
```

Binaries land in `native/build/Release/` (+ SDL2.dll copied post-build).
**Verify the link actually happened** (exe timestamp / build tail) — filtered
build output can hide failures and leave a stale exe.

### Vendored framework (s159)

`native/segagenesisrecomp/` is ordinary tracked source: a trimmed snapshot of
the PUBLIC upstream bases (engine `9907e77f40`, m68k-recomp-core `6f705f2`,
z80-core `4dfc5fc`, rbengine `b29bdde`) with all Boogerman engine work
applied. **No submodule init, no carrier diffs, no patch step** — a fresh
clone builds directly. Edit the vendored code in place; never push to the
upstream repos. Attribution/licenses: root `LICENSE` + `NOTICE.md`, upstream
LICENSE files in the vendored tree. The pre-vendoring delta vs upstream is
in git history (retired `segagenesisrecomp.diff` /
`m68k-recomp-core-pea-rts.diff`, last regenerated s151/s158).

### Linux / Steam Deck (WSL2 Ubuntu)

```
cd native && ./build-linux.sh        # Ninja tree in build-linux/
```

Finds system SDL2 and builds the vendored in-tree framework (s159: no
submodule or patch steps). Headless runs need
`SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy`
(dummy video has no render driver of its own). The `/mnt/s` 9P mount is slow:
always use capture-mode (turbo) for parity runs, bounded OBJ-TL addr lists,
and keep logs on `/tmp` if throughput matters (s134).

### Regenerate the hybrid C (rarely needed)

`tools/recompiler/GenesisRecomp.exe` (prebuilt v0.1.3, SHA256 in
`tools/SHA256SUMS.txt`) — see `tools/README.md`. The engine build needs none
of this. `native/generated/` is gitignored derived code: never hand-edit,
never commit.

## 2. Runner run modes (read before scripting)

- **Capture mode** (`--capture-out DIR [--capture-from N --capture-to N
  --capture-every K]`): turbo (unthrottled), exits at `capture_to + 1`
  (or `--exit-at-frame`). PNGs are named by capture **index**, not frame
  (`--capture-every 13000 --capture-to 13000` ⇒ `frame_000001.png` = f13000).
  Capture mode forces turbo ⇒ high-refresh presentation is disabled; use
  paced runs for high-refresh proofs.
- **Paced mode** (no capture flags): real-time presentation. Bound it with
  `--max-frames N` or kill the process; an unbounded paced run eats the whole
  tool timeout. `--exit-at-frame` is INERT outside capture mode.
- **Launcher gate**: the GUI launcher runs only when there is **no positional
  ROM and no automation flag** (`--max-frames`, `--input-script`, `--port`,
  turbo, `--no-launcher`, ...). `--capture-to` sets `max_frames`, so capture
  runs SKIP the launcher and `GENESIS_LAUNCHER_TEST_ROM` is never consumed —
  a capture run without a ROM argument dies with `Usage:`. Headless launcher
  tests must be paced (events + bounded kill), or pass the ROM explicitly to
  test the runner alone.
- **settings.ini** next to the exe persists launcher settings. A UI test that
  leaves `widescreen = 1` (or cheats) behind silently arms later "OFF" parity
  runs — delete it between battery sections.
- `--load-state FILE` / `GENESIS_BOOT_STATE=FILE` boot straight from a save
  slot (normal-boot fallback if the file is missing/invalid). The launcher
  SAVES screen hands off via in-process putenv.

## 3. Canonical regression battery

```
powershell -NoProfile -ExecutionPolicy Bypass -File native\tools\regression-win.ps1
bash native/tools/regression-linux.sh        # in WSL
```

Both derive paths from the script location, print `CHECK <name> : PASS/FAIL`
per invariant, and exit 1 on any failure. Constants live in
`native/tests/ANCHORS.md` (keep the two in sync). Coverage:

- f100 boot census, engine OFF + WS-on, hybrid US OFF + WS-on (bat env)
- full 13001-frame US route (`tools/replay-best.input`): 8 markers +
  `RUN_DONE frames=13001`, OFF and WS-on
- **f13000 framebuffer SHA-256 == baseline** with everything OFF (the
  "options off ⇒ untouched guest" guarantee; hash is the durable baseline,
  not old local capture dirs)
- cheats: OFF ⇒ zero pin writes; ON ⇒ pins + route survives
- WS: 400px canvas receipt + BG self-check 0/320 both planes
- EU f2024 commit `pc=005158` (engine WS-on; hybrid OFF + WS-on)
- saves: TCP save at gameplay, launcher SAVES UI persist, load+play handoff,
  delete (Windows; Linux covers the runner-side boot-state load)
- HD redraw GL verify `mismatches=0` (Windows only; Linux headless = fallback)
- F-001 evidence capture (WS end-of-map, echo-only while the issue is open)

**Play-pattern acceptance checks for render-feel fixes (s178 rule):** a fix
the user judges by how it LOOKS must add paired checks that reproduce the
user's acceptance wording under PLAY-pattern input (continuous P1 activity +
discrete P2 actions) — e.g. P2 action => companion pose changes AND P1
action => companion replay unchanged. One-shot proxies (a single INDEP
event), still PNGs and ring-mechanics markers do NOT qualify: s177 passed
all of them while play showed the companion as a same-moment live mirror of
P1 (the s132 markers-vs-play pattern again).

When a session changes behavior legitimately: update ANCHORS.md (old → new +
session ref) AND the battery constants, with the proof in the session entry.
Never retune a check just to make a run green.

### Running the battery: background + notification, NOT sleep-polling (standing workflow, s162)

The batteries are long (Win ~15-25 min: several 13000-frame routes; Linux
similar on the 9P mount) but their OUTPUT is small. The token cost of a
battery session is the WAITING, not the harness. User standing preference
(s162): minimize token overhead on long checks; wall-clock runtime is fine.

Every session that runs the battery:
1. Finish the code + the result-independent docs first (ROADMAP / ANCHORS /
   PLAY / RAM_MAP). The SESSIONS entry needs the real results, so write it last.
2. Launch each battery as a BACKGROUND shell (`is_background: true`) teed to a
   log file — Win: `... regression-win.ps1 > native\captures-us\battery-win-sNNN.log 2>&1`;
   Linux: `wsl bash -lc "... regression-linux.sh > /tmp/battery-linux-sNNN.log 2>&1"`.
   Run Win and Linux SEQUENTIALLY (both use TCP 4400; §10).
3. END THE TURN. Do NOT `Start-Sleep` + re-grep in a loop. The background-task
   completion notification wakes the session with the output tail — that is
   the built-in, free, off-context way to absorb the wait.
4. On wake, grep the log for `CHECK|TOTAL|ALL PASS|FAILED` + the hash (don't
   read the whole log), verify the anchors, THEN write the SESSIONS entry from
   the real results, refresh playable, commit, push.

Judge results correctly: the Win battery exits 1 on the 4 PRE-EXISTING hybrid
codegen-drift FAILs (Next Work 8: US census 1193038/61808, EU pc=000079). That
is the known baseline, NOT a regression — confirm the engine/launcher checks
and the f13000 hash are green and the only FAILs are those 4. Never retune an
anchor to make a run green.

Why not delegate the battery to a cheaper subagent: possible but marginal
here. (a) Privacy override — battery logs are ROM-derived (guest PCs/RAM/
hashes), so the free CoArena tier is blocked; only a PAID subagent qualifies
(root QWEN.md). (b) The verdict needs project judgment (telling the
pre-existing drift above from a real regression; never retune anchors).
(c) Integrity — keep the actual CHECK lines + hash in the main transcript, not
a trusted summary. Background + notification already absorbs the wait
off-context for free, so a subagent adds cost/risk for little gain. A short
bounded probe (seconds) may run foreground; it is the multi-minute battery
wait that must be backgrounded.

Pitfall: PS 5.1 `Start-Sleep` polling and complex inline `-Command` strings
with pipes / backslash-escaped quotes break under cmd.exe (§10) — another
reason to prefer background + notification and read log files directly.

## 4. Input scripts (`--input-script FILE`)

Parser: `segagenesisrecomp/runner/input_script.c` (format spec in its header).
`#` comments, case-insensitive ops, RAM addresses/values are HEX, counts are
base-0 (`0x` allowed). Two forms:

**Frame-indexed pad lines** (what `GENESIS_INPUT_RECORD` produces):
`<frame> [P<n>:]BUTTONS` — BUTTONS is `-` (none) or `UP/DOWN/LEFT/RIGHT/B/C/A/START`
joined by `+`. The listed set REPLACES that player's held mask at that frame.

**Ops:**

| Op | Meaning |
|---|---|
| `WAIT n` | block n guest frames |
| `HOLD btn` / `RELEASE [btn]` / `PRESS btn n` | held mask survives ticks; RELEASE without arg = all |
| `PLAYER n` | select player for subsequent pad ops |
| `WAIT_RAM8/16 addr val` | block until equal (equality can MISS skipped values) |
| `WAIT_RAM16_GE addr val` | block until >= (use for monotonic counters, s134) |
| `ASSERT_RAM8/16 addr val` | fail-fast (crash dump + exit) |
| `WRITE_RAM8/16/32 addr val`, `WRITE_CPU_A7 val` | measurement pokes (not for parity routes) |
| `DUMP_RAM path`, `DUMP_VRAM path`, `DUMP_VDP path` | snapshots; consume NO guest frames (s126) |
| `SCREENSHOT [path]`, `SAVE_STATE path`, `LOAD_STATE path` | |
| `RESTART_GAME pc`, `EXIT [code]` | |

Routes: `tools/replay-best.input` = the proven alive route (auto-played by
`BoogermanReplay-US.bat`); `replay-w0.input` = W=0 backup (pair with
`GENESIS_VDP_WAIT_CYCLES=0 GENESIS_LOCKSTEP=1`). Any live keyboard/pad press
>~0.3 s cancels auto-play (human takeover, s94). Cmd-server/screenshot probes
DO drift guest frames (s82) — script ops don't.

## 5. Env knob reference

All traces are env-gated and inert by default. Set in the process env (bats
do this); the engine also reads `settings.ini` for user-facing options.

### Scheduler / boot (hybrid bat env; engine has mature internal defaults)

| Knob | Effect |
|---|---|
| `GENESIS_LOCKSTEP=boot\|1` | boot-only lockstep (US bat) / full lockstep (EU bat) (s110) |
| `GENESIS_Z80_FULL_SYNC=1` | concurrent 68K/Z80 sync — load-bearing for gameplay handshake (s106) |
| `GENESIS_Z80_NO_BUS_HALT=1` | let polling Z80 run during brief bus arbitration |
| `GENESIS_WATCHDOG_INSN/BUS` | headroom for the long boot sound-init handler |
| `GENESIS_BOOT_ASSIST=1` | RETIRED stimuli (s123) — opt-in bisect only |
| `GENESIS_INTERP_EXACT_COSTS` | default ON (s114); override for bisect |
| `GENESIS_FORCE_INTERP=1` | full tier-3 interpreter (same runtime) — codegen-vs-runtime bisect |
| `GENESIS_Z80_OVERCLOCK`, `GENESIS_Z80_BUS_QUANTUM`, `GENESIS_Z80_ARB*`, `GENESIS_BUS_ACK_CYCLES/INSTANT`, `GENESIS_VDP_WAIT_CYCLES/FULLRUN/ACTIVE/TRACE`, `GENESIS_LOCKSTEP_CHUNK`, `GENESIS_RASTER_DMA_DEBT`, `GENESIS_DMA_DEBT_TRACE`, `GENESIS_VINT_YIELD` | measured experiment knobs (s106–s112); defaults preserve the proven fixed point — do not flip casually |
| `GENESIS_EU_ATTRACT_ASSIST`, `GENESIS_DEMO_TIER`, `GENESIS_SOUND_SEED_LEGACY` | retired/inert backups, kept for bisect |

### Measurement traces

| Knob | Output |
|---|---|
| `GENESIS_CYCLE_STATS=1` | `[CYC-STATS] frame=N insns=... chunk_yields=... v0288=... v0286=...` at exit |
| `GENESIS_OBJ_TL=1` + `GENESIS_OBJ_TL_ADDRS=244,284,1506` (hex list) | `[OBJ-TL] f=... pc=... a=... v=... s=...` RAM-write taps; `OBJ_TL_MAX`/`OBJ_TL_HI` bounds. **Backend-agnostic truth** |
| `GENESIS_RUN_DONE=1` | `RUN_DONE frames=N state=<digest>` at script end |
| `GENESIS_INSN_TL`, `GENESIS_CALL_TL`, `GENESIS_PC_TL(_MAX)` | instruction/call watches — **blind inside the tier-3 interp capsule** (s134); absence ≠ non-execution |
| `GENESIS_STATE_TL`, `GENESIS_PAD_TL`, `GENESIS_JOY_TL`, `GENESIS_BOOT_TIMELINE`, `GENESIS_SCHED_TL`, `GENESIS_MBOX_TRACE` | phase/pad/scheduler timelines |
| `GENESIS_Z80_INSN_TRACE`, `GENESIS_Z80_SYNC_TRACE` | Z80 side |
| `GENESIS_DBG_PC`, `GENESIS_DBG_YIELD` | per-PC values / yield sites (s135) |
| `GENESIS_AUDIO_FRAME_TRACE`, `GENESIS_FM_KEYON_TRACE` | audio chip side (s124/s125) |

### Video / launcher / recording

| Knob | Effect |
|---|---|
| `GENESIS_WIDESCREEN=1` | arm WS headless (settings.ini `[widescreen]` also arms it) |
| `GENESIS_WS_BGSYN=0` | escape hatch: disable BG margin synthesis |
| `GENESIS_BV_DEBUG=1\|3\|4` | BG self-check (1) / margin probes (3/4) |
| `GENESIS_HD_VERIFY_AT=<frame>`, `GENESIS_HD_CAPTURE=<png>` | HD redraw pixel verify (needs real OpenGL) |
| `GENESIS_LAUNCHER_TEST_ROM=<path>` | headless ROM selection (launcher runs only without automation flags!) |
| `GENESIS_LAUNCHER_EVENTS=down,a,b,...` | scripted UI events |
| `GENESIS_LAUNCHER_SHOT=<dir>` | per-screen PNG shots |
| `GENESIS_LAUNCHER_START_DIR` | ROM browse start dir |
| `GENESIS_NO_LAUNCHER=1` / `--no-launcher` | skip the launcher |
| `GENESIS_BOOT_STATE=<slot>` | boot from a save slot |
| `GENESIS_INPUT_RECORD=<path>` | frame-stamped pad log; the log IS a replayable .input |
| `GENESIS_STDERR_LOG=<path>` | tee stderr to a file (detached windows) |
| `GENESIS_REPLAY_RECORD=0` | disable feedback-replay recording for one launch |

## 6. Debug / cmd server (TCP)

**The server starts ONLY if `debug.ini` exists next to the exe** (s149:
`--port N` merely selects the port — it does not enable the server; the
Linux battery's first run failed TCP saves because build-linux/ had no
debug.ini). Minimal file: `port=4400`. Hybrid default port 4400, engine
4402. JSON-line protocol; **one client at a time — keep a persistent
connection** (open/close polling starves it, s148). Useful commands:

- `read_memory` — `addr` must be a hex STRING (`"FF0244"`), `size` in bytes;
  response bytes in the `hex` field (not `data`).
- `save_state` / `load_state` — `path` relative to the exe dir.
- `set_input` — keys as hex mask; `"off"` releases the TCP input source.
- `vdp_events`, `audio_delivery_dump`, `snd_dump`, `rdb_*` (oracle-side).

`crash_trail` (block-address ring) + `rdb_dump` bus ring are the native
execution truth; PC snapshots read 0 in native builds. A uniform trail (one
block, e.g. 000786) is usually the NORMAL per-frame V-int wait, not a deadlock.

## 7. Web oracle comparison

The web port (`../web/`) is the measurement oracle, not a play alternative.
Rules learned the hard way:

- **Phase-match, not frame-match** (s113/s122): align on guest state
  (`?stop=<hex 0288>` on `web/test/ram-dump.html` / `ram-shot.html`), never on
  absolute frame numbers across boot/title.
- `0288` is NOT a valid cross-title phase axis: native title-idle rolls it
  back via the V-int register-save window (s134).
- Web `ram()` buffer is little-endian per word: guest byte g lives at `g^1`.
- Measurement-only write hook: `?wr=addrHex:valHex@frame`.
- Native↔web pixel diffs: `tools/s134-viddiff.ps1` pattern (40x28 luminance
  blocks); camera-phase offsets are accepted residuals (s122 user decision).

## 8. Persistent tool catalog (`native/tools/`)

Canonical: `regression-win.ps1`, `regression-linux.sh`.
User playable folder: `../make-playable.ps1` stages the engine build into
`<repo>/playable/boogerman-engine-{win64,linux64}/` (gitignored, public-safe,
no ROM). Standing rule (s154): refresh it after any session that changes code.
Probes (TCP-based, read the debug-truth notes above): `probe-trail`,
`probe-func-histogram`, `probe-joy`, `probe-objchain`, `probe-objtable`,
`probe-start`, `probe-interp-state`, `probe-us-z80`.
Diffs: `diff-ram`, `diff-writes`, `diff-writes-byaddr`, `diff-coverage`.
ROM/web: `dump-rom`, `web-ram-probe`, `web-obj-probe`, `run-us-trace`,
`run-us-misses`.
`sNNN-*` files are session history (kept for reproducibility of the evidence
in SESSIONS.md); don't copy them forward — extend the canonical battery.

## 9. User feedback replays (see FEEDBACK.md)

Every shipped build records play sessions to `logs/<game>-feedback.replay`
(+ `.sav`, `.config.ini`, `.mods.txt` sidecars), last 3 sessions retained.
Framework reproducer: `segagenesisrecomp/tools/replay_diagnostic.py` — needs
Python (NOT installed on the Windows host; WSL has python3). Until then the
local reproduction path is the `.input` recorder (`GENESIS_INPUT_RECORD`,
`BoogermanTrace-US.bat`) + save slots.

## 10. Pitfalls checklist

**PowerShell 5.1 (the only PowerShell on this machine):**
- `Set-Content` default encoding corrupts UTF-8 — use `-Encoding ASCII` for
  ini/bat content, explicit UTF8 for docs; prefer .NET file APIs for verbatim
  text surgery.
- `$ErrorActionPreference='Stop'` aborts on native stderr — use `Continue`
  in batteries.
- `[byte] -shl 8` wraps (left operand type wins) — cast `[int]` first.
- `Test-Path` treats `[!]` in ROM names as a wildcard class — `-LiteralPath`.
- Bare `[bool]$x` as a function argument binds as a STRING — parenthesize:
  `Check 'name' ([bool]$x)`.
- `Compress-Archive` writes backslash zip entries (breaks Linux/itch
  extraction) — use `tar -a -c -f` (bsdtar).
- `Enum` is a reserved keyword — `function Enum` is a parse error (s159).
- `Remove-Item -Force` on a directory with children PROMPTS (hangs headless
  runs) — add `-Recurse`. Moving a hidden dir (e.g. an in-worktree `.git`)
  fails while an editor git-watcher holds it, even with `-Force`; cmd `move`
  can't move hidden dirs at all. `robocopy /E /MOVE` works bottom-up (s159).
- **Win f13000 hash on REAL video/audio is raster-phase sensitive to host
  state** (s159): guest-identical runs (OBJ-TL/census/state digest exact)
  can differ by ~780 dither-band pixels (alternate phase `EC84E552…`) when
  machine load / device state differs — capture is synchronous per-scanline
  (`gvdp_capture_presented_scanline`), so mid-frame palette phase follows
  host scheduling. For ad-hoc parity hashes use the deterministic headless
  path `SDL_VIDEODRIVER=dummy SDL_RENDER_DRIVER=software SDL_AUDIODRIVER=dummy`
  (matches the anchor on Win AND Linux). The canonical battery stays the
  reference (its route OFF runs before debug.ini exists, machine idle);
  never retune the anchor to an alternate phase (Next Work 9).

**Runner/measurement:**
- Capture mode exits at `capture_to+1`; `--exit-at-frame` inert outside it;
  capture forces turbo (high-refresh off); unbounded paced runs hang tools.
- Capture flags skip the launcher (automation gate) — see §2.
- settings.ini leaks between runs — delete between battery sections.
- Full-range OBJ-TL exhausts the 600k line cap in boot — bound ADDRS.
- INSN_TL/CALL_TL blind in the interp capsule; OBJ-TL is truth (s134).
- Sparse taps during cutscenes ≠ stall (s135 intro runs thousands of frames).
- `WAIT_RAM16` equality misses skipped values — `_GE` for counters.
- `read_memory`: hex-string addr, `hex` response field, single TCP client.
- TCP `save_state` "at gameplay" needs the run to REACH gameplay: mode 0010
  starts ~f6033 (after the intro cutscene). Capture runs truncated at
  4000/6000 frames exit first and the save silently never lands (s148
  batteries had this bug; s149 fixed to 10000). Assert slot existence
  before testing load/delete, or the delete check passes vacuously.
- TCP server needs `debug.ini` next to the exe — `--port` alone does NOT
  enable it (§6). A fresh build tree has none; batteries must create it.
- Run the Win and Linux batteries SEQUENTIALLY, not concurrently: both use TCP
  port 4400 for the saves checks, and WSL2 localhost forwarding can route the
  WSL client to the Windows listener (s156: Linux tcp-save/boot-state FAILed
  only while the Win battery ran; passed alone).
- Verify builds linked (stale exe risk); CMake lives in VS2022 BuildTools.
- No Python/Node on the Windows host; headless Chrome/Edge is the JS runtime.

## 11. Continuation card (compaction resilience, s176)

Context compaction happens between turns and is invisible mid-session; the
resume tax comes from lost OPERATIONAL detail (env sets, exact commands,
which PNG proves what), not from missing docs — SESSIONS/ROADMAP/HARNESS
survive fine. Keep a scratch card so a resumed session re-reads instead of
re-derives (s175 review, user-approved):
- **Path:** `.qwen/tmp/sNNN-continuation.md` at the repo root — gitignored
  scratch, NEVER committed. SESSIONS.md remains the durable committed log;
  the card never replaces it.
- **Touch at state-changing moments:** hypothesis flips, fix landed (build +
  repro/verify), battery launched or finished, commit, session end. Append or
  rewrite one block; a few lines is the whole point.
- **Contents:** current hypothesis + evidence pointers (log lines / trace
  tags); exact commands with the FULL env set (headless runs:
  SDL_VIDEODRIVER=dummy, SDL_RENDER_DRIVER=software, SDL_AUDIODRIVER=dummy,
  plus trace/knob env); artifact paths (logs, capture dirs) and, for
  pixel-judged fixes, the acceptance PNG frame indices (which index proves
  what); open questions; next step.
- **On resume (compaction or new session):** read the card FIRST, then
  re-verify anything load-bearing against disk — the card is scratch and can
  be stale or absent; its pointers are leads, not truth.