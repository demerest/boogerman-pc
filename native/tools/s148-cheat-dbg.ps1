# s148 cheat seam debug: confirm per-frame invocation + values mid-level.
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$ini = "$root\native\build\Release\settings.ini"
Set-Content -Path $ini -Value "[cheats]`nlives = 1`nhealth = 1`nammo = 1`n" -Encoding ASCII
$env:GENESIS_CHEAT_DBG = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '23C'
& $E $U --input-script "$root\native\tools\replay-best.input" --capture-out "$cap\s148cd" --capture-to 9000 --capture-every 9000 > "$cap\s148cd.log" 2>&1
Remove-Item Env:GENESIS_CHEAT_DBG; Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item $ini -ErrorAction SilentlyContinue
Select-String -Path "$cap\s148cd.log" -Pattern 'CHEAT-DBG' | ForEach-Object { $_.Line }
echo '== cheat dbg done =='
