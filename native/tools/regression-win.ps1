# Canonical Windows regression battery (s149; promoted from s148-win-test.ps1).
# Docs: native/docs/HARNESS.md  Constants: native/tests/ANCHORS.md
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File native\tools\regression-win.ps1
# Requires: build\Release\{BoogermanEngine,BoogermanRecomp_us,BoogermanRecomp_eu}.exe,
#           owned dumps at repo root, native\tools\replay-best.input.
# Runs ~5-10 min (turbo capture runs + paced launcher runs + one GL run).
# Prints CHECK <name> : PASS/FAIL lines and a final summary; exit 1 on any FAIL.
# ASCII-only (PS 5.1 safe). Root is derived from the script location (portable).
$ErrorActionPreference = 'Continue'
$nat  = Split-Path $PSScriptRoot -Parent
$root = Split-Path $nat -Parent
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E   = "$nat\build\Release\BoogermanEngine.exe"
$HU  = "$nat\build\Release\BoogermanRecomp_us.exe"
$HE  = "$nat\build\Release\BoogermanRecomp_eu.exe"
$U   = "$root\Boogerman (U) [!].gen"
$V   = "$root\Boogerman (E) [!].gen"
$cap = "$nat\captures-us"
$ini = "$nat\build\Release\settings.ini"
$inp = "$nat\tools\replay-best.input"
$slot = "$nat\build\Release\native_save_1.bin"

foreach ($p in @($E, $HU, $HE, $U, $V, $inp)) {
    # -LiteralPath: ROM names contain [!] which Test-Path treats as a wildcard class
    if (-not (Test-Path -LiteralPath $p)) { "MISSING prerequisite: $p"; exit 1 }
}

# --- anchors (keep in sync with native/tests/ANCHORS.md) ---
$BASE_HASH  = '85BE2764C27D4739171CE46A0036363F074D34DC4C8BC03B041AEE5A3227978C'
$CENSUS_ENG = 'insns=1194153 chunk_yields=61816 v0288=81 v0286=11'
$CENSUS_HYB = 'insns=1194159 chunk_yields=61816 v0288=81 v0286=11'
$MARKERS    = @(1820, 2353, 2829, 2859, 10409, 10439, 12707, 12737)

$checks = New-Object System.Collections.ArrayList
function Check([string]$name, [bool]$ok) {
    if ($ok) { "CHECK $name : PASS" } else { "CHECK $name : FAIL" }
    [void]$checks.Add([pscustomobject]@{ Name = $name; Ok = $ok })
}
function ClearGenesisEnv { Remove-Item Env:GENESIS_* -ErrorAction SilentlyContinue }
function CensusOk([string]$log, [string]$expect) {
    $l = Select-String -Path $log -Pattern 'CYC-STATS' | Select-Object -First 1
    if (-not $l) { return $false }
    return ($l.Line.Contains($expect))
}
function MarkersOk([string]$log) {
    $found = @{}
    Select-String -Path $log -Pattern 'f=(\d+) ' | ForEach-Object {
        $f = [int]$_.Matches[0].Groups[1].Value
        if ($MARKERS -contains $f) { $found[$f] = $true }
    }
    return ($found.Count -eq $MARKERS.Count)
}
function DoneOk([string]$log) {
    return [bool](Select-String -Path $log -Pattern 'RUN_DONE frames=13001')
}
function Show([string]$log, [string]$pat, [int]$n = 4) {
    Select-String -Path $log -Pattern $pat | Select-Object -First $n | ForEach-Object { $_.Line }
}
# s161: extract one [section] body from settings.ini so P2 checks never match
# P1's identical keys (e.g. device = 3). Returns '' when the file is absent.
function IniSec([string]$file, [string]$sec) {
    if (-not (Test-Path -LiteralPath $file)) { return '' }
    $t = Get-Content -LiteralPath $file -Raw
    $m = [regex]::Match($t, "(?s)\[$([regex]::Escape($sec))\]\s*(.*?)(?=\n\[|$)")
    return $m.Groups[1].Value
}
function RunBounded([string]$exe, [string]$argstr, [string]$log, [int]$ms) {
    if ($argstr) {
        $p = Start-Process -FilePath $exe -ArgumentList $argstr -PassThru -NoNewWindow -RedirectStandardError $log -RedirectStandardOutput "$log.out"
    } else {
        $p = Start-Process -FilePath $exe -PassThru -NoNewWindow -RedirectStandardError $log -RedirectStandardOutput "$log.out"
    }
    if (-not $p.WaitForExit($ms)) { $p.Kill() }
}

Remove-Item $ini -ErrorAction SilentlyContinue
Remove-Item $slot -ErrorAction SilentlyContinue
Remove-Item "$slot.thumb" -ErrorAction SilentlyContinue

echo '== engine f100 fresh OFF: census =='
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s149c0" --capture-to 99 --capture-every 99 > "$cap\s149c0.log" 2>&1
Show "$cap\s149c0.log" 'CYC-STATS'
Check 'engine-census-off' (CensusOk "$cap\s149c0.log" $CENSUS_ENG)
ClearGenesisEnv

echo '== engine route OFF full: markers + RUN_DONE + f13000 hash =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s149r0" --capture-to 13000 --capture-every 13000 > "$cap\s149r0.log" 2>&1
Show "$cap\s149r0.log" 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' 8
Show "$cap\s149r0.log" 'RUN_DONE'
$h0 = (Get-FileHash "$cap\s149r0\frame_000001.png").Hash
"hash=$h0"
Check 'engine-route-off-markers' (MarkersOk "$cap\s149r0.log")
Check 'engine-route-off-done' (DoneOk "$cap\s149r0.log")
Check 'engine-off-byte-identical' ($h0 -eq $BASE_HASH)
ClearGenesisEnv

echo '== engine OFF cheats seam inert: no f0/f1 pin writes (guest first writes f2) =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '22E,23C,23E,1A3E'
& $E $U --input-script $inp --capture-out "$cap\s149ci" --capture-to 3200 --capture-every 3200 > "$cap\s149ci.log" 2>&1
$n = (Select-String -Path "$cap\s149ci.log" -Pattern '^\[OBJ-TL\] f=[01] ').Count
"seam-writes-off=$n (expect 0)"
Check 'cheats-off-inert' ($n -eq 0)
ClearGenesisEnv

echo '== engine cheats ON: per-frame throw+burp byte pins + route survives to 13000 =='
Set-Content -Path $ini -Value "[cheats]`nlives = 1`nhealth = 1`nammo = 1`nburps = 1`n" -Encoding ASCII
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '22E,23C,23E,1A3E'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s149ch" --capture-to 13000 --capture-every 13000 > "$cap\s149ch.log" 2>&1
Show "$cap\s149ch.log" 'a=FF023C v=000020 s=1' 2
$non = (Select-String -Path "$cap\s149ch.log" -Pattern 'a=FF023C v=000020 s=1').Count
"throw-restore-writes-on=$non (expect ~13000)"
$nburp = (Select-String -Path "$cap\s149ch.log" -Pattern 'a=FF023E v=000020 s=1').Count
"burp-restore-writes-on=$nburp (expect ~13000)"
Show "$cap\s149ch.log" 'RUN_DONE'
Check 'cheats-on-pins' ($non -gt 1000)
Check 'cheats-on-burp-pins' ($nburp -gt 1000)
Check 'cheats-on-route-done' (DoneOk "$cap\s149ch.log")
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

