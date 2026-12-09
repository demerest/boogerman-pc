/* s163 M7d d2: co-op COMPANION prototype — see boogerman_coop.h.
 *
 * RE foundation: SESSIONS s163 + RAM_MAP s160/s126 (corrected s163). The guest
 * object model is coroutine-resume: create $002CDA carves a ctx from the arena
 * $FF1A0E..$FF220E (allocator $002E30), the dispatcher $0031B2 tail-JMPs to
 * ctx+4, and the integration pass $002752 (priority>=2, bit15 clear) consumes
 * impulse X/Y (+0x32/+0x34) into world X/Y (+0x16/+0x18). $0026D4 folds velocity
 * (+0x36/+0x38) into the impulses. $FF0AAA is the level SPAWN table (not a
 * render table); sprites live in the SAT RAM mirror $FF146E (80 x 8 bytes,
 * +0 Y +2 size/link +4 pattern +6 X), parked to Y=$0180 by $00698E and uploaded
 * to VRAM $F000 by the V-int. The companion draws via unused SAT entry 76
 * ($FF16CE), self-calibrating size+pattern from the first live guest sprite. */
#include "boogerman_coop.h"
#include "genesis_runtime.h"
#include "genesis_machine.h"
#include "app_config.h"
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define COOP_CAVE_ORG   0x03003Cu
#define COOP_PATCH_PC   0x000776u
#define COOP_YIELD_PC   0x0300F4u   /* s164: cave grew 12 bytes (d3 field inits) */
#define COOP_YIELD_CONT 0x0300FAu

/* tools/s163-asm68k.py tools/s163-coop-cave.asm 03003C  (192 bytes, 96 words).
 * entry trampoline -> spawn (guest create $002CDA, player type FF0A5C) ->
 * yield stub. Regenerate with that command if the .asm changes.
 * s164 d3: spawn also sets ctx+0x2C=1 (hit-category mask; gate $3A2E ANDs it
 * against the attack mask) and ctx+0x30=5 (health; hit handler $3744 decrements
 * it). Companion ctx $FF1B6E != $FF1A0E => the CMPI #1A0E player-death path is
 * unreachable for it; hits land as SUB.W D0,$30(A0), tap FF1B9E. */
static const uint16_t s_cave_words[] = {
    0x3039, 0x00FF, 0x0244, 0x0240, 0x00FF, 0x0C40, 0x0010, 0x6706,
    0x0C40, 0x0024, 0x6606, 0x4EB9, 0x0003, 0x0066, 0x4EB9, 0x0000,
    0x31B2, 0x4EB9, 0x0000, 0x2752, 0x4E75, 0x49F9, 0x00FF, 0x1A0E,
    0x4A6C, 0x0000, 0x6B14, 0x202C, 0x0004, 0x0C80, 0x0003, 0x00F4,
    0x6774, 0x0C80, 0x0003, 0x00FA, 0x676C, 0x3E2C, 0x0000, 0x0247,
    0x7FFF, 0xD8C7, 0xB9FC, 0x00FF, 0x220E, 0x6DD4, 0x3039, 0x00FF,
    0x0A58, 0x0640, 0x0018, 0x3239, 0x00FF, 0x0A5A, 0x3639, 0x00FF,
    0x0A5C, 0x7800, 0x7A00, 0x3E3C, 0xFFFF, 0x4EB9, 0x0000, 0x2CDA,
    0xB9FC, 0x0000, 0x0000, 0x672E, 0x026C, 0x7FFF, 0x0000, 0x397C,
    0x0002, 0x0002, 0x297C, 0x0003, 0x00F4, 0x0004, 0x397C, 0x0050,
    0x0014, 0x33FC, 0x1A0E, 0x00FF, 0x22AA, 0x397C, 0x0001, 0x002C,
    0x397C, 0x0005, 0x0030, 0x4E75, 0x4EB9, 0x0000, 0x31E0, 0x60F8,
};

static int s_installed;

