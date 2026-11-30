# s145 Win verification part A (headless dummy): HD REDRAW (stage 2c) fidelity.
# internal_scale=1 default => no HD capture at all; =2 under dummy/software =>
# "[HD_GPU] unavailable; native presentation retained" and every census/route
# anchor must stay EXACT (job capture is guest-inert). WS+HD => adapter owns
# rows, HD gate skips. Launcher HD row cycles to 2X and persists internal_scale.
# ASCII-only (PS 5.1 safe).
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

echo '== engine f100 fresh (no settings): HD off, no HD receipt =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s145c0" --capture-to 99 --capture-every 99 > "$cap\s145c0.log" 2>&1
Select-String -Path "$cap\s145c0.log" -Pattern 'CYC-STATS|HD_GPU' | ForEach-Object { $_.Line }
echo '== engine f100 HD=2 via settings.ini (dummy => native fallback) =='
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
& $E $U --capture-out "$cap\s145c1" --capture-to 99 --capture-every 99 > "$cap\s145c1.log" 2>&1
Select-String -Path "$cap\s145c1.log" -Pattern 'CYC-STATS|HD_GPU' | ForEach-Object { $_.Line }
echo '== engine route HD=2 full: markers + RUN_DONE + f13000 hash =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s145r0" --capture-to 13000 --capture-every 13000 > "$cap\s145r0.log" 2>&1
Select-String -Path "$cap\s145r0.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s145r0.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
$h0 = (Get-FileHash "$cap\s145r0\frame_000001.png").Hash
$hB = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
"s145=$h0"
"s138=$hB"
if ($h0 -eq $hB) { 'BYTE-IDENTICAL' } else { 'DIFFER' }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
echo '== engine f100 HD=2 + WS=1 (adapter owns rows => HD gate skips) =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --capture-out "$cap\s145c2" --capture-to 99 --capture-every 99 > "$cap\s145c2.log" 2>&1
Select-String -Path "$cap\s145c2.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO|HD_GPU' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_CYCLE_STATS
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== engine EU f2024 HD=2 =='
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $E $V --capture-out "$cap\s145e0" --capture-to 2024 --capture-every 2024 > "$cap\s145e0.log" 2>&1
Select-String -Path "$cap\s145e0.log" -Pattern 'f=2024|HD_GPU' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item $ini -ErrorAction SilentlyContinue

# bat env (hybrid profiles have no GENESIS_ENGINE_ONLY no-env defaults)
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
echo '== hybrid US f100 HD=2 (lockstep=boot) =='
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_CYCLE_STATS = '1'
& $HU $U --capture-out "$cap\s145h0" --capture-to 99 --capture-every 99 > "$cap\s145h0.log" 2>&1
Select-String -Path "$cap\s145h0.log" -Pattern 'CYC-STATS|HD_GPU' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== hybrid EU f2024 HD=2 (lockstep=1) =='
$env:GENESIS_LOCKSTEP = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $HE $V --capture-out "$cap\s145h1" --capture-to 2024 --capture-every 2024 > "$cap\s145h1.log" 2>&1
Select-String -Path "$cap\s145h1.log" -Pattern 'f=2024|HD_GPU' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_Z80_NO_BUS_HALT; Remove-Item Env:GENESIS_WATCHDOG_INSN
Remove-Item Env:GENESIS_WATCHDOG_BUS; Remove-Item Env:GENESIS_LOCKSTEP; Remove-Item Env:GENESIS_Z80_FULL_SYNC
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== launcher UI: HD row (index 6) right => 2X, persist =='
$env:GENESIS_LAUNCHER_START_DIR = $root
$env:GENESIS_LAUNCHER_SHOT = "$cap\s145ui"
# menu->SETTINGS; rows 0..10 = SCALE FS INT FILT WS PR HD VOL FREQ SKIP REW.
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,a,down,down,down,down,down,down,right,b,down,a'
& $E > "$cap\s145ui.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_START_DIR; Remove-Item Env:GENESIS_LAUNCHER_SHOT; Remove-Item Env:GENESIS_LAUNCHER_EVENTS
Select-String -Path $ini -Pattern 'internal_scale' | ForEach-Object { $_.Line }
echo '== settings-only HD=2 (paced): census EXACT + native fallback =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --no-launcher --max-frames 100 > "$cap\s145s0.log" 2>&1
Select-String -Path "$cap\s145s0.log" -Pattern 'CYC-STATS|HD_GPU' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
Remove-Item $ini -ErrorAction SilentlyContinue
echo '== part A done =='