/* boogerman_launcher.c — clean-room SDL2 launcher UI for BoogermanEngine.
 * Renders with the runner's shared software bitmap font (overlay_draw) into
 * an ARGB framebuffer uploaded as a streaming texture; navigable by keyboard
 * and SDL_GameController (Deck-friendly). Settings and bindings round-trip
 * through the runner's own settings.ini via app_config_save. */
#include "boogerman_launcher.h"
#include "app_config.h"
#include "input_map.h"
#include "game_spec.h"
#include "overlay_draw.h"
#include "png_write.h"

#include <SDL.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <time.h>

#ifdef _WIN32
#include <windows.h>
#else
#include <dirent.h>
#endif

#define LW 640
#define LH 360

enum { C_BG = 0xFF14181C, C_SEL = 0xFF2E4A62, C_TXT = 0xFFFFFFFF,
       C_DIM = 0xFF9AA7B4, C_GRN = 0xFF59D867, C_YEL = 0xFFE8C84A };

enum { NAV_NONE = -1, NAV_UP, NAV_DOWN, NAV_LEFT, NAV_RIGHT, NAV_A, NAV_B, NAV_START, NAV_X };

enum { SCR_MENU, SCR_ROM, SCR_CTL, SCR_SET, SCR_SAVES, SCR_CHEATS, SCR_LEVEL };

/* s148 M7a: the runner's local_states infra owns native_save_N.bin (+ .thumb)
 * next to settings.ini; the launcher browses, loads (boot-state handoff) and
 * deletes them. In-game saving stays on the runner hotkeys. */
#define SAV_SLOT_COUNT 9
#define SAV_THUMB_W 128
#define SAV_THUMB_H 90
typedef struct {
    int exists, has_thumb;
    char when[24];
    uint32_t thumb[SAV_THUMB_W * SAV_THUMB_H];
} SavSlot;
static SavSlot s_slots[SAV_SLOT_COUNT];
static char s_save_dir[600];
static int s_sav_sel, s_cht_sel, s_del_arm = -1;
static int s_lvl_sel, s_lvl_top;

typedef struct { char name[280]; int is_dir; } RomEntry;

static uint32_t s_fb[LW * LH];
static int s_screen = SCR_MENU;
static int s_menu_sel, s_ctl_sel, s_ctl_top, s_set_sel;
static int s_ctl_player;          /* s161 M7d d1: CONTROLS page, 0 = P1, 1 = P2 */
static int s_rebind = -1;
static char s_dir[600], s_rom[600], s_rom_info[160], s_msg[160];
static RomEntry s_ent[400];
static int s_ent_n, s_ent_sel, s_ent_top;
static SDL_GameController *s_pad;
static SDL_JoystickID s_pad_jid = -1;
static int s_syn[256], s_syn_key[256], s_syn_pad[256], s_syn_n, s_syn_i;
static const char *s_shot;
static int s_shot_n;

static int ci_cmp(const char *a, const char *b)
{
    while (*a && *b) {
        int ca = *a, cb = *b;
        if (ca >= 'a' && ca <= 'z') ca -= 32;
        if (cb >= 'a' && cb <= 'z') cb -= 32;
        if (ca != cb) return ca - cb;
        a++; b++;
    }
    return (unsigned char)*a - (unsigned char)*b;
}

/* FONT8 covers 32..90; fold the rest so paths never render as '?'. */
static void ui_text(int x, int y, const char *s, uint32_t col, int scale)
{
    char buf[700];
    size_t n = 0;
    for (; *s && n < sizeof buf - 1; s++) {
        char c = *s;
        if (c == '[' || c == '{') c = '(';
        else if (c == ']' || c == '}') c = ')';
        else if (c == '|' || c == '^' || c == '~' || c == '_' || c == '`') c = '-';
        buf[n++] = c;
    }
    buf[n] = 0;
    gen_ovl_draw_text(s_fb, LW, LH, x, y, buf, col, scale);
}

static void fit_head(const char *s, char *out, size_t cap, int maxch)
{
    if ((int)strlen(s) <= maxch) snprintf(out, cap, "%s", s);
    else snprintf(out, cap, "%.*s..", maxch - 2, s);
}

static void fit_tail(const char *s, char *out, size_t cap, int maxch)
{
    int n = (int)strlen(s);
    if (n <= maxch) snprintf(out, cap, "%s", s);
    else snprintf(out, cap, "..%s", s + n - (maxch - 2));
}

static void norm_dir(char *d)
{
    for (char *p = d; *p; p++) if (*p == '\\') *p = '/';
    size_t n = strlen(d);
    while (n > 1 && d[n - 1] == '/') d[--n] = 0;
#ifdef _WIN32
    if (n == 2 && d[1] == ':') { d[2] = 0; }  /* drive root stays "S:" */
#endif
}

static int dir_is_root(void)
{
#ifdef _WIN32
    return strlen(s_dir) == 2 && s_dir[1] == ':';
#else
    return strcmp(s_dir, "/") == 0;
#endif
}

static void path_join(char *out, size_t cap, const char *dir, const char *name)
{
    snprintf(out, cap, "%s/%s", dir, name);
}

static void path_parent(char *out, size_t cap, const char *path)
{
    /* tmp buffer: callers pass out == path; overlapping snprintf is UB and
     * glibc corrupts it (MSVC tolerated it). */
    char tmp[600];
    snprintf(tmp, sizeof tmp, "%s", path);
    norm_dir(tmp);
    char *slash = strrchr(tmp, '/');
    if (!slash) tmp[0] = 0;
    else if (slash == tmp) tmp[1] = 0;          /* "/" */
    else *slash = 0;
#ifdef _WIN32
    if (strlen(tmp) == 2 && tmp[1] == ':') tmp[2] = 0;
#endif
    snprintf(out, cap, "%s", tmp);
}

static int has_rom_ext(const char *name)
{
    const char *dot = strrchr(name, '.');
    if (!dot) return 0;
    return ci_cmp(dot, ".gen") == 0 || ci_cmp(dot, ".bin") == 0 ||
           ci_cmp(dot, ".md") == 0 || ci_cmp(dot, ".smd") == 0;
}

static int entry_cmp(const void *a, const void *b)
{
    const RomEntry *x = a, *y = b;
    if (x->is_dir != y->is_dir) return x->is_dir ? -1 : 1;
    return ci_cmp(x->name, y->name);
}

