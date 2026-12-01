/* Boogerman host-side presentation adapter (s141, M6 stage 2c).
 * Declared here so the engine spec and both hybrid profile specs can link
 * the same GameVideo without ROM-derived data. */
#ifndef BOOGERMAN_VIDEO_H
#define BOOGERMAN_VIDEO_H
#include "game_video.h"
extern const GameVideo boogerman_video;
/* s148 M7b: opt-in cheat pins, applied once per guest frame at frame prep
 * (renderer_enabled seam); defined in boogerman_engine_adapter.c. */
void boogerman_cheats_frame(void);
#endif