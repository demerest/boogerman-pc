# s138 Win verification part D: pre-s138 engine (v0.2.0 zip) route OFF,
# byte-identity hash compare vs new engine OFF (frame_000001 = f13000).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$U = "$root\Boogerman (U) [!].gen"
$cap = "$root\native\captures-us"
$old = "$root\.qwen\tmp\s138old\boogerman-engine-win64\BoogermanEngine.exe"
if (-not (Test-Path $old)) {
    New-Item -ItemType Directory -Path "$root\.qwen\tmp\s138old" -Force | Out-Null
    Expand-Archive -Path "$root\native\build\package-public\boogerman-engine-win64.zip" -DestinationPath "$root\.qwen\tmp\s138old" -Force
}
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = '244,284,1506'
echo '== old engine (v0.2.0) route OFF =='
& $old $U --input-script "$root\native\tools\replay-best.input" --capture-out "$cap\s138rOld" --capture-to 13000 --capture-every 13000 > "$cap\s138rOld.log" 2>&1
Select-String -Path "$cap\s138rOld.log" -Pattern 'DONE' | ForEach-Object { $_.Line }
echo '== byte-identity old vs new (OFF), f13000 =='
$h0 = (Get-FileHash "$cap\s138r0\frame_000001.png").Hash
$hO = (Get-FileHash "$cap\s138rOld\frame_000001.png").Hash
"new=$h0"
"old=$hO"
if ($h0 -eq $hO) { 'BYTE-IDENTICAL' } else { 'DIFFER' }
echo '== part D done =='