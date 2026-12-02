/*
 * reverse_debug.c — Tier-1 reverse-debugger implementation.
 *
 * Only compiled when SONIC_REVERSE_DEBUG=1. The generator emits a
 * `g_rdb_current_func = 0xXXXXXXu;` assignment at the entry of every
 * recompiled function body; this file installs itself as the shared
 * bus-write callback (g_mem_write_trace_fn, defined in
 * clownmdemu-core/bus-main-m68k.c) and records every bus write with
 * (frame, adr, val, width, func, caller) attribution.
 *
 * Native + oracle share the same bus-callback path, so Tier 1 observes
 * both. Range filter is applied before recording so 1M-entry ring never
 * drowns on unfiltered traffic.
 */

#if SONIC_REVERSE_DEBUG

#include "reverse_debug.h"
#include "cmd_server.h"
#include "glue.h"
#include "backend_decls.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

/* Read $FFFExxxx as a longword from the 68K work-RAM mirror.
 * Used to capture Vint_runcount (the cross-binary state-sync key) in
 * every Tier-1 store ring entry. */
extern uint8_t g_ram[0x10000];
static inline uint32_t rdb_read_wram32(uint16_t off)
{
    return ((uint32_t)g_ram[off] << 24) | ((uint32_t)g_ram[(uint16_t)(off + 1)] << 16) |
           ((uint32_t)g_ram[(uint16_t)(off + 2)] << 8) | (uint32_t)g_ram[(uint16_t)(off + 3)];
}

/* Shared hook slot in clownmdemu-core/source/bus-main-m68k.c. It is
 * defined unconditionally there; null when nobody has installed a tap. */
extern void (*g_mem_write_trace_fn)(uint32_t byte_address, uint8_t value, uint32_t target_cycle);

/* ---- Ring + ranges ---- */

#define RDB_LOG_SIZE     (1u << 20)   /* 1,048,576 entries */
#define RDB_MAX_RANGES   8

uint32_t g_rdb_current_func = 0;

typedef struct {
    uint32_t frame;
    uint32_t vint;    /* Vint_runcount at $FFFFFE0C — state-sync key
                       * across native vs oracle. */
    uint32_t adr;
    uint32_t val;     /* byte writes zero-extend into low 8 */
    uint32_t func;
    uint32_t caller;
    uint8_t  width;   /* bus tap fires per byte → width is always 1 today */
} RdbEntry;

static struct {
    int      active;
    int      nranges;
    struct { uint32_t lo, hi; } ranges[RDB_MAX_RANGES];
    uint32_t write_idx;
    uint32_t count;
    uint32_t snap_start;
    uint32_t snap_count;
    int      snap_active;
    int      tap_installed;
    /* Previous callback, so --mem-write-log and rdb can coexist. */
    void (*prev_trace_fn)(uint32_t, uint8_t, uint32_t);
    RdbEntry log[RDB_LOG_SIZE];
} s_rdb = {0};

/* ---- Hot path ---- */

static int rdb_range_hit(uint32_t adr)
{
    if (s_rdb.nranges == 0) return 1;
    for (int i = 0; i < s_rdb.nranges; i++) {
        if (adr >= s_rdb.ranges[i].lo && adr <= s_rdb.ranges[i].hi) return 1;
    }
    return 0;
}

static void rdb_bus_tap(uint32_t byte_address, uint8_t value, uint32_t target_cycle)
{
    /* Forward to previously-installed tracer (e.g. --mem-write-log) first
     * so we don't starve other instrumentation while Tier 1 is armed. */
    if (s_rdb.prev_trace_fn) s_rdb.prev_trace_fn(byte_address, value, target_cycle);

    if (!s_rdb.active) return;
    uint32_t adr = byte_address & 0xFFFFFFu;
    if (!rdb_range_hit(adr)) return;

    uint32_t idx = s_rdb.write_idx % RDB_LOG_SIZE;
    uint32_t a7  = cmd_server_current_a7();

    s_rdb.log[idx].frame  = cmd_server_current_frame();
    s_rdb.log[idx].vint   = rdb_read_wram32(0xFE0C);
    s_rdb.log[idx].adr    = adr;
    s_rdb.log[idx].val    = value;
    s_rdb.log[idx].width  = 1;
    s_rdb.log[idx].func   = g_rdb_current_func;
    s_rdb.log[idx].caller = cmd_server_stack_read32(a7);

    s_rdb.write_idx++;
    if (s_rdb.count < RDB_LOG_SIZE) s_rdb.count++;
}

