/* Boogerman host-side widescreen presentation adapter (s141, M6 stage 2c).
 *
 * DECISION (s141, deferred from s140): the BG is a SLIDING tile window
 * (42-column right refresh func_0018C2, -2 left seam func_0018FC, anchor
 * FF06D0), so the 64px/side margins sample stale plane cells mid-level.
 * Guest-side count/anchor widening was REJECTED: it adds DMA/instruction
 * cycles per scroll step (ON frame-pacing drift vs the frame-indexed route
 * markers, breaking the guest-exact contract held since s138) and a 448px
 * view plus margins needs ~72 columns while the plane ring is 64 cells
 * (FF05C4 mask). Instead this adapter synthesizes the margin plane pixels
 * at present time from the guest's FULL decompressed tile maps, read-only:
 *   plane A map base long FF0A38, plane B map base long FF0A40
 *   (uploader func_001A9A @001B58/001B88; register-2/3 init @005198/0051A6
 *   proves FF0A6E->plane A, FF0A70->plane B),
 *   row stride word FF06C4, map width/height FF0A78/FF0A7A,
 *   wrap flags FF0A7C (bit1 horizontal wrap mask, bit3 vertical; clear =>
 *   clamp to edge, per the guest's own 001B1A-001B4C clamp).
 * Tile patterns are fully VRAM-resident (level-load DMA); the uploader only
 * streams name-table words. World coords = camX FF0698 / camY FF069A plus
 * the output pixel offset; both planes scroll 1:1 (same column index feeds
 * both maps).
 *
 * RE (s141 probes + s142 generated-uploader confirmation): plane A is the
 * level-sized sliding-window layer, a 2x2 META-TILE map: cell map base long
 * FF0A38, byte stride FF06C4 (=2*mw), meta width/height FF0A78/7A, wrap
 * flags FF0A7C (bit1/bit3 set = wrap mask, clear = clamp to edge, per the
 * guest's own 001B1A-001B4C clamp). Grid EVEN-aligned both axes (meta m
 * covers cells 2m,2m+1; func_001A2A converts cell->meta with ASR #1).
 * Expansion table FF0A3C holds 4 plane words per meta [even-left,
 * even-right, odd-left, odd-right]; attributes come ONLY from the table
 * word (map word masked 0x3FF) + bias FF0694 (uploader func_001A9A; row
 * tables FF06F8/FF0738 DMA'd to the plane A ring). Plane A hscroll
 * leads/lags FF0698 by a few px (s142 probe: -6 at camX=2003) => world
 * coords apply the hscroll/vscroll register delta, not camX/camY directly.
 * Tile patterns fully VRAM-resident (level-load DMA); only name-table words
 * stream. Plane B is a small WRAPPING parallax backdrop (map FF0A40, table
 * FF0A44, bias FF0696, stride FF06CE, 32x16 metas, flags FF0A88=wrap;
 * func_0022B4, same meta model) synthesized in plane space
 * (x - hscroll_b, line + vsram_b) with wrap. At the right camera bound the
 * exit preload re-decompresses the NEXT level into the map RAM while the
 * raster still shows this level (s142 probe f13000: mwA 341->115);
 * map/VRAM divergence inside the maintained window detects that and the
 * margins repeat the center's screen-edge column. Otherwise the bounds
 * clamp to the window edge (FF06D0+0x2A right / FF06D0 left; the map
 * carries a filler strip beyond the window); mid-level margins use true
 * map synthesis. EU uses identical RAM addresses.
 *
 * STATUS s144: widescreen is OPT-IN (spec video_default NULL; launcher row
 * labelled experimental) after user feedback: the 448x224 canvas is 2:1, not
 * the labelled 16:9, and synthesized margins can miscontinue the level when
 * backtracking (tile-window residency); both fixes deferred in ROADMAP.
 * s144 adds host-only high-refresh presentation (stage 2e): capture copies
 * completed presented rows into owned snapshots; interpolate blends
 * previous->latest by phase for the runner's 120/144/display-rate present
 * loop. Guest never touched; rate 0 => no capture, byte-identical present.
 *
 * STATUS s147 (deferred 2d closed): aspect fixed — 400x224 canvas (~true
 * 16:9; runner logical size follows the adapter canvas, <1% vertical
 * stretch full-bleed), cull/camera clamps follow g_ws_margin=40. Margin
 * continuity root-caused with GENESIS_BV_DEBUG=3/4: the RAM map is complete
 * in both scroll directions (no filler mid-level); synthesized margin
 * words/pixels match the guest's own past center with 0 mismatches while
 * backtracking (swamps + sewers). Residuals are animated tiles (live global
 * VRAM animation frame = authentic) and the level-bounds edge repeat (guest
 * clamp semantics). EXPERIMENTAL label dropped; still opt-in, OFF default.
 *
 * STATUS s142: synthesis DEFAULT ON whenever widescreen is on (escape hatch
 * GENESIS_WS_BGSYN=0 => stage-1 native wrap margins). The s141 phase
 * residual is closed: even-aligned grid + row-major word order + hscroll
 * delta reproduce the captured center 0/320 on both planes mid-level
 * (GENESIS_BV_DEBUG self-check); the right-bound map switch uses the
 * edge-repeat fallback. Fidelity: the guest is never written.
 * width() publishes g_ws_margin (the
 * same per-frame signal the legacy VDP path wrote) so the s139/s140 cull and
 * camera sites behave identically; the VDP ws extra/canvas knobs are set
 * here so sprite evaluation and pillarbox bars keep the stage-1 semantics.
 * The native 320px center composes from the unmodified raster capture; only
 * margin plane indices are replaced, then sprites/priority/shadow compose
 * exactly as native (packed index = priority<<7 | opaque<<6 | palette*16 |
 * nibble, per fetch_plane_span). ARGB expansion uses the same DAC ladder as
 * the machine's CRAM cache => center byte-identical to the legacy path.
 * Off => configure("off") => enabled()==0 => width 0 => legacy native path,
 * byte-identical 4:3.
 */
#include "boogerman_video.h"
#include "app_config.h"
#include "game_layout.h"
#include "genesis_runtime.h"
#include "genesis_machine.h"
#include "genesis_host_mem.h"
#include "genesis_vdp.h"
#include "genesis_dac.h"
#include "genesis_frame_pixels.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* s147 (deferred 2d aspect fix): 5 cells/side => 400x224 canvas, 1.786:1 ~
 * true 16:9 (was 8 cells / 448x224 = 2:1, letterboxed in the 16:9 window).
 * g_ws_margin publishes 40, so the s139 cull and s140 camera-clamp sites
 * follow the canvas automatically. */