void boogerman_coop_install(void) {
    if (s_installed) return;
    if (g_app_config.coop_mode != 1) return;   /* [coop] master gate */
    if (g_genesis_pal) return;                 /* US only (EU PCs differ) */
    for (unsigned i = 0; i < sizeof(s_cave_words) / 2; i++) {
        uint32_t a = COOP_CAVE_ORG + i * 2;
        g_rom[a]     = (uint8_t)(s_cave_words[i] >> 8);
        g_rom[a + 1] = (uint8_t)(s_cave_words[i] & 0xFF);
    }
    /* $000776: BSR $0031B2 ; BSR $002752  ->  JSR $03003C ; NOP. The cave
     * reproduces both displaced calls and RTSes to the NOP ($00077C), falling
     * through to the original $00077E. RTS (not JMP) pops the JSR return. */
    static const uint8_t patch[8] = {
        0x4E, 0xB9, 0x00, 0x03, 0x00, 0x3C, 0x4E, 0x71
    };
    for (int i = 0; i < 8; i++) g_rom[COOP_PATCH_PC + i] = patch[i];
    s_installed = 1;
    fprintf(stderr, "[COOP] companion cave @ $%06X installed, patch @ $%06X\n",
            COOP_CAVE_ORG, COOP_PATCH_PC);
}

/* Armed = coop ON + US. The $000776 hook site keys on this (not on s_installed)
 * so the hook fires and installs the patch lazily on its first call — the
 * runner never invokes GameSpec.on_post_reset, so there is no post-reset seam. */
int boogerman_coop_active(void) {
    return g_app_config.coop_mode == 1 && !g_genesis_pal;
}

void boogerman_coop_frame(void) {
    uint16_t mode = glue_peek16(0x00FF0244) & 0x00FF;
    int gameplay = (mode == 0x10 || mode == 0x24);
    static int s_stable;
    s_stable = gameplay ? s_stable + 1 : 0;
    if (!s_installed) {
        /* Spawn only into a SETTLED arena. Installing during the level-commit
         * churn (mode flicker + the field-entry arena wipe at $0032F6) lets the
         * guest overwrite/re-init the companion ctx -> re-create loop -> arena
         * exhaustion -> PC=0 crash (s163 probes). Wait for 120 consecutive
         * gameplay frames so the companion is carved into a stable chain. */
        if (s_stable < 120) return;
        boogerman_coop_install();
        if (!s_installed) return;
    }
    static uint32_t s_fc; s_fc++;
    static int s_m10;
    if (gameplay) s_m10++;
    int dbg = getenv("GENESIS_COOP_DEBUG") && gameplay && s_m10 <= 6;
    if (dbg) fprintf(stderr, "[COOP-DBG] fc=%u m10=%d mode=%02X count=%u\n",
                     s_fc, s_m10, mode, glue_peek16(0x00FF028A));
    if (!gameplay) return;   /* field / sewers only */

    /* Locate the companion ctx by its cave resume PC (unique to the companion;
     * after the first yield ctx+4 = the BRA continuation, also in the cave). */
    uint32_t a = 0x00FF1A0E, ctx = 0;
    while (a < 0x00FF220E) {
        uint16_t link = glue_peek16(a);
        if (!(link & 0x8000)) {
            uint32_t resume = glue_peek32(a + 4);
            if (resume == COOP_YIELD_PC || resume == COOP_YIELD_CONT) {
                ctx = a; break;
            }
        }
        uint16_t step = link & 0x7FFF;
        if (!step) break;
        a += step;
    }
    if (dbg) {
        fprintf(stderr, "[COOP-DBG] ctx=%06X\n", ctx);
        uint32_t b = 0x00FF1A0E;
        for (int i = 0; i < 10 && b < 0x00FF220E; i++) {
            uint16_t l = glue_peek16(b);
            fprintf(stderr, "[COOP-DBG] blk %06X link=%04X resume=%06X pri=%u\n",
                    b, l, glue_peek32(b + 4), glue_peek16(b + 2));
            uint16_t st = l & 0x7FFF;
            if (!st) break;
            b += st;
        }
    }
    if (!ctx) return;   /* not spawned yet (cave spawn runs after this hook) */

    static int s_logged;
    if (!s_logged) {
        s_logged = 1;
        fprintf(stderr, "[COOP] companion ctx=$%06X (world X/Y tap +$16/+$18)\n", ctx);
    }

    uint16_t held = glue_peek16(0x00FF0504);   /* P2 held */
    uint16_t edge = glue_peek16(0x00FF050E);   /* P2 rising edge */

    /* Walk: impulse X (+0x32), 8.8 fixed point (0x0100 = 1 px/frame). Hold
     * velocity X (+0x36) at 0 so $0026D4 adds nothing of its own. */
    int16_t ix = (held & 0x08) ? 0x0180 : (held & 0x04) ? (int16_t)-0x0180 : 0;
    glue_poke16(ctx + 0x36, 0);
    glue_poke16(ctx + 0x32, (uint16_t)ix);

    /* Jump/gravity via velocity Y (+0x38): $0026D4 folds it into impulse Y
     * (+0x34), $002752 integrates. Floor = config spawn Y (no tile collision
     * in the d2 prototype; that is d3/d4). B rising edge jumps from the floor. */
    int16_t wy    = (int16_t)glue_peek16(ctx + 0x18);
    int16_t floor = (int16_t)glue_peek16(0x00FF0A5A);
    int16_t vy    = (int16_t)glue_peek16(ctx + 0x38);
    if (wy >= floor) {
        wy = floor;
        glue_poke16(ctx + 0x18, (uint16_t)wy);
        vy = (edge & 0x10) ? (int16_t)-0x0500 : 0;
    } else {
        vy += 0x0040;   /* gravity */
    }
    glue_poke16(ctx + 0x38, (uint16_t)vy);

}

