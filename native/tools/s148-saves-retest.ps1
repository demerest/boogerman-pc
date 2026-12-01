# s148 saves re-test: create a gameplay slot over ONE persistent TCP connection
# (the cmd server accepts a single client; open/close polling starved it), then
# launcher SAVES UI (USED+date+preview), load+play boot-state handoff, delete.
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$ini = "$root\native\build\Release\settings.ini"
$slot = "$root\native\build\Release\native_save_1.bin"
Remove-Item $ini -ErrorAction SilentlyContinue
Remove-Item $slot -ErrorAction SilentlyContinue
Remove-Item "$slot.thumb" -ErrorAction SilentlyContinue

echo '== create gameplay slot via persistent TCP =='
$a = '"'+$U+'" --port 4400 --input-script "'+$root+'\native\tools\replay-best.input" --capture-out "'+$cap+'\s148sv2" --capture-to 6000 --capture-every 6000'
$p = Start-Process -FilePath $E -ArgumentList $a -PassThru -NoNewWindow -RedirectStandardError "$cap\s148sv2.log" -RedirectStandardOutput "$cap\s148sv2.out"
$ok = $false
for ($i = 0; $i -lt 40 -and -not $ok; $i++) {
    Start-Sleep -Milliseconds 300
    if ($p.HasExited) { break }
    try {
        $c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 4400)
        $s = $c.GetStream(); $s.ReadTimeout = 4000; $s.WriteTimeout = 4000
        $w = New-Object System.IO.StreamWriter($s); $r = New-Object System.IO.StreamReader($s); $w.AutoFlush = $true
        for ($k = 0; $k -lt 120; $k++) {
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
if (-not $ok) { 'tcp save failed' }
if (-not $p.HasExited) { $p.WaitForExit(30000) | Out-Null }
if (-not $p.HasExited) { $p.Kill() }
"slot-exists=$(Test-Path $slot)"

echo '== launcher SAVES UI shot (USED + date + preview) =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_SHOT = "$cap\s148ui2"
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,b,down,down,a'
& $E > "$cap\s148ui2.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_SHOT; Remove-Item Env:GENESIS_LAUNCHER_EVENTS

echo '== launcher SAVES load+play: boot-state handoff =='
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,a'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244'
& $E --capture-out "$cap\s148ld2" --capture-to 200 --capture-every 200 > "$cap\s148ld2.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_EVENTS; Remove-Item Env:GENESIS_LAUNCHER_TEST_ROM
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Select-String -Path "$cap\s148ld2.log" -Pattern 'boot state|OBJ-TL' | Select-Object -First 6 | ForEach-Object { $_.Line }

echo '== launcher SAVES delete (x twice) =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,x,x,b,down,down,a'
& $E > "$cap\s148dl2.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_EVENTS; Remove-Item Env:GENESIS_LAUNCHER_TEST_ROM
"slot-after-delete=$(Test-Path $slot) (expect False)"
Remove-Item $ini -ErrorAction SilentlyContinue
echo '== s148 saves retest done =='
