#!/usr/bin/env node
/* s188 f2: generate the cave-copy rewrite site table for object 2.
 *
 * Parses the s70 disasm of the player-coroutine cut [0080AE, 00B300)
 * (captures-us/s187d1-disasm.txt + s188d1-disasm.txt, gitignored) and emits
 * native/engine/boogerman_coop2_sites.h — the site table the engine applies
 * after memcpy'ing the cut to the cave (RAM_MAP s188 design).
 *
 * Rewrite classes:
 *   CLS_PAD         FF0502->FF0504, FF050C->FF050E (P2 swap). s189: the
 *     FF050E->FF050C combo-quirk swap is REMOVED — the guest's P1 combo
 *     test reads FF050E (P2's change mask, quirk); obj2 keeping FF050E
 *     reads its OWN edge (mirrors the guest quirk) instead of P1's
 *     (the symmetric swap leaked P1 presses into obj2's combo state).
 *   CLS_FLAG        per-object flag words -> obj-2 words (RAM_MAP s188 map)
 *   CLS_CONT_SHIFT  MOVE.L/CMPI.L #T,(72,A4) with T < CUT  -> T+DELTA
 *   CLS_CONT_IDLE   continuation #T with T >= CUT (or T==A234? no: cont) -> IDLE+DELTA
 *   CLS_BRANCH_IDLE Bcc/BRA target >= CUT (or == A234 game-over neuter) -> IDLE
 *   CLS_JMP_SHIFT   JMP (T).L with T < CUT -> T+DELTA
 *   CLS_JMP_IDLE    JMP (T).L with T >= CUT -> IDLE+DELTA
 * keep-shared: everything else (pads/flags not listed, ammo FF023C/3E/3F,
 * camera FF027A/7C, game-state words, callees < 0080AE, in-cut branches).
 * CMPI.L against escape continuation constants = DEAD COMPARE -> keep as-is.
 *
 * Usage: node s188-gen-sites.mjs [--check]
 *   (no args: write the header + print the summary; --check: verify only)
 */
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
const CAP = join(ROOT, 'native', 'captures-us');
const OUT = join(ROOT, 'native', 'engine', 'boogerman_coop2_sites.h');

/* ---- design constants (RAM_MAP s188) ---- */
const CUT_START = 0x80ae;
const CUT_END = 0xb38e;          // exclusive; s212 F-015: extended +B300-B38E action tail
const COPY_ORG = 0x030200;
const DELTA = COPY_ORG - CUT_START;          // 0x28152
const IDLE = 0xa492;            // idle hub (head default continuation)
const IDLE_COPY = IDLE + DELTA; // 0x0325e4
const GAMEOVER = 0xa234;        // shared-lives tail -> neuter (idle redirect)
const COPY_SIZE = CUT_END - CUT_START;       // 13024 (s212; was 12882)
// s214 F-018: cave trampoline replicating $80A8 (jsr $3a14 yield + fall into the
// coroutine head) for obj2. A 16-bit branch from the copy ($030200+) cannot reach
// a below-cut target ($00xxxx) — the ~$28000 distance exceeds the +/-32KB range
// and wraps to garbage (the rope-exit bne $80A8 HALTed at $0380A8). Both below-cut
// branches target $80A8; redirect them here (within 16-bit range of the copy).
const ROPE_TRAMP = 0x034260;
const ROPE_EXIT_TARGET = 0x80a8;

const PADS = { 0x0502: 0x0504, 0x050c: 0x050e };  // s189: no 050e swap (combo quirk keeps FF050E)
// s220 F-017 SHARED ABILITIES (user s219): FF0241 (pepper/flaming projectile-type
// + fart-fly gate) and FF0240 (item-2 alternate poses) are UN-privatized — obj2
// reads the SAME shared flag P1 uses, so any player's pickup powers both. Removed
// 0x0241:0x0243 and 0x0240:0x0275 (15 FLAG rows drop; site count 261->246). The
// s218 release stubs S3/S4/S5 now compare FF0241 (shared) instead of FF0243.
const FLAGS = {
  0x0266: 0x0270, 0x0248: 0x0271, 0x024a: 0x0272, 0x026c: 0x0273,
  0x026e: 0x0274, 0x0268: 0x024d,
};
const CLS = {
  PAD: 1, FLAG: 2, CONT_SHIFT: 3, CONT_IDLE: 4,
  BRANCH_IDLE: 5, JMP_SHIFT: 6, JMP_IDLE: 7, BRANCH_SHIFT: 8,
  CONT_OVERRIDE: 9,
};
const CLS_NAME = {
  1: 'PAD', 2: 'FLAG', 3: 'CONT_SHIFT', 4: 'CONT_IDLE',
  5: 'BRANCH_IDLE', 6: 'JMP_SHIFT', 7: 'JMP_IDLE', 8: 'BRANCH_SHIFT',
  9: 'CONT_OVERRIDE',
};