# s150 (F-005): poke+dump semantics proof. cheats-verify.input pokes the cheat
# fields at field spawn and dumps work RAM (exe-relative bins). ON: lives byte
# floored 0->2, cape word 1->2, ammo byte 0->0x20; higher values kept (3/5).
# OFF: poked values persist (guest untouched). Dumps are raw bus-order WRAM.
$cvbin1 = "$nat\build\Release\cheats-verify-1.bin"
$cvbin2 = "$nat\build\Release\cheats-verify-2.bin"
$cvinp  = "$nat\tools\cheats-verify.input"
function RamByte([string]$bin, [int]$off) {
    if (-not (Test-Path -LiteralPath $bin)) { return -1 }
    return [int][IO.File]::ReadAllBytes($bin)[$off]
}
function RamWord([string]$bin, [int]$off) {
    if (-not (Test-Path -LiteralPath $bin)) { return -1 }
    $b = [IO.File]::ReadAllBytes($bin)
    return ([int]$b[$off] -shl 8) -bor [int]$b[$off + 1]
}
echo '== engine cheats ON semantics: floor lives/cape/throws/burps, keep higher =='
Set-Content -Path $ini -Value "[cheats]`nlives = 1`nhealth = 1`nammo = 1`nburps = 1`n" -Encoding ASCII
Remove-Item $cvbin1,$cvbin2 -ErrorAction SilentlyContinue
& $E $U --input-script $cvinp --capture-out "$cap\s150cv1" --capture-to 9000 --capture-every 9000 > "$cap\s150cv1.log" 2>&1
"on: cape1=$(RamWord $cvbin1 0x1A3E) lives1=$(RamByte $cvbin1 0x022E) ammo1=$(RamByte $cvbin1 0x023C) burp1=$(RamByte $cvbin1 0x023E) cape2=$(RamWord $cvbin2 0x1A3E) lives2=$(RamByte $cvbin2 0x022E)"
Check 'cheats-on-lives-floor' ((RamByte $cvbin1 0x022E) -eq 2)
Check 'cheats-on-cape-floor' ((RamWord $cvbin1 0x1A3E) -eq 2)
Check 'cheats-on-ammo-refill' ((RamByte $cvbin1 0x023C) -eq 0x20)
Check 'cheats-on-burp-refill' ((RamByte $cvbin1 0x023E) -eq 0x20)
Check 'cheats-on-cape-keep3' ((RamWord $cvbin2 0x1A3E) -eq 3)
Check 'cheats-on-lives-keep5' ((RamByte $cvbin2 0x022E) -eq 5)
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== engine cheats OFF semantics: poked values persist (no pins) =='
Remove-Item $cvbin1,$cvbin2 -ErrorAction SilentlyContinue
& $E $U --input-script $cvinp --capture-out "$cap\s150cv0" --capture-to 9000 --capture-every 9000 > "$cap\s150cv0.log" 2>&1
"off: cape1=$(RamWord $cvbin1 0x1A3E) lives1=$(RamByte $cvbin1 0x022E) ammo1=$(RamByte $cvbin1 0x023C) burp1=$(RamByte $cvbin1 0x023E)"
Check 'cheats-off-cape-untouched' ((RamWord $cvbin1 0x1A3E) -eq 1)
Check 'cheats-off-lives-untouched' ((RamByte $cvbin1 0x022E) -eq 0)
Check 'cheats-off-ammo-untouched' ((RamByte $cvbin1 0x023C) -eq 0)
Check 'cheats-off-burp-untouched' ((RamByte $cvbin1 0x023E) -eq 0)
Remove-Item $cvbin1,$cvbin2 -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== engine f100 WS on: 400px receipt + census =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s149c1" --capture-to 99 --capture-every 99 > "$cap\s149c1.log" 2>&1
Show "$cap\s149c1.log" 'CYC-STATS|BOOGERMAN-VIDEO'
Check 'engine-census-ws-on' (CensusOk "$cap\s149c1.log" $CENSUS_ENG)
Check 'ws-400px-receipt' ([bool](Select-String -Path "$cap\s149c1.log" -Pattern 'BOOGERMAN-VIDEO\] ON \(400px canvas'))
ClearGenesisEnv

echo '== engine route WS on: markers + RUN_DONE =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s149r1" --capture-to 13000 --capture-every 13000 > "$cap\s149r1.log" 2>&1
Show "$cap\s149r1.log" 'RUN_DONE'
Check 'engine-route-ws-markers' (MarkersOk "$cap\s149r1.log")
Check 'engine-route-ws-done' (DoneOk "$cap\s149r1.log")
ClearGenesisEnv

echo '== engine WS on dbg1: center self-check 0/320 both planes =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_BV_DEBUG = '1'
& $E $U --input-script $inp --capture-out "$cap\s149bv" --capture-to 13000 --capture-every 13000 > "$cap\s149bv.log" 2>&1
Show "$cap\s149bv.log" 'om=0 cp=0 rp=0 sw=0' 2
$bv = Select-String -Path "$cap\s149bv.log" -Pattern 'om=0 cp=0 rp=0 sw=0.*A=0/320.*B=0/320' | Select-Object -First 1
Check 'ws-bv-selfcheck-0-320' ([bool]$bv)
ClearGenesisEnv

echo '== F-001 evidence: WS sewers end-of-map (f12600-13000) + dbg3 (echo only) =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_BV_DEBUG = '3'
& $E $U --input-script $inp --capture-out "$cap\s149ws" --capture-from 12600 --capture-to 13000 --capture-every 100 > "$cap\s149ws.log" 2>&1
Select-String -Path "$cap\s149ws.log" -Pattern '\[BV-DBG3\]' -CaseSensitive | Select-Object -Last 4 | ForEach-Object { $_.Line }
ClearGenesisEnv

echo '== engine EU f2024 WS on =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $E $V --capture-out "$cap\s149e1" --capture-to 2024 --capture-every 2024 > "$cap\s149e1.log" 2>&1
Show "$cap\s149e1.log" 'f=2024' 2
Check 'eu-f2024-ws-pc005158' ([bool](Select-String -Path "$cap\s149e1.log" -Pattern 'f=2024 pc=005158'))
ClearGenesisEnv

echo '== saves: TCP save_state at gameplay (persistent connection, port 4400) =='
# The cmd server starts ONLY if debug.ini exists next to the exe (--port
# merely selects the port). Manage it explicitly; restore any prior file.
$dbgini = "$nat\build\Release\debug.ini"
$dbgExisted = Test-Path $dbgini
$dbgOld = $null
if ($dbgExisted) { $dbgOld = Get-Content $dbgini -Raw }
Set-Content -Path $dbgini -Value "port=4400`n" -Encoding ASCII
# capture-to 10000: gameplay mode 0010 starts ~f6033 (after the intro
# cutscene); a 6000-frame run exits BEFORE gameplay and the save never lands.
$a = '"'+$U+'" --port 4400 --input-script "'+$inp+'" --capture-out "'+$cap+'\s149sv" --capture-to 10000 --capture-every 10000'
$p = Start-Process -FilePath $E -ArgumentList $a -PassThru -NoNewWindow -RedirectStandardError "$cap\s149sv.log" -RedirectStandardOutput "$cap\s149sv.out"
$ok = $false
for ($i = 0; $i -lt 60 -and -not $ok; $i++) {
    Start-Sleep -Milliseconds 300
    if ($p.HasExited) { break }
    try {
        $c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 4400)
        $s = $c.GetStream(); $s.ReadTimeout = 4000; $s.WriteTimeout = 4000
        $w = New-Object System.IO.StreamWriter($s); $r = New-Object System.IO.StreamReader($s); $w.AutoFlush = $true
        for ($k = 0; $k -lt 200; $k++) {
            $w.WriteLine('{"id":1,"cmd":"read_memory","addr":"FF0244","size":2}')
            $m = $r.ReadLine()
            if ($m -match '"hex":"0010"') {
                $w.WriteLine('{"id":2,"cmd":"save_state","path":"native_save_1.bin"}')
                $r.ReadLine() | ForEach-Object { "tcp: $_" }
                $ok = $true; break
            }
            Start-Sleep -Milliseconds 100
        }
        $c.Close()
    } catch { }
}
if (-not $p.HasExited) { $p.WaitForExit(30000) | Out-Null }
if (-not $p.HasExited) { $p.Kill() }
if ($dbgExisted) { Set-Content -Path $dbgini -Value $dbgOld -Encoding ASCII -NoNewline } else { Remove-Item $dbgini -ErrorAction SilentlyContinue }
Check 'tcp-save-slot-created' (Test-Path $slot)

echo '== launcher SAVES UI shot + CHEATS toggle persist (no capture flags!) =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_SHOT = "$cap\s149ui"
# menu idx4 SAVES; back; idx5 CHEATS; toggle lives (row0); down x3 to burps
# (row3, s151 4-row screen); toggle; back; idx8 QUIT (persist). s152 inserted
# LEVEL SELECT at idx6 (QUIT 6->7); s161 inserted CO-OP at idx7 (QUIT 7->8),
# so the final quit needs one more down than before.
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,b,down,a,a,down,down,down,a,b,down,down,down,a'
RunBounded $E '' "$cap\s149ui.log" 30000
$persist = Select-String -Path $ini -Pattern 'lives = 1' -ErrorAction SilentlyContinue
$persistBurp = Select-String -Path $ini -Pattern 'burps = 1' -ErrorAction SilentlyContinue
Check 'launcher-cheats-persist' ([bool]$persist)
Check 'launcher-burps-persist' ([bool]$persistBurp)
Remove-Item Env:GENESIS_LAUNCHER_SHOT
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== launcher SAVES load+play: boot-state handoff (paced; capture flags skip launcher) =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,a'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244'
RunBounded $E '' "$cap\s149ld.log" 15000
Show "$cap\s149ld.log" 'boot state|LOAD\] loaded' 3
# A resumed mid-level state does NOT rewrite the mode word; proof of the
# handoff = boot-state lines + sustained paced execution (POLL-DIAG >= 600f).
$bs = [bool](Select-String -Path "$cap\s149ld.log" -Pattern '\[launcher\] boot state')
$run = [bool](Select-String -Path "$cap\s149ld.log" -Pattern 'POLL-DIAG\] frame=[6-9]\d\d')
Check 'launcher-load-play-gameplay' ($bs -and $run)
ClearGenesisEnv

