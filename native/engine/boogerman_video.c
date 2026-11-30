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
 *   plane A map base long FF0A38, plane B map base long FF0A3C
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
 * RE (s141, probe-verified against live VRAM): plane A is the level-sized
 * sliding-window layer, a 2x2 META-TILE map: cell map base long FF0A38,
 * byte stride FF06C4, meta width/height FF0A78/7A, wrap flags FF0A7C
 * (bit1/bit3 set = power-of-two wrap mask, clear = clamp to edge, per the
 * guest's own clamp). Column grid odd-aligned (meta m covers cells
 * 2m+1,2m+2), rows even-aligned (2m,2m+1). Expansion table FF0A3C holds 4
 * plane words per meta (even-row left/right then odd-row left/right); the
 * guest adds bias word FF0694 before upload (uploader func_001A9A; row
 * tables FF06F8/FF0738 DMA'd to the plane A ring). Tile patterns are fully
 * VRAM-resident (level-load DMA); only name-table words stream. Plane B is
 * a small WRAPPING parallax backdrop (map FF0A40, table FF0A44, bias
 * FF0696, stride FF06CE, 32x16 metas, flags FF0A88=wrap; func_0022B4) that
 * also streams a sliding window, so it is synthesized in plane space
 * (x - hscroll_b, line + vsram_b) with wrap. At the camera bounds the map
 * carries a filler strip beyond the maintained window; there the margin
 * repeats the window edge column (FF06D0+0x2A right / FF06D0 left), matching
 * the guest's clamp semantics; mid-level margins use true map synthesis.
 * EU uses identical RAM addresses.
 *
 * STATUS s141: synthesis is EXPERIMENTAL, gated by GENESIS_WS_BGSYN=1
 * (default off => stage-1 native wrap margins). The meta-tile model below
 * is probe-verified word-for-word at in-window cells, but the streamed
 * window's row/col upload phase still mismatches ~10% (A) / ~38% (B) of
 * center pixels in the GENESIS_BV_DEBUG self-check (flipped/shifted tiles
 * in margins); s142 closes that phase. Fidelity: the guest is never written.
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
#include "game_layout.h"
#include "genesis_runtime.h"
#include "genesis_host_mem.h"
#include "genesis_vdp.h"
#include "genesis_dac.h"
#include "genesis_frame_pixels.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BV_CELLS 8                 /* per-side margin, matches stage-1 cap */
#define BV_CANVAS (320 + 2 * BV_CELLS * 8)

static int s_on;
/* s141: host BG margin synthesis is EXPERIMENTAL (env GENESIS_WS_BGSYN=1).
 * The meta-tile RE is complete and probe-verified, but the guest's upload
 * phase (row/col grid alignment of the streamed window) still mismatches
 * ~10% (plane A) / ~38% (plane B) of center pixels in the self-check, which
 * shows as flipped/shifted tiles in the margins. Default off keeps the
 * stage-1 native wrap margins; s142 closes the phase with the self-check. */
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
    s_bgsyn = getenv("GENESIS_WS_BGSYN") != NULL;
    int new_on = strcmp(mode, "off") != 0 || env_ws_on();
    if (new_on != s_on)
        fprintf(stderr, "[BOOGERMAN-VIDEO] %s\n", new_on
                ? (s_bgsyn ? "ON (448px canvas, BG margin synthesis ON)"
                           : "ON (448px canvas, BG margins stage-1 wrap)")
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

static int bv_renderer_enabled(void) { return s_on; }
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
         * guest adds bias FF0694 before upload (func_001A9A). Column grid
         * odd-aligned (meta m covers cells 2m+1,2m+2), rows even-aligned.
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
        int haveB = strB && mwB && mhB && mapB >= 0xFF0000u && tblB >= 0xFF0000u;
        if (getenv("GENESIS_BV_DEBUG") && haveB && line == 100 && camX > 2000) {
            static int done;
            if (!done) {
                done = 1;
                int cw = gvdp_screen_width(vdp);
                fprintf(stderr, "[BV-DBG] camX=%d camY=%d line=%d hs_b=%d vs_b=%d\n", camX, camY, line, hs_b, vs_b);
                for (int variant = 0; variant < 3; variant++) {
                    uint16_t mask = variant == 0 ? 0 : variant == 1 ? 0x1800 : 0xF800;
                    int bad = 0;
                    for (int x = 0; x < cw; x += 1) {
                        int pxb = x - hs_b, pyb = line + vs_b;
                        int cB = pxb >> 3, rB = pyb >> 3;
                        int mB = bv_clamp_wrap(cB >> 1, mwB, flB & 2);
                        int rBm = bv_clamp_wrap(rB >> 1, mhB, flB & 8);
                        uint16_t mwBword = m68k_read16((mapB + (uint32_t)rBm * strB + mB * 2u) & 0xFFFFFFu);
                        uint16_t tiB = mwBword & 0x3FF;
                        int cx = cB & 1, cy = rB & 1;
                        int idxB = cx * 4 + cy * 2;
                        uint16_t eB = (uint16_t)((m68k_read16((tblB + tiB * 8u + idxB * 2u) & 0xFFFFFFu) + biasB) | (mwBword & mask));
                        uint8_t got = bv_plane_pixel(vdp, eB, pxb & 7, pyb & 7);
                        if (got != scratch.plane_b[scratch.start + extra + x]) bad++;
                    }
                    fprintf(stderr, "[BV-DBG] B odd/odd/ord1 mask=%04X bad=%d/%d\n", mask, bad, cw);
                }
                for (int variant = 0; variant < 3; variant++) {
                    uint16_t mask = variant == 0 ? 0 : variant == 1 ? 0x1800 : 0xF800;
                    int bad = 0, firstbad = -1;
                    for (int x = 0; x < cw; x += 1) {
                        int wx = camX + x, wy = camY + line;
                        int c = wx >> 3, r = wy >> 3;
                        int mA = bv_clamp_wrap((c - 1) >> 1, mwA, flA & 2);
                        int rA = bv_clamp_wrap((r - 1) >> 1, mhA, flA & 8);
                        uint16_t mwAword = m68k_read16((mapA + (uint32_t)rA * strA + mA * 2u) & 0xFFFFFFu);
                        uint16_t tiA = mwAword & 0x3FF;
                        int cx = (c - 1) & 1, cy = (r - 1) & 1;
                        int idx = cy * 4 + cx * 2;
                        uint16_t eA = (uint16_t)((m68k_read16((tblA + tiA * 8u + idx * 2u) & 0xFFFFFFu) + biasA) | (mwAword & mask));
                        uint8_t got = bv_plane_pixel(vdp, eA, wx & 7, wy & 7);
                        if (got != scratch.plane_a[scratch.start + extra + x]) {
                            bad++;
                            if (firstbad < 0) firstbad = x;
                        }
                    }
                    fprintf(stderr, "[BV-DBG] A odd/odd/ord1 mask=%04X bad=%d/%d first=%d\n",
                            mask, bad, cw, firstbad);
                }
            }
        }
        if (s_bgsyn && strA && mwA && mhA && mapA >= 0xFF0000u && tblA >= 0xFF0000u) {
            /* At the camera bounds the decompressed map carries a filler
             * strip beyond the guest's maintained window (probe f13000:
             * window holds real trunk through cell 675, map cells 676+ are
             * filler the authentic camera bound also includes). Repeat the
             * window edge column there, exactly like the guest's clamp
             * semantics; mid-level margins keep true map synthesis. */
            int anchor = (int16_t)m68k_read16(0x00FF06D0u);
            int win_r = anchor + 0x2A;
            int maxX = (int16_t)m68k_read16(0x00FF06BCu);
            int at_right = camX >= maxX - extra;
            int at_left = camX <= extra;
            unsigned start = scratch.start, count = scratch.count;
            /* native_w here is the ACTIVE width (machine passes
             * gvdp_active_width); the authentic center is screen_width. */
            int center_w = gvdp_screen_width(vdp);
            for (unsigned xo = start; xo < start + count; xo++) {
                int x = (int)xo - (int)start - extra;
                if (x >= 0 && x < center_w) continue;   /* native center */
                int wx = camX + x, wy = camY + line;
                int c = wx >> 3, r = wy >> 3;
                if (at_right && c >= win_r) c = win_r - 1;
                if (at_left && c < anchor) c = anchor;
                int mA = bv_clamp_wrap((c - 1) >> 1, mwA, flA & 2);
                int rA = bv_clamp_wrap(r >> 1, mhA, flA & 8);
                uint16_t tiA = m68k_read16((mapA + (uint32_t)rA * strA + mA * 2u) & 0xFFFFFFu) & 0x3FF;
                int idx = ((c - 1) & 1) * 4 + (r & 1) * 2;
                uint16_t eA = (uint16_t)(m68k_read16((tblA + tiA * 8u + idx * 2u) & 0xFFFFFFu) + biasA);
                scratch.plane_a[xo] = bv_plane_pixel(vdp, eA, wx & 7, wy & 7);
                scratch.plane_a_private[xo] = 0;
                if (haveB) {
                    int pxb = x - hs_b, pyb = line + vs_b;
                    int cB = pxb >> 3, rB = pyb >> 3;
                    int mB = bv_clamp_wrap((cB - 1) >> 1, mwB, flB & 2);
                    int rBm = bv_clamp_wrap(rB >> 1, mhB, flB & 8);
                    uint16_t tiB = m68k_read16((mapB + (uint32_t)rBm * strB + mB * 2u) & 0xFFFFFFu) & 0x3FF;
                    int idxB = ((cB - 1) & 1) * 4 + (rB & 1) * 2;
                    uint16_t eB = (uint16_t)(m68k_read16((tblB + tiB * 8u + idxB * 2u) & 0xFFFFFFu) + biasB);
                    scratch.plane_b[xo] = bv_plane_pixel(vdp, eB, pxb & 7, pyb & 7);
                    scratch.plane_b_private[xo] = 0;
                }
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
    .presentation_configure = NULL,   /* high-refresh presentation = s142 */
    .presentation_capture = NULL,
    .interpolate = NULL,
    .presentation_reset = NULL,
    .presentation_state_save = NULL,
    .presentation_state_load = NULL,
};