/* ---- Bus-tap (de)install ---- */

void rdb_install_bus_tap(void)
{
    if (s_rdb.tap_installed) return;
    s_rdb.prev_trace_fn = g_mem_write_trace_fn;
    g_mem_write_trace_fn = rdb_bus_tap;
    s_rdb.tap_installed = 1;
}

void rdb_uninstall_bus_tap(void)
{
    if (!s_rdb.tap_installed) return;
    /* Only restore if we're still the current callback; if someone else
     * installed on top of us, leave the chain alone. */
    if (g_mem_write_trace_fn == rdb_bus_tap)
        g_mem_write_trace_fn = s_rdb.prev_trace_fn;
    s_rdb.prev_trace_fn = NULL;
    s_rdb.tap_installed = 0;
}

/* ---- Control API ---- */

int rdb_add_range(uint32_t lo, uint32_t hi)
{
    if (s_rdb.nranges >= RDB_MAX_RANGES) return 0;
    if (hi < lo) { uint32_t t = lo; lo = hi; hi = t; }
    s_rdb.ranges[s_rdb.nranges].lo = lo & 0xFFFFFFu;
    s_rdb.ranges[s_rdb.nranges].hi = hi & 0xFFFFFFu;
    s_rdb.nranges++;
    s_rdb.active = 1;
    rdb_install_bus_tap();
    return 1;
}

void rdb_reset(void)
{
    s_rdb.active = 0;
    s_rdb.nranges = 0;
    s_rdb.write_idx = 0;
    s_rdb.count = 0;
    s_rdb.snap_start = 0;
    s_rdb.snap_count = 0;
    s_rdb.snap_active = 0;
    rdb_uninstall_bus_tap();
}

void rdb_autostart(void)
{
    /* Default-on with a single WRAM-wide range ($FF0000-$FFFFFF). The
     * 1M-entry ring is enough for ~5 minutes of typical SMPS+gameplay
     * write traffic before eviction; anything older was already
     * uninteresting by the time a probe runs. Probes that want a
     * narrower view call rdb_reset+rdb_range as before — but the
     * default capture means probes work even on first connect with
     * no prior arming. */
    if (s_rdb.tap_installed) return;
    rdb_add_range(0xFF0000u, 0xFFFFFFu);
}

int rdb_range_count(void) { return s_rdb.nranges; }

int rdb_range_get(int i, uint32_t *lo_out, uint32_t *hi_out)
{
    if (i < 0 || i >= s_rdb.nranges) return 0;
    if (lo_out) *lo_out = s_rdb.ranges[i].lo;
    if (hi_out) *hi_out = s_rdb.ranges[i].hi;
    return 1;
}

void rdb_snapshot_begin(void)
{
    if (s_rdb.count < RDB_LOG_SIZE)
        s_rdb.snap_start = 0;
    else
        s_rdb.snap_start = s_rdb.write_idx % RDB_LOG_SIZE;
    s_rdb.snap_count  = s_rdb.count;
    s_rdb.snap_active = 1;
}

void rdb_snapshot_end(void)  { s_rdb.snap_active = 0; }

uint32_t rdb_snapshot_count(void)
{
    return s_rdb.snap_active ? s_rdb.snap_count : 0;
}

int rdb_format_entry(uint32_t i, char *buf, size_t buflen)
{
    if (!s_rdb.snap_active || i >= s_rdb.snap_count) return -1;
    uint32_t idx = (s_rdb.snap_start + i) % RDB_LOG_SIZE;
    const RdbEntry *e = &s_rdb.log[idx];
    int n = snprintf(buf, buflen,
        "{\"f\":%u,\"vint\":%u,\"adr\":\"0x%06X\",\"val\":\"0x%02X\",\"w\":%u,"
         "\"func\":\"0x%06X\",\"caller\":\"0x%06X\"}",
        (unsigned)e->frame,
        (unsigned)e->vint,
        (unsigned)e->adr,
        (unsigned)(e->val & 0xFFu),
        (unsigned)e->width,
        (unsigned)(e->func   & 0xFFFFFFu),
        (unsigned)(e->caller & 0xFFFFFFu));
    return (n < 0 || (size_t)n >= buflen) ? -1 : n;
}

