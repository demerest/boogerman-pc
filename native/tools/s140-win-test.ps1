# s140 Win verification part A: fidelity anchors with the camera-bound sites
# live (addimm initial clamp, subreg right clamp, submem left clamp).
# OFF must equal s138/s139 baselines (engine 1194153/61816/81/11, hybrid
# 1194159/61816/81/11, EU f2024@005158); ON must not drift the census (all
# transforms are value-widening, no guest insns added or skipped).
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
Remove-Item "$root\native\build\Release\settings.ini" -ErrorAction SilentlyContinue

echo '== engine f100 census OFF =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s140c0" --capture-to 99 --capture-every 99 > "$cap\s140c0.log" 2>&1
Select-String -Path "$cap\s140c0.log" -Pattern 'CYC-STATS|v0286' | ForEach-Object { $_.Line }
echo '== engine f100 census ON =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --capture-out "$cap\s140c1" --capture-to 99 --capture-every 99 > "$cap\s140c1.log" 2>&1
Select-String -Path "$cap\s140c1.log" -Pattern 'CYC-STATS|v0286' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_CYCLE_STATS

echo '== engine EU f2024 OFF =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $E $V --capture-out "$cap\s140e0" --capture-to 2024 --capture-every 2024 > "$cap\s140e0.log" 2>&1
Select-String -Path "$cap\s140e0.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
echo '== engine EU f2024 ON =='
$env:GENESIS_WIDESCREEN = '1'
& $E $V --capture-out "$cap\s140e1" --capture-to 2024 --capture-every 2024 > "$cap\s140e1.log" 2>&1
Select-String -Path "$cap\s140e1.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS

# bat env (hybrid profiles have no GENESIS_ENGINE_ONLY no-env defaults)
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
echo '== hybrid US f100 OFF (lockstep=boot) =='
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_CYCLE_STATS = '1'
& $HU $U --capture-out "$cap\s140h0" --capture-to 99 --capture-every 99 > "$cap\s140h0.log" 2>&1
Select-String -Path "$cap\s140h0.log" -Pattern 'CYC-STATS|v0286' | ForEach-Object { $_.Line }
echo '== hybrid US f100 ON =='
$env:GENESIS_WIDESCREEN = '1'
& $HU $U --capture-out "$cap\s140h1" --capture-to 99 --capture-every 99 > "$cap\s140h1.log" 2>&1
Select-String -Path "$cap\s140h1.log" -Pattern 'CYC-STATS|v0286' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== hybrid EU f2024 OFF (lockstep=1) =='
$env:GENESIS_LOCKSTEP = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $HE $V --capture-out "$cap\s140h2" --capture-to 2024 --capture-every 2024 > "$cap\s140h2.log" 2>&1
Select-String -Path "$cap\s140h2.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
echo '== hybrid EU f2024 ON (lockstep=1) =='
$env:GENESIS_WIDESCREEN = '1'
& $HE $V --capture-out "$cap\s140h3" --capture-to 2024 --capture-every 2024 > "$cap\s140h3.log" 2>&1
Select-String -Path "$cap\s140h3.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_Z80_NO_BUS_HALT; Remove-Item Env:GENESIS_WATCHDOG_INSN
Remove-Item Env:GENESIS_WATCHDOG_BUS; Remove-Item Env:GENESIS_LOCKSTEP; Remove-Item Env:GENESIS_Z80_FULL_SYNC
echo '== part A done =='
