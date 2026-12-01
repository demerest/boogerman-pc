# s148: collect the guest's V-int routine addresses (FF0516) across the
# route so the cheat hook can cover every per-frame handler PC.
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '516'
& $E $U --input-script "$root\native\tools\replay-best.input" --capture-out "$cap\s148vp" --capture-to 13000 --capture-every 13000 > "$cap\s148vp.log" 2>&1
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Select-String -Path "$cap\s148vp.log" -Pattern 'a=FF0516' | ForEach-Object { $_.Line } | Group-Object { ($_ -split 'v=')[1].Substring(0,6) } | ForEach-Object { "$($_.Count)x v=$($_.Name) first: $($_.Group[0])" }
echo '== vint probe done =='
