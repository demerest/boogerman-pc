# s143 release census: extracted public Win zip exe + fresh-clone-built Win exe.
# f100 census must equal 1194153/61816/81/11 (ROM loaded at runtime, outside clone).
# ASCII-only (PS 5.1 safe).
$ErrorActionPreference = 'Continue'
$root = 'S:\home\dev\boogerman-pc'
$env:SDL_VIDEODRIVER = 'dummy'; $env:SDL_RENDER_DRIVER = 'software'; $env:SDL_AUDIODRIVER = 'dummy'
$U = "$root\Boogerman (U) [!].gen"
$env:GENESIS_CYCLE_STATS = '1'
echo '== extracted public win64 zip exe =='
& "$root\.qwen\tmp\pubassets-win\boogerman-engine-win64\BoogermanEngine.exe" $U --capture-out "$root\.qwen\tmp\s143aw" --capture-to 99 --capture-every 99 > "$root\.qwen\tmp\s143aw.log" 2>&1
Select-String -Path "$root\.qwen\tmp\s143aw.log" -Pattern 'CYC-STATS' | ForEach-Object { $_.Line }
echo '== fresh-clone-built win exe (no dumps at clone root) =='
& "$root\.qwen\tmp\pubclone\native\build\Release\BoogermanEngine.exe" $U --capture-out "$root\.qwen\tmp\s143cw" --capture-to 99 --capture-every 99 > "$root\.qwen\tmp\s143cw.log" 2>&1
Select-String -Path "$root\.qwen\tmp\s143cw.log" -Pattern 'CYC-STATS' | ForEach-Object { $_.Line }
echo '== extracted zip exe widescreen default-on receipt =='
$env:GENESIS_WIDESCREEN = '1'
& "$root\.qwen\tmp\pubassets-win\boogerman-engine-win64\BoogermanEngine.exe" $U --capture-out "$root\.qwen\tmp\s143ww" --capture-to 99 --capture-every 99 > "$root\.qwen\tmp\s143ww.log" 2>&1
Select-String -Path "$root\.qwen\tmp\s143ww.log" -Pattern 'CYC-STATS|BOOGERMAN-VIDEO' | ForEach-Object { $_.Line }
Remove-Item Env:GENESIS_WIDESCREEN; Remove-Item Env:GENESIS_CYCLE_STATS
echo '== s143 win census done =='
