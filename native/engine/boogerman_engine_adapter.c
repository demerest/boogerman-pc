/* Boogerman engine-only adapter (s135, ROADMAP Next item 2).
 *
 * Public-safe build: links no ROM-derived generated C. GENESIS_ENGINE_ONLY
 * forces the clean-room Tier-3 interpreter as the only backend; the user's
 * own dump is loaded at runtime by the shared runner. This TU supplies only
 * the link surface a game profile normally provides: identity/spec, the RAM
 * layout (M3 map addresses, not code), an empty exact-cost table (nominal
 * clean-room timing model), and interpreter-backed dispatch stubs.
 */
#include "game_spec.h"
#include "game_layout.h"
#include "game_cycles.h"
#include "genesis_runtime.h"
#include "genesis_machine.h"
#include "m68k_interp.h"
#include "native_call_frame.h"
#include <stdio.h>

/* s139 M6 stage 2: runtime equivalent of the profiles' [[widescreen_site]]
 * addreg/subreg cull-window widening (same eight PCs in US and EU). The
 * interpreter invokes the hook BEFORE the site instruction; pre-adjust D0
 * exactly like the emitted C (word-sized, upper word preserved) and return 0
 * so the guest sub.w executes against the widened value. D0 is reloaded by
 * the guest after every cull test, so the mutation never leaks. margin 0 =>
 * untouched guest (byte-identical 4:3). */
static int engine_ws_hook(uint32_t pc) {
    if (!g_ws_margin) return 0;
    int16_t delta;
    switch (pc) {
    case 0x002A80: case 0x002ADC: case 0x002B22: case 0x002B3C:
        delta = (int16_t)g_ws_margin; break;   /* left cull subs */
    case 0x002A96: case 0x002AF2: case 0x002B0C: case 0x002B52:
        delta = (int16_t)-g_ws_margin; break;  /* right cull subs */
    default: return 0;
    }
    g_cpu.D[0] = (g_cpu.D[0] & 0xFFFF0000u) |
                 (uint16_t)((int16_t)g_cpu.D[0] + delta);
    return 0;
}

static void engine_post_reset(void) {
    /* US boot sound-init handshake seed (mirrors profiles/us/spec.c);
     * the PAL dump needs none. Region comes from the cart header at load. */
    if (!g_genesis_pal) {
        extern GenesisMachine g_machine;
        g_machine.bus.z80_ram[0x0FAD] = 0xFE;
        g_machine.bus.z80_ram[0x0FC2] = 0x01;
    }
}

const GameSpec g_game_spec = {
    .instruction_hook = engine_ws_hook,
    .video = NULL,
    .video_default = NULL,
    .logical_players = 1,
    .display_name = "Boogerman: A Pick and Flick Adventure",
    .short_name = "Boogerman",
    .boxart = NULL,
    .expected_rom_crc32 = 0,      /* accept US + EU dumps; launcher validates */
    .expected_rom_size = 3145728u,
    .rom_aliases = NULL,
    .num_rom_aliases = 0,
    .tier3_floor_default = 1,
    .z80_step = NULL,
    .sram_start = 0,
    .sram_end = 0,
    .call_entry_point = NULL,     /* interpreter drives from the reset vector */
    .call_vblank = NULL,          /* interpreted handler bodies under force-interp */
    .call_hblank = NULL,
    .resume_main_loop_pc = 0,
    .dispatch_main_loop_pc = 0,
    .on_post_reset = engine_post_reset,
};

/* Same values as the generated per-profile layouts (US and EU identical).
 * s138: M3 map (s69/s126) + [widescreen] stage-1 gate. game_mode is the LOW
 * byte of the mode word FF0244 (peek8 semantics); FF0516 stays vint_routine.
 * No ws_extra_ram_addr / redraw_flag_addr: guest RAM is unmodified in this
 * build; s139 widens the actor draw-cull via engine_ws_hook at the same eight
 * PCs the hybrid profiles inject (BG margins still wrap-sample). */