/* =========================================================================
 * Tier 2: breakpoints + stepping
 *
 * Execution model: the game fiber runs on the same OS thread as the
 * main loop (Windows Fibers, cooperative). rdb_on_block_slow yields
 * to the main fiber via glue_yield_for_break(); the main loop drains
 * cmd_server until a TCP resume command sets g_rdb_resume_now and
 * SwitchToFiber(s_game_fiber)s back. We return from the yield on the
 * exact same C expression in the exact same function — block-level
 * resume with no state reconstruction needed.
 * ========================================================================= */

#define RDB_MAX_BREAKS 64

enum { STEP_NONE = 0, STEP_ONE_BLOCK, STEP_OVER };

int g_rdb_break_pending = 0;
int g_rdb_resume_now    = 0;

/* Diagnostic counters for smoke-testing the hook path. Visible via
 * rdb_break_list. If slow_count stays 0 while a break is armed, the
 * inline is either not inlined or the compiler elided it. */
uint64_t g_rdb_slow_count = 0;
uint64_t g_rdb_park_count = 0;

unsigned g_bg_seen = 0;
unsigned g_bg_flow = 0;

/* s51: scheduler-effort trace. At 6A00 (attract/warm-up), 5960 (title
 * dispatcher) and 579E (title clear) entry, dump the dispatcher gates plus
 * the attract counters so the mid-main mutation chain is visible per frame. */
void rdb_sched_trace(uint32_t block_id)
{
    static int on = -1;
    if (on < 0) on = getenv("GENESIS_SCHED_TL") != NULL;
    if (!on) return;
    extern unsigned long g_snd_frame;
    if (!((g_snd_frame >= 2000 && g_snd_frame < 2004) ||
          (g_snd_frame >= 3990 && g_snd_frame < 4012))) return;
    fprintf(stderr,
        "[SCHED-TL] f=%lu at=%06X d4=%02X a65=%02X ba=%04X g284=%04X "
        "edge=%04X raw=%04X d6=%04X d8=%04X b4=%02X md=%04X\n",
        g_snd_frame, block_id,
        g_ram[0x5D4], g_ram[0xA65],
        (g_ram[0x2BA] << 8) | g_ram[0x2BB],
        (g_ram[0x284] << 8) | g_ram[0x285],
        (g_ram[0x50C] << 8) | g_ram[0x50D],
        (g_ram[0x502] << 8) | g_ram[0x503],
        (g_ram[0x5D6] << 8) | g_ram[0x5D7],
        (g_ram[0x5D8] << 8) | g_ram[0x5D9],
        g_ram[0x5B4],
        (g_ram[0x516] << 8) | g_ram[0x517]);
}

static struct {
    int      step_mode;
    /* For STEP_OVER: snapshot of the 68K call-stack depth at the moment
     * the user issued the command. We park again when depth <= snapshot
     * (caller re-entered). Depth is approximated as (initial_ssp - A7)/4
     * — works because 68K code stores 4-byte return addresses. */
    int32_t  step_over_depth;

    uint32_t breaks[RDB_MAX_BREAKS];
    int      break_count;

    int      parked;
    uint32_t parked_block;
    uint32_t last_block;
} s_tier2 = {0};

/* Approximate 68K call-stack depth for step-over. Sonic 1's initial SSP
 * is $FFFE00 (from ROM vectors); depth = (initial_ssp - A7) / 4, where
 * 4 is the size of each pushed return address. An off-by-one level in
 * interrupt context is acceptable — step-over's job is just to run
 * until we return to the calling frame, and spurious early-unpark is
 * user-recoverable via another step-over. */
static int32_t rdb_call_depth(void)
{
    const int32_t initial_ssp = 0xFFFE00;
    int32_t a7 = (int32_t)cmd_server_current_a7();
    return (initial_ssp - a7) / 4;
}

