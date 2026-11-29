# s138 Win verification part B: hybrid regressions (bat env) + launcher UI
# widescreen toggle with corrected cursor sequence (ROM select resets menu
# cursor to 0). ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$HU = "$root\native\build\Release\BoogermanRecomp_us.exe"
$HE = "$root\native\build\Release\BoogermanRecomp_eu.exe"
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$V = "$root\Boogerman (E) [!].gen"
$cap = "$root\native\captures-us"
# bat env (hybrid profiles have no GENESIS_ENGINE_ONLY no-env defaults)
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'

echo '== hybrid US f100 regression (bat env: lockstep=boot) =='
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_CYCLE_STATS = '1'
& $HU $U --capture-out "$cap\s138h0" --capture-to 99 --capture-every 99 > "$cap\s138h0.log" 2>&1
Select-String -Path "$cap\s138h0.log" -Pattern 'CYC-STATS' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== hybrid EU f2024 regression (bat env: lockstep=1) =='
$env:GENESIS_LOCKSTEP = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $HE $V --capture-out "$cap\s138h1" --capture-to 2024 --capture-every 2024 > "$cap\s138h1.log" 2>&1
Select-String -Path "$cap\s138h1.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_Z80_NO_BUS_HALT; Remove-Item Env:GENESIS_WATCHDOG_INSN
Remove-Item Env:GENESIS_WATCHDOG_BUS; Remove-Item Env:GENESIS_LOCKSTEP; Remove-Item Env:GENESIS_Z80_FULL_SYNC

echo '== launcher UI: widescreen toggle persistence (fixed sequence) =='
Remove-Item "$root\native\build\Release\settings.ini" -ErrorAction SilentlyContinue
$env:GENESIS_LAUNCHER_START_DIR = $root
$env:GENESIS_LAUNCHER_SHOT = "$cap\s138ui2"
$env:GENESIS_LAUNCHER_EVENTS = 'down,a,down,down,down,down,a,down,down,down,a,right,right,down,a,down,down,down,a,down,down,left,left,down,a,b,down,a'
& $E > "$cap\s138ui2.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_START_DIR; Remove-Item Env:GENESIS_LAUNCHER_SHOT; Remove-Item Env:GENESIS_LAUNCHER_EVENTS
Select-String -Path "$root\native\build\Release\settings.ini" -Pattern 'window_scale|fullscreen|widescreen|frequency|skip_launcher' | ForEach-Object { $_.Line }
echo '== part B done =='