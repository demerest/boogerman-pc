/* s188 f2 / s189 f3: guest-native object 2 (coop2) — see boogerman_coop2.h.
 * s189 f3: combo-quirk pad swap removed (generator), locomotion markers
 * (XMOVE/INDEP1/INDEP2/CROUCH) on worldX ctx+0x16, P1 worldX 0xFF1A24.
 *
 * RE foundation: RAM_MAP s188 (cut [0080AE,00B38E), delta 0x28152, rewrite
 * classes) + SESSIONS s187/s188. The player coroutine is a dispatcher-driven
 * state machine: ctx+4 holds the resume PC, the dispatcher $0031B2 tail-JMPs
 * it with A4=ctx, and continuations are saved back to ctx+4. Copying the cut
 * into the cave and shifting every continuation/pad/flag site (the generated
 * table) makes the guest run the SAME coroutine against a second ctx — real
 * guest physics (gravity, ground clamp, state machine), no host emulation.
 *
 * OFF (co-op menu OFF and no GENESIS_COOP2) => install never runs => zero writes
 * => byte-identical guest (f13000 hash contract). s222: coop2 is THE co-op mode
 * (launcher CO-OP toggle); the legacy host companion was retired. */
#include "boogerman_coop2.h"
#include "boogerman_coop2_sites.h"
#include "genesis_runtime.h"
#include "genesis_machine.h"
#include "app_config.h"
#include "input_map.h"
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define COOP2_CUT_SRC   0x0080AEu
#define COOP2_CUT_END   0x00B38Eu   /* s212 F-015: +B300-B38E action/completion tail */
#define COOP2_COPY_ORG  0x030200u
#define COOP2_COPY_END  0x0334E0u   /* COPY_ORG + (CUT_END - CUT_SRC) */
#define COOP2_STUB_ORG  0x034000u
#define COOP2_SPAWN_XW  0x034200u   /* stub data words (engine-poked) */
#define COOP2_SPAWN_YW  0x034202u
#define COOP2_FIELD_FLAG 0x034204u  /* s230 F-030: host-published field-mode flag
                                     * (1 = field level); the stub TSTs it instead
                                     * of hardcoding $10/$24. Free gap before C0. */
#define COOP2_CROUCH_C0 0x034220u   /* s212 crouch pose stub (tools/s212-crouch-stubs.asm) */
#define COOP2_CROUCH_C1 0x034250u   /* s212 crouch stand-up stub */
#define COOP2_ROPE_TRAMP 0x034260u  /* s214 F-018 rope-exit trampoline (yield + obj2 head) */
#define COOP2_IDLE_TRAMP 0x034270u  /* s218 F-016 idle-sway trampoline (jmp C6B4) */
#define COOP2_F016_S3    0x034280u  /* s218 F-016 strong-burp release stub (B47E, FF0241->43) */
#define COOP2_F016_S4    0x0342E0u  /* s218 F-016 fart-weak release stub (B76C) */
#define COOP2_F016_S5    0x034320u  /* s218 F-016 strong-fart release stub (B678) */
#define COOP2_HEALTH_ORG 0x034368u  /* s221 F-017B shared-health stub block (366 B) */
#define COOP2_HEALTH_H1  0x034368u  /* hit-routine 0036BA replacement (no geometry) */
#define COOP2_HEALTH_H2  0x0343BCu  /* hit-routine 0036F4 replacement (wy+8 geometry) */
#define COOP2_HEALTH_H3  0x034420u  /* hit-routine 003744 replacement (wy geometry) */
#define COOP2_HEALTH_HAZ 0x034480u  /* obj2 hazard self-dmg/hurt -> shared P1 pool */
#define COOP2_HEALTH_FATAL 0x0344C0u /* obj2 instant/fall death -> shared pool empty */
#define COOP2_STOMP_GUARD 0x034500u /* s233 C2/F-027/F-028 normalizing stomp/bounce/pad guard */
#define COOP2_AIRBORNE_GUARD 0x034540u /* s235 normalizing airborne handler-reassign guard (009310) */
#define COOP2_PATCH_PC  0x000776u
#define COOP2_ARENA     0x00FF1A0Eu
#define COOP2_ARENA_END 0x00FF220Eu
#define COOP2_SETTLE_N  8           /* frames imp==0 => one settle episode */
#define COOP2_STAIR_WY  0x00C0      /* settle above this wy = platform/stair */
#define COOP2_EMIT_MAX  64          /* s189 f3 marker emission cap */

/* s188-coop2-cave.asm assembled at org $034000 by s163-asm68k.py (348 bytes;
 * regenerate in WSL: python3 native/tools/s163-asm68k.py
 * native/tools/s188-coop2-cave.asm 34000 — self-test runs first). s212 F-015:
 * scan upper bound $033452->$0334E0 (copy cut extended B300->B38E). */
static const uint8_t s_coop2_stub[] = {
    0x4a, 0x79, 0x00, 0x03, 0x42, 0x04, 0x67, 0x00, 0x00, 0x08, 0x4e, 0xb9,
    0x00, 0x03, 0x40, 0x1e, 0x4e, 0xb9, 0x00, 0x00, 0x31, 0xb2, 0x4e, 0xb9,
    0x00, 0x00, 0x27, 0x52, 0x4e, 0x75, 0x49, 0xf9, 0x00, 0xff, 0x1a, 0x0e,
    0x4a, 0x6c, 0x00, 0x00, 0x6b, 0x00, 0x00, 0x2e, 0x20, 0x2c, 0x00, 0x04,
    0x0c, 0x80, 0x00, 0x03, 0x02, 0x00, 0x6d, 0x0a, 0x0c, 0x80, 0x00, 0x03,
    0x34, 0xe0, 0x6c, 0x02, 0x4e, 0x75, 0x30, 0x2c, 0x00, 0x02, 0x0c, 0x40,
    0x00, 0x05, 0x66, 0x0c, 0x30, 0x2c, 0x00, 0x14, 0x0c, 0x40, 0x00, 0x50,
    0x66, 0x02, 0x4e, 0x75, 0x3e, 0x2c, 0x00, 0x00, 0x02, 0x47, 0x7f, 0xff,
    0xd8, 0xc7, 0xb9, 0xfc, 0x00, 0xff, 0x22, 0x0e, 0x6d, 0x00, 0xff, 0xba,
    0x4a, 0xb9, 0x00, 0xff, 0x1a, 0x5c, 0x67, 0x00, 0x00, 0xd6, 0x30, 0x39,
    0x00, 0x03, 0x42, 0x00, 0x32, 0x39, 0x00, 0x03, 0x42, 0x02, 0x36, 0x39,
    0x00, 0xff, 0x0a, 0x5c, 0x78, 0x00, 0x7a, 0x00, 0x3e, 0x3c, 0xff, 0xff,
    0x4e, 0xb9, 0x00, 0x00, 0x2c, 0xda, 0xb9, 0xfc, 0x00, 0x00, 0x00, 0x00,
    0x67, 0x00, 0x00, 0xac, 0x02, 0x6c, 0x7f, 0xff, 0x00, 0x00, 0x39, 0x7c,
    0x00, 0x05, 0x00, 0x02, 0x00, 0x6c, 0x00, 0x40, 0x00, 0x08, 0x29, 0x7c,
    0x00, 0x03, 0x02, 0x00, 0x00, 0x04, 0x29, 0x79, 0x00, 0xff, 0x1a, 0x5c,
    0x00, 0x4e, 0x4a, 0xac, 0x00, 0x4e, 0x66, 0x08, 0x29, 0x7c, 0x00, 0x11,
    0x2e, 0xc2, 0x00, 0x4e, 0x30, 0x39, 0x00, 0xff, 0x1a, 0x4c, 0x39, 0x40,
    0x00, 0x3e, 0x30, 0x3c, 0x00, 0x2d, 0x4e, 0xb9, 0x00, 0x00, 0x32, 0x74,
    0x30, 0x2c, 0x00, 0x3e, 0xd0, 0x79, 0x00, 0xff, 0x05, 0xce, 0xeb, 0x40,
    0x39, 0x40, 0x00, 0x52, 0x39, 0x7c, 0x00, 0x50, 0x00, 0x14, 0x33, 0xfc,
    0x1a, 0x0e, 0x00, 0xff, 0x22, 0xaa, 0x39, 0x7c, 0x00, 0x01, 0x00, 0x2c,
    0x39, 0x7c, 0x00, 0x05, 0x00, 0x30, 0x42, 0x79, 0x00, 0xff, 0x05, 0x04,
    0x42, 0x79, 0x00, 0xff, 0x05, 0x0e, 0x42, 0x79, 0x00, 0xff, 0x02, 0x70,
    0x42, 0x79, 0x00, 0xff, 0x02, 0x71, 0x42, 0x79, 0x00, 0xff, 0x02, 0x72,
    0x42, 0x79, 0x00, 0xff, 0x02, 0x73, 0x42, 0x79, 0x00, 0xff, 0x02, 0x74,
    0x42, 0x79, 0x00, 0xff, 0x02, 0x75, 0x42, 0x79, 0x00, 0xff, 0x02, 0x43,
    0x42, 0x79, 0x00, 0xff, 0x02, 0x4d, 0x4e, 0x75,
};