static void rdb_refresh_pending(void)
{
    g_rdb_break_pending = (s_tier2.break_count > 0
                        || s_tier2.step_mode != STEP_NONE);
}

void rdb_on_block_slow(uint32_t block_id)
{
    g_rdb_slow_count++;
    s_tier2.last_block = block_id;

    int park = 0;
    switch (s_tier2.step_mode) {
    case STEP_NONE:
        for (int i = 0; i < s_tier2.break_count; i++) {
            if (s_tier2.breaks[i] == block_id) { park = 1; break; }
        }
        break;
    case STEP_ONE_BLOCK:
        park = 1;
        s_tier2.step_mode = STEP_NONE;
        break;
    case STEP_OVER: {
        int32_t d = rdb_call_depth();
        if (d <= s_tier2.step_over_depth) {
            park = 1;
            s_tier2.step_mode = STEP_NONE;
        }
        break;
    }
    }
    rdb_refresh_pending();
    if (!park) return;

    g_rdb_park_count++;
    s_tier2.parked       = 1;
    s_tier2.parked_block = block_id;

    /* Yield to main fiber. Returns when main loop SwitchToFiber's back
     * — meaning a resume command came in. */
    glue_yield_for_break();

    s_tier2.parked = 0;
}

int  rdb_break_add(uint32_t block_id)
{
    if (s_tier2.break_count >= RDB_MAX_BREAKS) return 0;
    /* Dedupe — adding the same block twice is idempotent. */
    for (int i = 0; i < s_tier2.break_count; i++)
        if (s_tier2.breaks[i] == block_id) return 1;
    s_tier2.breaks[s_tier2.break_count++] = block_id & 0xFFFFFFu;
    rdb_refresh_pending();
    return 1;
}

void rdb_break_clear_all(void)
{
    s_tier2.break_count = 0;
    rdb_refresh_pending();
}

int rdb_break_count(void)            { return s_tier2.break_count; }
uint32_t rdb_break_get(int i)
{
    if (i < 0 || i >= s_tier2.break_count) return 0;
    return s_tier2.breaks[i];
}

void rdb_cmd_step_one(void)
{
    s_tier2.step_mode = STEP_ONE_BLOCK;
    rdb_refresh_pending();
    g_rdb_resume_now = 1;
}

void rdb_cmd_step_over(void)
{
    s_tier2.step_mode = STEP_OVER;
    /* Park when we return to a shallower (or equal) depth than *now*. */
    s_tier2.step_over_depth = rdb_call_depth();
    rdb_refresh_pending();
    g_rdb_resume_now = 1;
}

void rdb_cmd_continue(void)
{
    s_tier2.step_mode = STEP_NONE;
    rdb_refresh_pending();
    /* Tier-4 step_insn is one-shot, cleared in rdb_on_insn_slow when a
     * park fires. By the time continue is legal (we must be parked),
     * step_insn is already 0, so no extra clear needed here. */
    g_rdb_resume_now = 1;
}

int      rdb_is_parked   (void) { return s_tier2.parked; }
uint32_t rdb_parked_block(void) { return s_tier2.parked_block; }

/* =========================================================================
 * Tier 4: per-instruction step / break.
 * Reuses Tier 2's park (glue_yield_for_break + main-loop drain). The
 * only new mechanisms are (1) an insn-level break list keyed by PC,
 * (2) a step-one-insn flag, and (3) a fast-path gate g_rdb_insn_pending.
 * ========================================================================= */

#define RDB_INSN_MAX_BREAKS 128

int g_rdb_insn_pending = 0;

static struct {
    int      step_insn;      /* one-shot: next rdb_on_insn parks */
    uint32_t breaks[RDB_INSN_MAX_BREAKS];
    int      break_count;
    uint32_t parked_pc;
} s_tier4 = {0};

static void rdb_insn_refresh_pending(void)
{
    g_rdb_insn_pending = s_tier4.step_insn || s_tier4.break_count > 0;
}