static void list_dir(void)
{
    s_ent_n = 0;
    if (!dir_is_root() && s_ent_n < 400) {
        snprintf(s_ent[s_ent_n].name, sizeof s_ent[0].name, "..");
        s_ent[s_ent_n].is_dir = 1;
        s_ent_n++;
    }
#ifdef _WIN32
    char pat[700];
    path_join(pat, sizeof pat, s_dir, "*");
    WIN32_FIND_DATAA fd;
    HANDLE h = FindFirstFileA(pat, &fd);
    if (h != INVALID_HANDLE_VALUE) {
        do {
            if (!strcmp(fd.cFileName, ".") || !strcmp(fd.cFileName, "..")) continue;
            if (fd.cFileName[0] == '.') continue;
            int is_dir = (fd.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) != 0;
            if (!is_dir && !has_rom_ext(fd.cFileName)) continue;
            if (s_ent_n >= 400) { snprintf(s_msg, sizeof s_msg, "DIR LARGE - FIRST 400 ENTRIES"); break; }
            snprintf(s_ent[s_ent_n].name, sizeof s_ent[0].name, "%s", fd.cFileName);
            s_ent[s_ent_n].is_dir = is_dir;
            s_ent_n++;
        } while (FindNextFileA(h, &fd));
        FindClose(h);
    }
#else
    DIR *d = opendir(s_dir);
    if (d) {
        struct dirent *e;
        while ((e = readdir(d)) != NULL) {
            if (e->d_name[0] == '.') continue;
            char full[700];
            path_join(full, sizeof full, s_dir, e->d_name);
            struct stat st;
            if (stat(full, &st) != 0) continue;
            int is_dir = S_ISDIR(st.st_mode);
            if (!is_dir && !has_rom_ext(e->d_name)) continue;
            if (s_ent_n >= 400) { snprintf(s_msg, sizeof s_msg, "DIR LARGE - FIRST 400 ENTRIES"); break; }
            snprintf(s_ent[s_ent_n].name, sizeof s_ent[0].name, "%s", e->d_name);
            s_ent[s_ent_n].is_dir = is_dir;
            s_ent_n++;
        }
        closedir(d);
    }
#endif
    qsort(s_ent, (size_t)s_ent_n, sizeof s_ent[0], entry_cmp);
    s_ent_sel = 0;
    s_ent_top = 0;
}

static int validate_rom(const char *path, char *info, size_t info_n,
                        char *err, size_t err_n)
{
    FILE *f = fopen(path, "rb");
    if (!f) { snprintf(err, err_n, "CANNOT OPEN FILE"); return 0; }
    fseek(f, 0, SEEK_END);
    long n = ftell(f);
    fseek(f, 0, SEEK_SET);
    uint8_t hdr[0x200];
    size_t got = fread(hdr, 1, sizeof hdr, f);
    fclose(f);
    const char *dot = strrchr(path, '.');
    if (dot && ci_cmp(dot, ".smd") == 0) {
        snprintf(err, err_n, "INTERLEAVED SMD - CONVERT TO RAW .GEN/.BIN");
        return 0;
    }
    if (got < 0x200 || memcmp(hdr + 0x100, "SEGA", 4) != 0) {
        snprintf(err, err_n, "NO SEGA HEADER - NOT A MEGA DRIVE ROM");
        return 0;
    }
    if (g_game_spec.expected_rom_size && (unsigned long)n != g_game_spec.expected_rom_size) {
        snprintf(err, err_n, "WRONG SIZE - NEED %uMB RAW IMAGE",
                 (unsigned)(g_game_spec.expected_rom_size / 1048576u));
        return 0;
    }
    char region = (char)hdr[0x1F0];
    int pal = region == 'E' || region == 'F' || region == 'B' || region == 'H';
    snprintf(info, info_n, "REGION %c (%s) - SIZE OK - SEGA OK", region, pal ? "PAL" : "NTSC");
    return 1;
}

static void pad_bind_name(const GamepadBind *b, char *out, size_t n)
{
    if (b->kind == GP_BIND_BUTTON)
        snprintf(out, n, "%s", SDL_GameControllerGetStringForButton((SDL_GameControllerButton)b->code));
    else if (b->kind == GP_BIND_AXIS)
        snprintf(out, n, "%s%c", SDL_GameControllerGetStringForAxis((SDL_GameControllerAxis)b->code),
                 b->axis_dir < 0 ? '-' : '+');
    else
        snprintf(out, n, "NONE");
}

static void key_name(int sc, char *out, size_t n)
{
    if (!sc) snprintf(out, n, "NONE");
    else snprintf(out, n, "%s", SDL_GetScancodeName((SDL_Scancode)sc));
}

/* ---- drawing ---------------------------------------------------------- */

static void draw_header(const char *title)
{
    gen_ovl_fill_rect(s_fb, LW, LH, 0, 0, LW, LH, C_BG);
    ui_text(16, 8, title, C_GRN, 3);
}

static void draw_footer(const char *help)
{
    if (s_msg[0]) ui_text(16, 330, s_msg, C_YEL, 1);
    ui_text(16, 344, help, C_DIM, 1);
}

static void draw_row(int y, int sel, const char *text)
{
    if (sel) gen_ovl_fill_rect(s_fb, LW, LH, 8, y - 3, LW - 16, 22, C_SEL);
    ui_text(16, y, text, sel ? C_TXT : C_DIM, 2);
}

static void draw_menu(void)
{
    draw_header("BOOGERMAN");
    ui_text(300, 16, "ENGINE-ONLY PUBLIC BUILD", C_DIM, 1);
    char line[700];
    if (s_rom[0]) {
        char tail[80];
        fit_tail(s_rom, tail, sizeof tail, 32);
        snprintf(line, sizeof line, "ROM: %s", tail);
    } else
        snprintf(line, sizeof line, "ROM: NOT SELECTED");
    ui_text(16, 44, line, C_TXT, 2);
    ui_text(16, 66, s_msg[0] ? s_msg :
            (s_rom[0] ? s_rom_info : "PICK YOUR OWN BOOGERMAN DUMP (.GEN/.BIN/.MD)"),
            s_msg[0] ? C_YEL : C_DIM, 1);
    /* s161 M7d d1: CO-OP row (idx7) toggles OFF / ON; QUIT moved 7->8.
     * s222: ON arms guest-native coop2 (P2); the legacy COMPANION was retired. */
    static const char *rows[] = { "PLAY", "CHOOSE ROM", "CONTROLS", "SETTINGS",
                                  "SAVES", "CHEATS", "LEVEL SELECT", NULL, "QUIT" };
    char coop[40];
    snprintf(coop, sizeof coop, "CO-OP: %s",
             g_app_config.coop_mode ? "ON" : "OFF");
    for (int i = 0; i < 9; i++)
        draw_row(100 + i * 26, i == s_menu_sel, i == 7 ? coop : rows[i]);
    draw_footer("UP/DOWN MOVE  A/ENTER/START SELECT  B/ESC BACK");
}

static void draw_rom(void)
{
    draw_header("CHOOSE ROM");
    char line[700];
    fit_tail(s_dir, line, sizeof line, 78);
    ui_text(16, 44, line, C_DIM, 1);
    for (int i = 0; i < 12; i++) {
        int idx = s_ent_top + i;
        if (idx >= s_ent_n) break;
        char text[300], name[80];
        fit_head(s_ent[idx].name, name, sizeof name, 36);
        snprintf(text, sizeof text, "%s%s", name, s_ent[idx].is_dir ? "/" : "");
        draw_row(64 + i * 22, idx == s_ent_sel, text);
    }
    if (!s_ent_n) ui_text(16, 64, "NO ROM FILES HERE", C_DIM, 2);
    draw_footer("UP/DOWN MOVE  A OPEN/SELECT  B BACK");
}