echo '== launcher SAVES delete (x twice) removes slot =='
$slotBefore = Test-Path $slot
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,x,x,b,down,down,down,down,a'
RunBounded $E '' "$cap\s149dl.log" 30000
Check 'launcher-delete-slot' ($slotBefore -and -not (Test-Path $slot))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== engine level select ON: title injection loads mode 10 (no pokes) =='
# s152 M7c: GENESIS_LEVEL_SELECT arms the one-shot title injection; the guest
# never enters field mode 0x10 without START, so reaching it proves the load.
$env:GENESIS_LEVEL_SELECT = '10'
& $E $U --input-script "$nat\tools\level-verify.input" --capture-out "$cap\s152lv" --capture-to 6000 --capture-every 6000 > "$cap\s152lv.log" 2>&1
Show "$cap\s152lv.log" 'BOOGERMAN-LEVEL' 3
$lvbin = "$nat\build\Release\level-verify.bin"
Check 'level-select-injected' ([bool](Select-String -Path "$cap\s152lv.log" -Pattern '\[BOOGERMAN-LEVEL\] injected mode=10'))
Check 'level-select-mode10' ((RamWord $lvbin 0x0244) -eq 0x10)
Check 'level-select-lives2' ((RamByte $lvbin 0x022E) -eq 2)
Remove-Item $lvbin -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== engine level select loads during BOOT, not at the ~34s title (s156 F-007) =='
# level-early.input dumps at f1000; the chosen mode must already be loaded
# (boot/title/intro skipped). Waiting for the title made players quit first.
$env:GENESIS_LEVEL_SELECT = '10'
& $E $U --input-script "$nat\tools\level-early.input" --capture-out "$cap\s156le" --capture-to 1000 --capture-every 1000 > "$cap\s156le.log" 2>&1
$lebin = "$nat\build\Release\level-early.bin"
Check 'level-select-early-mode10' ((RamWord $lebin 0x0244) -eq 0x10)
Remove-Item $lebin -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== engine level select: no reload loop (s157 F-007) =='
# Mode 1B never touches the 1506 load countdown; s156 re-asserted forever and
# re-committed every ~217f. The bounded re-assert must leave the guest alone
# after the first commit: zero mode-word writes after f400 (idle, no input).
$env:GENESIS_LEVEL_SELECT = '1B'
$env:GENESIS_OBJ_TL = '1'
$env:GENESIS_OBJ_TL_ADDRS = '244'
& $E $U --capture-out "$cap\s157lp" --capture-to 2500 --capture-every 2500 > "$cap\s157lp.log" 2>&1
$late = @(Select-String -Path "$cap\s157lp.log" -Pattern 'a=FF0244' | Where-Object { $_.Line -match 'f=(\d+) ' -and [int]$matches[1] -gt 400 }).Count
Check 'level-select-no-reload-loop' ($late -eq 0)
ClearGenesisEnv

echo '== engine level select START-at-title race: chosen mode still loads (s154 F-007) =='
# level-race.input presses START at f2100 (title is START-responsive from ~f2050).
# The old +300f injection let that commit level 1; the s154 fix must keep mode 10.
$env:GENESIS_LEVEL_SELECT = '10'
& $E $U --input-script "$nat\tools\level-race.input" --capture-out "$cap\s154lr" --capture-to 4200 --capture-every 4200 > "$cap\s154lr.log" 2>&1
$lrbin = "$nat\build\Release\level-race.bin"
Check 'level-select-start-race-mode10' ((RamWord $lrbin 0x0244) -eq 0x10)
Remove-Item $lrbin -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== engine level select OFF: seam inert (no injection log) =='
& $E $U --input-script $inp --capture-out "$cap\s152lv0" --capture-to 3200 --capture-every 3200 > "$cap\s152lv0.log" 2>&1
Check 'level-select-off-inert' (-not (Select-String -Path "$cap\s152lv0.log" -Pattern 'BOOGERMAN-LEVEL'))
ClearGenesisEnv

echo '== launcher LEVEL SELECT: row pick hands off GENESIS_LEVEL_SELECT =='
# menu idx6 LEVEL SELECT (s152); a opens, a plays row0 = mode 1B.
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,down,down,a,a'
RunBounded $E '' "$cap\s152ll.log" 15000
Check 'launcher-level-handoff' ([bool](Select-String -Path "$cap\s152ll.log" -Pattern '\[BOOGERMAN-LEVEL\] armed mode=1B'))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== launcher LEVEL SELECT: START confirms too (s154 F-007) =='
# s154: players press START to play (menu + game title both use START); the
# LEVEL SELECT screen must hand off on START, not only A. row0 = mode 1B.
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,down,down,a,start'
RunBounded $E '' "$cap\s154ls.log" 15000
Check 'launcher-level-start-handoff' ([bool](Select-String -Path "$cap\s154ls.log" -Pattern '\[BOOGERMAN-LEVEL\] armed mode=1B'))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== launcher menu START opens highlighted row (s154 F-007) =='
# START on the menu must activate the highlighted row (not always play):
# down x6 to LEVEL SELECT, start opens it, start plays row0 = mode 1B.
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,down,down,start,start'
RunBounded $E '' "$cap\s154lm.log" 15000
Check 'launcher-menu-start-opens-level' ([bool](Select-String -Path "$cap\s154lm.log" -Pattern '\[BOOGERMAN-LEVEL\] armed mode=1B'))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

# --- s161 M7d d1: co-op P2 liveness (host-side only, NO guest mod) ----------
# logical_players=2 opens both pad slots; [coop] mode gates the P2 device. The
# guest already polls port B every VBlank, so OFF and ON-with-no-P2-input must
# keep the census + f13000 hash. A P2-only .input then proves the edges land.
echo '== engine co-op ON (no P2 input): census + route + f13000 hash unchanged =='
Set-Content -Path $ini -Value "[coop]`nmode = 1`n" -Encoding ASCII
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s161cc" --capture-to 99 --capture-every 99 > "$cap\s161cc.log" 2>&1
Show "$cap\s161cc.log" 'CYC-STATS'
Check 'engine-coop-on-census' (CensusOk "$cap\s161cc.log" $CENSUS_ENG)
ClearGenesisEnv
# --- s163 M7d d2: co-op ON in gameplay is a MOD (companion guest object), so
# the s161 full-route ON hash-identity anchor is RETIRED here. d2 proves the
# companion on a SINGLE settled level (no transitions; those are d3/d4): the
# guest object spawns, P2 drives its world X via the guest integration pass,
# and the run does not halt. OFF parity stays with the engine-off checks.
echo '== s163 d2: co-op ON single-level companion proof (P2 moves guest object) =='
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '1B84,504'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\coop-companion-stable.input" --capture-out "$cap\s163cp" --capture-to 6900 --capture-every 6900 > "$cap\s163cp.log" 2>&1
Show "$cap\s163cp.log" 'RUN_DONE'
Check 'engine-coop-companion-spawned' ([bool](Select-String -Path "$cap\s163cp.log" -Pattern '\[COOP\] companion ctx='))
# 'HALT st=' specifically: Select-String is case-insensitive and a bare 'HALT'
# would false-match the benign Z80-SYNC 'halted_advances' summary field.
Check 'engine-coop-companion-nohalt' (-not [bool](Select-String -Path "$cap\s163cp.log" -Pattern 'HALT st='))
$wx = @(Select-String -Path "$cap\s163cp.log" -Pattern 'f=6[2-8][0-9][0-9] pc=00279C a=FF1B84 v=([0-9A-Fa-f]{6})' |
    ForEach-Object { [Convert]::ToInt32($_.Matches[0].Groups[1].Value, 16) })
if ($wx.Count) {
    $wmin = ($wx | Measure-Object -Minimum).Minimum
    $wmax = ($wx | Measure-Object -Maximum).Maximum
    "companion-worldX-range=$($wmax - $wmin) (expect >= 32)"
    Check 'engine-coop-companion-moves' (($wmax - $wmin) -ge 32)
} else {
    Check 'engine-coop-companion-moves' $false
}
Check 'engine-coop-companion-done' ([bool](Select-String -Path "$cap\s163cp.log" -Pattern 'RUN_DONE frames='))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

# --- s166 M7d d3b: co-op companion host-side damage reaction (Option A) ----
# The guest hit system is P1-addressed end to end (gate $3A2E hardcodes
# FF1A0E; hit routines take the victim from FF225A[type*4]) => the host
# replicates the contact test (boogerman_coop.c). s166-d3b-damage.input:
# stable prefix (no walk), spawn gate, worldX sweep across the threat band,
# then a health poke to 1 forcing the KO -> respawn path. Gated evidence:
# positive damage (0 < hp < 5 in the hit log), KO/respawn, no halt, done.
echo '== s166 d3b: co-op companion damage reaction (host-side, Option A) =='
Set-Content -Path $ini -Value "[coop]`nmode = 1`n" -Encoding ASCII
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s166-d3b-damage.input" --capture-out "$cap\s166dmg" --capture-to 7200 --capture-every 7200 > "$cap\s166dmg.log" 2>&1
Show "$cap\s166dmg.log" '\[COOP\]' 6
Check 'engine-coop-damage-hit' ([bool](Select-String -Path "$cap\s166dmg.log" -Pattern '\[COOP\] companion hit'))
Check 'engine-coop-damage-ko-respawn' ([bool](Select-String -Path "$cap\s166dmg.log" -Pattern 'KO -> respawn'))
Check 'engine-coop-damage-nohalt' (-not [bool](Select-String -Path "$cap\s166dmg.log" -Pattern 'HALT st='))
Check 'engine-coop-damage-done' ([bool](Select-String -Path "$cap\s166dmg.log" -Pattern 'RUN_DONE frames='))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

