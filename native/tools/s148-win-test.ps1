# s148 M7a/b Win battery (working-tree binaries): OFF byte-identical,
# WS-on 400px census/route/EU guest-exact, dbg1 0/320, cheats pin proof +
# hook-inert when off, saves create/TCP + launcher SAVES UI + boot-state
# load + delete, WS end-of-map flicker/shake evidence, GL HD verify,
# hybrid US/EU census. ASCII-only (PS 5.1 safe).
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
$slot = "$root\native\build\Release\native_save_1.bin"
Remove-Item $ini -ErrorAction SilentlyContinue
Remove-Item $slot -ErrorAction SilentlyContinue
Remove-Item "$slot.thumb" -ErrorAction SilentlyContinue

echo '== engine f100 fresh OFF: census EXACT, no WS/HD receipts =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s148c0" --capture-to 99 --capture-every 99 > "$cap\s148c0.log" 2>&1
Select-String -Path "$cap\s148c0.log" -Pattern 'CYC-STATS|v0286=|HD_GPU|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
echo '== engine route OFF full: markers + RUN_DONE + f13000 hash =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s148r0" --capture-to 13000 --capture-every 13000 > "$cap\s148r0.log" 2>&1
Select-String -Path "$cap\s148r0.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148r0.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
$h0 = (Get-FileHash "$cap\s148r0\frame_000001.png").Hash
$hB = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
"s148=$h0"
"s138=$hB"
if ($h0 -eq $hB) { 'BYTE-IDENTICAL' } else { 'DIFFER' }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
Remove-Item Env:GENESIS_CYCLE_STATS

echo '== engine OFF cheats hook inert: no pc=004DF0 writes =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '22E,23E,23C'
& $E $U --input-script $inp --capture-out "$cap\s148ci" --capture-to 3200 --capture-every 3200 > "$cap\s148ci.log" 2>&1
$n = (Select-String -Path "$cap\s148ci.log" -Pattern 'pc=004DF0' -CaseSensitive).Count
"hook-writes-off=$n (expect 0)"
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS

echo '== engine cheats ON: pins at V-int, route survives to 13000 =='
Set-Content -Path $ini -Value "[cheats]`nlives = 1`nhealth = 1`nammo = 1`n" -Encoding ASCII
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '22E,23E,23C'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s148ch" --capture-to 13000 --capture-every 13000 > "$cap\s148ch.log" 2>&1
Select-String -Path "$cap\s148ch.log" -Pattern 'pc=004DF0' -CaseSensitive | Select-Object -First 6 | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148ch.log" -Pattern 'pc=004DF0' -CaseSensitive | Select-Object -Last 6 | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148ch.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== engine f100 WS on: 400px receipt + census EXACT =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s148c1" --capture-to 99 --capture-every 99 > "$cap\s148c1.log" 2>&1
Select-String -Path "$cap\s148c1.log" -Pattern 'CYC-STATS|v0286=|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== engine route WS on: markers + RUN_DONE =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s148r1" --capture-to 13000 --capture-every 13000 > "$cap\s148r1.log" 2>&1
Select-String -Path "$cap\s148r1.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s148r1.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_RUN_DONE
echo '== engine WS on dbg1: center self-check 0/320 both planes =='
$env:GENESIS_BV_DEBUG = '1'
& $E $U --input-script $inp --capture-out "$cap\s148bv" --capture-to 13000 --capture-every 13000 > "$cap\s148bv.log" 2>&1
Select-String -Path "$cap\s148bv.log" -Pattern 'om=0 cp=0 rp=0 sw=0' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_BV_DEBUG
echo '== engine WS on sewers end-of-map evidence (f12600-13000) + dbg3 =='
$env:GENESIS_BV_DEBUG = '3'
& $E $U --input-script $inp --capture-out "$cap\s148ws" --capture-from 12600 --capture-to 13000 --capture-every 100 > "$cap\s148ws.log" 2>&1
Select-String -Path "$cap\s148ws.log" -Pattern '\[BV-DBG3\]' -CaseSensitive | Select-Object -Last 8 | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_BV_DEBUG
echo '== engine EU f2024 WS on =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $E $V --capture-out "$cap\s148e1" --capture-to 2024 --capture-every 2024 > "$cap\s148e1.log" 2>&1
Select-String -Path "$cap\s148e1.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_WIDESCREEN

