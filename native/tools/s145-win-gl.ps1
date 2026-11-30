# s145 Win verification part B: REAL windows video driver (no SDL_RENDER_DRIVER
# override) so genesis_hd_create_renderer picks OpenGL; capture mode keeps the
# window HIDDEN. Qualifies the HD GPU re-raster against the CPU job renderer:
# GENESIS_HD_VERIFY_AT => [HD_VERIFY] mismatches=0, GENESIS_HD_CAPTURE => N-x PNG.
# Scales 2/4 mid-level + 8 at title; RUN_DONE HD=2 @3000 must equal OFF
# (de326582292c05b5) => guest-inert. WS+HD => no HD backend line (owner gate).
# ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
Remove-Item Env:SDL_VIDEODRIVER -ErrorAction SilentlyContinue
Remove-Item Env:SDL_RENDER_DRIVER -ErrorAction SilentlyContinue
$env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$ini = "$root\native\build\Release\settings.ini"
$inp = "$root\native\tools\replay-best.input"

echo '== HD=2 mid-level f10000: backend + target 640x448 + verify =='
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
$env:GENESIS_HD_VERIFY_AT = '10000'
$env:GENESIS_HD_CAPTURE = "$cap\s145hd2.png"
& $E $U --input-script $inp --capture-out "$cap\s145g2" --capture-to 10000 --capture-every 10000 > "$cap\s145g2.log" 2>&1
Select-String -Path "$cap\s145g2.log" -Pattern 'HD_GPU|HD_VERIFY' | ForEach-Object { $_.Line }
echo '== HD=4 mid-level f10000: target 1280x896 + verify =='
Set-Content -Path $ini -Value "[video]`ninternal_scale = 4`n" -Encoding ASCII
$env:GENESIS_HD_CAPTURE = "$cap\s145hd4.png"
& $E $U --input-script $inp --capture-out "$cap\s145g4" --capture-to 10000 --capture-every 10000 > "$cap\s145g4.log" 2>&1
Select-String -Path "$cap\s145g4.log" -Pattern 'HD_GPU|HD_VERIFY' | ForEach-Object { $_.Line }
echo '== HD=8 title f1500: target 2560x1792 + verify =='
Set-Content -Path $ini -Value "[video]`ninternal_scale = 8`n" -Encoding ASCII
$env:GENESIS_HD_VERIFY_AT = '1500'
$env:GENESIS_HD_CAPTURE = "$cap\s145hd8.png"
& $E $U --capture-out "$cap\s145g8" --capture-to 1500 --capture-every 1500 > "$cap\s145g8.log" 2>&1
Select-String -Path "$cap\s145g8.log" -Pattern 'HD_GPU|HD_VERIFY' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_HD_VERIFY_AT; Remove-Item Env:GENESIS_HD_CAPTURE
echo '== HD=2 f3000 RUN_DONE (expect OFF de326582292c05b5) =='
Set-Content -Path $ini -Value "[video]`ninternal_scale = 2`n" -Encoding ASCII
$env:GENESIS_RUN_DONE = '1'
& $E $U --input-script $inp --capture-out "$cap\s145g0" --capture-to 2999 --capture-every 2999 > "$cap\s145g0.log" 2>&1
Select-String -Path "$cap\s145g0.log" -Pattern 'RUN_DONE|HD_GPU' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_RUN_DONE
echo '== HD=2 + WS=1 f100: adapter owns rows, no HD backend =='
$env:GENESIS_WIDESCREEN = '1'
$env:GENESIS_CYCLE_STATS = '1'
& $E $U --capture-out "$cap\s145gws" --capture-to 99 --capture-every 99 > "$cap\s145gws.log" 2>&1
Select-String -Path "$cap\s145gws.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO|HD_GPU' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN; Remove-Item Env:GENESIS_CYCLE_STATS
Remove-Item $ini -ErrorAction SilentlyContinue
echo '== part B (GL) done =='