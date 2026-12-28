# Boogerman PC — agent instructions

Native (static recompilation) + web (oracle) ports of the user's own Boogerman
Mega Drive dumps. The user plays the builds, reports issues, and requests
features; they do not review low-level code. **Correctness must be proven by
the harness, not by inspection.**

## Document map (read in this order on continuation)

1. `native/docs/ROADMAP.md` — milestones + **Next Work** (the ordered plan).
2. `native/docs/FEEDBACK.md` — open user reports (fix these before new features
   unless the roadmap says otherwise).
3. `native/docs/HARNESS.md` — build/run/measure rules + pitfalls. READ BEFORE
   writing any test script.
4. `native/tests/ANCHORS.md` — regression constants (never retune silently).
5. `native/docs/SESSIONS.md` — numbered evidence log (grep, don't read whole).
6. `native/docs/RAM_MAP.md` — guest addresses; current-truth table at top.

## Hard rules (safety/legal — no exceptions)

- **Never commit or publish ROMs** (`*.gen`), generated game C
  (`native/generated/`), captures, save states, or feedback replays — all
  copyrighted/derived. `.gitignore` covers them; never `git add -A` blindly.
- **Public repo `demerest/boogerman-pc`**: engine-only code + docs.
  ROM-derived hybrid binaries go ONLY to the private releases repo
  (`demerest/boogerman-pc-releases`) as release assets, never as commits.
- **Vendored framework (s159):** `native/segagenesisrecomp/` is a trimmed
  in-tree snapshot of mstan/segagenesisrecomp @ `9907e77f40` + m68k-recomp-core
  @ `6f705f2` (z80-core `4dfc5fc`, rbengine `b29bdde`) with all Boogerman
  engine work applied — ordinary tracked files, NO submodule, NO carrier
  diffs, NO patch step. Edit it directly; commit with the project. **Never
  push to upstream repos.** Upstream LICENSE files travel with the code
  (PolyForm Noncommercial 1.0.0; root `LICENSE` + `NOTICE.md` carry the
  attribution). Pre-vendoring delta vs upstream: retired carrier diffs in
  git history (before s159).
- Public-safe guarantee: with all enhancement options OFF, output must stay
  **byte-identical** to the baseline (f13000 hash in ANCHORS.md). Every change
  runs the regression battery before it is reported done.
- Never commit credentials/tokens; prove exclusion, don't assume it.

## Session protocol

1. Start: read ROADMAP Next Work + FEEDBACK open items. Confirm the working
   tree builds (`HARNESS.md` §1) before measuring.
2. New user report → add a FEEDBACK.md entry (next free F-ID) BEFORE coding.
3. Work in numbered sessions (next = highest in SESSIONS.md + 1). Append the
   session entry to SESSIONS.md **in numeric order** with: what changed,
   measured evidence (anchors/markers/hashes, Win AND Linux when engine code
   changed), pitfalls found, tooling added, and `=> Next:`. Retract earlier
   claims explicitly when disproven (RETRACTED/SUPERSEDED markers) — never
   silently edit history.
4. Update ROADMAP: Milestones state line, Next Work (closed items become
   one-line history), and FEEDBACK statuses. Commit docs WITH the code change.
5. Commit message style: `sNNN: <summary> — <evidence>`. Push
   `demerest/boogerman-pc` after each completed step (user standing rule).
6. Report honestly: a check that didn't run is "not run", not "pass".
7. **Clean playable build (user standing rule, s154):** after any session that
   changes code, refresh the user's playable folder by running
   `native\make-playable.ps1` (Win; stages `playable/boogerman-engine-win64/`
   and, if the WSL build exists, `boogerman-engine-linux64/`). Engine-only,
   public-safe, NO ROM; `playable/` is gitignored. Tell the user the folder is
   refreshed. Skip only if nothing changed.

## Deep RE delegation (DeepSeek worker, user-authorized s211)

- Token-heavy m68k RE (full-routine sweeps, VRAM/allocator census, root-cause
  hunts) goes to the paid DeepSeek worker (`re-worker-paid`, Agent tool) in the
  BACKGROUND; keep builds/git/docs/integration in the main thread. Trivial
  lookups stay direct (grep/read). Proven s209/s210: two multi-session walls
  (BG grid, transition HALT) became single-session fixes off-main-context.
  Task-based trigger; does not depend on model identity.
- Privacy override ALWAYS applies here: ROM-derived RE => PAID worker, never the
  free/CoArena tier (it logs prompts). `re-worker-paid` is same-provider
  (QwenCloud) so the Agent tool works; the free cross-provider route 404s via
  Agent (create_sub_session honors it) but is skipped here anyway.
- Brief like a colleague: goal + ruled-out list WITH evidence + exact
  addresses/ctx offsets + the actual question; demand PCs + mechanism + minimal
  guest-native fix + a numeric verification checklist; research-only, no commits,
  revert any temp instrumentation.
- Treat output as evidence, not truth: verify via the harness (implement +
  battery + user play gate) before integrating. Expect one steering follow-up if
  the first fix trades away a requirement (s210: share-P1-bank vs independence).
- FALLBACK: if the worker is unavailable (dispatch error, quota, timeout) or
  returns an incomplete report, do bounded main-thread RE instead (WSL capstone
  via `native/tools/s165-m68k.py`) or stop and report the blocker; no retry
  loops. Never let delegation block a session.

## Build & test quick reference

```
:: Windows (VS2022 BuildTools cmake; see HARNESS.md for the full path note)
cmake -S native -B native/build -G "Visual Studio 17 2022" -A x64
cmake --build native/build --config Release --parallel
powershell -NoProfile -ExecutionPolicy Bypass -File native\tools\regression-win.ps1

:: Linux/WSL
cd native && ./build-linux.sh
bash native/tools/regression-linux.sh
```

Run the regression battery as a BACKGROUND shell and END THE TURN
(notification-driven), never sleep-poll — it is long but its output is small,
and polling burns tokens. Win then Linux, sequentially. Standing workflow +
the cheaper-subagent trade-off: HARNESS.md §3 "Running the battery" (s162).

Play entry points: `native/BoogermanRecomp-US.bat` (hybrid),
`BoogermanReplay-US.bat` (proven route auto-play), `BoogermanTrace-US.bat`
(input recording + RAM taps). Engine build: `build/Release/BoogermanEngine.exe`
(launcher; public-safe). Packaging: `package-public.ps1` /
`package-public-linux.sh` (publishable), `package-release*.ps1/.sh` (private).
User playable folder: `make-playable.ps1` → `playable/` (refresh after each
session that changes code; engine-only, no ROM).

## Machine facts

- Windows, cmd.exe host shell, **PowerShell 5.1 only** (no pwsh) — see
  HARNESS.md §10 for its encoding/quoting/operator traps.
- **No Python/Node on the Windows host** (Store stubs only). WSL2 Ubuntu has
  gcc + python3. Headless Chrome/Edge is the JS runtime for web-oracle work.
- CMake ships with VS2022 BuildTools (not on PATH).
- ROMs sit at repo root: `Boogerman (U) [!].gen`, `Boogerman (E) [!].gen`
  (local-only; the `[!]` needs `-LiteralPath` in PowerShell).
- `.qwen/tmp/` is session scratch (gitignored): clones, release assets,
  captures. Never commit anything from it; clean up large intermediates.

## Style

- Follow existing conventions: ASCII-only PS scripts, env-gated inert-default
  engine knobs, comments only for non-obvious WHY (session refs like `s148:`
  are the house style in engine code).
- Prefer extending the canonical battery over new `sNNN-*` scripts.
- The user's play reports are ground truth for gameplay feel; headless
  markers alone don't prove playability (s132: markers matched while EU
  rendered black).