/* s212 F-015: semantic continuation overrides. The action pose/completion
 * handlers escape even the extended cut, so the auto idle-redirect would make
 * crouch/burp/throw no-op or stall. Point them at in-cut chains or the crouch
 * cave stubs C0 (0x034220) / C1 (0x034250) written by boogerman_coop2_install.
 * Verified mechanism (SESSIONS s212): action states wait on ctx+0x56=-1 (or
 * ctx+0x4c=-1) written by the completion handler 00B37E (now in-cut); the
 * idle hub never writes it. C0 replicates B9EE/BA04 (frames 0x32/0x33 -> A96A
 * hold); C1 replicates BA12 stand-up (frame 0x32 -> B37E completion). The
 * 0x008778 release-compare must test against C1 so the DOWN-released branch is
 * reachable (the idle-redirected handler 0x0325E4 > 0xBA12 always took bge). */
const C0 = 0x034220, C1 = 0x034250;
/* s218 F-016: idle-sway trampoline (jmp the original idle fidget C6B4, which is
 * object-generic). The idle script's tail branch 00A558 bra.w C6B4 is a 16-bit
 * branch that cannot reach C6B4 from the copy (s214 hazard class), so redirect
 * it to the cave trampoline. disp is computed from the COPY pc (regen-safe). */
const IDLE_TRAMP = 0x034270;
const IDLE_BRANCH_SRC = 0x00a558;
const IDLE_DISP = (IDLE_TRAMP - (IDLE_BRANCH_SRC + DELTA + 2)) & 0xffff;
/* s221 F-017B shared health: obj2 in-cut hurt/death entries -> cave stubs that
 * drain the shared P1 pool (FF1A3E) + set P1's flinch flag, then resume obj2.
 * HEALTH_HAZ (0x034480) = hazard self-dmg / hurt-enter; HEALTH_FATAL (0x0344C0)
 * = instant / fall death. BRA.W disp is computed from the COPY pc (like IDLE_DISP).
 * 00A024/00A0EA required (reachable in-cut); 00A03A/00A156 guards (hurt-enter has
 * direct BRA paths; fall-death entries). P1 keeps the ROM originals (site table
 * only touches the copy). */
const HEALTH_HAZ = 0x034480, HEALTH_FATAL = 0x0344c0;
/* s233 C2/F-027/F-028: normalizing stomp/bounce/pad guard stub (free cave gap after
 * the s221 health block which ends 0x0344D6). The 009382 site BRA.Ws here; the stub
 * compares ctx+48 against CC72 in a unified address space (cave-copy resumes minus
 * delta) and tail-JMPs to the copy continue/skip. Written by boogerman_coop2_install
 * (tools/s233-coop2-stomp.asm, capstone-verified). */
const STOMP_GUARD = 0x034500;
/* s235: normalizing airborne handler-reassign guard (009310). The s233 CCCA restore
 * (original $0000CCCA) broke the s218 CONT_SHIFT'd cmpi.l #A97A threshold ($032ACC):
 * original CCCA < $032ACC wrongly fell through to the A97A/AACE re-assign, overwriting
 * CCCA before it ran (obj2 never bounced). This stub (free cave gap after the stomp
 * guard ends $03452E) normalizes cave resumes then compares #A97A. Written by
 * boogerman_coop2_install (tools/s235-coop2-airborne.asm). */