# --- s168 M7d d4(1): co-op companion tile collision (F-009) ----------------
# The cave's yield_cont JSRs the guest's own ground clamp $00453E (a4 =
# companion ctx from the dispatcher); the host pokes dy=0 ($4744 safe-skip
# path), refreshes y1=wy+$18 each hook, and gates the jump on the clamp-
# zeroed vy. s168-coop-collision.input: settle on flat ground row 16, walk
# right, jump, walk again, then walk the slope staircase (map cols 36-43)
# onto the row-12 platform (cols 44-65). s170: PHASE 3 walks P1 in sync (the
# leash window follows the camera; a P2-only walk is clamped at the spawn
# edge). Gated via the wy taps (FF1B86,
# field frames 6400-8399): rest at surface-$18 = $E8 (d2's invisible floor
# was $E0 = feet $F8 floating 8px high), jump apex < $E0 (measured $B3),
# platform rest $A8 >= 8 (the climb; surface $C0 - $18), no fall-through
# (max <= $F0; the standing churn is $E8/$E9), no halt, done.
echo '== s168 d4: co-op companion tile collision (guest clamp $453E) =='
Set-Content -Path $ini -Value "[coop]`nmode = 1`n" -Encoding ASCII
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '1B84,1B86'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s168-coop-collision.input" --capture-out "$cap\s168col" --capture-to 8300 --capture-every 8300 > "$cap\s168col.log" 2>&1
Show "$cap\s168col.log" 'RUN_DONE'
Check 'engine-coop-collision-spawned' ([bool](Select-String -Path "$cap\s168col.log" -Pattern '\[COOP\] companion ctx='))
$wy = @(Select-String -Path "$cap\s168col.log" -Pattern 'f=(6[4-9][0-9][0-9]|7[0-9][0-9][0-9]|8[0-3][0-9][0-9]) pc=[0-9A-Fa-f]{6} a=FF1B86 v=([0-9A-Fa-f]{6})' |
    ForEach-Object { [Convert]::ToInt32($_.Matches[0].Groups[2].Value, 16) })
if ($wy.Count) {
    $wmin = ($wy | Measure-Object -Minimum).Minimum
    $wmax = ($wy | Measure-Object -Maximum).Maximum
    $rest = @($wy | Where-Object { $_ -eq 0x00E8 }).Count
    $restA8 = @($wy | Where-Object { $_ -eq 0x00A8 }).Count
    # s168: plain interpolation only — '$('{0,4:X}' -f $var)' throws a
    # context-dependent FormatError here despite working standalone (runs 1-3).
    "companion-wy min=$wmin max=$wmax rest-e8=$rest rest-a8=$restA8 (decimal; expect min<224, max<=240, rest>=8, a8>=8)"
    Check 'engine-coop-collision-settles' ($rest -ge 8)
    Check 'engine-coop-collision-jumps' ($wmin -lt 0x00E0)
    Check 'engine-coop-collision-climbs' ($restA8 -ge 8)
    Check 'engine-coop-collision-nofall' ($wmax -le 0x00F0)
} else {
    Check 'engine-coop-collision-settles' $false
    Check 'engine-coop-collision-jumps' $false
    Check 'engine-coop-collision-climbs' $false
    Check 'engine-coop-collision-nofall' $false
}
Check 'engine-coop-collision-nohalt' (-not [bool](Select-String -Path "$cap\s168col.log" -Pattern 'HALT st='))
Check 'engine-coop-collision-done' ([bool](Select-String -Path "$cap\s168col.log" -Pattern 'RUN_DONE frames='))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

# --- s169 M7d d4(2): co-op companion dedicated art (F-008) ------------------
# The render hook clones the PLAYER's own live SAT entries (the guest uploader's
# Boogerman tiles + current pose; RE s169: player entries 21-28, live subset =
# pose) into the unused clone slots 76-79, translated by the companion-player
# world delta (screen = world - cam + bias is translation-invariant). Replaces
# the s163 self-calibrated placeholder that borrowed the first live entry (a
# HUD/lives tile = the F-008 "icon" look). s169-coop-art.input: stable prefix +
# one P1 jump; GENESIS_COOP_ART_CHECK gates the one-shot read-back self-check.
# Gated: n >= 2 live tiles cloned with match=1, no halt, done. Visual proof:
# captures-us/s169 tail PNG shows two Boogermans.
echo '== s169 d4: co-op companion art = clone of the player SAT entries =='
Set-Content -Path $ini -Value "[coop]`nmode = 1`n" -Encoding ASCII
$env:GENESIS_COOP_ART_CHECK = '1'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s169-coop-art.input" --capture-out "$cap\s169art" --capture-to 6900 --capture-every 6900 > "$cap\s169art.log" 2>&1
Show "$cap\s169art.log" 'COOP-ART'
Check 'engine-coop-art-clones' ([bool](Select-String -Path "$cap\s169art.log" -Pattern '\[COOP-ART\] n=[2-9] src=[2-9] match=1'))
Check 'engine-coop-art-nohalt' (-not [bool](Select-String -Path "$cap\s169art.log" -Pattern 'HALT st='))
Check 'engine-coop-art-done' ([bool](Select-String -Path "$cap\s169art.log" -Pattern 'RUN_DONE frames='))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

# --- s170 M7d d4(3): co-op companion camera-window leash --------------------
# The single camera ($FF0698) keeps following P1, and the s165 cull-pin keeps
# a lagging companion ALIVE off-view — without a leash it walks off-screen
# and stays invisible. RE s170 (captures-us/s170/cal-a): screenX = worldX -
# camX + $74 (player tile 21 and companion clone tile 76 agree exactly). The
# leash clamps the companion's worldX into [camX-$74+16, camX-$74+320-16]
# every frame (+/- the WS margin). s170-coop-leash.input: P1 sprints right
# (lag => clamps at the left window edge), P2 catches up, P1 walks left
# (right-edge tracking). GENESIS_COOP_LEASH_CHECK gates the self-check; HP
# pokes keep P1 alive (a P1 death -> guest arena churn wipes the companion =
# the d4(4) hazard) and the companion out of KO (a respawn beside P1
# confounds the window). Gated: clamps >= 8 && viol == 0 (the +-8px
# tolerance absorbs the ~3px camera scroll phase between hook and end-of-
# frame), no halt, done.
echo '== s170 d4: co-op companion camera-window leash (G=$74) =='
Set-Content -Path $ini -Value "[coop]`nmode = 1`n" -Encoding ASCII
$env:GENESIS_COOP_LEASH_CHECK = '1'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s170-coop-leash.input" --capture-out "$cap\s170leash" --capture-to 7800 --capture-every 7800 > "$cap\s170leash.log" 2>&1
Show "$cap\s170leash.log" 'COOP-LEASH'
Check 'engine-coop-leash-spawned' ([bool](Select-String -Path "$cap\s170leash.log" -Pattern '\[COOP\] companion ctx='))
$last = Select-String -Path "$cap\s170leash.log" -Pattern '\[COOP-LEASH\] fc=\d+ f=\d+ frames=(\d+) clamps=(\d+) viol=(\d+)' | Select-Object -Last 1
if ($last) {
    $cl = [int]$last.Matches[0].Groups[2].Value
    $vi = [int]$last.Matches[0].Groups[3].Value
    "leash-frames=$($last.Matches[0].Groups[1].Value) clamps=$cl viol=$vi (expect clamps>=8, viol=0)"
    Check 'engine-coop-leash-fired' ($cl -ge 8)
    Check 'engine-coop-leash-clean' ($vi -eq 0)
} else {
    Check 'engine-coop-leash-fired' $false
    Check 'engine-coop-leash-clean' $false
}
Check 'engine-coop-leash-nohalt' (-not [bool](Select-String -Path "$cap\s170leash.log" -Pattern 'HALT st='))
Check 'engine-coop-leash-done' ([bool](Select-String -Path "$cap\s170leash.log" -Pattern 'RUN_DONE frames='))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

