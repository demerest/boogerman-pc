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

extern uint64_t g_frame_count;   /* runner frame counter (OBJ-TL 'f=') */

#define COOP_CAVE_ORG   0x03003Cu
#define COOP_PATCH_PC   0x000776u
#define COOP_YIELD_PC   0x0300FAu   /* s165: cave grew 6 bytes (cull-pin init) */
#define COOP_YIELD_CONT 0x030100u

/* s170 d4(3) leash constants (RE: captures-us/s170/cal-a dump-diff — the
 * player pose tile (SAT 21) and the companion clone tile (SAT 76) give the
 * IDENTICAL world->screen constant): screenX = worldX - camX($FF0698) + G. */
#define COOP_LEASH_G 0x0074u
#define COOP_LEASH_M 16u   /* keep the companion body fully inside the window */

/* tools/s163-asm68k.py tools/s163-coop-cave.asm 03003C  (204 bytes, 102 words).
 * entry trampoline -> spawn (guest create $002CDA, player type FF0A5C) ->
 * yield stub. Regenerate with that command if the .asm changes.
 * s168 d4: yield_cont grew +6 bytes — JSR $00453E (the guest's own ground
 * clamp) before re-yielding. The dispatcher resumes the companion at
 * yield_cont with a4 = companion ctx, and $453E preserves a4, so the clamp
 * runs against the companion every resume: real per-X tile surface (F-009),
 * no host-side formula replication (the $F58 height-table static decode
 * remains an open RE residual — SESSIONS s168). COOP_YIELD_PC/CONT unchanged.
 * s164 d3: spawn also sets ctx+0x2C=1 (hit-category mask; gate $3A2E ANDs it
 * against the attack mask) and ctx+0x30=5 (health; hit handler $3744 decrements
 * it). Companion ctx $FF1B6E != $FF1A0E => the CMPI #1A0E player-death path is
 * unreachable for it; hits land as SUB.W D0,$30(A0), tap FF1B9E.
 * s165 d3: spawn also sets ctx+0x8 bit6 (0x40) — the camera-cull sweep $305E
 * skips pinned objects; without it the off-view companion's resume gets
 * reloaded from the def table via garbage +$E ($007F72, a string-table data
 * word), which when executed strays into the destroy tail $A486 -> $32D8 with
 * +$3E/+$4E=0 -> wrapped count -> ~2.6MB arena zero-fill -> HALT PC=0. That
 * sweep is the real s164 "contact destroy" (SUPERSEDED damage-pipeline story). */
static const uint16_t s_cave_words[] = {
    0x3039, 0x00FF, 0x0244, 0x0240, 0x00FF, 0x0C40, 0x0010, 0x6706,
    0x0C40, 0x0024, 0x6606, 0x4EB9, 0x0003, 0x0066, 0x4EB9, 0x0000,
    0x31B2, 0x4EB9, 0x0000, 0x2752, 0x4E75, 0x49F9, 0x00FF, 0x1A0E,
    0x4A6C, 0x0000, 0x6B14, 0x202C, 0x0004, 0x0C80, 0x0003, 0x00FA,
    0x677A, 0x0C80, 0x0003, 0x0100, 0x6772, 0x3E2C, 0x0000, 0x0247,
    0x7FFF, 0xD8C7, 0xB9FC, 0x00FF, 0x220E, 0x6DD4, 0x3039, 0x00FF,
    0x0A58, 0x0640, 0x0018, 0x3239, 0x00FF, 0x0A5A, 0x3639, 0x00FF,
    0x0A5C, 0x7800, 0x7A00, 0x3E3C, 0xFFFF, 0x4EB9, 0x0000, 0x2CDA,
    0xB9FC, 0x0000, 0x0000, 0x6734, 0x026C, 0x7FFF, 0x0000, 0x397C,
    0x0002, 0x0002, 0x006C, 0x0040, 0x0008, 0x297C, 0x0003, 0x00FA,
    0x0004, 0x397C, 0x0050, 0x0014, 0x33FC, 0x1A0E, 0x00FF, 0x22AA,
    0x397C, 0x0001, 0x002C, 0x397C, 0x0005, 0x0030, 0x4E75, 0x4EB9,
    0x0000, 0x31E0, 0x4EB9, 0x0000, 0x453E, 0x60F2,
};

static int s_installed;

/* s166 d3b: damage-reaction state, shared between the frame hook (owner:
 * decrement/KO/respawn) and the render hook (flicker/blackout reader). */
static int s_invuln, s_ko;

/* s172 d4(4) RE traces (GENESIS_COOP_RE_TRACE=1, inert by default). The
 * animation question: does the guest keep ANY animation state for the
 * companion? Its per-resume guest code is only the cave yield stub + ground
 * clamp $453E + the integration pass $2752 (the dispatcher tail-JMPs to
 * ctx+4), so the expectation is NO frame counter. CTX proves it: the
 * companion words may move ONLY in +$16/+$18 (integration), +$1E/+$26/+$32/
 * +$36/+$38 (host pokes) and health +$30; the player ctx (contrast, same
 * dump) shows the guest's own per-object motion fields. POSE is the pose-
 * learning source data at the render seam: P1's vy (+$38) + worldX delta +
 * the live SAT 21-28 entries — which state produces which entry set. */
static int s_re_trace = -1;
static int re_trace_on(void) {
    if (s_re_trace < 0) s_re_trace = getenv("GENESIS_COOP_RE_TRACE") ? 1 : 0;
    return s_re_trace;
}

/* s177: probe trace depth. The fixed caps cut off mid-level on long probes
 * (the s174 caps exhaust ~f3600; the s177 trio probe needs f8400); probes
 * raise them with GENESIS_COOP_TRACE_MAX (env-gated, inert by default). */
static int s_trace_cap = -1;
static int trace_cap(void) {
    if (s_trace_cap < 0) {
        const char *e = getenv("GENESIS_COOP_TRACE_MAX");
        s_trace_cap = e ? atoi(e) : 1800;
        if (s_trace_cap < 1) s_trace_cap = 1800;
    }
    return s_trace_cap;
}

/* s172 d4(4) F-010: companion-driven animation. RE s172 (GENESIS_COOP_RE_TRACE
 * dumps, captures-us/s172/re-probe.log + .qwen/tmp/s172-*.py): the guest keeps
 * NO animation state for the companion — its per-resume guest code is only the
 * cave yield + clamp $453E + integration $2752, and the ctx +$00..+$3E shows
 * only position (+$16/+$18), box (+$20..+$26), a free-running timer (+$1A,
 * churns in every state) and the velocity fields the host pokes — no pose/
 * frame counter (even the PLAYER object carries none in that range; the guest
 * materialises poses directly into the SAT mirror from its def coroutine). So
 * the HOST picks the companion's pose from its own motion state (frame-hook
 * tracking below) and the FRAMES are learned at runtime from the guest's own
 * player renders: at the render seam the player's live SAT entries are
 * snapshotted, tagged by the player's observed state (airborne via its vy word
 * — clean $0000 grounded; walking via its worldX delta; crouch via its DOWN
 * pad bit — s180; facing = delta sign / last), into per-(state,facing) LRU
 * rings that carry the animation cycle
 * (RE: every pose animates — ~5 stand variants, ~12 walk frames, rise/fall air
 * variants; facing selects the tile family: $05xx right / $0Dxx left, two tile
 * families not flip bits). The companion renders the ring frame for ITS state;
 * unlearned keys fall back to the s169 live mirror (never worse than s169).
 * Snapshot translation (camera-corrected):
 *   cx = e.x + (compWx - capWx) - (camX_now - capCamX)
 *   cy = e.y + (compWy - capWy)     (Y camera drift ~0 in-level: residual)
 * Poses use 3-8 chained SAT entries; the clone cap stays 4 (slots 76-79 are
 * the only free ones) => 5-6-entry walk frames clip their two smallest
 * trailing parts (residual, s169 cap). Live counts 7-8 = transient hit
 * scatter (RE: P1 hurt reaction while the companion walked into enemies) —
 * filtered from learning. Rings clear when gameplay mode exits (tiles are
 * per-level). */
