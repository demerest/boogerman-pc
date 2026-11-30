# s141 Win verification part B: full US routes + margin visuals + launcher
# persistence with the host-side BG margin adapter.
#  - engine OFF f13000 framebuffer hash vs the s138 pre-site baseline
#    (s138r0/frame_000001.png) -> margin-0 no-op proof with adapter linked
#  - engine ON  -> 8 markers EXACT + DONE 13001; captures every 1300 so
#    frame_000005 = f6500 (left edge), frame_000008 = f10400 (mid-level),
#    frame_000010 = f13000 (right edge): margins must show coherent BG
#  - hybrid US ON (bat env) -> 8 markers EXACT + DONE 13001
#  - launcher UI toggle persists [mods.widescreen] enabled=1; a settings-only
#    run (no env) arms the adapter (BOOGERMAN-VIDEO ON receipt)
# ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$HU = "$root\native\build\Release\BoogermanRecomp_us.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$inp = "$root\native\tools\replay-best.input"
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
Remove-Item "$root\native\build\Release\settings.ini" -ErrorAction SilentlyContinue

echo '== engine route OFF =='
& $E $U --input-script $inp --capture-out "$cap\s141r0" --capture-to 13000 --capture-every 13000 > "$cap\s141r0.log" 2>&1
Select-String -Path "$cap\s141r0.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s141r0.log" -Pattern 'DONE' | ForEach-Object { $_.Line }
echo '== byte-identity s141 OFF vs s138 baseline, f13000 =='
$h0 = (Get-FileHash "$cap\s141r0\frame_000001.png").Hash
$hB = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
"s141=$h0"
"s138=$hB"
if ($h0 -eq $hB) { 'BYTE-IDENTICAL' } else { 'DIFFER' }

echo '== engine route ON (widescreen adapter + cull + camera sites) =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --input-script $inp --capture-out "$cap\s141r1" --capture-to 13000 --capture-every 1300 > "$cap\s141r1.log" 2>&1
Select-String -Path "$cap\s141r1.log" -Pattern 'BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s141r1.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s141r1.log" -Pattern 'DONE' | ForEach-Object { $_.Line }

echo '== engine ON spawn visual f6500 (left edge; 6200 is still fade-in) =='
& $E $U --input-script $inp --capture-out "$cap\s141v1" --capture-to 6500 --capture-every 6500 > "$cap\s141v1.log" 2>&1
Select-String -Path "$cap\s141v1.log" -Pattern 'DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN

echo '== hybrid US route ON (bat env) =='
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_WIDESCREEN = '1'
& $HU $U --input-script $inp --capture-out "$cap\s141r2" --capture-to 13000 --capture-every 1300 > "$cap\s141r2.log" 2>&1
Select-String -Path "$cap\s141r2.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s141r2.log" -Pattern 'DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_Z80_NO_BUS_HALT; Remove-Item Env:GENESIS_WATCHDOG_INSN
Remove-Item Env:GENESIS_WATCHDOG_BUS; Remove-Item Env:GENESIS_LOCKSTEP; Remove-Item Env:GENESIS_Z80_FULL_SYNC

echo '== launcher UI: widescreen toggle persists mods.widescreen (s138 seq) =='
Remove-Item "$root\native\build\Release\settings.ini" -ErrorAction SilentlyContinue
$env:GENESIS_LAUNCHER_START_DIR = $root
$env:GENESIS_LAUNCHER_SHOT = "$cap\s141ui"
$env:GENESIS_LAUNCHER_EVENTS = 'down,a,down,down,down,down,a,down,down,down,a,right,right,down,a,down,down,down,a,down,down,left,left,down,a,b,down,a'
# launcher gate: no positional ROM, no automation flags (s138-b recipe);
# the sequence ends on the quit item, which saves settings.ini and exits.
& $E > "$cap\s141ui.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_START_DIR; Remove-Item Env:GENESIS_LAUNCHER_SHOT; Remove-Item Env:GENESIS_LAUNCHER_EVENTS
Select-String -Path "$root\native\build\Release\settings.ini" -Pattern 'mods.widescreen|enabled' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s141ui.log" -Pattern 'BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }

echo '== settings-only ON (no env): adapter arms from persisted mods key =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s141s1" --capture-to 99 --capture-every 99 > "$cap\s141s1.log" 2>&1
Select-String -Path "$cap\s141s1.log" -Pattern 'BOOGERMAN-VIDEO|CYC-STATS|v0286' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
Remove-Item "$root\native\build\Release\settings.ini" -ErrorAction SilentlyContinue
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
echo '== part B done =='