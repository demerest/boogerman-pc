# s148 release census (Win): extracted public zip exe + fresh-clone-built exe.
# f100 census must equal 1194153/61816/81/11 (ROM loaded at runtime, outside clone).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$U = "$root\Boogerman (U) [!].gen"
$env:GENESIS_CYCLE_STATS = '1'
echo '== extracted public win64 zip exe =='
& "$root\.qwen\tmp\pubassets148-win\boogerman-engine-win64\BoogermanEngine.exe" $U --capture-out "$root\.qwen\tmp\s148aw" --capture-to 99 --capture-every 99 > "$root\.qwen\tmp\s148aw.log" 2>&1
Select-String -Path "$root\.qwen\tmp\s148aw.log" -Pattern 'CYC-STATS' | ForEach-Object { $_.Line }
echo '== fresh-clone-built win exe (no dumps at clone root) =='
& "$root\.qwen\tmp\pubclone148\native\build\Release\BoogermanEngine.exe" $U --capture-out "$root\.qwen\tmp\s148cw" --capture-to 99 --capture-every 99 > "$root\.qwen\tmp\s148cw.log" 2>&1
Select-String -Path "$root\.qwen\tmp\s148cw.log" -Pattern 'CYC-STATS' | ForEach-Object { $_.Line }
echo '== extracted zip exe widescreen receipt =='
$env:GENESIS_WIDESCREEN = '1'
& "$root\.qwen\tmp\pubassets148-win\boogerman-engine-win64\BoogermanEngine.exe" $U --capture-out "$root\.qwen\tmp\s148ww" --capture-to 99 --capture-every 99 > "$root\.qwen\tmp\s148ww.log" 2>&1
Select-String -Path "$root\.qwen\tmp\s148ww.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN; Remove-Item Env:GENESIS_CYCLE_STATS
echo '== s148 win census done =='
