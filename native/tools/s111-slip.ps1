# s111: 0286 tick-interval census (main-loop phase slips). Web samples per
# frame; native OBJ-TL pc=0007E6 stores. A 3+ frame gap between +1 ticks =
# a slipped iteration (oracle loses one; rigid native never does).
param(
    [string]$Tag = 's111e0',
    [switch]$Web,
    [int]$From = 1850,
    [int]$To = 2799,
    [string]$Word = '286',
    [string]$Pc = '0007E6'
)
$ErrorActionPreference = 'Stop'
$dir = "S:\home\dev\boogerman-pc\native\captures-us\$Tag"
$ticks = New-Object System.Collections.Generic.List[int]
if ($Web) {
    $lines = [IO.File]::ReadAllLines("$dir\trace-web.txt")
    $prev = -1
    foreach ($ln in $lines) {
        $mf = [regex]::Match($ln, '^(\d+) ')
        $m = [regex]::Match($ln, "$Word=([0-9A-Fa-f]+)")
        if (-not $mf.Success -or -not $m.Success) { continue }
        $f = [int]$mf.Groups[1].Value; $v = [Convert]::ToInt32($m.Groups[1].Value, 16)
        if ($f -lt $From -or $f -gt $To) { $prev = $v; continue }
        if ($prev -ge 0 -and $v -eq $prev + 1) { $ticks.Add($f) }
        if ($prev -ge 0 -and $v -eq $prev + 2) { $ticks.Add($f); $ticks.Add($f) }
        $prev = $v
    }
} else {
    $lines = [IO.File]::ReadAllLines("$dir\err.log")
    $prev = -1
    foreach ($ln in $lines) {
        $pcpat = if ($Pc -eq 'ANY') { '\w+' } else { $Pc }
        $m = [regex]::Match($ln, "^\[OBJ-TL\] f=(\d+) pc=$pcpat a=FF0$Word v=([0-9A-Fa-f]+)")
        if (-not $m.Success) { continue }
        $f = [int]$m.Groups[1].Value; $v = [Convert]::ToInt32($m.Groups[2].Value, 16)
        if ($f -lt $From -or $f -gt $To) { $prev = $v; continue }
        if ($prev -ge 0 -and $v -eq $prev + 1) { $ticks.Add($f) }
        $prev = $v
    }
}
$hist = @{}
$slips = New-Object System.Collections.Generic.List[string]
for ($i = 1; $i -lt $ticks.Count; $i++) {
    $d = $ticks[$i] - $ticks[$i - 1]
    if ($hist.ContainsKey($d)) { $hist[$d]++ } else { $hist[$d] = 1 }
    if ($d -ge 3 -and $slips.Count -lt 24) { $slips.Add("$($ticks[$i-1])->$($ticks[$i]) (gap $d)") }
}
"tag=$Tag web=$Web ticks=$($ticks.Count) first=$($ticks[0]) last=$($ticks[$ticks.Count-1])"
"interval histogram (frames between +1 ticks):"
foreach ($k in ($hist.Keys | Sort-Object)) { "  gap $k : $($hist[$k])" }
"slips (gap>=3): " + ($slips -join ', ')