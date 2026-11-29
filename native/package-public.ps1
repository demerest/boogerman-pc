# s137: PUBLIC-safe Windows package. BoogermanEngine only - clean-room
# interpreter + launcher, no ROM-derived code, so this zip MAY be published
# (public repo releases). The user's dump stays local, loaded at runtime.
# Zip via bsdtar (forward-slash entries; Compress-Archive writes backslashes).
param([string]$Config = 'Release')
$ErrorActionPreference = 'Stop'
$nat = $PSScriptRoot
$rel = Join-Path $nat "build\$Config"
$pkg = Join-Path $nat 'build\package-public'
$stage = Join-Path $pkg 'boogerman-engine-win64'
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force -Path $stage | Out-Null

foreach ($f in @('BoogermanEngine.exe', 'SDL2.dll')) {
    $src = Join-Path $rel $f
    if (!(Test-Path $src)) { throw "missing $src - build $Config first" }
    Copy-Item $src (Join-Path $stage $f)
}
Copy-Item (Join-Path $nat 'engine\PLAY-public.txt') (Join-Path $stage 'PLAY.txt')

$zip = Join-Path $pkg 'boogerman-engine-win64.zip'
if (Test-Path $zip) { Remove-Item -Force $zip }
& tar -a -c -f $zip -C $pkg 'boogerman-engine-win64'
if ($LASTEXITCODE -ne 0) { throw 'tar zip failed' }
$entries = & tar -t -f $zip
$bad = $entries | Where-Object { $_ -match '\.gen$|\.wav$|\.bin$|captures|\.input$|Recomp_' }
if ($bad) { throw "forbidden artifact in zip: $bad" }
"zip: $zip"
$entries
