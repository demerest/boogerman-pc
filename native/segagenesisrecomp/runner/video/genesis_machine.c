/*
 * genesis_machine.c — clean-room own-backend scheduler (see genesis_machine.h).
 * Per-scanline frame loop driving the recompiled 68K (glue fiber), the superzazu
 * Z80, and our VDP, delivering V/H interrupts. Original implementation.
 */
#include "genesis_machine.h"
#if GENESIS_HD_JOBS
#include "genesis_raster_jobs.h"
#endif
#ifdef GENESIS_Z80_RECOMP
#include "../z80_recomp.h"
#endif
#include "genesis_frame_pixels.h"
#include "genesis_dac.h"  /* authentic Genesis output-DAC color ladder */
#include "chip_trace.h"   /* [CHIP-TRACE] shared FM/PSG stream ring + g_snd_* globals */
#include <string.h>
#include <stdio.h>   /* [SND-TRACE] temporary sound-command lifecycle trace */
#include <stdlib.h>

GenesisMachine g_machine;

/* Boogerman engine patch: PAL raster timing (312 lines) vs NTSC (262).
 * Set from the cartridge header region byte at load (main.c). */
int g_genesis_pal = 0;

/* 68K master-clock accounting (glue.c) for the LOCKSTEP sub-chunk sync. */
extern uint32_t g_audio_cycle_counter;
extern uint32_t g_68k_stamp_rebase;
extern int glue_boot_done(void);   /* s110 boot-only lockstep gate (glue.c) */

/* ===================== [SND-TRACE] sound-command lifecycle =================
 * Always-on in-memory ring (no I/O in the hot path — PRINCIPLES #17/#18).
 * Auto-discovers the SMPS Z80 command mailbox by watching the 68K's *gameplay*
 * writes into Z80 RAM (boot upload skipped via the frame gate), and records
 * deposits, Z80 clears/sets, the V-int assert/accept phase, and BUSREQ windows.
 * Z80 *reads* are intentionally NOT recorded (idle polling storms the ring and
 * deposit+clear already tells consumed-vs-dropped). Dump via F9. Strip before
 * commit. */
/* g_snd_trace / g_snd_frame / g_snd_line now live in the shared chip_trace.c
 * (so the oracle build has them too). This scheduler still owns/advances
 * g_snd_frame + g_snd_line per scanline below. */
uint8_t       g_sndwatch[0x2000];    /* 1 = a gameplay 68K write touched this  */
static uint64_t s_z80_progress;      /* fwd decl for snd_evt (defined below)   */

#ifndef GEN_DEV_TRACE
/* Prod builds: no ring memory, no captures, dumps report "not compiled in".
 * (g_sndwatch stays zeroed — the bus checks it and never fires.) */
void snd_trace_68k_write(uint16_t off, uint8_t oldv, uint8_t newv,
                         int busreq, int reset_off)
{ (void)off; (void)oldv; (void)newv; (void)busreq; (void)reset_off; }
void snd_trace_z80(uint16_t off, uint8_t val, int is_write)
{ (void)off; (void)val; (void)is_write; }
void snd_trace_busreq(const char *what, int val) { (void)what; (void)val; }
void snd_trace_dump(const char *path)
{ (void)path; fprintf(stderr, "[SND] trace not compiled in (build with GEN_DEV_TRACE=ON)\n"); }
void z80_ram_dump(const char *path)
{ (void)path; fprintf(stderr, "[SND] z80 dump not compiled in (build with GEN_DEV_TRACE=ON)\n"); }
#else /* GEN_DEV_TRACE */
#define SND_TRACE_START_FRAME 0u    /* Boogerman patch: trace boot upload too */

enum { SND_68KW = 1, SND_Z80W, SND_VASSERT, SND_VACCEPT, SND_BUS };
typedef struct {
    uint8_t  type, v1, v2, flags;    /* v1/v2: old/new or val or pending/iff   */
    uint16_t addr, pcz, line, pad;
    uint32_t frame;
    uint64_t master;
    uint64_t prog;                   /* TEMP DEBUG: s_z80_progress at event   */
    const char *tag;                 /* BUS only: REQ / RESET_OFF / REQ-READack */
} SndEvt;
#define SND_RING_N 65536u
static SndEvt   g_snd_ring[SND_RING_N];
static unsigned g_snd_head = 0;
static SndEvt *snd_evt(uint8_t type) {
    SndEvt *e = &g_snd_ring[g_snd_head++ & (SND_RING_N - 1u)];
    e->type = type; e->frame = (uint32_t)g_snd_frame; e->line = (uint16_t)g_snd_line;
    e->master = g_machine.master_cycle;
    e->pcz = (uint16_t)g_machine.z80.pc;
    e->addr = 0; e->v1 = e->v2 = e->flags = 0; e->tag = 0;
    e->prog = s_z80_progress;
    return e;
}

/* TEMP DEBUG (Boogerman M3): env-gated mailbox trace. Logs every 68K/Z80 write
 * to the sound-command mailbox offsets so the deposit/consume/ack ordering can
 * be read directly. Off by default; rare writes, immediate print is safe. */
static int mbox_on = -1;
static void mbox_trace(uint16_t off, uint8_t oldv, uint8_t newv, int is_z80)
{
    if (mbox_on < 0) mbox_on = getenv("GENESIS_MBOX_TRACE") != NULL;
    if (!mbox_on) return;
    off &= 0x1FFFu;
    if (off != 0x0FAC && off != 0x0FAD && off != 0x0FE4 && off != 0x0FE5 &&
        off != 0x0FC2 && off != 0x0FAF) return;
    fprintf(stderr, "[MBOX] f=%lu sl=%u %s z80[$%04X] $%02X->$%02X pcz=$%04X\n",
            g_snd_frame, g_snd_line, is_z80 ? "Z80W" : "68KW", off, oldv, newv,
            (unsigned)g_machine.z80.pc);
}
void snd_trace_68k_write(uint16_t off, uint8_t oldv, uint8_t newv,
                         int busreq, int reset_off)
{
    mbox_trace(off, oldv, newv, 0);
    if (!g_snd_trace || g_snd_frame < SND_TRACE_START_FRAME) return;
    off &= 0x1FFFu;
    g_sndwatch[off] = 1;
    SndEvt *e = snd_evt(SND_68KW);
    e->addr = off; e->v1 = oldv; e->v2 = newv;
    e->flags = (uint8_t)((busreq ? 1 : 0) | (reset_off ? 2 : 0));
}
void snd_trace_z80(uint16_t off, uint8_t val, int is_write)
{
    if (is_write) mbox_trace(off, 0, val, 1);
    if (!g_snd_trace || !is_write) return;     /* writes only (clears/sets) */
    SndEvt *e = snd_evt(SND_Z80W);
    e->addr = (uint16_t)(off & 0x1FFFu); e->v1 = val;
}
void snd_trace_busreq(const char *what, int val)
{
    if (!g_snd_trace || g_snd_frame < SND_TRACE_START_FRAME) return;
    SndEvt *e = snd_evt(SND_BUS);
    e->v1 = (uint8_t)val; e->tag = what;
}