#define BV_CELLS 5
#define BV_CANVAS (320 + 2 * BV_CELLS * 8)

static int s_on;
/* s142: host BG margin synthesis DEFAULT ON with widescreen (phase closed:
 * even-aligned meta grid, row-major expansion words, hscroll delta; see
 * header). Escape hatch GENESIS_WS_BGSYN=0 keeps the stage-1 native wrap
 * margins. */
static int s_bgsyn;

static int env_ws_on(void) {
    const char *e = getenv("GENESIS_WIDESCREEN");
    return e && (e[0] == '1' || e[0] == 'y' || e[0] == 'Y' ||
                 e[0] == 't' || e[0] == 'T' ||
                 ((e[0] == 'o' || e[0] == 'O') && (e[1] == 'n' || e[1] == 'N')));
}

static int bv_configure(const char *mode) {
    if (!mode) return 0;
    if (strcmp(mode, "off") != 0 && strcmp(mode, "fit") != 0 &&
        strcmp(mode, "stage") != 0 && strcmp(mode, "adaptive") != 0 &&
        !strchr(mode, ':'))
        return 0;
    const char *bs = getenv("GENESIS_WS_BGSYN");
    s_bgsyn = !bs || bs[0] != '0';
    int new_on = strcmp(mode, "off") != 0 || env_ws_on();
    if (new_on != s_on)
        fprintf(stderr, "[BOOGERMAN-VIDEO] %s\n", new_on
                ? (s_bgsyn ? "ON (400px canvas, BG margin synthesis ON)"
                           : "ON (400px canvas, BG margins stage-1 wrap)")
                : "OFF (native 4:3)");
    s_on = new_on;
    if (!s_on) {
        g_ws_margin = 0;
        gvdp_set_ws_extra(0);
        gvdp_set_ws_canvas(0);
    }
    return 1;
}

static int bv_enabled(void) { return s_on; }

/* Per-frame margin decision, mirroring the legacy gate in main.c
 * (widescreen_update_for_frame): exact eligible-mode match, level-started
 * and two-player guards from the layout. Publishes g_ws_margin for the
 * recomp/hook widening sites and arms the VDP content/canvas knobs. */
static int bv_width(int dw, int dh, int nw, int nh) {
    (void)dw; (void)dh; (void)nw; (void)nh;
    if (!s_on) return 0;
    int cells = BV_CELLS;
    if (g_game_layout.ws_max_extra_cells > 0 &&
        cells > g_game_layout.ws_max_extra_cells)
        cells = g_game_layout.ws_max_extra_cells;
    int eligible = 1;
    if (g_game_layout.game_mode_addr) {
        const uint8_t *modes = g_game_layout.ws_eligible_mode_count
            ? g_game_layout.ws_eligible_modes : g_game_layout.level_modes;
        int n = g_game_layout.ws_eligible_mode_count
            ? g_game_layout.ws_eligible_mode_count : g_game_layout.level_mode_count;
        if (n > 0) {
            uint8_t mode = glue_peek8(g_game_layout.game_mode_addr);
            eligible = 0;
            for (int i = 0; i < n; i++)
                if (modes[i] == mode) { eligible = 1; break; }
        }
    }
    if (eligible && g_game_layout.ws_level_started_addr &&
        glue_peek8(g_game_layout.ws_level_started_addr) == 0)
        eligible = 0;
    if (eligible && g_game_layout.ws_two_player_addr &&
        glue_peek16(g_game_layout.ws_two_player_addr) != 0)
        eligible = 0;
    int extra = eligible ? cells * 8 : 0;
    g_ws_margin = extra;
    gvdp_set_ws_extra(extra);
    gvdp_set_ws_canvas(BV_CANVAS);
    gvdp_set_ws_bar_black(1);
    return BV_CANVAS;
}

/* s148 M7b: opt-in cheats, applied once per guest frame at frame preparation
 * (renderer_enabled is sampled unconditionally by game_video_prepare_frame
 * before machine_run_frame, in every mode/target). A fixed V-int-entry PC hook
 * was tried first and refuted: the boot/title handler is 004DF0 (cart vector)
 * but gameplay delivers a different entry, so pins never applied mid-level.
 * Writes only while the matching [cheats] knob is on; all off => zero writes,
 * guest untouched. Defined here (not the engine adapter) so every target that
 * links this adapter resolves the symbol. */
static int bv_cheats_on(void) {
    return g_app_config.cheat_lives || g_app_config.cheat_health ||
           g_app_config.cheat_ammo || g_app_config.cheat_burps;
}

/* s150 (F-005): the s148 pins were WORD writes into BYTE fields, so the
 * big-endian store zeroed the actual field byte (lives HUD x0 while the
 * game-over check CMPI.W #0,(FF022E) at 00A234 saw 0x0002; ammo byte 0 =>
 * cannot flick), and "health" FF023E is the burp meter, not the life counter.
 * Corrected pins (RAM map s150):
 *  - lives FF022E: BCD BYTE, floored at the starting 2 (1-ups kept).
 *  - health: the cape hit counter is the WORD at FF1A3E (player ctx+0x30):
 *    2=red, 1=yellow, 3=flickering (extra cape), 0=death/respawn. Contact
 *    hits do SUB.W D0,(48,A0) clamped at 0 (0036E4/003734/003780); reinit
 *    007FD8 restores 2. Floor 1->2 so a hit can never reach 0; 3 is kept.
 *    The death fade reuses this word (003680 states 2/3, wipe FFFF), so the
 *    floor is skipped during death fade (024A byte FE) and respawn (024A
 *    word FFFF). NB: 024A word FF00 is the NORMAL field steady state (s150:
 *    level reinit 005832 sets the FF byte and the field path never clears
 *    it), so a plain "024A != FF" gate would disable the pin in-level.
 *  - throws (ini "ammo") FF023C: BYTE, held full 0x20 — the A-attack
 *    flick/throw ammo (gate >0, dec 00F0AE). s151 (F-006): relabelled
 *    INFINITE THROWS; it is NOT the burp.
 *  - burps FF023E: BYTE, held full 0x20 — the C-attack charge meter (start
 *    gate >=4 at 009830/009AB2; holding C drains 1/tick at 009C5A; release
 *    fires). FF023F bit7 is the charge-cadence flag (009C4E) — do NOT pin.
 * Conditions use glue_peek (side-effect-free host reads); m68k_read* must
 * not be called at this seam (bus/scheduler side effects would observe host
 * activity and change the schedule). FF022F/FF023D are unused by guest code
 * (s150 whole-ROM abs-operand scan), so byte stores clobber nothing. */
