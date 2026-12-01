# s150: whole-ROM absolute-long operand scan (00FFxxxx references).
# Usage: s150-scan.ps1 [-Addrs 023E,023F,0266,1A3E] [-Tag s150s1] [-Rom US|EU]
param(
    [string]$Addrs = '023E,023F,0266,1A3E,022F',
    [string]$Tag = 's150s1',
    [string]$Rom = 'US'
)
$ErrorActionPreference = 'Stop'
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$url = "file:///S:/home/dev/boogerman-pc/native/tools/s150-scan.html?addrs=$Addrs"
if ($Rom -eq 'EU') { $url += '&rom=eu' }
$tmp = "$env:TEMP\chrome-s150-$Tag"
$out = "S:\home\dev\boogerman-pc\native\captures-us\$Tag-scan.txt"
$argline = "--headless=new --disable-gpu --no-first-run --user-data-dir=`"$tmp`" --virtual-time-budget=20000 --timeout=60000 --dump-dom `"$url`""
$p = Start-Process -FilePath $chrome -ArgumentList $argline -Wait -PassThru -NoNewWindow -RedirectStandardOutput "$env:TEMP\s150-$Tag-dom.html" -RedirectStandardError "$env:TEMP\s150-$Tag-err.txt"
$dom = [IO.File]::ReadAllText("$env:TEMP\s150-$Tag-dom.html")
$m = [regex]::Match($dom, '(?s)<pre id="out">(.*?)</pre>')
if (-not $m.Success -or $m.Groups[1].Value -eq 'waiting') { "NO SCAN"; exit 1 }
$txt = $m.Groups[1].Value -replace '&amp;', '&' -replace '&lt;', '<' -replace '&gt;', '>'
[IO.File]::WriteAllText($out, $txt)
"scan ok lines=" + ($txt.Split("`n").Count) + " -> $out"