cmake_minimum_required(VERSION 3.19)
project(BoogermanRecomp VERSION 0.0.1 LANGUAGES C CXX)
set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(GENESIS_GAME_VERSION "${PROJECT_VERSION}")

set(RECOMP_ROOT "${CMAKE_SOURCE_DIR}/segagenesisrecomp" CACHE PATH "Genesis framework checkout")
set(RUNNER_ROOT "${RECOMP_ROOT}/runner")
set(SDL2_ROOT "${RECOMP_ROOT}/runner/external/SDL2/SDL2-2.28.5" CACHE PATH "SDL2 devel (VC) tree")

if(WIN32)
    find_package(SDL2 REQUIRED CONFIG NO_DEFAULT_PATH PATHS "${SDL2_ROOT}/cmake")
    set(BOOGERMAN_SDL_TARGET SDL2::SDL2)
    if(TARGET SDL2::SDL2-static)
        set(BOOGERMAN_SDL_TARGET SDL2::SDL2-static)
    endif()
else()
    # Linux/Steam Deck: system SDL2 (libsdl2-dev) via pkg-config. Plain
    # find_package(SDL2) has no FindSDL2 module and falls back to CONFIG mode,
    # which picks up the vendored Windows sdl2-config.cmake (MSVC .lib).
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(SDL2 REQUIRED IMPORTED_TARGET sdl2)
    set(BOOGERMAN_SDL_TARGET PkgConfig::SDL2)
endif()

include("${RECOMP_ROOT}/cmake/GenesisRecompGenerated.cmake")
genesisrecomp_runner_sources(RUNNER TRACE ON REVERSE_DEBUG ON)
# s111: game_insn_cost lookup for the shipping interp exact-cost knob
# (GENESIS_INTERP_EXACT_COSTS); the per-game table TU comes with GEN_<prof>.
list(APPEND RUNNER "${RUNNER_ROOT}/game_cycles.c")
# s117: the clean-room nominal timing model the recompiler stamps with, for
# interp PCs absent from the stamped table (attract/boot service, RAM helpers).
list(APPEND RUNNER "${RECOMP_ROOT}/external/m68k-recomp-core/common/m68k_timing.c")

# Two owned-dump profiles: EU (PAL) and US (NTSC). ROMs stay outside the
# checkout; paths are relative to each profile's game dir. s137: profiles are
# opt-in — a fresh public clone has no dumps, so default OFF there and the
# public-safe BoogermanEngine target below still configures and builds.
if(EXISTS "${CMAKE_SOURCE_DIR}/../Boogerman (U) [!].gen" AND
   EXISTS "${CMAKE_SOURCE_DIR}/../Boogerman (E) [!].gen")
    set(_profiles_default ON)
else()
    set(_profiles_default OFF)
endif()
option(BOOGERMAN_BUILD_PROFILES
    "Build the ROM-derived recomp profiles (requires owned dumps at repo root)"
    ${_profiles_default})
