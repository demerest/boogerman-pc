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
 * Gate: GENESIS_COOP2 env (inert default; OFF => no writes at all =>
 * byte-identical guest) + US only + legacy coop OFF (f2 standalone; the
 * both-on chain at the shared $000776 patch site is f5).
 * f2 deviations from the s188 card (recorded in SESSIONS s188):
 *  - spawn X/Y come from cave data words $034200/$034202 (engine-poked;
 *    defaults P1 config X+$18 / Y-$20, env GENESIS_COOP2_SPAWN_X/Y override)
 *    — no guest RAM words (FF0250 is guest-used by the mode-init writes);
 *  - ctx+0x2C hit gate = 0 (not 1): the FF0266 producer's object-generality
 *    is unverified (card f3 item); hittability returns with f6. */

/* Install the copy + sites + stub + patch + spawn words once (idempotent;
 * self-checks every site's written bytes; refuses on mismatch or legacy ON). */
void boogerman_coop2_install(void);
/* Non-zero when coop2 is armed (GENESIS_COOP2 + US + legacy OFF); keys the
 * $000776 hook site alongside boogerman_coop_active(). */
int  boogerman_coop2_active(void);
/* Per-frame host logic at the $000776 hook: lazy install behind the 120-frame
 * settled-arena gate (s163 lesson), obj2 ctx location, and the f2 physics
 * markers — [COOP2-SETTLE]/[COOP2-STAIR] (imp==0 x8, wy on the rest row;
 * stair = settle above $C0) and [COOP2-APEX] (vy sign flip). The apex is
 * driven by REAL guest input on PLAYER 2: the site generator's PAD class
 * points the copy at the P2 pad words (FF0504/FF050E), so the probe script's
 * PLAYER 2 window (RIGHT walk + B jump) exercises the guest's own jump
 * state — a host-side vy/impulse kick cannot accumulate (the jump state's
 * per-iteration subi #$900 cancels $26D4's FF0A52 gravity add exactly). */
void boogerman_coop2_frame(void);

#endif /* BOOGERMAN_COOP2_H */
