# s124: web oracle per-frame audio envelope trace (cosim vs native AUD-TL).
param(
    [int]$Frames = 4000,
    [string]$Tag = 's124w',
    [int]$Budget = 200000,
    [string]$Rom = 'US'
)
$ErrorActionPreference = 'Stop'
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$romq = if ($Rom -eq 'US') { '&rom=us' } else { '' }
$url = "file:///S:/home/dev/boogerman-pc/web/test/audio-trace.html?frames=${Frames}${romq}"
$tmp = "$env:TEMP\chrome-s124-$Tag"
$out = "S:\home\dev\boogerman-pc\native\captures-us\$Tag-dom.html"
$argline = "--headless=new --disable-gpu --no-first-run --user-data-dir=`"$tmp`" --virtual-time-budget=$Budget --timeout=300000 --dump-dom `"$url`""
$p = Start-Process -FilePath $chrome -ArgumentList $argline -Wait -PassThru -NoNewWindow -RedirectStandardOutput $out -RedirectStandardError "$env:TEMP\s124-$Tag-err.txt"
$dom = [IO.File]::ReadAllText($out)
$m = [regex]::Match($dom, 'AUDIODUMP ([A-Za-z0-9+/=]{100,})')
if (-not $m.Success) { "NO AUDIODUMP: " + ([regex]::Match($dom, '<div id="out">([^<]*)').Groups[1].Value); exit 1 }
$txt = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($m.Groups[1].Value))
$dir = "S:\home\dev\boogerman-pc\native\captures-us\$Tag"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
[IO.File]::WriteAllText("$dir\trace-web-audio.txt", $txt)
$ls = $txt -split "`n"
"trace-web-audio.txt lines=$($ls.Count)"
"first: " + $ls[0]
"last:  " + $ls[$ls.Count - 1]