/* Render seam at $000782: AFTER the guest's per-frame sprite builder (player
 * def code during $0031B2 + $0039EC) and BEFORE the V-int DMA upload, so the
 * companion's SAT entry survives. The guest rebuilds the sprite LINK chain and
 * parks unused entries each frame, so writing entry 76 alone is not enough —
 * it must be INSERTED into the chain (terminator.link = 76, entry76.link = 0).
 * Size byte = SAT word1 high byte (0xFF00); link = low 7 bits (0x7F). */
void boogerman_coop_render(void) {
    if (!s_installed) return;
    uint16_t mode = glue_peek16(0x00FF0244) & 0x00FF;
    if (mode != 0x10 && mode != 0x24) return;
    uint32_t a = 0x00FF1A0E, ctx = 0;
    while (a < 0x00FF220E) {
        uint16_t link = glue_peek16(a);
        if (!(link & 0x8000)) {
            uint32_t resume = glue_peek32(a + 4);
            if (resume == COOP_YIELD_PC || resume == COOP_YIELD_CONT) { ctx = a; break; }
        }
        uint16_t step = link & 0x7FFF;
        if (!step) break;
        a += step;
    }
    if (!ctx) return;
    int16_t wx   = (int16_t)glue_peek16(ctx + 0x16);
    int16_t wy   = (int16_t)glue_peek16(ctx + 0x18);
    int16_t camx = (int16_t)glue_peek16(0x00FF0698);
    int16_t camy = (int16_t)glue_peek16(0x00FF069A);
    uint16_t size = 0, pattern = 0;
    for (uint32_t s = 0x00FF146E; s < 0x00FF16CE; s += 8) {
        uint16_t y = glue_peek16(s);
        if (y != 0x0180 && y != 0) {
            size = glue_peek16(s + 2) & 0xFF00;   /* size byte, NOT the link */
            pattern = glue_peek16(s + 4);
            break;
        }
    }
    /* walk the VDP sprite link chain from entry 0 to its terminator */
    uint32_t idx = 0;
    for (int guard = 0; guard < 80; guard++) {
        uint16_t lk = glue_peek16(0x00FF146E + idx * 8 + 2) & 0x7F;
        if (!lk) break;
        idx = lk;
    }
    /* Insert 76 at the chain tail. If the guest chain ALREADY ends at 76 (its
     * link survived from last frame), do NOT relink 76 -> 76: a self-loop in the
     * VDP sprite chain hangs the guest sprite builder (s163 battery halt). */
    if (idx != 76) {
        uint16_t tw = glue_peek16(0x00FF146E + idx * 8 + 2);
        glue_poke16(0x00FF146E + idx * 8 + 2, (uint16_t)((tw & 0xFF00) | 76));
    }
    glue_poke16(0x00FF16CE + 0, (uint16_t)((wy - camy + 0x80) & 0x1FF));
    glue_poke16(0x00FF16CE + 2, size);            /* link 0 = new terminator */
    glue_poke16(0x00FF16CE + 4, pattern);
    glue_poke16(0x00FF16CE + 6, (uint16_t)((wx - camx + 0x80) & 0x1FF));
}
