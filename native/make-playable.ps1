# s154/s155: refresh the user's CLEAN PLAYABLE build in a separate folder.
# Standing user rule (2026-12-01): after any session that changes code, leave a
# fresh playable build in <repo>/playable/ (gitignored) so the user can play the
# latest engine without digging through native/build. Engine only (clean-room
# interpreter + launcher). This is the user's LOCAL play folder: their own ROM
# copy, settings.ini and feedback logs may live here and are PRESERVED (only the
# engine binary / SDL2 / PLAY.txt are overwritten). It is gitignored and never
# published; the publishable no-ROM package is package-public.ps1 instead.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File native\make-playable.ps1
# ASCII-only (PS 5.1 safe). Run AFTER building BoogermanEngine (and build-linux).
param([string]$Config = 'Release')
$ErrorActionPreference = 'Stop'
$nat  = $PSScriptRoot
$root = Split-Path $nat -Parent
$rel  = Join-Path $nat "build\$Config"
$dst  = Join-Path $root 'playable'

# --- Windows win64 (overwrite in place; keep user ROM/settings/logs) ---
$win = Join-Path $dst 'boogerman-engine-win64'
New-Item -ItemType Directory -Force -Path $win | Out-Null
foreach ($f in @('BoogermanEngine.exe', 'SDL2.dll')) {
    $src = Join-Path $rel $f
    if (!(Test-Path $src)) { throw "missing $src - build $Config first" }
    Copy-Item $src (Join-Path $win $f) -Force
}
Copy-Item (Join-Path $nat 'engine\PLAY-public.txt') (Join-Path $win 'PLAY.txt') -Force
"playable win64: $win"

# --- Linux linux64 (Steam Deck), if the WSL build is present ---
$lxsrc = Join-Path $nat 'build-linux\BoogermanEngine'
if (Test-Path $lxsrc) {
    $lx = Join-Path $dst 'boogerman-engine-linux64'
    New-Item -ItemType Directory -Force -Path $lx | Out-Null
    Copy-Item $lxsrc (Join-Path $lx 'BoogermanEngine') -Force
    Copy-Item (Join-Path $nat 'engine\PLAY-public.txt') (Join-Path $lx 'PLAY.txt') -Force
    "playable linux64: $lx"
} else {
    "playable linux64: skipped (no build-linux/BoogermanEngine)"
}
"done - engine refreshed in place; your ROM/settings/logs are kept."
