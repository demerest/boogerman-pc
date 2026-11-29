# s126: M3 RAM map — player_object / level_modes / plc_pending identification.
# Inputs: native DUMP_RAM snapshots (s126n, guest byte order), web oracle bins
# (s78w1 US field / s99w1 EU attract, byte-swapped to guest order by s73/s99),
# US ROM tables 006EFE (mode->head) and 09CBC4 (mode->config ptr).
param(
    [string]$SnapDir = 'S:\home\dev\boogerman-pc\native\captures-us\s126n',
    [string]$WebField = 'S:\home\dev\boogerman-pc\native\captures-us\s78w2\web.bin',
    [string]$WebEu = 'S:\home\dev\boogerman-pc\native\captures-us\s99w1\web.bin',
    [string]$Rom = 'S:\home\dev\boogerman-pc\Boogerman (U) [!].gen'
)
$ErrorActionPreference = 'Stop'
$rb = [IO.File]::ReadAllBytes($Rom)
# PS -shl keeps the LEFT operand type: [byte] -shl 8 wraps to 0. Cast first.
function RomW($a) { return ([int]$rb[$a] -shl 8) -bor [int]$rb[$a + 1] }
function RomL($a) { return ([int]$rb[$a] -shl 24) -bor ([int]$rb[$a + 1] -shl 16) -bor ([int]$rb[$a + 2] -shl 8) -bor [int]$rb[$a + 3] }

'== ROM mode dispatch 006EFE[mode*2] = config index N; 09CBC4[N*4] = cfg ROM ptr =='
for ($m = 0; $m -le 0x40; $m += 2) {
    $n = RomW (0x6EFE + $m * 2)
    $p = (RomL (0x9CBC4 + $n * 4)) -band 0x00FFFFFF
    if ($n -ne 0 -or $p -ne 0) { 'mode={0:X2} idx={1:X4} cfg={2:X6}' -f $m, $n, $p }
}

$snaps = @('attract', 'title', 'mode3', 'field', 'walk', 'preflush', 'sewers', 'sewers2', 'preexit', 'back')
$bins = @{}
foreach ($s in $snaps) {
    $p = "$SnapDir\snap-$s.bin"
    if (Test-Path $p) { $bins[$s] = [IO.File]::ReadAllBytes($p) } else { "MISSING $p" }
}
function W($b, $a) { $o = $a -band 0xFFFF; return ([int]$b[$o] -shl 8) -bor [int]$b[$o + 1] }
function B($b, $a) { return $b[$a -band 0xFFFF] }
function L($b, $a) { $o = $a -band 0xFFFF; return ([int]$b[$o] -shl 24) -bor ([int]$b[$o + 1] -shl 16) -bor ([int]$b[$o + 2] -shl 8) -bor [int]$b[$o + 3] }

foreach ($s in $snaps) {
    if (-not $bins.ContainsKey($s)) { continue }
    $b = $bins[$s]
    ''
    "== snap-$s : mode={0:X4} staged={1:X4} pend={2:X4} lvl={3:X4} lives={4:X2} next={5:X4} hdr={6:X2} flushsrc={7:X4} ==" -f `
        (W $b 0x244), (W $b 0x254), (W $b 0x252), (W $b 0x258), (B $b 0x22E), (W $b 0xA62), (B $b 0xA65), (W $b 0xA98)
    'config FF0A50..FF0A9F:'
    for ($o = 0xA50; $o -le 0xA90; $o += 16) {
        $row = ''
        for ($i = 0; $i -lt 16; $i++) { $row += '{0:X2} ' -f $b[$o + $i] }
        '{0:X4}: {1}' -f $o, $row
    }
    'logic chain (base flags prio slot type Xworld Yworld):'
    $a = 0x1A0E; $n = 0
    while ($a -lt 0x220E -and $n -lt 24) {
        $fl = W $b $a
        '{0:X4} fl={1:X4} pr={2:X4} slot={3:X4} type={4:X4} X={5:X4} Y={6:X4}' -f `
            $a, $fl, (W $b ($a + 2)), (W $b ($a + 12)), (W $b ($a + 46)), (W $b ($a + 22)), (W $b ($a + 24))
        $nx = $fl -band 0x7FFF
        if ($nx -le 0) { break }
        $a += $nx; $n++
    }
    $slot = W $b 0x1A1A
    if ($slot -ne 0xFF) {
        $re = 0xAAA + 14 * $slot
        'player render entry FF{0:X4} (slot {1:X4}):' -f $re, $slot
        $row = ''
        for ($i = 0; $i -lt 14; $i++) { $row += '{0:X2} ' -f $b[$re + $i] }
        $row
    } else { 'player render slot = FF sentinel (own sprite uploader, not in FF0AAA table)' }
    'hit-target table FF225A words[0..7] (ctx offsets, base FF1A00 added at 003756):'
    $row = ''
    for ($i = 0; $i -lt 8; $i++) { $row += '{0:X4} ' -f (W $b (0x225A + $i * 2)) }
    $row
}

