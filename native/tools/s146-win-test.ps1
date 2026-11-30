# s146 release v0.4.0 Win battery: extracted public zip exe (fresh default
# census, HD=2 fallback, WS opt-in, EU anchor, OFF route hash, GL HD verify,
# launcher HD row persist + UI shot) + fresh-clone-built Win exe census.
# ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$tmp = "$root\.qwen\tmp"
$aw = "$tmp\s146assets-win"
New-Item -ItemType Directory -Force -Path $aw | Out-Null
tar -xf "$root\native\build\package-public\boogerman-engine-win64.zip" -C $aw
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$aw\boogerman-engine-win64\BoogermanEngine.exe"
$ini = "$aw\boogerman-engine-win64\settings.ini"
$U = "$root\Boogerman (U) [!].gen"
$V = "$root\Boogerman (E) [!].gen"
$cap = "$root\native\captures-us"
$inp = "$root\native\tools\replay-best.input"
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== extracted zip exe f100 fresh: census EXACT, no WS/HD receipts =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s146c0" --capture-to 99 --capture-every 99 > "$cap\s146c0.log" 2>&1
Select-String -Path "$cap\s146c0.log" -Pattern 'CYC-STATS|HD_GPU|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
echo '== extracted zip exe f100 HD=2 (dummy => native fallback) =='
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
& $E $U --capture-out "$cap\s146c1" --capture-to 99 --capture-every 99 > "$cap\s146c1.log" 2>&1
Select-String -Path "$cap\s146c1.log" -Pattern 'CYC-STATS|HD_GPU' | ForEach-Object { $_.Line }
echo '== extracted zip exe f100 WS opt-in (EXPERIMENTAL) =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --capture-out "$cap\s146c2" --capture-to 99 --capture-every 99 > "$cap\s146c2.log" 2>&1
Select-String -Path "$cap\s146c2.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item $ini -ErrorAction SilentlyContinue
echo '== extracted zip exe EU f2024 =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $E $V --capture-out "$cap\s146e0" --capture-to 2024 --capture-every 2024 > "$cap\s146e0.log" 2>&1
Select-String -Path "$cap\s146e0.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
echo '== extracted zip exe route OFF full: markers + RUN_DONE + hash =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s146r0" --capture-to 13000 --capture-every 13000 > "$cap\s146r0.log" 2>&1
Select-String -Path "$cap\s146r0.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s146r0.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
$h0 = (Get-FileHash "$cap\s146r0\frame_000001.png").Hash
$hB = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
"s146=$h0"
"s138=$hB"
if ($h0 -eq $hB) { 'BYTE-IDENTICAL' } else { 'DIFFER' }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
Remove-Item Env:GENESIS_CYCLE_STATS

echo '== extracted zip exe GL HD=2 mid-level: VERIFY 0 mismatches =='
Remove-Item Env:SDL_VIDEODRIVER; Remove-Item Env:SDL_RENDER_DRIVER
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
$env:GENESIS_HD_VERIFY_AT = '10000'; $env:GENESIS_HD_CAPTURE = "$cap\s146hd2.png"
& $E $U --capture-out "$cap\s146g2" --capture-to 10000 --capture-every 10000 > "$cap\s146g2.log" 2>&1
Select-String -Path "$cap\s146g2.log" -Pattern 'HD_GPU|HD_VERIFY|mismatches=' | ForEach-Object { $_.Line }
echo '== extracted zip exe GL HD=8 title: VERIFY 0 mismatches =='
Set-Content -Path $ini -Value "[video]`ninternal_scale = 8`n" -Encoding ASCII
$env:GENESIS_HD_VERIFY_AT = '1500'; $env:GENESIS_HD_CAPTURE = "$cap\s146hd8.png"
& $E $U --capture-out "$cap\s146g8" --capture-to 1500 --capture-every 1500 > "$cap\s146g8.log" 2>&1
Select-String -Path "$cap\s146g8.log" -Pattern 'HD_GPU|HD_VERIFY|mismatches=' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_HD_VERIFY_AT; Remove-Item Env:GENESIS_HD_CAPTURE
Remove-Item $ini -ErrorAction SilentlyContinue
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'

echo '== extracted zip exe launcher: HD row right => 2X persist + UI shot =='
$env:GENESIS_LAUNCHER_START_DIR = $root
$env:GENESIS_LAUNCHER_SHOT = "$cap\s146ui"
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,a,down,down,down,down,down,down,right,b,down,a'
& $E > "$cap\s146ui.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_START_DIR; Remove-Item Env:GENESIS_LAUNCHER_SHOT; Remove-Item Env:GENESIS_LAUNCHER_EVENTS
Select-String -Path $ini -Pattern 'internal_scale' | ForEach-Object { $_.Line }
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== fresh-clone-built win exe f100 fresh census =='
$CW = "$tmp\s146clone\native\build\Release\BoogermanEngine.exe"
$env:GENESIS_CYCLE_STATS = '1'
& $CW $U --capture-out "$cap\s146cw" --capture-to 99 --capture-every 99 > "$cap\s146cw.log" 2>&1
Select-String -Path "$cap\s146cw.log" -Pattern 'CYC-STATS|HD_GPU|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== s146 win battery done =='