/* s212 F-015: crouch pose (C0) / stand-up (C1) cave stubs — assembled from
 * tools/s212-crouch-stubs.asm at org $034220 (verified vs assembler). The
 * crouch pose/stand-up handlers (B9EE/B848/BA04/B85E, BA12/D226) live above the
 * copy cut; the site table's CONT_OVERRIDE sites point the crouch continuations
 * here. C0 = frames $32/$33 -> in-cut A96A hold ($032ABC); C1 = frame $32 ->
 * in-cut B37E completion ($0334D0, ctx+$56=-1) so the crouch state exits to
 * idle on DOWN release. The 008778 release-compare is overridden to #C1. */
static const uint8_t s_coop2_crouch_c0[] = {
    0x30, 0x3c, 0x00, 0x32, 0x4e, 0xb9, 0x00, 0x00, 0x4b, 0x8c, 0x39, 0x7c,
    0x00, 0x00, 0x00, 0x4c, 0x4e, 0xb9, 0x00, 0x00, 0x49, 0xb0, 0x30, 0x3c,
    0x00, 0x33, 0x4e, 0xb9, 0x00, 0x00, 0x4b, 0x8c, 0x60, 0x00, 0xe8, 0x7a,
};
static const uint8_t s_coop2_crouch_c1[] = {
    0x30, 0x3c, 0x00, 0x32, 0x4e, 0xb9, 0x00, 0x00, 0x4b, 0x8c, 0x60, 0x00,
    0xf2, 0x74,
};

/* s214 F-018: rope-exit trampoline. The rope state's exit branch (bne $80A8)
 * targets below the cut; a 16-bit branch from the copy cannot reach it (the
 * ~$28000 distance wraps to $0380A8 => interpreter HALT, both players freeze).
 * $80A8 = jsr $3a14 (yield; resume := return addr) then falls into the coroutine
 * head. This replicates it for obj2: yield (resume := the jmp), then jmp the obj2
 * head copy ($030200). The site table redirects both below-cut rope-exit branches
 * (009BFC / 009EA4) here. Assembled-equivalent: jsr $3a14 ; jmp $030200. */
static const uint8_t s_coop2_rope_tramp[] = {
    0x4e, 0xb9, 0x00, 0x00, 0x3a, 0x14,  /* jsr $3a14 (yield) */
    0x4e, 0xf9, 0x00, 0x03, 0x02, 0x00,  /* jmp $030200 (obj2 coroutine head) */
};

/* s218 F-016: action-variant stubs, GENERATED by tools/s218-f016-stubs.py from
 * the US ROM (prefix copied verbatim, self-checked branch-free + P1-flag-free).
 * The strong-burp / fart-weak / strong-fart release handlers (B47E/B76C/B678)
 * read the P1-scoped flag FF0241 to pick the projectile spawn type, so they are
 * NOT object-generic and cannot run at their original addresses for obj2. Each
 * stub copies the handler's branch-free prefix (anims + effect staging + scroll)
 * byte-for-byte, replaces the FF0241 compare with obj2's privatized FF0243, then
 * JMP.L into the ORIGINAL branch bodies (object-generic past the compare; they
 * run at their original addresses and end at the B37E completion). The idle-sway
 * trampoline jmps the original idle fidget script C6B4 (object-generic); the
 * 00A558 tail branch is redirected to it (a 16-bit branch cannot reach C6B4 from
 * the copy — the s214 hazard class). Site CONT_OVERRIDE targets in the table. */
static const uint8_t s_coop2_idle_tramp[] = {
    0x4e, 0xf9, 0x00, 0x00, 0xc6, 0xb4,  /* jmp $00C6B4 (idle fidget) */
};
static const uint8_t s_coop2_f016_s3[] = {
    0x30, 0x3c, 0x00, 0x2f, 0x4e, 0xb9, 0x00, 0x00, 0x4b, 0x8c, 0x39, 0x7c,
    0x00, 0x02, 0x00, 0x4c, 0x4e, 0xb9, 0x00, 0x00, 0x49, 0xb0, 0x30, 0x3c,
    0x00, 0x30, 0x4e, 0xb9, 0x00, 0x00, 0x4b, 0x8c, 0x33, 0xfc, 0x00, 0x02,
    0x00, 0xff, 0x06, 0x7a, 0x33, 0xfc, 0x00, 0x02, 0x00, 0xff, 0x06, 0x7e,
    0x33, 0xfc, 0x00, 0x04, 0x00, 0xff, 0x06, 0x82, 0x33, 0xec, 0x00, 0x16,
    0x00, 0xff, 0x02, 0x7a, 0x33, 0xec, 0x00, 0x18, 0x00, 0xff, 0x02, 0x7c,
    0x0c, 0x39, 0x00, 0x01, 0x00, 0xff, 0x02, 0x41, 0x67, 0x06, 0x4e, 0xf9,
    0x00, 0x00, 0xb4, 0xd2, 0x4e, 0xf9, 0x00, 0x00, 0xb5, 0x1c,
};
static const uint8_t s_coop2_f016_s4[] = {
    0x30, 0x3c, 0x00, 0xe6, 0x4e, 0xb9, 0x00, 0x00, 0x4b, 0x8c, 0x33, 0xec,
    0x00, 0x16, 0x00, 0xff, 0x02, 0x7a, 0x33, 0xec, 0x00, 0x18, 0x00, 0xff,
    0x02, 0x7c, 0x0c, 0x39, 0x00, 0x01, 0x00, 0xff, 0x02, 0x41, 0x67, 0x06,
    0x4e, 0xf9, 0x00, 0x00, 0xb7, 0x92, 0x4e, 0xf9, 0x00, 0x00, 0xb7, 0xdc,
};
static const uint8_t s_coop2_f016_s5[] = {
    0x30, 0x3c, 0x00, 0xe6, 0x4e, 0xb9, 0x00, 0x00, 0x4b, 0x8c, 0x33, 0xfc,
    0x00, 0x02, 0x00, 0xff, 0x06, 0x7a, 0x33, 0xfc, 0x00, 0x02, 0x00, 0xff,
    0x06, 0x7e, 0x33, 0xfc, 0x00, 0x04, 0x00, 0xff, 0x06, 0x82, 0x33, 0xec,
    0x00, 0x16, 0x00, 0xff, 0x02, 0x7a, 0x33, 0xec, 0x00, 0x18, 0x00, 0xff,
    0x02, 0x7c, 0x0c, 0x39, 0x00, 0x01, 0x00, 0xff, 0x02, 0x41, 0x67, 0x06,
    0x4e, 0xf9, 0x00, 0x00, 0xb6, 0xb6, 0x4e, 0xf9, 0x00, 0x00, 0xb7, 0x00,
};

/* s221 F-017B SHARED HEALTH (P1 = health avatar). Assembled from
 * tools/s221-coop2-health.asm at org $034368 (s163-asm68k.py; capstone-verified
 * branch targets). h1/h2/h3 replace the 6-byte `lea $FF225A,a0` at 0036BA/F4/744
 * with a JMP here and RE-IMPLEMENT the whole hit routine: the original reloads the
 * target from the slot table right after the lea, so a stub that only sets a0 and
 * returns to entry+6 would be overwritten; JMP (not JSR) leaves the caller's return
 * address on top so RTS returns to the caller. Discriminator = target resume PC
 * ctx+4 in [030200,0334E0) (obj2 cave copy). On obj2, damage + P1 invuln/flinch
 * (FF0248/FF0266) flip to P1 (FF1A0E, pool ctx+0x30=FF1A3E); geometry stays on the
 * contacted object; the std path is byte-faithful so P1 damage is unchanged.
 * hz_a024/hzd_fatal are the site-table BRA.W targets for the in-cut obj2 hurt/death
 * entries (00A024/00A03A -> hz_a024, 00A0EA/00A156 -> hzd_fatal): drain the shared
 * pool + set P1's flinch flag, then JMP the obj2 head so obj2 keeps acting. */
