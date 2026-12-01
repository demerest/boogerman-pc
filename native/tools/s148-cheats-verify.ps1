# s148 cheats verify: unconditional pins => OBJ-TL shows per-frame writes to
# FF022E/23E/23C mid-level (pc = parked main-loop PC), values 000002/000020.
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$ini = "$root\native\build\Release\settings.ini"
Set-Content -Path $ini -Value "[cheats]`nlives = 1`nhealth = 1`nammo = 1`n" -Encoding ASCII
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '22E,23E,23C'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$root\native\tools\replay-best.input" --capture-out "$cap\s148cv" --capture-to 9000 --capture-every 9000 > "$cap\s148cv.log" 2>&1
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS; Remove-Item Env:GENESIS_RUN_DONE
Remove-Item $ini -ErrorAction SilentlyContinue
$w = (Select-String -Path "$cap\s148cv.log" -Pattern 'pc=0007|pc=00078C|a=FF023E v=000020 s=2|a=FF023C v=000020 s=2|a=FF022E v=000002 s=2').Count
"pin-writes=$w"
Select-String -Path "$cap\s148cv.log" -Pattern 'a=FF023E v=000020 s=2|a=FF023C v=000020 s=2' | Select-Object -Last 4 | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148cv.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
echo '== cheats verify done =='
