#ifndef BOOGERMAN_COOP2_H
#define BOOGERMAN_COOP2_H
#include <stdint.h>
/* s188 f2: guest-native object 2 (coop2) — the player coroutine cut
 * [0080AE,00B300) copied to the cave at $030200 (delta $28152) with the
 * machine-generated site-rewrite table (boogerman_coop2_sites.h), plus a stub
 * at $034000 that spawns obj2 via the guest create $002CDA with resume = the
 * copy entry, so the guest dispatcher $0031B2 runs the COPY against obj2's
 * own ctx. No dispatcher patch, no host settle gate — the guest copy settles
 * itself (RAM_MAP s188).
 *
 * Gate (s222): coop2 is THE co-op mode — armed by the launcher CO-OP toggle
 * ([coop] mode=1) or the GENESIS_COOP2 env override (probes/battery), US only.
 * OFF => no writes at all => byte-identical guest. The legacy host companion
 * (boogerman_coop.c) was retired in s222; coop2 is the only co-op path.
 * f2 deviations from the s188 card (recorded in SESSIONS s188):
 *  - spawn X/Y come from cave data words $034200/$034202 (engine-poked;
 *    defaults P1 config X+$18 / Y-$20, env GENESIS_COOP2_SPAWN_X/Y override)
 *    — no guest RAM words (FF0250 is guest-used by the mode-init writes);
 *  - ctx+0x2C hit gate = 0 (not 1): the FF0266 producer's object-generality
 *    is unverified (card f3 item); hittability returns with f6. */

/* Install the copy + sites + stub + patch + spawn words once (idempotent;
 * self-checks every site's written bytes; refuses on mismatch). */
void boogerman_coop2_install(void);
/* Non-zero when coop2 is armed (launcher CO-OP mode=1 or GENESIS_COOP2 env,
 * US only); keys the $000776 hook site. */
int  boogerman_coop2_active(void);
/* Per-frame host logic at the $000776 hook: lazy install behind the 120-frame
 * settled-arena gate (s163 lesson), obj2 ctx location, and the markers —
 * f2 physics: [COOP2-SETTLE]/[COOP2-STAIR] (imp==0 x8, wy on the rest row;
 * stair = settle above $C0) and [COOP2-APEX] (vy sign flip). s189 f3
 * locomotion: [COOP2-XMOVE] (worldX ctx+0x16 episode, dir/from/to/p1x),
 * [COOP2-INDEP1] (obj2 moves while P1 frozen), [COOP2-INDEP2] (P1 moves
 * while obj2 frozen), [COOP2-CROUCH] (+0x18 delta on ctx+0x24, the
 * 00865E slide signature). The apex/walk are driven by REAL guest input on
 * PLAYER 2: the site generator's PAD class points the copy at the P2 pad
 * words (FF0504 held / FF050E change; s189 removed the FF050E->FF050C
 * combo-quirk swap so obj2's combo test reads its OWN edge), so the probe
 * script's PLAYER 2 windows exercise the guest's own walk/jump/crouch
 * states — a host-side vy/impulse kick cannot accumulate (the jump state's
 * per-iteration subi #$900 cancels $26D4's FF0A52 gravity add exactly). */
void boogerman_coop2_frame(void);

#endif /* BOOGERMAN_COOP2_H */