void boogerman_cheats_frame(void) {
    if (!bv_cheats_on()) return;
    if (g_app_config.cheat_lives && glue_peek8(0x00FF022E) < 2)
        m68k_write8(0x00FF022E, 2);
    if (g_app_config.cheat_health) {
        uint16_t hp = glue_peek16(0x00FF1A3E);
        if (hp == 1 && glue_peek8(0x00FF024A) != 0xFE &&
            glue_peek16(0x00FF024A) != 0xFFFF)
            m68k_write16(0x00FF1A3E, 2);
    }
    if (g_app_config.cheat_ammo)  m68k_write8(0x00FF023C, 0x20);
    if (g_app_config.cheat_burps) m68k_write8(0x00FF023E, 0x20);
}

/* s152 M7c: opt-in level select. The launcher hands off
 * GENESIS_LEVEL_SELECT=<mode word, hex> via in-process putenv (same handoff
 * style as GENESIS_BOOT_STATE); consumed once per process, never persisted.
 * At the interactive-title window the guest's OWN password-match success
 * sequence (015EC4-015F24) is replicated verbatim, so the chosen level loads
 * through the normal commit/load chain (005062 -> 00515A config decompress).
 * The password table (ROM 005EC4, 10-byte entries: 4 icon words + mode word)
 * maps icon combinations to these mode words; the mode word IS the level
 * identity (006EFE[mode*2] -> 09CBC4[N*4] -> decompressed config FF0A50).
 * Env absent => zero writes, guest untouched (byte-identical guarantee).
 * US-only for now: the password table / mode words are US RE; EU untested. */
static int s_lvl_mode = -1;   /* -1 = unparsed, 0 = off, >0 = mode word */
static int s_lvl_started;
static int s_lvl_wait;
static int s_lvl_hold;
static int s_lvl_done;

void boogerman_level_select_frame(void) {
    if (s_lvl_done) return;
    if (s_lvl_mode < 0) {
        const char *e = getenv("GENESIS_LEVEL_SELECT");
        s_lvl_mode = (e && *e) ? (int)strtol(e, NULL, 16) : 0;
        if (s_lvl_mode <= 0 || s_lvl_mode > 0xFF || g_genesis_pal) {
            s_lvl_mode = 0;
            s_lvl_done = 1;
            return;
        }
        fprintf(stderr, "[BOOGERMAN-LEVEL] armed mode=%02X\n", s_lvl_mode);
    }
    if (!s_lvl_mode) { s_lvl_done = 1; return; }
    uint16_t mode = glue_peek16(0x00FF0244);
    if (!s_lvl_started) {
        /* s156 (F-007): inject during BOOT (~f300, main loop up, after the
         * fill-loop/sound-init), NOT at the interactive title. Waiting for the
         * title meant the chosen level only appeared ~34s in — players saw the
         * boot+title and quit before it loaded ("always opens title"). Injecting
         * early commits straight into the level (~f335), skipping boot/title/
         * intro, which is what LEVEL SELECT promises. */
        if (++s_lvl_wait < 300) return;
        /* guest password-match success writes, 015EC4..015F24, in order */
        m68k_write16(0x00FF0244, (uint16_t)s_lvl_mode);
        m68k_write8(0x00FF022E, 2);
        m68k_write16(0x00FF0230, 0);
        m68k_write16(0x00FF0236, 0);
        m68k_write8(0x00FF0240, 0);
        m68k_write8(0x00FF0241, 0);
        m68k_write8(0x00FF0232, 0);
        m68k_write8(0x00FF0234, 0);
        m68k_write16(0x00FF0258, 0);
        m68k_write16(0x00FF0242, 0);
        m68k_write16(0x00FF0284, (uint16_t)((glue_peek16(0x00FF0284) & 2) | 5));
        s_lvl_started = 1;
        s_lvl_hold = 0;
        fprintf(stderr, "[BOOGERMAN-LEVEL] injected mode=%02X\n", s_lvl_mode);
        return;
    }
    /* s157 (F-007): re-assert mode + commit bits ONLY for a short window after
     * injection (the guest consumes the commit by ~+30f), then STOP for good.
     * s156 kept re-asserting until 1506 entered 00D1..00E8, but most modes never
     * touch that countdown, so the re-assert ran forever and re-forced the
     * commit bits every time the guest changed them in-level => the level
     * re-committed (reloaded) every ~217f. Bounding the window fixes the loop
     * for all modes; the lives/score zeroing above runs once, never per frame. */
    if (++s_lvl_hold >= 60) { s_lvl_done = 1; return; }
    if (mode != (uint16_t)s_lvl_mode)
        m68k_write16(0x00FF0244, (uint16_t)s_lvl_mode);
    uint16_t c284 = glue_peek16(0x00FF0284);
    if ((c284 & 5) != 5)
        m68k_write16(0x00FF0284, (uint16_t)((c284 & 2) | 5));
}

static int bv_renderer_enabled(void) {
    boogerman_cheats_frame();   /* s148 M7b: per-frame seam, all modes */
    boogerman_level_select_frame();   /* s152 M7c: one-shot title injection */
    return s_on;
}
static int bv_raster_enabled(const GVDP *v) { (void)v; return 1; }

/* Packed plane index identical to fetch_plane_span's attr|nib|opaque lane:
 * priority bit15 -> bit7, opaque -> bit6, palette bits13-12 -> bits5-4. */
static uint8_t bv_plane_pixel(const GVDP *v, uint16_t e, int fx, int fy) {
    if (e & 0x0800) fx ^= 7;
    if (e & 0x1000) fy ^= 7;
    uint16_t pa = (uint16_t)((e & 0x07FF) * 32 + fy * 4 + (fx >> 1));
    uint8_t b = v->vram[pa];
    int nib = (fx & 1) ? (b & 0x0F) : (b >> 4);
    return (uint8_t)((((e >> 13) & 3) * 16) | nib | (nib ? 0x40 : 0) |
                     ((e & 0x8000) ? 0x80 : 0));
}

static uint16_t bv_vram16(const GVDP *v, uint16_t a) {
    return (uint16_t)((v->vram[a] << 8) | v->vram[(uint16_t)(a + 1)]);
}

static int bv_clamp_wrap(int v, int size, int wrap) {
    if (size <= 0) return 0;
    if (wrap) return v & (size - 1);
    if (v < 0) return 0;
    if (v >= size) return size - 1;
    return v;
}

