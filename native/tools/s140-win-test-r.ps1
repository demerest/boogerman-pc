# s140 Win verification part B: full US routes + level-edge visuals.
#  - engine OFF f13000 framebuffer hash vs the s138 pre-site baseline
#    (s138r0/frame_000001.png) -> margin-0 no-op proof with camera sites linked
#  - engine ON  -> 8 markers EXACT + DONE 13001; captures every 1300 so
#    frame_000005 = f6500 (early level) and frame_000010 = f13000 (right edge)
#  - engine ON spawn visual: f6200 capture (camera initial clamp at left edge)
#  - hybrid US ON (bat env) -> 8 markers EXACT + DONE 13001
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
& $E $U --input-script $inp --capture-out "$cap\s140r0" --capture-to 13000 --capture-every 13000 > "$cap\s140r0.log" 2>&1
Select-String -Path "$cap\s140r0.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s140r0.log" -Pattern 'DONE' | ForEach-Object { $_.Line }
echo '== byte-identity s140 OFF vs s138 baseline, f13000 =='
$h0 = (Get-FileHash "$cap\s140r0\frame_000001.png").Hash
$hB = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
"s140=$h0"
"s138=$hB"
if ($h0 -eq $hB) { 'BYTE-IDENTICAL' } else { 'DIFFER' }

echo '== engine route ON (widescreen + cull + camera sites) =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --input-script $inp --capture-out "$cap\s140r1" --capture-to 13000 --capture-every 1300 > "$cap\s140r1.log" 2>&1
Select-String -Path "$cap\s140r1.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s140r1.log" -Pattern 'DONE' | ForEach-Object { $_.Line }

echo '== engine ON spawn visual f6500 (left edge; 6200 is still fade-in) =='
& $E $U --input-script $inp --capture-out "$cap\s140v1" --capture-to 6500 --capture-every 6500 > "$cap\s140v1.log" 2>&1
Select-String -Path "$cap\s140v1.log" -Pattern 'DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN

echo '== hybrid US route ON (bat env) =='
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_WIDESCREEN = '1'
& $HU $U --input-script $inp --capture-out "$cap\s140r2" --capture-to 13000 --capture-every 1300 > "$cap\s140r2.log" 2>&1
Select-String -Path "$cap\s140r2.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s140r2.log" -Pattern 'DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_Z80_NO_BUS_HALT; Remove-Item Env:GENESIS_WATCHDOG_INSN
Remove-Item Env:GENESIS_WATCHDOG_BUS; Remove-Item Env:GENESIS_LOCKSTEP; Remove-Item Env:GENESIS_Z80_FULL_SYNC
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
echo '== part B done =='