static const uint8_t s_coop2_health[] = {
    0x41, 0xf9, 0x00, 0xff, 0x22, 0x5a, 0x34, 0x2c, 0x00, 0x0a, 0x30, 0x70,
    0x20, 0x00, 0xd1, 0xfc, 0x00, 0xff, 0x00, 0x00, 0x24, 0x28, 0x00, 0x04,
    0x0c, 0x82, 0x00, 0x03, 0x02, 0x00, 0x6d, 0x10, 0x0c, 0x82, 0x00, 0x03,
    0x34, 0xe0, 0x6c, 0x08, 0x41, 0xf9, 0x00, 0xff, 0x1a, 0x0e, 0x60, 0x06,
    0x34, 0x2c, 0x00, 0x0a, 0x66, 0x10, 0x4a, 0x79, 0x00, 0xff, 0x02, 0x48,
    0x66, 0x14, 0x33, 0xfc, 0x00, 0x01, 0x00, 0xff, 0x02, 0x66, 0x91, 0x68,
    0x00, 0x30, 0x6a, 0x06, 0x31, 0x7c, 0x00, 0x00, 0x00, 0x30, 0x4e, 0x75,
    0x41, 0xf9, 0x00, 0xff, 0x22, 0x5a, 0x34, 0x2c, 0x00, 0x0a, 0x30, 0x70,
    0x20, 0x00, 0xd1, 0xfc, 0x00, 0xff, 0x00, 0x00, 0x32, 0x2c, 0x00, 0x18,
    0x06, 0x41, 0x00, 0x08, 0xb2, 0x68, 0x00, 0x26, 0x6e, 0x40, 0x24, 0x28,
    0x00, 0x04, 0x0c, 0x82, 0x00, 0x03, 0x02, 0x00, 0x6d, 0x10, 0x0c, 0x82,
    0x00, 0x03, 0x34, 0xe0, 0x6c, 0x08, 0x41, 0xf9, 0x00, 0xff, 0x1a, 0x0e,
    0x60, 0x08, 0x32, 0x08, 0x0c, 0x41, 0x1a, 0x0e, 0x66, 0x10, 0x4a, 0x79,
    0x00, 0xff, 0x02, 0x48, 0x66, 0x14, 0x33, 0xfc, 0x00, 0x01, 0x00, 0xff,
    0x02, 0x66, 0x91, 0x68, 0x00, 0x30, 0x6a, 0x06, 0x31, 0x7c, 0x00, 0x00,
    0x00, 0x30, 0x4e, 0x75, 0x41, 0xf9, 0x00, 0xff, 0x22, 0x5a, 0x34, 0x2c,
    0x00, 0x0a, 0x30, 0x70, 0x20, 0x00, 0xd1, 0xfc, 0x00, 0xff, 0x00, 0x00,
    0x32, 0x2c, 0x00, 0x18, 0xb2, 0x68, 0x00, 0x26, 0x6e, 0x40, 0x24, 0x28,
    0x00, 0x04, 0x0c, 0x82, 0x00, 0x03, 0x02, 0x00, 0x6d, 0x10, 0x0c, 0x82,
    0x00, 0x03, 0x34, 0xe0, 0x6c, 0x08, 0x41, 0xf9, 0x00, 0xff, 0x1a, 0x0e,
    0x60, 0x08, 0x32, 0x08, 0x0c, 0x41, 0x1a, 0x0e, 0x66, 0x10, 0x4a, 0x79,
    0x00, 0xff, 0x02, 0x48, 0x66, 0x14, 0x33, 0xfc, 0x00, 0x01, 0x00, 0xff,
    0x02, 0x66, 0x91, 0x68, 0x00, 0x30, 0x6a, 0x06, 0x31, 0x7c, 0x00, 0x00,
    0x00, 0x30, 0x4e, 0x75, 0x4a, 0x79, 0x00, 0xff, 0x02, 0x48, 0x66, 0x32,
    0x30, 0x3c, 0x00, 0x32, 0x4e, 0xb9, 0x00, 0x00, 0x42, 0xf6, 0x4a, 0x40,
    0x66, 0x14, 0x04, 0x79, 0x00, 0x01, 0x00, 0xff, 0x1a, 0x3e, 0x6a, 0x12,
    0x33, 0xfc, 0x00, 0x00, 0x00, 0xff, 0x1a, 0x3e, 0x60, 0x08, 0x33, 0xfc,
    0x00, 0x00, 0x00, 0xff, 0x1a, 0x3e, 0x33, 0xfc, 0x00, 0x01, 0x00, 0xff,
    0x02, 0x66, 0x4e, 0xf9, 0x00, 0x03, 0x02, 0x00, 0x33, 0xfc, 0x00, 0x00,
    0x00, 0xff, 0x1a, 0x3e, 0x33, 0xfc, 0x00, 0x01, 0x00, 0xff, 0x02, 0x66,
    0x4e, 0xf9, 0x00, 0x03, 0x02, 0x00,
};

/* s233 F-017 C2 + F-027 STOMP-BREAKABLE + F-028 STOMP-ENEMY (one mechanism).
 * Assembled from tools/s233-coop2-stomp.asm at org $034500 (s163-asm68k.py;
 * capstone-verified branch targets). The site table BRA.Ws the obj2 COPY of the
 * kept-original numeric guard 009382 (cmpi.l #$CC72,$48 ; bgt 93A4) here. obj2's
 * airborne resume is a cave copy (A97A+delta=032ACC etc.), numerically > CC72, so
 * the original guard always diverted obj2 past the stomp/bounce/pad continuation
 * 009396 (restored to the object-generic CCCA handler). A plain threshold shift to
 * CC72+delta would be UNSAFE (restored-original handlers CD4E/CD7E/CEF8/CF70/D202
 * are > CC72 but < 034DC4 and would wrongly pass). This stub normalizes ONLY cave-
 * copy resumes ([030200,0334E0) minus delta) to original space, compares > CC72
 * (exactly P1's semantics for every resume), and tail-JMPs to the copy continue
 * (0314E0 = 00938E+delta) or skip (0314F6 = 0093A4+delta). P1 keeps the original
 * 009382/009396; OFF installs nothing.
 * s235 FIX: scratch register is D1 (NOT D0). D0 carries the 009378 query result
 * needed by 009394 bclr D0,(a4); D1 preserves it with no push/pop. The CMPI.L
 * #$CC72,D1 is IMMEDIATELY followed by BGT — the s233 first version restored D0
 * via move.l (a7)+,d0 BETWEEN cmpi and bgt, which disturbed the condition codes
 * the branch reads, so bgt was wrongly TAKEN (skip) even for normalized resumes
 * < CC72 (measured: stub marker AB3C/AA2A < CC72 yet obj2 skipped; NOP-ing bgt
 * made obj2 stomp). D1 is scratch after the query (continue/skip use D0). */
static const uint8_t s_coop2_stomp_guard[] = {
    0x22, 0x2c, 0x00, 0x48, 0x0c, 0x81, 0x00, 0x03, 0x02, 0x00, 0x6d, 0x0e,
    0x0c, 0x81, 0x00, 0x03, 0x34, 0xe0, 0x6c, 0x06, 0x04, 0x81, 0x00, 0x02,
    0x81, 0x52, 0x0c, 0x81, 0x00, 0x00, 0xcc, 0x72, 0x6e, 0x06, 0x4e, 0xf9,
    0x00, 0x03, 0x14, 0xe0, 0x4e, 0xf9, 0x00, 0x03, 0x14, 0xf6,
};

/* s235 F-027/F-028/C2: normalizing airborne handler-reassign guard (009310).
 * Assembled from tools/s235-coop2-airborne.asm at org $034540. The site table BRA.Ws
 * the obj2 copy of 009310 (cmpi.l #A97A,$48 ; bgt 934C) here. s218 CONT_SHIFT'd the
 * threshold to $032ACC for cave resumes, but the s233 ORIGINAL CCCA restore
 * ($0000CCCA < $032ACC) wrongly fell through to the A97A/AACE re-assign (009326/
 * 00933E), overwriting CCCA before the dispatcher ran it => obj2 never bounced.
 * This stub normalizes cave resumes ([030200,0334E0) minus delta) then compares
 * #A97A (D1 scratch, cmpi immediately before bgt — the s235 CCR lesson), tail-JMPs
 * to the copy fall-through (03146E = 00931C+delta, re-assign) or bgt target
 * (03149E = 00934C+delta, skip). P1 keeps the original 009310; OFF installs nothing. */
static const uint8_t s_coop2_airborne_guard[] = {
    0x22, 0x2c, 0x00, 0x48, 0x0c, 0x81, 0x00, 0x03, 0x02, 0x00, 0x6d, 0x0e,
    0x0c, 0x81, 0x00, 0x03, 0x34, 0xe0, 0x6c, 0x06, 0x04, 0x81, 0x00, 0x02,
    0x81, 0x52, 0x0c, 0x81, 0x00, 0x00, 0xa9, 0x7a, 0x6e, 0x06, 0x4e, 0xf9,
    0x00, 0x03, 0x14, 0x6e, 0x4e, 0xf9, 0x00, 0x03, 0x14, 0x9e,
};

static int s_installed;

int boogerman_coop2_active(void) {
    static int s_env = -1;
    if (s_env < 0) s_env = getenv("GENESIS_COOP2") ? 1 : 0;
    /* s222: coop2 is THE co-op mode — armed by the launcher CO-OP toggle
     * ([coop] mode=1) or the GENESIS_COOP2 env override (probes/battery).
     * The legacy host companion (boogerman_coop.c) is retired. coop_mode is
     * read live (the launcher sets it before boot); only the env is cached. */
    return (g_app_config.coop_mode == 1 || s_env) && !g_genesis_pal;
}

/* s228 F-025 far-distance safety guard arming. ON for launcher co-op play
 * ([coop] mode=1, the config gate); env-armed probes/battery (GENESIS_COOP2=1,
 * coop_mode=0) stay INERT unless GENESIS_COOP2_TELEPORT=1 explicitly arms them.
 * GENESIS_COOP2_TELEPORT=0 forces OFF (probe isolation: the s221/s222 fatal-
 * hazard staging places obj2 >1.5 screens from P1 on purpose). Cached once. */
static int boogerman_coop2_teleport_armed(void) {
    static int s_armed = -1;
    if (s_armed < 0) {
        const char *e = getenv("GENESIS_COOP2_TELEPORT");
        if (e) s_armed = (e[0] != '0');
        else   s_armed = (g_app_config.coop_mode == 1);
    }
    return s_armed;
}