/* s147 deferred-2d probe (GENESIS_BV_DEBUG=3): phase-matched margin
 * self-check. The guest's own past center is the reference: while a world
 * cell is authentically visible, record its uploaded ring word and the 8
 * captured plane pixels; when the same cell later lands in a synthesized
 * margin (backtracking), compare map-derived word vs recorded word (map RAM
 * frontier/filler) and synthesized pixel vs recorded pixel (pattern
 * residency). Read-only observation; never alters synthesis. */
#define BV_DBGA_ROWS 128
#define BV_DBGA_COLS 1024
#define BV_DBGB_ROWS 32
#define BV_DBGB_COLS 64
typedef struct { uint16_t w; uint8_t pix[8]; uint8_t pat[32]; uint8_t py; uint8_t have; } BvDbgCell;
static BvDbgCell s_dbga[BV_DBGA_ROWS][BV_DBGA_COLS];
static BvDbgCell s_dbgb[BV_DBGB_ROWS][BV_DBGB_COLS];
static uint32_t s_dbg_mapA;
static uint16_t s_dbg_mwA;
static int s_dbg_frame, s_dbg_mA, s_dbg_pA, s_dbg_mB, s_dbg_pB;

static void bv_scanline_presented(const GVDP *vdp, int line, int native_w,
                                  uint32_t *out, int width,
                                  GameVideoNativeRow native_row, void *native_ctx,
                                  const GVDPRasterRow *raster) {
    static GVDPRasterRow scratch;
    static uint8_t idx[GVDP_MAX_WIDTH];
    static uint32_t pal[GVDP_OUTPUT_PALETTE_SIZE];
    if (!raster || width <= 0 || width > GVDP_MAX_WIDTH ||
        (int)raster->width != width) {
        const uint32_t *nr = native_row(native_ctx);
        int nw = gvdp_screen_width(vdp);
        memset(out, 0, (size_t)width * sizeof *out);
        int off = (width - nw) / 2;
        if (off >= 0 && nw <= width)
            memcpy(out + off, nr, (size_t)nw * sizeof *out);
        return;
    }
    scratch = *raster;
    int extra = g_ws_margin;
    if (extra > 0 && scratch.display && !gvdp_interlace_double(vdp)) {
        /* Plane A is the level-sized sliding-window layer: a 2x2 meta-tile
         * map (cell map FF0A38, byte stride FF06C4, meta dims FF0A78/7A,
         * wrap flags FF0A7C) whose expansion table FF0A3C holds 4 plane
         * words per meta (even-row left/right, odd-row left/right); the
         * guest adds bias FF0694 before upload (func_001A9A). Grid
         * even-aligned both axes (meta m covers cells 2m,2m+1), word order
         * [even-left, even-right, odd-left, odd-right].
         * Patterns fully VRAM-resident. Plane B is a small WRAPPING parallax
         * backdrop (map FF0A40, table FF0A44, bias FF0696, stride FF06CE,
         * 32x16 metas, flags FF0A88, func_0022B4) that ALSO streams a sliding
         * window: unwritten ring columns keep pre-level VRAM (probe f13000
         * NOA run: checker strip persisted with A synthesis disabled). B is
         * therefore synthesized in PLANE space (x - hscroll_b, line + vsram_b)
         * with wrap, independent of camX. */
        uint32_t mapA = m68k_read32(0x00FF0A38u) & 0xFFFFFFu;
        uint32_t tblA = m68k_read32(0x00FF0A3Cu) & 0xFFFFFFu;
        uint16_t strA = m68k_read16(0x00FF06C4u);
        uint16_t mwA = m68k_read16(0x00FF0A78u), mhA = m68k_read16(0x00FF0A7Au);
        uint16_t flA = m68k_read16(0x00FF0A7Cu);
        uint16_t biasA = m68k_read16(0x00FF0694u);
        uint32_t mapB = m68k_read32(0x00FF0A40u) & 0xFFFFFFu;
        uint32_t tblB = m68k_read32(0x00FF0A44u) & 0xFFFFFFu;
        uint16_t strB = m68k_read16(0x00FF06CEu);
        uint16_t mwB = m68k_read16(0x00FF0A84u), mhB = m68k_read16(0x00FF0A86u);
        uint16_t flB = m68k_read16(0x00FF0A88u);
        uint16_t biasB = m68k_read16(0x00FF0696u);
        int camX = (int16_t)m68k_read16(0x00FF0698u);
        int camY = (int16_t)m68k_read16(0x00FF069Au);
        int hmode = vdp->reg[11] & 3;
        int hidx = hmode == 0 ? 0 : hmode == 2 ? (line & ~7) : line;
        uint16_t hbase = (uint16_t)((vdp->reg[13] & 63) << 10);
        int hs_b = bv_vram16(vdp, (uint16_t)(hbase + hidx * 4 + 2)) & 1023;
        int vs_b = vdp->vsram[1] & 1023;
        /* s142: plane A does NOT scroll 1:1 with FF0698 — the VDP producer
         * fetches plane A at (x - hs_a, line + vs_a) (genesis_vdp.c:1087),
         * i.e. hscroll is SUBTRACTED. Probe: cap[x] == model[x-6] at
         * camX=2003, hs_a=51. Apply the delta in full-world space (mwA is
         * not a power of two, so the 1024-wrap alone would alias metas). */
        int hs_a = bv_vram16(vdp, (uint16_t)(hbase + hidx * 4 + 0)) & 1023;
        int vs_a = vdp->vsram[0] & 1023;
        int dx = (camX + hs_a) & 1023;
        int dy = (camY - vs_a) & 1023;
        int haveB = strB && mwB && mhB && mapB >= 0xFF0000u && tblB >= 0xFF0000u;
        uint16_t baseA = m68k_read16(0x00FF0A6Eu);
        uint16_t baseB = m68k_read16(0x00FF0A70u);
        const char *dbg = getenv("GENESIS_BV_DEBUG");
        int dbgmode = dbg ? (dbg[0] == '4' ? 4 : dbg[0] == '3' ? 3 : dbg[0] == '2' ? 2 : 1) : 0;
        if ((dbgmode == 3 || dbgmode == 4) && line == 0) {
            s_dbg_frame++;
            s_dbg_mA = s_dbg_pA = s_dbg_mB = s_dbg_pB = 0;
            if (mapA != s_dbg_mapA || mwA != s_dbg_mwA) {
                memset(s_dbga, 0, sizeof s_dbga);
                memset(s_dbgb, 0, sizeof s_dbgb);
                s_dbg_mapA = mapA; s_dbg_mwA = mwA;
            }
        }
        int camok = camX > 2000 &&
            (dbgmode != 2 || camX >= (int16_t)m68k_read16(0x00FF06BCu) - 64);
        if (dbgmode && haveB && line == 100 && camok) {
            static int done;
            if (!done) {
                done = 1;
                int cw = gvdp_screen_width(vdp);
                fprintf(stderr, "[BV-DBG] camX=%d camY=%d line=%d hs_b=%d vs_b=%d\n", camX, camY, line, hs_b, vs_b);
                /* s142 phase sweep vs the captured center, RAW map (no edge
                 * clamp). Guest semantics from the generated uploader:
                 * func_001A2A converts cell->meta with ASR #1 (even-aligned
                 * both axes); func_001A9A masks the map word 0x3FF (attrs
                 * come ONLY from the expansion table word + bias) and stores
                 * words 0/2 into FF06F8 (left col) and 1/3 into FF0738 (right
                 * col) => order [even-left, even-right, odd-left, odd-right].
                 * Sweep col/row phase and left/right swap to confirm. */
                for (int om = 0; om < 2; om++)
                    for (int cp = 0; cp < 2; cp++)
                        for (int rp = 0; rp < 2; rp++)
                            for (int sw = 0; sw < 2; sw++) {
                                int badA = 0, badB = 0, firstA = -1;
                                for (int x = 0; x < cw; x++) {
                                    int wx = camX + x - dx, wy = camY + line - dy;
                                    int c = wx >> 3, r = wy >> 3;
                                    int cxA = ((c - cp) & 1) ^ sw, cyA = (r - rp) & 1;
                                    int mA = bv_clamp_wrap((c - cp) >> 1, mwA, flA & 2);
                                    int rA = bv_clamp_wrap((r - rp) >> 1, mhA, flA & 8);
                                    uint16_t tiA = m68k_read16((mapA + (uint32_t)rA * strA + mA * 2u) & 0xFFFFFFu) & 0x3FF;
                                    int idxA = om ? cxA * 2 + cyA : cyA * 2 + cxA;
                                    uint16_t eA = (uint16_t)(m68k_read16((tblA + tiA * 8u + idxA * 2u) & 0xFFFFFFu) + biasA);
                                    if (bv_plane_pixel(vdp, eA, wx & 7, wy & 7) !=
                                        scratch.plane_a[scratch.start + extra + x]) {
                                        badA++;
                                        if (firstA < 0) firstA = x;
                                    }
                                    int pxb = x - hs_b, pyb = line + vs_b;
                                    int cB = pxb >> 3, rB = pyb >> 3;
                                    int cxB = ((cB - cp) & 1) ^ sw, cyB = (rB - rp) & 1;
                                    int mB = bv_clamp_wrap((cB - cp) >> 1, mwB, flB & 2);
                                    int rBm = bv_clamp_wrap((rB - rp) >> 1, mhB, flB & 8);
                                    uint16_t tiB = m68k_read16((mapB + (uint32_t)rBm * strB + mB * 2u) & 0xFFFFFFu) & 0x3FF;
                                    int idxB = om ? cxB * 2 + cyB : cyB * 2 + cxB;
                                    uint16_t eB = (uint16_t)(m68k_read16((tblB + tiB * 8u + idxB * 2u) & 0xFFFFFFu) + biasB);
                                    if (bv_plane_pixel(vdp, eB, pxb & 7, pyb & 7) !=
                                        scratch.plane_b[scratch.start + extra + x]) badB++;
                                }
                                fprintf(stderr, "[BV-DBG] om=%d cp=%d rp=%d sw=%d A=%d/%d first=%d B=%d/%d\n",
                                        om, cp, rp, sw, badA, cw, firstA, badB, cw);
                            }
                /* per-cell triple dump for the shipped model (om0 cp0 rp0
                 * sw0): map-derived word e vs live VRAM ring word V vs
                 * captured raster index. e!=V => upload/map divergence;
                 * V==e but pixel differs => scroll/packing phase. */
                {
                    int anchor = (int16_t)m68k_read16(0x00FF06D0u);
                    int maxX = (int16_t)m68k_read16(0x00FF06BCu);
                    int swd = 0;
                    if (camX >= maxX - 64) {
                        int rr = (camY + line - dy) >> 3;
                        int diffs = 0;
                        for (int i = 0; i < 3; i++) {
                            int cc = anchor + 8 + i * 12;
                            int mm = bv_clamp_wrap(cc >> 1, mwA, flA & 2);
                            int rr2 = bv_clamp_wrap(rr >> 1, mhA, flA & 8);
                            uint16_t tt = m68k_read16((mapA + (uint32_t)rr2 * strA + mm * 2u) & 0xFFFFFFu) & 0x3FF;
                            uint16_t ee = (uint16_t)(m68k_read16((tblA + tt * 8u + ((rr & 1) * 2 + (cc & 1)) * 2u) & 0xFFFFFFu) + biasA);
                            uint16_t VV = bv_vram16(vdp, (uint16_t)(baseA + (rr & 31) * 128 + (cc & 63) * 2));
                            if (ee != VV) diffs++;
                        }
                        swd = diffs >= 2;
                    }
                    fprintf(stderr, "[BV-DBG] anchor=%d maxX=%d mapA=%06X tblA=%06X mwA=%d mhA=%d strA=%d flA=%04X biasA=%04X baseA=%04X baseB=%04X switched=%d\n",
                            anchor, maxX, mapA, tblA, mwA, mhA, strA, flA, biasA, baseA, baseB, swd);
                    fprintf(stderr, "[BV-DBG] hs_a=%d vs_a=%d dx=%d dy=%d\n", hs_a, vs_a, dx, dy);
                    int shown = 0;
                    for (int x = 0; x < cw && shown < 10; x++) {
                        int wx = camX + x - dx, wy = camY + line - dy;
                        int c = wx >> 3, r = wy >> 3;
                        int mA = bv_clamp_wrap(c >> 1, mwA, flA & 2);
                        int rA = bv_clamp_wrap(r >> 1, mhA, flA & 8);
                        uint16_t tiA = m68k_read16((mapA + (uint32_t)rA * strA + mA * 2u) & 0xFFFFFFu) & 0x3FF;
                        uint16_t eA = (uint16_t)(m68k_read16((tblA + tiA * 8u + ((r & 1) * 2 + (c & 1)) * 2u) & 0xFFFFFFu) + biasA);
                        uint8_t gotA = bv_plane_pixel(vdp, eA, wx & 7, wy & 7);
                        uint8_t capA = scratch.plane_a[scratch.start + extra + x];
                        if (gotA == capA) continue;
                        uint16_t V = bv_vram16(vdp, (uint16_t)(baseA + (r & 31) * 128 + (c & 63) * 2));
                        fprintf(stderr, "[BV-DBG] A x=%d c=%d r=%d mA=%d rA=%d ti=%03X e=%04X V=%04X gotA=%02X gotV=%02X cap=%02X\n",
                                x, c, r, mA, rA, tiA, eA, V, gotA, bv_plane_pixel(vdp, V, wx & 7, wy & 7), capA);
                        shown++;
                    }
                    shown = 0;
                    for (int x = 0; x < cw && shown < 10; x++) {
                        int pxb = x - hs_b, pyb = line + vs_b;
                        int cB = pxb >> 3, rB = pyb >> 3;
                        int mB = bv_clamp_wrap(cB >> 1, mwB, flB & 2);
                        int rBm = bv_clamp_wrap(rB >> 1, mhB, flB & 8);
                        uint16_t tiB = m68k_read16((mapB + (uint32_t)rBm * strB + mB * 2u) & 0xFFFFFFu) & 0x3FF;
                        uint16_t eB = (uint16_t)(m68k_read16((tblB + tiB * 8u + ((rB & 1) * 2 + (cB & 1)) * 2u) & 0xFFFFFFu) + biasB);
                        uint8_t gotB = bv_plane_pixel(vdp, eB, pxb & 7, pyb & 7);
                        uint8_t capB = scratch.plane_b[scratch.start + extra + x];
                        if (gotB == capB) continue;
                        uint16_t V = bv_vram16(vdp, (uint16_t)(baseB + (rB & 31) * 128 + (cB & 63) * 2));
                        fprintf(stderr, "[BV-DBG] B x=%d c=%d r=%d mB=%d rBm=%d ti=%03X e=%04X V=%04X gotB=%02X gotV=%02X cap=%02X\n",
                                x, cB, rB, mB, rBm, tiB, eB, V, gotB, bv_plane_pixel(vdp, V, pxb & 7, pyb & 7), capB);
                        shown++;
                    }
                }
            }
        }
        if (s_bgsyn && strA && mwA && mhA && mapA >= 0xFF0000u && tblA >= 0xFF0000u) {
            int anchor = (int16_t)m68k_read16(0x00FF06D0u);
            int win_r = anchor + 0x2A;
            int maxX = (int16_t)m68k_read16(0x00FF06BCu);
            int at_right = camX >= maxX - extra;
            int at_left = camX <= extra;
            unsigned start = scratch.start, count = scratch.count;
            /* native_w here is the ACTIVE width (machine passes
             * gvdp_active_width); the authentic center is screen_width. */
            int center_w = gvdp_screen_width(vdp);
            /* s142: at the right camera bound the exit preload can
             * re-decompress the NEXT level into the map RAM while the raster
             * still shows this level (probe f13000: mwA 341->115, maxX
             * 5136->1520). Detect map/VRAM divergence inside the maintained
             * window; when switched, margins repeat the center's screen-edge
             * column (the only remaining this-level truth) instead of
             * synthesizing from the foreign map. Mid-level and left bound
             * keep true map synthesis; at the bounds the map carries a
             * filler strip beyond the window, clamped to the window edge
             * (guest clamp semantics). */
            int switched = 0;
            if (at_right) {
                int r = (camY + line - dy) >> 3;
                int diffs = 0;
                for (int i = 0; i < 3; i++) {
                    int c = anchor + 8 + i * 12;
                    int mA = bv_clamp_wrap(c >> 1, mwA, flA & 2);
                    int rA = bv_clamp_wrap(r >> 1, mhA, flA & 8);
                    uint16_t ti = m68k_read16((mapA + (uint32_t)rA * strA + mA * 2u) & 0xFFFFFFu) & 0x3FF;
                    uint16_t e = (uint16_t)(m68k_read16((tblA + ti * 8u + ((r & 1) * 2 + (c & 1)) * 2u) & 0xFFFFFFu) + biasA);
                    uint16_t V = bv_vram16(vdp, (uint16_t)(baseA + (r & 31) * 128 + (c & 63) * 2));
                    if (e != V) diffs++;
                }
                switched = diffs >= 2;
            }
            for (unsigned xo = start; xo < start + count; xo++) {
                int x = (int)xo - (int)start - extra;
                int wx = camX + x - dx, wy = camY + line - dy;
                if (x >= 0 && x < center_w) {
                    /* record only well inside the maintained window (upload
                     * settled) and refresh every frame, so the reference is
                     * never a frontier transient */
                    if (dbgmode == 3 && (wx & 7) == 0 && x + 8 <= center_w) {
                        int c = wx >> 3, r = wy >> 3;
                        int anch = (int16_t)m68k_read16(0x00FF06D0u);
                        if (c >= anch + 2 && c <= anch + 40 &&
                            c >= 0 && c < BV_DBGA_COLS && r >= 0 && r < BV_DBGA_ROWS) {
                            BvDbgCell *d = &s_dbga[r][c];
                            d->w = bv_vram16(vdp, (uint16_t)(baseA + (r & 31) * 128 + (c & 63) * 2));
                            memcpy(d->pix, scratch.plane_a + xo, 8);
                            memcpy(d->pat, vdp->vram + (uint16_t)((d->w & 0x07FF) * 32), 32);
                            d->py = (uint8_t)(wy & 7);
                            d->have = 1;
                        }
                        if (haveB) {
                            int pxb = x - hs_b, pyb = line + vs_b;
                            if ((pxb & 7) == 0) {
                                int cB = (pxb >> 3) & (BV_DBGB_COLS - 1);
                                int rB = (pyb >> 3) & (BV_DBGB_ROWS - 1);
                                BvDbgCell *d = &s_dbgb[rB][cB];
                                d->w = bv_vram16(vdp, (uint16_t)(baseB + (rB & 31) * 128 + (cB & 63) * 2));
                                memcpy(d->pix, scratch.plane_b + xo, 8);
                                d->py = (uint8_t)(pyb & 7);
                                d->have = 1;
                            }
                        }
                    }
                    continue;   /* native center */
                }
                if (switched) {
                    unsigned eo = start + extra + (x < 0 ? 0 : (unsigned)center_w - 1);
                    scratch.plane_a[xo] = scratch.plane_a[eo];
                    scratch.plane_a_private[xo] = scratch.plane_a_private[eo];
                    scratch.plane_b[xo] = scratch.plane_b[eo];
                    scratch.plane_b_private[xo] = scratch.plane_b_private[eo];
                    continue;
                }
                int c = wx >> 3, r = wy >> 3;
                int c0 = c;
                if (at_right && c >= win_r) c = win_r - 1;
                if (at_left && c < anchor) c = anchor;
                int mA = bv_clamp_wrap(c >> 1, mwA, flA & 2);
                int rA = bv_clamp_wrap(r >> 1, mhA, flA & 8);
                uint16_t tiA = m68k_read16((mapA + (uint32_t)rA * strA + mA * 2u) & 0xFFFFFFu) & 0x3FF;
                int idx = (r & 1) * 2 + (c & 1);
                uint16_t eA = (uint16_t)(m68k_read16((tblA + tiA * 8u + idx * 2u) & 0xFFFFFFu) + biasA);
                uint8_t pA = bv_plane_pixel(vdp, eA, wx & 7, wy & 7);
                scratch.plane_a[xo] = pA;
                scratch.plane_a_private[xo] = 0;
                if (dbgmode == 3 && c == c0 &&
                    c0 >= 0 && c0 < BV_DBGA_COLS && r >= 0 && r < BV_DBGA_ROWS &&
                    s_dbga[r][c0].have && s_dbga[r][c0].py == (wy & 7)) {
                    const BvDbgCell *d = &s_dbga[r][c0];
                    if (eA != d->w) {
                        if (s_dbg_mA < 3)
                            fprintf(stderr, "[BV-DBG3] MAPA f=%d line=%d x=%d c=%d r=%d e=%04X ref=%04X\n",
                                    s_dbg_frame, line, x, c0, r, eA, d->w);
                        s_dbg_mA++;
                    } else if (pA != d->pix[wx & 7]) {
                        /* same word, different pixel: pattern bytes changed
                         * since record (animation/re-upload) vs phase bug */
                        int changed = memcmp(vdp->vram + (uint16_t)((eA & 0x07FF) * 32),
                                             d->pat, 32) != 0;
                        if (s_dbg_pA < 3)
                            fprintf(stderr, "[BV-DBG3] PATA%s f=%d line=%d x=%d c=%d r=%d e=%04X pix=%02X ref=%02X\n",
                                    changed ? "-CHG" : "-PHASE",
                                    s_dbg_frame, line, x, c0, r, eA, pA, d->pix[wx & 7]);
                        s_dbg_pA++;
                    }
                }
                if (haveB) {
                    int pxb = x - hs_b, pyb = line + vs_b;
                    int cB = pxb >> 3, rB = pyb >> 3;
                    int mB = bv_clamp_wrap(cB >> 1, mwB, flB & 2);
                    int rBm = bv_clamp_wrap(rB >> 1, mhB, flB & 8);
                    uint16_t tiB = m68k_read16((mapB + (uint32_t)rBm * strB + mB * 2u) & 0xFFFFFFu) & 0x3FF;
                    int idxB = (rB & 1) * 2 + (cB & 1);
                    uint16_t eB = (uint16_t)(m68k_read16((tblB + tiB * 8u + idxB * 2u) & 0xFFFFFFu) + biasB);
                    uint8_t pB = bv_plane_pixel(vdp, eB, pxb & 7, pyb & 7);
                    scratch.plane_b[xo] = pB;
                    scratch.plane_b_private[xo] = 0;
                    if (dbgmode == 3) {
                        int cB = (pxb >> 3) & (BV_DBGB_COLS - 1);
                        int rB = (pyb >> 3) & (BV_DBGB_ROWS - 1);
                        /* B ring-word addressing is not guest-proven (s142
                         * validated B by pixels); compare pixels only */
                        if (s_dbgb[rB][cB].have && s_dbgb[rB][cB].py == (pyb & 7)) {
                            const BvDbgCell *d = &s_dbgb[rB][cB];
                            if (pB != d->pix[pxb & 7]) {
                                if (s_dbg_pB < 3)
                                    fprintf(stderr, "[BV-DBG3] PIXB f=%d line=%d x=%d c=%d r=%d e=%04X pix=%02X ref=%02X\n",
                                            s_dbg_frame, line, x, cB, rB, eB, pB, d->pix[pxb & 7]);
                                s_dbg_pB++;
                            }
                        }
                    }
                }
            }
            if (dbgmode == 3 && line == 100 && (s_dbg_frame % 20) == 0) {
                for (int i = 0; i < 4; i++) {
                    int x = -extra + i * 8;
                    int wx = camX + x - dx, wy = camY + 100 - dy;
                    int c = wx >> 3, r = wy >> 3;
                    int mA = bv_clamp_wrap(c >> 1, mwA, flA & 2);
                    int rA = bv_clamp_wrap(r >> 1, mhA, flA & 8);
                    uint16_t ti = m68k_read16((mapA + (uint32_t)rA * strA + mA * 2u) & 0xFFFFFFu) & 0x3FF;
                    uint16_t e = (uint16_t)(m68k_read16((tblA + ti * 8u + ((r & 1) * 2 + (c & 1)) * 2u) & 0xFFFFFFu) + biasA);
                    const BvDbgCell *d = (c >= 0 && c < BV_DBGA_COLS && r >= 0 && r < BV_DBGA_ROWS)
                                         ? &s_dbga[r][c] : NULL;
                    fprintf(stderr, "[BV-DBG3] L%d c=%d r=%d ti=%03X e=%04X ref=%04X have=%d\n",
                            i, c, r, ti, e, d && d->have ? d->w : 0xFFFFu, d && d->have);
                }
            }
            if (dbgmode == 3 && line == 223 && (s_dbg_frame % 20) == 0)
                fprintf(stderr, "[BV-DBG3] f=%d camX=%d anchor=%d winR=%d mapA=%d patA=%d mapB=%d patB=%d\n",
                        s_dbg_frame, camX, anchor, win_r, s_dbg_mA, s_dbg_pA, s_dbg_mB, s_dbg_pB);
            /* s147 dbg4: raw map-word row across and beyond the maintained
             * window (* = outside [anchor, win_r)); a constant run outside
             * the window is the filler strip, varied words = live map. */
            if (dbgmode == 4 && line == 100 && (s_dbg_frame % 60) == 0) {
                int r = (camY + 100 - dy) >> 3;
                fprintf(stderr, "[BV-DBG4] f=%d camX=%d anchor=%d r=%d ti:",
                        s_dbg_frame, camX, anchor, r);
                for (int c = anchor - 10; c <= anchor + 52; c++) {
                    int mA = bv_clamp_wrap(c >> 1, mwA, flA & 2);
                    int rA = bv_clamp_wrap(r >> 1, mhA, flA & 8);
                    uint16_t ti = m68k_read16((mapA + (uint32_t)rA * strA + mA * 2u) & 0xFFFFFFu) & 0x3FF;
                    fprintf(stderr, " %03X%s", ti, (c < anchor || c >= win_r) ? "*" : "");
                }
                fprintf(stderr, "\n");
            }
        }
    }
    gvdp_compose_captured(&scratch, idx);
    for (int i = 0; i < GVDP_CRAM_ENTRIES; i++) {
        pal[i]                          = genesis_dac_cram_to_argb(vdp->cram[i], GENESIS_DAC_NORMAL);
        pal[i + GVDP_PALETTE_SHADOW]    = genesis_dac_cram_to_argb(vdp->cram[i], GENESIS_DAC_SHADOW);
        pal[i + GVDP_PALETTE_HIGHLIGHT] = genesis_dac_cram_to_argb(vdp->cram[i], GENESIS_DAC_HIGHLIGHT);
    }
    pal[GVDP_WS_BAR_INDEX] = 0xFF000000u;
    memcpy(pal + GVDP_HOST_PALETTE_BASE, scratch.host_palette,
           GVDP_HOST_PALETTE_SIZE * sizeof(uint32_t));
    genesis_pixels_expand(out, idx, width, pal, GVDP_OUTPUT_PALETTE_SIZE, 0xff000000u);
}

