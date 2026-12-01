# s148 FINAL-exe Win battery (after cheat-seam fix): OFF byte-identical,
# WS-on census/route/EU + dbg1, cheats ON pins at frame-prep seam.
# Saves/UI/GL proven by s148-win-test.ps1 (code unchanged since).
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

echo '== FINAL engine f100 OFF census =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s148f0" --capture-to 99 --capture-every 99 > "$cap\s148f0.log" 2>&1
Select-String -Path "$cap\s148f0.log" -Pattern 'CYC-STATS|v0286=' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== FINAL engine route OFF: markers + RUN_DONE + hash =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s148fr0" --capture-to 13000 --capture-every 13000 > "$cap\s148fr0.log" 2>&1
Select-String -Path "$cap\s148fr0.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148fr0.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
$h0 = (Get-FileHash "$cap\s148fr0\frame_000001.png").Hash
$hB = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
if ($h0 -eq $hB) { 'BYTE-IDENTICAL' } else { "DIFFER $h0" }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE

echo '== FINAL cheats ON: pins at frame-prep (restore writes v=000020) =='
Set-Content -Path $ini -Value "[cheats]`nlives = 1`nhealth = 1`nammo = 1`n" -Encoding ASCII
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '22E,23E,23C'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s148fch" --capture-to 13000 --capture-every 13000 > "$cap\s148fch.log" 2>&1
Select-String -Path "$cap\s148fch.log" -Pattern 'a=FF023C v=000020' | Select-Object -Last 4 | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148fch.log" -Pattern 'a=FF023E' | Select-Object -Last 3 | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148fch.log" -Pattern 'a=FF022E' | Select-Object -Last 3 | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148fch.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== FINAL WS on census + route + dbg1 + EU =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s148fc1" --capture-to 99 --capture-every 99 > "$cap\s148fc1.log" 2>&1
Select-String -Path "$cap\s148fc1.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s148fr1" --capture-to 13000 --capture-every 13000 > "$cap\s148fr1.log" 2>&1
Select-String -Path "$cap\s148fr1.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148fr1.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
$env:GENESIS_BV_DEBUG = '1'
& $E $U --input-script $inp --capture-out "$cap\s148fbv" --capture-to 13000 --capture-every 13000 > "$cap\s148fbv.log" 2>&1
Select-String -Path "$cap\s148fbv.log" -Pattern 'om=0 cp=0 rp=0 sw=0' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_BV_DEBUG
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $E $V --capture-out "$cap\s148fe1" --capture-to 2024 --capture-every 2024 > "$cap\s148fe1.log" 2>&1
Select-String -Path "$cap\s148fe1.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_WIDESCREEN

echo '== FINAL hybrid US/EU census =='
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_CYCLE_STATS = '1'
& $HU $U --capture-out "$cap\s148fh0" --capture-to 99 --capture-every 99 > "$cap\s148fh0.log" 2>&1
Select-String -Path "$cap\s148fh0.log" -Pattern 'CYC-STATS|v0286=' | ForEach-Object { $_.Line }
$env:GENESIS_LOCKSTEP = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $HE $V --capture-out "$cap\s148fh2" --capture-to 2024 --capture-every 2024 > "$cap\s148fh2.log" 2>&1
Select-String -Path "$cap\s148fh2.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_CYCLE_STATS
Remove-Item Env:GENESIS_Z80_NO_BUS_HALT; Remove-Item Env:GENESIS_WATCHDOG_INSN
Remove-Item Env:GENESIS_WATCHDOG_BUS; Remove-Item Env:GENESIS_LOCKSTEP; Remove-Item Env:GENESIS_Z80_FULL_SYNC
echo '== s148 final win battery done =='
