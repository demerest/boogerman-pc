/* boogerman_launcher.h — public-safe GUI launcher for the engine-only build.
 * Clean-room SDL2 UI over the runner's own app_config/input_map persistence;
 * no upstream recomp-ui dependency. */
#ifndef BOOGERMAN_LAUNCHER_H
#define BOOGERMAN_LAUNCHER_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Runs the launcher window. Returns 0 = PLAY (rom_out filled with the picked
 * path), 1 = user closed, 2 = SDL unavailable (caller falls back to picker).
 * Edits g_app_config / g_input_map live and persists them via app_config_save
 * on every exit; rom_cfg_write only on PLAY. */
int boogerman_launcher_run(const char *initial_rom, char *rom_out, size_t rom_cap,
                           const char *settings_ini, const char *rom_cfg_path);

#ifdef __cplusplus
}
#endif

#endif /* BOOGERMAN_LAUNCHER_H */