#define COOP_ANIM_STAND 0
#define COOP_ANIM_WALK  1
#define COOP_ANIM_RISE  2
#define COOP_ANIM_FALL  3
/* s180 F-011: crouch is its own state. The renderer classifies a held crouch
 * as stand (vy=0, dx=0), so crouch frames used to land in the stand ring and
 * were only kept out by the s177 height gate — P2 crouch could never animate
 * (no key existed). Learn tags it via P1's DOWN pad bit (input-driven: idle
 * sway h=0x21 vs crouch h=0x20 are 1px apart, height alone cannot separate
 * them — probe3 histogram); pick via P2's DOWN bit while grounded+still. */
#define COOP_ANIM_CROUCH 4
#define COOP_ANIM_KEYS  10         /* state x facing */
#define COOP_ANIM_RING  8          /* snapshots per key (LRU) */
/* s174 F-011: the clone pool grew 4 -> 8 (preferred slots 76-79 plus guest-
 * parked slots, chosen at insert time), so a learned frame (walk cycles run
 * 5-7 tiles) stores and renders UNCLIPPED. The s172 clip-to-4 was the F-011
 * shatter: a 4-tile subset of a 6-tile walk frame reads as scattered body
 * pieces, and the ring replayed the subset every 8 frames (persistent), while
 * the live mirror only clipped the transient frames it happened to catch. */
#define COOP_ANIM_MAXN  8          /* snapshot capacity = clone pool cap */
#define COOP_ANIM_LEARN_MIN 3      /* s177: 2-tile h=5px fragments are tears */
#define COOP_ANIM_LEARN_MAX 6      /* above = hit scatter, skip */

typedef struct {
    int16_t x[COOP_ANIM_MAXN], y[COOP_ANIM_MAXN];
    uint16_t w1[COOP_ANIM_MAXN], w2[COOP_ANIM_MAXN];
    int16_t capWx, capWy, capCamX;
    uint8_t n;
    uint32_t stamp;                /* LRU */
} coop_anim_snap;

static coop_anim_snap s_ring[COOP_ANIM_KEYS][COOP_ANIM_RING];
static uint8_t s_ring_n[COOP_ANIM_KEYS];
static uint32_t s_anim_tick, s_anim_indep;
/* s180 F-011: EPISODE-SKIP learn gate (replaces the s174 multiset-equality
 * gate and the first s180 two-attempt window attempt). Measured (s180 chaos
 * probe, [COOP-LEARN] reassembly): a chaotic play pattern samples the walk
 * cycle at ~1 art frame per attempt with ALL DISTINCT w2 multisets (37
 * attempts, 0 window matches) — the art advances between the render hook's
 * ~2-frame samples, so any "equals a recent attempt" gate structurally cannot
 * learn a walking cycle (s172/s174 clean-hold probes learned walk only by
 * sampling-phase aliasing; chaos breaks the alias). The corruption the gate
 * must reject is the builder's mid-update frame at a POSE CHANGE: the
 * host-side (state,facing) classification flips exactly there, so the torn
 * frames are the first attempts of a key EPISODE (a contiguous run of the
 * same classification reaching learn). Skip the first COOP_ANIM_EPI_SKIP
 * in-range attempts of each episode (builder lag is ~1 guest frame, s174;
 * the hook samples ~every 2), learn the rest of the cycle whole. Filtered
 * attempts (n out of range) do not advance the episode (they return above).
 * Residual exposure, same as the old gate: hurt/knockback frames that pass
 * the n+geo filters can enter a ring (the multiset gate accepted knockback
 * repeats too — measured: walk-L's accepts were knockback frames). */
#define COOP_ANIM_EPI_SKIP 3
static uint8_t s_epi_seen[COOP_ANIM_KEYS];  /* in-range attempts this episode */
static int s_epi_key = -1;                  /* key of the previous learn call */
/* s177 F-012: per-key learn budget. Once a key has stored COOP_ANIM_FREEZE_
 * SEEN accepted snapshots its ring is FROZEN: the ring cap (8) already holds
 * the full cycle, so further P1 frames can only add noise, and while they
 * land the companion's frames still track P1 input by construction (F-012:
 * the user requires the companion's animation to be independent of P1 input).
 * After the freeze the ring is companion-owned data; the pick still follows
 * the companion's OWN motion state. s180: the counter counts ACCEPTED
 * snapshots only (it used to increment before the stability/geo gates, so
 * rejected attempts burned it and chaotic input froze rings EMPTY — the s179
 * root cause), and a ring with fewer than 2 snapshots never freezes (it must
 * keep learning). The s172 battery probe teaches <= ~150 attempts/key, below
 * the freeze point, so its ring content is unchanged. */
#define COOP_ANIM_FREEZE_SEEN 240
static uint16_t s_ring_seen[COOP_ANIM_KEYS];
static uint8_t s_ring_frozen[COOP_ANIM_KEYS];
/* s177 F-011: per-key bbox-height continuity gate. A geometry tear can have
 * individually correct tiles, and crouch frames (s177: caught by the stand
 * key, since the renderer classifies crouch as stand vy=0/dx=0) are a much
 * shorter bbox with their own tile set. A snapshot whose height deviates from
 * the last ACCEPTED height of the key is rejected. COOP_ANIM_GEO_GATE tuned
 * from the s177 open-field crouch probe (probe3.log LEARN histogram): stand
 * cycle h=0x18 n=4, crouch h=0x20 n=3 (diff 8), tear blends h=0x28 (diff 16),
 * sway h=0x21 (diff 3). 0x07 rejects crouch + tears, keeps sway. s180: crouch
 * has its own key (input-tagged), and the gate covers stand AND crouch —
 * walk/rise/fall bboxes vary within their cycles and must not be gated. */
#define COOP_ANIM_GEO_GATE 0x07
static int16_t s_last_h[COOP_ANIM_KEYS];
static uint8_t s_h_set[COOP_ANIM_KEYS];

/* companion motion state (frame hook owner; render hook reads) */
static int s_cmp_air, s_cmp_rise, s_cmp_face = 1, s_cmp_walk, s_cmp_crouch;
/* s184 F-011/F-012: companion-owned animation clock (see the pick site). */
static int s_cmp_last_cstate = -1;
static uint32_t s_cmp_anim_tick;
static int s_air_t = 99;   /* hooks since jump; apex guard for air-clear */

static void coop_anim_clear(void) {
    for (int k = 0; k < COOP_ANIM_KEYS; k++) {
        s_ring_n[k] = 0; s_epi_seen[k] = 0;
        s_ring_seen[k] = 0; s_ring_frozen[k] = 0;
        s_last_h[k] = 0; s_h_set[k] = 0;
    }
    s_epi_key = -1;
    s_anim_indep = 0;
}

/* s182 F-011: structural coherence gate. Measured (s182 trace.log + chaos
 * probe [COOP-LEARN] histograms): torn captures are P1's tiles PLUS scene/
 * enemy intruders the guest's SAT layout parked in slots 21-28 that frame
 * (the PNG shatter shows plank tiles inside the set) — they run wide in x
 * (48-64 vs clean max 44) or, for stand, tall in y (44-56 vs clean max 32).
 * Clean pose envelopes per state, measured over both sessions' clean modes:
 * stand x<=40/y<=32, walk x<=44/y<=40, rise+fall x<=32/y<=64, crouch x<=32/
 * y<=5; caps add a small margin so pose-cycle variety survives. Family
 * uniformity: one tile family per set (05=R / 0D=L) and equal to the key's
 * facing — a mixed set is a torn capture, not a pose. */
#define COOP_ANIM_XCAP 44
static const uint8_t s_ycap[COOP_ANIM_KEYS] = {42, 40, 72, 72, 12};