# --- s172 M7d d4(4): companion-driven animation (F-010) ---------------------
# RE s172 (captures-us/s172/re-probe): the guest keeps NO animation state for
# the companion — poses are materialised by the guest into the player's SAT
# entries only, per (state, facing) (05xx right / 0Dxx left families). The
# host learns those renders at the render seam into per-(state,facing) rings
# and drives the companion from ITS OWN motion state: a companion jumping
# while P1 stands must render the learned rise pose, not P1's stand. Probe
# s172-coop-anim.input: PHASE A teaches all 8 keys (P1 sweep stand/walk/rise/
# fall x R/L), PHASE B companion settle-walks then jumps while P1 stands (6x
# PRESS B spaced 12f — the jump gate is a 1-guest-frame pulse and the frame
# hook fires ~0.4-0.5x/frame, so a single press is probabilistic). Gates:
# INDEP present (companion w2 set differs from P1's), SUMMARY keys >= 5,
# COOP-ART match=1, no halt, done. HP pokes keep P1 alive (P1 death => arena
# churn wipes the companion = the d4(5) hazard) and the companion out of KO
# (a respawn beside P1 confounds the proof).
echo '== s172 d4: companion-driven animation (learned pose rings) =='
Set-Content -Path $ini -Value "[coop]`nmode = 1`n" -Encoding ASCII
$env:GENESIS_COOP_ART_CHECK = '1'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s172-coop-anim.input" --capture-out "$cap\s172anim" --capture-to 7600 --capture-every 7600 > "$cap\s172anim.log" 2>&1
Show "$cap\s172anim.log" 'COOP-ANIM'
Check 'engine-coop-anim-spawned' ([bool](Select-String -Path "$cap\s172anim.log" -Pattern '\[COOP\] companion ctx='))
Check 'engine-coop-anim-indep' ([bool](Select-String -Path "$cap\s172anim.log" -Pattern '\[COOP-ANIM\] INDEP '))
$last = Select-String -Path "$cap\s172anim.log" -Pattern '\[COOP-ANIM\] SUMMARY f=\d+ keys=(\d+) indep=(\d+)' | Select-Object -Last 1
if ($last) {
    $ky = [int]$last.Matches[0].Groups[1].Value
    "anim-summary-keys=$ky (expect keys>=5)"
    Check 'engine-coop-anim-keys' ($ky -ge 5)
} else {
    Check 'engine-coop-anim-keys' $false
}
Check 'engine-coop-anim-art' ([bool](Select-String -Path "$cap\s172anim.log" -Pattern '\[COOP-ART\] n=[2-9] src=[2-9] match=1'))
# s174 F-011 shatter-catchers: walk frames store+insert UNCLIPPED (5-7 tiles)
# and every insert matches its source (a torn/mixed pose reads as match=0).
Check 'engine-coop-anim-art-src5-7' ([bool](Select-String -Path "$cap\s172anim.log" -Pattern '\[COOP-ART\] n=[5-7] src=[5-7] match=1'))
Check 'engine-coop-anim-art-no-miss' (-not [bool](Select-String -Path "$cap\s172anim.log" -Pattern 'match=0'))
Check 'engine-coop-anim-nohalt' (-not [bool](Select-String -Path "$cap\s172anim.log" -Pattern 'HALT st='))
Check 'engine-coop-anim-done' ([bool](Select-String -Path "$cap\s172anim.log" -Pattern 'RUN_DONE frames='))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

# --- s180 M7d d4: chaotic-input ring acceptance (F-011/F-012 reopen fix) ----
# s179 root cause, measured here: the s177 freeze budget counted REJECTED
# learn attempts, and the s174 multiset-equality stability gate structurally
# cannot learn a cycle whose art advances between the render hook's ~2-frame
# samples (chaos probe: 37 walk-R attempts, 0 window matches — s172/s174
# clean-hold probes learned walk only by sampling-phase aliasing) =>
# walk/rise/fall/crouch froze EMPTY => permanent live-mirror (the s178
# play-pattern observation). s180 fixes: EPISODE-SKIP learn gate (skip the
# first 3 in-range attempts of each (state,face) episode — the builder's torn
# mid-update frames sit exactly at episode starts), acceptance-based freeze
# (never freeze a ring with n<2), CROUCH key (P1 DOWN pad bit tags learn,
# P2 DOWN grounded+still picks; the crouch pose is 2 tiles => per-state
# floor; geo-gated + episode-skipped so tears stay out). Probe
# s180-coop-chaos.input: chaotic P1 from spawn (face flips + direction
# changes + jumps + crouch-dodges, every state taught in BOTH facings, HP
# pokes keep both actors alive), then discrete P2 actions facing LEFT — the
# facing the chaos taught (per-(state,facing) rings; the guest poses are tile
# families 05xx/0Dxx). Gates: spawned; the companion's OWN walk and crouch
# pick src=learned; INDEP (learned airborne pose != P1's stand); SUMMARY
# keys>=5; no match=0 (shatter catcher); no halt; done.
echo '== s180 d4: chaotic-input ring acceptance (episode-skip + crouch key) =='
Set-Content -Path $ini -Value "[coop]`nmode = 1`n" -Encoding ASCII
$env:GENESIS_COOP_ART_CHECK = '1'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s180-coop-chaos.input" --capture-out "$cap\s180chaos" --capture-to 7600 --capture-every 7600 > "$cap\s180chaos.log" 2>&1
Show "$cap\s180chaos.log" 'COOP-ANIM'
Check 'engine-coop-chaos-spawned' ([bool](Select-String -Path "$cap\s180chaos.log" -Pattern '\[COOP\] companion ctx='))
Check 'engine-coop-chaos-walk' ([bool](Select-String -Path "$cap\s180chaos.log" -Pattern '\[COOP-ANIM\] f=\d+ st=walk face=-1 src=learned'))
Check 'engine-coop-chaos-crouch' ([bool](Select-String -Path "$cap\s180chaos.log" -Pattern '\[COOP-ANIM\] f=\d+ st=crouch face=-1 src=learned'))
Check 'engine-coop-chaos-indep' ([bool](Select-String -Path "$cap\s180chaos.log" -Pattern '\[COOP-ANIM\] INDEP '))
# s182: the pick-time shatter catcher must stay silent - a torn ring snapshot
# replaying every 8 frames IS the user-visible F-011 symptom (play-pattern
# acceptance, HARNESS s178 rule).
Check 'engine-coop-chaos-no-tear' (-not [bool](Select-String -Path "$cap\s180chaos.log" -Pattern '\[COOP-TEAR\]'))
$last = Select-String -Path "$cap\s180chaos.log" -Pattern '\[COOP-ANIM\] SUMMARY f=\d+ keys=(\d+) indep=(\d+)' | Select-Object -Last 1
if ($last) {
    $ky = [int]$last.Matches[0].Groups[1].Value
    "chaos-summary-keys=$ky (expect keys>=5)"
    Check 'engine-coop-chaos-keys' ($ky -ge 5)
} else {
    Check 'engine-coop-chaos-keys' $false
}
Check 'engine-coop-chaos-art-no-miss' (-not [bool](Select-String -Path "$cap\s180chaos.log" -Pattern 'match=0'))
Check 'engine-coop-chaos-nohalt' (-not [bool](Select-String -Path "$cap\s180chaos.log" -Pattern 'HALT st='))
Check 'engine-coop-chaos-done' ([bool](Select-String -Path "$cap\s180chaos.log" -Pattern 'RUN_DONE frames='))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

# --- s188 f2: guest-native object 2 (coop2) physics markers -----------------
# Guest-native 2P slice f2: the player coroutine cut [0080AE,00B300) is copied
# to the cave at $030200 (delta $28152) with the generated rewrite table
# (264 sites at s188; 262 since s189 removed the combo-quirk pad swap)
# table; a stub at $034000 spawns obj2 via the guest create $002CDA (type 5:
# the $4970 handler gate cmpi.w #$4 requires >=4; type 2 skips the handler
# chain; resume = the copy entry, frame-table pointer from FF1A5C, cull-pin
# bit6, hit gate 0, health 5) so the guest dispatcher $0031B2 runs the COPY
# against obj2's own ctx: real guest physics (gravity, ground clamp, the
# guest jump state $00902A), no host emulation. Gate: GENESIS_COOP2 env
# (inert default; OFF = zero writes = the f13000 byte-identity anchor) + US +
# legacy coop OFF (the both-on chain at the shared $000776 site is f5).
# Probe s188-coop2-probe.input: stable prefix -> mode 0x10 -> settle window
# -> PLAYER 2 window (the site generator's PAD class swaps the copy's pad
# reads to the P2 words FF0504/FF050E): RIGHT walk + B jump fires the guest
# jump state; a host-side vy/impulse kick cannot accumulate (the jump
# state's per-iteration subi #$900 cancels the $26D4 gravity add exactly).
# Markers: [COOP2] ctx= / [COOP2-SETTLE] wy= (imp==0 x8) / [COOP2-STAIR]
# (settle wy < $C0) / [COOP2-APEX] (vel sign flip). Ground run (default spawn
# X=0098/Y=00C0 = P1 config +$18/-$20): settle $E8 (flat row 16, the s168
# rest row), apex $B4 (52px rise). Platform run (SPAWN_X=300 SPAWN_Y=90):
# settle+stair $A8 (row-12 platform surface $C0 - $18), apex $74.
echo '== s188 f2: coop2 ground spawn: guest settle + jump apex =='
$env:GENESIS_COOP2 = '1'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s188-coop2-probe.input" --capture-out "$cap\s188cg" --capture-to 8300 --capture-every 8300 > "$cap\s188cg.log" 2>&1
Show "$cap\s188cg.log" 'COOP2'
Check 'coop2-ground-spawned' ([bool](Select-String -Path "$cap\s188cg.log" -Pattern '\[COOP2\] obj2 ctx='))
Check 'coop2-ground-settle' ([bool](Select-String -Path "$cap\s188cg.log" -Pattern '\[COOP2-SETTLE\] wy=00E8'))
Check 'coop2-ground-apex' ([bool](Select-String -Path "$cap\s188cg.log" -Pattern '\[COOP2-APEX\] wy=00B4'))
Check 'coop2-ground-nohalt' (-not [bool](Select-String -Path "$cap\s188cg.log" -Pattern 'HALT st='))
Check 'coop2-ground-done' ([bool](Select-String -Path "$cap\s188cg.log" -Pattern 'RUN_DONE frames='))
ClearGenesisEnv

