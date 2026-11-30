# s147 deferred-2d margin probes (headless dummy, WS on).
# dbg3 = phase-matched margin self-check (safe-window reference + pattern
# classification); dbg4 = raw map-word row across/beyond the tile window.
# ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$ini = "$root\native\build\Release\settings.ini"
Remove-Item $ini -ErrorAction SilentlyContinue
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_BV_DEBUG = '3'
& $E $U --input-script "$root\native\tools\s147-backtrack.input" --capture-out "$cap\s147p3" --capture-to 9000 --capture-every 100000 > "$cap\s147p3.log" 2>&1
echo '== dbg3 summaries (backtrack tail) =='
Select-String -Path "$cap\s147p3.log" -Pattern 'BV-DBG3\] f=' -CaseSensitive | ForEach-Object { $_.Line } | Select-Object -Last 16
echo '== dbg3 PATA classes =='
Select-String -Path "$cap\s147p3.log" -Pattern 'PATA-' -CaseSensitive | ForEach-Object { $_.Line } | Select-Object -First 10
echo '== dbg3 MAPA samples =='
Select-String -Path "$cap\s147p3.log" -Pattern 'MAPA f=' -CaseSensitive | ForEach-Object { $_.Line } | Select-Object -First 8
$env:GENESIS_BV_DEBUG = '4'
& $E $U --input-script "$root\native\tools\s147-backtrack.input" --capture-out "$cap\s147p4" --capture-to 9000 --capture-every 100000 > "$cap\s147p4.log" 2>&1
echo '== dbg4 rows (mid-level forward + backtrack) =='
Select-String -Path "$cap\s147p4.log" -Pattern 'BV-DBG4' -CaseSensitive | ForEach-Object { $_.Line } | Select-Object -Last 14
Remove-Item Env:GENESIS_WIDESCREEN; Remove-Item Env:GENESIS_BV_DEBUG