void boogerman_coop2_install(void) {
    if (s_installed) return;
    if (!boogerman_coop2_active()) return;

    /* 1. copy the cut into the cave. */
    const uint32_t copy_size = COOP2_CUT_END - COOP2_CUT_SRC;
    for (uint32_t i = 0; i < copy_size; i++)
        g_rom[COOP2_COPY_ORG + i] = g_rom[COOP2_CUT_SRC + i];

    /* 2. apply the generated site table; self-check every written byte
     * (mismatch => abort BEFORE the patch: the copy stays inert data and the
     * guest runs unmodified). */
    int bad = 0;
    for (unsigned s = 0; s < COOP2_SITE_COUNT; s++) {
        const coop2_site *st = &s_coop2_sites[s];
        if (st->origAddr < COOP2_CUT_SRC || st->origAddr >= COOP2_CUT_END) {
            fprintf(stderr, "[COOP2] ABORT site %u origAddr %06X outside cut\n",
                    s, st->origAddr);
            return;
        }
        uint32_t dst = COOP2_COPY_ORG + (st->origAddr - COOP2_CUT_SRC) + st->byteOff;
        for (int i = 0; i < st->newLen; i++) g_rom[dst + i] = st->newBytes[i];
        for (int i = 0; i < st->newLen; i++) {
            if (g_rom[dst + i] != st->newBytes[i]) {
                if (bad < 8)
                    fprintf(stderr, "[COOP2] SITE MISMATCH site %u @copy+%06X "
                            "(orig %06X+%u) want %02X got %02X\n",
                            s, dst - COOP2_COPY_ORG, st->origAddr, st->byteOff,
                            st->newBytes[i], g_rom[dst + i]);
                bad++;
            }
        }
    }
    if (bad) {
        fprintf(stderr, "[COOP2] ABORT — %d site mismatches; no patch\n", bad);
        return;
    }

    /* 3. residual scan: every rewritten SOURCE operand must be gone from the
     * copy (a hit = a generator classification miss; warn, do not abort —
     * the site self-check above is the correctness gate). */
    /* s220 F-017: FF0240/FF0241 are now SHARED abilities (un-privatized), so
     * they legitimately remain in the copy — removed from the residual list. */
    static const uint8_t residual[7][3] = {
        {0xff,0x05,0x02}, {0xff,0x02,0x66}, {0xff,0x02,0x48}, {0xff,0x02,0x4a},
        {0xff,0x02,0x6c}, {0xff,0x02,0x6e}, {0xff,0x02,0x68},
    };
    int res = 0;
    for (uint32_t i = 0; i + 2 < copy_size; i++)
        for (int r = 0; r < 7; r++)
            if (g_rom[COOP2_COPY_ORG + i] == residual[r][0] &&
                g_rom[COOP2_COPY_ORG + i + 1] == residual[r][1] &&
                g_rom[COOP2_COPY_ORG + i + 2] == residual[r][2]) {
                if (res < 8)
                    fprintf(stderr, "[COOP2] RESIDUAL FF%02X%02X @copy+%06X\n",
                            residual[r][1], residual[r][2], i);
                res++;
            }
    if (res)
        fprintf(stderr, "[COOP2] WARN %d residual source operands (generator miss?)\n", res);

    /* s192 F-014 bisect knob (inert default): obj2 still spawns (create runs,
     * row entry + descriptors allocated, builder renders it) but its coroutine
     * entry is an RTS, so NO player logic/uploader executes. Separates
     * "create/builder side-effect" from "copy execution" for the BG corruption. */
    if (getenv("GENESIS_COOP2_NODISPATCH")) {
        g_rom[COOP2_COPY_ORG]     = 0x4E;
        g_rom[COOP2_COPY_ORG + 1] = 0x75;   /* RTS */
    }

    /* s198 F-014 durable fix (inert default): trampoline at the upload enqueue
     * $004C80 (move.w $52(a4),d3 + move.l a0,d0 = 6 bytes) -> cave stub. For
     * obj2 (ctx+$48 handler ptr inside the cave copy range) substitute a
     * PRIVATE bank (+3E) + upload dest (d3); for P1 pass $52 through unchanged.
     * Executes the displaced move.l a0,d0 then RTS. Stops the plane-B DMA
     * durably (survives the $002E9C ctx-clear) without touching P1. */
    if (getenv("GENESIS_COOP2_ENQFIX")) {
        /* s202: CMPI.L on D0 (CMPA.L #imm,An unimplemented in FORCE_INTERP =>
         * s198 crash). tools/s202-enqconst.asm @ $034140. */
        static const uint8_t enq_stub[] = {
            0x2F, 0x00,                         /* move.l d0,-(a7)           */
            0x20, 0x2C, 0x00, 0x48,             /* move.l (48,a4),d0         */
            0x0C, 0x80, 0x00, 0x03, 0x02, 0x00, /* cmpi.l #030200,d0         */
            0x6D, 0x14,                         /* blt.s p1                  */
            0x0C, 0x80, 0x00, 0x03, 0x34, 0xE0, /* cmpi.l #0334E0,d0         */
            0x6C, 0x0C,                         /* bge.s p1                  */
            0x39, 0x7C, 0x01, 0xB1, 0x00, 0x3E, /* move.w #$1B1,(3E,a4)      */
            0x36, 0x3C, 0xB6, 0x20,             /* move.w #$B620,d3          */
            0x60, 0x04,                         /* bra.s out                 */
            0x36, 0x2C, 0x00, 0x52,             /* p1: move.w (52,a4),d3     */
            0x20, 0x08,                         /* out: move.l a0,d0         */
            0x58, 0x8F,                         /* addq.l #4,a7              */
            0x4E, 0x75                          /* rts                       */
        };
        /* s202: slot moved $03FBB4 -> $034140 (coop2 stub gap). $03FBB4 crashed
         * (s198) while $034140 did not (s201) => $03FBB4 owned by another
         * feature at runtime. Constants $1B1/$B620 sit in the verified-free
         * VRAM region $0B000-$0B800 (s202 VRAM map), separated from P1 $A620. */
        for (unsigned i = 0; i < sizeof(enq_stub); i++)
            g_rom[0x034160 + i] = enq_stub[i];   /* s210: stub grew to 330B ($03414A); slot moved off it */
        static const uint8_t enq_patch[6] = { 0x4E, 0xB9, 0x00, 0x03, 0x41, 0x60 };
        for (int i = 0; i < 6; i++) g_rom[0x004C80 + i] = enq_patch[i];
        fprintf(stderr, "[COOP2-ENQFIX] enqueue trampoline @034160, patch @004C80\n");
    }

    /* s199 F-014 durable fix option (b) (inert default): hook the generic
     * ctx-clear RETURN at $002EA2 (MOVEM.L (A7)+,D0-D7/A0-A3 ; RTS = 6 bytes)
     * -> cave stub (tools/s199-clearhook.asm, org $03FBB4). Reproduces the
     * displaced MOVEM, then ONLY for obj2 (ctx+$48 in cave range) assigns a
     * private bank (+3E) + upload dest (+52) right after the clear, before the
     * handler uploads. Avoids the s198 enqueue trampoline (which crashed). */
    if (getenv("GENESIS_COOP2_CLEARHOOK")) {
        /* s203: tools/s203-clearhook.asm @ $03FBB4. At clear return a4=block
         * start; recover ctx via the RESUME PC (ctx+4, always cave for obj2):
         * (a4-$3A) [block=ctx+3E] or (a4+4) [block=ctx]. s207: the +48 handler
         * ptr self-chains to original ROM on some states, so the s203 handler
         * discriminator missed clears (+52 stayed 0 => BG grid); resume is
         * stable. On obj2 match assign private bank/dest. */
        static const uint8_t clearhook[] = {
            0x58, 0x8F,                         /* addq.l #4,a7 — drop the JSR
                                                 * return addr BEFORE the movem:
                                                 * it sits ON TOP of the saved
                                                 * regs, so restoring first would
                                                 * load shifted garbage into
                                                 * d0-d7/a0-a3 (s206: clobbered
                                                 * a1 -> create template 0 ->
                                                 * link 0 freeze + garbage-PC HALT) */
            0x4C, 0xDF, 0x0F, 0xFF,             /* movem.l (a7)+,d0-d7/a0-a3 */
            0x2F, 0x00,                         /* move.l d0,-(a7)           */
            0x20, 0x2C, 0xFF, 0xC6,             /* move.l (-0x3A,a4),d0      */
            0x0C, 0x80, 0x00, 0x03, 0x02, 0x00, /* cmpi.l #030200,d0         */
            0x6D, 0x14,                         /* blt.s c2                  */
            0x0C, 0x80, 0x00, 0x03, 0x34, 0xE0, /* cmpi.l #0334E0,d0         */
            0x6C, 0x0C,                         /* bge.s c2                  */
            0x38, 0xBC, 0x01, 0xB1,             /* move.w #$1B1,(a4)         */
            0x39, 0x7C, 0xB6, 0x20, 0x00, 0x14, /* move.w #$B620,(0x14,a4)   */
            0x60, 0x20,                         /* bra.s out                 */
            0x20, 0x2C, 0x00, 0x04,             /* c2: move.l (0x04,a4),d0   */
            0x0C, 0x80, 0x00, 0x03, 0x02, 0x00, /* cmpi.l #030200,d0         */
            0x6D, 0x14,                         /* blt.s out                 */
            0x0C, 0x80, 0x00, 0x03, 0x34, 0xE0, /* cmpi.l #0334E0,d0         */
            0x6C, 0x0C,                         /* bge.s out                 */
            0x39, 0x7C, 0x01, 0xB1, 0x00, 0x3E, /* move.w #$1B1,(0x3E,a4)    */
            0x39, 0x7C, 0xB6, 0x20, 0x00, 0x52, /* move.w #$B620,(0x52,a4)   */
            0x20, 0x1F,                         /* out: move.l (a7)+,d0      */
            0x4E, 0x75                          /* rts -> original caller    */
        };
        for (unsigned i = 0; i < sizeof(clearhook); i++)
            g_rom[0x03FBB4 + i] = clearhook[i];
        static const uint8_t ch_patch[6] = { 0x4E, 0xB9, 0x00, 0x03, 0xFB, 0xB4 };
        for (int i = 0; i < 6; i++) g_rom[0x002EA2 + i] = ch_patch[i];
        fprintf(stderr, "[COOP2-CLEARHOOK] clear-return hook @03FBB4, patch @002EA2\n");
    }

    /* s201 F-014 durable fix (inert default): at the upload enqueue $004C80,
     * for obj2 with bank +3E==0 (zeroed by the generic ctx-clear) invoke the
     * GUEST's own object-generic bank allocator $3208 (a4=ctx) => allocates the
     * next free slot (private bank) + sets +4E/+3E/+52; then d3=+52. P1
     * passthrough. Stub = tools/s201-enqalloc.asm @ $034140 (coop2 stub gap).
     * Runs after the clear, before the DMA => durable private dest. */
    if (getenv("GENESIS_COOP2_ENQALLOC")) {
        static const uint8_t enqalloc[] = {
            0x2F, 0x00,                         /* move.l d0,-(a7)           */
            0x20, 0x2C, 0x00, 0x48,             /* move.l (48,a4),d0         */
            0x0C, 0x80, 0x00, 0x03, 0x02, 0x00, /* cmpi.l #030200,d0         */
            0x6D, 0x22,                         /* blt.s p1                  */
            0x0C, 0x80, 0x00, 0x03, 0x34, 0xE0, /* cmpi.l #0334E0,d0         */
            0x6C, 0x1A,                         /* bge.s p1                  */
            0x4A, 0x6C, 0x00, 0x3E,             /* tst.w (3E,a4)             */
            0x66, 0x0E,                         /* bne.s havebank            */
            0x48, 0xE7, 0xFF, 0xF0,             /* movem.l d0-d7/a0-a3,-(a7) */
            0x4E, 0xB9, 0x00, 0x00, 0x32, 0x08, /* jsr $3208 (guest alloc)   */
            0x4C, 0xDF, 0x0F, 0xFF,             /* movem.l (a7)+,d0-d7/a0-a3 */
            0x36, 0x2C, 0x00, 0x52,             /* havebank: move.w (52,a4),d3*/
            0x60, 0x04,                         /* bra.s out                 */
            0x36, 0x2C, 0x00, 0x52,             /* p1: move.w (52,a4),d3     */
            0x20, 0x08,                         /* out: move.l a0,d0         */
            0x58, 0x8F,                         /* addq.l #4,a7              */
            0x4E, 0x75                          /* rts                       */
        };
        for (unsigned i = 0; i < sizeof(enqalloc); i++)
            g_rom[0x034160 + i] = enqalloc[i];   /* s210: slot moved off the 330B stub */
        static const uint8_t ea_patch[6] = { 0x4E, 0xB9, 0x00, 0x03, 0x41, 0x60 };
        for (int i = 0; i < 6; i++) g_rom[0x004C80 + i] = ea_patch[i];
        fprintf(stderr, "[COOP2-ENQALLOC] enqueue-alloc stub @034160, patch @004C80\n");
    }

    /* 4. stub + spawn data words + patch $000776: JSR stub ; NOP (the stub
     * reproduces both displaced calls and RTSes to the NOP, falling through
     * to the original $00077E — legacy coop trampoline contract). */
    for (unsigned i = 0; i < sizeof(s_coop2_stub); i++)
        g_rom[COOP2_STUB_ORG + i] = s_coop2_stub[i];
    /* s212 F-015: crouch pose/stand-up stubs (site CONT_OVERRIDE targets). */
    for (unsigned i = 0; i < sizeof(s_coop2_crouch_c0); i++)
        g_rom[COOP2_CROUCH_C0 + i] = s_coop2_crouch_c0[i];
    for (unsigned i = 0; i < sizeof(s_coop2_crouch_c1); i++)
        g_rom[COOP2_CROUCH_C1 + i] = s_coop2_crouch_c1[i];
    /* s214 F-018: rope-exit trampoline (site BRANCH_SHIFT redirect target). */
    for (unsigned i = 0; i < sizeof(s_coop2_rope_tramp); i++)
        g_rom[COOP2_ROPE_TRAMP + i] = s_coop2_rope_tramp[i];
    /* s218 F-016: idle-sway trampoline + release-handler stubs (CONT_OVERRIDE
     * targets). Prefix bytes are ROM-verbatim (tools/s218-f016-stubs.py). */
    for (unsigned i = 0; i < sizeof(s_coop2_idle_tramp); i++)
        g_rom[COOP2_IDLE_TRAMP + i] = s_coop2_idle_tramp[i];
    for (unsigned i = 0; i < sizeof(s_coop2_f016_s3); i++)
        g_rom[COOP2_F016_S3 + i] = s_coop2_f016_s3[i];
    for (unsigned i = 0; i < sizeof(s_coop2_f016_s4); i++)
        g_rom[COOP2_F016_S4 + i] = s_coop2_f016_s4[i];
    for (unsigned i = 0; i < sizeof(s_coop2_f016_s5); i++)
        g_rom[COOP2_F016_S5 + i] = s_coop2_f016_s5[i];
    /* s221 F-017B SHARED HEALTH (P1 = health avatar). Stub block + the three
     * hit-routine entry JMPs (below-cut => install writes, not site table). The
     * stubs redirect obj2-target damage to P1's pool FF1A3E + P1 invuln/flinch;
     * obj2 keeps acting. In-cut obj2 hurt/death guards are site-table BRA.W rows
     * (00A024/00A03A/00A0EA/00A156) targeting hz_a024/hzd_fatal in this block. */
    for (unsigned i = 0; i < sizeof(s_coop2_health); i++)
        g_rom[COOP2_HEALTH_ORG + i] = s_coop2_health[i];
    /* s233 C2/F-027/F-028: normalizing stomp/bounce/pad guard stub. The site table
     * BRA.Ws the obj2 copy of 009382 here (CONT_OVERRIDE braCopy); P1 untouched. */
    for (unsigned i = 0; i < sizeof(s_coop2_stomp_guard); i++)
        g_rom[COOP2_STOMP_GUARD + i] = s_coop2_stomp_guard[i];
    /* s235: normalizing airborne handler-reassign guard (009310). The site table
     * BRA.Ws the obj2 copy of 009310 here (CONT_OVERRIDE braCopy); P1 untouched. */
    for (unsigned i = 0; i < sizeof(s_coop2_airborne_guard); i++)
        g_rom[COOP2_AIRBORNE_GUARD + i] = s_coop2_airborne_guard[i];
    static const uint8_t hit_jmp[3][6] = {
        {0x4E,0xF9,0x00,0x03,0x43,0x68},   /* 0036BA -> h1 (jmp $034368) */
        {0x4E,0xF9,0x00,0x03,0x43,0xBC},   /* 0036F4 -> h2 (jmp $0343BC) */
        {0x4E,0xF9,0x00,0x03,0x44,0x20},   /* 003744 -> h3 (jmp $034420) */
    };
    static const uint32_t hit_entry[3] = {0x0036BAu, 0x0036F4u, 0x003744u};
    for (int h = 0; h < 3; h++)
        for (int i = 0; i < 6; i++)
            g_rom[hit_entry[h] + i] = hit_jmp[h][i];
    /* Bigger co-op start (install-time immediates => co-op-only; OFF untouched):
     * P1 init 2->4 (007FDA), extra-cape reinit 3->5 (007FEC), extra-cape item
     * threshold 2->4 (00368A) / below-threshold 2->4 (003696) / at-above 3->5
     * (0036A2). Cape/HUD has no distinct tier above the 3-hit visual (worker
     * caveat); the 4th/5th hit are functional but not separately drawn. */
    g_rom[0x007FDA] = 0x00; g_rom[0x007FDB] = 0x04;
    g_rom[0x007FEC] = 0x00; g_rom[0x007FED] = 0x05;
    g_rom[0x00368A] = 0x00; g_rom[0x00368B] = 0x04;
    g_rom[0x003696] = 0x00; g_rom[0x003697] = 0x04;
    g_rom[0x0036A2] = 0x00; g_rom[0x0036A3] = 0x05;
    /* The level-load health reinit (007FD8) runs BEFORE coop2 installs (~120
     * stable frames in), so the immediate patch alone only affects respawn /
     * next-level reinits. Seed the shared pool to the bigger co-op start now. */
    glue_poke16(0x00FF1A3E, 0x0004);
    uint16_t sx = (uint16_t)(glue_peek16(0x00FF0A58) + 0x18);  /* P1 X + 24px */
    uint16_t sy = (uint16_t)(glue_peek16(0x00FF0A5A) - 0x20);  /* 32px above P1 */
    const char *e;
    if ((e = getenv("GENESIS_COOP2_SPAWN_X"))) sx = (uint16_t)strtol(e, NULL, 16);
    if ((e = getenv("GENESIS_COOP2_SPAWN_Y"))) sy = (uint16_t)strtol(e, NULL, 16);
    g_rom[COOP2_SPAWN_XW]     = (uint8_t)(sx >> 8);
    g_rom[COOP2_SPAWN_XW + 1] = (uint8_t)(sx & 0xFF);
    g_rom[COOP2_SPAWN_YW]     = (uint8_t)(sy >> 8);
    g_rom[COOP2_SPAWN_YW + 1] = (uint8_t)(sy & 0xFF);
    static const uint8_t patch[8] = {
        0x4E, 0xB9, 0x00, 0x03, 0x40, 0x00, 0x4E, 0x71
    };
    /* s191 F-014 bisect knob (inert default): write the cave copy/stub but leave
     * $000776 unpatched, so obj2 never spawns/runs. Isolates "cave ROM overwrite
     * corrupts a BG DMA source" from "running obj2 corrupts BG". */
    if (!getenv("GENESIS_COOP2_NOPATCH"))
        for (int i = 0; i < 8; i++) g_rom[COOP2_PATCH_PC + i] = patch[i];

    s_installed = 1;
    /* s191 F-014 symptom 1: the s161 legacy master gate forces the P2 device
     * NONE whenever [coop] mode=0 — which is exactly the mode coop2 requires
     * (legacy OFF). Result: P2 keys never reached FF0504 (the user's replay
     * shows pad1=0 for all 7874 frames) and obj2 stood unresponsive. The input
     * sampler reads g_input_map.p[].device live each frame, so arm P2 here at
     * install (host-side only; no settings.ini / launcher-UI write). Keyboard
     * always works; gamepad pads are opened at init for logical_players=2. */
    if (g_input_map.p[1].device == INPUT_DEV_NONE)
        g_input_map.p[1].device = INPUT_DEV_KEYBOARD | INPUT_DEV_GAMEPAD;
    fprintf(stderr,
            "[COOP2] copy %06X..%06X -> %06X (%u bytes, %u sites, %d residual), "
            "stub @ %06X, spawn X=%04X Y=%04X, patch @ %06X, p2dev=%d\n",
            COOP2_CUT_SRC, COOP2_CUT_END, COOP2_COPY_ORG, copy_size,
            (unsigned)COOP2_SITE_COUNT, res, COOP2_STUB_ORG, sx, sy,
            COOP2_PATCH_PC, g_input_map.p[1].device);
}

