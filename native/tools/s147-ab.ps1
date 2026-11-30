# s147 A/B: isolate route-timing shift (ini leftovers vs WS margin 40).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$ini = "$root\native\build\Release\settings.ini"
$inp = "$root\native\tools\s147-backtrack.input"
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,1506'
echo '== A: no ini, WS off =='
Remove-Item $ini -ErrorAction SilentlyContinue
& $E $U --input-script $inp --capture-out "$cap\s147abA" --capture-to 4000 --capture-every 4000 > "$cap\s147abA.log" 2>&1
Select-String -Path "$cap\s147abA.log" -Pattern 'f=(1820|2353|2829|2859) ' | ForEach-Object { $_.Line }
echo '== B: no ini, WS on =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --input-script $inp --capture-out "$cap\s147abB" --capture-to 4000 --capture-every 4000 > "$cap\s147abB.log" 2>&1
Select-String -Path "$cap\s147abB.log" -Pattern 'f=(1820|2353|2829|2859) ' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
echo '== C: s146 ini restored, WS on =='
Set-Content -Path $ini -Value "[video]`nwindow_scale = 2`nfullscreen = 1`nlinear_filter = 1`ninternal_scale = 8`ninteger_scale = 0`nwidescreen = 0`nwidescreen_cells = 8`npresentation_rate = 144`n[audio]`nvolume = 100`nfrequency = 48000`nbypass_filter = 0`n[launcher]`nskip_launcher = 0`n[rewind]`nenabled = 1`ndepth = 60`ninterval = 6`n" -Encoding ASCII
$env:GENESIS_WIDESCREEN = '1'
& $E $U --input-script $inp --capture-out "$cap\s147abC" --capture-to 4000 --capture-every 4000 > "$cap\s147abC.log" 2>&1
Select-String -Path "$cap\s147abC.log" -Pattern 'f=(1820|2353|2829|2859) ' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
Remove-Item Env:GENESIS_OBJ_TL; Remove-Item Env:GENESIS_OBJ_TL_ADDRS
Remove-Item $ini -ErrorAction SilentlyContinue