if(BOOGERMAN_BUILD_PROFILES)
foreach(PROF eu us)
    if(PROF STREQUAL "eu")
        set(_rom "../../../Boogerman (E) [!].gen")
    else()
        set(_rom "../../../Boogerman (U) [!].gen")
    endif()
    set(_game "${CMAKE_SOURCE_DIR}/profiles/${PROF}")
    genesisrecomp_add_generated_sources(GEN_${PROF} boogerman_${PROF}
        "${_game}" "${_rom}" REVERSE_DEBUG ON)
    add_executable(BoogermanRecomp_${PROF} ${RUNNER} ${GEN_${PROF}}
        "${GEN_${PROF}_CYCLES}" "${_game}/spec.c" engine/boogerman_video.c)
    add_dependencies(BoogermanRecomp_${PROF} ${GEN_${PROF}_TARGET})
    target_include_directories(BoogermanRecomp_${PROF} PRIVATE
        "${RECOMP_ROOT}/external/m68k-recomp-core/common"
        "${GEN_${PROF}_DIR}" "${RUNNER_ROOT}" "${RUNNER_ROOT}/include"
        "${RUNNER_ROOT}/video" "${RUNNER_ROOT}/external/ymfm/src"
        "${RUNNER_ROOT}/external/superzazu" "${RUNNER_ROOT}/external/clowncommon"
        "${RECOMP_ROOT}/recompiler/src" "${_game}" "${CMAKE_SOURCE_DIR}/engine")
    target_compile_definitions(BoogermanRecomp_${PROF} PRIVATE
        INCLUDE_GENERATED_CODE=1 ENABLE_RECOMPILED_CODE=1 DEFAULT_DEBUG_PORT=4400
        GEN_ENABLE_TRACE=1 SONIC_REVERSE_DEBUG=1 GEN_DEV_TRACE=1)
    genesisrecomp_runner_target(BoogermanRecomp_${PROF})
    target_link_libraries(BoogermanRecomp_${PROF} PRIVATE ${BOOGERMAN_SDL_TARGET})
    if(TARGET SDL2::SDL2main)
        target_link_libraries(BoogermanRecomp_${PROF} PRIVATE SDL2::SDL2main)
    endif()
    if(WIN32)
        target_link_libraries(BoogermanRecomp_${PROF} PRIVATE ws2_32 comdlg32)
        if(TARGET SDL2::SDL2)
            add_custom_command(TARGET BoogermanRecomp_${PROF} POST_BUILD
                COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                        "${SDL2_ROOT}/lib/x64/SDL2.dll"
                        "$<TARGET_FILE_DIR:BoogermanRecomp_${PROF}>"
                COMMENT "Copying SDL2.dll next to BoogermanRecomp_${PROF}")
        endif()
    endif()
endforeach()
endif()

# s135 (ROADMAP Next item 2): public-safe engine-only build. No generated C
# and no ROM at configure/build time — the clean-room interpreter runs the
# user's own dump at runtime (region detected from the cart header).
add_executable(BoogermanEngine ${RUNNER} engine/boogerman_engine_adapter.c
    engine/boogerman_launcher.c engine/boogerman_video.c engine/boogerman_coop.c
    engine/boogerman_coop2.c)
target_include_directories(BoogermanEngine PRIVATE
    "${RECOMP_ROOT}/external/m68k-recomp-core/common"
    "${RUNNER_ROOT}" "${RUNNER_ROOT}/include"
    "${RUNNER_ROOT}/video" "${RUNNER_ROOT}/external/ymfm/src"
    "${RUNNER_ROOT}/external/superzazu" "${RUNNER_ROOT}/external/clowncommon"
    "${RECOMP_ROOT}/recompiler/src" "${CMAKE_SOURCE_DIR}/engine")
target_compile_definitions(BoogermanEngine PRIVATE
    GENESIS_ENGINE_ONLY=1 GENESIS_BOOGERMAN_LAUNCHER=1 DEFAULT_DEBUG_PORT=4402
    GEN_ENABLE_TRACE=1 SONIC_REVERSE_DEBUG=1 GEN_DEV_TRACE=1)
genesisrecomp_runner_target(BoogermanEngine)
target_link_libraries(BoogermanEngine PRIVATE ${BOOGERMAN_SDL_TARGET})
if(TARGET SDL2::SDL2main)
    target_link_libraries(BoogermanEngine PRIVATE SDL2::SDL2main)
endif()
if(WIN32)
    target_link_libraries(BoogermanEngine PRIVATE ws2_32 comdlg32)
    if(TARGET SDL2::SDL2)
        add_custom_command(TARGET BoogermanEngine POST_BUILD
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different
                    "${SDL2_ROOT}/lib/x64/SDL2.dll"
                    "$<TARGET_FILE_DIR:BoogermanEngine>"
            COMMENT "Copying SDL2.dll next to BoogermanEngine")
    endif()
endif()