/* s230 F-030: the FULL field-gameplay mode set. The password table (ROM 005EC4,
 * s152/s158) lists 25 level resume points; sewers $24 is the toilet sub-level.
 * Pre-s230 the stub + host gated on $10/$24 only => obj2 absent at Level 2+
 * (L2 gameplay = $11, s96 RE). The host publishes the decision to the stub via
 * COOP2_FIELD_FLAG each frame; the stub TSTs it (no hardcoded mode set). */
static const uint8_t s_field_modes[] = {
    0x06, 0x07, 0x08, 0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E, 0x10, 0x11, 0x12,
    0x13, 0x15, 0x16, 0x18, 0x19, 0x1B, 0x1C, 0x1D, 0x1E, 0x20, 0x21, 0x22,
    0x23, 0x24
};
static int boogerman_coop2_field_mode(uint16_t mode) {
    for (unsigned i = 0; i < sizeof(s_field_modes); i++)
        if (s_field_modes[i] == mode) return 1;
    return 0;
}

void boogerman_coop2_frame(void) {
    uint16_t mode = glue_peek16(0x00FF0244) & 0x00FF;
    int gameplay = boogerman_coop2_field_mode(mode);
    static int s_stable;
    s_stable = gameplay ? s_stable + 1 : 0;
    if (!s_installed) {
        /* s163 lesson: spawn only into a SETTLED arena (level-commit churn +
         * the field-entry arena wipe would re-init/kill a freshly carved ctx). */
        if (s_stable < 120) return;
        boogerman_coop2_install();
        if (!s_installed) return;
    }
    /* s230 F-030: publish the field-mode decision to the stub EVERY frame (the
     * $000776 hook runs immediately before the stub's spawn scan). The stub TSTs
     * $034204 instead of hardcoding $10/$24, so obj2 spawns in all field levels.
     * Written even when !gameplay (flag=0) so menus/cutscenes never spawn obj2. */
    g_rom[COOP2_FIELD_FLAG]     = 0x00;
    g_rom[COOP2_FIELD_FLAG + 1] = (uint8_t)(gameplay ? 0x01 : 0x00);
    if (!gameplay) return;

    /* s228 F-025: track P1's LIVE position into the stub's spawn words so ANY
     * post-transition re-create lands obj2 beside P1. The stub reads $034200/02
     * at create ($002CDA, D7=FFFF); pre-s228 the host poked them ONLY at install,
     * so a RETURN transition re-created obj2 at the frozen install words (level
     * default start) while P1 re-spawned at the transition return point => obj2
     * ~4832px off-screen (s225 proven). This hook runs at $000776 immediately
     * BEFORE the stub's spawn scan, and FF1A5C!=0 is the stub's own create gate
     * (P1 frame-table ready => P1 wx/wy already written by create), so the words
     * are fresh before every re-create — race-free. Runs even when obj2 is LOST
     * (below). Env SPAWN_X/Y overrides keep their staged geometry (probes). */
    static int s_spawn_override = -1;
    if (s_spawn_override < 0)
        s_spawn_override = (getenv("GENESIS_COOP2_SPAWN_X") ||
                            getenv("GENESIS_COOP2_SPAWN_Y")) ? 1 : 0;
    if (!s_spawn_override && glue_peek32(0x00FF1A5C) != 0) {
        uint16_t sx = (uint16_t)(glue_peek16(0x00FF1A24) + 0x18);  /* P1 X + 24px */
        uint16_t sy = (uint16_t)(glue_peek16(0x00FF1A26) - 0x20);  /* 32px above P1 */
        g_rom[COOP2_SPAWN_XW]     = (uint8_t)(sx >> 8);
        g_rom[COOP2_SPAWN_XW + 1] = (uint8_t)(sx & 0xFF);
        g_rom[COOP2_SPAWN_YW]     = (uint8_t)(sy >> 8);
        g_rom[COOP2_SPAWN_YW + 1] = (uint8_t)(sy & 0xFF);
    }

    /* Locate obj2 by its cave resume PC (unique: P1 resumes live in the
     * original cluster, the legacy companion's are below the copy range).
     * s223 F-023: while obj2 runs an ORIGINAL ROM handler (s216-restored rope
     * handlers, s223 door handlers) its resume leaves the cave — fall back to
     * the stub-set type 5 + dispatch idx $50 so markers/row upkeep/guard stay
     * live (the cave-only scan also let the stub spawn an invisible duplicate). */
    uint32_t a = COOP2_ARENA, ctx = 0;
    int n_obj2 = 0;
    while (a < COOP2_ARENA_END) {
        uint16_t link = glue_peek16(a);
        if (!(link & 0x8000)) {
            uint32_t resume = glue_peek32(a + 4);
            int is_obj2 = (resume >= COOP2_COPY_ORG && resume < COOP2_COPY_END) ||
                          (glue_peek16(a + 2) == 5 && glue_peek16(a + 0x14) == 0x50);
            if (is_obj2) { if (!ctx) ctx = a; n_obj2++; }
        }
        uint16_t step = link & 0x7FFF;
        if (!step) break;
        a += step;
    }
    /* s223 F-023: the pre-s223 cave-only stub scan spawned an invisible second
     * obj2 whenever the first ran an original ROM handler; battery asserts this
     * marker never fires. */
    static int s_dup_logged;
    if (n_obj2 > 1 && !s_dup_logged) {
        s_dup_logged = 1;
        fprintf(stderr, "[COOP2-DUP] count=%d ctx=%06X\n", n_obj2, ctx);
    }
    static int s_logged, s_lost;
    if (!ctx) {
        if (s_logged && !s_lost) {
            s_lost = 1;
            fprintf(stderr, "[COOP2] ctx LOST\n");
        }
        return;
    }
    if (!s_logged) {
        s_logged = 1;
        fprintf(stderr, "[COOP2] obj2 ctx=%06X resume=%06X\n", ctx, glue_peek32(ctx + 4));
    }
    /* s224 F-024: the toilet/level exit commits a global mode change whose arena
     * reset wipes obj2 (ctx LOST); the stub re-creates it in the new level. Log
     * the re-detection (new ctx) so a transition's obj2 survival is provable. */
    if (s_lost) {
        s_lost = 0;
        /* s228 F-025: carry wx/wy so a re-create's spawn position is provable
         * (obj2 must land beside P1, not at the frozen level-default words). */
        fprintf(stderr, "[COOP2] ctx REFOUND ctx=%06X resume=%06X wx=%04X wy=%04X\n",
                ctx, glue_peek32(ctx + 4), glue_peek16(ctx + 0x16), glue_peek16(ctx + 0x18));
    }

    /* s209 f6 hardening (s210 worker): the mode-commit arena reset $002F38 wipes
     * obj2; the stub re-create can copy a null frame table (1-frame race vs P1's
     * $003208) or leave a smashed descriptor base, and the pose producer $4B8C
     * then runs away (garbage count) and smashes the arena => V-int HALT. Repair
     * both before the guest dispatches obj2 this frame. Static player animation
     * table $00112EC2 is level-independent; legal descriptor bases are 2*slot
     * (<= $74) or $FFFF. */
    if (glue_peek32(ctx + 0x4E) == 0)
        glue_poke32(ctx + 0x4E, 0x00112EC2u);
    {
        uint16_t b0 = glue_peek16(ctx + 0x40);
        if (b0 != 0xFFFF && b0 > 0x0074) glue_poke16(ctx + 0x40, 0x001E);
    }

    /* s228 F-025 EXTRA safety guard (NOT the spawn fix): one-shot reposition of
     * obj2 to P1 when separated by > 1.5x the visible WIDTH horizontally OR
     * > 1.5x the visible HEIGHT vertically -- BOTH dimensions count (some levels
     * are very vertical, s227 user clarification). Distinct from the rejected
     * continuous leash (s219 camera-follows-P1 accepted): fires only when very
     * far, then the distance clears, so it is not a constant tether. Signed
     * 16-bit deltas (world coords wrap; levels are < 32768 px tall/wide). Only
     * position + motion are reset; the guest ground clamp re-settles obj2 and
     * its state machine continues. Env/config-gated; co-op OFF => never runs. */
    if (boogerman_coop2_teleport_armed() && glue_peek32(0x00FF1A5C) != 0) {
        uint16_t p1x = glue_peek16(0x00FF1A24);
        uint16_t p1y = glue_peek16(0x00FF1A26);
        uint16_t ox  = glue_peek16(ctx + 0x16);
        uint16_t oy  = glue_peek16(ctx + 0x18);
        int dx = (int)(int16_t)(ox - p1x);
        int dy = (int)(int16_t)(oy - p1y);
        int visW = 320 + 2 * g_ws_margin;     /* 320 (4:3) / 400 (WS margin 40) */
        int thrX = visW + visW / 2;           /* 1.5x: 480 / 600 */
        int thrY = 224 + 224 / 2;             /* 336 */
        if (dx < 0) dx = -dx;
        if (dy < 0) dy = -dy;
        if (dx > thrX || dy > thrY) {
            static int s_tp_emits;
            /* s231 F-029/F-031: teleport obj2 to just BEHIND P1 (opposite P1's
             * motion), 32px above, so it drops onto ground P1 already traversed
             * safely. Fixes three measured failures: (s230) the +$18 X offset and
             * then P1's exact X both landed obj2 on a hazard P1 was only passing
             * through — obj2 STAYS there and repeated hazard self-dmg (pc 034472)
             * drained the shared pool (walk-away death at 027E near the 02B0 thorn
             * band). Behind P1 is traversed ground. (s230) a position-only poke
             * desynced the coll box (below). Position-only / preserve state words
             * (s228 diag: zeroing motion/state words stalled idle->walk). */
            int16_t p1vx = (int16_t)glue_peek16(0x00FF1A44);  /* P1 velX (ctx+0x36) */
            uint16_t nx;
            if (p1vx > 0)      nx = (uint16_t)(p1x - 0x18);  /* P1 right -> behind=left */
            else if (p1vx < 0) nx = (uint16_t)(p1x + 0x18);  /* P1 left  -> behind=right */
            else               nx = p1x;                     /* P1 still -> its safe spot */
            uint16_t ny = (uint16_t)(p1y - 0x20);
            glue_poke16(ctx + 0x16, nx);      /* behind P1 on traversed ground */
            glue_poke16(ctx + 0x18, ny);      /* 32px ABOVE -> drop + settle */
            /* s231 F-029/F-031: FORCE the collision box to P1's shape at the new
             * position. Integration $002752 adds impulse to world X/Y AND the coll
             * box but never recomputes the coll box from world pos, so a world-pos
             * poke alone DESYNCS them; the ground clamp $00453E reads coll Y1
             * (ctx+$26 feet) and settles obj2 against the STALE box => air-walk on an
             * invisible line (the s168 "invisible floor" pattern). Copying P1's coll
             * offsets (P1 coll is synced to P1 world) guarantees obj2 coll/world sync
             * even if obj2 was desynced before the teleport. P1 ctx FF1A0E: coll
             * X0/X1/Y0/Y1 = FF1A2E/30/32/34; obj2 bounds ctx+$20/$22/$24/$26. */
            int16_t ddx = (int16_t)(nx - p1x);
            int16_t ddy = (int16_t)(ny - p1y);
            glue_poke16(ctx + 0x20, (uint16_t)(glue_peek16(0x00FF1A2E) + ddx));
            glue_poke16(ctx + 0x22, (uint16_t)(glue_peek16(0x00FF1A30) + ddx));
            glue_poke16(ctx + 0x24, (uint16_t)(glue_peek16(0x00FF1A32) + ddy));
            glue_poke16(ctx + 0x26, (uint16_t)(glue_peek16(0x00FF1A34) + ddy));
            if (s_tp_emits < 64) {
                s_tp_emits++;
                fprintf(stderr,
                        "[COOP2-TELEPORT] from=%04X,%04X to=%04X,%04X dx=%d dy=%d y1=%04X\n",
                        ox, oy, nx, ny, dx, dy, glue_peek16(ctx + 0x26));
            }
        }
    }

    /* s195 F-014 symptom 3 experiment (inert default): obj2's art-state words
     * +0x52/+0x54 are 0 at spawn (P1 holds $A620/2) — candidate uninitialized
     * upload-dest source. One-time copy of P1's values at first detection;
     * A/B the background (route f7000) to prove/refute before promoting. */
    static int s_art_inited;
    if (!s_art_inited && getenv("GENESIS_COOP2_INIT_ART")) {
        s_art_inited = 1;
        glue_poke16(ctx + 0x52, glue_peek16(COOP2_ARENA + 0x52));
        glue_poke16(ctx + 0x54, glue_peek16(COOP2_ARENA + 0x54));
        fprintf(stderr, "[COOP2-INITART] +52=%04X +54=%04X\n",
                glue_peek16(ctx + 0x52), glue_peek16(ctx + 0x54));
    }

    /* f2 physics markers (s188, RE-corrected): settle = impulse==0 for 8
     * frames (idle signature: imp=0, vel=gravity residue $9, wy on the rest
     * row); stair = settle above the platform surface; apex = VELOCITY sign
     * flip (- -> +), driven by REAL guest input on PLAYER 2 (the site
     * generator's PAD class points the copy at the P2 pad words).
     * s188 RE ($26D4/$2752 sweep): ctx+0x38 = Y IMPULSE (consumed by
     * $26D4: clamped to ±ctx+0x3C, sign-flipped by ctx+8 bit12, added to
     * vel); ctx+0x34 = Y VELOCITY (8.8; the $2752 sweep folds the integer
     * part into wy ctx+0x18). */
    uint16_t wy = glue_peek16(ctx + 0x18);
    int16_t vy = (int16_t)glue_peek16(ctx + 0x34);   /* Y VELOCITY (8.8) */
    int16_t im = (int16_t)glue_peek16(ctx + 0x38);   /* Y IMPULSE (transient) */
    static int s_rest, s_settled, s_prev_vy, s_prev_init;
    if (im == 0) {
        if (++s_rest == COOP2_SETTLE_N && !s_settled) {
            s_settled = 1;
            fprintf(stderr, "[COOP2-SETTLE] wy=%04X\n", wy);
            if (wy < COOP2_STAIR_WY)
                fprintf(stderr, "[COOP2-STAIR] wy=%04X\n", wy);
        }
    } else {
        s_rest = 0;
        s_settled = 0;
    }
    if (s_prev_init && s_prev_vy < 0 && vy >= 0)
        fprintf(stderr, "[COOP2-APEX] wy=%04X vy=%04X\n", wy, (uint16_t)vy);
    s_prev_vy = vy;
    s_prev_init = 1;

    /* s189 f3 locomotion markers. Word roles (s189 RE, s70 decimal ea):
     * ctx+0x16 = worldX ((22,A4) — the effect-spawn staging reads it next
     * to (24,A4)=worldY), ctx+0x36 = velX, ctx+0x24 = crouch-slide word
     * (00865E ADDI #0018). P1 worldX = 0xFF1A24 (FF1A0E+0x16). Episodes:
     * |x-base| >= 3 starts, 12 samples with <2 change end. INDEP1 = obj2
     * moves while P1 frozen (P2 drives obj2); INDEP2 = P1 moves while obj2
     * frozen (P1 does not drive obj2). CROUCH = +0x18 delta on ctx+0x24. */
    uint16_t wx = glue_peek16(ctx + 0x16);
    uint16_t w24 = glue_peek16(ctx + 0x24);
    uint16_t p1x = glue_peek16(0x00FF1A24);
    static int s_xinit, s_xepi, s_xbase, s_xfrom, s_xlast, s_xstill;
    static int s_p1init, s_p1epi, s_p1base, s_p1last, s_p1still, s_p1epix;
    static int s_w24init, s_w24last, s_emits, s_indep2, s_xatp1;
    if (s_emits < COOP2_EMIT_MAX) {
        if (!s_xinit) {
            s_xinit = 1; s_xbase = s_xlast = wx;
            s_p1init = 1; s_p1base = s_p1last = p1x;
            s_w24init = 1; s_w24last = w24;
        }
        /* crouch-slide signature */
        if (s_w24init && (int)(w24 - s_w24last) == 0x18) {
            s_emits++;
            fprintf(stderr, "[COOP2-CROUCH] w24=%04X wx=%04X\n", w24, wx);
        }
        s_w24last = w24;
        /* obj2 worldX episode */
        if (!s_xepi) {
            if (wx - s_xbase >= 3 || s_xbase - wx >= 3) {
                s_xepi = 1; s_xfrom = s_xbase; s_xstill = 0; s_p1epix = p1x;
            }
        } else if (wx - s_xlast < 2 && s_xlast - wx < 2) {
            if (++s_xstill >= 12) {
                int dir = (wx - s_xfrom >= 0) ? 1 : -1;
                s_emits++;
                fprintf(stderr, "[COOP2-XMOVE] dir=%+d from=%04X to=%04X p1x=%04X\n",
                        dir, s_xfrom, wx, p1x);
                if (p1x == s_p1epix) {
                    s_emits++;
                    fprintf(stderr, "[COOP2-INDEP1] from=%04X to=%04X p1x=%04X\n",
                            s_xfrom, wx, p1x);
                }
                s_xepi = 0; s_xbase = wx; s_xstill = 0;
            }
        } else {
            s_xstill = 0;
        }
        s_xlast = wx;
        /* P1 worldX episode (INDEP2: P1 moves while obj2 stays) */
        if (!s_p1epi) {
            if (p1x - s_p1base >= 3 || s_p1base - p1x >= 3) {
                s_p1epi = 1; s_p1still = 0; s_p1epix = p1x; s_xatp1 = wx;
            }
        } else if (p1x - s_p1last < 2 && s_p1last - p1x < 2) {
            if (++s_p1still >= 12) {
                if (!s_xepi && wx - s_xatp1 < 3 && s_xatp1 - wx < 3 && !s_indep2) {
                    s_indep2 = 1; s_emits++;
                    fprintf(stderr, "[COOP2-INDEP2] p1=%04X->%04X objx=%04X\n",
                            s_p1epix, p1x, wx);
                }
                s_p1epi = 0; s_p1base = p1x; s_p1still = 0;
            }
        } else {
            s_p1still = 0;
        }
        s_p1last = p1x;
    }

    /* s190 f4: row-list upkeep + pose-family trace. RE (s190 RAM dumps +
     * $004882/$2F8E/$002CDA disasm): the guest builder sweep walks the word
     * row list @$FF2212 (sentinel $FFFF, capacity 36 words to $FF225A); each
     * row ctx carries base @$40 (A0 = $FF0000+base) + cnt @$42; descriptor
     * arrays @ A0+{16EE flag (bit0=vis, bit1=park), 178E wx, 182E wy, 18CE
     * pattern, 196F size}, stride 2/tile. create $002CDA already allocated
     * obj2's slot via the $2F8E flag-run allocator (base=run start, cnt from
     * type data) — the only missing piece was the row entry ($0030E2 builds
     * the list at level load only; obj2 spawns later). The copy's producers
     * ($49B6 pattern, $49FC size, $4A50 wx, $4A9E wy) are all A4-relative
     * via ctx+$40, so they fill obj2's OWN table and the builder renders it
     * into free SAT slots (mirror $FF146E+8e, entry>=21, budget 59 tiles).
     * Runs at the $000776 seam => the poke lands before this frame's
     * builder; the pose trace reads last frame's producer output.
     * OFF contract: everything here is behind the active() gate. */
    uint16_t base = glue_peek16(ctx + 0x40);
    uint16_t cnt  = glue_peek16(ctx + 0x42);
    /* s190 f4: bank-accumulator parity. The pattern producers ($49CC/$4BD6:
     * stack + ctx+$3E | ctx+$46 + $FF05CE) read ctx+$3E; P1 carries 0x0131
     * (character-art bank), the copy's ctx starts 0 => obj2's patterns land
     * in the 04xx background family (OBJ-TL tap: FF18EC=0400 @ writer
     * $004BE4). Follow P1's live word so level changes track. */
    /* s191 F-014 bisect knob (inert default): skip the P1->obj2 bank+size
     * mirror to isolate its contribution to the mirror-perception / garble. */
    const int no_poke = getenv("GENESIS_COOP2_NOPOKE") != NULL;
    /* s210 f4: default is now GUEST-NATIVE — the stub reserves a private art bank
     * via $003274 at create, so the per-frame P1 bank/size mirror must NOT run
     * (it would overwrite the reserved bank / obj2's own sizes). Opt back in with
     * GENESIS_COOP2_MIRROR for the legacy bisect. */
    const int mirror = getenv("GENESIS_COOP2_MIRROR") != NULL;
    /* s196 F-014 f4: PRIVATE art bank for obj2. The pattern producer and the
     * upload dest share one base: pattern_idx = ctx+$3E + $FF05CE + k and
     * VRAM dest = (ctx+$3E + $FF05CE)*32 (P1: $131+$400=$531 -> $A620). Giving
     * obj2 its OWN bank value + matching +52 makes its indices and upload
     * destination consistent and private (no P1 clobber, no plane-B DMA), and
     * lets the guest $4B8C fill obj2's own sizes (skip the P1 size mirror).
     * Knob GENESIS_COOP2_PRIVBANK=<hex bank>; inert default = legacy mirror. */
    const char *pb = getenv("GENESIS_COOP2_PRIVBANK");
    if (pb) {
        unsigned bank = (unsigned)strtoul(pb, NULL, 16);
        glue_poke16(ctx + 0x3E, (uint16_t)bank);
        glue_poke16(ctx + 0x52,
                    (uint16_t)((bank + glue_peek16(0x00FF05CE)) * 32));
    } else if (mirror && !no_poke) {
        glue_poke16(ctx + 0x3E, glue_peek16(COOP2_ARENA + 0x3E));
    }
    if (base != 0xFFFF && cnt >= 1 && cnt <= 80 &&
        base + (uint16_t)(cnt * 2) <= 0x00A0) {
        /* Size parity (stopgap): the tail jsr sites that feed $49FC the
         * per-pose size list all sit outside the cut, so the copy's $196E
         * words stay stale (tile writer $00495C reads byte $196F per tile);
         * mirror P1's live words until guest-native size production lands. */
        if (mirror && !no_poke && !pb) {
            uint32_t pa = 0xFF0000u + glue_peek16(COOP2_ARENA + 0x40) + 0x196Eu;
            uint32_t oa = 0xFF0000u + base + 0x196Eu;
            int sn = cnt < 9 ? cnt : 9;
            for (int t = 0; t < sn; t++)
                glue_poke16(oa + t * 2, glue_peek16(pa + t * 2));
        }
        uint16_t off = (uint16_t)(ctx - 0x00FF0000u);
        uint32_t rp = 0x00FF2212u;
        int found = 0, sent = -1;
        for (int i = 0; i < 36; i++) {
            uint16_t w = glue_peek16(rp);
            if (w == 0xFFFF) { sent = i; break; }
            if (w == off) found = 1;
            rp += 2;
        }
        static int s_row_logged;
        if (!found && sent >= 0) {
            glue_poke16(rp, off);
            if (!s_row_logged) {
                s_row_logged = 1;
                fprintf(stderr, "[COOP2-ROW] off=%04X slot=%d base=%04X cnt=%u\n",
                        off, sent, base, (unsigned)cnt);
            }
        }
        /* pose-family trace: visible-tile pattern set, episode on change.
         * pats carry the facing family bits ($1800: 05xx right / 0Dxx left,
         * s172) and the $49B6 mix (stack delta + ctx+$3E + ctx+$46 +
         * global $FF05CE). Physics context rides along for state mapping. */
        uint32_t A0 = 0xFF0000u + base;
        uint16_t pats[12];
        int n = 0, h = 0;
        for (int t = 0; t < cnt && n < 12; t++) {
            uint8_t fl = glue_peek8(A0 + 0x16EE + t * 2);
            if ((fl & 1) && !(fl & 2)) {
                uint16_t p = glue_peek16(A0 + 0x18CE + t * 2);
                pats[n++] = p;
                h = (h * 31 + (int)p) & 0x7FFFFFFF;
            }
        }
        static int s_pose_n = -1, s_pose_h = -1, s_pose_emits;
        if (n != s_pose_n || h != s_pose_h) {
            s_pose_n = n; s_pose_h = h;
            if (s_pose_emits < 256) {
                s_pose_emits++;
                fprintf(stderr, "[COOP2-POSE] n=%d", n);
                for (int i = 0; i < n; i++) fprintf(stderr, " %04X", pats[i]);
                fprintf(stderr, " wx=%04X wy=%04X vx=%04X vy=%04X res=%06X\n",
                        wx, wy, glue_peek16(ctx + 0x36), (uint16_t)vy,
                        glue_peek32(ctx + 4));
            }
        }
    }
}
