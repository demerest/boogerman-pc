# s132: sample native EU 68K registers at the title window (A7 stack probe).
param([int]$Frame = 2050, [string]$Rom = 'EU')
$ErrorActionPreference = 'Stop'
$root = 'S:\home\dev\boogerman-pc'
$out = "$root\native\captures-us\s132regs-$Rom"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'; $env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_Z80_FULL_SYNC = '1'
if ($Rom -eq 'EU') { $env:GENESIS_LOCKSTEP = '1' } else { $env:GENESIS_LOCKSTEP = 'boot' }
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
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
    $w.WriteLine($j); return $r.ReadLine()
}
try {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while ($sw.ElapsedMilliseconds -lt 240000) {
        $line = Query '{"id":0,"cmd":"frame_info"}'
        if ($line -match '"current_frame":(\d+)' -and [int]$Matches[1] -ge $Frame) { break }
        Start-Sleep -Milliseconds 400
    }
    $line = Query '{"id":0,"cmd":"get_registers"}'
    [System.IO.File]::WriteAllText("$out\regs.json", $line)
    $line
} finally {
    $c.Close()
    if (-not $p.HasExited) { $p.Kill() }
}