/* Dump the ring oldest->newest to a file (called from the F9 handler). */
void snd_trace_dump(const char *path)
{
    FILE *f = fopen(path, "wb");
    if (!f) { fprintf(stderr, "[SND] dump: cannot open %s\n", path); return; }
    unsigned n = (g_snd_head < SND_RING_N) ? g_snd_head : SND_RING_N;
    for (unsigned i = n; i > 0; i--) {
        SndEvt *e = &g_snd_ring[(g_snd_head - i) & (SND_RING_N - 1u)];
        switch (e->type) {
        case SND_68KW:
            fprintf(f, "f=%u sl=%u mc=%llu 68KW   z80[$%04X] $%02X->$%02X busreq=%d reset=%d\n",
                    e->frame, e->line, (unsigned long long)e->master, e->addr, e->v1, e->v2,
                    (e->flags & 1) ? 1 : 0, (e->flags & 2) ? 1 : 0); break;
        case SND_Z80W:
            fprintf(f, "f=%u sl=%u mc=%llu Z80W   pcz=$%04X z80[$%04X]=$%02X\n",
                    e->frame, e->line, (unsigned long long)e->master, e->pcz, e->addr, e->v1); break;
        case SND_VASSERT:
            fprintf(f, "f=%u sl=%u mc=%llu VINT-ASSERT pcz=$%04X pending_was=%d iff1=%d prog=%llu\n",
                    e->frame, e->line, (unsigned long long)e->master, e->pcz, e->v1, e->v2,
                    (unsigned long long)e->prog); break;
        case SND_VACCEPT:
            fprintf(f, "f=%u sl=%u mc=%llu VINT-ACCEPT pcz=$%04X\n",
                    e->frame, e->line, (unsigned long long)e->master, e->pcz); break;
        case SND_BUS:
            fprintf(f, "f=%u sl=%u mc=%llu BUS    %s=%d\n",
                    e->frame, e->line, (unsigned long long)e->master, e->tag ? e->tag : "?", e->v1); break;
        }
    }
    fclose(f);
    fprintf(stderr, "[SND] dumped %u events to %s\n", n, path);
}

/* [SND-TRACE] one-shot Z80 RAM dump (the uploaded SMPS driver image) so the
 * sync-wait loop the Z80 sits in at vblank can be disassembled. */
void z80_ram_dump(const char *path)
{
    FILE *f = fopen(path, "wb");
    if (!f) { fprintf(stderr, "[SND] z80 dump: cannot open %s\n", path); return; }
    fwrite(g_machine.bus.z80_ram, 1, sizeof(g_machine.bus.z80_ram), f);
    fclose(f);
    fprintf(stderr, "[SND] dumped Z80 RAM (%u bytes) to %s\n",
            (unsigned)sizeof(g_machine.bus.z80_ram), path);
}
#endif /* GEN_DEV_TRACE */

/* The [CHIP-TRACE] FM/PSG register-write ring (snd_trace_chip / chip_trace_dump)
 * lives in the shared runner/chip_trace.c; both builds are captured by the
 * audio_event_push tap in audio/event_queue.c. */

/* Writer attribution: the Z80 PC for Z80-origin FM/PSG pushes (genesis_bus.c
 * sets g_snd_pcz from this at each push site; cheap scalar, all builds). */
uint32_t machine_z80_pc(void)
{
#ifdef GENESIS_Z80_RECOMP
    return (uint32_t)z80_recomp_pc();
#else
    return (uint32_t)g_machine.z80.pc;
#endif
}

/* glue.c hooks (recompiled-68K fiber + own-backend interrupt delivery). */
extern void glue_own_interrupt(int level, GVDP *vdp);
extern int  glue_own_hint_service_latched(GVDP *vdp);
extern int  glue_own_vint_service_latched(GVDP *vdp);  /* deliver a V-int latched while 68K IRQs were masked */

/* ARGB palette cache: CRAM normal/shadow/highlight, the black-bar sentinel,
 * then optional host-owned colors. Only the first 192 entries come from
 * guest CRAM; host colors are copied after drawing each row. All output
 * indices still use the same branch-free lookup. */
static uint32_t s_cram_argb[GVDP_OUTPUT_PALETTE_SIZE];

/* lvl: 0 = normal, 1 = shadow, 2 = highlight (matches GENESIS_DAC_*). Uses the
 * authentic nonlinear Genesis DAC ladder (genesis_dac.h), not linear ×36. */
static uint32_t bgr9_to_argb(uint16_t c, int lvl)
{
    return genesis_dac_cram_to_argb(c, lvl);
}
static void colour_cb(void *u, unsigned idx, uint16_t bgr9)
{
    (void)u;
    if (idx >= GVDP_CRAM_ENTRIES) return;
    s_cram_argb[idx]                          = bgr9_to_argb(bgr9, 0);
    s_cram_argb[idx + GVDP_PALETTE_SHADOW]    = bgr9_to_argb(bgr9, 1);
    s_cram_argb[idx + GVDP_PALETTE_HIGHLIGHT] = bgr9_to_argb(bgr9, 2);
}

/* VDP DMA source reads come from our own bus. */
static uint16_t vdp_bus_read(void *u, uint32_t a) { (void)u; return gbus_read16(&g_machine.bus, a); }

/* Z80 core memory callbacks -> Z80-side bus (superzazu signatures). The
 * Genesis Z80 has no separate I/O space wired up; port IN/OUT collapse onto
 * the memory bus using the 16-bit BC port address (no Genesis game driver
 * executes IN/OUT). */
static uint8_t z80_read (void *u, uint16_t a)            { return gbus_z80_read((GenesisBus *)u, a); }
static void    z80_write(void *u, uint16_t a, uint8_t v) { gbus_z80_write((GenesisBus *)u, a, v); }
static uint8_t z80_port_in(z80 *z, uint8_t port)
{
    return gbus_z80_read((GenesisBus *)z->userdata, (uint16_t)((z->b << 8) | port));
}
static void z80_port_out(z80 *z, uint8_t port, uint8_t value)
{
    gbus_z80_write((GenesisBus *)z->userdata, (uint16_t)((z->b << 8) | port), value);
}

/* Z80 reset-line pulse: restart at $0000 with interrupts disabled, leaving the
 * general-purpose registers (hardware /RESET behaviour). */