/* s144 M6 stage 2e: host-only high-refresh presentation. The runner keeps
 * guest deadlines at the original tick rate and issues fractional pictures
 * at 120/144/display Hz; capture copies each completed presented row (native
 * 320 or the wide canvas) into owned snapshots, interpolate blends previous
 * (phase 0) to latest (phase 1). Static pixels copy exactly; only changed
 * pixels crossfade, so HUD/text/palette never drift. One tick of visual
 * latency by design; simulation, input and audio stay at the guest rate.
 * Snapshots are host-local: rewind/reset invalidates them, never saved. */
#define BV_PRES_H 240
static int s_pres_on;
static uint32_t s_pres_buf[3][BV_PRES_H * BV_CANVAS];
static int s_pres_w[3], s_pres_h[3], s_pres_have[3];
static int s_pres_prev, s_pres_curr, s_pres_write, s_pres_pair;

static void bv_pres_invalidate(void) {
    s_pres_pair = 0;
    s_pres_have[0] = s_pres_have[1] = s_pres_have[2] = 0;
}

static void bv_presentation_configure(int enabled) {
    if (enabled != s_pres_on)
        fprintf(stderr, "[BOOGERMAN-VIDEO] presentation %s\n", enabled
                ? "ON (high-refresh interpolation)" : "OFF (original rate)");
    s_pres_on = enabled;
    if (!enabled) bv_pres_invalidate();
}