const AIRBORNE_GUARD = 0x034540;
const braCopy = (srcOrig, target) => {
  const d = (target - (srcOrig + DELTA + 2)) & 0xffff;
  return [0x60, 0x00, (d >> 8) & 0xff, d & 0xff];
};
const OVERRIDES = {
  // s218 F-016 §3: burp held-C -> ORIGINAL B38E charge chain (was s212 stopgap
  // B264 copy, which fired the basic burp on press and skipped the charge/hold-
  // release strong-burp path). B38E..B43E is object-generic; the 0098F2 #B43E /
  // 009910 #B47E compares are kept-original so the ordering matches P1.
  0x0098e4: { byteOff: 2, newBytes: word4(0x00b38e), cls: CLS.CONT_OVERRIDE }, // burp held-C -> B38E charge (strong burp)
  0x008664: { byteOff: 2, newBytes: word4(C0),       cls: CLS.CONT_OVERRIDE }, // crouch pose -> C0 (B9EE plain crouch)
  0x008612: { byteOff: 2, newBytes: word4(C0),       cls: CLS.CONT_OVERRIDE }, // crouch continuation -> C0 (BA04 crouch hold)
  // s233 F-026 DIG: the two crouch sub-states each scan the floor tile class 0x4E
  // (diggable garbage heap) via 0042F6 (008620 / 008672) and, ON the heap, set a
  // DIG continuation — 008630 move.l #B85E (dig loop head) and 008682 move.l #B848
  // (dig entry). s212 mis-classified both as plain crouch -> C0, so obj2 crouched on
  // the heap but never dug (no anims, no 3A2E(0x200)/36BA item release). RESTORE the
  // ORIGINAL dig handlers: B848..B9EE is object-generic (pure ctx anim + $4B8C/$49B0
  // + shared FF027A/7C dirt-effect staging via $34E0 inline params + 00B9C6 jsr
  // $3A2E mask 0x200 + 00B9D8 jsr $36BA d0=1 to release the buried item; NO
  // FF1A0E/FF0502/FF1A44 reads — s233 capstone scan). They run at their ORIGINAL
  // addresses (bra.w A96A/B85E in original space => no branch-range hazard; the
  // $34E0 inline params sit correctly in the original ROM). The heap/buried-item
  // target is a guest object, so the s221 h1 hit-stub takes its byte-faithful std
  // path (damages the item, not the P1 pool). Plain crouch (008664 B9EE / 008612
  // BA04 -> C0) is unchanged. P1 untouched; OFF installs nothing.
  0x008682: { byteOff: 2, newBytes: word4(0x00b848), cls: CLS.CONT_OVERRIDE }, // dig entry -> B848 (F-026)
  0x008630: { byteOff: 2, newBytes: word4(0x00b85e), cls: CLS.CONT_OVERRIDE }, // dig loop head -> B85E (F-026)
  0x008796: { byteOff: 2, newBytes: word4(C1),       cls: CLS.CONT_OVERRIDE }, // stand-up handler -> C1
  0x008778: { byteOff: 2, newBytes: word4(C1),       cls: CLS.CONT_OVERRIDE }, // release-compare -> C1 (new site)
  // s218 F-016 §4: crouch-burp (fart) -> ORIGINAL B588 charge chain (was s212
  // stopgap B264 copy = regular burp, so no fart). B588..B638 object-generic.
  // Must land WITH 009A9E/009ABC (the release handlers) or obj2 stalls in the
  // 0099D8 loop with an idle-redirected pose.
  0x0099ca: { byteOff: 2, newBytes: word4(0x00b588), cls: CLS.CONT_OVERRIDE }, // crouch-burp -> B588 fart charge
  // s218 F-016 §1: crouch-throw POSE -> ORIGINAL C93E/C87E crouch-flick scripts
  // (was s212 ACBE/AC86 copies = the STANDING flick chains). C93E/C87E are
  // object-generic (only shared FF027A/7C effect staging); no numeric compare
  // targets them; the chain ends in the A96A hold (< C1) so DOWN-release stands up.
  0x009f9c: { byteOff: 2, newBytes: word4(0x00c93e), cls: CLS.CONT_OVERRIDE }, // crouch-throw -> C93E crouch-flick
  0x009fae: { byteOff: 2, newBytes: word4(0x00c87e), cls: CLS.CONT_OVERRIDE }, // crouch-throw -> C87E crouch-flick
  // s218 F-016 §3/§4/§5: the strong-burp / fart-weak / strong-fart RELEASE
  // handlers (B47E/B76C/B678) read P1-scoped FF0241 to pick the projectile type,
  // so they are NOT object-generic => cave stubs S3/S4/S5 (prefix copied verbatim,
  // FF0241->FF0243 obj2-private, jmp into the original object-generic branch
  // bodies). Written by boogerman_coop2_install (tools/s218-f016-stubs.py).
  0x0099b8: { byteOff: 2, newBytes: word4(0x034280), cls: CLS.CONT_OVERRIDE }, // strong-burp release -> S3
  0x009a9e: { byteOff: 2, newBytes: word4(0x0342e0), cls: CLS.CONT_OVERRIDE }, // fart weak release -> S4
  0x009abc: { byteOff: 2, newBytes: word4(0x034320), cls: CLS.CONT_OVERRIDE }, // strong-fart release -> S5
  // s218 F-016 §2: idle-sway tail branch -> cave trampoline (2-byte disp override).
  0x00a558: { byteOff: 2, newBytes: [(IDLE_DISP >> 8) & 0xff, IDLE_DISP & 0xff], cls: CLS.CONT_OVERRIDE }, // idle bra C6B4 -> tramp
  // s220 F-017/F-020: fart-fly meter-empty fall pose. 00916E move.l #CC16 was
  // CONT_IDLE (idle hub); CC16 (00CC16..CC6E falling anim) is object-generic and
  // the kept-original compare 009440 cmpi.l #CC16,(72,a4) needs the ORIGINAL value.
  // Restore it so obj2's fart-fly fall behaves like P1 (gate 009418 reads shared
  // FF0241 after the FLAGS change above; flight loop 009ACE is in-cut).
  0x00916e: { byteOff: 2, newBytes: word4(0x00cc16), cls: CLS.CONT_OVERRIDE }, // fart-fly fall -> CC16
  // s216 F-018 (+F-019): rope hang/climb/turn/slide handlers. The 009CD4 on-rope
  // loop exits ONLY when the handler sets ctx+4C=-1 (jsr $49AA); the idle hub never
  // does, so idle-redirecting these froze obj2 on the rope (multi-rope tip-to-tip).
  // RESTORE THE ORIGINAL above-cut pointers (do NOT cave-copy): the handlers are
  // object-generic (pure (a4) ctx + jsr $4b8c/$49aa/$49b0/$d21c; no FFxxxx absolute
  // in 00BA00..00C620) AND the state machine compares ctx+48 NUMERICALLY against the
  // kept original constants (009D68/009DCA/009E02 cmpi.l #$c45c,$48) — a cave
  // 0x03xxxx address would break that ordering (the s212 008778 hazard). 009CAA /
  // 009E42 are new no-op rows: the s70 disasm desync (dc.w D36C) left them un-site'd,
  // so the copy already holds the original bytes (why the rope hang works today);
  // made explicit so a future regen cannot idle-redirect them.
  0x009ace: { byteOff: 2, newBytes: word4(0x00ba92), cls: CLS.CONT_OVERRIDE }, // slide pose
  0x009b08: { byteOff: 2, newBytes: word4(0x00ba20), cls: CLS.CONT_OVERRIDE }, // slide pose
  0x009b26: { byteOff: 2, newBytes: word4(0x00ba92), cls: CLS.CONT_OVERRIDE }, // slide pose
  0x009caa: { byteOff: 2, newBytes: word4(0x00c45c), cls: CLS.CONT_OVERRIDE }, // hang (no-op row)
  0x009cc6: { byteOff: 2, newBytes: word4(0x00bb04), cls: CLS.CONT_OVERRIDE }, // climb
  0x009d56: { byteOff: 2, newBytes: word4(0x00c55c), cls: CLS.CONT_OVERRIDE }, // turn
  0x009d86: { byteOff: 2, newBytes: word4(0x00bc8e), cls: CLS.CONT_OVERRIDE }, // climb (f9933 freeze trigger)
  0x009db8: { byteOff: 2, newBytes: word4(0x00c55c), cls: CLS.CONT_OVERRIDE }, // turn
  0x009de8: { byteOff: 2, newBytes: word4(0x00bc8e), cls: CLS.CONT_OVERRIDE }, // climb
  0x009e06: { byteOff: 2, newBytes: word4(0x00c45c), cls: CLS.CONT_OVERRIDE }, // hang
  0x009e42: { byteOff: 2, newBytes: word4(0x00c580), cls: CLS.CONT_OVERRIDE }, // rope-top/slide (no-op row)
  0x009e7c: { byteOff: 2, newBytes: word4(0x00c608), cls: CLS.CONT_OVERRIDE }, // fast-slide (F-019)
  // s223 F-023: door/nose warp family. P2 UP at the big nose runs the guest
  // door-entry path 00842E-0084EC; 00845A move.l #CD4E (entry anim) was
  // CONT_IDLE, so the 00847A wait loop (+4C=-1, written only by the handler's
  // $49AA tail) never exited => obj2 frozen forever (replay-proven f13765).
  // Same s216 rope pathology. RESTORE THE ORIGINAL above-cut pointers: all five
  // handlers are object-generic (CD4E/CD7E pure ctx+54 anim + $4B8C/$49B0/$49AA;
  // D202 = $4AF2 descriptor park + $49AA done; CF70/CEF8 anim + $6F82 sound whose
  // inline params live in the ORIGINAL ROM => correct when run at the original
  // address; $84F0 warp teleport reads ctx+0A door type + door-set destination
  // globals FF0A9A-FF0AA8). NO numeric cmpi targets these constants anywhere in
  // the ROM (s223 compare-scan) => no s212 ordering hazard. The warp path ends
  // bra $80AE (head) with NO mode commit. (s223 left the level EXIT family
  // 0087F8/008848 idle-redirected as a conservative default; s224 F-024 reverses
  // that — see the exit-family block below.)
  0x008340: { byteOff: 2, newBytes: word4(0x00cf70), cls: CLS.CONT_OVERRIDE }, // landing recovery -> CF70
  0x00837c: { byteOff: 2, newBytes: word4(0x00cef8), cls: CLS.CONT_OVERRIDE }, // getup -> CEF8
  0x0083e2: { byteOff: 2, newBytes: word4(0x00d202), cls: CLS.CONT_OVERRIDE }, // door variant A completion -> D202
  0x00845a: { byteOff: 2, newBytes: word4(0x00cd4e), cls: CLS.CONT_OVERRIDE }, // nose entry anim -> CD4E (F-023 freeze site)
  0x0084b4: { byteOff: 2, newBytes: word4(0x00cd7e), cls: CLS.CONT_OVERRIDE }, // nose exit anim -> CD7E
  // s224 F-024: toilet flush / level EXIT family. P2 UP at the toilet enters the
  // exit path 0087F8 move.l #CA8C (exit anim); s223 left it CONT_IDLE, so the
  // 008806-008826 wait loop (jsr $4970 runs the handler; tst +4C; bmi $882A) never
  // exited — the idle hub never writes +4C=-1 (only CA8C's $49AA tail does) =>
  // obj2 frozen at wx=11A8 (replay-proven f14575, resume 030964/030970). Same s216
  // rope / s223 nose pathology. RESTORE THE ORIGINAL above-cut pointers: CA8C
  // (0087F8) and CAD0 (008848) are object-generic (pure ctx+54 anim + $4B8C/$49B0/
  // $4AF2/$49AA; CA8C also $6F82 sound whose inline params live in the ORIGINAL
  // ROM). NO numeric cmpi targets CA8C/CAD0 anywhere (s224 compare-scan) => no
  // s212 ordering hazard. DESIGN REVERSAL of s223: the toilet IS a level exit, so
  // obj2 must be allowed to complete it. CA8C's wait loop commits the mode
  // (00882A: FF0258++, FF0244:=FF0A98, FF0284|=5) => a GLOBAL level transition that
  // advances BOTH players (natural co-op: either partner can trigger the exit; the
  // s209/s210 arena-reset hardening re-creates obj2 in the new level). CAD0's wait
  // loop (00886E) exits to in-cut 008274 (a reset/respawn continuation, no mode
  // commit). Both restored so no exit variant can freeze obj2.
  0x0087f8: { byteOff: 2, newBytes: word4(0x00ca8c), cls: CLS.CONT_OVERRIDE }, // toilet/level exit anim -> CA8C (F-024 freeze site)
  0x008848: { byteOff: 2, newBytes: word4(0x00cad0), cls: CLS.CONT_OVERRIDE }, // exit variant -> CAD0
  // s233 F-017 C2 + F-027 STOMP-BREAKABLE + F-028 STOMP-ENEMY — ONE mechanism.
  // The airborne/fall handler queries gate-class-2 objects (00936A velY>=0 falling;
  // 009374 move.w #2,d0 ; 009378 jsr $3A2E mask 2 = "stompable/bounceable": enemies,
  // breakables AND jump-pads — 35 guest objects set move.w #2,(2C,a4)). On a hit the
  // guard 009382 cmpi.l #$CC72,$48 ; bgt 93A4 skips if already in a high handler,
  // else 00938E sound + 009396 move.l #CCCA,$48 = the stomp/bounce handler. CCCA
  // (00CCCA..00CD4A) is object-generic: 00CCCA move.w #$F700,$38(a4) bounce impulse,
  // anims 17C..17F, 00CD02 move.w #1,d0 ; 00CD06 jsr $36BA damages the gate-2 target
  // whose slot 009378 stored in ctx+0xA (enemy hp 1->0 -> destroy tail 00DEAA;
  // breakable ->0 destroys; pad damaged). The target is a guest object => the s221
  // h1 hit-stub takes its byte-faithful std path. Projectiles already work for obj2
  // because they damage from the SPAWNED projectile object, not this landing handler.
  // TWO stacked blockers for obj2 (worker RE + s233 capstone verify):
  //  (1) 009396 was CONT_IDLE (0325E4) => even past the guard obj2 would freeze.
  //      RESTORE CCCA (object-generic, no numeric cmpi targets it in the cut).
  //  (2) 009382 kept-original cmpi #$CC72: obj2's airborne resume is a CAVE copy
  //      (A97A+delta=032ACC / AACE+delta=032C20 / 032BEC / 032A76), numerically >
  //      CC72 => BGT ALWAYS taken => obj2 never reaches 009396 (no freeze, no stomp).
  //      A plain threshold shift to CC72+delta=034DC4 is UNSAFE: restored-original
  //      handlers CD4E/CD7E/CEF8/CF70/D202 (>CC72 but <034DC4) would wrongly pass.
  //      Instead BRA.W to a NORMALIZING guard stub (STOMP_GUARD, written by install):
  //      if ctx+48 in [030200,0334E0) subtract delta then compare >CC72, else compare
  //      ctx+48 >CC72 directly — EXACTLY P1's semantics for every resume value. The
  //      stub preserves D0 (the 009394 bclr D0,(a4) needs the query result) and tail-
  //      JMPs to the copy continue (00938E+delta=0314E0) or skip (0093A4+delta=0314F6).
  // P1 keeps the original 009382/009396 (sites patch only the copy); OFF installs nothing.
  0x009396: { byteOff: 2, newBytes: word4(0x00ccca), cls: CLS.CONT_OVERRIDE }, // stomp/bounce/pad continuation -> CCCA (C2/F-027/F-028)
  0x009382: { byteOff: 0, newBytes: braCopy(0x009382, STOMP_GUARD), cls: CLS.CONT_OVERRIDE }, // numeric guard -> normalizing stub (C2/F-027/F-028)
  // s235: 009310 cmpi.l #A97A,$48 ; bgt 934C gates the airborne handler re-assign
  // (009326 #A97A / 00933E #AACE). s218 CONT_SHIFT'd the threshold to $032ACC for
  // obj2's cave resumes, but the s233 ORIGINAL CCCA restore ($0000CCCA < $032ACC)
  // wrongly fell through and overwrote CCCA before it ran. BRA.W to a normalizing
  // stub (cave resumes minus delta, then cmpi #A97A) — replaces the CONT_SHIFT.
  0x009310: { byteOff: 0, newBytes: braCopy(0x009310, AIRBORNE_GUARD), cls: CLS.CONT_OVERRIDE }, // airborne reassign guard -> normalizing stub (s235)
  // s221 F-017B shared health: obj2 hurt/death entries -> shared-pool cave stubs.
  // byteOff 0 replaces the first 4 bytes with BRA.W (remaining bytes are dead).
  0x00a024: { byteOff: 0, newBytes: braCopy(0x00a024, HEALTH_HAZ),   cls: CLS.CONT_OVERRIDE }, // hazard self-dmg -> shared pool
  0x00a0ea: { byteOff: 0, newBytes: braCopy(0x00a0ea, HEALTH_FATAL), cls: CLS.CONT_OVERRIDE }, // instant death -> shared pool empty
  0x00a03a: { byteOff: 0, newBytes: braCopy(0x00a03a, HEALTH_HAZ),   cls: CLS.CONT_OVERRIDE }, // hurt-enter guard (no obj2 freeze)
  0x00a156: { byteOff: 0, newBytes: braCopy(0x00a156, HEALTH_FATAL), cls: CLS.CONT_OVERRIDE }, // fall-death guard -> shared pool empty
};

