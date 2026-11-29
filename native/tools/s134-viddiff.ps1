# s134: diff a native 320x224 screenshot against a web ram-shot.html VID map
# (40x28 luminance blocks, same thresholds as the harness). Phase-matched
# comparisons only: native WAIT_RAM16_GE 0288 vs web ?stop=<same hex>.
param(
    [Parameter(Mandatory=$true)][string]$WebDom,
    [Parameter(Mandatory=$true)][string]$NativePng,
    [switch]$ShowMaps
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$d = [IO.File]::ReadAllText($WebDom)
$m = [regex]::Match($d, '<div id="out">SHOTDONE ([^<]*)')
if (-not $m.Success) { "NO SHOTDONE in $WebDom"; exit 1 }
$s = $m.Groups[1].Value
$j = $s.IndexOf(' VID ')
if ($j -lt 0) { "NO VID in out div"; exit 1 }
$wv = $s.Substring($j + 5).TrimEnd('/')
$wa = $wv -split '/'
$img = [System.Drawing.Bitmap]::new($NativePng)
$na = @()
for ($by = 0; $by -lt 28; $by++) {
    $row = ''
    for ($bx = 0; $bx -lt 40; $bx++) {
        $p = $img.GetPixel($bx * 8 + 4, $by * 8 + 4)
        $l = ($p.R + $p.G + $p.B) / 3
        $row += $(if ($l -lt 24) { '.' } elseif ($l -lt 80) { ':' } elseif ($l -lt 160) { '+' } else { '#' })
    }
    $na += $row
}
if ($ShowMaps) {
    "WEB:"; $wa | ForEach-Object { $_ }
    "NATIVE:"; $na | ForEach-Object { $_ }
}
$nd = 0
for ($y = 0; $y -lt 28; $y++) {
    $line = ''
    for ($x = 0; $x -lt 40; $x++) {
        if ($wa[$y][$x] -eq $na[$y][$x]) { $line += ' ' } else { $line += 'X'; $nd++ }
    }
    if ($line -match 'X') { 'y{0:D2} {1}' -f $y, $line }
}
"diff_blocks=$nd/1120"