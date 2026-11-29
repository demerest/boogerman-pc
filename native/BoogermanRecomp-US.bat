@echo off
rem BoogermanRecomp (US/NTSC) launcher - passes your owned US dump.
rem Boot accommodations (M2): let the polling-driven Z80 run during brief bus
rem arbitration, and give the long boot sound-init V-int handler watchdog
rem headroom. Without these the boot stalls before the title screen.
set GENESIS_Z80_NO_BUS_HALT=1
set GENESIS_WATCHDOG_INSN=400000000
set GENESIS_WATCHDOG_BUS=100000000
rem Lockstep 68K/Z80 interleave + concurrent sync let the boot reach the
rem interactive title guest-driven (M2/M3).
rem s110: boot-only lockstep (boot f20 = oracle; post-boot single chunk).
rem s123: BOOT_ASSIST retired — the scheduler resolves the sound startup
rem handshake natively; no stimuli needed (set GENESIS_BOOT_ASSIST=1 to bisect).
set GENESIS_LOCKSTEP=boot
set GENESIS_Z80_FULL_SYNC=1
rem s94: keep a stderr log so boot/script problems are diagnosable after the
rem detached window closes (build\play-err.log).
set GENESIS_STDERR_LOG=%~dp0build\play-err.log
rem s95: record your inputs as frame-stamped pad masks (build\play-input.log).
rem The log is itself a replayable .input script. For bug reports (HUD gone,
rem stuck audio) send play-input.log + play-err.log, or use BoogermanTrace-US.bat
rem which adds RAM-write taps on top.
set GENESIS_INPUT_RECORD=%~dp0build\play-input.log
start "" "%~dp0build\Release\BoogermanRecomp_us.exe" "%~dp0..\Boogerman (U) [!].gen"