/* s161 M7d d1: CONTROLS gains a P2 page. Row 0 selects the player (P1/P2);
 * the remaining rows (DEVICE / PAD TYPE / buttons / RESET) edit that player's
 * bindings. P2 device is kept in sync with the CO-OP master gate. */
static int ctl_btn_count(void)
{
    return g_input_map.p[s_ctl_player].pad_type == PAD_6BUTTON ? 12 : 8;
}

static int ctl_row_count(void) { return 4 + ctl_btn_count(); }

static void ctl_row_text(int row, char *out, size_t n)
{
    PlayerInput *pi = &g_input_map.p[s_ctl_player];
    if (row == 0) {
        snprintf(out, n, "PLAYER: P1 / P2");
    } else if (row == 1) {
        static const char *dev[] = { "NONE", "KEYBOARD", "GAMEPAD", "KEYBOARD+GAMEPAD" };
        int d = pi->device;
        snprintf(out, n, "DEVICE: %s", dev[d >= 0 && d <= 3 ? d : 0]);
    } else if (row == 2) {
        snprintf(out, n, "PAD TYPE: %s", pi->pad_type == PAD_6BUTTON ? "6-BUTTON" : "3-BUTTON");
    } else if (row == ctl_row_count() - 1) {
        snprintf(out, n, "RESET DEFAULT MAPPING");
    } else {
        GenesisButton b = (GenesisButton)(row - 3);
        char kn[40], pn[40];
        key_name(pi->key[b], kn, sizeof kn);
        pad_bind_name(&pi->pad[b], pn, sizeof pn);
        snprintf(out, n, "%s  KEY: %s  PAD: %s", input_button_name(b), kn, pn);
    }
}

static void draw_ctl(void)
{
    char head[48];
    if (s_ctl_player == 1)
        snprintf(head, sizeof head, "CONTROLS P2 (CO-OP %s)",
                 g_app_config.coop_mode ? "ON" : "OFF");
    else
        snprintf(head, sizeof head, "CONTROLS P1");
    draw_header(head);
    ui_text(16, 44, "A ON A BUTTON ROW: PRESS THE NEW KEY OR PAD BUTTON", C_DIM, 1);
    for (int i = 0; i < 12; i++) {
        int idx = s_ctl_top + i;
        if (idx >= ctl_row_count()) break;
        char text[200];
        ctl_row_text(idx, text, sizeof text);
        draw_row(64 + i * 22, idx == s_ctl_sel, text);
    }
    draw_footer("UP/DOWN MOVE  A REBIND  LEFT/RIGHT CHANGE  B BACK");
}

enum { SET_SCALE, SET_FS, SET_INT, SET_FILT, SET_WS, SET_PR, SET_HD, SET_VOL, SET_FREQ, SET_SKIP, SET_REW, SET_COUNT };

static void set_row_text(int row, char *out, size_t n)
{
    switch (row) {
    case SET_SCALE: snprintf(out, n, "WINDOW SCALE: %d", g_app_config.window_scale); break;
    case SET_FS:    snprintf(out, n, "FULLSCREEN: %s", g_app_config.fullscreen ? "ON" : "OFF"); break;
    case SET_INT:   snprintf(out, n, "INTEGER SCALE: %s", g_app_config.integer_scale ? "ON" : "OFF"); break;
    case SET_FILT:  snprintf(out, n, "LINEAR FILTER: %s", g_app_config.linear_filter ? "ON" : "OFF"); break;
    /* s147: deferred-2d fixes landed (true 16:9 400x224 canvas; margin
     * continuity probe-proven forward+backtrack both modes) => experimental
     * label dropped; stays opt-in, OFF by default (fidelity guarantee). */
    case SET_WS:    snprintf(out, n, "WIDESCREEN: %s", g_app_config.custom_widescreen ? "ON" : "OFF"); break;
    case SET_PR: {
        static const char *pr[] = { "OFF", "120 HZ", "144 HZ", "DISPLAY" };
        snprintf(out, n, "HIGH REFRESH: %s", pr[app_config_presentation_index(g_app_config.presentation_rate)]);
        break;
    }
    /* s145 stage 2c: internal-res GPU re-raster of the native VDP jobs.
     * Video init reads internal_scale after the launcher => applies on PLAY.
     * Native 4:3 presentation only; the widescreen canvas owns its rows. */
    case SET_HD: {
        static const int scales[] = { 1, 2, 4, 8 };
        static const char *hd[] = { "OFF", "2X", "4X", "8X" };
        int i = 0;
        while (i < 4 && scales[i] != g_app_config.internal_scale) i++;
        if (i < 4) snprintf(out, n, "HD REDRAW: %s", hd[i]);
        else snprintf(out, n, "HD REDRAW: %dX", g_app_config.internal_scale);
        break;
    }
    case SET_VOL:   snprintf(out, n, "VOLUME: %d", g_app_config.volume); break;
    case SET_FREQ:  snprintf(out, n, "AUDIO RATE: %d HZ", g_app_config.audio_freq); break;
    case SET_SKIP:  snprintf(out, n, "SKIP LAUNCHER NEXT TIME: %s", g_app_config.skip_launcher ? "ON" : "OFF"); break;
    case SET_REW:   snprintf(out, n, "REWIND: %s", g_app_config.rewind_enabled ? "ON" : "OFF"); break;
    }
}

static void draw_set(void)
{
    draw_header("SETTINGS");
    for (int i = 0; i < SET_COUNT; i++) {
        char text[120];
        set_row_text(i, text, sizeof text);
        draw_row(64 + i * 24, i == s_set_sel, text);
    }
    draw_footer("LEFT/RIGHT ADJUST  A TOGGLE  B BACK");
}

/* ---- saves / cheats (s148 M7) ------------------------------------------ */

static void sav_path(int slot, int thumb, char *out, size_t cap)
{
    snprintf(out, cap, "%s/native_save_%d.bin%s", s_save_dir, slot + 1,
             thumb ? ".thumb" : "");
}

static void sav_refresh(void)
{
    for (int i = 0; i < SAV_SLOT_COUNT; i++) {
        SavSlot *sl = &s_slots[i];
        char path[700];
        sl->exists = sl->has_thumb = 0;
        sl->when[0] = 0;
        sav_path(i, 0, path, sizeof path);
        struct stat st;
        if (stat(path, &st) == 0) {
            sl->exists = 1;
            struct tm *tm = localtime(&st.st_mtime);
            if (tm) strftime(sl->when, sizeof sl->when, "%m-%d %H:%M", tm);
        }
        sav_path(i, 1, path, sizeof path);
        FILE *f = fopen(path, "rb");
        if (f) {
            char magic[8];
            if (fread(magic, 1, 8, f) == 8 && !memcmp(magic, "GTHUMB1", 8) &&
                fread(sl->thumb, sizeof(uint32_t), SAV_THUMB_W * SAV_THUMB_H, f)
                    == SAV_THUMB_W * SAV_THUMB_H)
                sl->has_thumb = 1;
            fclose(f);
        }
    }
}