static int coop_set_coherent(int state, int face, const int16_t *ex,
                             const int16_t *ey, const uint16_t *ew2, int n)
{
    if (n < 1 || state >= COOP_ANIM_KEYS) return 0;
    uint8_t fam = (uint8_t)(ew2[0] >> 8);
    if (fam != ((face > 0) ? 0x05 : 0x0D)) return 0;
    int16_t xmin = ex[0], xmax = ex[0], ymin = ey[0], ymax = ey[0];
    for (int i = 1; i < n; i++) {
        if (ex[i] < xmin) xmin = ex[i];
        if (ex[i] > xmax) xmax = ex[i];
        if (ey[i] < ymin) ymin = ey[i];
        if (ey[i] > ymax) ymax = ey[i];
        if ((uint8_t)(ew2[i] >> 8) != fam) return 0;
    }
    return (xmax - xmin <= COOP_ANIM_XCAP && ymax - ymin <= s_ycap[state]);
}

/* Store one learned snapshot for (state, face); dedupe against the newest
 * stored set, evict LRU when full. ex/ey are the raw live entry x/y. */
static void coop_anim_learn(int state, int face, int16_t p1wx, int16_t p1wy,
                            int16_t camx, const int16_t *ex, const int16_t *ey,
                            const uint16_t *ew1, const uint16_t *ew2, int n) {
    /* s174 F-011 diagnose: log every learn attempt with its raw input set
     * (GENESIS_COOP_RE_TRACE). A torn capture shows here as a set whose
     * relative x/y geometry deviates from the key's animation cycle. */
    static int s_ln_n;
    if (re_trace_on() && s_ln_n++ < trace_cap()) {
        fprintf(stderr, "[COOP-LEARN] f=%llu st=%d face=%d n=%d in=",
                (unsigned long long)g_frame_count, state, face, n);
        for (int i = 0; i < n; i++)
            fprintf(stderr, " %04X/%04X/%04X", (uint16_t)ex[i],
                    (uint16_t)ey[i], ew2[i]);
        fprintf(stderr, "\n");
    }
    /* s180: the crouch pose is 2 tiles (measured: a stable n=2 crouch hold,
     * s180 chaos probe) — the s177 floor of 3 (2-tile tear fragments) would
     * filter out the real pose. Crouch is geo-gated (height continuity) and
     * episode-skipped (torn frames sit at episode starts), so tears stay out;
     * stand/walk/rise/fall keep the floor of 3. */
    int nmin = (state == COOP_ANIM_CROUCH) ? 2 : COOP_ANIM_LEARN_MIN;
    if (n < nmin || n > COOP_ANIM_LEARN_MAX) return;
    int ns = n > COOP_ANIM_MAXN ? COOP_ANIM_MAXN : n;
    int key = state * 2 + (face > 0 ? 1 : 0);
    /* s177 F-012: freeze point (see s_ring_seen above). */
    if (s_ring_frozen[key]) return;
    /* s180 F-011: episode skip (see s_epi_seen above) — the builder's torn
     * mid-update frame lands at the pose change, i.e. the first attempts of
     * this key's episode; the rest of the episode is clean cycle samples. */
    if (key != s_epi_key) { s_epi_key = key; s_epi_seen[key] = 1; }
    else s_epi_seen[key]++;
    if (s_epi_seen[key] <= COOP_ANIM_EPI_SKIP) return;
    /* s177 F-011: bbox-height continuity gate (see s_last_h above). s180:
     * extended to the crouch key — its ring now exists, and a torn stand+
     * crouch blend must not enter it either. */
    int16_t ymin = ey[0], ymax = ey[0];
    for (int i = 1; i < n; i++) {
        if (ey[i] < ymin) ymin = ey[i];
        if (ey[i] > ymax) ymax = ey[i];
    }
    int gated = (state == COOP_ANIM_STAND || state == COOP_ANIM_CROUCH);
    if (gated && s_h_set[key]) {
        int16_t d = (int16_t)((ymax - ymin) - s_last_h[key]);
        if (d < 0) d = -d;
        if (d > COOP_ANIM_GEO_GATE) return;
    }
    if (gated) {
        s_last_h[key] = (int16_t)(ymax - ymin);
        s_h_set[key] = 1;
    }
    /* s182 F-011: structural coherence gate (see coop_set_coherent) — after
     * the episode-skip so the s180 cycle-learning behavior is preserved, and
     * it rejects what the temporal gates cannot: mid-episode torn captures. */
    if (!coop_set_coherent(state, face, ex, ey, ew2, n)) {
        static int s_lj_n;
        if (re_trace_on() && s_lj_n++ < trace_cap())
            fprintf(stderr, "[COOP-LEARN] f=%llu st=%d face=%d n=%d rej=coh\n",
                    (unsigned long long)g_frame_count, state, face, n);
        return;
    }
    coop_anim_snap *ring = s_ring[key];
    uint8_t rn = s_ring_n[key];
    int newest = -1;
    for (int i = 0; i < rn; i++)
        if (newest < 0 || ring[i].stamp > ring[newest].stamp) newest = i;
    if (newest >= 0 && ring[newest].n == (uint8_t)ns) {
        int same = 1;
        for (int i = 0; i < ns; i++)
            if (ring[newest].w2[i] != ew2[i]) { same = 0; break; }
        if (same) return;
    }
    int slot;
    if (rn < COOP_ANIM_RING) { slot = rn; s_ring_n[key] = (uint8_t)(rn + 1); }
    else {
        slot = 0;
        for (int i = 1; i < COOP_ANIM_RING; i++)
            if (ring[i].stamp < ring[slot].stamp) slot = i;
    }
    coop_anim_snap *s = &ring[slot];
    s->n = (uint8_t)ns;
    s->capWx = p1wx; s->capWy = p1wy; s->capCamX = camx;
    for (int i = 0; i < ns; i++) {
        s->x[i] = ex[i]; s->y[i] = ey[i];
        s->w1[i] = ew1[i]; s->w2[i] = ew2[i];
    }
    s->stamp = ++s_anim_tick;
    /* s180: the freeze budget counts ACCEPTED snapshots only (the increment
     * used to precede the stability/geo gates, so rejected attempts burned it
     * and chaotic input froze rings EMPTY — the s179 root cause), and a ring
     * with fewer than 2 snapshots never freezes (it must keep learning). */
    if (++s_ring_seen[key] >= COOP_ANIM_FREEZE_SEEN && s_ring_n[key] >= 2)
        s_ring_frozen[key] = 1;
}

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

/* s165 d3 RE diagnostic (GENESIS_COOP_DESTROY_TRACE=1; inert by default).
 * Attribution for the s164 contact-destroy kill: the destroy utility $0032D8
 * runs in the interpreter (US has no codegen label for it), and the hook at
 * that PC fires BEFORE the utility executes — the jsr that reached it already
 * pushed its return address (caller PC + 6) at [A7], A4 = the victim ctx.
 * s165 static RE: create $2CDA does NOT init ctx+$3E/+$4E (the VRAM-tile
 * claim pointers $3274 sets), so a bare $32D8 on the companion zero-fills
 * from stale arena garbage — that is the wipe. This trace names the caller
 * and predicts the zero-fill range from the same garbage fields. */
int boogerman_coop_trace_on(void) {
    static int s_on = -1;
    if (s_on < 0) s_on = getenv("GENESIS_COOP_DESTROY_TRACE") ? 1 : 0;
    return s_on;
}