/* s53 CALLT: watch-list of manager/dispatcher function entries. */
static int s_watch_on = -1;
static unsigned long s_watch_n;
static const uint32_t s_watch[] = {
    0x0006DAu, 0x00203Cu, 0x0030E2u, 0x002752u, 0x0031B2u, 0x002A2Au,
    0x002C0Eu, 0x002CDAu, 0x002E0Cu, 0x002E30u, 0x005FC0u, 0x006C50u,
    0x000D92u, 0x005898u, 0x005A36u, 0x005960u, 0x0063DEu,
    0x0029D0u, 0x00506Eu, 0x0053E4u, 0x002F38u, 0x005466u, 0x001606u,
    0x0015C4u, 0x00551Eu,
    0x014C40u, 0x004E78u, 0x00169Au, 0x006BFAu, 0x006C34u, 0x004FD0u,
    0x004FE6u, 0x005022u, 0x005042u, 0x006D60u, 0x006D86u, 0x006DACu,
    0x006DB6u, 0x006DE0u, 0x006DF4u, 0x006EDEu, 0x006EF0u, 0x098000u,
    0x098006u, 0x0981CEu, 0x0981FAu,
    /* s55: death-tail / respawn path (unemitted, interp-executed). */
    0x003450u, 0x003458u, 0x003462u, 0x003466u, 0x00346Au, 0x00347Au,
    0x00347Eu, 0x003480u, 0x003482u, 0x003484u, 0x003486u, 0x00348Au,
    0x00348Eu, 0x003494u, 0x0034A4u, 0x0034B0u, 0x0034B6u, 0x006C3Cu,
    0x0034E0u, 0x0028C4u, 0x0031F2u,
    /* s56: EU title-VM / camera / dispatch-resume entries. */
    0x006FB8u, 0x00546Eu, 0x009816Cu, 0x0098194u, 0x00981ACu,
    0x00980C0u, 0x00980D0u, 0x0031D8u, 0x0031DAu, 0x0031E0u, 0x003A14u,
    /* s56: EU title dispatcher gate branches (5968 entry, 5996 post-gate,
     * 59A2 Start-edge taken, 59D2 mode-C commit). */
    0x005968u, 0x005996u, 0x0059A2u, 0x0059D2u,
    /* s56: EU main-loop mode-8 chain callees (park hunt before 5968). */
    0x00285Au, 0x005906u, 0x004882u, 0x0015C4u, 0x000C66u, 0x000C90u,
    0x000964u, 0x006A36u,
    /* s134: EU main-loop transition chain + attract art-load chain. CALLT
     * fires on native block entries AND every interp step, so this list
     * gives backend-agnostic execution truth for the black-background bisect. */
    0x000762u, 0x00076Eu, 0x000776u, 0x00077Au, 0x000782u, 0x000786u,
    0x00078Eu, 0x000AD2u, 0x000BDEu, 0x0017DAu, 0x001810u, 0x001816u,
    0x001FE8u, 0x001FF8u,
};
int g_rdb_insn_watch_on = -1;
static unsigned long s_insn_watch_n;
void rdb_insn_watch_note(uint32_t pc)
{
    if (g_rdb_insn_watch_on < 0) {
        g_rdb_insn_watch_on = getenv("GENESIS_INSN_TL") ? 1 : 0;
        fprintf(stderr, "[INSNT-ON] %d\n", g_rdb_insn_watch_on);
    }
    if (!g_rdb_insn_watch_on || s_insn_watch_n >= 200000) return;
    switch (pc) {
    case 0x0007CAu: case 0x0007CEu: case 0x0007D2u: case 0x0007D6u:
    case 0x0007DAu: case 0x0007DEu: case 0x0007E6u: case 0x0007EEu:
    case 0x0007F2u: case 0x0007F6u: case 0x0007FAu: case 0x0007FEu:
    case 0x000802u: case 0x005968u: case 0x005970u: case 0x005974u:
    /* s104: player coroutine drivers / dispatch-resume + physics halves. */
    case 0x0031B2u: case 0x0039ECu: case 0x0031D8u: case 0x003A12u:
    case 0x0027FEu: case 0x00285Au:
    /* s113: V-int handler entry/clear + scheduler/physics/velocity PCs, so
     * emitted-side executions pair with the interp-floor GENESIS_PC_TL. */
    case 0x004DF0u: case 0x004E00u: case 0x004E14u: case 0x004970u:
    case 0x002752u: case 0x00931Cu: case 0x003410u: case 0x0026FEu:
    case 0x005980u: case 0x00598Au: case 0x005996u: case 0x0059A0u:
    case 0x0059A2u: case 0x0059AAu: case 0x0059D2u:
    /* s132: EU boot region-check + art-load chain (black-screen bisect). */
    case 0x00033Au: case 0x000340u: case 0x00034Au: case 0x000350u:
    case 0x00035Eu: case 0x000360u: case 0x00036Au: case 0x0006C8u:
    case 0x000BDEu: case 0x001816u: case 0x001FE8u: case 0x00203Cu:
    /* s134: transition chain + art chain, emitted-side attribution. */
    case 0x000762u: case 0x00076Eu: case 0x000776u: case 0x00077Au:
    case 0x000782u: case 0x000786u: case 0x00078Eu: case 0x000AD2u:
    case 0x0017DAu: case 0x001810u: case 0x001FF8u:
        break;
    default:
        return;
    }
    {
        extern uint64_t g_frame_count;
        s_insn_watch_n++;
        fprintf(stderr, "[INSNT] f=%lu pc=%06X\n",
                (unsigned long)g_frame_count, pc);
    }
}