static void draw_saves(void)
{
    draw_header("SAVES");
    for (int i = 0; i < SAV_SLOT_COUNT; i++) {
        char text[120];
        if (s_slots[i].exists)
            snprintf(text, sizeof text, "SLOT %d: USED %s", i + 1, s_slots[i].when);
        else
            snprintf(text, sizeof text, "SLOT %d: EMPTY", i + 1);
        if (i == s_sav_sel) gen_ovl_fill_rect(s_fb, LW, LH, 8, 61 + i * 24, 440, 22, C_SEL);
        ui_text(16, 64 + i * 24, text, i == s_sav_sel ? C_TXT : C_DIM, 2);
    }
    gen_ovl_stroke_rect(s_fb, LW, LH, 468, 62, SAV_THUMB_W + 4, SAV_THUMB_H + 4, C_DIM);
    if (s_slots[s_sav_sel].has_thumb) {
        for (int y = 0; y < SAV_THUMB_H; y++)
            memcpy(&s_fb[(64 + y) * LW + 470],
                   &s_slots[s_sav_sel].thumb[y * SAV_THUMB_W],
                   SAV_THUMB_W * sizeof(uint32_t));
    } else {
        gen_ovl_fill_rect(s_fb, LW, LH, 470, 64, SAV_THUMB_W, SAV_THUMB_H, C_BG);
        ui_text(478, 100, s_slots[s_sav_sel].exists ? "NO PREVIEW" : "EMPTY", C_DIM, 1);
    }
    ui_text(16, 288, "IN-GAME: SHIFT+F1-F9 SAVE  HOLD F1-F9 LOAD", C_DIM, 1);
    ui_text(16, 302, "PAD: LB SAVE  RB HOLD LOAD  BACK+RB BROWSER", C_DIM, 1);
    draw_footer("A LOAD+PLAY  X/DEL DELETE  B BACK");
}

/* s151 (F-006): CHT_AMMO = throw/flick ammo (A attack, FF023C) - relabelled
 * INFINITE THROWS; the real burp (C attack, charge meter FF023E) is CHT_BURPS.
 * ini keys stay lives/health/ammo/burps (ammo kept for settings continuity). */
enum { CHT_LIVES, CHT_HEALTH, CHT_AMMO, CHT_BURPS, CHT_COUNT };

static void draw_cheats(void)
{
    draw_header("CHEATS");
    const int on[CHT_COUNT] = { g_app_config.cheat_lives, g_app_config.cheat_health,
                                g_app_config.cheat_ammo, g_app_config.cheat_burps };
    static const char *name[CHT_COUNT] = { "INFINITE LIVES", "INFINITE HEALTH",
                                           "INFINITE THROWS", "INFINITE BURPS" };
    for (int i = 0; i < CHT_COUNT; i++) {
        char text[120];
        snprintf(text, sizeof text, "%s: %s", name[i], on[i] ? "ON" : "OFF");
        draw_row(64 + i * 24, i == s_cht_sel, text);
    }
    ui_text(16, 168, "OPT-IN MODS - ALL OFF KEEPS THE GUEST UNTOUCHED", C_DIM, 1);
    ui_text(16, 182, "PINS APPLY EACH FRAME WHILE PLAYING", C_DIM, 1);
    draw_footer("LEFT/RIGHT/A TOGGLE  B BACK");
}

/* s152 M7c: level select over the game's own password resume points. Each row
 * is a password-table mode word (ROM 005EC4, 10-byte entries: 4 icon words +
 * mode word); picking one hands off GENESIS_LEVEL_SELECT and the engine
 * replicates the guest password-match success state (015EC4-015F24) during
 * boot, loading that level through the normal commit chain. Rows are labelled
 * with world/level names (s158) in game progression order, plus the mode word.
 * US dumps only (EU password table untested). */
static const int s_level_modes[] = {
    0x1B, 0x1C, 0x1D, 0x1E, 0x07, 0x10, 0x11, 0x12, 0x13, 0x06,
    0x0B, 0x0C, 0x0D, 0x0E, 0x09, 0x15, 0x18, 0x16, 0x19, 0x08,
    0x20, 0x21, 0x22, 0x23, 0x0A,
};
/* s158: human-readable world/level labels, in game progression order (the
 * password table already is). World names from the ROM intro-card text table
 * (~007495+): BOOGERVILLE / FLATULENT SWAMPS / MUCOUS MOUNTAINS / NASAL CAVERNS
 * / THE PITS / PUS PALACE / SEWER CITY; the password resume points cover the
 * first six worlds (group sizes 5/5/3/3/4/5 match the card table). Spot-checked
 * against loaded captures (mode 10 = swamps, mode 0A = Pus Palace throne). */
static const char *const s_level_labels[] = {
    "BOOGERVILLE 1", "BOOGERVILLE 2", "BOOGERVILLE 3", "BOOGERVILLE 4",
    "BOOGERVILLE BONUS",
    "FLATULENT SWAMPS 1", "FLATULENT SWAMPS 2", "FLATULENT SWAMPS 3",
    "FLATULENT SWAMPS 4", "FLATULENT SWAMPS BONUS",
    "MUCOUS MOUNTAINS 1", "MUCOUS MOUNTAINS 2", "MUCOUS MOUNTAINS BONUS",
    "NASAL CAVERNS 1", "NASAL CAVERNS 2", "NASAL CAVERNS BONUS",
    "THE PITS 1", "THE PITS 2", "THE PITS 3", "THE PITS 4",
    "PUS PALACE 1", "PUS PALACE 2", "PUS PALACE 3", "PUS PALACE 4",
    "PUS PALACE THRONE",
};
#define LVL_COUNT ((int)(sizeof s_level_modes / sizeof s_level_modes[0]))
#define LVL_VISIBLE 11

static void draw_level(void)
{
    draw_header("LEVEL SELECT");
    for (int i = 0; i < LVL_VISIBLE; i++) {
        int idx = s_lvl_top + i;
        if (idx >= LVL_COUNT) break;
        char text[120];
        snprintf(text, sizeof text, "%-22s  MODE %02X",
                 s_level_labels[idx], s_level_modes[idx]);
        draw_row(64 + i * 24, idx == s_lvl_sel, text);
    }
    ui_text(16, 328, "GAME PASSWORD RESUME POINTS - BOOTS INTO THE LEVEL (US)", C_DIM, 1);
    draw_footer("UP/DOWN MOVE  A/START PLAY LEVEL  B BACK");
}