void boogerman_coop_destroy_trace(uint32_t pc) {
    if (pc == 0x0032F6) {
        /* Loop top. Log ONLY iterations whose a0 is inside the companion
         * window — routine despawn fills would flood the log. If this fires
         * with no matching $32D8 line, the loop entry was indirect (jmp
         * (ctx+4) with a corrupted resume, etc.) and a0/d0/a4 show the jump
         * source state instead of the utility's derived base/count. */
        uint32_t a0 = g_cpu.A[0] & 0xFFFFFFu;
        static int s_fill;
        if (a0 >= 0xFF0200u && a0 <= 0xFF1D00u && s_fill++ < 512) {
            fprintf(stderr,
                    "[FILL-TRACE] a0=$%06X d0=$%04X a4=$%06X a1=$%06X "
                    "a6=$%06X a7=$%06X [a7]=$%06X\n",
                    a0, g_cpu.D[0], g_cpu.A[4], g_cpu.A[1], g_cpu.A[6],
                    g_cpu.A[7] & 0xFFFFFFu,
                    glue_peek32(g_cpu.A[7] & 0xFFFFFFu));
        }
        return;
    }
    uint32_t a4 = g_cpu.A[4];
    uint32_t resume = glue_peek32(a4 + 4);
    int companion = (resume == COOP_YIELD_PC || resume == COOP_YIELD_CONT);
    uint32_t ret = glue_peek32(g_cpu.A[7]);
    int16_t h3e = (int16_t)glue_peek16(a4 + 0x3E);
    uint32_t h4e = glue_peek32(a4 + 0x4E);
    uint16_t d0init = h4e ? glue_peek16(h4e - 2) : 0;
    int32_t base = (int32_t)0x00FF02BC + 2 * (int32_t)h3e - 0x262;
    int32_t end = base + 2 * (int32_t)d0init;
    /* COVERS = the predicted zero-fill range includes the companion's known
     * wiped fields (worldX FF1B84 / health FF1B9E). */
    int covers = (base <= 0xFF1B84 && 0xFF1B84 <= end) ||
                 (base <= 0xFF1B9E && 0xFF1B9E <= end);
    static int s_n;
    if (s_n++ < 200) {
        fprintf(stderr,
                "[DESTROY-TRACE]%s caller=$%06X a4=$%06X resume=%06X link=%04X "
                "pri=%04X slot=%04X h3E=%04X h4E=$%06X d0=%04X base=$%06X end=$%06X\n",
                companion ? ":COMPANION" : (covers ? ":COVERS" : ""),
                (ret - 6) & 0xFFFFFFu, a4, resume, glue_peek16(a4),
                glue_peek16(a4 + 2), glue_peek16(a4 + 0x12),
                (uint16_t)h3e, h4e, d0init, base & 0xFFFFFF, end & 0xFFFFFF);
    }
}

/* s166 d3b: one chain dump (diagnostic; GENESIS_COOP_DUMP only). */
static void coop_dump_chain(uint32_t fc) {
    fprintf(stderr, "[COOP-DUMP] === chain dump (fc=%u) ===\n", fc);
    for (uint32_t a = 0x00FF1A0Eu; a < 0x00FF220Eu;) {
        uint16_t link = glue_peek16(a);
        fprintf(stderr,
                "[COOP-DUMP] blk=%06X link=%04X pri=%04X resume=%06X "
                "type=%04X cat=%04X wx=%04X wy=%04X slot=%04X "
                "box=%04X/%04X/%04X/%04X hp=%04X\n",
                a, link, glue_peek16(a + 2), glue_peek32(a + 4),
                glue_peek16(a + 0x2E), glue_peek16(a + 0x2C),
                glue_peek16(a + 0x16), glue_peek16(a + 0x18),
                glue_peek16(a + 0x12),
                glue_peek16(a + 0x20), glue_peek16(a + 0x22),
                glue_peek16(a + 0x24), glue_peek16(a + 0x26),
                glue_peek16(a + 0x30));
        uint16_t step = link & 0x7FFF;
        if (!step) break;
        a += step;
    }
    for (uint32_t t = 0; t <= 0x60; t += 4) {
        uint16_t v = glue_peek16(0x00FF225Au + t);
        if (v) fprintf(stderr, "[COOP-DUMP] tbl[%02X]=%04X\n", t, v);
    }
}

