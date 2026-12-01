# s148 saves UI: create slot (paced, long TCP window), launcher SAVES shot,
# load+play boot-state handoff, delete.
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

echo '== create slot (paced 8000, long TCP window) =='
$a = '"'+$U+'" --port 4400 --exit-at-frame 8000 --input-script "'+$root+'\native\tools\replay-best.input"'
$p = Start-Process -FilePath $E -ArgumentList $a -PassThru -NoNewWindow -RedirectStandardError "$cap\s148su.log" -RedirectStandardOutput "$cap\s148su.out"
$ok = $false
for ($i = 0; $i -lt 20 -and -not $ok; $i++) {
    Start-Sleep -Milliseconds 300
    if ($p.HasExited) { break }
    try {
        $c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 4400)
        $s = $c.GetStream(); $s.ReadTimeout = 3000; $s.WriteTimeout = 3000
        $w = New-Object System.IO.StreamWriter($s); $r = New-Object System.IO.StreamReader($s); $w.AutoFlush = $true
        for ($k = 0; $k -lt 1200; $k++) {
            $w.WriteLine('{"id":1,"cmd":"read_memory","addr":"FF0244","size":2}')
            $m = $r.ReadLine()
            if ($m -match '"hex":"0010"') {
                $w.WriteLine('{"id":2,"cmd":"save_state","path":"native_save_1.bin"}')
                $r.ReadLine() | Out-Null
                $ok = $true; break
            }
            Start-Sleep -Milliseconds 100
        }
        $c.Close()
    } catch { }
}
if (-not $p.HasExited) { $p.WaitForExit(60000) | Out-Null }
if (-not $p.HasExited) { $p.Kill() }
"slot-exists=$(Test-Path $slot)"

echo '== launcher SAVES UI shot =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_SHOT = "$cap\s148ui3"
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,b,down,down,a'
& $E > "$cap\s148ui3.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_SHOT; Remove-Item Env:GENESIS_LAUNCHER_EVENTS

echo '== launcher SAVES load+play boot-state =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,a'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244'
& $E --capture-out "$cap\s148ld3" --capture-to 200 --capture-every 200 > "$cap\s148ld3.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_EVENTS; Remove-Item Env:GENESIS_LAUNCHER_TEST_ROM
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Select-String -Path "$cap\s148ld3.log" -Pattern 'boot state|OBJ-TL' | Select-Object -First 5 | ForEach-Object { $_.Line }

echo '== launcher SAVES delete =='
$env:GENESIS_LAUNCHER_TEST_ROM = $U
$env:GENESIS_LAUNCHER_EVENTS = 'down,down,down,down,a,x,x,b,down,down,a'
& $E > "$cap\s148dl3.log" 2>&1
Remove-Item Env:GENESIS_LAUNCHER_EVENTS; Remove-Item Env:GENESIS_LAUNCHER_TEST_ROM
"slot-after-delete=$(Test-Path $slot) (expect False)"
Remove-Item $ini -ErrorAction SilentlyContinue
echo '== saves ui done =='