echo '== saves: TCP save_state at gameplay (port 4400) =='
$a = '"'+$U+'" --port 4400 --input-script "'+$inp+'" --capture-out "'+$cap+'\s148sv" --capture-to 4000 --capture-every 4000'
$p = Start-Process -FilePath $E -ArgumentList $a -PassThru -NoNewWindow -RedirectStandardError "$cap\s148sv.log" -RedirectStandardOutput "$cap\s148sv.out"
$ok = $false
for ($i = 0; $i -lt 120; $i++) {
    Start-Sleep -Milliseconds 250
    if ($p.HasExited) { break }
    try {
        $c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 4400)
        $s = $c.GetStream(); $s.ReadTimeout = 3000; $s.WriteTimeout = 3000
        $w = New-Object System.IO.StreamWriter($s); $r = New-Object System.IO.StreamReader($s); $w.AutoFlush = $true
        # wait for gameplay mode 0x10 so the slot is a mid-level state
        $w.WriteLine('{"id":1,"cmd":"read_memory","addr":"FF0244","size":2}')
        $m = $r.ReadLine()
        if ($m -match '"hex":"0010"') {
            $w.WriteLine('{"id":2,"cmd":"save_state","path":"native_save_1.bin"}')
            $r.ReadLine() | ForEach-Object { "tcp: $_" }
            $ok = $true
        }
        $c.Close()
        if ($ok) { break }
    } catch { }
}
if (-not $ok) { 'tcp save failed (never reached gameplay?)' }
if (-not $p.HasExited) { $p.WaitForExit(30000) | Out-Null }
if (-not $p.HasExited) { $p.Kill() }
"slot-exists=$(Test-Path $slot)"

echo '== launcher SAVES UI shot (USED row + date) and CHEATS toggle persist =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_SHOT = "$cap\s148ui"
# menu idx4 SAVES; back; idx5 CHEATS; toggle lives; back; idx6 QUIT (persist)
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,b,down,a,a,b,down,a'
& $E > "$cap\s148ui.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_SHOT; Remove-Item Env:GENESIS_LAUNCHER_EVENTS
Get-Content $ini | Select-String -Pattern 'cheats' -Context 0,3 | ForEach-Object { $_.Line; $_.Context.PostContext }
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== launcher SAVES load+play: boot-state handoff, early gameplay =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,a'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244'
& $E --capture-out "$cap\s148ld" --capture-to 200 --capture-every 200 > "$cap\s148ld.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_EVENTS; Remove-Item Env:GENESIS_LAUNCHER_TEST_ROM
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Select-String -Path "$cap\s148ld.log" -Pattern 'boot state|OBJ-TL' | Select-Object -First 6 | ForEach-Object { $_.Line }

echo '== launcher SAVES delete (x twice) removes slot =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,x,x,b,down,down,a'
& $E > "$cap\s148dl.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_EVENTS; Remove-Item Env:GENESIS_LAUNCHER_TEST_ROM
"slot-after-delete=$(Test-Path $slot) (expect False)"
Remove-Item $ini -ErrorAction SilentlyContinue

echo '== engine GL HD=2 mid-level: VERIFY 0 mismatches (unchanged path) =='
Remove-Item Env:SDL_VIDEODRIVER; Remove-Item Env:SDL_RENDER_DRIVER
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
$env:GENESIS_HD_VERIFY_AT = '10000'; $env:GENESIS_HD_CAPTURE = "$cap\s148hd2.png"
& $E $U --capture-out "$cap\s148g2" --capture-to 10000 --capture-every 10000 > "$cap\s148g2.log" 2>&1
Select-String -Path "$cap\s148g2.log" -Pattern 'HD_GPU|HD_VERIFY|mismatches=' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_HD_VERIFY_AT; Remove-Item Env:GENESIS_HD_CAPTURE
Remove-Item $ini -ErrorAction SilentlyContinue
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'

echo '== hybrid US f100 OFF + WS on census (bat env, lockstep=boot) =='
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_CYCLE_STATS = '1'
& $HU $U --capture-out "$cap\s148h0" --capture-to 99 --capture-every 99 > "$cap\s148h0.log" 2>&1
Select-String -Path "$cap\s148h0.log" -Pattern 'CYC-STATS|v0286=' | ForEach-Object { $_.Line }
$env:GENESIS_WIDESCREEN = '1'
& $HU $U --capture-out "$cap\s148h1" --capture-to 99 --capture-every 99 > "$cap\s148h1.log" 2>&1
Select-String -Path "$cap\s148h1.log" -Pattern 'CYC-STATS|v0286=|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_CYCLE_STATS
echo '== hybrid EU f2024 OFF + WS on (lockstep=1) =='
$env:GENESIS_LOCKSTEP = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $HE $V --capture-out "$cap\s148h2" --capture-to 2024 --capture-every 2024 > "$cap\s148h2.log" 2>&1
Select-String -Path "$cap\s148h2.log" -Pattern 'f=2024' | ForEach-Object { $_.Line }
$env:GENESIS_WIDESCREEN = '1'
& $HE $V --capture-out "$cap\s148h3" --capture-to 2024 --capture-every 2024 > "$cap\s148h3.log" 2>&1
Select-String -Path "$cap\s148h3.log" -Pattern 'f=2024|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item Env:GENESIS_Z80_NO_BUS_HALT; Remove-Item Env:GENESIS_WATCHDOG_INSN
Remove-Item Env:GENESIS_WATCHDOG_BUS; Remove-Item Env:GENESIS_LOCKSTEP; Remove-Item Env:GENESIS_Z80_FULL_SYNC
echo '== s148 win battery done =='
