# s144 Win verification part A: widescreen default-OFF receipt + fidelity
# anchors with the new high-refresh presentation (stage 2e). OFF/WS/PR/PR+WS
# must all hold the census (engine 1194153/61816/81/11, hybrid
# 1194159/61816/81/11, EU f2024@005158).
# NOTE: capture mode (--capture-out) forces turbo => high_refresh disabled by
# upstream design; PR runs therefore use --no-launcher --max-frames (paced, no capture)
# so the present loop engages: [presentation] presents ~= 2x ticks,
# interpolated > 0.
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
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== engine f100 fresh (no settings, no env): widescreen must be OFF =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s144c0" --capture-to 99 --capture-every 99 > "$cap\s144c0.log" 2>&1
Select-String -Path "$cap\s144c0.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
echo '== engine f100 WS=1 (opt-in) =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --capture-out "$cap\s144c1" --capture-to 99 --capture-every 99 > "$cap\s144c1.log" 2>&1
Select-String -Path "$cap\s144c1.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
echo '== engine f100 PR=120 via settings.ini (ws off, paced) =='
Set-Content -Path $ini -Value "[video]`npresentation_rate = 120`n" -Encoding ASCII
& $E $U --no-launcher --max-frames 100 > "$cap\s144c2.log" 2>&1
Select-String -Path "$cap\s144c2.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO|\[presentation\]' | ForEach-Object { $_.Line }
echo '== engine f100 PR=120 + WS=1 (paced) =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --no-launcher --max-frames 100 > "$cap\s144c3.log" 2>&1
Select-String -Path "$cap\s144c3.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO|\[presentation\]' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_CYCLE_STATS
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== engine EU f2024 fresh =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $E $V --capture-out "$cap\s144e0" --capture-to 2024 --capture-every 2024 > "$cap\s144e0.log" 2>&1
Select-String -Path "$cap\s144e0.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
echo '== engine EU f2024 PR=120 (paced) =='
Set-Content -Path $ini -Value "[video]`npresentation_rate = 120`n" -Encoding ASCII
& $E $V --no-launcher --max-frames 2025 > "$cap\s144e1.log" 2>&1
Select-String -Path "$cap\s144e1.log" -Pattern 'f=2024|\[presentation\]' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item $ini -ErrorAction SilentlyContinue

# bat env (hybrid profiles have no GENESIS_ENGINE_ONLY no-env defaults)
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
echo '== hybrid US f100 fresh (lockstep=boot) =='
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_CYCLE_STATS = '1'
& $HU $U --capture-out "$cap\s144h0" --capture-to 99 --capture-every 99 > "$cap\s144h0.log" 2>&1
Select-String -Path "$cap\s144h0.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
echo '== hybrid US f100 PR=120 (paced) =='
Set-Content -Path $ini -Value "[video]`npresentation_rate = 120`n" -Encoding ASCII
& $HU $U --no-launcher --max-frames 100 > "$cap\s144h1.log" 2>&1
Select-String -Path "$cap\s144h1.log" -Pattern 'CYC-STATS|\[presentation\]' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== hybrid EU f2024 fresh (lockstep=1) =='
$env:GENESIS_LOCKSTEP = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $HE $V --capture-out "$cap\s144h2" --capture-to 2024 --capture-every 2024 > "$cap\s144h2.log" 2>&1
Select-String -Path "$cap\s144h2.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
echo '== hybrid EU f2024 PR=120 (paced, lockstep=1) =='
& $HE $V --no-launcher --max-frames 2025 > "$cap\s144h3.log" 2>&1
Select-String -Path "$cap\s144h3.log" -Pattern 'f=2024|\[presentation\]' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item $ini -ErrorAction SilentlyContinue
Remove-Item Env:GENESIS_Z80_NO_BUS_HALT; Remove-Item Env:GENESIS_WATCHDOG_INSN
Remove-Item Env:GENESIS_WATCHDOG_BUS; Remove-Item Env:GENESIS_LOCKSTEP; Remove-Item Env:GENESIS_Z80_FULL_SYNC
echo '== part A done =='