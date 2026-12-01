# s148 diag: non-capture uncapped run; print cheat seam trace + raw TCP
# read_memory/save_state responses to settle mid-level pinning + slot creation.
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$ini = "$root\native\build\Release\settings.ini"
$slot = "$root\native\build\Release\native_save_1.bin"
Remove-Item $slot -ErrorAction SilentlyContinue
Set-Content -Path $ini -Value "[cheats]`nlives = 1`nhealth = 1`nammo = 1`n" -Encoding ASCII
$env:GENESIS_CHEAT_DBG = '1'
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '23C'
$a = '"'+$U+'" --port 4400 --exit-at-frame 7000 --input-script "'+$root+'\native\tools\replay-best.input"'
$p = Start-Process -FilePath $E -ArgumentList $a -PassThru -NoNewWindow -RedirectStandardError "$cap\s148dg.log" -RedirectStandardOutput "$cap\s148dg.out"
for ($i = 0; $i -lt 40; $i++) {
    Start-Sleep -Milliseconds 300
    if ($p.HasExited) { break }
    try {
        $c = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 4400)
        $s = $c.GetStream(); $s.ReadTimeout = 3000; $s.WriteTimeout = 3000
        $w = New-Object System.IO.StreamWriter($s); $r = New-Object System.IO.StreamReader($s); $w.AutoFlush = $true
        for ($k = 0; $k -lt 700; $k++) {
            $w.WriteLine('{"id":1,"cmd":"read_memory","addr":"FF0244","size":2}')
            $m = $r.ReadLine()
            if ($k -eq 20) { "raw-read: $m" }
            if ($m -match '"hex":"0010"') {
                $w.WriteLine('{"id":2,"cmd":"save_state","path":"native_save_1.bin"}')
                "raw-save: $($r.ReadLine())"
                break
            }
            Start-Sleep -Milliseconds 100
        }
        $c.Close(); break
    } catch { }
}
if (-not $p.HasExited) { $p.WaitForExit(60000) | Out-Null }
if (-not $p.HasExited) { $p.Kill() }
Remove-Item Env:GENESIS_CHEAT_DBG; Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item $ini -ErrorAction SilentlyContinue
"slot-exists=$(Test-Path $slot)"
Select-String -Path "$cap\s148dg.log" -Pattern 'CHEAT-DBG' | Select-Object -Last 8 | ForEach-Object { $_.Line }
echo '== diag done =='
