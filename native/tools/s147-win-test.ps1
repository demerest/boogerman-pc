# s147 deferred-2d Win battery (working-tree binaries): OFF byte-identical,
# WS-on 400px census/route/EU guest-exact, BV dbg1 center self-check 0/320,
# backtrack visual capture, launcher WS row (label dropped EXPERIMENTAL),
# GL HD verify unchanged, hybrid US/EU census. ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$HU = "$root\native\build\Release\BoogermanRecomp_us.exe"
$HE = "$root\native\build\Release\BoogermanRecomp_eu.exe"
$U = "$root\Boogerman (U) [!].gen"
$V = "$root\Boogerman (E) [!].gen"
$cap = "$root\native\captures-us"
$ini = "$root\native\build\Release\settings.ini"
$inp = "$root\native\tools\replay-best.input"
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== engine f100 fresh OFF: census EXACT, no WS/HD receipts =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s147c0" --capture-to 99 --capture-every 99 > "$cap\s147c0.log" 2>&1
Select-String -Path "$cap\s147c0.log" -Pattern 'CYC-STATS|v0286=|HD_GPU|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
echo '== engine route OFF full: markers + RUN_DONE + f13000 hash =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s147r0" --capture-to 13000 --capture-every 13000 > "$cap\s147r0.log" 2>&1
Select-String -Path "$cap\s147r0.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s147r0.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
$h0 = (Get-FileHash "$cap\s147r0\frame_000001.png").Hash
$hB = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
"s147=$h0"
"s138=$hB"
if ($h0 -eq $hB) { 'BYTE-IDENTICAL' } else { 'DIFFER' }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
Remove-Item Env:GENESIS_CYCLE_STATS

echo '== engine f100 WS on: 400px receipt + census EXACT =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s147c1" --capture-to 99 --capture-every 99 > "$cap\s147c1.log" 2>&1
Select-String -Path "$cap\s147c1.log" -Pattern 'CYC-STATS|v0286=|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== engine route WS on: markers + RUN_DONE == OFF =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s147r1" --capture-to 13000 --capture-every 13000 > "$cap\s147r1.log" 2>&1
Select-String -Path "$cap\s147r1.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s147r1.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
echo '== engine WS on dbg1: center self-check 0/320 both planes =='
$env:GENESIS_BV_DEBUG = '1'
& $E $U --input-script $inp --capture-out "$cap\s147bv" --capture-to 13000 --capture-every 13000 > "$cap\s147bv.log" 2>&1
Select-String -Path "$cap\s147bv.log" -Pattern 'om=0 cp=0 rp=0 sw=0' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_BV_DEBUG
echo '== engine WS on backtrack visual (f8800) + 16:9 window receipt =='
& $E $U --input-script "$root\native\tools\s147-backtrack.input" --capture-out "$cap\s147ws" --capture-to 8800 --capture-every 4400 > "$cap\s147ws.log" 2>&1
Select-String -Path "$cap\s147ws.log" -Pattern 'VIDEO\] window' | ForEach-Object { $_.Line }
echo '== engine EU f2024 WS on =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $E $V --capture-out "$cap\s147e1" --capture-to 2024 --capture-every 2024 > "$cap\s147e1.log" 2>&1
Select-String -Path "$cap\s147e1.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_WIDESCREEN

echo '== engine GL HD=2 mid-level: VERIFY 0 mismatches (unchanged path) =='
Remove-Item Env:SDL_VIDEODRIVER; Remove-Item Env:SDL_RENDER_DRIVER
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
$env:GENESIS_HD_VERIFY_AT = '10000'; $env:GENESIS_HD_CAPTURE = "$cap\s147hd2.png"
& $E $U --capture-out "$cap\s147g2" --capture-to 10000 --capture-every 10000 > "$cap\s147g2.log" 2>&1
Select-String -Path "$cap\s147g2.log" -Pattern 'HD_GPU|HD_VERIFY|mismatches=' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_HD_VERIFY_AT; Remove-Item Env:GENESIS_HD_CAPTURE
Remove-Item $ini -ErrorAction SilentlyContinue
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'

echo '== launcher: WS row (index 4) toggle ON, label + persist + UI shot =='
$env:GENESIS_LAUNCHER_START_DIR = $root
$env:GENESIS_LAUNCHER_SHOT = "$cap\s147ui"
# main menu: down3+a enters SETTINGS; down4 = WS row; a toggles; b+down+a quits
# (settings persist on exit). Shots are per-frame while the launcher is idle.
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,a,down,down,down,down,a,b,down,a'
& $E > "$cap\s147ui.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_START_DIR; Remove-Item Env:GENESIS_LAUNCHER_SHOT; Remove-Item Env:GENESIS_LAUNCHER_EVENTS
Get-Content $ini | Select-String -Pattern 'mods.widescreen' -Context 0,2 | ForEach-Object { $_.Line; $_.Context.PostContext }
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== hybrid US f100 OFF + WS on census (bat env, lockstep=boot) =='
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_CYCLE_STATS = '1'
& $HU $U --capture-out "$cap\s147h0" --capture-to 99 --capture-every 99 > "$cap\s147h0.log" 2>&1
Select-String -Path "$cap\s147h0.log" -Pattern 'CYC-STATS|v0286=' | ForEach-Object { $_.Line }
$env:GENESIS_WIDESCREEN = '1'
& $HU $U --capture-out "$cap\s147h1" --capture-to 99 --capture-every 99 > "$cap\s147h1.log" 2>&1
Select-String -Path "$cap\s147h1.log" -Pattern 'CYC-STATS|v0286=|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== hybrid EU f2024 OFF + WS on (lockstep=1) =='
$env:GENESIS_LOCKSTEP = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $HE $V --capture-out "$cap\s147h2" --capture-to 2024 --capture-every 2024 > "$cap\s147h2.log" 2>&1
Select-String -Path "$cap\s147h2.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
$env:GENESIS_WIDESCREEN = '1'
& $HE $V --capture-out "$cap\s147h3" --capture-to 2024 --capture-every 2024 > "$cap\s147h3.log" 2>&1
Select-String -Path "$cap\s147h3.log" -Pattern 'f=2024|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_Z80_NO_BUS_HALT; Remove-Item Env:GENESIS_WATCHDOG_INSN
Remove-Item Env:GENESIS_WATCHDOG_BUS; Remove-Item Env:GENESIS_LOCKSTEP; Remove-Item Env:GENESIS_Z80_FULL_SYNC
echo '== s147 win battery done =='
