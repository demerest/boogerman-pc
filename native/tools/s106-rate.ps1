# s106: cumulative 0286 iterations vs wall frame, native OBJ-TL vs web sample.
# Locates WHERE the native lead accumulates (early boot burst vs steady drift).
param(
    [string]$NativeTag = 's106us',
    [string]$WebTag = 's106wus',
    [int]$Lo = 0,
    [int]$Hi = 4000,
    [int]$Step = 100
)
$ErrorActionPreference = 'Stop'
$root = 'S:\home\dev\boogerman-pc\native\captures-us'
$nat = @{}
foreach ($ln in [IO.File]::ReadAllLines("$root\$NativeTag\err.log")) {
    $m = [regex]::Match($ln, '\[OBJ-TL\] f=(\d+) pc=([0-9A-Fa-f]+) a=FF([0-9A-Fa-f]+) v=([0-9A-Fa-f]+)')
    if (-not $m.Success) { continue }
    $f = [int]$m.Groups[1].Value
    if ($f -lt $Lo -or $f -gt $Hi) { continue }
    $a = '{0:X4}' -f [Convert]::ToInt32($m.Groups[3].Value, 16)
    if ($a -ne '0286') { continue }
    $nat[$f] = [Convert]::ToInt32($m.Groups[4].Value, 16)
}
$web = @{}
foreach ($ln in [IO.File]::ReadAllLines("$root\$WebTag\trace-web.txt")) {
    $m = [regex]::Match($ln, '^(\d+) ')
    if (-not $m.Success) { continue }
    $f = [int]$m.Groups[1].Value
    if ($f -lt $Lo -or $f -gt $Hi) { continue }
    $k = [regex]::Match($ln, '286=([0-9a-f]+)')
    if ($k.Success) { $web[$f] = [Convert]::ToInt32($k.Groups[1].Value, 16) }
}
"   f | nat286 web286 | delta(nat-web) unwrapped"
$nc = 0; $wc = 0; $np = -1; $wp = -1
for ($f = $Lo; $f -le $Hi; $f++) {
    if ($nat.ContainsKey($f)) { $v = $nat[$f]; if ($np -ge 0) { if ($v -lt $np) { $nc += 65536 }; $nc += ($v - $np) }; $np = $v }
    if ($web.ContainsKey($f)) { $v = $web[$f]; if ($wp -ge 0) { if ($v -lt $wp) { $wc += 65536 }; $wc += ($v - $wp) }; $wp = $v }
    if ($f % $Step -eq 0) {
        $ns = if ($np -ge 0) { '{0:X4}' -f $np } else { '----' }
        $ws = if ($wp -ge 0) { '{0:X4}' -f $wp } else { '----' }
        '{0,5} | {1} {2} | {3,5}' -f $f, $ns, $ws, ($nc - $wc)
    }
}