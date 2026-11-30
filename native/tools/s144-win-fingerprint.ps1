# s144 guest-exactness controls for the high-refresh present loop:
# PR-only paced f3000 RUN_DONE must equal OFF capture f3000; PR+WS paced
# f13001 must equal WS-only capture f13001 (WS itself changes guest camera
# clamps, so OFF vs PR+WS fingerprints legitimately differ).
# ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$inp = "$root\native\tools\replay-best.input"
$env:GENESIS_RUN_DONE = '1'
Remove-Item "$root\native\build\Release\settings.ini" -ErrorAction SilentlyContinue

echo '== OFF capture f3000 (control for PR-only paced de326582292c05b5) =='
& $E $U --input-script $inp --capture-out "$cap\s144f0" --capture-to 2999 --capture-every 2999 > "$cap\s144f0.log" 2>&1
Select-String -Path "$cap\s144f0.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
echo '== WS-only capture f13001 (control for PR+WS paced a7db8fa2e05e2c0d) =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --input-script $inp --capture-out "$cap\s144f1" --capture-to 13000 --capture-every 13000 > "$cap\s144f1.log" 2>&1
Select-String -Path "$cap\s144f1.log" -Pattern 'RUN_DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_RUN_DONE
echo '== fingerprint controls done =='