function DiffRegion($nb, $wb, $lo, $hi, $label) {
    $d = @()
    for ($a = $lo; $a -lt $hi; $a += 2) {
        $x = W $nb $a; $y = W $wb $a
        if ($x -ne $y) { $d += ('{0:X4}:n={1:X4}/w={2:X4}' -f $a, $x, $y) }
    }
    "$label diffs=$($d.Count): " + ($d -join ' ')
}
''
'== web-US field (s78w2) vs native snap-field / snap-walk =='
if ($bins.ContainsKey('field') -and (Test-Path $WebField)) {
    $wb = [IO.File]::ReadAllBytes($WebField)
    'web mode={0:X4} lvl={1:X4} next={2:X4} hdr={3:X2} flushsrc={4:X4}' -f (W $wb 0x244), (W $wb 0x258), (W $wb 0xA62), (B $wb 0xA65), (W $wb 0xA98)
    DiffRegion $bins['field'] $wb 0xA50 0xAA0 'config@field'
    DiffRegion $bins['walk'] $wb 0xA50 0xAA0 'config@walk'
    DiffRegion $bins['walk'] $wb 0x1A0E 0x1A70 'playerctx@walk'
    DiffRegion $bins['walk'] $wb 0x225A 0x229A 'ptrtable@walk'
    $slot = W $bins['walk'] 0x1A1A
    if ($slot -ne 0xFF) {
        DiffRegion $bins['walk'] $wb (0xAAA + 14 * $slot) (0xAAA + 14 * $slot + 14) 'render@walk'
    }
    DiffRegion $bins['walk'] $wb 0xAAA 0xB40 'rendertable@walk'
}
''
'== web-EU attract (s99w1) vs native snap-title (US mode-34 config) =='
if ($bins.ContainsKey('title') -and (Test-Path $WebEu)) {
    $wb = [IO.File]::ReadAllBytes($WebEu)
    'web mode={0:X4} next={1:X4} hdr={2:X2} flushsrc={3:X4}' -f (W $wb 0x244), (W $wb 0xA62), (B $wb 0xA65), (W $wb 0xA98)
    DiffRegion $bins['title'] $wb 0xA50 0xAA0 'config@title'
}
''
'== level-transition config diffs (native) =='
if ($bins.ContainsKey('preflush') -and $bins.ContainsKey('sewers')) {
    DiffRegion $bins['preflush'] $bins['sewers'] 0xA50 0xAA0 'preflush->sewers'
}
if ($bins.ContainsKey('preexit') -and $bins.ContainsKey('back')) {
    DiffRegion $bins['preexit'] $bins['back'] 0xA50 0xAA0 'preexit->back'
}
if ($bins.ContainsKey('field') -and $bins.ContainsKey('preflush')) {
    DiffRegion $bins['field'] $bins['preflush'] 0xA50 0xAA0 'field->preflush'
}