# s132: EU black-screen probe — dump the always-on VDP event ring (reg writes,
# control cmds, DMA exec/skip, data writes) via the cmd server at boot and at
# the title window, plus CRAM and the 68K crash_trail (spin-loop locator).
# Bat-equivalent env per region; headless SDL drivers. -Rom US for the control.
param([string]$Rom = 'EU')
$ErrorActionPreference = 'Stop'
$root = 'S:\home\dev\boogerman-pc'
$out = "$root\native\captures-us\s132ev-$Rom"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'; $env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
if ($Rom -eq 'EU') { $env:GENESIS_LOCKSTEP = '1' } else { $env:GENESIS_LOCKSTEP = 'boot' }
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
Remove-Item Env:GENESIS_BOOT_ASSIST -ErrorAction SilentlyContinue
Remove-Item Env:GENESIS_SPLASH_ASSIST -ErrorAction SilentlyContinue
if ($Rom -eq 'EU') {
    $exe = "$root\native\build\Release\BoogermanRecomp_eu.exe"; $rom = "$root\Boogerman (E) [!].gen"
} else {
    $exe = "$root\native\build\Release\BoogermanRecomp_us.exe"; $rom = "$root\Boogerman (U) [!].gen"
}
$p = Start-Process -FilePath $exe -ArgumentList ('"' + $rom + '" --exit-at-frame 4000') -PassThru -NoNewWindow -RedirectStandardError "$out\err.log" -RedirectStandardOutput "$out\out.log"
$c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 4400)
$s = $c.GetStream(); $s.ReadTimeout = 8000; $s.WriteTimeout = 8000
$w = New-Object System.IO.StreamWriter($s); $r = New-Object System.IO.StreamReader($s); $w.AutoFlush = $true
$id = 0
function Query([string]$cmdjson) {
    $script:id++
    $j = $cmdjson -replace '"id":\d+', ('"id":' + $script:id)
    if ($j -notmatch '"id"') { $j = $j -replace '^\{', ('{"id":' + $script:id + ',') }
    $w.WriteLine($j); return $r.ReadLine()
}
function WaitFrame([int]$f, [int]$timeoutMs) {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while ($sw.ElapsedMilliseconds -lt $timeoutMs) {
        $line = Query '{"id":0,"cmd":"frame_info"}'
        if ($line -match '"current_frame":(\d+)') {
            $cur = [int]$Matches[1]
            if ($cur -ge $f) { return $cur }
        }
        Start-Sleep -Milliseconds 400
    }
    return -1
}
try {
    foreach ($f in 40, 160) {
        $cur = WaitFrame $f 120000
        "frame=$cur (target $f)"
        foreach ($k in 1, 4, 7) {
            $line = Query ('{"id":0,"cmd":"vdp_events","count":16384,"kind":' + $k + '}')
            [System.IO.File]::WriteAllText("$out\b$f-kind$k.json", $line)
        }
    }
    $cur = WaitFrame 2300 240000
    "late frame=$cur"
    foreach ($k in 1, 4, 7) {
        $line = Query ('{"id":0,"cmd":"vdp_events","count":16384,"kind":' + $k + '}')
        [System.IO.File]::WriteAllText("$out\late-kind$k.json", $line)
    }
    $line = Query '{"id":0,"cmd":"read_cram"}'
    [System.IO.File]::WriteAllText("$out\late-cram.json", $line)
    $line = Query '{"id":0,"cmd":"crash_trail"}'
    [System.IO.File]::WriteAllText("$out\late-trail.json", $line)
} finally {
    $c.Close()
    if (-not $p.HasExited) { $p.Kill() }
}
"done"