echo '== s188 f2: coop2 platform spawn: settle + stair + apex =='
$env:GENESIS_COOP2 = '1'
$env:GENESIS_COOP2_SPAWN_X = '300'
$env:GENESIS_COOP2_SPAWN_Y = '90'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s188-coop2-probe.input" --capture-out "$cap\s188cp" --capture-to 8300 --capture-every 8300 > "$cap\s188cp.log" 2>&1
Show "$cap\s188cp.log" 'COOP2'
Check 'coop2-platform-spawned' ([bool](Select-String -Path "$cap\s188cp.log" -Pattern '\[COOP2\] obj2 ctx='))
Check 'coop2-platform-settle' ([bool](Select-String -Path "$cap\s188cp.log" -Pattern '\[COOP2-SETTLE\] wy=00A8'))
Check 'coop2-platform-stair' ([bool](Select-String -Path "$cap\s188cp.log" -Pattern '\[COOP2-STAIR\] wy=00A8'))
Check 'coop2-platform-apex' ([bool](Select-String -Path "$cap\s188cp.log" -Pattern '\[COOP2-APEX\] wy=0074'))
Check 'coop2-platform-nohalt' (-not [bool](Select-String -Path "$cap\s188cp.log" -Pattern 'HALT st='))
Check 'coop2-platform-done' ([bool](Select-String -Path "$cap\s188cp.log" -Pattern 'RUN_DONE frames='))
ClearGenesisEnv

# --- s189 f3: coop2 locomotion — P2 pad drives obj2 walk/crouch/jump ---------
# s189: the generator's combo-quirk swap (FF050E->FF050C at the guest's P1
# combo test 008156/00831E) is REMOVED — obj2's combo reads its OWN change
# mask (FF050E), so P1 presses can no longer enter obj2's combo state (the
# F-012 gate). Probe s189-coop2-loco.input: P2 walk right/left -> [COOP2-
# XMOVE] episodes on worldX ctx+0x16 ((22,A4) s70 decimal ea); P2 DOWN ->
# [COOP2-CROUCH] (+0x18 delta on ctx+0x24, the 00865E slide signature);
# P2 RIGHT+B -> [COOP2-APEX] (f2 marker); then P1 walks while P2 idles ->
# [COOP2-INDEP2] (P1 moves, obj2 frozen). INDEP1 = XMOVE emitted while P1's
# worldX (0xFF1A24) never changed: P2 drives obj2, P1 never does. Anchor
# values are guest-state deterministic (two identical Win runs; the Linux
# battery mirrors): settle $E8, apex $B4, XMOVE count 3, INDEP1 count 3,
# one unique p1x across XMOVEs. s189 RE: FF027A/7C = effect-spawn staging
# (0034E0 = create wrapper), NOT camera — the copy never writes camX/camY.
echo '== s189 f3: coop2 locomotion: P2 walk/crouch/jump + INDEP =='
$env:GENESIS_COOP2 = '1'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s189-coop2-loco.input" --capture-out "$cap\s189lo" --capture-to 8300 --capture-every 8300 > "$cap\s189lo.log" 2>&1
Show "$cap\s189lo.log" 'COOP2' 14
Check 'coop2-loco-spawned' ([bool](Select-String -Path "$cap\s189lo.log" -Pattern '\[COOP2\] obj2 ctx='))
Check 'coop2-loco-settle' ([bool](Select-String -Path "$cap\s189lo.log" -Pattern '\[COOP2-SETTLE\] wy=00E8'))
Check 'coop2-loco-walk-right' ([bool](Select-String -Path "$cap\s189lo.log" -Pattern '\[COOP2-XMOVE\] dir=\+1 from=0098'))
Check 'coop2-loco-walk-left' ([bool](Select-String -Path "$cap\s189lo.log" -Pattern '\[COOP2-XMOVE\] dir=-1'))
Check 'coop2-loco-crouch' ([bool](Select-String -Path "$cap\s189lo.log" -Pattern '\[COOP2-CROUCH\]'))
Check 'coop2-loco-apex' ([bool](Select-String -Path "$cap\s189lo.log" -Pattern '\[COOP2-APEX\] wy=00B4'))
$xm = @(Select-String -Path "$cap\s189lo.log" -Pattern '\[COOP2-XMOVE\]')
Check 'coop2-loco-xmove-count' ($xm.Count -eq 3)
$p1xs = @($xm | ForEach-Object { if ($_.Line -match 'p1x=([0-9A-F]{4})') { $Matches[1] } } | Sort-Object -Unique)
$i1 = @(Select-String -Path "$cap\s189lo.log" -Pattern '\[COOP2-INDEP1\]').Count
Check 'coop2-loco-indep1' (($p1xs.Count -eq 1) -and ($i1 -eq 3))
Check 'coop2-loco-indep2' ([bool](Select-String -Path "$cap\s189lo.log" -Pattern '\[COOP2-INDEP2\]'))
Check 'coop2-loco-nohalt' (-not [bool](Select-String -Path "$cap\s189lo.log" -Pattern 'HALT st='))
Check 'coop2-loco-done' ([bool](Select-String -Path "$cap\s189lo.log" -Pattern 'RUN_DONE frames='))
# s191 F-014 symptom 1: coop2 requires legacy [coop] mode=0, but the s161 master
# gate forces the P2 device NONE in that mode => P2 keys never reached FF0504
# (user replay pad1=0 for all frames). coop2 install now arms the P2 device
# (host-side, live-read sampler). Guard the arm so the gate cannot regress.
Check 'coop2-loco-p2dev-armed' ([bool](Select-String -Path "$cap\s189lo.log" -Pattern 'p2dev=3'))
ClearGenesisEnv

# --- s190 f4: coop2 animation parity — bank-accumulator poke flips obj2 -----
# The pattern producers ($49CC/$4BD6: stack + ctx+$3E | ctx+$46 + $FF05CE)
# read ctx+$3E; P1 carries 0x0131 (character-art bank), the copy's ctx starts
# 0 => obj2 rendered the 04xx background family (OBJ-TL tap FF18EC=0400 @
# writer $004BE4). boogerman_coop2_frame pokes obj2's ctx+$3E from P1's live
# word each frame + mirrors P1's size words @$196E (the tail jsr sites feeding
# $49FC sit outside the cut => stale sizes). Probe s190-anim-seq.input:
# [COOP2-POSE] = visible-tile pattern trace of obj2. Anchors: 0531 present
# (character family), >=4 poses (sway progress), no 0Dxx (obj2 facing right,
# P2 idle). Known stopgap limit: size mirror is index-parity, so a sway phase
# whose tile set differs from P1's garbles (s190 SESSIONS; f5 candidate fix).
echo '== s190 f4: coop2 animation parity: pose-family trace =='
$env:GENESIS_COOP2 = '1'
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script "$nat\tools\s190-anim-seq.input" --capture-out "$cap\s190anim" --capture-to 7000 --capture-every 7000 > "$cap\s190anim.log" 2>&1
Show "$cap\s190anim.log" 'COOP2-POSE' 3
Check 'coop2-anim-spawned' ([bool](Select-String -Path "$cap\s190anim.log" -Pattern '\[COOP2\] obj2 ctx='))
# s210: obj2 now reserves its OWN art bank ($003274), so the exact idle pattern is
# bank-dependent (P1 $131->0531, obj2 $172->0572). The invariant is the player art
# FAMILY 05xx (bank+$400), not the P1-specific 0531. Updated from ' 0531'.
Check 'coop2-anim-family' ([bool](Select-String -Path "$cap\s190anim.log" -Pattern '\[COOP2-POSE\].* 05[0-9A-F][0-9A-F]'))
$pz = @(Select-String -Path "$cap\s190anim.log" -Pattern '\[COOP2-POSE\]')
Check 'coop2-anim-progress' ($pz.Count -ge 4)
Check 'coop2-anim-no-left-family' (-not [bool](Select-String -Path "$cap\s190anim.log" -Pattern '\[COOP2-POSE\].* 0D'))
Check 'coop2-anim-nohalt' (-not [bool](Select-String -Path "$cap\s190anim.log" -Pattern 'HALT st='))
Check 'coop2-anim-done' ([bool](Select-String -Path "$cap\s190anim.log" -Pattern 'RUN_DONE frames='))
ClearGenesisEnv