static void z80_own_reset(z80 *z)
{
    z->pc = 0;
    z->iff1 = z->iff2 = 0;
    z->halted = 0;
    z->interrupt_mode = 0;
    z->iff_delay = 0;
    z->int_pending = z->nmi_pending = 0;
    z->int_data = 0xFF;    /* IM1 ignores the data bus */
}

/* Pointer wiring shared by machine_init and machine_load_state (a raw struct
 * restore clobbers the function/user pointers with the saving process's). */
static void machine_wire_pointers(void)
{
    g_machine.vdp.bus_read       = vdp_bus_read;
    g_machine.vdp.colour_updated = colour_cb;
    g_machine.bus.vdp            = &g_machine.vdp;
    g_machine.z80.read_byte      = z80_read;
    g_machine.z80.write_byte     = z80_write;
    g_machine.z80.port_in        = z80_port_in;
    g_machine.z80.port_out       = z80_port_out;
    g_machine.z80.userdata       = &g_machine.bus;
}

void machine_init(void)
{
    memset(&g_machine, 0, sizeof(g_machine));
    gvdp_init(&g_machine.vdp);
    gbus_init(&g_machine.bus, &g_machine.vdp);
    z80_init(&g_machine.z80);       /* superzazu power-on defaults */
    z80_own_reset(&g_machine.z80);
    machine_wire_pointers();
#ifdef GENESIS_Z80_RECOMP
    z80_recomp_init();
    z80_recomp_mirror_to_interpreter(&g_machine.z80);
#endif
    /* Widescreen black-bar pillarbox colour (opaque black). */
    s_cram_argb[GVDP_WS_BAR_INDEX] = 0xFF000000u;
}

/* ---- Own-backend save states ----------------------------------------------
 * Snapshot/restore the whole machine (VDP incl. VRAM/CRAM/VSRAM, bus incl.
 * Z80 RAM + SRAM, full superzazu Z80 core state — the embedded struct now
 * carries everything, no side blob). The format is a raw struct image,
 * private to a build. main.c owns the file container. */
/* g_snd_frame is the YM2612 timer clock (genesis_bus.c ym_abs_*_stamp:
 * absolute time = g_snd_frame * frame + stamp) as well as a trace counter.
 * Timer deadlines saved inside the bus are absolute in that clock, so a state
 * that restored them without the clock put every timer in the wrong frame
 * (found 2026-09-25, rollback audit). Both the quickstate and the rollback
 * snapshot now carry it. */
int machine_save_state(FILE *f)
{
    if (fwrite(&g_machine, sizeof g_machine, 1, f) != 1) return 0;
    { uint64_t clk = (uint64_t)g_snd_frame;
      if (fwrite(&clk, sizeof clk, 1, f) != 1) return 0; }
#ifdef GENESIS_Z80_RECOMP
    if (fwrite(&g_z80, sizeof g_z80, 1, f) != 1) return 0;
#endif
    return 1;
}

int machine_load_state(FILE *f)
{
    const GenesisSramGeometry geometry = gbus_sram_geometry(&g_machine.bus);
#if GENESIS_HD_JOBS
    /* Even a short fread can partially overwrite the hardware image. */
    gvdp_hd_reset();
#endif
    if (fread(&g_machine, sizeof g_machine, 1, f) != 1) return 0;
    gbus_sram_restore_geometry(&g_machine.bus, geometry);
    { uint64_t clk = 0;
      if (fread(&clk, sizeof clk, 1, f) != 1) return 0;
      g_snd_frame = (unsigned long)clk; }
#ifdef GENESIS_Z80_RECOMP
    if (fread(&g_z80, sizeof g_z80, 1, f) != 1) return 0;
#endif
    machine_wire_pointers();
#ifdef GENESIS_Z80_RECOMP
    z80_recomp_mirror_to_interpreter(&g_machine.z80);
#endif
    /* Rebuild the ARGB palette cache from restored CRAM (the cache is a
     * derived file-static, not part of the snapshot). */
    for (unsigned i = 0; i < GVDP_CRAM_ENTRIES; i++)
        colour_cb(NULL, i, g_machine.vdp.cram[i]);
    return 1;
}

/* ---- Rollback snapshots (see genesis_machine.h) --------------------------- */
typedef struct MachineRbTail {
    uint64_t snd_frame;       /* YM timer clock (see machine_save_state) */
    uint32_t snd_line;
    uint32_t pending_stall;   /* VDP DMA stall owed to the 68K */
    uint32_t unlimited_sprites; /* game-set sprite-limit bypass (status flags) */
} MachineRbTail;

static void machine_scrub_pointers(GenesisMachine *m)
{
    m->vdp.bus_read = NULL;       m->vdp.bus_read_user = NULL;
    m->vdp.colour_updated = NULL; m->vdp.colour_updated_user = NULL;
    m->bus.vdp = NULL;
    m->z80.read_byte = NULL;  m->z80.write_byte = NULL;
    m->z80.port_in = NULL;    m->z80.port_out = NULL;
    m->z80.userdata = NULL;
}

size_t machine_rb_save(void *dst, size_t cap)
{
    size_t need = sizeof(GenesisMachine) + sizeof(MachineRbTail);
#ifdef GENESIS_Z80_RECOMP
    need += sizeof g_z80;
#endif
    if (!dst) return need;
    if (cap < need) return 0;
    uint8_t *o = (uint8_t *)dst;
    memcpy(o, &g_machine, sizeof g_machine);
    machine_scrub_pointers((GenesisMachine *)o);
    o += sizeof g_machine;
    MachineRbTail t;
    memset(&t, 0, sizeof t);
    t.snd_frame = (uint64_t)g_snd_frame;
    t.snd_line = (uint32_t)g_snd_line;
    t.pending_stall = gvdp_rb_pending_stall();
    t.unlimited_sprites = (uint32_t)gvdp_unlimited_sprites();
    memcpy(o, &t, sizeof t);
    o += sizeof t;
#ifdef GENESIS_Z80_RECOMP
    memcpy(o, &g_z80, sizeof g_z80);
#endif
    return need;
}

