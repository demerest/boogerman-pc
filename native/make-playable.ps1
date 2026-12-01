# s154: refresh the user's CLEAN PLAYABLE build in a separate folder.
# Standing user rule (2026-12-01): after any session that changes code, leave a
# fresh playable build in <repo>/playable/ (gitignored) so the user can play the
# latest engine without digging through native/build. Public-safe: engine only
# (clean-room interpreter + launcher), NO ROM - the user loads their own dump.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File native\make-playable.ps1
# ASCII-only (PS 5.1 safe). Run AFTER building BoogermanEngine (and build-linux).
param([string]$Config = 'Release')
$ErrorActionPreference = 'Stop'
$nat  = $PSScriptRoot
$root = Split-Path $nat -Parent
$rel  = Join-Path $nat "build\$Config"
$dst  = Join-Path $root 'playable'

# --- Windows win64 ---
$win = Join-Path $dst 'boogerman-engine-win64'
if (Test-Path $win) { Remove-Item -Recurse -Force $win }
New-Item -ItemType Directory -Force -Path $win | Out-Null
foreach ($f in @('BoogermanEngine.exe', 'SDL2.dll')) {
    $src = Join-Path $rel $f
    if (!(Test-Path $src)) { throw "missing $src - build $Config first" }
    Copy-Item $src (Join-Path $win $f)
}
Copy-Item (Join-Path $nat 'engine\PLAY-public.txt') (Join-Path $win 'PLAY.txt')
"playable win64: $win"

# --- Linux linux64 (Steam Deck), if the WSL build is present ---
$lxsrc = Join-Path $nat 'build-linux\BoogermanEngine'
if (Test-Path $lxsrc) {
    $lx = Join-Path $dst 'boogerman-engine-linux64'
    if (Test-Path $lx) { Remove-Item -Recurse -Force $lx }
    New-Item -ItemType Directory -Force -Path $lx | Out-Null
    Copy-Item $lxsrc (Join-Path $lx 'BoogermanEngine')
    Copy-Item (Join-Path $nat 'engine\PLAY-public.txt') (Join-Path $lx 'PLAY.txt')
    "playable linux64: $lx"
} else {
    "playable linux64: skipped (no build-linux/BoogermanEngine)"
}

# Forbidden-artifact gate: the playable folder must stay public-safe (no ROM /
# derived game code / captures / save state).
$bad = Get-ChildItem -Recurse $dst | Where-Object { $_.Name -match '\.gen$|\.wav$|\.bin$|\.input$|\.state$|Recomp_|captures' }
if ($bad) { throw "forbidden artifact in playable: $($bad.FullName)" }
"done - drop your owned dump in the folder (or CHOOSE ROM in the launcher) and play."