const GameRamLayout g_game_layout = {
    .game_mode_addr     = 0x00FF0245u,
    .vint_runcount_addr = 0x00FF0288u,
    .vint_routine_addr  = 0x00FF0516u,
    .plc_pending_addr   = 0x00FF0254u,
    .initial_ssp        = 0x00FF0200u,
    .vbla_stack         = 0x00FF0200u,
    .intr_stack         = 0x00FF0200u,
    .player_object_addr = 0x00FF1A0Eu,
    .level_modes        = { 0x10, 0x24 },
    .level_mode_count   = 2,
    .ws_capable         = 1,
    .ws_extra_ram_addr  = 0x00000000u,
    .ws_max_extra_cells = 8,
    .ws_eligible_modes  = { 0x10, 0x24 },
    .ws_eligible_mode_count = 2,
    .ws_level_started_addr  = 0x00000000u,
    .ws_two_player_addr     = 0x00000000u,
    .ws_redraw_flag_addr    = 0x00000000u,
};

/* No stamped per-instruction costs: game_insn_cost() returns -1 everywhere
 * and the interpreter charges the clean-room nominal model (m68k_timing). */
const GameInsnCost g_game_insn_costs[1] = { { 0, 0 } };
const size_t       g_game_insn_cost_count = 0;

static void engine_interp(uint32_t addr) {
    uint32_t exit_pc = 0;
    M68kiStatus st = m68k_interp_run_framed(addr & 0xFFFFFFu, &exit_pc);
    if (st != M68KI_OK) {
        fprintf(stderr, "[ENGINE] interpreter HALT st=%d at PC=$%06X op=$%04X\n",
                (int)st, g_m68ki_bad_pc, g_m68ki_bad_op);
        for (;;) glue_yield_for_vblank();
    }
}

/* Dispatch stubs: with no generated C the only executor is the interpreter.
 * call_by_address reuses the tier-3 miss capsule; recomp_call_addr (entry /
 * IRQ / resume seam) interprets directly. Neither is on the force-interp
 * hot path — glue drives reset and interrupts through m68k_interp itself. */
void call_by_address(uint32_t addr) { genesis_log_dispatch_miss(addr); }
void recomp_call_addr(uint32_t addr) { engine_interp(addr); }

/* Runner link surface normally emitted by the generated dispatch/part TUs.
 * No static dispatch table exists in this build; the only audited hook sites
 * are the s139 widescreen cull PCs (gated on the armed margin so the 4:3 hot
 * path stays a single branch). */
int game_dispatch_table_size(void) { return 0; }
uint32_t game_dispatch_table_addr(int i) { (void)i; return 0; }
int game_instruction_hook_site(uint32_t pc) {
    if (!g_ws_margin) return 0;
    switch (pc) {
    case 0x002A80: case 0x002A96: case 0x002ADC: case 0x002AF2:
    case 0x002B0C: case 0x002B22: case 0x002B3C: case 0x002B52:
        return 1;
    default: return 0;
    }
}

/* Transient split-SP flag (generated part00 defines it for recomp runs);
 * the interpreter never sets it, glue save/restores it around V-int. */
int g_split_sp_popped = 0;

/* Tail-frame head accessors for fiber snapshots / rollback digests. No
 * generated code pushes frames here; the runner may still restore a head
 * from a snapshot, so keep the same get/set/walk contract. */
static GenesisNativeCallFrame *s_engine_tail_frame;
void *recomp_tail_frame_get(void) { return s_engine_tail_frame; }
void recomp_tail_frame_set(void *frame) {
    s_engine_tail_frame = (GenesisNativeCallFrame *)frame;
}
void recomp_tail_frame_walk(void (*visit)(int pending, uint32_t addr, void *user),
                            void *user) {
    for (const GenesisNativeCallFrame *f = s_engine_tail_frame; f; f = f->prev)
        visit(f->pending, f->addr, user);
}