int machine_rb_load(const void *src, size_t len)
{
    if (!src || len != machine_rb_save(NULL, 0)) return 0;
#if GENESIS_HD_JOBS
    gvdp_hd_reset();
#endif
    const uint8_t *i = (const uint8_t *)src;
    const GenesisSramGeometry geometry = gbus_sram_geometry(&g_machine.bus);
    GVDP_BusReadWord br = g_machine.vdp.bus_read;
    void *bru = g_machine.vdp.bus_read_user;
    GVDP_ColourUpdated cu = g_machine.vdp.colour_updated;
    void *cuu = g_machine.vdp.colour_updated_user;
    memcpy(&g_machine, i, sizeof g_machine);
    gbus_sram_restore_geometry(&g_machine.bus, geometry);
    i += sizeof g_machine;
    machine_wire_pointers();
    g_machine.vdp.bus_read = br;       g_machine.vdp.bus_read_user = bru;
    g_machine.vdp.colour_updated = cu; g_machine.vdp.colour_updated_user = cuu;
    MachineRbTail t;
    memcpy(&t, i, sizeof t);
    i += sizeof t;
    g_snd_frame = (unsigned long)t.snd_frame;
    g_snd_line = t.snd_line;
    gvdp_rb_set_pending_stall(t.pending_stall);
    gvdp_set_unlimited_sprites((int)t.unlimited_sprites);
#ifdef GENESIS_Z80_RECOMP
    memcpy(&g_z80, i, sizeof g_z80);
    z80_recomp_mirror_to_interpreter(&g_machine.z80);
#endif
    for (unsigned c = 0; c < GVDP_CRAM_ENTRIES; c++)
        colour_cb(NULL, c, g_machine.vdp.cram[c]);
    return 1;
}

void machine_set_pad(int port, uint16_t buttons)
{
    if (port >= 0 && port < 2) {
        g_machine.bus.pad[port] = buttons;
        /* New read burst this frame: clear the 6-button TH edge counter so the
         * controller protocol restarts from the 3-button reads (models the
         * ~1.5ms hardware timeout between bursts). */
        g_machine.bus.pad_th_count[port] = 0;
        g_machine.bus.pad_th_prev[port]  = g_machine.bus.io_data[port] & 0x40;
    }
}

void machine_set_pad_type(int port, int six_button)
{
    if (port >= 0 && port < 2) g_machine.bus.pad_type[port] = six_button ? 1 : 0;
}

/* Raster timing: NTSC 262 lines, PAL 312 (Boogerman engine patch). */
#define LINES_TOTAL     (g_genesis_pal ? 312 : 262)
#define MASTER_PER_LINE 3420u
#define M68K_PER_LINE   488u
#define Z80_PER_LINE    228u
#define MASTER_PER_Z80  (MASTER_PER_LINE / Z80_PER_LINE)   /* 3420/228 = 15 master/Z80 cyc */

/* ---- Audio write stamping -------------------------------------------------
 * FM/PSG register writes are NOT applied to the chips here. They are pushed
 * onto the shared cycle-stamped audio event queue (audio/event_queue.c) by
 * genesis_bus.c, and audio_mixer_drain() (main.c, once per wall frame) sorts
 * them by stamp and advances the chips BETWEEN writes — the same proven
 * architecture the clownmdemu gold-ref uses.
 *
 * Why not advance the chips live at each write (the previous design): the
 * Sonic 1 sound driver is 68K SMPS running inside the V-int handler, which
 * this scheduler executes as one atomic lump at the vblank line. A live
 * chip-position cursor is FROZEN for that whole driver tick, so every write
 * of the tick (including key-off->key-on retriggers) landed at the SAME
 * chip cycle. ymfm detects key edges at its per-sample envelope clock, so
 * zero-sample-spaced off->on pairs never retriggered: faint / missing /
 * tail-only notes (measured: 100% of $28 off->on pairs at gap 0, 2-6 kHz
 * band at 0.03-0.25x the reference in SFX windows).
 *
 * Stamp sources (master cycles since wall-frame start):
 *   Z80-origin writes : s_line_base + s_z80_off (raster position).
 *   68K-origin writes : g_audio_cycle_counter * 7 (per-instruction counter
 *                       bumped by generated code — keeps advancing through
 *                       the V-int handler, which is what restores real
 *                       spacing inside the driver tick), PLUS
 *                       g_68k_stamp_rebase (glue.c): during interrupt
 *                       handlers the counter sits wherever the main loop
 *                       parked, so the handler's writes are re-based to
 *                       start at the raster cursor of delivery — the 68K
 *                       SMPS driver tick lands at the vblank line on the
 *                       frame timeline, as on hardware, instead of 100+
 *                       lines early amid the Z80's DAC byte stream.
 * The two axes interleave; the mixer's stable stamp sort plus its FM
 * address/data pair guard (mixer.c) keep cross-axis interleaving safe —
 * a foreign write can never split a (latch, data) pair. */
static uint32_t s_line_base   = 0;   /* master cycle at the start of the current scanline   */
static uint32_t s_z80_off     = 0;   /* progress within the scanline, in master cycles      */

/* Stamp for Z80-origin chip writes (called from genesis_bus.c). */
uint32_t machine_z80_stamp(void)
{
    return s_line_base + s_z80_off;
}

/* Z80 position bookkeeping. Within scanline L the Z80 has executed up to
 * line-relative Z80 cycle (s_z80_line_target + z80_cycle_debt), i.e. master
 * cycle s_line_base + that * MASTER_PER_Z80: s_z80_line_target is 0 until this
 * line's step_z80 slice and Z80_PER_LINE after it. It is re-derived at every
 * scanline start, so it is never live across a wall-frame boundary (where
 * snapshots, rollback digests and co-sim hashes sample) and carries no state;
 * z80_cycle_debt, which does, is already part of the machine image. */
static uint32_t s_z80_line_target = 0;
/* Monotonic count of Z80 cycles executed by this process. Progress witness
 * for glue.c's bounded no-progress poll fallback, compared only within one
 * interrupt service; never feeds simulation otherwise. */
static uint64_t s_z80_progress = 0;
/* [Z80-SYNC] always-on counters (see machine_z80_sync_to). */
static uint64_t s_z80_sync_calls, s_z80_sync_runs, s_z80_sync_cycles,
                s_z80_sync_halted, s_z80_sync_halted_cycles, s_z80_sync_capped;
/* Boogerman engine patch: index (relative to the current wall frame) of the
 * last Z80 vblank IRQ asserted, -1 = none. machine_z80_sync_to asserts every
 * frame boundary the Z80's time crosses (a multi-frame atomic handler must
 * give the Z80 its periodic IRQs, as on HW); the scheduler asserts frame 0.
 * Reset at line 0. */
static int s_z80_irq_frame = -1;

/* Z80 can execute now: not held in reset and the 68K does not own its bus.
 * Applies a reset pulse the 68K made while it was halted. */