void boogerman_coop_frame(void) {
    uint16_t mode = glue_peek16(0x00FF0244) & 0x00FF;
    int gameplay = (mode == 0x10 || mode == 0x24);
    static int s_stable;
    s_stable = gameplay ? s_stable + 1 : 0;
    if (!gameplay) coop_anim_clear();   /* s172: pose tiles are per-level */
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
    /* s166: one-shot loss report — if the companion was found before and is
     * not found now, dump the chain so the state at the loss is visible
     * (silent ctx loss would freeze impulse injection with no trace). */
    static int s_ever_found, s_lost_reported;
    if (!ctx) {
        if (s_ever_found && !s_lost_reported) {
            s_lost_reported = 1;
            fprintf(stderr, "[COOP] ctx LOST at fc=%u — chain dump:\n", s_fc);
            coop_dump_chain(s_fc);
        }
        return;
    }
    s_ever_found = 1;

    static int s_logged;
    if (!s_logged) {
        s_logged = 1;
        fprintf(stderr, "[COOP] companion ctx=$%06X (world X/Y tap +$16/+$18) f=%llu\n",
                ctx, (unsigned long long)g_frame_count);
    }
    /* s172 RE: companion + player ctx words +$00..+$3E per hook frame. */
    if (re_trace_on()) {
        static int s_ct_n;
        if (s_ct_n++ < trace_cap()) {
            fprintf(stderr, "[COOP-CTX] fc=%u comp:", s_fc);
            for (int i = 0; i < 32; i++)
                fprintf(stderr, " %04X", glue_peek16(ctx + i * 2));
            fprintf(stderr, "\n[COOP-CTX] fc=%u p1:  ", s_fc);
            for (int i = 0; i < 32; i++)
                fprintf(stderr, " %04X", glue_peek16(0x00FF1A0Eu + i * 2));
            fprintf(stderr, "\n");
        }
    }
    /* s166 d3b: diagnostics under GENESIS_COOP_DUMP (inert by default) —
     * heartbeat every 500 frames (hook liveness + ctx state) and a repeating
     * chain dump 4x/1500 frames for the host-side threat classifier (Option
     * A). RE: the guest hit system is P1-addressed end to end — gate $3A2E
     * hardcodes $FF1A0E (box +$20..$26 overlap + category AND with the
     * attack mask), hit routines $36BA/$36F4/$3744 take the victim from the
     * per-type slot table FF225A[type*4] (create $2D14 writes it; the cave
     * restored P1's slot, and the companion's own slot exists — tbl[08] per
     * the s166 dump — but no attacker aims at it). The companion can never
     * appear in a guest hit event, so the host must find threats itself;
     * the dataset separates enemies from pickups via +$2E type / +$2C
     * category / world X/Y (movers vs statics). */
    static int s_dump_n;
    static uint32_t s_dump_next, s_beat_next;
    if (getenv("GENESIS_COOP_DUMP")) {
        if (s_fc >= s_beat_next) {
            s_beat_next = s_fc + 500;
            fprintf(stderr, "[COOP-BEAT] fc=%u ctx=%06X\n", s_fc, ctx);
        }
        if (s_dump_n < 4 && s_fc >= s_dump_next) {
            s_dump_next = s_fc + 1500;
            s_dump_n++;
            coop_dump_chain(s_fc);
        }
    }

    /* s166 d3b: host-side damage reaction (Option A, user-approved). RE: the
     * guest hit system is P1-addressed end to end — gate $3A2E hardcodes
     * $FF1A0E, and hit routines $36BA/$36F4/$3744 take the victim from the
     * per-type slot table FF225A[type*4]; the cave restored P1's slot and no
     * attacker aims at the companion's, so the host replicates the contact
     * test itself: threat = a LIVE chain block (link bit15 clear) that is
     * neither the player nor the companion and carries the guest's own
     * aliveness/hittability signals (category != 0 — the mask $3A2E ANDs
     * against the attack mask; health > 0). Geometry is center-to-center
     * Chebyshev <= 28px, NOT box overlap: the cave stub never maintains
     * +$20..$26 (stale at spawn), and the d2 floor clamp floats the companion
     * ~8px above the enemies' ground (spawn-point dump: companion feet $F8
     * vs ground $100, centers 25px apart — 28 covers it). On hit: health -= 1
     * (ctx+$30, tap FF1B9E), invulnerability 64 frames — the guest's own
     * hurt-invuln length ($FF0248 = $40 at $00A06A/$00A07E) — with a render
     * flicker. At 0 health: KO (no draw) for 90 frames, then respawn beside
     * the player, health restored. v1 costs no lives (party-shared resource;
     * revisit on play feedback). The host NEVER calls guest destroy on the
     * companion — the arena-wipe hazard ($2F38/$32D8 zero-fill) is what
     * silently killed d2's mid-run companions (s166 beat run: hook silence +
     * FF1B84 slot reused by a guest object). */
    if (s_ko) {
        if (--s_ko > 0) return;   /* KO'd: no movement injection */
        /* Respawn beside the player, health/velocity restored. */
        glue_poke16(ctx + 0x16,
                    (uint16_t)((int16_t)glue_peek16(0x00FF1A0Eu + 0x16) - 16));
        glue_poke16(ctx + 0x18, glue_peek16(0x00FF1A0Eu + 0x18));
        glue_poke16(ctx + 0x30, 5);
        glue_poke16(ctx + 0x32, 0);
        glue_poke16(ctx + 0x34, 0);
        glue_poke16(ctx + 0x36, 0);
        glue_poke16(ctx + 0x38, 0);
        s_cmp_air = 0; s_cmp_rise = 0; s_air_t = 99;  /* fresh ground state */
        s_invuln = 64;
        fprintf(stderr, "[COOP] companion KO -> respawn beside player "
                        "(fc=%u f=%llu)\n",
                s_fc, (unsigned long long)g_frame_count);
    } else if (s_invuln) {
        s_invuln--;
    } else {
        int16_t cwx = (int16_t)glue_peek16(ctx + 0x16);
        int16_t cwy = (int16_t)glue_peek16(ctx + 0x18);
        for (uint32_t b = 0x00FF1A0Eu; b < 0x00FF220Eu;) {
            uint16_t link = glue_peek16(b);
            if (!(link & 0x8000) && b != ctx && b != 0x00FF1A0Eu) {
                uint16_t cat = glue_peek16(b + 0x2C);
                uint16_t hp  = glue_peek16(b + 0x30);
                if (cat && hp) {
                    int16_t dx = (int16_t)((int16_t)glue_peek16(b + 0x16) - cwx);
                    int16_t dy = (int16_t)((int16_t)glue_peek16(b + 0x18) - cwy);
                    if (dx < 0) dx = -dx;
                    if (dy < 0) dy = -dy;
                    if (dx <= 28 && dy <= 28) {
                        int16_t h = (int16_t)glue_peek16(ctx + 0x30);
                        if (h > 0) h--;
                        glue_poke16(ctx + 0x30, (uint16_t)h);
                        s_invuln = 64;
                        if (h == 0) s_ko = 90;
                        fprintf(stderr,
                                "[COOP] companion hit: threat=%06X type=%04X "
                                "cat=%04X hp=%d (fc=%u f=%llu)\n",
                                b, glue_peek16(b + 0x2E), cat, h, s_fc,
                                (unsigned long long)g_frame_count);
                        break;
                    }
                }
            }
            uint16_t step = link & 0x7FFF;
            if (!step) break;
            b += step;
        }
    }

    /* s170 d4(3): camera-window leash. The single camera ($FF0698, clamps
     * 0017A0/00175E) keeps following P1, and the s165 cull-pin keeps a
     * lagging companion ALIVE off-view — without a leash it simply walks
     * off-screen and stays invisible. Clamp its worldX into the visible
     * window every frame (RE s170: screenX = worldX - camX + $74, measured
     * from the SAT mirror; the clone identity makes the companion's rendered
     * position exactly worldX - camX + G, so the clamp is exact). The
     * widescreen margin widens the window symmetrically (g_ws_margin).
     * X-only: ground contact is the cave's $453E clamp (s168) and a pit
     * fall has no bottom-kill (documented residual), so Y stays with the
     * guest. Skipped while KO'd (the respawn already places it beside the
     * player, on-screen). Shared/average camera = separate later decision. */
    static uint32_t s_leash_frames, s_leash_clamps, s_leash_viol;
    static int s_leash_announced, s_leash_chk = -1;
    if (s_leash_chk < 0) s_leash_chk = getenv("GENESIS_COOP_LEASH_CHECK") ? 1 : 0;
    if (!s_ko) {
        int16_t camx = (int16_t)glue_peek16(0x00FF0698);
        int16_t lwx  = (int16_t)glue_peek16(ctx + 0x16);
        int16_t lo = (int16_t)(camx - COOP_LEASH_G + COOP_LEASH_M - g_ws_margin);
        int16_t hi = (int16_t)(camx - COOP_LEASH_G + 320 + g_ws_margin - COOP_LEASH_M);
        if (s_leash_chk) {
            s_leash_frames++;
            /* +-8px tolerance: the camera word is read BEFORE the guest scroll
             * (RE s170 taps: the companion trails the clamp by a steady ~3px —
             * one scroll step between hook and end-of-frame), so the strict
             * [lo,hi] membership test would flag the working leash every
             * sprint frame. 8 = 3px scroll phase + 4px impulse/phase slack;
             * beyond that is a real failure. */
            if (lwx < (int16_t)(lo - 8) || lwx > (int16_t)(hi + 8)) s_leash_viol++;
        }
        if (lwx < lo) {
            glue_poke16(ctx + 0x16, (uint16_t)lo);
            s_leash_clamps++;
        } else if (lwx > hi) {
            glue_poke16(ctx + 0x16, (uint16_t)hi);
            s_leash_clamps++;
        }
        if (s_leash_chk) {
            if (!s_leash_announced && s_leash_clamps) {
                s_leash_announced = 1;
                fprintf(stderr,
                        "[COOP-LEASH] armed G=$%02X M=%u win=[%04X,%04X] "
                        "camx=%04X first-clamp cwx=%04X (fc=%u)\n",
                        COOP_LEASH_G, COOP_LEASH_M, (uint16_t)lo, (uint16_t)hi,
                        (uint16_t)camx, (uint16_t)lwx, s_fc);
            }
            if (s_leash_frames && (s_leash_frames % 300) == 0) {
                fprintf(stderr,
                        "[COOP-LEASH] fc=%u f=%llu frames=%u clamps=%u viol=%u\n",
                        s_fc, (unsigned long long)g_frame_count,
                        s_leash_frames, s_leash_clamps, s_leash_viol);
            }
        }
    }

    uint16_t held = glue_peek16(0x00FF0504);   /* P2 held */
    uint16_t edge = glue_peek16(0x00FF050E);   /* P2 rising edge */

    /* Walk: impulse X (+0x32), 8.8 fixed point (0x0100 = 1 px/frame). Hold
     * velocity X (+0x36) at 0 so $0026D4 adds nothing of its own. */
    int16_t ix = (held & 0x08) ? 0x0180 : (held & 0x04) ? (int16_t)-0x0180 : 0;
    glue_poke16(ctx + 0x36, 0);
    glue_poke16(ctx + 0x32, (uint16_t)ix);

    /* Jump/gravity via velocity Y (+0x38): $0026D4 folds it into impulse Y
     * (+0x34), $002752 integrates. s168 d4 (F-009): the floor is no longer the
     * config spawn Y — the cave's yield_cont now calls the guest's own ground
     * clamp $00453E every dispatcher resume (a4 = companion ctx), giving a
     * real per-X tile surface. The clamp zeroes +$38 on landing, so vy == 0
     * is the grounded signal and the B rising edge only fires from rest.
     * Two pokes keep the clamp on its safe path: +$1E (dy) = 0 makes its ride
     * pre-check $004744 take the beq -> $47EE return-0 branch (no ride
     * coupling in v1), and +$26 (y1/feet) is refreshed from the integrated
     * world Y so the clamp scans the CURRENT row pair (y1 is stale between
     * integration and the next resume otherwise). Gravity is capped at 0x600
     * so a fall cannot tunnel past the clamp's 2-row scan window. */
    int16_t wy = (int16_t)glue_peek16(ctx + 0x18);
    int16_t vy0 = (int16_t)glue_peek16(ctx + 0x38);  /* clamp-zeroed => grounded */
    int16_t vy;
    if (vy0 == 0 && (edge & 0x10)) {
        vy = (int16_t)-0x0500;   /* jump from grounded */
    } else {
        vy = vy0 + 0x0040;       /* gravity (always: walking off an edge must
                                  * fall, so no "rest at vy 0" shortcut) */
        if (vy > 0x0600) vy = 0x0600;
    }
    glue_poke16(ctx + 0x1E, 0);                          /* dy: $4744 skip path */
    glue_poke16(ctx + 0x26, (uint16_t)(wy + 0x18));      /* y1: fresh feet */
    glue_poke16(ctx + 0x38, (uint16_t)vy);

    /* s172 d4(4): companion motion state for the pose picker (host-known,
     * no guest RE needed). Air from the poked velocity: ground gravity
     * residuals stay <= $0100 (RE s172 trace), jump ($-0500)/fall (>= $0200)
     * exceed the $0200 threshold. The jump arc is deterministic (vy0 -$0500,
     * gravity +$0040/hook): apex ~12-17 hooks, landing ~30-34 — the first 24
     * hooks are apex-protected (rise pose while vy<0, then fall; the guest
     * flips rise->fall at the apex with no stand blip), and only after hook
     * 24 does a clamp-zeroed vy0 ($0000 = ground contact) clear air. Stairs
     * never set air (the clamp steps wy; the poked vy stays small); a
     * walk-off-edge fall sets air at vy >= $0200 (~8 hooks late, v1
     * residual). */
    s_cmp_walk = (ix != 0);
    if (ix > 0) s_cmp_face = 1;
    else if (ix < 0) s_cmp_face = -1;
    if (vy < 0) {                   /* jump: air + rise, timer reset */
        s_cmp_air = 1; s_cmp_rise = 1; s_air_t = 0;
    } else if (s_cmp_air) {
        s_air_t++;
        s_cmp_rise = 0;             /* apex zone + fall: fall pose */
        if (s_air_t >= 24 && vy0 == 0) s_cmp_air = 0;   /* landed */
    } else if (vy >= 0x0200) {      /* edge fall (no jump): air, no rise */
        s_cmp_air = 1; s_cmp_rise = 0; s_air_t = 99;
    }
    /* s180 F-011: crouch pick state — P2 holds DOWN while grounded and still
     * (mirrors the learn-side tag: the guest's crouch dodge pose is a
     * stationary vy=0/dx=0 pose; DOWN+direction walks as usual). Grounded =
     * this hook's vy below the fall threshold, NOT vy0==0: the ground clamp
     * does not zero the gravity poke every hook (vy0 flaps 0/0x40 on flat
     * ground — measured s180: a strict vy0==0 test made the crouch pick
     * alternate stand/crouch every hook). After the air block so s_cmp_air
     * is this hook's value. */
    s_cmp_crouch = (held & 0x02) && ix == 0 && vy < 0x0200 && !s_cmp_air;

}

