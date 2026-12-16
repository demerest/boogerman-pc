#ifndef BOOGERMAN_COOP_H
#define BOOGERMAN_COOP_H
#include <stdint.h>
/* s163 M7d d2: co-op COMPANION prototype (engine/interpreter build, US only).
 *
 * A second player-typed guest object is created by injected 68K in the free
 * ROM window at $03003C (past the 3MB dump; g_rom is a writable 4MB host
 * shadow). The per-frame trampoline is patched over $000776 (BSR $0031B2 ;
 * BSR $002752) ONLY when [coop] mode=1 and the dump is US. P2 -> impulse ->
 * sprite logic runs host-side at an instruction_hook on the same $000776;
 * the guest integration pass $002752 does the authentic movement.
 *
 * OFF => no patch, no hook site => byte-identical guest (f13000 hash contract).
 * EU is out of scope until the US companion is proven (EU PCs differ ~$36).
 * The hybrid profiles are untouched (logical_players=1, no engine adapter). */

/* Install the cave + patch once (idempotent; gates on [coop] mode=1 + US). */
void boogerman_coop_install(void);
/* Non-zero when co-op is armed (coop ON + US); keys the $000776 hook site. */
int  boogerman_coop_active(void);
/* Per-frame host logic; called from the $000776 instruction_hook. Installs the
 * patch lazily on first call (the runner never invokes on_post_reset). */
void boogerman_coop_frame(void);
/* SAT render seam; called from the $000782 instruction_hook (after the guest
 * sprite builder, before the V-int DMA). Inserts the companion into the sprite
 * link chain so it is actually drawn. */
void boogerman_coop_render(void);
/* s165 d3 RE diagnostic (GENESIS_COOP_DESTROY_TRACE=1, inert by default):
 * non-zero when the $0032D8 destroy-trace hook site should arm (needs coop
 * active too — the adapter gates both). */
int  boogerman_coop_trace_on(void);
/* Called from the instruction_hook at the destroy utility entry $0032D8.
 * Logs attribution (caller return address, victim ctx, the zero-fill range
 * derived from the companion's UNSET ctx+$3E/+$4E) when the victim is the
 * companion. Returns nothing; the hook must return 0 (normal execution). */
void boogerman_coop_destroy_trace(uint32_t pc);

#endif /* BOOGERMAN_COOP_H */