static int z80_no_bus_halt = -1;
static int z80_ready(GenesisMachine *m)
{
    if (z80_no_bus_halt < 0) {
#ifdef GENESIS_ENGINE_ONLY
        /* Public double-click engine build: the guest-driven boot handshake
         * needs this without any env setup; GENESIS_Z80_NO_BUS_HALT=0 bisects. */
        const char *e = getenv("GENESIS_Z80_NO_BUS_HALT");
        z80_no_bus_halt = e ? *e != '0' : 1;
#else
        z80_no_bus_halt = getenv("GENESIS_Z80_NO_BUS_HALT") != NULL;
#endif
    }
    /* Boogerman test knob: let the polling-driven Z80 run even while the 68K
     * holds busreq (models the Z80 finishing internal-RAM work during brief
     * arbitration). Default off (correct halt-on-busreq). */
    if (!m->bus.z80_reset_off || (m->bus.z80_busreq && !z80_no_bus_halt)) return 0;
    /* The 68K pulsed the Z80 reset line while halted — restart the core at
     * $0000 now that it's released, so it runs the freshly-uploaded driver
     * from its entry point (not from a stale, pre-upload PC). */
    if (m->bus.z80_reset_pending) {
#ifdef GENESIS_Z80_RECOMP
        z80_recomp_reset();
        z80_recomp_mirror_to_interpreter(&m->z80);
#else
        z80_own_reset(&m->z80);
#endif
        m->bus.z80_reset_pending = 0;
    }
    return 1;
}

/* TEMP DEBUG (Boogerman M3): env-gated Z80 instruction ring, dumped at exit.
 * Reveals the exact spin loop / register state at a crash. Off by default. */
static struct { uint16_t pc; uint8_t op, a, f, b, c, h, l; } s_zi[4096];
static unsigned s_zi_n;
static int s_zi_on = -1;
/* TEMP DEBUG (M3): tally of key sound-driver PCs to see which routines run. */
static const uint16_t s_key_pc[] = { 0x1000,0x1017,0x10A7,0x10B4,0x11BE,0x1230,
                                     0x16E0,0x174C,0x1788,0x0C95,0x0038 };
static uint64_t s_key_cnt[11];
static void z80_insn_trace_dump(void)
{
    for (unsigned k = 0; k < 11; k++)
        fprintf(stderr, "[Z80-KEY] %04X count=%llu\n", s_key_pc[k],
                (unsigned long long)s_key_cnt[k]);
    unsigned n = s_zi_n < 200 ? s_zi_n : 200;
    unsigned start = s_zi_n - n;
    for (unsigned i = 0; i < n; i++) {
        const unsigned idx = (start + i) & 4095;
        fprintf(stderr, "[Z80-INSN] %04X op=%02X A=%02X F=%02X BC=%02X HL=%02X\n",
                s_zi[idx].pc, s_zi[idx].op, s_zi[idx].a, s_zi[idx].f,
                (unsigned)(s_zi[idx].b << 8 | s_zi[idx].c),
                (unsigned)(s_zi[idx].h << 8 | s_zi[idx].l));
    }
}
static inline void z80_insn_record(z80 *z)
{
    if (s_zi_on < 0) {
        s_zi_on = getenv("GENESIS_Z80_INSN_TRACE") != NULL;
        if (s_zi_on) atexit(z80_insn_trace_dump);
    }
    if (!s_zi_on) return;
    const unsigned idx = s_zi_n & 4095;
    s_zi[idx].pc = z->pc;
    s_zi[idx].op = z->read_byte(z->userdata, z->pc);
    s_zi[idx].a = z->a;
    s_zi[idx].f = (uint8_t)((z->sf << 7) | (z->zf << 6) | (z->yf << 5) | (z->hf << 4) |
                            (z->xf << 3) | (z->pf << 2) | (z->nf << 1) | z->cf);
    s_zi[idx].b = z->b; s_zi[idx].c = z->c; s_zi[idx].h = z->h; s_zi[idx].l = z->l;
    s_zi_n++;
    for (unsigned k = 0; k < 11; k++)
        if (z->pc == s_key_pc[k]) { s_key_cnt[k]++; break; }
}

/* Execute Z80 instructions from line-relative cycle `done` until it reaches
 * `target`; returns the cycle reached (>= target: the last instruction may
 * overshoot). Each instruction's chip writes stamp at its start cycle. */
static uint32_t z80_run_span(GenesisMachine *m, uint32_t done, uint32_t target)
{
    uint32_t start = done;
#ifndef GENESIS_Z80_RECOMP
    m->z80.cyc = 0;            /* per-slice t-state counter (kept bounded) */
#endif
#if defined(GENESIS_Z80_RECOMP) && !defined(GENESIS_Z80_STEP_PUBLICATION_REFERENCE)
    done=z80_recomp_run_slice(done,target,&s_z80_off,MASTER_PER_Z80);
#else
    while (done < target) {
        /* Stamp chip writes made by this instruction at its start cycle
         * (master) — machine_z80_stamp() reads this for the event queue. */
        s_z80_off = done * MASTER_PER_Z80;
#ifdef GENESIS_Z80_RECOMP
        done+=z80_recomp_step_one();
#else
        unsigned long c0 = m->z80.cyc;
        z80_insn_record(&m->z80);
        z80_step(&m->z80);     /* one instruction, then interrupt processing */
        done += (uint32_t)(m->z80.cyc - c0);
#endif
    }
#endif
    if (done > start) s_z80_progress += done - start;
    return done;
}

/* Bring the Z80 up to master cycle `master_now` of the current wall frame
 * (the 68K's own time, STAMP_68K) before a 68K access to the Z80 domain made
 * inside an atomically-executed interrupt handler.
 *
 * The scheduler runs a V-int/H-int handler to completion between two Z80
 * slices, so without this the Z80 stays frozen at the delivery line for the
 * whole handler while the 68K's clock runs on. On hardware the two CPUs run
 * concurrently: a handler that stops the Z80, finds it mid-way through a
 * shared-resource sequence (Sonic 1's DAC driver flags each YM $2A
 * address/data pair in Z80 RAM $1FFD bit 7), releases the bus and retries,
 * sees the Z80 finish the sequence. Frozen, the retry can never succeed, and
 * the old shortcut that answered such reads with 0 let the handler overwrite
 * the YM address latch the Z80 was about to use (the Sonic 1 random beep:
 * the Z80's DAC byte landed in $28 key-on). Executing the Z80 for the elapsed
 * time restores the handshake for every title and every Z80-domain access.
 *
 * Time while the Z80 is halted (68K owns the bus, or reset held) passes
 * without execution, as on hardware: the position advances to `master_now`.
 * The cycles executed here are credited to z80_cycle_debt, so the following
 * scanline slices skip them: the Z80 runs the same instruction stream at the
 * same timeline positions, its chip-write stamps stay monotonic across the
 * handler, and its per-frame cycle budget is unchanged. Stamps past the wall
 * frame are legal: the mixer defers them to the following drains (the same
 * multi-frame spreading that carries a long handler's 68K writes). Sonic 1's
 * level V-int routinely runs 40+ lines past line 225, so a frame-end cap is
 * wrong. The position is capped instead at the next Z80 vblank-IRQ assertion
 * the scheduler has not made yet — the Z80 must not execute past an IRQ it
 * cannot see. Only a multi-frame handler (Sonic 1's SEGA PCM V-int) can reach
 * that; it is counted, and glue.c's bounded no-progress fallback covers a
 * poll that waits on a capped Z80. */
