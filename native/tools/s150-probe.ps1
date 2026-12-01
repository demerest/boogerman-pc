# s150: cheat diagnosis probe — run an input route with health/lives/hit-state
# write taps. Usage: s150-probe.ps1 [-Route s79-death.input] [-Tag s150d0]
#          [-Cheats] [-To 12000] [-Addrs 22e,23e,23f,266,248,1a3e,24a]
# NOTE: the parameter is $Route, NOT $Input — $Input is a PS automatic variable
# and silently binds empty (s150 pitfall: first probe runs had no script at all).
param(
    [string]$Route = 's79-death.input',
    [string]$Tag = 's150d0',
    [switch]$Cheats,
    [int]$To = 12000,
    [string]$Addrs = '22e,23e,23f,266,248,1a3e,24a'
)
$ErrorActionPreference = 'Continue'
$nat  = Split-Path $PSScriptRoot -Parent
$root = Split-Path $nat -Parent
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$E   = "$nat\build\Release\BoogermanEngine.exe"
$U   = "$root\Boogerman (U) [!].gen"
$ini = "$nat\build\Release\settings.ini"
$cap = "$nat\captures-us"
New-Item -ItemType Directory -Force -Path "$cap\s79n1" | Out-Null
$env:GENESIS_OBJ_TL = '1'; $env:GENESIS_OBJ_TL_ADDRS = $Addrs
$env:GENESIS_RUN_DONE = '1'
if ($Cheats) {
    Set-Content -Path $ini -Value "[cheats]`nlives = 1`nhealth = 1`nammo = 1`n" -Encoding ASCII
} else {
    Remove-Item $ini -ErrorAction SilentlyContinue
}
& $E $U --input-script "$nat\tools\$Route" --capture-out "$cap\$Tag" --capture-to $To --capture-every $To > "$cap\$Tag.log" 2>&1
Remove-Item $ini -ErrorAction SilentlyContinue
"done -> $cap\$Tag.log"