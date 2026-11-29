# s125: web oracle audio trace + raw stereo sample windows for spectral cosim.
# Same envelope trace as s124-web plus RAWSPAN <lo> <hi> <rate> <b64> dumps
# (Int16 LE stereo @44.1kHz) decoded to raw-web-<lo>-<hi>.bin.
param(
    [int]$Frames = 4000,
    [string]$Tag = 's125w',
    [int]$Budget = 200000,
    [string]$Rom = 'US',
    [string]$Raw = '1500-1530,1940-1990,2090-2150'
)
$ErrorActionPreference = 'Stop'
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$romq = if ($Rom -eq 'US') { '&rom=us' } else { '' }
$rawq = if ($Raw) { '&raw=' + $Raw } else { '' }
$url = "file:///S:/home/dev/boogerman-pc/web/test/audio-trace.html?frames=${Frames}${romq}${rawq}"
$tmp = "$env:TEMP\chrome-s125-$Tag"
$out = "S:\home\dev\boogerman-pc\native\captures-us\$Tag-dom.html"
$argline = "--headless=new --disable-gpu --no-first-run --user-data-dir=`"$tmp`" --virtual-time-budget=$Budget --timeout=300000 --dump-dom `"$url`""
$p = Start-Process -FilePath $chrome -ArgumentList $argline -Wait -PassThru -NoNewWindow -RedirectStandardOutput $out -RedirectStandardError "$env:TEMP\s125-$Tag-err.txt"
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
$spans = [regex]::Matches($dom, 'RAWSPAN (\d+) (\d+) (\d+) ([A-Za-z0-9+/=]{100,})')
foreach ($s in $spans) {
    $g = $s.Groups
    $bin = [Convert]::FromBase64String($g[4].Value)
    $name = "$dir\raw-web-$($g[1].Value)-$($g[2].Value).bin"
    [IO.File]::WriteAllBytes($name, $bin)
    "RAWSPAN $($g[1].Value)-$($g[2].Value) rate=$($g[3].Value) bytes=$($bin.Count) -> $name"
}
if ($Raw -and $spans.Count -eq 0) { 'NO RAWSPAN DUMPS'; exit 1 }