# --- s212 f6: coop2 actions — crouch/burp/throw complete + responsive -------
# F-015: the minimal cut [0080AE,00B300) idle-redirected the action-completion
# handler 00B37E (above the cut), which is the ONLY writer of ctx+0x56=-1 that
# the throw/crouch/burp state loops wait on => throw stuck after one use,
# crouch/burp no-op; a 1-frame burp tap ran off the cut end -> PC 033452 HALT.
# s212 extended the cut to B38E (completion tail) + CONT_OVERRIDE sites pointing
# crouch/burp/throw at in-cut chains / crouch stubs C0/C1. Probe
# s212-coop2-actions.input: P2 crouch / burp x2 / throw x3 (P1 idle), then walk.
# KEY regression check: obj2 WALKS after the throws ([COOP2-XMOVE]) — pre-fix it
# froze after the first throw. Ammo FF023C drains 0x20->0x1D (3 throws, projectile
# routine 00F0AC); burp meter FF023E drains (00F2C6). No HALT. Crouch/burp pose
# visuals are judged by the f5 user play gate (s132: markers alone don't prove feel).
echo '== s212 f6: coop2 actions: crouch/burp/throw complete + responsive =='
$env:GENESIS_COOP2 = '1'
$env:GENESIS_RUN_DONE = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '23C,23E'
& $E $U --input-script "$nat\tools\s212-coop2-actions.input" --capture-out "$cap\s212act" --capture-to 8600 --capture-every 8600 > "$cap\s212act.log" 2>&1
Show "$cap\s212act.log" 'COOP2' 8
Check 'coop2-actions-spawned' ([bool](Select-String -Path "$cap\s212act.log" -Pattern '\[COOP2\] obj2 ctx='))
Check 'coop2-actions-crouch' ([bool](Select-String -Path "$cap\s212act.log" -Pattern '\[COOP2-CROUCH\]'))
Check 'coop2-actions-throw-pose' ([bool](Select-String -Path "$cap\s212act.log" -Pattern '\[COOP2-POSE\].*res=0320B0'))
Check 'coop2-actions-throw-responsive' ([bool](Select-String -Path "$cap\s212act.log" -Pattern '\[COOP2-XMOVE\] dir=\+1 from=0098'))
Check 'coop2-actions-ammo-3throws' ([bool](Select-String -Path "$cap\s212act.log" -Pattern 'a=FF023C v=00001D'))
Check 'coop2-actions-burp-drain' ([bool](Select-String -Path "$cap\s212act.log" -Pattern 'pc=00F2C6 a=FF023E'))
Check 'coop2-actions-nohalt' (-not [bool](Select-String -Path "$cap\s212act.log" -Pattern 'HALT st='))
Check 'coop2-actions-done' ([bool](Select-String -Path "$cap\s212act.log" -Pattern 'RUN_DONE frames='))
ClearGenesisEnv

# s218 F-016: coop2 action VARIANTS — crouch-throw pose / idle sway / strong burp /
# fart / strong fart. The s212 stopgaps pointed crouch-throw at the STANDING flick
# chains (ACBE/AC86) and crouch-burp at the regular burp (B264); the charge/hold-
# release variants were idle-redirected. s218 restores the original object-generic
# handlers (C93E/C87E crouch-flick, B38E burp charge, B588 fart charge, C6B4 idle
# fidget via the 034270 trampoline) and adds cave stubs S3/S4/S5 for the release
# handlers that read P1-scoped FF0241 (the stubs read obj2-private FF0243). Probe
# s218-coop2-f016.input: P2 does each variant (P1 idle). KEY: ctx+48 low word
# (FF1BB8) = C93E crouch-flick / C6CA idle fidget / 004280 S3 / 0042E0 S4 / 004320
# S5; FF067A=2 is the strong-release scroll marker (S3/S5 only). Visual feel is
# judged by the f5 user play gate (s132: markers alone don't prove feel).
echo '== s218 F-016: coop2 action variants: crouch-throw/idle/strong-burp/fart/strong-fart =='
$env:GENESIS_COOP2 = '1'
$env:GENESIS_RUN_DONE = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '1BB8,067A,23C'
& $E $U --input-script "$nat\tools\s218-coop2-f016.input" --capture-out "$cap\s218f016" --capture-to 9400 --capture-every 9400 > "$cap\s218f016.log" 2>&1
Show "$cap\s218f016.log" 'COOP2' 8
Check 'coop2-f016-spawned' ([bool](Select-String -Path "$cap\s218f016.log" -Pattern '\[COOP2\] obj2 ctx='))
Check 'coop2-f016-crouch-throw' ([bool](Select-String -Path "$cap\s218f016.log" -Pattern 'a=FF1BB8 v=00C93E'))
Check 'coop2-f016-crouch-throw-ammo' ([bool](Select-String -Path "$cap\s218f016.log" -Pattern 'a=FF023C v=00001F'))
Check 'coop2-f016-idle-fidget' ([bool](Select-String -Path "$cap\s218f016.log" -Pattern 'a=FF1BB8 v=00C6CA'))
Check 'coop2-f016-strong-burp' ([bool](Select-String -Path "$cap\s218f016.log" -Pattern 'a=FF1BB8 v=004280'))
Check 'coop2-f016-fart' ([bool](Select-String -Path "$cap\s218f016.log" -Pattern 'a=FF1BB8 v=0042E0'))
Check 'coop2-f016-strong-fart' ([bool](Select-String -Path "$cap\s218f016.log" -Pattern 'a=FF1BB8 v=004320'))
Check 'coop2-f016-strong-scroll' ([bool](Select-String -Path "$cap\s218f016.log" -Pattern 'pc=034(2A0|32A) a=FF067A v=000002'))
Check 'coop2-f016-nohalt' (-not [bool](Select-String -Path "$cap\s218f016.log" -Pattern 'HALT st='))
Check 'coop2-f016-done' ([bool](Select-String -Path "$cap\s218f016.log" -Pattern 'RUN_DONE frames='))
ClearGenesisEnv

# s220 F-017: SHARED ABILITIES (pepper FF0241 un-privatized) + F-020 fart-fly.
# obj2 reads the SAME shared power-up flag P1 uses (any pickup powers both); the
# s218 release stubs S3/S4/S5 now compare FF0241 (flaming types 0x1E/0x1F). Fart-fly
# gate 009418 (AIRBORNE state) reads shared FF0241: jump (B) + hold C => flight loop
# 009ACE poses BA92/BA20, meter drains 009C5A (copy 031DAC), meter-empty fall CC16
# (restored 00916E). Probe s220-coop2-f017.input stages FF0241=1 (WRITE_RAM8) then
# regression actions + fart-fly. Flaming projectile VISUALS = f5 user play gate.
echo '== s220 F-017: coop2 shared abilities (pepper) + fart-fly =='
$env:GENESIS_COOP2 = '1'
$env:GENESIS_RUN_DONE = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '1BB8,0241,023E,067A,23C'
& $E $U --input-script "$nat\tools\s220-coop2-f017.input" --capture-out "$cap\s220f017" --capture-to 9000 --capture-every 9000 > "$cap\s220f017.log" 2>&1
Show "$cap\s220f017.log" 'COOP2' 8
Check 'coop2-f017-spawned' ([bool](Select-String -Path "$cap\s220f017.log" -Pattern '\[COOP2\] obj2 ctx='))
Check 'coop2-f017-pepper-shared' ([bool](Select-String -Path "$cap\s220f017.log" -Pattern 'WRITE_RAM8.*FF0241'))
Check 'coop2-f017-fart-fly' ([bool](Select-String -Path "$cap\s220f017.log" -Pattern 'a=FF1BB8 v=00BA92'))
Check 'coop2-f017-fart-fly-drain' ([bool](Select-String -Path "$cap\s220f017.log" -Pattern 'pc=031DAC a=FF023E'))
Check 'coop2-f017-fall-pose' ([bool](Select-String -Path "$cap\s220f017.log" -Pattern 'a=FF1BB8 v=00CC16'))
Check 'coop2-f017-strong-burp' ([bool](Select-String -Path "$cap\s220f017.log" -Pattern 'a=FF1BB8 v=004280'))
Check 'coop2-f017-fart' ([bool](Select-String -Path "$cap\s220f017.log" -Pattern 'a=FF1BB8 v=0042E0'))
Check 'coop2-f017-strong-fart' ([bool](Select-String -Path "$cap\s220f017.log" -Pattern 'a=FF1BB8 v=004320'))
Check 'coop2-f017-nohalt' (-not [bool](Select-String -Path "$cap\s220f017.log" -Pattern 'HALT st='))
Check 'coop2-f017-done' ([bool](Select-String -Path "$cap\s220f017.log" -Pattern 'RUN_DONE frames='))
ClearGenesisEnv

