@echo off
rem BoogermanRecomp (EU/PAL) launcher - passes your owned EU dump.
rem Boot accommodations (M2): let the polling-driven Z80 run during brief bus
rem arbitration, and give the long boot sound-init V-int handler watchdog
rem headroom. Without these the boot stalls before the title screen.
set GENESIS_Z80_NO_BUS_HALT=1
set GENESIS_WATCHDOG_INSN=400000000
set GENESIS_WATCHDOG_BUS=100000000
rem Lockstep 68K/Z80 interleave + concurrent sync let the boot reach the
rem interactive title guest-driven (M2/M3).
rem s123: BOOT_ASSIST retired — the scheduler resolves the sound startup
rem handshake natively; no stimuli needed (set GENESIS_BOOT_ASSIST=1 to bisect).
set GENESIS_LOCKSTEP=1
set GENESIS_Z80_FULL_SYNC=1
start "" "%~dp0build\Release\BoogermanRecomp_eu.exe" "%~dp0..\Boogerman (E) [!].gen"