/* s169 d4(2) F-008: the player uploader's SAT entry range (RE: captures-us/
 * s169 dump-diff — the live subset is the current pose; stand/walk/jump on the
 * probe all use 21-24, 25-28 are parked pose reserves at Y=$0180). The clone
 * takes the LIVE subset (pose-following) into clone slots 76-79. */
static const uint8_t s_player_sat_idx[8] = {21,22,23,24,25,26,27,28};
#define COOP_CLONE_BASE 76u
/* s174 F-011: pool cap 8. Insert picks COOP_CLONE_BASE..+3 first, then any
 * guest-PARKED slot (Y=$0180/0 at insert time) from 36..75 as overflow:
 * parked = the guest's builder does not need it this frame (it re-parks every
 * pass, and we re-write every pass after the builder), so borrowing it is
 * invisible to the guest and the V-int upload. */
#define COOP_CLONE_MAX  8u
#define COOP_CLONE_POOL_LO 36u
#define COOP_CLONE_POOL_HI 75u

/* s177 F-013: last-inserted clone slots + their Y, for the $0048D6 unpark
 * hook. The guest's per-frame object sweep (func_004882, JSR $000796/$0007D6
 * — AFTER the $000782 render seam) re-parks every unused SAT entry's Y word to
 * $0180, clone slots included: on frames the render hook does not hit, the
 * V-int upload sees parked clones = the F-013 constant blink/semi-transparency
 * (proven by the s177 OBJ-TL park tap: slots 76-79 parked every frame). The
 * hook at $0048D6 (the park loop's addq #8,A1, immediately after each Y store)
 * restores the clone's Y at the park site itself, per entry, every frame. */
static uint32_t s_pool_last[COOP_CLONE_MAX];
static uint16_t s_pool_cy[COOP_CLONE_MAX];
static int s_pool_np;