static void draw_rebind(void)
{
    gen_ovl_fill_rect(s_fb, LW, LH, 80, 140, 480, 80, C_SEL);
    gen_ovl_stroke_rect(s_fb, LW, LH, 80, 140, 480, 80, C_TXT);
    ui_text(96, 156, "PRESS KEY OR PAD BUTTON", C_TXT, 2);
    char line[120];
    snprintf(line, sizeof line, "FOR %s - ESC CANCELS", input_button_name((GenesisButton)s_rebind));
    ui_text(96, 184, line, C_YEL, 2);
}

static void draw(void)
{
    switch (s_screen) {
    case SCR_MENU: draw_menu(); break;
    case SCR_ROM:  draw_rom(); break;
    case SCR_CTL:  draw_ctl(); break;
    case SCR_SET:  draw_set(); break;
    case SCR_SAVES: draw_saves(); break;
    case SCR_CHEATS: draw_cheats(); break;
    case SCR_LEVEL: draw_level(); break;
    }
    if (s_rebind >= 0) draw_rebind();
}

/* ---- actions ---------------------------------------------------------- */

static void rebind_key(int sc)
{
    if (s_rebind < 0) return;
    if (sc == SDL_SCANCODE_ESCAPE) s_rebind = -1;
    else {
        g_input_map.p[s_ctl_player].key[s_rebind] = sc;
        s_rebind = -1;
    }
}

static void rebind_pad_button(int code)
{
    if (s_rebind < 0) return;
    g_input_map.p[s_ctl_player].pad[s_rebind].kind = GP_BIND_BUTTON;
    g_input_map.p[s_ctl_player].pad[s_rebind].code = code;
    g_input_map.p[s_ctl_player].pad[s_rebind].axis_dir = 0;
    s_rebind = -1;
}

/* s161 M7d d1: CO-OP master gate. COMPANION enables the P2 device (default
 * keyboard+gamepad if it was NONE); OFF forces it NONE. The CONTROLS P2
 * device row mirrors this so the two views never disagree. */
static void coop_toggle(void)
{
    if (g_app_config.coop_mode) {
        g_app_config.coop_mode = 0;
        g_input_map.p[1].device = INPUT_DEV_NONE;
        snprintf(s_msg, sizeof s_msg, "CO-OP OFF - P2 DISABLED");
    } else {
        g_app_config.coop_mode = 1;
        if (g_input_map.p[1].device == INPUT_DEV_NONE)
            g_input_map.p[1].device = INPUT_DEV_KEYBOARD | INPUT_DEV_GAMEPAD;
        snprintf(s_msg, sizeof s_msg, "CO-OP COMPANION - P2 ENABLED");
    }
}

/* Cycle a player's device on the CONTROLS page; for P2 keep coop_mode in sync
 * (a non-NONE P2 device means co-op is on, NONE means off). */
static void ctl_device_cycle(int d)
{
    PlayerInput *pi = &g_input_map.p[s_ctl_player];
    pi->device = (pi->device + d + 4) % 4;
    if (s_ctl_player == 1)
        g_app_config.coop_mode = pi->device != INPUT_DEV_NONE ? 1 : 0;
}

static int s_result = -1;

static void exit_launcher(int result, const char *settings_ini,
                          const char *rom_cfg_path, char *rom_out, size_t rom_cap)
{
    app_config_save(settings_ini);
    if (result == 0) {
        rom_cfg_write(rom_cfg_path, s_rom);
        snprintf(rom_out, rom_cap, "%s", s_rom);
        fprintf(stderr, "[launcher] play %s\n", s_rom);
    }
    s_result = result;
}

static void try_play(const char *settings_ini, const char *rom_cfg_path,
                     char *rom_out, size_t rom_cap)
{
    if (!s_rom[0]) {
        s_screen = SCR_ROM;
        snprintf(s_msg, sizeof s_msg, "SELECT A ROM FIRST");
        list_dir();
        return;
    }
    putenv("GENESIS_LEVEL_SELECT=");   /* normal PLAY boots to the title */
    exit_launcher(0, settings_ini, rom_cfg_path, rom_out, rom_cap);
}

static void set_adjust(int row, int d)
{
    switch (row) {
    case SET_SCALE:
        g_app_config.window_scale += d;
        if (g_app_config.window_scale < 1) g_app_config.window_scale = 1;
        if (g_app_config.window_scale > 6) g_app_config.window_scale = 6;
        break;
    case SET_FS:   g_app_config.fullscreen = !g_app_config.fullscreen; break;
    case SET_INT:  g_app_config.integer_scale = !g_app_config.integer_scale; break;
    case SET_FILT: g_app_config.linear_filter = !g_app_config.linear_filter; break;
    /* s141: the GameVideo adapter owns widescreen; the legacy VDP toggle
     * (g_app_config.widescreen) is inert when spec.video is present. */
    case SET_WS:
        g_app_config.custom_widescreen = !g_app_config.custom_widescreen;
        app_config_apply_video(g_game_spec.video);
        break;
    /* s144 stage 2e: host-only present rate; guest tick rate unchanged. */
    case SET_PR: {
        int i = app_config_presentation_index(g_app_config.presentation_rate);
        i = (i + d + 4) % 4;
        g_app_config.presentation_rate = app_config_presentation_rate(i);
        app_config_apply_video(g_game_spec.video);
        break;
    }
    case SET_HD: {
        static const int scales[] = { 1, 2, 4, 8 };
        int i = 0;
        while (i < 4 && scales[i] != g_app_config.internal_scale) i++;
        if (i >= 4) i = 0;
        i = (i + d + 4) % 4;
        g_app_config.internal_scale = scales[i];
        break;
    }
    case SET_VOL:
        g_app_config.volume += 5 * d;
        if (g_app_config.volume < 0) g_app_config.volume = 0;
        if (g_app_config.volume > 100) g_app_config.volume = 100;
        break;
    case SET_FREQ: {
        static const int rates[] = { 32000, 44100, 48000 };
        int i = 0;
        while (i < 2 && rates[i] != g_app_config.audio_freq) i++;
        i = (i + d + 3) % 3;
        g_app_config.audio_freq = rates[i];
        break;
    }
    case SET_SKIP: g_app_config.skip_launcher = !g_app_config.skip_launcher; break;
    case SET_REW:  g_app_config.rewind_enabled = !g_app_config.rewind_enabled; break;
    }
}

static void scroll_sel(int *sel, int *top, int count, int d, int visible)
{
    *sel += d;
    if (*sel < 0) *sel = 0;
    if (*sel >= count) *sel = count - 1;
    if (*sel < *top) *top = *sel;
    if (*sel >= *top + visible) *top = *sel - visible + 1;
}