static void bv_presentation_capture(const GVDP *vdp, int line,
                                    const uint32_t *image, int width,
                                    int native_w, const GVDPRasterRow *raster) {
    (void)native_w; (void)raster;
    if (!s_pres_on || !image) return;
    int h = gvdp_screen_height(vdp);
    if (width <= 0 || width > BV_CANVAS || h <= 0 || h > BV_PRES_H ||
        line < 0 || line >= h) { bv_pres_invalidate(); return; }
    if (line == 0) { s_pres_w[s_pres_write] = width; s_pres_h[s_pres_write] = h; }
    if (width != s_pres_w[s_pres_write] || h != s_pres_h[s_pres_write]) {
        bv_pres_invalidate();
        return;
    }
    memcpy(s_pres_buf[s_pres_write] + (size_t)line * width, image,
           (size_t)width * sizeof *image);
    if (line == h - 1) {
        s_pres_have[s_pres_write] = 1;
        int old = s_pres_prev;
        s_pres_prev = s_pres_curr; s_pres_curr = s_pres_write; s_pres_write = old;
        s_pres_pair = s_pres_have[s_pres_prev] && s_pres_have[s_pres_curr] &&
            s_pres_w[s_pres_prev] == s_pres_w[s_pres_curr] &&
            s_pres_h[s_pres_prev] == s_pres_h[s_pres_curr];
    }
}