void rdb_watch_note(uint32_t pc)
{
    if (s_watch_on < 0) {
        s_watch_on = getenv("GENESIS_CALL_TL") ? 1 : 0;
        g_rdb_insn_watch_on = getenv("GENESIS_INSN_TL") ? 1 : 0;
    }
    if (!s_watch_on || s_watch_n >= 200000) return;
    for (unsigned i = 0; i < sizeof s_watch / sizeof s_watch[0]; i++) {
        if (s_watch[i] == pc) {
            extern uint64_t g_frame_count;
            s_watch_n++;
            fprintf(stderr, "[CALLT] f=%lu pc=%06X\n",
                    (unsigned long)g_frame_count, pc);
            return;
        }
    }
}

void rdb_watch_src(uint32_t from, uint32_t to)
{
    if (s_watch_on <= 0 || s_watch_n >= 200000) return;
    for (unsigned i = 0; i < sizeof s_watch / sizeof s_watch[0]; i++) {
        if (s_watch[i] == to) {
            extern uint64_t g_frame_count;
            s_watch_n++;
            fprintf(stderr, "[CALLSRC] f=%lu from=%06X to=%06X\n",
                    (unsigned long)g_frame_count, from, to);
            return;
        }
    }
}

void rdb_watch_ram(uint32_t from, uint32_t to)
{
    if (s_watch_on <= 0) return;
    if (from < 0xFF0000u && to >= 0xFF0000u) {
        extern uint64_t g_frame_count;
        fprintf(stderr, "[RAMJMP] f=%lu from=%06X to=%06X\n",
                (unsigned long)g_frame_count, from, to);
    }
}

void rdb_on_insn_slow(uint32_t pc)
{
    int park = 0;
    if (s_tier4.step_insn) {
        park = 1;
        s_tier4.step_insn = 0;
    } else {
        for (int i = 0; i < s_tier4.break_count; i++) {
            if (s_tier4.breaks[i] == pc) { park = 1; break; }
        }
    }
    rdb_insn_refresh_pending();
    if (!park) return;

    s_tier4.parked_pc = pc;
    s_tier2.parked       = 1;   /* reuse Tier 2's parked flag for main.c */
    s_tier2.parked_block = pc;  /* for rdb_get_state */
    glue_yield_for_break();
    s_tier2.parked       = 0;
}

int rdb_insn_break_add(uint32_t pc)
{
    if (s_tier4.break_count >= RDB_INSN_MAX_BREAKS) return 0;
    for (int i = 0; i < s_tier4.break_count; i++)
        if (s_tier4.breaks[i] == pc) return 1;  /* dedupe */
    s_tier4.breaks[s_tier4.break_count++] = pc & 0xFFFFFFu;
    rdb_insn_refresh_pending();
    return 1;
}

void rdb_insn_break_clear_all(void)
{
    s_tier4.break_count = 0;
    rdb_insn_refresh_pending();
}

