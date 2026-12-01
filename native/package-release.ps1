# s128: Windows release packaging. LOCAL artifact only: the exes embed
# ROM-derived recompiled game code — never commit or publish the zip.
# Zip via bsdtar (forward-slash entries; Compress-Archive writes backslashes).
param([string]$Config = 'Release')
$ErrorActionPreference = 'Stop'
$nat = $PSScriptRoot
$rel = Join-Path $nat "build\$Config"
$pkg = Join-Path $nat 'build\package'
$stage = Join-Path $pkg 'boogerman-pc-win64'
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force -Path $stage | Out-Null

foreach ($f in @('BoogermanRecomp_us.exe', 'BoogermanRecomp_eu.exe', 'SDL2.dll')) {
    $src = Join-Path $rel $f
    if (!(Test-Path $src)) { throw "missing $src - build $Config first" }
    Copy-Item $src (Join-Path $stage $f)
}

@'
BoogermanRecomp - native PC port (US/EU) of Boogerman: A Pick and Flick Adventure
================================================================================

YOUR ROM IS NOT INCLUDED. Place your owned dumps next to the exes:
  Boogerman (U) [!].gen   (US/NTSC)
  Boogerman (E) [!].gen   (EU/PAL)
Then run Play-US.bat or Play-EU.bat (or pass the ROM path to the exe).

Keyboard (P1): arrows = d-pad, Z = A (flick), X = B (jump), C = C (burp),
Enter = Start. 6-button extras: A/S/D/Backspace = X/Y/Z/Mode. Tab = turbo.
Gamepad: plug-and-play (Xbox / PlayStation / Switch Pro). D-pad + face
buttons; LB = quicksave slot 1, hold RB = quickload, Back+R3 = rewind
browser, Back+RB = save-slot browser, Back/View = turbo.

Save states: Shift+F1..F9 save slot 1..9; hold F1..F9 ~1.5 s to load.
F7 = save-slot browser, F8 = rewind browser (arrows/Enter, Esc cancels).
F11 / Alt+Enter = fullscreen. Esc = quit.
Saves and settings.ini live next to the exe.

Reporting a problem: quit normally, then zip logs\Boogerman-feedback.replay
plus its .sav / .config.ini / .mods.txt sidecars (next to the exe) and send
them with a note of what happened, where, and roughly when. The last three
sessions are kept (.previous-1 / .previous-2). Or run BoogermanTrace-US.bat
from the source tree and send build\play-input.log + build\play-err.log.
Nothing is uploaded automatically; keep your ROM out of report zips.

License: framework + adapter PolyForm Noncommercial 1.0.0. The ROM and the
compiled game code inside these exes are Interplay property - this zip is
for your personal use; do not redistribute it or upload it anywhere.
'@ | Set-Content -Path (Join-Path $stage 'PLAY.txt') -Encoding ASCII

@'
@echo off
set GENESIS_Z80_NO_BUS_HALT=1
set GENESIS_WATCHDOG_INSN=400000000
set GENESIS_WATCHDOG_BUS=100000000
set GENESIS_LOCKSTEP=boot
set GENESIS_Z80_FULL_SYNC=1
start "" "%~dp0BoogermanRecomp_us.exe" "%~dp0Boogerman (U) [!].gen"
'@ | Set-Content -Path (Join-Path $stage 'Play-US.bat') -Encoding ASCII

@'
@echo off
set GENESIS_Z80_NO_BUS_HALT=1
set GENESIS_WATCHDOG_INSN=400000000
set GENESIS_WATCHDOG_BUS=100000000
set GENESIS_Z80_FULL_SYNC=1
start "" "%~dp0BoogermanRecomp_eu.exe" "%~dp0Boogerman (E) [!].gen"
'@ | Set-Content -Path (Join-Path $stage 'Play-EU.bat') -Encoding ASCII

$zip = Join-Path $pkg 'boogerman-pc-win64.zip'
if (Test-Path $zip) { Remove-Item -Force $zip }
& tar -a -c -f $zip -C $pkg 'boogerman-pc-win64'
if ($LASTEXITCODE -ne 0) { throw 'tar zip failed' }
$entries = & tar -t -f $zip
$bad = $entries | Where-Object { $_ -match '\.gen$|\.wav$|\.bin$|captures|\.input$' }
if ($bad) { throw "forbidden artifact in zip: $bad" }
"zip: $zip"
$entries