static int bv_interpolate(double phase, uint32_t *image, int stride, int height) {
    if (!s_pres_on || !s_pres_pair || !image) return 0;
    int w = s_pres_w[s_pres_curr], h = s_pres_h[s_pres_curr];
    if (height != h || stride < w) return 0;
    int t = (int)(phase * 256.0 + 0.5);
    if (t < 0) t = 0;
    if (t > 256) t = 256;
    const uint32_t *a = s_pres_buf[s_pres_prev], *b = s_pres_buf[s_pres_curr];
    for (int y = 0; y < h; y++) {
        const uint32_t *pa = a + (size_t)y * w, *pb = b + (size_t)y * w;
        uint32_t *po = image + (size_t)y * stride;
        for (int x = 0; x < w; x++) {
            uint32_t ca = pa[x], cb = pb[x];
            if (t == 0) { po[x] = ca; continue; }
            if (ca == cb || t == 256) { po[x] = cb; continue; }
            uint32_t r = (((ca >> 16) & 255) * (256 - t) + ((cb >> 16) & 255) * t) >> 8;
            uint32_t g = (((ca >> 8) & 255) * (256 - t) + ((cb >> 8) & 255) * t) >> 8;
            uint32_t bl = ((ca & 255) * (256 - t) + (cb & 255) * t) >> 8;
            po[x] = 0xFF000000u | (r << 16) | (g << 8) | bl;
        }
    }
    return 1;
}

static void bv_presentation_reset(void) { bv_pres_invalidate(); }

const GameVideo boogerman_video = {
    .configure = bv_configure,
    .enabled = bv_enabled,
    .width = bv_width,
    .scanline = NULL,
    .overlay_scanline = NULL,
    .scanline_lazy = NULL,
    .renderer_enabled = bv_renderer_enabled,
    .raster_enabled = bv_raster_enabled,
    .scanline_presented = bv_scanline_presented,
    .presentation_configure = bv_presentation_configure,   /* s144 stage 2e */
    .presentation_capture = bv_presentation_capture,
    .interpolate = bv_interpolate,
    .presentation_reset = bv_presentation_reset,
    .presentation_state_save = NULL,
    .presentation_state_load = NULL,
};