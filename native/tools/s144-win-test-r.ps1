# s144 Win verification part B: routes + launcher with high-refresh (2e).
# OFF route (capture mode, turbo) hash vs s138 baseline + RUN_DONE fingerprint;
# PR and PR+WS routes run PACED (--no-launcher --max-frames; capture mode would force
# turbo and disable high_refresh) and must keep the 8 markers, emit
# [presentation] presents ~2x ticks / interpolated > 0, and match the OFF
# RUN_DONE guest-state fingerprint at 13001 (guest-exact under PR).
# PR visuals: GENESIS_PRESENT_SNAP/_FRAME + GENESIS_PRESENT_TRACE (capture-out
# is inert while high_refresh owns the present loop).
# Launcher: WS row experimental + default OFF; PR row cycles to 120 and
# persists [video] presentation_rate; settings-only run arms presentation.
# ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$inp = "$root\native\tools\replay-best.input"
$ini = "$root\native\build\Release\settings.ini"
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== engine route OFF (default, capture mode) =='
& $E $U --input-script $inp --capture-out "$cap\s144r0" --capture-to 13000 --capture-every 13000 > "$cap\s144r0.log" 2>&1
Select-String -Path "$cap\s144r0.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s144r0.log" -Pattern 'DONE|RUN_DONE' | ForEach-Object { $_.Line }
echo '== byte-identity s144 OFF vs s138 baseline, f13000 =='
$h0 = (Get-FileHash "$cap\s144r0\frame_000001.png").Hash
$hB = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
"s144=$h0"
"s138=$hB"
if ($h0 -eq $hB) { 'BYTE-IDENTICAL' } else { 'DIFFER' }

echo '== engine route PR=120 (ws off, paced) to f3000: markers + stats + snap =='
Set-Content -Path $ini -Value "[video]`npresentation_rate = 120`n" -Encoding ASCII
$env:GENESIS_PRESENT_TRACE = "$cap\s144r1-trace.csv"
$env:GENESIS_PRESENT_SNAP = "$cap\s144r1-snap.png"
$env:GENESIS_PRESENT_SNAP_FRAME = '6001'
& $E $U --input-script $inp --no-launcher --max-frames 3000 > "$cap\s144r1.log" 2>&1
Select-String -Path "$cap\s144r1.log" -Pattern 'f=(1820|2353|2829|2859) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s144r1.log" -Pattern 'loop ended|BOOGERMAN-VIDEO|\[presentation\]|RUN_DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_PRESENT_TRACE; Remove-Item Env:GENESIS_PRESENT_SNAP; Remove-Item Env:GENESIS_PRESENT_SNAP_FRAME

echo '== engine route PR=120 + WS=1 (paced) full: markers + BV self-check + RUN_DONE =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_BV_DEBUG = '1'
$env:GENESIS_PRESENT_SNAP = "$cap\s144r2-snap.png"
$env:GENESIS_PRESENT_SNAP_FRAME = '20801'
& $E $U --input-script $inp --no-launcher --max-frames 13001 > "$cap\s144r2.log" 2>&1
Select-String -Path "$cap\s144r2.log" -Pattern 'BOOGERMAN-VIDEO|BV-DBG' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s144r2.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s144r2.log" -Pattern 'loop ended|\[presentation\]|RUN_DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN; Remove-Item Env:GENESIS_BV_DEBUG
Remove-Item Env:GENESIS_PRESENT_SNAP; Remove-Item Env:GENESIS_PRESENT_SNAP_FRAME
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== launcher UI: WS experimental default OFF, PR row to 120, persist =='
Remove-Item $ini -ErrorAction SilentlyContinue
$env:GENESIS_LAUNCHER_START_DIR = $root
$env:GENESIS_LAUNCHER_SHOT = "$cap\s144ui"
# menu->SETTINGS; rows 0..9 = SCALE FS INT FILT WS PR VOL FREQ SKIP REW.
# WS: right,right (ON then OFF, net OFF); PR: right (120); back; QUIT.
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,a,down,down,down,down,right,right,down,right,b,down,a'
& $E > "$cap\s144ui.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_START_DIR; Remove-Item Env:GENESIS_LAUNCHER_SHOT; Remove-Item Env:GENESIS_LAUNCHER_EVENTS
Select-String -Path $ini -Pattern 'presentation_rate|mods.widescreen|enabled' | ForEach-Object { $_.Line }

echo '== settings-only PR (no env, paced): presentation arms from persisted key =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --no-launcher --max-frames 100 > "$cap\s144s1.log" 2>&1
Select-String -Path "$cap\s144s1.log" -Pattern 'BOOGERMAN-VIDEO|CYC-STATS|\[presentation\]' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
Remove-Item $ini -ErrorAction SilentlyContinue
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
echo '== part B done =='