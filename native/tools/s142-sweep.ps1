# s142 phase sweep: BV self-check (col/row phase x left/right swap) vs the
# captured center at mid-level (f10400) and right bound (f13000).
# ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$inp = "$root\native\tools\replay-best.input"
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_BV_DEBUG = '1'
echo '== sweep mid-level f10400 =='
& $E $U --input-script $inp --capture-out "$cap\s142sw1" --capture-to 10400 --capture-every 10400 > "$cap\s142sw1.log" 2>&1
Select-String -Path "$cap\s142sw1.log" -Pattern 'BV-DBG' | ForEach-Object { $_.Line }
echo '== sweep right bound f13000 =='
$env:GENESIS_BV_DEBUG = '2'
& $E $U --input-script $inp --capture-out "$cap\s142sw2" --capture-to 13000 --capture-every 13000 > "$cap\s142sw2.log" 2>&1
Select-String -Path "$cap\s142sw2.log" -Pattern 'BV-DBG' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN; Remove-Item Env:GENESIS_BV_DEBUG
echo '== sweep done =='