/* Render seam at $000782: AFTER the guest's per-frame sprite builder (player
 * def code during $0031B2 + $0039EC) and BEFORE the V-int DMA upload, so the
 * companion's SAT entries survive. The guest rebuilds the sprite LINK chain and
 * parks unused entries each frame, so the clone slots must be INSERTED into
 * the chain (terminator.link = 76, last clone's link = 0). Size/flip byte =
 * SAT word1 high byte (0xFF00); link = low 7 bits (0x7F).
 * s169 d4(2): dedicated art = clone the PLAYER's own live SAT entries (the
 * guest uploader's Boogerman tiles + its current animation pose) translated by
 * the companion-player WORLD delta. Screen = world - cam + bias is
 * translation-invariant, so clone_i = P_i + (comp - player) re-poses the
 * companion with the player's exact frame — no per-sprite offsets, no borrowed
 * HUD tile (the s163 placeholder took the first live entry = the lives icon,
 * F-008). Residual: the 21-28 range is proven on the level-1 field only
 * (single-level d-stage scope). */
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
    /* s172 RE: pose-learning source data at the render seam (P1 state + the
     * live SAT entries the guest's uploader just wrote). */
    if (re_trace_on()) {
        static int s_po_n;
        static int16_t s_prev_pwx;
        if (s_po_n++ < trace_cap()) {
            int16_t pvy = (int16_t)glue_peek16(0x00FF1A0Eu + 0x38);
            int16_t pwx = (int16_t)glue_peek16(0x00FF1A0Eu + 0x16);
            fprintf(stderr, "[COOP-POSE] f=%llu vy=%04X dx=%d live:",
                    (unsigned long long)g_frame_count, (uint16_t)pvy,
                    (int)(int16_t)(pwx - s_prev_pwx));
            s_prev_pwx = pwx;
            for (int i = 0; i < 8; i++) {
                uint32_t s = 0x00FF146Eu + s_player_sat_idx[i] * 8;
                uint16_t y = glue_peek16(s);
                if (y == 0x0180 || y == 0) continue;
                fprintf(stderr, " e%d=%04X/%04X/%04X/%04X", s_player_sat_idx[i],
                        y, glue_peek16(s + 2), glue_peek16(s + 4),
                        glue_peek16(s + 6));
            }
            fprintf(stderr, "\n");
        }
    }
    /* s166 d3b: invulnerability flicker — skipping the SAT insert entirely
     * hides the companion for that frame (the guest parks unused entries);
     * bit-1 parity gives a 2-frame on/off blink (~15Hz). KO = blackout. */
    if (s_ko || (s_invuln & 2)) return;
    int16_t wx   = (int16_t)glue_peek16(ctx + 0x16);
    int16_t wy   = (int16_t)glue_peek16(ctx + 0x18);
    int16_t p1wx = (int16_t)glue_peek16(0x00FF1A0Eu + 0x16);
    int16_t p1wy = (int16_t)glue_peek16(0x00FF1A0Eu + 0x18);
    int16_t dwx  = (int16_t)(wx - p1wx);
    int16_t dwy  = (int16_t)(wy - p1wy);

    /* Collect the player's live entries (the guest uploader's current pose). */
    int16_t lx[8], ly[8];
    uint16_t lw1[8], lw2[8];
    int ln = 0;
    for (int i = 0; i < 8; i++) {
        uint32_t s = 0x00FF146Eu + s_player_sat_idx[i] * 8;
        uint16_t y = glue_peek16(s);
        if (y == 0x0180 || y == 0) continue;   /* parked pose reserve */
        lx[ln] = (int16_t)glue_peek16(s + 6);
        ly[ln] = (int16_t)y;
        lw1[ln] = glue_peek16(s + 2);
        lw2[ln] = glue_peek16(s + 4);
        ln++;
    }

    /* s172 d4(4): learn the player's pose into its (state, facing) ring.
     * P1 state: airborne via its vy word (clean $0000 grounded — RE s172),
     * walking via its worldX delta, facing = delta sign / last. */
    int16_t pvy = (int16_t)glue_peek16(0x00FF1A0Eu + 0x38);
    static int16_t s_prev_p1wx;
    int16_t pdx = (int16_t)(p1wx - s_prev_p1wx);
    s_prev_p1wx = p1wx;
    int p1state;
    if (pvy != 0)            p1state = (pvy < 0) ? COOP_ANIM_RISE : COOP_ANIM_FALL;
    else if (pdx != 0)       { p1state = COOP_ANIM_WALK; }
    /* s180 F-011: crouch tag = P1's DOWN pad bit ($FF0502, s160 RE) held
     * while grounded+still — the renderer's vy/dx classification cannot see
     * it (crouch = vy 0, dx 0 = "stand"), and idle sway (h 0x21) vs crouch
     * (h 0x20) is 1px apart, so height cannot separate them either (s179
     * probe3). Before s180 these frames landed in the stand ring (rejected
     * by the s177 height gate) and P2 crouch had no pose source at all. */
    else if (glue_peek16(0x00FF0502) & 0x02)
                             p1state = COOP_ANIM_CROUCH;
    else                     p1state = COOP_ANIM_STAND;
    /* s182 F-012: facing from the SET's own tile family (05=R / 0D=L, s172
     * RE). s_p1_face only updated on walk dx, so stand/crouch/air frames kept
     * the last walk face and stored left-facing poses under right-facing keys
     * (measured s182: trace.log stand rn=1 fam=0D under face=+1, cnt=1706) =>
     * wrong-facing companion renders (F-012). Ties (mixed sets) go +1; the
     * coherence gate rejects mixed sets at learn anyway. */
    int n05 = 0, n0d = 0;
    for (int i = 0; i < ln; i++) {
        uint8_t hi = (uint8_t)(lw2[i] >> 8);
        if (hi == 0x05) n05++;
        else if (hi == 0x0D) n0d++;
    }
    int cface = (n05 >= n0d) ? 1 : -1;
    coop_anim_learn(p1state, cface, p1wx, p1wy,
                    (int16_t)glue_peek16(0x00FF0698), lx, ly, lw1, lw2, ln);

    /* Companion pose pick: its own motion state (frame-hook tracking) ->
     * ring snapshot (cycled every 8 frames) or the s169 live-mirror fallback.
     * s180: crouch joins the pick states (P2 DOWN while grounded+still). */
    int cstate = s_cmp_air ? (s_cmp_rise ? COOP_ANIM_RISE : COOP_ANIM_FALL)
                           : s_cmp_walk ? COOP_ANIM_WALK
                           : s_cmp_crouch ? COOP_ANIM_CROUCH
                           : COOP_ANIM_STAND;
    int ckey = cstate * 2 + (s_cmp_face > 0 ? 1 : 0);
    /* s184 F-011/F-012: companion-owned animation clock. The old cycle
     * ((g_frame_count>>3)%rn) was phase-locked to the guest's global art
     * cadence, so the companion walked/swayed IN SYNC with P1 - the "P1
     * animations still mirror on P2" perception (s183 re-test, fourth
     * marker-vs-play gap). The clock now advances from the companion's OWN
     * state entry (reset on every cstate change) plus a fixed per-key phase
     * offset, so P2's cycle starts and progresses independently of P1. */
    if (cstate != s_cmp_last_cstate) { s_cmp_anim_tick = 0; s_cmp_last_cstate = cstate; }
    else s_cmp_anim_tick++;
    /* s174 F-011 diagnose: GENESIS_COOP_NO_RING=1 forces the s169 live-mirror
     * path (A/B against the ring pick — isolates ring data vs insertion). */
    static int s_no_ring = -1;
    if (s_no_ring < 0)
        s_no_ring = getenv("GENESIS_COOP_NO_RING") ? 1 : 0;
    uint16_t src_w1[COOP_CLONE_MAX], src_w2[COOP_CLONE_MAX];
    uint16_t cy_[COOP_CLONE_MAX], cx_[COOP_CLONE_MAX];
    int n = 0;
    const coop_anim_snap *snap = 0;
    if (!s_no_ring && s_ring_n[ckey]) {
        uint8_t rn = s_ring_n[ckey];
        snap = &s_ring[ckey][(int)(((s_cmp_anim_tick >> 3) + ckey * 3) % rn)];
    }
    /* s182 F-011: pick-time shatter catcher — a torn ring snapshot replays
     * its jigsaw every 8 frames (the persistent user-visible symptom); the
     * learn gate must prevent one, this proves it (battery asserts zero
     * [COOP-TEAR] lines; play-pattern acceptance, HARNESS s178 rule). */
    if (snap && !coop_set_coherent(cstate, s_cmp_face, snap->x, snap->y,
                                   snap->w2, (int)snap->n))
        fprintf(stderr, "[COOP-TEAR] f=%llu key=%d st=%d n=%u\n",
                (unsigned long long)g_frame_count, ckey, cstate,
                (unsigned)snap->n);
    if (snap) {
        int16_t camx = (int16_t)glue_peek16(0x00FF0698);
        for (int i = 0; i < snap->n && n < (int)COOP_CLONE_MAX; i++) {
            src_w1[n] = snap->w1[i];
            src_w2[n] = snap->w2[i];
            cy_[n] = (uint16_t)(snap->y[i] + (int16_t)(wy - snap->capWy));
            cx_[n] = (uint16_t)(snap->x[i] + (int16_t)(wx - snap->capWx)
                                - (int16_t)(camx - snap->capCamX));
            n++;
        }
    } else {
        /* s169 live mirror (unlearned key): translate the player's live
         * entries by the world delta; word1/word2 verbatim. */
        for (int i = 0; i < ln && n < (int)COOP_CLONE_MAX; i++) {
            src_w1[n] = lw1[i];
            src_w2[n] = lw2[i];
            cy_[n] = (uint16_t)(ly[i] + dwy);
            cx_[n] = (uint16_t)(lx[i] + dwx);
            n++;
        }
    }

    /* s174 F-011 diagnose: the picker's decision + the clone set as written
     * (GENESIS_COOP_RE_TRACE; inert by default). Cross-reference with the
     * [COOP-POSE] live entries and a DUMP_RAM SAT mirror: the shatter
     * hypotheses (torn snapshot / stale clone slots / ring-index jump) are
     * all visible here — a torn snapshot shows mixed x-offset families, a
     * stale-slot draw shows clone slots beyond n carrying chain links. */
    if (re_trace_on()) {
        static int s_pk_n;
        static const char *s_pk_sn[5] = {"stand", "walk", "rise", "fall",
                                         "crouch"};
        if (s_pk_n++ < trace_cap()) {
            int slot = snap ? (int)(((s_cmp_anim_tick >> 3) + ckey * 3)
                                    % s_ring_n[ckey]) : -1;
            fprintf(stderr, "[COOP-PICK] f=%llu key=%d st=%s face=%d src=%s "
                    "rn=%u slot=%d own=%u n=%d clones=",
                    (unsigned long long)g_frame_count, ckey, s_pk_sn[cstate],
                    s_cmp_face, snap ? "learned" : "live",
                    s_ring_n[ckey], slot, (unsigned)s_cmp_anim_tick, n);
            for (int i = 0; i < n; i++)
                fprintf(stderr, " %04X/%04X/%04X/%04X",
                        (uint16_t)cx_[i], (uint16_t)cy_[i],
                        src_w1[i], src_w2[i]);
            fprintf(stderr, "\n");
        }
    }

    /* s172 F-010 evidence: state/source-change log, the INDEP proof (the
     * companion renders a LEARNED airborne pose while P1 stands and the
     * pattern sets differ — companion frames no longer P1's), periodic
     * summary (keys learned / INDEP count). */
    static int s_anim_last_key = -1, s_anim_sum_n;
    static const char *s_anim_sn[5] = {"stand", "walk", "rise", "fall",
                                       "crouch"};
    int akey = ckey * 2 + (snap ? 1 : 0);
    if (akey != s_anim_last_key) {
        s_anim_last_key = akey;
        fprintf(stderr, "[COOP-ANIM] f=%llu st=%s face=%d src=%s n=%d\n",
                (unsigned long long)g_frame_count, s_anim_sn[cstate],
                s_cmp_face, snap ? "learned" : "live", n);
    }
    if (snap && s_cmp_air && p1state == COOP_ANIM_STAND) {
        int diff = (n != ln);
        for (int i = 0; !diff && i < n; i++)
            if (src_w2[i] != lw2[i]) diff = 1;
        if (diff) {
            s_anim_indep++;
            if (s_anim_indep == 1)
                fprintf(stderr, "[COOP-ANIM] INDEP f=%llu cmp-st=%s "
                        "cmp-w2=%04X p1-st=stand p1-w2=%04X\n",
                        (unsigned long long)g_frame_count,
                        s_anim_sn[cstate], n ? src_w2[0] : 0, ln ? lw2[0] : 0);
        }
    }
    if (++s_anim_sum_n >= 240) {
        s_anim_sum_n = 0;
        int keys = 0;
        for (int k = 0; k < COOP_ANIM_KEYS; k++) keys += (s_ring_n[k] != 0);
        fprintf(stderr, "[COOP-ANIM] SUMMARY f=%llu keys=%d indep=%u\n",
                (unsigned long long)g_frame_count, keys, s_anim_indep);
    }

    /* s174 F-011: choose the clone slots — preferred 76..79 first, then
     * guest-PARKED slots (36..75) as overflow so a 5-7-tile frame renders
     * whole (the s172 clip-to-4 shatter, F-011). Parked = unused by the guest
     * this frame; the builder re-parks and we re-write every pass. */
    uint32_t pool[COOP_CLONE_MAX];
    int np = 0;
    for (int i = 0; i < 4; i++) pool[np++] = COOP_CLONE_BASE + i;
    for (uint32_t s = COOP_CLONE_POOL_LO;
         s <= COOP_CLONE_POOL_HI && np < n; s++) {
        if ((uint32_t)np >= COOP_CLONE_MAX) break;
        uint16_t y = glue_peek16(0x00FF146Eu + s * 8);
        if (y == 0x0180 || y == 0) pool[np++] = s;
    }
    if (np < n) n = np;   /* graceful clip if no free slots (never in probes) */
    s_pool_np = n;   /* boogerman_coop_relink() (sweep tail) keys on this */
    for (int i = 0; i < n; i++) { s_pool_last[i] = pool[i]; s_pool_cy[i] = cy_[i]; }

    /* walk the VDP sprite link chain from entry 0 to its terminator */
    uint32_t idx = 0;
    for (int guard = 0; guard < 80; guard++) {
        uint16_t lk = glue_peek16(0x00FF146E + idx * 8 + 2) & 0x7F;
        if (!lk) break;
        idx = lk;
    }
    /* Insert the clone sub-chain at the chain tail. Two loop guards (s163: a
     * self-loop in the VDP sprite chain hangs the guest sprite builder): if
     * the guest terminator IS 76 its link survived from last frame — do not
     * relink 76 -> 76; if the terminator is any other pool slot the guest
     * chain already reaches the pool there, so relinking it to pool[0] would
     * loop pool[k] -> pool[0] -> ... -> pool[k]. */
    int idx_in_pool = 0;
    for (int i = 0; i < np; i++) if (idx == pool[i]) idx_in_pool = 1;
    if (!idx_in_pool && idx != pool[0]) {
        uint16_t tw = glue_peek16(0x00FF146E + idx * 8 + 2);
        glue_poke16(0x00FF146E + idx * 8 + 2,
                    (uint16_t)((tw & 0xFF00) | pool[0]));
    }
    for (int i = 0; i < n; i++) {
        uint32_t d = 0x00FF146Eu + pool[i] * 8;
        uint16_t link = (i + 1 < n) ? (uint16_t)pool[i + 1] : 0;
        glue_poke16(d + 0, cy_[i]);
        glue_poke16(d + 2, (uint16_t)((src_w1[i] & 0xFF00) | link));
        glue_poke16(d + 4, src_w2[i]);
        glue_poke16(d + 6, cx_[i]);
    }

    /* s169 battery gate (GENESIS_COOP_ART_CHECK): per-frame self-check (s174:
     * one-shot was too weak a shatter-catcher) that the clone pokes LANDED in
     * the mirror (read-back == source) and that a real multi-tile pose was
     * cloned (n >= 2, n == src = no clip). The mirror property itself is
     * structural (the clones are read-and-copied from the player entries);
     * the visual proof is the probe capture + dump diff (SESSIONS s169). */
    static int s_art_env = -1;
    if (s_art_env < 0) s_art_env = getenv("GENESIS_COOP_ART_CHECK") ? 1 : 0;
    if (s_art_env && n) {
        int srcn = snap ? (int)snap->n : ln;
        int ok = (n >= 2) && (n == srcn);   /* no-clip: F-011 shatter-catcher */
        for (int i = 0; i < n; i++) {
            uint32_t d = 0x00FF146Eu + pool[i] * 8;
            if (glue_peek16(d + 4) != src_w2[i] ||
                (glue_peek16(d + 2) & 0xFF00) != (src_w1[i] & 0xFF00)) ok = 0;
        }
        fprintf(stderr, "[COOP-ART] n=%d src=%d match=%d dwx=%d dwy=%d\n",
                n, srcn, ok, dwx, dwy);
    }
}

