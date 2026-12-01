# s149 ROADMAP split: session history -> SESSIONS.md (verbatim + index),
# ROADMAP.md keeps title/question + refreshed Milestones + Next Work + tail.
# .NET UTF8 (no BOM) throughout - PS 5.1 Set-Content would corrupt the text.
# Verifies the moved block byte-for-byte before reporting success.
$ErrorActionPreference = 'Stop'
$root = 'S:\home\dev\boogerman-pc'
$doc  = "$root\native\docs\ROADMAP.md"
$sess = "$root\native\docs\SESSIONS.md"
$mile = "$root\.qwen\tmp\s149-milestones.md"
$utf8 = New-Object System.Text.UTF8Encoding($false)

$lines = [System.IO.File]::ReadAllLines($doc, $utf8)
$iMile = -1; $iSess = -1; $iNext = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -eq '## Milestones') { $iMile = $i }
    if ($lines[$i] -eq '## Sessions')   { $iSess = $i }
    if ($lines[$i] -eq '## Next Work')  { $iNext = $i }
}
if ($iMile -lt 0 -or $iSess -lt 0 -or $iNext -lt 0) { throw 'section markers not found' }
if (-not ($iMile -lt $iSess -and $iSess -lt $iNext)) { throw 'unexpected section order' }

$block = $lines[($iSess + 1)..($iNext - 1)]

# --- one-line index from the bold session headers (join wrapped lines) ---
$idx = New-Object System.Collections.Generic.List[string]
$j = 0
while ($j -lt $block.Count) {
    $l = $block[$j]
    if ($l -match '^- \*\*(Session \d+|M2)') {
        $buf = $l; $k = $j
        while ($buf.IndexOf('**', 4) -lt 0 -and ($k - $j) -lt 8 -and ($k + 1) -lt $block.Count) {
            $k++; $buf += ' ' + $block[$k].Trim()
        }
        $e = $buf.IndexOf('**', 4)
        if ($e -lt 0) { $e = [Math]::Min($buf.Length, 160) }
        $hdr = $buf.Substring(4, $e - 4)
        $hdr = ($hdr -replace '\s+', ' ').Trim()
        if ($l -match '^- \*\*Session (\d+) \(([^)]+)\)') {
            $num = $Matches[1]; $date = $Matches[2]
            $hdr = $hdr -replace '^Session \d+ \([^)]+\):?\s*', ''
            if ($hdr.Length -gt 110) {
                $hdr = $hdr.Substring(0, 110)
                $sp = $hdr.LastIndexOf(' ')
                if ($sp -gt 60) { $hdr = $hdr.Substring(0, $sp) }
                $hdr += '...'
            }
            $idx.Add("- s$num ($date): $hdr")
        } else {
            $idx.Add('- M2 boot log (s1-s16, 2026-11-25): both EU and US reach the authentic title natively')
        }
        $j = $k + 1
    } else { $j++ }
}

# --- SESSIONS.md ---
$head = @(
    '# Session log — Boogerman native recomp',
    '',
    'Verbatim numbered session entries (chronological), split out of ROADMAP.md',
    'in s149. The plan lives in ROADMAP.md (Next Work); this file is the evidence',
    'archive. Grep by session number, address, or symptom; do not read whole.',
    'Entries are never silently edited — corrections are new entries or explicit',
    'RETRACTED/SUPERSEDED markers.',
    '',
    '## Index',
    ''
)
$out = New-Object System.Collections.Generic.List[string]
$out.AddRange([string[]]$head)
$out.AddRange($idx)
$out.Add('')
$out.Add('## Log')
$out.AddRange([string[]]$block)
[System.IO.File]::WriteAllLines($sess, $out.ToArray(), $utf8)

# --- new ROADMAP.md = title/question verbatim + new Milestones + tail verbatim ---
$mileLines = [System.IO.File]::ReadAllLines($mile, $utf8)
$new = New-Object System.Collections.Generic.List[string]
$new.AddRange([string[]]$lines[0..($iMile - 1)])
$new.AddRange([string[]]$mileLines)
$new.AddRange([string[]]$lines[$iNext..($lines.Count - 1)])
[System.IO.File]::WriteAllLines($doc, $new.ToArray(), $utf8)

# --- verify the moved block is byte-identical ---
$back = [System.IO.File]::ReadAllLines($sess, $utf8)
$iLog = -1
for ($i = 0; $i -lt $back.Count; $i++) { if ($back[$i] -eq '## Log') { $iLog = $i; break } }
if ($iLog -lt 0) { throw '## Log marker missing in SESSIONS.md' }
$moved = $back[($iLog + 1)..($back.Count - 1)]
$h1 = [System.BitConverter]::ToString(
    [System.Security.Cryptography.SHA256]::Create().ComputeHash(
        $utf8.GetBytes(($block -join "`n"))))
$h2 = [System.BitConverter]::ToString(
    [System.Security.Cryptography.SHA256]::Create().ComputeHash(
        $utf8.GetBytes(($moved -join "`n"))))
"session lines moved: $($block.Count)"
"index entries: $($idx.Count)"
"block sha256 source: $h1"
"block sha256 moved : $h2"
if ($h1 -ne $h2) { throw 'VERBATIM CHECK FAILED' }
"new ROADMAP lines: $($new.Count); SESSIONS lines: $($out.Count)"
'VERBATIM OK'