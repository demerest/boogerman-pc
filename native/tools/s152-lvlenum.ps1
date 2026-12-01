# s152 M7c: enumerate the 25 password-table mode words (ROM 005EC4, 10-byte
# entries: 4 icon words + mode word). For each, replicate the password-match
# success state (guest 015EC4-015F24) at the interactive title on a FRESH boot
# (LOAD_STATE shifts the commit phase - refuted) and capture gameplay so the
# world/level can be named. Session probe (RE evidence), not a parity route.
# Usage: s152-lvlenum.ps1 [-From 0] [-To 24]   (inclusive indices)
param([int]$From = 0, [int]$To = 24)
$ErrorActionPreference = 'Continue'
$nat  = Split-Path $PSScriptRoot -Parent
$root = Split-Path $nat -Parent
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$env:GENESIS_REPLAY_RECORD = '0'   # concurrent batches: no shared replay-file contention
$E = "$nat\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$out = "$nat\captures-us\s152cards"
New-Item -ItemType Directory -Force -Path $out | Out-Null
# mode words in password-table order (entry 0..24)
$modes = @('1B','1C','1D','1E','07','10','11','12','13','06','0B','0C','0D','0E','09','15','18','16','19','08','20','21','22','23','0A')
$inp = "$nat\tools\s152-lvlenum-$From.input"
for ($idx = $From; $idx -le $To; $idx++) {
    $m = $modes[$idx]
    $lines = @(
        'WAIT_RAM16 0xFF0244 0x0034',
        'WAIT_RAM16 0xFF1506 0x0160',
        'WAIT 300',
        "WRITE_RAM16 0xFF0244 0x00$m",
        'WRITE_RAM16 0xFF0258 0x0000',
        'WRITE_RAM16 0xFF0242 0x0000',
        'WRITE_RAM8  0xFF022E 0x02',
        'WRITE_RAM16 0xFF0230 0x0000',
        'WRITE_RAM16 0xFF0236 0x0000',
        'WRITE_RAM8  0xFF0240 0x00',
        'WRITE_RAM8  0xFF0241 0x00',
        'WRITE_RAM8  0xFF0232 0x00',
        'WRITE_RAM8  0xFF0234 0x00',
        'WRITE_RAM16 0xFF0284 0x0005',
        'WAIT 800',
        "SCREENSHOT s152-card-$m.png",
        'WAIT 2',
        'EXIT'
    )
    Set-Content -Path $inp -Value ($lines -join "`n") -Encoding ASCII
    & $E $U --input-script $inp --capture-out "$out\run-$m" --capture-to 4000 --capture-every 4000 *> "$out\run-$m.log"
    $png = "$nat\build\Release\s152-card-$m.png"
    if (Test-Path -LiteralPath $png) { Move-Item -LiteralPath $png -Destination "$out\card-$m.png" -Force; "idx $idx mode $m : shot ok" }
    else { "idx $idx mode $m : NO SHOT" }
}
"done $From..$To"