/* TEMP DEBUG (Boogerman M2): remove after handshake fix. */
static struct { uint32_t now, want, have, done; uint16_t pc;
                uint8_t kind, asrt, iff; } s_tr[512];
static int s_tr_n;
static void z80_sync_trace_dump(void)
{
    static const char *kn[5] = { "early-base", "early-have", "HALTED", "run", "step" };
    for (int i = 0; i < s_tr_n; i++)
        fprintf(stderr, "[Z80-TRACE] %s now=%u want=%u have=%u done=%u asrt=%u pc=$%04X iff=%u\n",
                kn[s_tr[i].kind], s_tr[i].now, s_tr[i].want, s_tr[i].have,
                s_tr[i].done, s_tr[i].asrt, s_tr[i].pc, s_tr[i].iff);
}

/* Boogerman boot-assist: scale the in-service Z80 share by the same
 * GENESIS_Z80_OVERCLOCK factor as the per-line budget (s_z80_line_target is
 * already scaled), so a long boot V-int handler lets the Z80 finish fast. */
static uint32_t z80_sync_overclock(void)
{
    static uint32_t oc;
    if (!oc) { const char *e = getenv("GENESIS_Z80_OVERCLOCK");
               oc = e ? (uint32_t)strtoul(e, 0, 10) : 0; if (!oc) oc = 1; }
    return oc;
}

/* Boogerman s107: implicit bus arbitration. On hardware the Z80 halts for the
 * duration of EVERY 68K access to the Z80 bus, not only while BUSREQ is held:
 * the access window passes without Z80 execution. glue.c's per-access choke
 * point calls this after machine_z80_sync_to to insert that no-execution
 * window into the Z80 timeline; every later sync (lockstep sub-chunks,
 * FULL_SYNC, atomic service) then respects it through z80_cycle_debt. Without
 * it the forward-synced Z80 runs ~10% fast during boot polls (s106: sound-init
 * ready wait 57 V-ints vs the oracle's 64). Position-only advance, mirroring
 * the HALTED branch of machine_z80_sync_to. */
static uint64_t s_z80_arb_cycles;
void machine_z80_halt_to(uint32_t master_now)
{
    GenesisMachine *m = &g_machine;
    if (master_now <= s_line_base) return;
    uint32_t want = ((master_now - s_line_base) * z80_sync_overclock()) / MASTER_PER_Z80;
    uint32_t have = s_z80_line_target + m->z80_cycle_debt;
    if (want <= have) return;
    m->z80_cycle_debt = want - s_z80_line_target;
    s_z80_arb_cycles += want - have;
}

/* s110: GENESIS_Z80_VDP_PAUSE RETIRED — measured inert twice (s109 ur6~=ur6p
 * full-lockstep, s110 p0s~=p1s boot-only: insns delta 130/45.7M, markers
 * identical). The stamp is the plain wall-frame-relative 68K master clock. */
uint32_t machine_z80_sync_stamp(void)
{
    return g_audio_cycle_counter * 7u + g_68k_stamp_rebase;
}

void machine_z80_sync_to(uint32_t master_now)
{
    GenesisMachine *m = &g_machine;
    /* The scheduler asserts the Z80 vblank IRQ after the Z80 slice of the
     * first vblank line (machine_run_frame_ex), i.e. at the end of that line.
     * The next assertion still ahead of the Z80's line is this frame's when
     * that point has not been reached yet, else the next frame's. */
    const uint32_t irq_at = ((uint32_t)gvdp_screen_height(&m->vdp) + 1u) * MASTER_PER_LINE;
    const uint32_t frame_master = LINES_TOTAL * MASTER_PER_LINE;
    /* Boogerman engine patch: assert every periodic Z80 vblank IRQ whose
     * assertion point the requested time crosses. The scheduler's own assert
     * only runs between scanlines, so an atomic multi-frame handler (Boogerman's
     * boot sound-init waits on the Z80) would otherwise cap the Z80 at one
     * frame and starve it. master_now is wall-frame-relative, so frame indices
     * are 0-based within the current wall frame. */
    if (z80_ready(m)) {
        while (master_now >= (uint32_t)(s_z80_irq_frame + 1) * frame_master + irq_at) {
#ifdef GENESIS_Z80_RECOMP
            z80_recomp_assert_irq();
#else
            m->z80.int_pending = 1;
#endif
            s_z80_irq_frame++;
        }
    }
    const uint32_t cap = (uint32_t)(s_z80_irq_frame + 1) * frame_master + irq_at;
    s_z80_sync_calls++;
    int clamped = master_now > cap;
    if (clamped) master_now = cap;
    /* TEMP DEBUG (Boogerman M2): remove after handshake fix. Ring buffer is
     * written during simulation (no I/O, no timing perturbation) and dumped
     * by an atexit hook so a crash run still yields the trace. */
    static int s_tr_on = -1;
    if (s_tr_on < 0) {
        s_tr_on = getenv("GENESIS_Z80_SYNC_TRACE") != NULL;
        if (s_tr_on) atexit(z80_sync_trace_dump);
    }
    int trace = s_tr_on && s_tr_n < 512 && master_now >= irq_at;
#define TR_RECORD(k, w, h, d) do { if (trace) { \
        s_tr[s_tr_n].now = master_now; s_tr[s_tr_n].want = (w); \
        s_tr[s_tr_n].have = (h); s_tr[s_tr_n].done = (d); \
        s_tr[s_tr_n].pc = (uint16_t)m->z80.pc; s_tr[s_tr_n].kind = (k); \
        s_tr[s_tr_n].asrt = (uint8_t)(s_z80_irq_frame >= 0); \
        s_tr[s_tr_n].iff = (uint8_t)m->z80.iff1; s_tr_n++; } } while (0)
    if (master_now <= s_line_base) { TR_RECORD(0, 0, 0, 0); return; }
    uint32_t want = ((master_now - s_line_base) * z80_sync_overclock()) / MASTER_PER_Z80;
    uint32_t have = s_z80_line_target + m->z80_cycle_debt;
    if (want <= have) { TR_RECORD(1, want, have, 0); return; }
    if (!z80_ready(m)) {
        /* Halted: no instruction can observe the clamp (Sonic 1's SEGA PCM
         * handler holds the bus for ~2 s of 68K time and lands here). */
        m->z80_cycle_debt = want - s_z80_line_target;
        s_z80_sync_halted++;
        s_z80_sync_halted_cycles += want - have;
        TR_RECORD(2, want, have, 0);
        return;
    }
    if (clamped) s_z80_sync_capped++;   /* a running Z80 stopped short of the 68K */
    uint32_t done = z80_run_span(m, have, want);
    m->z80_cycle_debt = done - s_z80_line_target;
    s_z80_sync_runs++;
    s_z80_sync_cycles += done - have;
    TR_RECORD(3, want, have, done);