/* ---- parse ---- */
const errors = [];
const sites = [];          // {origAddr, byteOff, newBytes, cls}
const stats = {};          // class -> count
const artifacts = [];      // dc.w lines inside the cut
const keepLog = [];        // notable keeps (LEA FFxxxx, dead compares, JSR>=CUT error candidates)
let parsed = 0, kept = 0;

const bump = (k) => { stats[k] = (stats[k] || 0) + 1; };

function bytesOf(hexTok) {
  const h = hexTok.replace(/\s+/g, '');
  if (h.length % 2) errors.push(`odd hex len: ${hexTok}`);
  const b = [];
  for (let i = 0; i < h.length; i += 2) b.push(parseInt(h.slice(i, i + 2), 16));
  return b;
}
function findAll(hay, needle) {
  const out = [];
  for (let i = 0; i + needle.length <= hay.length; i++) {
    let ok = true;
    for (let j = 0; j < needle.length; j++) if (hay[i + j] !== needle[j]) { ok = false; break; }
    if (ok) out.push(i);
  }
  return out;
}
function addSite(origAddr, byteOff, newBytes, cls) {
  sites.push({ origAddr, byteOff, newBytes, cls });
  bump(CLS_NAME[cls]);
}
function word3(w) { return [(w >> 16) & 0xff, (w >> 8) & 0xff, w & 0xff]; }
function word4(w) { return [(w >>> 24) & 0xff, (w >>> 16) & 0xff, (w >>> 8) & 0xff, w & 0xff]; }

