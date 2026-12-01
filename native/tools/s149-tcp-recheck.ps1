# s149: targeted recheck of the canonical battery's TCP-save section after
# the debug.ini-management fix (Win run3 22/22 used the pre-existing
# debug.ini; this proves the self-contained code path + restore logic).
$ErrorActionPreference = 'Continue'
$nat  = Split-Path $PSScriptRoot -Parent
$root = Split-Path $nat -Parent
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E   = "$nat\build\Release\BoogermanEngine.exe"
$U   = "$root\Boogerman (U) [!].gen"
$cap = "$nat\captures-us"
$inp = "$nat\tools\replay-best.input"
$slot = "$nat\build\Release\native_save_1.bin"
$dbgini = "$nat\build\Release\debug.ini"
Remove-Item $slot -ErrorAction SilentlyContinue
Remove-Item "$slot.thumb" -ErrorAction SilentlyContinue

$dbgExisted = Test-Path $dbgini
$dbgOld = $null
if ($dbgExisted) { $dbgOld = Get-Content $dbgini -Raw }
Set-Content -Path $dbgini -Value "port=4400`n" -Encoding ASCII
$a = '"'+$U+'" --port 4400 --input-script "'+$inp+'" --capture-out "'+$cap+'\s149sv2" --capture-to 10000 --capture-every 10000'
$p = Start-Process -FilePath $E -ArgumentList $a -PassThru -NoNewWindow -RedirectStandardError "$cap\s149sv2.log" -RedirectStandardOutput "$cap\s149sv2.out"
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
"slot-exists=$(Test-Path $slot) (expect True)"
$dbgNow = if (Test-Path $dbgini) { (Get-Content $dbgini -Raw).Trim() } else { '<absent>' }
"debug.ini-after=$dbgNow (expect port=4400, restored)"
Remove-Item $slot -ErrorAction SilentlyContinue
Remove-Item "$slot.thumb" -ErrorAction SilentlyContinue
if ($ok -and $dbgNow -eq 'port=4400') { 'TCP RECHECK PASS' } else { 'TCP RECHECK FAIL' }