#undef TR_RECORD
}

uint64_t machine_z80_progress(void) { return s_z80_progress; }

void machine_z80_sync_stats(uint64_t out[7])
{
    out[0] = s_z80_sync_calls;  out[1] = s_z80_sync_runs;
    out[2] = s_z80_sync_cycles; out[3] = s_z80_sync_halted;
    out[4] = s_z80_sync_capped; out[5] = s_z80_sync_halted_cycles;
    out[6] = s_z80_arb_cycles;
}

static void step_z80(GenesisMachine *m, uint32_t target)
{
    /* TEMP DEBUG (Boogerman M2): remove after handshake fix. */
    if (getenv("GENESIS_Z80_SYNC_TRACE") && s_tr_n < 512 &&
        g_snd_frame >= 2 && g_snd_frame <= 4) {
        s_tr[s_tr_n].now = g_snd_frame; s_tr[s_tr_n].want = target;
        s_tr[s_tr_n].have = m->z80_cycle_debt;
        s_tr[s_tr_n].done = (uint32_t)(m->bus.z80_busreq | (m->bus.z80_reset_off << 1) |
                                       (m->bus.z80_reset_pending << 2));
        s_tr[s_tr_n].pc = (uint16_t)m->z80.pc;
        s_tr[s_tr_n].kind = 4; s_tr[s_tr_n].asrt = (uint8_t)z80_ready(m);
        s_tr[s_tr_n].iff = (uint8_t)m->z80.iff1; s_tr_n++;
    }
    if (!z80_ready(m)) return;
    int pend_before =
#ifdef GENESIS_Z80_RECOMP
        z80_recomp_irq_pending();
#else
        m->z80.int_pending ? 1 : 0;
#endif
    uint32_t done = z80_run_span(m, m->z80_cycle_debt, target);
    m->z80_cycle_debt = done - target;
#ifdef GEN_DEV_TRACE
    /* [SND-TRACE] V-int acceptance: pending fell 1->0 during this slice. */
    if (g_snd_trace && pend_before &&
#ifdef GENESIS_Z80_RECOMP
        !z80_recomp_irq_pending() &&
#else
        !m->z80.int_pending &&
#endif
        g_snd_frame >= SND_TRACE_START_FRAME)
        snd_evt(SND_VACCEPT);
#else
    (void)pend_before;
#endif
}

typedef struct NativeRowContext {
    GVDP *vdp;
    int line, width, ready, indices_ready;
    uint8_t *indices;
    uint32_t *pixels;
    const GVDPRasterRow *raster;
} NativeRowContext;

static void native_row_prepare(NativeRowContext *r)
{
    if(r->indices_ready)return;
    r->width=r->raster ? gvdp_compose_captured(r->raster,r->indices) :
                         gvdp_render_scanline(r->vdp,r->line,r->indices);
    const uint32_t *host_palette=r->raster ? r->raster->host_palette : gvdp_host_palette();
    if(host_palette)memcpy(s_cram_argb+GVDP_HOST_PALETTE_BASE,host_palette,
        GVDP_HOST_PALETTE_SIZE*sizeof(uint32_t));
    else if(gvdp_ext_active())for(int k=0;k<GVDP_EXT_LINES*16;++k)
        s_cram_argb[GVDP_HOST_PALETTE_BASE+k]=bgr9_to_argb(gvdp_ext_color(r->line,1+k/16,k%16),0);
    r->indices_ready=1;
}
static const uint32_t *native_row_fetch(void *ctx)
{
    NativeRowContext *r=(NativeRowContext *)ctx;
    if(!r->ready){native_row_prepare(r);genesis_pixels_expand(r->pixels,r->indices,r->width,
        s_cram_argb,GVDP_OUTPUT_PALETTE_SIZE,0xff000000u);r->ready=1;}
    return r->pixels;
}
void genesis_indexed_sink_adapter(void *ctx,int line,const uint32_t *argb,int width)
{
    GenesisIndexedSink *pixels=(GenesisIndexedSink *)ctx;
    if(pixels && pixels->argb)pixels->argb(pixels->user,line,argb,width);
}