const BRANCH_RE = /^(BRA|BEQ|BNE|BGT|BGE|BLT|BLE|BPL|BMI|BCC|BCS|BHS|BLO|BSR)\.W$/;
const LINE_RE = /^([0-9A-F]{6}): ([0-9A-F]{4}(?: [0-9A-F]{4})*)\s+([A-Za-z][A-Za-z0-9.]*)(?: (.*))?$/;

for (const f of ['s187d1-disasm.txt', 's188d1-disasm.txt']) {
  const txt = readFileSync(join(CAP, f), 'utf8');
  for (const line of txt.split(/\r?\n/)) {
    if (!line.trim()) continue;
    const m = LINE_RE.exec(line);
    if (!m) { errors.push(`unparsed line [${f}]: ${line}`); continue; }
    const addr = parseInt(m[1], 16);
    if (addr < CUT_START || addr >= CUT_END) continue; // outside the cut
    parsed++;
    const bytes = bytesOf(m[2]);
    const mnem = m[3];
    const ops = m[4] || '';

    if (mnem === 'dc.w') { artifacts.push(line); kept++; bump('ARTIFACT'); continue; }

    let nSites = 0;

    /* (a)+(b) pad / flag absolute words — byte-level, mnemonic-agnostic */
    for (const mm of ops.matchAll(/\(FF([0-9A-F]{4})\)\.L/g)) {
      const w = parseInt(mm[1], 16);
      if (PADS[w] !== undefined) {
        const hits = findAll(bytes, word3(0xff0000 | w));
        if (hits.length !== 1) { errors.push(`pad ${w.toString(16)} @${addr.toString(16)}: ${hits.length} byte hits`); continue; }
        addSite(addr, hits[0], word3(0xff0000 | PADS[w]), CLS.PAD); nSites++;
      } else if (FLAGS[w] !== undefined) {
        const hits = findAll(bytes, word3(0xff0000 | w));
        if (hits.length !== 1) { errors.push(`flag ${w.toString(16)} @${addr.toString(16)}: ${hits.length} byte hits`); continue; }
        addSite(addr, hits[0], word3(0xff0000 | FLAGS[w]), CLS.FLAG); nSites++;
      } else {
        keepLog.push(`shared-abs FF${w.toString(16).padStart(4, '0')} @${addr.toString(16)} (${mnem})`);
      }
    }

    /* (c) continuation immediates #T,(72,A4) — MOVE.L shift/idle; CMPI.L dead-keep */
    for (const mm of ops.matchAll(/#([0-9A-F]{1,8}),\(72,A4\)/g)) {
      const T = parseInt(mm[1], 16);
      const hits = findAll(bytes, word4(T));
      if (hits.length !== 1) { errors.push(`cont #${T.toString(16)} @${addr.toString(16)}: ${hits.length} byte hits`); continue; }
      if (mnem === 'MOVE.L') {
        if (T >= CUT_START && T < CUT_END) addSite(addr, hits[0], word4(T + DELTA), CLS.CONT_SHIFT);
        else if (T >= CUT_END) addSite(addr, hits[0], word4(IDLE_COPY), CLS.CONT_IDLE);
        else { errors.push(`cont below-cut #${T.toString(16)} @${addr.toString(16)} — manual review`); bump('CONT_BELOW'); }
        nSites++;
      } else if (mnem === 'CMPI.L') {
        if (T >= CUT_START && T < CUT_END) addSite(addr, hits[0], word4(T + DELTA), CLS.CONT_SHIFT);
        else { keepLog.push(`dead-cmp #${T.toString(16)} @${addr.toString(16)}`); bump('DEAD_CMP'); }
        nSites++;
      } else {
        errors.push(`unexpected imm-on-(72,A4) mnem ${mnem} @${addr.toString(16)}`);
      }
    }

    /* (d) branch targets */
    if (BRANCH_RE.test(mnem)) {
      const tm = /^\s*([0-9A-F]{6})\s*$/.exec(ops);
      if (!tm) { errors.push(`branch no-target @${addr.toString(16)}: ${ops}`); continue; }
      const T = parseInt(tm[1], 16);
      if (T >= CUT_END || T === GAMEOVER) {
        if (bytes.length < 2) { errors.push(`branch short @${addr.toString(16)}`); continue; }
        const newDisp = (IDLE - (addr + 2)) & 0xffff; // s70 model: target = src+2+disp
        const nb = [(newDisp >> 8) & 0xff, newDisp & 0xff];
        addSite(addr, bytes.length - 2, nb, CLS.BRANCH_IDLE); nSites++;
      } else if (T < CUT_START) {
        // s214 F-018: a below-cut target is out of 16-bit branch range from the
        // copy, so the old "shrink disp by delta" wrapped to garbage ($0380A8
        // HALT). Redirect to the cave trampoline that replicates the target.
        // Both below-cut branches are the rope-exit `bne $80A8` (yield + head).
        if (bytes.length < 2) { errors.push(`branch short @${addr.toString(16)}`); continue; }
        if (T !== ROPE_EXIT_TARGET) { errors.push(`below-cut branch $${T.toString(16)} @${addr.toString(16)} needs its own trampoline — manual review`); continue; }
        const newDisp = (ROPE_TRAMP - (addr + DELTA + 2)) & 0xffff;
        const nb = [(newDisp >> 8) & 0xff, newDisp & 0xff];
        addSite(addr, bytes.length - 2, nb, CLS.BRANCH_SHIFT); nSites++;
      } else bump('BRANCH_KEEP');
    }

    /* (e) JMP abs */
    if (mnem === 'JMP') {
      const tm = /^\(([0-9A-F]{6})\)\.L$/.exec(ops);
      if (!tm) { errors.push(`JMP odd ops @${addr.toString(16)}: ${ops}`); continue; }
      const T = parseInt(tm[1], 16);
      const hits = findAll(bytes, word3(T));
      if (hits.length !== 1) { errors.push(`JMP ${T.toString(16)} @${addr.toString(16)}: ${hits.length} hits`); continue; }
      if (T >= CUT_START && T < CUT_END) addSite(addr, hits[0], word3(T + DELTA), CLS.JMP_SHIFT);
      else if (T >= CUT_END) addSite(addr, hits[0], word3(IDLE_COPY), CLS.JMP_IDLE);
      else { bump('JMP_KEEP'); keepLog.push(`JMP shared-below-cut ${T.toString(16)} @${addr.toString(16)}`); }
      nSites++;
    }

    /* (f) JSR abs — shared callee keep; internal/escape = error (manual) */
    if (mnem === 'JSR') {
      const tm = /^\(([0-9A-F]{6})\)\.L$/.exec(ops);
      if (!tm) { errors.push(`JSR odd ops @${addr.toString(16)}: ${ops}`); continue; }
      const T = parseInt(tm[1], 16);
      if (T < CUT_START) bump('JSR_KEEP');
      else if (T < CUT_END) { errors.push(`JSR internal ${T.toString(16)} @${addr.toString(16)} — manual review`); bump('JSR_INT'); }
      else { errors.push(`JSR escape ${T.toString(16)} @${addr.toString(16)} — manual review`); bump('JSR_ESC'); }
    }

    /* (g) LEA FFxxxx — shared data, log only */
    if (mnem === 'LEA') {
      const mm = /\(FF([0-9A-F]{4})\)\.L/.exec(ops);
      if (mm) keepLog.push(`LEA FF${mm[1]} @${addr.toString(16)}`);
    }

    if (nSites === 0) { kept++; bump('KEEP'); }
  }
}

/* s212 F-015: apply the semantic continuation overrides (supersede any auto
 * site at the same address; 0x008778 is a new site the auto pass dead-keeps). */
for (const [addrStr, ov] of Object.entries(OVERRIDES)) {
  const addr = parseInt(addrStr, 10);
  for (let i = sites.length - 1; i >= 0; i--) {
    if (sites[i].origAddr === addr) { stats[CLS_NAME[sites[i].cls]]--; sites.splice(i, 1); }
  }
  sites.push({ origAddr: addr, byteOff: ov.byteOff, newBytes: ov.newBytes, cls: ov.cls });
  bump(CLS_NAME[ov.cls]);
}

/* ---- report ---- */
const order = ['PAD', 'FLAG', 'CONT_SHIFT', 'CONT_IDLE', 'BRANCH_IDLE', 'JMP_SHIFT', 'JMP_IDLE',
  'BRANCH_SHIFT', 'CONT_OVERRIDE', 'JMP_KEEP', 'CONT_BELOW', 'BRANCH_KEEP', 'JSR_KEEP', 'DEAD_CMP', 'KEEP', 'ARTIFACT', 'JSR_INT', 'JSR_ESC'];
console.log(`cut [${CUT_START.toString(16)},${CUT_END.toString(16)}) size=${COPY_SIZE} delta=0x${DELTA.toString(16)} idleCopy=0x${IDLE_COPY.toString(16)}`);
console.log(`parsed=${parsed} sites=${sites.length} kept=${kept}`);
for (const k of order) if (stats[k]) console.log(`  ${k}: ${stats[k]}`);
console.log(`errors: ${errors.length}`);
for (const e of errors) console.log(`  ERR ${e}`);
console.log(`artifacts (dc.w in cut): ${artifacts.length}`);
for (const a of artifacts) console.log(`  ART ${a}`);
if (keepLog.length) { console.log('notable keeps:'); for (const k of keepLog) console.log(`  KEEP ${k}`); }

if (errors.length) { console.log('GEN FAILED — errors above'); process.exit(1); }

/* ---- emit header ---- */
sites.sort((a, b) => a.origAddr - b.origAddr || a.byteOff - b.byteOff);
let h = `/* s188 f2: GENERATED by tools/s188-gen-sites.mjs — DO NOT EDIT.\n`;
h += ` * Source disasm: captures-us/s187d1-disasm.txt + s188d1-disasm.txt (gitignored;\n`;
h += ` * regenerate: node native/tools/s188-gen-sites.mjs).\n`;
h += ` * Cut [0080AE,00B38E) -> cave 0x030200, delta 0x28152 (RAM_MAP s188; s212\n`;
h += ` * F-015 extended the cut +B300-B38E action tail and added CONT_OVERRIDE\n`;
h += ` * sites pointing crouch/burp/throw at in-cut chains / crouch stubs C0/C1).\n`;
h += ` * Sites are absolute-address patches applied to the copied bytes.\n */\n`;
h += `#ifndef BOOGERMAN_COOP2_SITES_H\n#define BOOGERMAN_COOP2_SITES_H\n\n`;
h += `enum {\n`;
for (const k of Object.keys(CLS)) h += `    COOP2_CLS_${k} = ${CLS[k]},\n`;
h += `};\n\n`;
h += `typedef struct {\n`;
h += `    uint32_t origAddr; /* original ROM address of the site instruction */\n`;
h += `    uint16_t byteOff;  /* byte offset within that instruction */\n`;
h += `    uint16_t newLen;   /* replacement byte count */\n`;
h += `    uint8_t  newBytes[4];\n`;
h += `    uint8_t  cls;\n`;
h += `} coop2_site;\n\n`;
h += `static const coop2_site s_coop2_sites[] = {\n`;
let prev = null;
for (const s of sites) {
  const pad = (n) => ' '.repeat(Math.max(0, n));
  h += `    { 0x${s.origAddr.toString(16).padStart(6, '0')}, ${s.byteOff}, ${s.newBytes.length}, {${s.newBytes.map(b => '0x' + b.toString(16).padStart(2, '0')).join(',')}}${pad(4 - s.newBytes.length)}, COOP2_CLS_${CLS_NAME[s.cls]} },\n`;
  prev = s;
}
h += `};\n\n`;
h += `#define COOP2_SITE_COUNT ${sites.length}\n\n`;
h += `#endif /* BOOGERMAN_COOP2_SITES_H */\n`;
writeFileSync(OUT, h);
console.log(`wrote ${OUT} (${sites.length} sites)`);