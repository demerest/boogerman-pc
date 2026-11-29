# s124: phase-aligned audio envelope cosim (native AUD-TL vs web audio-trace).
# Native commit anchor = OBJ-TL attract store (pc 01562E, a=FF0244 v=000034);
# web commit = first anchor word 0034. Envelopes normalized per side (different
# PSG/FM cores + mix scaling => compare structure/timing, not absolute gain).
param(
    [string]$NativeLog = 'S:\home\dev\boogerman-pc\native\captures-us\s124a\err.log',
    [string]$WebLog = 'S:\home\dev\boogerman-pc\native\captures-us\s124w\trace-web-audio.txt',
    [int]$DemoSpan = 2000,
    [switch]$BootAlign
)
$ErrorActionPreference = 'Stop'
$nat = @{}
Select-String -Path $NativeLog -Pattern '\[AUD-TL\] f=(\d+) n=(\d+) rms=(\d+) peak=(\d+)' | ForEach-Object {
    $g = $_.Matches[0].Groups
    $nat[[int]$g[1].Value] = [double]$g[3].Value
}
$web = @{}; $webCommit = -1
Get-Content $WebLog | ForEach-Object {
    if ($_ -match '^(\d+) (\d+) (\d+) (\d+) 244=([0-9a-f]+)') {
        $f = [int]$Matches[1]
        $web[$f] = [double]$Matches[3]
        if ($webCommit -lt 0 -and $Matches[5] -eq '0034') { $webCommit = $f }
    }
}
$natCommit = -1
Select-String -Path $NativeLog -Pattern '\[OBJ-TL\] f=(\d+) pc=01562E a=FF0244 v=000034' | ForEach-Object {
    if ($natCommit -lt 0) { $natCommit = [int]$_.Matches[0].Groups[1].Value }
}
"native frames=$($nat.Count) commit=$natCommit ; web frames=$($web.Count) commit=$webCommit"
if ($natCommit -lt 0 -or $webCommit -lt 0) { 'MISSING COMMIT ANCHOR'; exit 1 }

function Norm($map, $commit, $lo, $hi) {
    $vals = @()
    for ($p = $lo; $p -lt $hi; $p++) { $v = $map[$commit + $p]; if ($v -gt 0) { $vals += $v } }
    if (-not $vals.Count) { return @{}, 1 }
    $sorted = $vals | Sort-Object
    $scale = $sorted[[int](0.9 * ($sorted.Count - 1))]
    if ($scale -le 0) { $scale = 1 }
    $out = @{}
    for ($p = $lo; $p -lt $hi; $p++) { $out[$p] = $map[$commit + $p] / $scale }
    return $out, $scale
}
function Stats($a, $b, $lo, $hi) {
    $n = 0; $sa = 0; $sb = 0; $sab = 0; $saa = 0; $sbb = 0; $diff = 0; $sil = 0
    for ($p = $lo; $p -lt $hi; $p++) {
        $x = $a[$p]; $y = $b[$p]
        if ($null -eq $x -or $null -eq $y) { continue }
        $n++; $sa += $x; $sb += $y; $sab += $x * $y; $saa += $x * $x; $sbb += $y * $y
        $diff += [Math]::Abs($x - $y)
        if (($x -lt 0.02 -and $y -gt 0.10) -or ($y -lt 0.02 -and $x -gt 0.10)) { $sil++ }
    }
    $cov = $sab / $n - ($sa / $n) * ($sb / $n)
    $va = $saa / $n - ($sa / $n) * ($sa / $n); $vb = $sbb / $n - ($sb / $n) * ($sb / $n)
    $corr = if ($va -gt 0 -and $vb -gt 0) { $cov / [Math]::Sqrt($va * $vb) } else { 0 }
    "n=$n corr={0:F3} meanAbsDiff={1:F3} silenceMismatch=$sil" -f $corr, ($diff / $n), $sil
}
function Onsets($m, $lo, $hi) {
    $res = @(); $below = 0
    for ($p = $lo; $p -lt $hi; $p++) {
        $v = $m[$p]
        if ($null -eq $v) { continue }
        if ($v -lt 0.05) { $below++ } else {
            if ($v -gt 0.15 -and $below -ge 3) { $res += $p }
            $below = 0
        }
    }
    return $res
}

$nc = $natCommit; $wc = $webCommit
if ($BootAlign) { $nc = 0; $wc = 0 }
$bootLo = -[Math]::Min($nc, $wc)
$na, $ns = Norm $nat $nc $bootLo $DemoSpan
$wa, $ws = Norm $web $wc $bootLo $DemoSpan
"scale native=$ns web=$ws (90th pct of active rms) align=$(if ($BootAlign) { 'boot' } else { 'commit' })"
if ($bootLo -lt 0) {
    'BOOT phase [' + $bootLo + ',0):'
    Stats $na $wa $bootLo 0
}
'DEMO phase [0,' + $DemoSpan + '):'
Stats $na $wa 0 $DemoSpan
$no = Onsets $na 0 $DemoSpan
$wo = Onsets $wa 0 $DemoSpan
'native onsets (phase): ' + (($no | Select-Object -First 40) -join ',')
'web    onsets (phase): ' + (($wo | Select-Object -First 40) -join ',')
$common = @($no | Where-Object { $wo -contains $_ })
"onsets native=$($no.Count) web=$($wo.Count) exact-phase-common=$($common.Count)"