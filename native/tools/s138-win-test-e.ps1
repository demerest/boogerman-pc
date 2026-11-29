# s138 Win verification part E: new engine route with CLEAN settings (true
# OFF), then byte-identity hash vs pre-s138 v0.2.0 engine (part D).
# Part C's "OFF" run was invalid: part B's UI test had left widescreen=1 in
# build/Release/settings.ini, which arms the gate without the env.
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
Remove-Item "$root\native\build\Release\settings.ini" -ErrorAction SilentlyContinue
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
echo '== new engine route true OFF (clean settings) =='
& $E $U --input-script "$root\native\tools\replay-best.input" --capture-out "$cap\s138r0" --capture-to 13000 --capture-every 13000 > "$cap\s138r0.log" 2>&1
Select-String -Path "$cap\s138r0.log" -Pattern 'DONE' | ForEach-Object { $_.Line }
echo '== byte-identity old vs new (OFF), f13000 =='
$h0 = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
$hO = (Get-FileHash "$cap\s138rOld\frame_000001.png").Hash
"new=$h0"
"old=$hO"
if ($h0 -eq $hO) { 'BYTE-IDENTICAL' } else { 'DIFFER' }
echo '== part E done =='