int rdb_insn_break_count(void) { return s_tier4.break_count; }
uint32_t rdb_insn_break_get(int i)
{
    if (i < 0 || i >= s_tier4.break_count) return 0;
    return s_tier4.breaks[i];
}

void rdb_cmd_step_insn(void)
{
    s_tier4.step_insn = 1;
    rdb_insn_refresh_pending();
    g_rdb_resume_now = 1;
}

uint32_t rdb_parked_pc(void) { return s_tier4.parked_pc; }

/* =========================================================================
 * Stage-A: VBla-fire event ring + Iterate counter.
 *
 * Records each native-side VBla handler fire with the cycle accumulator
 * value at fire time, the native game-frame counter, and the wall-frame
 * counter from cmd_server. Distribution tells us whether native multi-
 * fires per wall frame.
 *
 * Oracle is 1:1 by architecture but we also expose an Iterate counter for
 * sanity. On oracle the fire-ring stays empty (glue.c's native-only code
 * path doesn't execute).
 * ========================================================================= */

#define RDB_FIRE_RING_SIZE  (1u << 16)   /* 65536 entries, ~1MB */

typedef struct {
    uint32_t wall;
    uint32_t acc;
    uint64_t game;
    uint8_t  reason;
} FireEntry;

static struct {
    uint32_t   write_idx;
    uint32_t   count;
    uint32_t   snap_start;
    uint32_t   snap_count;
    int        snap_active;
    FireEntry  log[RDB_FIRE_RING_SIZE];
} s_fires = {0};

static uint64_t s_iterate_count = 0;

void rdb_record_vbla_fire(uint32_t cycle_acc, uint64_t game_frame, int reason)
{
    uint32_t idx = s_fires.write_idx % RDB_FIRE_RING_SIZE;
    FireEntry *e = &s_fires.log[idx];
    e->wall   = cmd_server_current_frame();
    e->acc    = cycle_acc;
    e->game   = game_frame;
    e->reason = (uint8_t)reason;
    s_fires.write_idx++;
    if (s_fires.count < RDB_FIRE_RING_SIZE) s_fires.count++;
}

void rdb_record_iterate(void) { s_iterate_count++; }

void rdb_vbla_snapshot_begin(void)
{
    if (s_fires.count < RDB_FIRE_RING_SIZE)
        s_fires.snap_start = 0;
    else
        s_fires.snap_start = s_fires.write_idx % RDB_FIRE_RING_SIZE;
    s_fires.snap_count  = s_fires.count;
    s_fires.snap_active = 1;
}

void rdb_vbla_snapshot_end(void) { s_fires.snap_active = 0; }

uint32_t rdb_vbla_snapshot_count(void)
{
    return s_fires.snap_active ? s_fires.snap_count : 0;
}

uint64_t rdb_iterate_count(void) { return s_iterate_count; }

/* Stage C accessors. g_native_insn_count lives in runner/glue.c (always
 * defined — incremented by generated C). g_oracle_insn_count lives in
 * runner/oracle_trace.c (oracle-only build). On native, oracle_trace.c
 * is not linked; provide a weak fallback so the accessor still returns
 * 0 there. */
extern uint64_t g_native_insn_count;
static uint64_t g_oracle_insn_count = 0;

uint64_t rdb_native_insn_count(void) { return g_native_insn_count; }
uint64_t rdb_oracle_insn_count(void) { return g_oracle_insn_count; }

int rdb_vbla_format_entry(uint32_t i, char *buf, size_t buflen)
{
    if (!s_fires.snap_active || i >= s_fires.snap_count) return -1;
    uint32_t idx = (s_fires.snap_start + i) % RDB_FIRE_RING_SIZE;
    const FireEntry *e = &s_fires.log[idx];
    int n = snprintf(buf, buflen,
        "{\"wall\":%u,\"acc\":%u,\"game\":%llu,\"reason\":%u}",
        (unsigned)e->wall, (unsigned)e->acc,
        (unsigned long long)e->game, (unsigned)e->reason);
    return (n < 0 || (size_t)n >= buflen) ? -1 : n;
}

#endif /* SONIC_REVERSE_DEBUG */