void machine_run_frame_ex(GenesisScanlineSink sink, void *user,
                          const GenesisScanlineProducer *producer)
{
    GenesisMachine *m = &g_machine;
    GenesisIndexedSink *pixels=sink==genesis_indexed_sink_adapter?(GenesisIndexedSink *)user:NULL;
    void *producer_user=pixels?pixels->user:user;
    int active_h = gvdp_screen_height(&m->vdp);
    static uint8_t  idxbuf[GVDP_MAX_WIDTH];
    static uint32_t rowbuf[GVDP_MAX_WIDTH];
    static GVDPRasterRow raster;

    for (int line = 0; line < LINES_TOTAL; line++) {
        unsigned irq = gvdp_begin_scanline(&m->vdp, line);
        g_snd_line = (unsigned)line;   /* [SND-TRACE] */
        s_line_base = (uint32_t)line * MASTER_PER_LINE;
        s_z80_off   = 0;   /* 68K writes during the chunk below land at the line start */
        s_z80_line_target = 0;   /* Z80 sits at line-relative z80_cycle_debt */
        if (line == 0) s_z80_irq_frame = -1;

        /* Advance the recompiled 68K ~one scanline (it parks at WaitForVBlank).
         * Boogerman LOCKSTEP rework (env GENESIS_LOCKSTEP): interleave small 68K
         * sub-chunks with a Z80 sync after each, so the two CPUs run concurrently
         * at the hardware ratio even inside tight non-bus handshake loops (the
         * boot sound-init wait). Default = single chunk (legacy). */
        {
            /* s110: GENESIS_LOCKSTEP values: 1 = sub-chunk lockstep for the
             * whole run; boot = lockstep only until the boot gate (FF0288!=0,
             * same gate as the VDP wait) then single chunk; 0/off = legacy
             * single chunk. Unset = region default (US boot-only, PAL full).
             * GENESIS_LOCKSTEP_CHUNK tunes the sub-chunk span (default 64). */
            static int ls_mode = -1;
            static uint32_t chunk = 64;
            if (ls_mode < 0) {
                const char *e = getenv("GENESIS_LOCKSTEP");
                if (e && *e) {
                    if (!strcmp(e, "0") || !strcmp(e, "off")) ls_mode = 0;
                    else if (!strcmp(e, "boot")) ls_mode = 2;
                    else ls_mode = 1;
                } else ls_mode = g_genesis_pal ? 1 : 2;
                const char *c = getenv("GENESIS_LOCKSTEP_CHUNK");
                if (c) {
                    uint32_t v = (uint32_t)strtoul(c, 0, 10);
                    if (v && v <= M68K_PER_LINE) chunk = v;
                }
            }
            if (ls_mode == 1 || (ls_mode == 2 && !glue_boot_done())) {
                for (uint32_t k = 0; k < M68K_PER_LINE; k += chunk) {
                    uint32_t n = (M68K_PER_LINE - k) < chunk ? (M68K_PER_LINE - k) : chunk;
                    glue_run_game_chunk(n);
                    machine_z80_sync_to(machine_z80_sync_stamp());
                }
            } else {
                glue_run_game_chunk(M68K_PER_LINE);
            }
        }

        /* If a prior V-int was latched while the 68K had IRQs masked (e.g. a
         * move #$2700,sr screen transition), deliver it now that the chunk above
         * may have dropped the mask — keeps v_vblank_count in step with the
         * oracle instead of losing the masked V-int. */
        glue_own_vint_service_latched(&m->vdp);
        glue_own_hint_service_latched(&m->vdp);

        /* Step the Z80 (SMPS driver) for its share of the line.
         * Boogerman BOOT-ASSIST: GENESIS_Z80_OVERCLOCK (default 1) multiplies the
         * per-line Z80 budget so a polling-driven boot driver finishes its
         * FM/DAC init between V-ints instead of being starved by bus arbitration.
         * Audio timing fidelity is deferred to M3/M4. */
        {
            static uint32_t oc;
            if (!oc) { const char *e = getenv("GENESIS_Z80_OVERCLOCK");
                       oc = e ? (uint32_t)strtoul(e, 0, 10) : 0; if (!oc) oc = 1; }
            uint32_t zt = Z80_PER_LINE * oc;
            step_z80(m, zt);
            s_z80_line_target = zt;   /* halted or not, the line's time passed */
        }

        /* Deliver interrupts to the 68K (and the Z80 at vblank). */
        if (irq & GVDP_IRQ_VBLANK) {
            /* Assert the Z80 vblank IRQ and LEAVE it pending — the Z80 takes it
             * on a later step_z80 (when IFF1 is enabled) and superzazu clears
             * int_pending on accept. The old code de-asserted immediately with
             * no Z80 step in between, so the Z80 never took the interrupt: its
             * $0038 handler never ran, the SMPS driver's main loop waited
             * forever on the per-frame flag the handler sets (e.g. Z80 RAM
             * $1C30), and no music played. */
#ifdef GEN_DEV_TRACE
            /* [SND-TRACE] pending_was=1 means last frame's V-int was never
             * accepted (sticky stack-up) — the suspected phase divergence. */
            if (g_snd_trace && g_snd_frame >= SND_TRACE_START_FRAME) {
                SndEvt *e = snd_evt(SND_VASSERT);
#ifdef GENESIS_Z80_RECOMP
                e->v1 = z80_recomp_irq_pending();
                e->v2 = z80_recomp_iff1();
#else
                e->v1 = m->z80.int_pending ? 1 : 0;   /* pending_was */
                e->v2 = m->z80.iff1        ? 1 : 0;   /* iff1        */
#endif
            }
#endif
            if (s_z80_irq_frame < 0) {
#ifdef GENESIS_Z80_RECOMP
                z80_recomp_assert_irq();
#else
                m->z80.int_pending = 1;   /* level-triggered vblank IRQ assert */
#endif
                s_z80_irq_frame = 0;
            }
            glue_own_interrupt(6, &m->vdp);
        }

        /* Render + emit active scanlines. In interlace mode 2 each raster
         * line yields TWO output rows (the even and odd fields' lines,
         * rendered progressively into a 448-row frame). */
        /* Rendering is NOT presentation-only: sprite evaluation sets the
         * status register's sprite-overflow and sprite-collision flags, which
         * the 68K reads. A NULL sink (a rollback replay) therefore still
         * evaluates sprites on every line. Background fetch/composition and
         * host drawing have no guest-visible side effects and can be omitted
         * when no output is requested (found by the determinism probe,
         * 2026-09-25: replays without rendering forked in the vdp partition
         * in 1-2 of 691 dense probe passes per game). */
        if (line < active_h) {
            int dbl = gvdp_interlace_double(&m->vdp);
            for (int sub = 0; sub <= dbl; sub++) {
                int row = (line << dbl) + sub;
                if (!sink) {
                    gvdp_evaluate_scanline(&m->vdp, row);
                    continue;
                }
                NativeRowContext native = { &m->vdp, row, 0, 0, 0, idxbuf, rowbuf, NULL };
                int custom = producer ? producer->enabled(producer_user) : 0;
                if (custom) {
                    /* Requested layers evaluate native sprites and consume
                     * presentation providers once. Their pixels/masks/colors
                     * survive deferred native composition. The legacy path
                     * retains its original sticky-status evaluation. */
                    if (custom & 2) {
                        if (gvdp_capture_presented_scanline(&m->vdp, row, &raster))
                            native.raster = &raster;
                        else
                            native_row_fetch(&native);
                    } else gvdp_evaluate_scanline(&m->vdp, row);
                    producer->render(producer_user, &m->vdp, row, gvdp_active_width(&m->vdp),
                                     native_row_fetch, &native, native.raster);
                } else {
#if GENESIS_FINAL_PIXEL_PIPELINE
                    if(pixels && pixels->indexed) {
                        native_row_prepare(&native);
                        if(!pixels->accepts || pixels->accepts(pixels->user,row,native.width)) {
                            pixels->indexed(pixels->user,row,native.indices,native.width,s_cram_argb);
                            continue;
                        }
                    }
#endif
                    const uint32_t *argb=native_row_fetch(&native);
                    sink(user,row,argb,native.width);
                }
            }
        }

        /* IRQ4 follows the completed active scanline. Its palette/plane
         * writes affect the next row, including a counter of223 used to
         * prepare an offscreen water palette after the last visible row. */
        if (irq & GVDP_IRQ_HBLANK) glue_own_interrupt(4, &m->vdp);

        m->master_cycle += MASTER_PER_LINE;
    }
    g_snd_frame++;   /* [SND-TRACE] */
}

void machine_run_frame(GenesisScanlineSink sink, void *user)
{
    machine_run_frame_ex(sink, user, NULL);
}