/* s177 F-013: un-park the clone slot the guest park sweep just parked.
 * Called from the $0048D6 instruction hook with A1 = the park loop's entry
 * pointer (already advanced past the stored entry, hence the -8). Same hide
 * condition as the render insert, so invuln flicker / KO blackout still work
 * (there the park is left in place on purpose). */
void boogerman_coop_unpark(uint32_t a1) {
    if (!s_pool_np || (s_ko || (s_invuln & 2))) return;
    /* The park store is [A1+$146E], so at $0048D6 (hook fires BEFORE the
     * addq) A1 = $FF0000 + slot*8 — the just-parked entry is at A1 itself. */
    uint32_t off = a1 - 0x00FF0000u;
    if (off > (80u - 1u) * 8u || (off & 7u)) return;
    uint32_t slot = off >> 3;
    for (int i = 0; i < s_pool_np; i++)
        if ((uint32_t)s_pool_last[i] == slot) {
            glue_poke16(0x00FF146Eu + slot * 8u, s_pool_cy[i]);
            return;
        }
}

/* s177 F-013 (second half): chain re-link at the sweep tail ($0048DE rts).
 * The s177 SAT dump (probe4, sat-crouch-open.bin) shows the clone subchain
 * 76->77->78->79 intact but the guest chain TERMINATED at entry 23 at dump
 * time: whatever rebuilds/parks the chain after the $000782 seam cut the
 * terminator->pool[0] link, so the upload never walked into the clones.
 * $0048DE is the park loop's exit — the last host-write point before the
 * V-int upload — so re-linking there guarantees the chain reaches the pool
 * at upload time regardless of which guest write cut it. Same hide gate as
 * the insert; idempotent per frame (sweeps may call it twice). */
void boogerman_coop_relink(void) {
    if (!s_pool_np || (s_ko || (s_invuln & 2))) return;
    uint16_t mode = glue_peek16(0x00FF0244) & 0x00FF;
    if (mode != 0x10 && mode != 0x24) return;
    /* walk the VDP sprite link chain from entry 0 to its terminator */
    uint32_t idx = 0;
    for (int guard = 0; guard < 80; guard++) {
        uint16_t lk = glue_peek16(0x00FF146E + idx * 8 + 2) & 0x7F;
        if (!lk) break;
        idx = lk;
    }
    for (int i = 0; i < s_pool_np; i++)
        if (idx == (uint32_t)s_pool_last[i]) return;   /* chain reaches pool */
    uint16_t tw = glue_peek16(0x00FF146E + idx * 8 + 2);
    glue_poke16(0x00FF146E + idx * 8 + 2,
                (uint16_t)((tw & 0xFF00) | s_pool_last[0]));
}
