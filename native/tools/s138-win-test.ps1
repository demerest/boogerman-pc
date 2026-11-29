# s138 Win verification part A: engine census off/on + EU anchor off/on
# (engine-only build has no-env boot defaults). Hybrid regressions and the
# launcher UI test live in s138-win-test-b.ps1 (bat env / cursor sequence);
# route byte-identity in -c/-d. ASCII-only (PS 5.1 safe).
# Continue: PS 5.1 turns native stderr lines into terminating errors under Stop.
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$V = "$root\Boogerman (E) [!].gen"
$cap = "$root\native\captures-us"

echo '== engine f100 census OFF =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s138c0" --capture-to 99 --capture-every 99 > "$cap\s138c0.log" 2>&1
Select-String -Path "$cap\s138c0.log" -Pattern 'CYC-STATS|v0286' | ForEach-Object { $_.Line }
echo '== engine f100 census ON =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --capture-out "$cap\s138c1" --capture-to 99 --capture-every 99 > "$cap\s138c1.log" 2>&1
Select-String -Path "$cap\s138c1.log" -Pattern 'CYC-STATS|v0286|VIDEO-WIDESCREEN' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_CYCLE_STATS

echo '== engine EU f2024 OFF =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $E $V --capture-out "$cap\s138e0" --capture-to 2024 --capture-every 2024 > "$cap\s138e0.log" 2>&1
Select-String -Path "$cap\s138e0.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
echo '== engine EU f2024 ON =='
$env:GENESIS_WIDESCREEN = '1'
& $E $V --capture-out "$cap\s138e1" --capture-to 2024 --capture-every 2024 > "$cap\s138e1.log" 2>&1
Select-String -Path "$cap\s138e1.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
echo '== part A done =='