static void sav_load_play(int slot, const char *settings_ini, const char *rom_cfg_path,
                          char *rom_out, size_t rom_cap)
{
    if (!s_rom[0]) {
        s_screen = SCR_ROM;
        snprintf(s_msg, sizeof s_msg, "SELECT A ROM FIRST");
        list_dir();
        return;
    }
    char path[700];
    sav_path(slot, 0, path, sizeof path);
    static char env[768];
    snprintf(env, sizeof env, "GENESIS_BOOT_STATE=%s", path);
    putenv(env);
    putenv("GENESIS_LEVEL_SELECT=");   /* a save boot is not a level select */
    exit_launcher(0, settings_ini, rom_cfg_path, rom_out, rom_cap);
}

/* s152 M7c: boot straight into the chosen password level (one-shot handoff,
 * mirrors sav_load_play). The engine consumes GENESIS_LEVEL_SELECT once. */
static void lvl_play(int idx, const char *settings_ini, const char *rom_cfg_path,
                     char *rom_out, size_t rom_cap)
{
    if (!s_rom[0]) {
        s_screen = SCR_ROM;
        snprintf(s_msg, sizeof s_msg, "SELECT A ROM FIRST");
        list_dir();
        return;
    }
    static char env[64];
    snprintf(env, sizeof env, "GENESIS_LEVEL_SELECT=%02X", s_level_modes[idx]);
    putenv(env);
    exit_launcher(0, settings_ini, rom_cfg_path, rom_out, rom_cap);
}

static void handle_nav(int nav, const char *settings_ini, const char *rom_cfg_path,
                       char *rom_out, size_t rom_cap)
{
    if (nav == NAV_NONE) return;
    s_msg[0] = 0;
    switch (s_screen) {
    case SCR_MENU:
        if (nav == NAV_UP) s_menu_sel = (s_menu_sel + 8) % 9;
        else if (nav == NAV_DOWN) s_menu_sel = (s_menu_sel + 1) % 9;
        else if (nav == NAV_B) exit_launcher(1, settings_ini, rom_cfg_path, rom_out, rom_cap);
        /* s161: CO-OP row (idx7) toggles with LEFT/RIGHT too, like a setting. */
        else if ((nav == NAV_LEFT || nav == NAV_RIGHT) && s_menu_sel == 7) coop_toggle();
        /* s154 (F-007): START activates the highlighted row like A, instead of
         * always playing. Players press START to confirm; with START=play a
         * highlighted LEVEL SELECT row booted straight to the title and the
         * level handoff never fired. Row 0 is PLAY, so START on boot still plays. */
        else if (nav == NAV_A || nav == NAV_START) {
            switch (s_menu_sel) {
            case 0: try_play(settings_ini, rom_cfg_path, rom_out, rom_cap); break;
            case 1: s_screen = SCR_ROM; list_dir(); break;
            case 2: s_screen = SCR_CTL; s_ctl_player = 0; s_ctl_sel = 0; s_ctl_top = 0; break;
            case 3: s_screen = SCR_SET; s_set_sel = 0; break;
            case 4: s_screen = SCR_SAVES; s_sav_sel = 0; s_del_arm = -1; sav_refresh(); break;
            case 5: s_screen = SCR_CHEATS; s_cht_sel = 0; break;
            case 6: s_screen = SCR_LEVEL; s_lvl_sel = 0; s_lvl_top = 0; break;
            case 7: coop_toggle(); break;
            case 8: exit_launcher(1, settings_ini, rom_cfg_path, rom_out, rom_cap); break;
            }
        }
        break;
    case SCR_LEVEL:
        if (nav == NAV_UP) scroll_sel(&s_lvl_sel, &s_lvl_top, LVL_COUNT, -1, LVL_VISIBLE);
        else if (nav == NAV_DOWN) scroll_sel(&s_lvl_sel, &s_lvl_top, LVL_COUNT, 1, LVL_VISIBLE);
        else if (nav == NAV_B) s_screen = SCR_MENU;
        /* s154 (F-007): START confirms too — players press START to play (the
         * menu and the game title both use START), so ignoring it here left the
         * handoff unfired and the game booted to the title as usual. */
        else if (nav == NAV_A || nav == NAV_START) lvl_play(s_lvl_sel, settings_ini, rom_cfg_path, rom_out, rom_cap);
        break;
    case SCR_SAVES:
        if (nav == NAV_UP) { s_sav_sel = (s_sav_sel + SAV_SLOT_COUNT - 1) % SAV_SLOT_COUNT; s_del_arm = -1; }
        else if (nav == NAV_DOWN) { s_sav_sel = (s_sav_sel + 1) % SAV_SLOT_COUNT; s_del_arm = -1; }
        else if (nav == NAV_B) s_screen = SCR_MENU;
        else if (nav == NAV_A) {
            if (s_slots[s_sav_sel].exists)
                sav_load_play(s_sav_sel, settings_ini, rom_cfg_path, rom_out, rom_cap);
            else snprintf(s_msg, sizeof s_msg, "SLOT %d IS EMPTY", s_sav_sel + 1);
        }
        else if (nav == NAV_X && s_slots[s_sav_sel].exists) {
            if (s_del_arm == s_sav_sel) {
                char p[700];
                sav_path(s_sav_sel, 0, p, sizeof p); remove(p);
                sav_path(s_sav_sel, 1, p, sizeof p); remove(p);
                snprintf(s_msg, sizeof s_msg, "SLOT %d DELETED", s_sav_sel + 1);
                s_del_arm = -1;
                sav_refresh();
            } else {
                s_del_arm = s_sav_sel;
                snprintf(s_msg, sizeof s_msg, "PRESS X AGAIN TO DELETE SLOT %d", s_sav_sel + 1);
            }
        }
        break;
    case SCR_CHEATS:
        if (nav == NAV_UP) s_cht_sel = (s_cht_sel + CHT_COUNT - 1) % CHT_COUNT;
        else if (nav == NAV_DOWN) s_cht_sel = (s_cht_sel + 1) % CHT_COUNT;
        else if (nav == NAV_B) s_screen = SCR_MENU;
        else if (nav == NAV_LEFT || nav == NAV_RIGHT || nav == NAV_A) {
            int *v = s_cht_sel == CHT_LIVES ? &g_app_config.cheat_lives :
                     s_cht_sel == CHT_HEALTH ? &g_app_config.cheat_health :
                     s_cht_sel == CHT_AMMO ? &g_app_config.cheat_ammo :
                     &g_app_config.cheat_burps;
            *v = !*v;
        }
        break;
    case SCR_ROM:
        if (nav == NAV_UP) scroll_sel(&s_ent_sel, &s_ent_top, s_ent_n, -1, 12);
        else if (nav == NAV_DOWN) scroll_sel(&s_ent_sel, &s_ent_top, s_ent_n, 1, 12);
        else if (nav == NAV_B) s_screen = SCR_MENU;
        else if (nav == NAV_A && s_ent_n) {
            RomEntry *e = &s_ent[s_ent_sel];
            char full[700];
            if (!strcmp(e->name, "..")) {
                path_parent(s_dir, sizeof s_dir, s_dir);
                if (!s_dir[0]) snprintf(s_dir, sizeof s_dir, ".");
                list_dir();
            } else if (e->is_dir) {
                path_join(s_dir, sizeof s_dir, s_dir, e->name);
                list_dir();
            } else {
                path_join(full, sizeof full, s_dir, e->name);
                char err[160];
                if (validate_rom(full, s_rom_info, sizeof s_rom_info, err, sizeof err)) {
                    snprintf(s_rom, sizeof s_rom, "%s", full);
                    snprintf(s_msg, sizeof s_msg, "ROM SELECTED - PRESS PLAY");
                    s_screen = SCR_MENU;
                    s_menu_sel = 0;
                } else
                    snprintf(s_msg, sizeof s_msg, "%s", err);
            }
        }
        break;
    case SCR_CTL:
        if (nav == NAV_UP) scroll_sel(&s_ctl_sel, &s_ctl_top, ctl_row_count(), -1, 12);
        else if (nav == NAV_DOWN) scroll_sel(&s_ctl_sel, &s_ctl_top, ctl_row_count(), 1, 12);
        else if (nav == NAV_B) s_screen = SCR_MENU;
        else if (nav == NAV_LEFT || nav == NAV_RIGHT) {
            int d = nav == NAV_RIGHT ? 1 : -1;
            if (s_ctl_sel == 0) {
                s_ctl_player = (s_ctl_player + d + 2) % 2;
                s_ctl_sel = 0; s_ctl_top = 0;
            }
            else if (s_ctl_sel == 1) ctl_device_cycle(d);
            else if (s_ctl_sel == 2) g_input_map.p[s_ctl_player].pad_type = !g_input_map.p[s_ctl_player].pad_type;
        } else if (nav == NAV_A) {
            if (s_ctl_sel == 0) {
                s_ctl_player = 1 - s_ctl_player;
                s_ctl_sel = 0; s_ctl_top = 0;
            }
            else if (s_ctl_sel == 1) ctl_device_cycle(1);
            else if (s_ctl_sel == 2) g_input_map.p[s_ctl_player].pad_type = !g_input_map.p[s_ctl_player].pad_type;
            else if (s_ctl_sel == ctl_row_count() - 1) {
                /* Reset only the shown player; keep the other's bindings (and
                 * the CO-OP gate when resetting P1). P2 defaults to NONE => OFF. */
                InputMap saved = g_input_map;
                input_map_init_defaults();
                for (int p = 0; p < INPUT_MAX_PLAYERS; p++)
                    if (p != s_ctl_player) g_input_map.p[p] = saved.p[p];
                if (s_ctl_player == 1)
                    g_app_config.coop_mode = g_input_map.p[1].device != INPUT_DEV_NONE ? 1 : 0;
                snprintf(s_msg, sizeof s_msg, "P%d DEFAULTS RESTORED", s_ctl_player + 1);
            } else
                s_rebind = s_ctl_sel - 3;
        }
        break;
    case SCR_SET:
        if (nav == NAV_UP) s_set_sel = (s_set_sel + SET_COUNT - 1) % SET_COUNT;
        else if (nav == NAV_DOWN) s_set_sel = (s_set_sel + 1) % SET_COUNT;
        else if (nav == NAV_B) s_screen = SCR_MENU;
        else if (nav == NAV_LEFT) set_adjust(s_set_sel, -1);
        else if (nav == NAV_RIGHT || nav == NAV_A) set_adjust(s_set_sel, 1);
        break;
    }
}

