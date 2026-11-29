# s69: native gameplay probe, CLEAN config by default (TITLE_ASSIST OFF — s68
# proved it causes the title/level hybrid). -TitleAssist re-enables for repro.
param(
    [string]$Tag = 's69a',
    [string]$InputScript = 's69-pause-start.input',
    [int]$Frames = 4200,
    [int]$CaptureFrom = 2600,
    [int]$Every = 200,
    [string]$Addrs = '516,244,254,1506,6d0,632,698,69a,222,224,24c,276,284,a65',
    [switch]$TitleAssist,
    [switch]$NoSplashAssist,
    [switch]$NoLockstep,
    [string]$Lockstep = '',
    [switch]$NoZ80Sync,
    [switch]$NoBusHalt,
    [switch]$NoBootAssist,
    [switch]$BootAssist,
    [switch]$Wav,
    [switch]$AudioTrace,
    [int]$PsgVolDiv = 0,
    [switch]$EuAttractAssist,
    [string]$ExecCov = '',
    [string]$Rom = 'US'
)
$ErrorActionPreference = 'Stop'
# s107: the engine parses these knobs with getenv()!=NULL, so '0' still means
# ON — the old -No* switches were no-ops (s106 matrix partly invalid). Remove
# the variable to disable.
# s123: BOOT_ASSIST RETIRED as default — the mature scheduler (boot lockstep +
# FULL_SYNC + NO_BUS_HALT + bus-ack window) resolves the 68K/Z80 startup
# handshake guest-driven; no-assist US/EU boot + US route are frame-identical
# to assisted (s123c/d/e/f). -BootAssist re-enables the stimuli for bisect;
# -NoBootAssist kept as an inert no-op (default already off).
if ($BootAssist) { $env:GENESIS_BOOT_ASSIST='1' } else { Remove-Item Env:GENESIS_BOOT_ASSIST -ErrorAction SilentlyContinue }
# s124: M3 audio fidelity — -Wav adds --capture-wav (bit-exact pre-volume mix
# tap); -AudioTrace enables per-frame [AUD-TL] rms/peak. In turbo the flush only
# runs while a WAV is active, so -AudioTrace needs -Wav.
if ($AudioTrace) { $env:GENESIS_AUDIO_FRAME_TRACE='1' } else { Remove-Item Env:GENESIS_AUDIO_FRAME_TRACE -ErrorAction SilentlyContinue }
# s110: engine parses GENESIS_LOCKSTEP by value (1/boot/0); unset = region
# default (US boot-only, PAL full). -Lockstep forces a mode; -NoLockstep = 0.
if ($Lockstep) { $env:GENESIS_LOCKSTEP=$Lockstep }
elseif ($NoLockstep) { $env:GENESIS_LOCKSTEP='0' }
else { Remove-Item Env:GENESIS_LOCKSTEP -ErrorAction SilentlyContinue }
if ($NoZ80Sync) { Remove-Item Env:GENESIS_Z80_FULL_SYNC -ErrorAction SilentlyContinue } else { $env:GENESIS_Z80_FULL_SYNC='1' }
if ($NoBusHalt) { Remove-Item Env:GENESIS_Z80_NO_BUS_HALT -ErrorAction SilentlyContinue } else { $env:GENESIS_Z80_NO_BUS_HALT='1' }
$env:GENESIS_WATCHDOG_INSN='400000000'; $env:GENESIS_WATCHDOG_BUS='100000000'
if ($TitleAssist) { $env:GENESIS_TITLE_ASSIST='1' } else { Remove-Item Env:GENESIS_TITLE_ASSIST -ErrorAction SilentlyContinue }
if ($NoSplashAssist) { Remove-Item Env:GENESIS_SPLASH_ASSIST -ErrorAction SilentlyContinue } else { $env:GENESIS_SPLASH_ASSIST='1' }
if ($EuAttractAssist) { $env:GENESIS_EU_ATTRACT_ASSIST='1' } else { Remove-Item Env:GENESIS_EU_ATTRACT_ASSIST -ErrorAction SilentlyContinue }
$env:GENESIS_OBJ_TL='1'; $env:GENESIS_OBJ_TL_ADDRS=$Addrs
$root='S:\home\dev\boogerman-pc'
if ($Rom -eq 'EU') { $exe="$root\native\build\Release\BoogermanRecomp_eu.exe"; $rom="$root\Boogerman (E) [!].gen" }
else { $exe="$root\native\build\Release\BoogermanRecomp_us.exe"; $rom="$root\Boogerman (U) [!].gen" }
$out="$root\native\captures-us\$Tag"
New-Item -ItemType Directory -Force -Path $out | Out-Null
$a='"'+$rom+'" --exit-at-frame '+$Frames+' --input-script "'+$root+'\native\tools\'+$InputScript+'" --capture-out "'+$out+'" --capture-from '+$CaptureFrom+' --capture-to '+$Frames+' --capture-every '+$Every
if ($ExecCov) { $a += ' --exec-coverage-out "'+$out+'\'+$ExecCov+'"' }
if ($Wav) { $a += ' --capture-wav "'+$out+'\audio.wav"' }
if ($PsgVolDiv -gt 0) { $a += ' --psg-vol-div '+$PsgVolDiv }
$p=Start-Process -FilePath $exe -ArgumentList $a -Wait -PassThru -NoNewWindow -RedirectStandardError "$out\err.log" -RedirectStandardOutput "$out\out.log"
"exit=$($p.ExitCode)"