# s221 F-017B: SHARED HEALTH (P1 = health avatar). obj2 hittable (spawn gate 1);
# damage to obj2 redirects to the shared P1 pool FF1A3E via hit stubs h1/h2/h3
# (0036BA/F4/744 -> 034368/0343BC/034420) and the in-cut hurt/death guards
# (00A024/00A03A -> hz_a024 034480, 00A0EA/00A156 -> hzd_fatal 0344C0). P1 flinches/
# dies/respawns via the single-player path; obj2 keeps acting (own pool FF1B9E stays 5).
# Bigger co-op start: reinit 007FD8 2->4 (+ install seed), extra-cape 3->5. Probe
# s221-coop2-health.input: deterministic fatal-hazard teleport => hzd_fatal empties the
# shared pool + P1 flinch => P1 death => lives dec => respawn reinit writes 4. The
# enemy-contact hit stubs are capstone-verified + byte-faithful; their feel = f5 play gate.
echo '== s221 F-017B: coop2 shared health (P1 avatar) fatal -> death/respawn =='
$env:GENESIS_COOP2 = '1'
$env:GENESIS_RUN_DONE = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '1A3E,0266,1B9E,022E'
& $E $U --input-script "$nat\tools\s221-coop2-health.input" --capture-out "$cap\s221health" --capture-to 8500 --capture-every 8500 > "$cap\s221health.log" 2>&1
Show "$cap\s221health.log" 'COOP2' 8
Check 'coop2-health-spawned' ([bool](Select-String -Path "$cap\s221health.log" -Pattern '\[COOP2\] obj2 ctx='))
Check 'coop2-health-obj2-health' ([bool](Select-String -Path "$cap\s221health.log" -Pattern 'pc=034106 a=FF1B9E v=000005'))
Check 'coop2-health-fatal-pool' ([bool](Select-String -Path "$cap\s221health.log" -Pattern 'pc=0344C0 a=FF1A3E v=000000'))
Check 'coop2-health-fatal-flinch' ([bool](Select-String -Path "$cap\s221health.log" -Pattern 'pc=0344C8 a=FF0266 v=000001'))
Check 'coop2-health-lives-dec' ([bool](Select-String -Path "$cap\s221health.log" -Pattern 'pc=0035DC a=FF022E'))
Check 'coop2-health-respawn-start4' ([bool](Select-String -Path "$cap\s221health.log" -Pattern 'pc=007FD8 a=FF1A3E v=000004'))
Check 'coop2-health-nohalt' (-not [bool](Select-String -Path "$cap\s221health.log" -Pattern 'HALT st='))
Check 'coop2-health-done' ([bool](Select-String -Path "$cap\s221health.log" -Pattern 'RUN_DONE frames='))
ClearGenesisEnv

echo '== engine co-op ON + P2-only route: P2 edges land in the guest joy block =='
# taps FF0504 (held) / FF050A (prev) / FF050E (rising-edge change). coop-p2.input
# presses RIGHT@400, B@2200, C@2400, DOWN@2600, UP@2800 on P2 only.
Set-Content -Path $ini -Value "[coop]`nmode = 1`n" -Encoding ASCII
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '504,50A,50E'
& $E $U --input-script "$nat\tools\coop-p2.input" --capture-out "$cap\s161p2" --capture-to 3100 --capture-every 3100 > "$cap\s161p2.log" 2>&1
$held = 0
foreach ($v in @('000008','000010','000020','000002','000001')) {
    if (Select-String -Path "$cap\s161p2.log" -Pattern "a=FF0504 v=$v ") { $held++ }
}
"p2-held-masks=$held/5"
$edge = @(Select-String -Path "$cap\s161p2.log" -Pattern 'a=FF050E v=0000(08|10|20|02|01) ').Count
"p2-change-pulses=$edge (expect 5)"
$prev = [bool](Select-String -Path "$cap\s161p2.log" -Pattern 'a=FF050A v=000008 ')
Check 'coop-p2-held' ($held -eq 5)
Check 'coop-p2-change' ($edge -ge 5)
Check 'coop-p2-prev' $prev
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== launcher CO-OP row: COMPANION persists [coop] mode=1 + P2 device=3 =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
# menu idx7 CO-OP; a toggles COMPANION; down to idx8 QUIT; a saves.
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,down,down,down,a,down,a'
RunBounded $E '' "$cap\s161co.log" 30000
Check 'launcher-coop-on-persist' (([bool](Select-String -Path $ini -Pattern 'mode = 1')) -and ((IniSec $ini 'input.p2') -match 'device = 3'))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== launcher CO-OP row: toggling back OFF forces P2 device NONE =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
# idx7 CO-OP; a ON; a OFF; down to idx8 QUIT; a saves.
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,down,down,down,a,a,down,a'
RunBounded $E '' "$cap\s161cf.log" 30000
Check 'launcher-coop-off-persist' (([bool](Select-String -Path $ini -Pattern 'mode = 0')) -and ((IniSec $ini 'input.p2') -match 'device = 0'))
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== launcher CONTROLS P2 page: rebind a P2 key persists to [input.p2] =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
# idx2 CONTROLS; a opens P1 page; right on row0 switches to P2; down x3 to the
# UP button row; a arms rebind; key:44 binds it; b back; down x6 to idx8 QUIT; a.
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,a,right,down,down,down,a,key:44,b,down,down,down,down,down,down,a'
RunBounded $E '' "$cap\s161p2c.log" 30000
Check 'launcher-coop-p2-rebind' ((IniSec $ini 'input.p2') -match 'key\.Up = 44')
Remove-Item $ini -ErrorAction SilentlyContinue
ClearGenesisEnv

echo '== engine GL HD=2 mid-level: VERIFY 0 mismatches =='
Remove-Item Env:SDL_VIDEODRIVER -ErrorAction SilentlyContinue
Remove-Item Env:SDL_RENDER_DRIVER -ErrorAction SilentlyContinue
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
$env:GENESIS_HD_VERIFY_AT = '10000'; $env:GENESIS_HD_CAPTURE = "$cap\s149hd2.png"
& $E $U --capture-out "$cap\s149g2" --capture-to 10000 --capture-every 10000 > "$cap\s149g2.log" 2>&1
Show "$cap\s149g2.log" 'HD_GPU|HD_VERIFY' 4
Check 'hd2-verify-0-mismatches' ([bool](Select-String -Path "$cap\s149g2.log" -Pattern 'mismatches=0'))
Remove-Item $ini -ErrorAction SilentlyContinue
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'
ClearGenesisEnv

echo '== hybrid US f100 OFF + WS on census (bat env, lockstep=boot) =='
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
$env:GENESIS_LOCKSTEP = 'boot'
$env:GENESIS_CYCLE_STATS = '1'
& $HU $U --capture-out "$cap\s149h0" --capture-to 99 --capture-every 99 > "$cap\s149h0.log" 2>&1
Show "$cap\s149h0.log" 'CYC-STATS'
Check 'hybrid-us-census-off' (CensusOk "$cap\s149h0.log" $CENSUS_HYB)
$env:GENESIS_WIDESCREEN = '1'
& $HU $U --capture-out "$cap\s149h1" --capture-to 99 --capture-every 99 > "$cap\s149h1.log" 2>&1
Show "$cap\s149h1.log" 'CYC-STATS|BOOGERMAN-VIDEO'
Check 'hybrid-us-census-ws-on' (CensusOk "$cap\s149h1.log" $CENSUS_HYB)
ClearGenesisEnv

echo '== hybrid EU f2024 OFF + WS on (lockstep=1) =='
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'
$env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
$env:GENESIS_LOCKSTEP = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '286'
& $HE $V --capture-out "$cap\s149h2" --capture-to 2024 --capture-every 2024 > "$cap\s149h2.log" 2>&1
Show "$cap\s149h2.log" 'f=2024' 2
Check 'hybrid-eu-f2024-off' ([bool](Select-String -Path "$cap\s149h2.log" -Pattern 'f=2024 pc=005158'))
$env:GENESIS_WIDESCREEN = '1'
& $HE $V --capture-out "$cap\s149h3" --capture-to 2024 --capture-every 2024 > "$cap\s149h3.log" 2>&1
Show "$cap\s149h3.log" 'f=2024' 2
Check 'hybrid-eu-f2024-ws-on' ([bool](Select-String -Path "$cap\s149h3.log" -Pattern 'f=2024 pc=005158'))
ClearGenesisEnv

echo '== regression summary =='
$fail = @($checks | Where-Object { -not $_.Ok })
"TOTAL $($checks.Count) checks, $($checks.Count - $fail.Count) PASS, $($fail.Count) FAIL"
if ($fail.Count -gt 0) {
    $fail | ForEach-Object { "FAILED: $($_.Name)" }
    exit 1
}
echo 'regression-win: ALL PASS'
exit 0