/* ---- entry point ------------------------------------------------------ */

int boogerman_launcher_run(const char *initial_rom, char *rom_out, size_t rom_cap,
                           const char *settings_ini, const char *rom_cfg_path)
{
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_EVENTS | SDL_INIT_GAMECONTROLLER) != 0) {
        fprintf(stderr, "[launcher] SDL_Init: %s\n", SDL_GetError());
        return 2;
    }

    s_screen = SCR_MENU;
    s_menu_sel = 0;
    s_ctl_player = 0;
    s_rom[0] = 0;
    s_rom_info[0] = 0;
    s_msg[0] = 0;
    s_rebind = -1;
    s_result = -1;
    s_sav_sel = 0;
    s_cht_sel = 0;
    s_del_arm = -1;
    s_lvl_sel = 0;
    s_lvl_top = 0;
    /* local_states stores slots beside settings.ini (exe dir / GENESIS_USER_DIR). */
    path_parent(s_save_dir, sizeof s_save_dir, settings_ini);
    norm_dir(s_save_dir);
    if (!s_save_dir[0]) snprintf(s_save_dir, sizeof s_save_dir, ".");

    const char *test_rom = getenv("GENESIS_LAUNCHER_TEST_ROM");
    if (test_rom && *test_rom) {
        char err[160];
        if (validate_rom(test_rom, s_rom_info, sizeof s_rom_info, err, sizeof err))
            snprintf(s_rom, sizeof s_rom, "%s", test_rom);
    } else if (initial_rom && initial_rom[0]) {
        char err[160];
        if (validate_rom(initial_rom, s_rom_info, sizeof s_rom_info, err, sizeof err))
            snprintf(s_rom, sizeof s_rom, "%s", initial_rom);
    }

    const char *start_dir = getenv("GENESIS_LAUNCHER_START_DIR");
    if (start_dir && *start_dir)
        snprintf(s_dir, sizeof s_dir, "%s", start_dir);
    else if (initial_rom && initial_rom[0]) path_parent(s_dir, sizeof s_dir, initial_rom);
    else {
        char *base = SDL_GetBasePath();
        snprintf(s_dir, sizeof s_dir, "%s", base ? base : ".");
        if (base) SDL_free(base);
    }
    norm_dir(s_dir);
    if (!s_dir[0]) snprintf(s_dir, sizeof s_dir, ".");

    const char *ev = getenv("GENESIS_LAUNCHER_EVENTS");
    if (ev && *ev) {
        char buf[1024];
        snprintf(buf, sizeof buf, "%s", ev);
        memset(s_syn_key, -1, sizeof s_syn_key);
        memset(s_syn_pad, -1, sizeof s_syn_pad);
        for (char *tok = strtok(buf, ","); tok && s_syn_n < 256; tok = strtok(NULL, ",")) {
            int n = NAV_NONE;
            if (!strcmp(tok, "up")) n = NAV_UP;
            else if (!strcmp(tok, "down")) n = NAV_DOWN;
            else if (!strcmp(tok, "left")) n = NAV_LEFT;
            else if (!strcmp(tok, "right")) n = NAV_RIGHT;
            else if (!strcmp(tok, "a")) n = NAV_A;
            else if (!strcmp(tok, "b")) n = NAV_B;
            else if (!strcmp(tok, "start")) n = NAV_START;
            else if (!strcmp(tok, "x")) n = NAV_X;
            else if (!strncmp(tok, "key:", 4)) s_syn_key[s_syn_n] = atoi(tok + 4);
            else if (!strncmp(tok, "padbtn:", 7)) s_syn_pad[s_syn_n] = atoi(tok + 7);
            if (n != NAV_NONE || s_syn_key[s_syn_n] >= 0 || s_syn_pad[s_syn_n] >= 0)
                s_syn[s_syn_n++] = n;
        }
    }
    s_shot = getenv("GENESIS_LAUNCHER_SHOT");

    SDL_Window *win = SDL_CreateWindow("Boogerman Launcher",
                                       SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
                                       1280, 720, SDL_WINDOW_SHOWN);
    SDL_Renderer *ren = win ? SDL_CreateRenderer(win, -1, SDL_RENDERER_SOFTWARE) : NULL;
    SDL_Texture *tex = ren ? SDL_CreateTexture(ren, SDL_PIXELFORMAT_ARGB8888,
                                               SDL_TEXTUREACCESS_STREAMING, LW, LH) : NULL;
    if (!tex) {
        fprintf(stderr, "[launcher] no renderer: %s\n", SDL_GetError());
        if (ren) SDL_DestroyRenderer(ren);
        if (win) SDL_DestroyWindow(win);
        SDL_Quit();
        return 2;
    }

    for (int i = 0; i < SDL_NumJoysticks(); i++)
        if (SDL_IsGameController(i)) { s_pad = SDL_GameControllerOpen(i); break; }
    if (s_pad) s_pad_jid = SDL_JoystickInstanceID(SDL_GameControllerGetJoystick(s_pad));

    int ax_x = 0, ax_y = 0;
    while (s_result < 0) {
        int nav = NAV_NONE;
        if (s_syn_i < s_syn_n) {
            nav = s_syn[s_syn_i];
            if (s_syn_key[s_syn_i] >= 0) { rebind_key(s_syn_key[s_syn_i]); nav = NAV_NONE; }
            if (s_syn_pad[s_syn_i] >= 0) { rebind_pad_button(s_syn_pad[s_syn_i]); nav = NAV_NONE; }
            s_syn_i++;
        }

        SDL_Event e;
        while (SDL_PollEvent(&e)) {
            if (e.type == SDL_QUIT) { exit_launcher(1, settings_ini, rom_cfg_path, rom_out, rom_cap); break; }
            if (e.type == SDL_CONTROLLERDEVICEADDED) {
                if (!s_pad && SDL_IsGameController(e.cdevice.which)) {
                    s_pad = SDL_GameControllerOpen(e.cdevice.which);
                    if (s_pad) s_pad_jid = SDL_JoystickInstanceID(SDL_GameControllerGetJoystick(s_pad));
                }
                continue;
            }
            if (e.type == SDL_CONTROLLERDEVICEREMOVED) {
                if (s_pad && e.cdevice.which == s_pad_jid) {
                    SDL_GameControllerClose(s_pad);
                    s_pad = NULL;
                    s_pad_jid = -1;
                }
                continue;
            }
            if (s_rebind >= 0) {
                if (e.type == SDL_KEYDOWN) {
                    rebind_key((int)e.key.keysym.scancode);
                } else if (e.type == SDL_CONTROLLERBUTTONDOWN) {
                    rebind_pad_button(e.cbutton.button);
                } else if (e.type == SDL_CONTROLLERAXISMOTION &&
                           abs(e.caxis.value) > 20000) {
                    g_input_map.p[s_ctl_player].pad[s_rebind].kind = GP_BIND_AXIS;
                    g_input_map.p[s_ctl_player].pad[s_rebind].code = e.caxis.axis;
                    g_input_map.p[s_ctl_player].pad[s_rebind].axis_dir = e.caxis.value < 0 ? -1 : 1;
                    s_rebind = -1;
                }
                continue;
            }
            if (e.type == SDL_KEYDOWN) {
                switch (e.key.keysym.sym) {
                case SDLK_UP: nav = NAV_UP; break;
                case SDLK_DOWN: nav = NAV_DOWN; break;
                case SDLK_LEFT: nav = NAV_LEFT; break;
                case SDLK_RIGHT: nav = NAV_RIGHT; break;
                case SDLK_RETURN: case SDLK_SPACE: nav = NAV_A; break;
                case SDLK_ESCAPE: case SDLK_BACKSPACE: nav = NAV_B; break;
                case SDLK_p: nav = NAV_START; break;
                case SDLK_x: case SDLK_DELETE: nav = NAV_X; break;
                }
            } else if (e.type == SDL_CONTROLLERBUTTONDOWN) {
                switch (e.cbutton.button) {
                case SDL_CONTROLLER_BUTTON_DPAD_UP: nav = NAV_UP; break;
                case SDL_CONTROLLER_BUTTON_DPAD_DOWN: nav = NAV_DOWN; break;
                case SDL_CONTROLLER_BUTTON_DPAD_LEFT: nav = NAV_LEFT; break;
                case SDL_CONTROLLER_BUTTON_DPAD_RIGHT: nav = NAV_RIGHT; break;
                case SDL_CONTROLLER_BUTTON_A: nav = NAV_A; break;
                case SDL_CONTROLLER_BUTTON_B: nav = NAV_B; break;
                case SDL_CONTROLLER_BUTTON_START: nav = NAV_START; break;
                case SDL_CONTROLLER_BUTTON_X: nav = NAV_X; break;
                }
            } else if (e.type == SDL_CONTROLLERAXISMOTION) {
                int v = e.caxis.value;
                int out = v > 24000 ? 1 : v < -24000 ? -1 : 0;
                if (e.caxis.axis == SDL_CONTROLLER_AXIS_LEFTX) {
                    if (out && out != ax_x) nav = out > 0 ? NAV_RIGHT : NAV_LEFT;
                    ax_x = out;
                } else if (e.caxis.axis == SDL_CONTROLLER_AXIS_LEFTY) {
                    if (out && out != ax_y) nav = out > 0 ? NAV_DOWN : NAV_UP;
                    ax_y = out;
                }
            }
        }
        handle_nav(nav, settings_ini, rom_cfg_path, rom_out, rom_cap);
        if (s_result >= 0) break;

        draw();
        SDL_UpdateTexture(tex, NULL, s_fb, LW * 4);
        SDL_RenderClear(ren);
        SDL_RenderCopy(ren, tex, NULL, NULL);
        SDL_RenderPresent(ren);
        if (s_shot && *s_shot && s_shot_n < 400) {
            char p[700];
            snprintf(p, sizeof p, "%s-%04d.png", s_shot, s_shot_n++);
            png_write_argb(p, s_fb, LW, LH, LW);
        }
        SDL_Delay(16);
    }

    if (s_pad) SDL_GameControllerClose(s_pad);
    SDL_DestroyTexture(tex);
    SDL_DestroyRenderer(ren);
    SDL_DestroyWindow(win);
    SDL_Quit();
    return s_result;
}
