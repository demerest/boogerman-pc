# s138 Win verification part C: full US route.
#  - old engine (pre-s138, extracted from the local v0.2.0 zip) OFF
#  - new engine OFF  -> byte-identical framebuffer proof (hash compare)
#  - new engine ON   -> 8 markers EXACT + widened gameplay captures
# ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E = "$root\native\build\Release\BoogermanEngine.exe"
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$inp = "$root\native\tools\replay-best.input"
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
# clean settings: a leftover widescreen=1 (UI test) arms the gate without env
Remove-Item "$root\native\build\Release\settings.ini" -ErrorAction SilentlyContinue

$old = "$root\.qwen\tmp\s138old"
if (-not (Test-Path "$old\BoogermanEngine.exe")) {
    New-Item -ItemType Directory -Path $old -Force | Out-Null
    Expand-Archive -Path "$root\native\build\package-public\boogerman-engine-win64.zip" -DestinationPath $old -Force
}

echo '== old engine (v0.2.0) route OFF =='
& "$old\boogerman-engine-win64\BoogermanEngine.exe" $U --input-script $inp --capture-out "$cap\s138rOld" --capture-to 13000 --capture-every 13000 > "$cap\s138rOld.log" 2>&1
Select-String -Path "$cap\s138rOld.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s138rOld.log" -Pattern 'DONE' | ForEach-Object { $_.Line }

echo '== new engine route OFF =='
& $E $U --input-script $inp --capture-out "$cap\s138r0" --capture-to 13000 --capture-every 13000 > "$cap\s138r0.log" 2>&1
Select-String -Path "$cap\s138r0.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s138r0.log" -Pattern 'DONE' | ForEach-Object { $_.Line }

echo '== byte-identity old vs new (OFF) =='
$h0 = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
$hO = (Get-FileHash "$cap\s138rOld\frame_000001.png").Hash
"new=$h0"
"old=$hO"
if ($h0 -eq $hO) { 'BYTE-IDENTICAL' } else { 'DIFFER' }

echo '== new engine route ON (widescreen) =='
$env:GENESIS_WIDESCREEN = '1'
& $E $U --input-script $inp --capture-out "$cap\s138r1" --capture-to 13000 --capture-every 2600 > "$cap\s138r1.log" 2>&1
Select-String -Path "$cap\s138r1.log" -Pattern 'f=(1820|2353|2829|2859|10409|10439|12707|12737) ' | ForEach-Object { $_.Line }
Select-String -Path "$cap\s138r1.log" -Pattern 'DONE' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN
echo '== part C done =='