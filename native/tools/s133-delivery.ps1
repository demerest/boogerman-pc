# s133: EU audio-interruption probe. Runs the attract loop in REALTIME (real
# SDL audio, no --capture-*/--turbo) so the DRC bridge's always-on depth ring
# records per-flush ring fill (ms). A PAL sample-count deficit shows as the
# fill collapsing repeatedly (servo clamp +/-0.5% cannot absorb it -> stretch
# concealment = the heard stutter). Dumps the ring mid-run via cmd server.
param([string]$Rom = 'EU', [int]$AtFrame = 900, [string]$Tag = '')
$ErrorActionPreference = 'Stop'
$root = 'S:\home\dev\boogerman-pc'
if (-not $Tag) { $Tag = "s133dl-$Rom" }
$out = "$root\native\captures-us\$Tag"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$env:GENESIS_Z80_NO_BUS_HALT = '1'
$env:GENESIS_Z80_FULL_SYNC = '1'
$env:GENESIS_WATCHDOG_INSN = '400000000'; $env:GENESIS_WATCHDOG_BUS = '100000000'
$env:GENESIS_AUDIO_BUFFER_TRACE = '1'
if ($Rom -eq 'EU') { $env:GENESIS_LOCKSTEP = '1' } else { $env:GENESIS_LOCKSTEP = 'boot' }
Remove-Item Env:GENESIS_BOOT_ASSIST -ErrorAction SilentlyContinue
Remove-Item Env:GENESIS_SPLASH_ASSIST -ErrorAction SilentlyContinue
Remove-Item Env:SDL_VIDEODRIVER -ErrorAction SilentlyContinue
Remove-Item Env:SDL_AUDIODRIVER -ErrorAction SilentlyContinue
if ($Rom -eq 'EU') {
    $exe = "$root\native\build\Release\BoogermanRecomp_eu.exe"; $rom = "$root\Boogerman (E) [!].gen"
} else {
    $exe = "$root\native\build\Release\BoogermanRecomp_us.exe"; $rom = "$root\Boogerman (U) [!].gen"
}
$p = Start-Process -FilePath $exe -ArgumentList ('"' + $rom + '" --input-script "' + $root + '\native\tools\s133-wait.input"') -PassThru -NoNewWindow -RedirectStandardError "$out\err.log" -RedirectStandardOutput "$out\out.log"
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
try {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $cur = -1
    while ($sw.ElapsedMilliseconds -lt 120000) {
        $line = Query '{"id":0,"cmd":"frame_info"}'
        if ($line -match '"current_frame":(\d+)') { $cur = [int]$Matches[1]; if ($cur -ge $AtFrame) { break } }
        Start-Sleep -Milliseconds 300
    }
    "frame=$cur (target $AtFrame)"
    $line = Query ('{"id":0,"cmd":"audio_delivery_dump","path":"' + ($out -replace '\\', '/') + '/ring.txt"}')
    $line
    $line = Query '{"id":0,"cmd":"audio_stats"}'
    [System.IO.File]::WriteAllText("$out\audio_stats.json", $line)
} finally {
    $c.Close()
    if (-not $p.HasExited) { $p.WaitForExit(20000) | Out-Null; if (-not $p.HasExited) { $p.Kill() } }
}
$depth = Select-String -Path "$out\ring.txt" -Pattern '^DEPTH frame=(\d+) queued=(\d+) dt_us=(\d+)' | ForEach-Object {
    $g = $_.Matches[0].Groups; [pscustomobject]@{ f = [int]$g[1].Value; ms = [int]$g[2].Value; dt = [int]$g[3].Value }
}
$ms = $depth.ms | Sort-Object
$low = @($depth | Where-Object { $_.ms -lt 12 })
"depth n=$($depth.Count) fill_ms[min/med/max]=$($ms[0])/$($ms[[int]($ms.Count / 2)])/$($ms[-1]) low(<12ms)=$($low.Count)"
"done"
